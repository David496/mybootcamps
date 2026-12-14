#!/usr/bin/env python3
"""Proyecto 06 · Construcción del modelo BI (esquema estrella).

Genera una base SQLite con dimensiones y hechos, valida la integridad del
modelo y exporta los KPI que alimentan el tablero de Power BI.

Uso:
    python proyectos/06-business-intelligence/python/construir_modelo_bi.py

Salida en proyectos/06-business-intelligence/output/:
    analytics_bi.db
    kpi_mensual.csv
    kpi_categoria.csv
    kpi_canal.csv
    kpi_departamento.csv
    control_modelo.json
"""

from __future__ import annotations

import json
import sqlite3
from pathlib import Path

import pandas as pd

PROJECT = Path(__file__).resolve().parents[1]
ROOT = Path(__file__).resolve().parents[3]
RAW = ROOT / "datasets" / "raw"
OUT = PROJECT / "output"

VENTA_TOTAL_ESPERADA = 40_550_916.45
MARGEN_TOTAL_ESPERADO = 14_007_125.30
TOLERANCIA = 0.05

MESES = {
    1: "Enero", 2: "Febrero", 3: "Marzo", 4: "Abril", 5: "Mayo", 6: "Junio",
    7: "Julio", 8: "Agosto", 9: "Septiembre", 10: "Octubre", 11: "Noviembre",
    12: "Diciembre",
}
DIAS = {
    0: "Lunes", 1: "Martes", 2: "Miércoles", 3: "Jueves",
    4: "Viernes", 5: "Sábado", 6: "Domingo",
}


def cargar() -> dict[str, pd.DataFrame]:
    return {
        "ventas": pd.read_csv(RAW / "ventas.csv", parse_dates=["fecha"]),
        "clientes": pd.read_csv(RAW / "clientes.csv", parse_dates=["fecha_alta"]),
        "productos": pd.read_csv(RAW / "productos.csv"),
        "vendedores": pd.read_csv(RAW / "vendedores.csv", parse_dates=["fecha_ingreso"]),
        "gastos": pd.read_csv(RAW / "gastos.csv", parse_dates=["fecha"]),
        "presupuesto": pd.read_csv(RAW / "presupuesto.csv"),
        "inventario": pd.read_csv(
            RAW / "inventario_movimientos.csv", parse_dates=["fecha"]
        ),
    }


def construir_dimensiones(datos: dict[str, pd.DataFrame]) -> dict[str, pd.DataFrame]:
    fechas = pd.date_range("2024-01-01", "2026-12-31", freq="D")
    dim_tiempo = pd.DataFrame(
        {
            "fecha": fechas.strftime("%Y-%m-%d"),
            "anio": fechas.year,
            "trimestre": fechas.quarter,
            "mes": fechas.month,
            "nombre_mes": [MESES[m] for m in fechas.month],
            "anio_mes": fechas.strftime("%Y-%m"),
            "dia": fechas.day,
            "dia_semana": fechas.day_of_week,
            "nombre_dia": [DIAS[d] for d in fechas.day_of_week],
            "es_fin_semana": (fechas.day_of_week >= 5).astype(int),
        }
    )

    dim_cliente = (
        datos["clientes"]
        .sort_values("cliente_id")
        .reset_index(drop=True)
        .assign(cliente_key=lambda d: d.index + 1)
        [
            [
                "cliente_key", "cliente_id", "nombre", "segmento", "ciudad",
                "departamento", "fecha_alta", "canal_adquisicion",
            ]
        ]
    )

    productos = datos["productos"].sort_values("producto_id").reset_index(drop=True)
    dim_producto = pd.DataFrame(
        {
            "producto_key": productos.index + 1,
            "producto_id": productos["producto_id"],
            "nombre": productos["nombre"],
            "categoria": productos["categoria"],
            "subcategoria": productos["subcategoria"],
            "precio_lista_pen": productos["precio_lista_pen"],
            "costo_unitario_pen": productos["costo_unitario_pen"],
            "proveedor_id": productos["proveedor_id"],
            "tipo": productos["categoria"].map(
                lambda c: "Servicio" if c == "Servicios" else "Físico"
            ),
        }
    )

    vendedores = datos["vendedores"].sort_values("vendedor_id").reset_index(drop=True)
    dim_vendedor = pd.DataFrame(
        {
            "vendedor_key": vendedores.index + 1,
            "vendedor_id": vendedores["vendedor_id"],
            "nombre": vendedores["nombre"],
            "zona": vendedores["zona"],
            "fecha_ingreso": vendedores["fecha_ingreso"],
        }
    )

    canales = sorted(datos["ventas"]["canal"].unique())
    dim_canal = pd.DataFrame(
        {"canal_key": range(1, len(canales) + 1), "canal": canales}
    )

    geo = (
        datos["clientes"][["ciudad", "departamento"]]
        .drop_duplicates()
        .sort_values(["departamento", "ciudad"])
        .reset_index(drop=True)
    )
    dim_geografia = pd.DataFrame(
        {
            "geografia_key": geo.index + 1,
            "ciudad": geo["ciudad"],
            "departamento": geo["departamento"],
        }
    )

    areas = sorted(datos["gastos"]["area"].unique())
    dim_area = pd.DataFrame({"area_key": range(1, len(areas) + 1), "area": areas})
    cuentas = sorted(datos["gastos"]["cuenta"].unique())
    dim_cuenta = pd.DataFrame(
        {"cuenta_key": range(1, len(cuentas) + 1), "cuenta": cuentas}
    )

    return {
        "dim_tiempo": dim_tiempo,
        "dim_cliente": dim_cliente,
        "dim_producto": dim_producto,
        "dim_vendedor": dim_vendedor,
        "dim_canal": dim_canal,
        "dim_geografia": dim_geografia,
        "dim_area": dim_area,
        "dim_cuenta": dim_cuenta,
    }


