#!/usr/bin/env python3
"""Proyecto 05 · Pipeline SQL + Python.

Extrae los CSV, valida contratos de datos, carga una base SQLite local,
ejecuta las vistas SQL de marts y exporta resultados.

Uso:
    python proyectos/05-sql-python-integracion/python/pipeline.py

Salida:
    output/analytics.db
    output/kpi_mensual.csv
    output/kpi_categoria.csv
    output/kpi_cliente.csv
    output/resumen_ejecucion.json
    output/pipeline.log

Código de salida: 0 si todo está correcto; 1 si falla una validación.
"""

from __future__ import annotations

import json
import logging
import sqlite3
import time
from datetime import datetime, timezone
from pathlib import Path

import pandas as pd

PROJECT = Path(__file__).resolve().parents[1]
ROOT = PROJECT.parents[1]
RAW = ROOT / "datasets" / "raw"
OUT = PROJECT / "output"
SQL_MART = PROJECT / "sql" / "consultas_mart.sql"

VENTA_TOTAL_ESPERADA = 40_550_916.45
MARGEN_TOTAL_ESPERADO = 14_007_125.30
TOLERANCIA = 0.05

COLUMNAS_REQUERIDAS = {
    "ventas": [
        "venta_id", "linea", "fecha", "cliente_id", "producto_id", "cantidad",
        "venta_neta_pen", "costo_total_pen", "margen_bruto_pen", "descuento_pct",
    ],
    "clientes": ["cliente_id", "segmento", "departamento"],
    "productos": ["producto_id", "categoria"],
}


class PipelineError(Exception):
    """Error controlado del pipeline."""


def configurar_log() -> logging.Logger:
    OUT.mkdir(parents=True, exist_ok=True)
    logger = logging.getLogger("pipeline")
    logger.setLevel(logging.INFO)
    logger.handlers.clear()
    formato = logging.Formatter("%(asctime)s | %(levelname)s | %(message)s")

    archivo = logging.FileHandler(OUT / "pipeline.log", encoding="utf-8")
    archivo.setFormatter(formato)
    consola = logging.StreamHandler()
    consola.setFormatter(formato)

    logger.addHandler(archivo)
    logger.addHandler(consola)
    return logger


def extraer() -> tuple[pd.DataFrame, pd.DataFrame, pd.DataFrame]:
    rutas = {
        "ventas": RAW / "ventas.csv",
        "clientes": RAW / "clientes.csv",
        "productos": RAW / "productos.csv",
    }
    for nombre, ruta in rutas.items():
        if not ruta.is_file():
            raise PipelineError(f"No existe el archivo {nombre}: {ruta}")
    ventas = pd.read_csv(rutas["ventas"], parse_dates=["fecha"])
    clientes = pd.read_csv(rutas["clientes"], parse_dates=["fecha_alta"])
    productos = pd.read_csv(rutas["productos"])
    return ventas, clientes, productos


def validar(
    ventas: pd.DataFrame, clientes: pd.DataFrame, productos: pd.DataFrame
) -> dict:
    checks: list[dict] = []

    for nombre, columnas in COLUMNAS_REQUERIDAS.items():
        df = {"ventas": ventas, "clientes": clientes, "productos": productos}[nombre]
        faltantes = [c for c in columnas if c not in df.columns]
        checks.append(
            {
                "control": f"Columnas requeridas en {nombre}",
                "ok": not faltantes,
                "detalle": f"faltan {faltantes}" if faltantes else "completas",
            }
        )
        if faltantes:
            raise PipelineError(f"{nombre}: faltan columnas {faltantes}")

    checks.append(
        {
            "control": "Filas de ventas",
            "ok": len(ventas) == 6500,
            "detalle": f"{len(ventas)} filas",
        }
    )
    if len(ventas) != 6500:
        raise PipelineError(f"Se esperaban 6500 filas de ventas, llegaron {len(ventas)}")

    duplicados = int(ventas.duplicated(subset=["venta_id", "linea"]).sum())
    checks.append(
        {
            "control": "Duplicados venta_id + linea",
            "ok": duplicados == 0,
            "detalle": f"{duplicados} duplicados",
        }
    )
    if duplicados:
        raise PipelineError(f"Hay {duplicados} duplicados en venta_id + linea")

    huerfanas_clientes = int((~ventas["cliente_id"].isin(clientes["cliente_id"])).sum())
    huerfanas_productos = int((~ventas["producto_id"].isin(productos["producto_id"])).sum())
    huerfanas = huerfanas_clientes + huerfanas_productos
    checks.append(
        {
            "control": "Integridad referencial",
            "ok": huerfanas == 0,
            "detalle": f"{huerfanas_clientes} clientes y {huerfanas_productos} productos sin maestro",
        }
    )
    if huerfanas:
        raise PipelineError("Hay referencias huérfanas en ventas")

    venta_total = float(ventas["venta_neta_pen"].sum())
    margen_total = float(ventas["margen_bruto_pen"].sum())
    checks.append(
        {
            "control": "Venta neta total",
            "ok": abs(venta_total - VENTA_TOTAL_ESPERADA) <= TOLERANCIA,
            "detalle": f"S/ {venta_total:,.2f}",
        }
    )
    checks.append(
        {
            "control": "Margen bruto total",
            "ok": abs(margen_total - MARGEN_TOTAL_ESPERADO) <= TOLERANCIA,
            "detalle": f"S/ {margen_total:,.2f}",
        }
    )
    if not checks[-1]["ok"] or not checks[-2]["ok"]:
        raise PipelineError("Los totales de venta o margen no coinciden con el control")

    fechas_ok = bool(
        ventas["fecha"].between("2024-01-01", "2026-11-30").all()
    )
    importes_ok = bool(
        (ventas["venta_neta_pen"] >= 0).all()
        and (ventas["margen_bruto_pen"] <= ventas["venta_neta_pen"]).all()
        and (ventas["descuento_pct"].between(0, 0.30)).all()
    )
    checks.append(
        {
            "control": "Fechas e importes dentro de regla",
            "ok": fechas_ok and importes_ok,
            "detalle": f"fechas={fechas_ok}, importes={importes_ok}",
        }
    )
    if not (fechas_ok and importes_ok):
        raise PipelineError("Hay fechas o importes fuera de las reglas de calidad")

    return {"checks": checks, "ok": all(c["ok"] for c in checks)}


