#!/usr/bin/env python3
"""Proyecto 03 · Análisis financiero y control presupuestal.

Genera archivos en proyectos/03-analisis-financiero/output/.

Uso:
    python proyectos/03-analisis-financiero/python/analisis_financiero.py
"""

from __future__ import annotations

import json
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[3]
RAW = ROOT / "datasets" / "raw"
OUT = Path(__file__).resolve().parents[1] / "output"

VENTA_TOTAL_ESPERADA = 40_550_916.45
MARGEN_TOTAL_ESPERADO = 14_007_125.30
TOLERANCIA = 0.05


def cargar() -> tuple[pd.DataFrame, pd.DataFrame, pd.DataFrame, pd.DataFrame]:
    ventas = pd.read_csv(RAW / "ventas.csv", parse_dates=["fecha"])
    gastos = pd.read_csv(RAW / "gastos.csv", parse_dates=["fecha"])
    presupuesto = pd.read_csv(RAW / "presupuesto.csv")
    productos = pd.read_csv(RAW / "productos.csv")
    return ventas, gastos, presupuesto, productos


def validar(
    ventas: pd.DataFrame,
    gastos: pd.DataFrame,
    presupuesto: pd.DataFrame,
    productos: pd.DataFrame,
) -> dict:
    venta_total = float(ventas["venta_neta_pen"].sum())
    margen_total = float(ventas["margen_bruto_pen"].sum())
    if abs(venta_total - VENTA_TOTAL_ESPERADA) > TOLERANCIA:
        raise ValueError("La venta neta no coincide con el total de control")
    if abs(margen_total - MARGEN_TOTAL_ESPERADO) > TOLERANCIA:
        raise ValueError("El margen bruto no coincide con el total de control")

    duplicados_ventas = int(ventas.duplicated(["venta_id", "linea"]).sum())
    duplicados_ppto = int(presupuesto.duplicated(["anio", "mes", "area", "cuenta"]).sum())
    gastos_sin_ppto = int(
        len(
            gastos.merge(
                presupuesto, on=["anio", "mes", "area", "cuenta"], how="left"
            ).query("presupuesto_pen.isna()")
        )
    )
    gastos_negativos = int((gastos["monto_pen"] <= 0).sum())
    productos_sin_maestro = int((~ventas["producto_id"].isin(productos["producto_id"])).sum())

    return {
        "filas_ventas": int(len(ventas)),
        "filas_gastos": int(len(gastos)),
        "filas_presupuesto": int(len(presupuesto)),
        "duplicados_venta_linea": duplicados_ventas,
        "duplicados_presupuesto": duplicados_ppto,
        "gastos_sin_presupuesto": gastos_sin_ppto,
        "gastos_no_positivos": gastos_negativos,
        "productos_sin_maestro": productos_sin_maestro,
        "venta_neta_total_pen": round(venta_total, 2),
        "margen_bruto_total_pen": round(margen_total, 2),
    }