def construir_hechos(
    datos: dict[str, pd.DataFrame], dims: dict[str, pd.DataFrame]
) -> dict[str, pd.DataFrame]:
    ventas = datos["ventas"].copy()
    ventas = ventas.merge(
        dims["dim_cliente"][["cliente_key", "cliente_id"]], on="cliente_id", how="left"
    )
    ventas = ventas.merge(
        dims["dim_producto"][["producto_key", "producto_id"]], on="producto_id", how="left"
    )
    ventas = ventas.merge(
        dims["dim_vendedor"][["vendedor_key", "vendedor_id"]], on="vendedor_id", how="left"
    )
    ventas = ventas.merge(
        dims["dim_canal"][["canal_key", "canal"]], on="canal", how="left"
    )
    ventas = ventas.merge(
        datos["clientes"][["cliente_id", "ciudad", "departamento"]],
        on="cliente_id",
        how="left",
    )
    ventas = ventas.merge(
        dims["dim_geografia"][["geografia_key", "ciudad", "departamento"]],
        on=["ciudad", "departamento"],
        how="left",
    )
    ventas["fecha"] = ventas["fecha"].dt.strftime("%Y-%m-%d")
    fact_ventas = ventas[
        [
            "venta_id", "linea", "fecha", "cliente_key", "producto_key",
            "vendedor_key", "canal_key", "geografia_key", "cantidad",
            "precio_unitario_pen", "descuento_pct", "costo_unitario_pen",
            "venta_neta_pen", "costo_total_pen", "margen_bruto_pen",
        ]
    ].copy()

    ppto = datos["presupuesto"].copy()
    ppto["fecha"] = pd.to_datetime(
        dict(year=ppto["anio"], month=ppto["mes"], day=1)
    ).dt.strftime("%Y-%m-%d")
    ppto = ppto.merge(dims["dim_area"], on="area", how="left")
    ppto = ppto.merge(dims["dim_cuenta"], on="cuenta", how="left")
    fact_presupuesto = ppto[
        ["anio", "mes", "fecha", "area_key", "cuenta_key", "presupuesto_pen"]
    ].copy()

    gastos = datos["gastos"].copy()
    gastos["fecha"] = gastos["fecha"].dt.strftime("%Y-%m-%d")
    gastos = gastos.merge(dims["dim_area"], on="area", how="left")
    gastos = gastos.merge(dims["dim_cuenta"], on="cuenta", how="left")
    fact_gastos = gastos[
        [
            "gasto_id", "fecha", "anio", "mes", "area_key", "cuenta_key",
            "proveedor", "centro_costo", "monto_pen", "estado",
        ]
    ].copy()

    inv = datos["inventario"].copy()
    inv["fecha"] = inv["fecha"].dt.strftime("%Y-%m-%d")
    inv = inv.merge(
        dims["dim_producto"][["producto_key", "producto_id"]], on="producto_id", how="left"
    )
    inv["valor_movimiento_pen"] = inv["cantidad"] * inv["costo_unitario_pen"]
    fact_inventario = inv[
        [
            "movimiento_id", "fecha", "producto_key", "almacen", "tipo_movimiento",
            "cantidad", "costo_unitario_pen", "valor_movimiento_pen",
        ]
    ].copy()

    return {
        "fact_ventas": fact_ventas,
        "fact_presupuesto": fact_presupuesto,
        "fact_gastos": fact_gastos,
        "fact_inventario": fact_inventario,
    }