def cargar_sqlite(
    ventas: pd.DataFrame, clientes: pd.DataFrame, productos: pd.DataFrame
) -> sqlite3.Connection:
    db = OUT / "analytics.db"
    if db.exists():
        db.unlink()
    conn = sqlite3.connect(db)
    try:
        ventas_sql = ventas.copy()
        ventas_sql["fecha"] = ventas_sql["fecha"].dt.strftime("%Y-%m-%d")
        ventas_sql.to_sql("ventas", conn, if_exists="replace", index=False)
        clientes.to_sql("clientes", conn, if_exists="replace", index=False)
        productos.to_sql("productos", conn, if_exists="replace", index=False)
        conn.commit()
    except Exception:
        conn.rollback()
        conn.close()
        raise
    return conn


def transformar(conn: sqlite3.Connection) -> None:
    if not SQL_MART.is_file():
        raise PipelineError(f"No existe el archivo SQL: {SQL_MART}")
    sql = SQL_MART.read_text(encoding="utf-8")
    try:
        conn.executescript(sql)
        conn.commit()
    except sqlite3.Error as exc:
        conn.rollback()
        raise PipelineError(f"Error ejecutando SQL de marts: {exc}") from exc


def exportar(conn: sqlite3.Connection) -> dict[str, int]:
    marts = {
        "kpi_mensual": "SELECT * FROM vw_kpi_mensual ORDER BY periodo",
        "kpi_categoria": "SELECT * FROM vw_kpi_categoria ORDER BY ventas_pen DESC",
        "kpi_cliente": "SELECT * FROM vw_kpi_cliente ORDER BY ranking_ventas",
    }
    filas: dict[str, int] = {}
    for nombre, consulta in marts.items():
        df = pd.read_sql_query(consulta, conn)
        df.to_csv(OUT / f"{nombre}.csv", index=False, encoding="utf-8")
        filas[nombre] = len(df)
    return filas


def main() -> int:
    inicio = time.perf_counter()
    logger = configurar_log()
    logger.info("Inicio del pipeline")
    conn: sqlite3.Connection | None = None

    try:
        ventas, clientes, productos = extraer()
        logger.info(
            "Extraído: %s ventas, %s clientes, %s productos",
            len(ventas), len(clientes), len(productos),
        )
        validacion = validar(ventas, clientes, productos)
        logger.info("Validación correcta: %s controles", len(validacion["checks"]))

        conn = cargar_sqlite(ventas, clientes, productos)
        logger.info("Carga SQLite completada")

        transformar(conn)
        logger.info("Vistas SQL de marts creadas")

        filas = exportar(conn)
        logger.info("Exportado: %s", filas)

        duracion = round(time.perf_counter() - inicio, 2)
        resumen = {
            "timestamp_utc": datetime.now(timezone.utc).isoformat(timespec="seconds"),
            "estado": "ok",
            "duracion_segundos": duracion,
            "filas_entrada": {
                "ventas": len(ventas),
                "clientes": len(clientes),
                "productos": len(productos),
            },
            "controles": validacion["checks"],
            "filas_salida": filas,
            "archivos": [
                "analytics.db",
                "kpi_mensual.csv",
                "kpi_categoria.csv",
                "kpi_cliente.csv",
                "pipeline.log",
            ],
        }
        (OUT / "resumen_ejecucion.json").write_text(
            json.dumps(resumen, ensure_ascii=False, indent=2), encoding="utf-8"
        )
        logger.info("Pipeline finalizado en %.2f s", duracion)
        return 0

    except (PipelineError, FileNotFoundError, pd.errors.ParserError) as exc:
        logger.error("Pipeline detenido: %s", exc)
        return 1
    except Exception as exc:  # noqa: BLE001 - se registra cualquier error inesperado
        logger.exception("Error inesperado: %s", exc)
        return 1
    finally:
        if conn is not None:
            conn.close()


if __name__ == "__main__":
    raise SystemExit(main())