def calcular(
    ventas: pd.DataFrame,
    gastos: pd.DataFrame,
    presupuesto: pd.DataFrame,
    productos: pd.DataFrame,
) -> tuple[pd.DataFrame, pd.DataFrame, pd.DataFrame, dict]:
    v = ventas.copy()
    v["anio"] = v["fecha"].dt.year

    pl = (
        v.groupby("anio")
        .agg(
            ingresos_pen=("venta_neta_pen", "sum"),
            costo_ventas_pen=("costo_total_pen", "sum"),
            margen_bruto_pen=("margen_bruto_pen", "sum"),
        )
        .reset_index()
    )
    gasto_anual = (
        gastos.groupby("anio")["monto_pen"].sum().rename("gastos_operativos_pen").reset_index()
    )
    pl = pl.merge(gasto_anual, on="anio", how="left")
    pl["resultado_operativo_pen"] = (
        pl["margen_bruto_pen"] - pl["gastos_operativos_pen"]
    )
    pl["margen_bruto_pct"] = pl["margen_bruto_pen"] / pl["ingresos_pen"] * 100
    pl["opex_pct_ventas"] = pl["gastos_operativos_pen"] / pl["ingresos_pen"] * 100
    pl["resultado_operativo_pct"] = (
        pl["resultado_operativo_pen"] / pl["ingresos_pen"] * 100
    )
    pl = pl.round(2)

    real = (
        gastos.groupby(["anio", "area"])["monto_pen"].sum().rename("real_pen").reset_index()
    )
    ppto = (
        presupuesto.groupby(["anio", "area"])["presupuesto_pen"]
        .sum()
        .rename("presupuesto_pen")
        .reset_index()
    )
    area = real.merge(ppto, on=["anio", "area"], how="outer").fillna(0)
    area["desviacion_pen"] = area["real_pen"] - area["presupuesto_pen"]
    area["ejecucion_pct"] = area["real_pen"] / area["presupuesto_pen"] * 100
    area = area.round(2).sort_values(["anio", "real_pen"], ascending=[True, False])

    por_area = (
        area.groupby("area")
        .agg(
            real_pen=("real_pen", "sum"),
            presupuesto_pen=("presupuesto_pen", "sum"),
            desviacion_pen=("desviacion_pen", "sum"),
        )
        .reset_index()
    )
    por_area["ejecucion_pct"] = (
        por_area["real_pen"] / por_area["presupuesto_pen"] * 100
    ).round(2)
    por_area = por_area.sort_values("real_pen", ascending=False)

    cat = (
        v.merge(productos[["producto_id", "categoria"]], on="producto_id", how="left")
        .groupby(["anio", "categoria"])
        .agg(
            ingresos_pen=("venta_neta_pen", "sum"),
            margen_bruto_pen=("margen_bruto_pen", "sum"),
        )
        .reset_index()
    )
    cat["margen_pct"] = (cat["margen_bruto_pen"] / cat["ingresos_pen"] * 100).round(2)
    cat = cat.sort_values(["anio", "ingresos_pen"], ascending=[True, False])

    total_ingresos = float(pl["ingresos_pen"].sum())
    total_margen = float(pl["margen_bruto_pen"].sum())
    total_gastos = float(pl["gastos_operativos_pen"].sum())
    total_ppto = float(presupuesto["presupuesto_pen"].sum())
    resultado = total_margen - total_gastos

    resumen = {
        "ingresos_pen": round(total_ingresos, 2),
        "margen_bruto_pen": round(total_margen, 2),
        "margen_bruto_pct": round(total_margen / total_ingresos * 100, 2),
        "gastos_operativos_pen": round(total_gastos, 2),
        "presupuesto_pen": round(total_ppto, 2),
        "ejecucion_presupuestal_pct": round(total_gastos / total_ppto * 100, 2),
        "ahorro_vs_presupuesto_pen": round(total_ppto - total_gastos, 2),
        "resultado_operativo_pen": round(resultado, 2),
        "advertencia": (
            "El resultado operativo es negativo porque el gasto sintético no está "
            "calibrado con la escala del margen bruto. No debe interpretarse como "
            "una conclusión de rentabilidad de una empresa real."
        ),
        "cuentas_top": (
            gastos.groupby("cuenta")["monto_pen"].sum().sort_values(ascending=False).head(5).round(2).to_dict()
        ),
    }
    return pl, area, cat, por_area, resumen


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    ventas, gastos, presupuesto, productos = cargar()
    control = validar(ventas, gastos, presupuesto, productos)
    pl, area, cat, por_area, resumen = calcular(
        ventas, gastos, presupuesto, productos
    )

    pl.to_csv(OUT / "pl_anual.csv", index=False, encoding="utf-8")
    area.to_csv(OUT / "presupuesto_area.csv", index=False, encoding="utf-8")
    por_area.to_csv(OUT / "presupuesto_area_total.csv", index=False, encoding="utf-8")
    cat.to_csv(OUT / "margen_categoria.csv", index=False, encoding="utf-8")
    (OUT / "control_calidad.json").write_text(
        json.dumps(control, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    (OUT / "resumen.json").write_text(
        json.dumps(resumen, ensure_ascii=False, indent=2), encoding="utf-8"
    )

    print("Proyecto 03 · Análisis financiero")
    print(f"Ingresos: S/ {resumen['ingresos_pen']:,.2f}")
    print(f"Margen bruto: S/ {resumen['margen_bruto_pen']:,.2f} "
          f"({resumen['margen_bruto_pct']:.2f}%)")
    print(f"Gastos: S/ {resumen['gastos_operativos_pen']:,.2f} · "
          f"ejecución {resumen['ejecucion_presupuestal_pct']:.2f}%")
    print(f"Resultado operativo calculado: S/ {resumen['resultado_operativo_pen']:,.2f}")
    print("ADVERTENCIA: resultado no interpretable por calibración del dataset sintético.")
    print(f"Archivos generados en: {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