def crear_base(
    dims: dict[str, pd.DataFrame], facts: dict[str, pd.DataFrame]
) -> sqlite3.Connection:
    db = OUT / "analytics_bi.db"
    if db.exists():
        db.unlink()
    conn = sqlite3.connect(db)
    dims["dim_tiempo"].to_sql("dim_tiempo", conn, index=False)
    dims["dim_cliente"].assign(
        fecha_alta=dims["dim_cliente"]["fecha_alta"].dt.strftime("%Y-%m-%d")
    ).to_sql("dim_cliente", conn, index=False)
    dims["dim_producto"].to_sql("dim_producto", conn, index=False)
    dims["dim_vendedor"].assign(
        fecha_ingreso=dims["dim_vendedor"]["fecha_ingreso"].dt.strftime("%Y-%m-%d")
    ).to_sql("dim_vendedor", conn, index=False)
    dims["dim_canal"].to_sql("dim_canal", conn, index=False)
    dims["dim_geografia"].to_sql("dim_geografia", conn, index=False)
    dims["dim_area"].to_sql("dim_area", conn, index=False)
    dims["dim_cuenta"].to_sql("dim_cuenta", conn, index=False)
    for nombre, df in facts.items():
        df.to_sql(nombre, conn, index=False)

    conn.executescript(
        """
        CREATE UNIQUE INDEX ux_dim_tiempo ON dim_tiempo (fecha);
        CREATE UNIQUE INDEX ux_dim_cliente ON dim_cliente (cliente_id);
        CREATE UNIQUE INDEX ux_dim_producto ON dim_producto (producto_id);
        CREATE UNIQUE INDEX ux_fact_venta ON fact_ventas (venta_id, linea);
        CREATE INDEX ix_fact_ventas_fecha ON fact_ventas (fecha);
        CREATE INDEX ix_fact_ventas_cliente ON fact_ventas (cliente_key);
        CREATE INDEX ix_fact_ventas_producto ON fact_ventas (producto_key);
        CREATE INDEX ix_fact_gastos_fecha ON fact_gastos (fecha);
        CREATE INDEX ix_fact_inventario_fecha ON fact_inventario (fecha);
        """
    )
    conn.commit()
    return conn


def validar(conn: sqlite3.Connection, dims: dict[str, pd.DataFrame],
            facts: dict[str, pd.DataFrame]) -> dict:
    ventas = pd.read_sql_query("SELECT * FROM fact_ventas", conn)
    clientes = pd.read_sql_query("SELECT * FROM dim_cliente", conn)
    productos = pd.read_sql_query("SELECT * FROM dim_producto", conn)
    tiempo = pd.read_sql_query("SELECT * FROM dim_tiempo", conn)
    gastos = pd.read_sql_query("SELECT * FROM fact_gastos", conn)
    ppto = pd.read_sql_query("SELECT * FROM fact_presupuesto", conn)
    inv = pd.read_sql_query("SELECT * FROM fact_inventario", conn)

    venta_total = float(ventas["venta_neta_pen"].sum())
    margen_total = float(ventas["margen_bruto_pen"].sum())
    fk_clientes = int((~ventas["cliente_key"].isin(clientes["cliente_key"])).sum())
    fk_productos = int((~ventas["producto_key"].isin(productos["producto_key"])).sum())
    fechas = set(ventas["fecha"]) | set(gastos["fecha"]) | set(inv["fecha"]) | set(ppto["fecha"])
    fechas_fuera = len(fechas - set(tiempo["fecha"]))

    checks = [
        {
            "control": "Filas de ventas",
            "valor": len(ventas),
            "esperado": 6500,
            "ok": len(ventas) == 6500,
        },
        {
            "control": "Venta neta total",
            "valor": round(venta_total, 2),
            "esperado": VENTA_TOTAL_ESPERADA,
            "ok": abs(venta_total - VENTA_TOTAL_ESPERADA) <= TOLERANCIA,
        },
        {
            "control": "Margen bruto total",
            "valor": round(margen_total, 2),
            "esperado": MARGEN_TOTAL_ESPERADO,
            "ok": abs(margen_total - MARGEN_TOTAL_ESPERADO) <= TOLERANCIA,
        },
        {
            "control": "Clientes en dimensión",
            "valor": len(clientes),
            "esperado": 80,
            "ok": len(clientes) == 80,
        },
        {
            "control": "Productos en dimensión",
            "valor": len(productos),
            "esperado": 24,
            "ok": len(productos) == 24,
        },
        {
            "control": "Fechas fuera de dim_tiempo",
            "valor": fechas_fuera,
            "esperado": 0,
            "ok": fechas_fuera == 0,
        },
        {
            "control": "FK de cliente huérfanas",
            "valor": fk_clientes,
            "esperado": 0,
            "ok": fk_clientes == 0,
        },
        {
            "control": "FK de producto huérfanas",
            "valor": fk_productos,
            "esperado": 0,
            "ok": fk_productos == 0,
        },
        {
            "control": "Gastos cargados",
            "valor": len(gastos),
            "esperado": 700,
            "ok": len(gastos) == 700,
        },
        {
            "control": "Presupuesto cargado",
            "valor": len(ppto),
            "esperado": 700,
            "ok": len(ppto) == 700,
        },
        {
            "control": "Movimientos de inventario",
            "valor": len(inv),
            "esperado": 1800,
            "ok": len(inv) == 1800,
        },
        {
            "control": "Duplicados venta + línea",
            "valor": int(ventas.duplicated(["venta_id", "linea"]).sum()),
            "esperado": 0,
            "ok": int(ventas.duplicated(["venta_id", "linea"]).sum()) == 0,
        },
    ]

    if any(not c["ok"] for c in checks):
        fallidos = [c["control"] for c in checks if not c["ok"]]
        raise ValueError(f"Controles fallidos: {fallidos}")

    return {
        "estado": "ok",
        "checks": checks,
        "dimensiones": {
            "dim_tiempo": len(tiempo),
            "dim_cliente": len(clientes),
            "dim_producto": len(productos),
            "dim_vendedor": len(dims["dim_vendedor"]),
            "dim_canal": len(dims["dim_canal"]),
            "dim_geografia": len(dims["dim_geografia"]),
            "dim_area": len(dims["dim_area"]),
            "dim_cuenta": len(dims["dim_cuenta"]),
        },
        "hechos": {
            "fact_ventas": len(ventas),
            "fact_presupuesto": len(ppto),
            "fact_gastos": len(gastos),
            "fact_inventario": len(inv),
        },
        "fecha_min": min(fechas),
        "fecha_max": max(fechas),
        "venta_neta_total_pen": round(venta_total, 2),
        "margen_bruto_total_pen": round(margen_total, 2),
        "margen_bruto_pct": round(margen_total / venta_total * 100, 2),
    }


def exportar_kpis(conn: sqlite3.Connection) -> dict[str, pd.DataFrame]:
    mensual = pd.read_sql_query(
        """
        SELECT t.anio_mes AS periodo,
               COUNT(DISTINCT v.venta_id) AS ordenes,
               COUNT(DISTINCT v.cliente_key) AS clientes,
               SUM(v.cantidad) AS unidades,
               ROUND(SUM(v.venta_neta_pen), 2) AS ventas_pen,
               ROUND(SUM(v.margen_bruto_pen), 2) AS margen_pen,
               ROUND(SUM(v.margen_bruto_pen)
                     / NULLIF(SUM(v.venta_neta_pen), 0) * 100, 2) AS margen_pct,
               ROUND(SUM(v.venta_neta_pen)
                     / NULLIF(COUNT(DISTINCT v.venta_id), 0), 2) AS ticket_promedio_pen
        FROM fact_ventas v
        JOIN dim_tiempo t ON t.fecha = v.fecha
        GROUP BY t.anio_mes
        ORDER BY t.anio_mes
        """,
        conn,
    )

    categoria = pd.read_sql_query(
        """
        SELECT p.categoria,
               COUNT(DISTINCT v.venta_id) AS ordenes,
               SUM(v.cantidad) AS unidades,
               ROUND(SUM(v.venta_neta_pen), 2) AS ventas_pen,
               ROUND(SUM(v.margen_bruto_pen), 2) AS margen_pen,
               ROUND(SUM(v.margen_bruto_pen)
                     / NULLIF(SUM(v.venta_neta_pen), 0) * 100, 2) AS margen_pct,
               ROUND(SUM(v.venta_neta_pen)
                     / SUM(SUM(v.venta_neta_pen)) OVER () * 100, 2) AS participacion_pct
        FROM fact_ventas v
        JOIN dim_producto p ON p.producto_key = v.producto_key
        GROUP BY p.categoria
        ORDER BY ventas_pen DESC
        """,
        conn,
    )

    canal = pd.read_sql_query(
        """
        SELECT c.canal,
               COUNT(DISTINCT v.venta_id) AS ordenes,
               ROUND(SUM(v.venta_neta_pen), 2) AS ventas_pen,
               ROUND(SUM(v.margen_bruto_pen), 2) AS margen_pen,
               ROUND(SUM(v.margen_bruto_pen)
                     / NULLIF(SUM(v.venta_neta_pen), 0) * 100, 2) AS margen_pct,
               ROUND(SUM(v.venta_neta_pen)
                     / SUM(SUM(v.venta_neta_pen)) OVER () * 100, 2) AS participacion_pct
        FROM fact_ventas v
        JOIN dim_canal c ON c.canal_key = v.canal_key
        GROUP BY c.canal
        ORDER BY ventas_pen DESC
        """,
        conn,
    )

    departamento = pd.read_sql_query(
        """
        SELECT g.departamento,
               COUNT(DISTINCT v.venta_id) AS ordenes,
               COUNT(DISTINCT v.cliente_key) AS clientes,
               ROUND(SUM(v.venta_neta_pen), 2) AS ventas_pen,
               ROUND(SUM(v.margen_bruto_pen), 2) AS margen_pen,
               ROUND(SUM(v.margen_bruto_pen)
                     / NULLIF(SUM(v.venta_neta_pen), 0) * 100, 2) AS margen_pct,
               ROUND(SUM(v.venta_neta_pen)
                     / SUM(SUM(v.venta_neta_pen)) OVER () * 100, 2) AS participacion_pct
        FROM fact_ventas v
        JOIN dim_geografia g ON g.geografia_key = v.geografia_key
        GROUP BY g.departamento
        ORDER BY ventas_pen DESC
        """,
        conn,
    )

    export = {
        "kpi_mensual": mensual,
        "kpi_categoria": categoria,
        "kpi_canal": canal,
        "kpi_departamento": departamento,
    }
    for nombre, df in export.items():
        df.to_csv(OUT / f"{nombre}.csv", index=False, encoding="utf-8")
    return export


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    datos = cargar()
    dims = construir_dimensiones(datos)
    facts = construir_hechos(datos, dims)
    conn = crear_base(dims, facts)
    try:
        control = validar(conn, dims, facts)
        kpis = exportar_kpis(conn)
    finally:
        conn.close()

    control["archivos"] = [
        "analytics_bi.db",
        "kpi_mensual.csv",
        "kpi_categoria.csv",
        "kpi_canal.csv",
        "kpi_departamento.csv",
        "control_modelo.json",
    ]
    (OUT / "control_modelo.json").write_text(
        json.dumps(control, ensure_ascii=False, indent=2), encoding="utf-8"
    )

    print("Proyecto 06 · Modelo BI")
    print(f"Dimensiones: {control['dimensiones']}")
    print(f"Hechos: {control['hechos']}")
    print(f"Ventas: S/ {control['venta_neta_total_pen']:,.2f} · "
          f"margen {control['margen_bruto_pct']:.2f}%")
    print(f"Periodo: {control['fecha_min']} a {control['fecha_max']}")
    print(f"Controles: {sum(c['ok'] for c in control['checks'])}/"
          f"{len(control['checks'])} correctos")
    print(f"KPI exportados: {', '.join(kpis)}")
    print(f"Base y salidas en: {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
