#!/usr/bin/env python3
"""Proyecto 01 · Análisis comercial.

Lee los CSV sintéticos, valida integridad y calcula KPIs comerciales.
Genera archivos en proyectos/01-analisis-comercial/output/.

Uso:
    python proyectos/01-analisis-comercial/python/analisis_comercial.py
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


def cargar_datos() -> tuple[pd.DataFrame, pd.DataFrame, pd.DataFrame]:
    ventas = pd.read_csv(RAW / "ventas.csv", parse_dates=["fecha"])
    clientes = pd.read_csv(RAW / "clientes.csv", parse_dates=["fecha_alta"])
    productos = pd.read_csv(RAW / "productos.csv")
    return ventas, clientes, productos


def validar(ventas: pd.DataFrame, clientes: pd.DataFrame, productos: pd.DataFrame) -> dict:
    duplicados = int(ventas.duplicated(subset=["venta_id", "linea"]).sum())
    venta_total = float(ventas["venta_neta_pen"].sum())
    margen_total = float(ventas["margen_bruto_pen"].sum())
    clientes_sin_maestro = int((~ventas["cliente_id"].isin(clientes["cliente_id"])).sum())
    productos_sin_maestro = int((~ventas["producto_id"].isin(productos["producto_id"])).sum())
    fechas_fuera = int(
        ((ventas["fecha"] < "2024-01-01") | (ventas["fecha"] > "2026-11-30")).sum()
    )
    descuentos_fuera = int(
        ((ventas["descuento_pct"] < 0) | (ventas["descuento_pct"] > 0.30)).sum()
    )

    if duplicados:
        raise ValueError(f"Hay {duplicados} duplicados en venta_id + linea")
    if clientes_sin_maestro or productos_sin_maestro:
        raise ValueError("Hay referencias huérfanas en ventas")
    if abs(venta_total - VENTA_TOTAL_ESPERADA) > TOLERANCIA:
        raise ValueError(f"Venta total {venta_total:,.2f} no coincide con el control")
    if abs(margen_total - MARGEN_TOTAL_ESPERADO) > TOLERANCIA:
        raise ValueError(f"Margen total {margen_total:,.2f} no coincide con el control")

    return {
        "filas": int(len(ventas)),
        "duplicados_venta_linea": duplicados,
        "clientes_sin_maestro": clientes_sin_maestro,
        "productos_sin_maestro": productos_sin_maestro,
        "fechas_fuera_periodo": fechas_fuera,
        "descuentos_fuera_rango": descuentos_fuera,
        "venta_neta_total_pen": round(venta_total, 2),
        "margen_bruto_total_pen": round(margen_total, 2),
        "margen_total_pct": round(margen_total / venta_total * 100, 2),
    }


def construir_analisis(ventas: pd.DataFrame, clientes: pd.DataFrame, productos: pd.DataFrame) -> dict:
    df = ventas.merge(
        clientes[["cliente_id", "segmento", "departamento"]], on="cliente_id", how="left"
    ).merge(
        productos[["producto_id", "nombre", "categoria"]], on="producto_id", how="left"
    )
    df["anio"] = df["fecha"].dt.year
    df["mes"] = df["fecha"].dt.month

    anual = (
        df.groupby("anio")
        .agg(
            ordenes=("venta_id", "nunique"),
            clientes=("cliente_id", "nunique"),
            unidades=("cantidad", "sum"),
            ventas_pen=("venta_neta_pen", "sum"),
            margen_pen=("margen_bruto_pen", "sum"),
            descuento_promedio=("descuento_pct", "mean"),
        )
        .reset_index()
    )
    anual["ticket_promedio_pen"] = anual["ventas_pen"] / anual["ordenes"]
    anual["margen_pct"] = anual["margen_pen"] / anual["ventas_pen"] * 100
    anual["descuento_promedio_pct"] = anual["descuento_promedio"] * 100
    anual = anual.drop(columns="descuento_promedio").round(2)

    ytd = df[df["mes"] <= 11]
    ytd = (
        ytd.groupby("anio")
        .agg(
            ordenes=("venta_id", "nunique"),
            clientes=("cliente_id", "nunique"),
            ventas_pen=("venta_neta_pen", "sum"),
            margen_pen=("margen_bruto_pen", "sum"),
        )
        .reset_index()
    )
    ytd["margen_pct"] = ytd["margen_pen"] / ytd["ventas_pen"] * 100
    ytd["ticket_promedio_pen"] = ytd["ventas_pen"] / ytd["ordenes"]
    ytd = ytd.round(2)

    categoria = (
        df[df["anio"] == 2026]
        .groupby("categoria")
        .agg(
            ventas_pen=("venta_neta_pen", "sum"),
            margen_pen=("margen_bruto_pen", "sum"),
            unidades=("cantidad", "sum"),
        )
        .reset_index()
    )
    categoria["margen_pct"] = categoria["margen_pen"] / categoria["ventas_pen"] * 100
    categoria["participacion_pct"] = (
        categoria["ventas_pen"] / categoria["ventas_pen"].sum() * 100
    )
    categoria = categoria.sort_values("ventas_pen", ascending=False).round(2)

    canal = (
        df.groupby("canal")
        .agg(
            ordenes=("venta_id", "nunique"),
            clientes=("cliente_id", "nunique"),
            ventas_pen=("venta_neta_pen", "sum"),
            margen_pen=("margen_bruto_pen", "sum"),
        )
        .reset_index()
    )
    canal["margen_pct"] = canal["margen_pen"] / canal["ventas_pen"] * 100
    canal["participacion_pct"] = canal["ventas_pen"] / canal["ventas_pen"].sum() * 100
    canal = canal.sort_values("ventas_pen", ascending=False).round(2)

    clientes_kpi = (
        df.groupby("cliente_id")
        .agg(ventas_pen=("venta_neta_pen", "sum"), margen_pen=("margen_bruto_pen", "sum"))
        .sort_values("ventas_pen", ascending=False)
    )
    top20_ventas = clientes_kpi.head(20)["ventas_pen"].sum() / clientes_kpi["ventas_pen"].sum() * 100
    top20_margen = clientes_kpi.head(20)["margen_pen"].sum() / clientes_kpi["margen_pen"].sum() * 100

    resumen = {
        "periodo": {
            "desde": df["fecha"].min().strftime("%Y-%m-%d"),
            "hasta": df["fecha"].max().strftime("%Y-%m-%d"),
        },
        "ventas_totales_pen": round(float(df["venta_neta_pen"].sum()), 2),
        "margen_total_pen": round(float(df["margen_bruto_pen"].sum()), 2),
        "margen_total_pct": round(
            float(df["margen_bruto_pen"].sum() / df["venta_neta_pen"].sum() * 100), 2
        ),
        "variacion_ytd_ventas_pct": round(
            float(
                (ytd.loc[ytd.anio == 2026, "ventas_pen"].iloc[0]
                 / ytd.loc[ytd.anio == 2025, "ventas_pen"].iloc[0] - 1) * 100
            ),
            2,
        ),
        "variacion_ytd_margen_pct": round(
            float(
                (ytd.loc[ytd.anio == 2026, "margen_pen"].iloc[0]
                 / ytd.loc[ytd.anio == 2025, "margen_pen"].iloc[0] - 1) * 100
            ),
            2,
        ),
        "top20_participacion_ventas_pct": round(float(top20_ventas), 2),
        "top20_participacion_margen_pct": round(float(top20_margen), 2),
    }
    return {
        "resumen": resumen,
        "anual": anual,
        "ytd": ytd,
        "categoria": categoria,
        "canal": canal,
    }


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    ventas, clientes, productos = cargar_datos()
    control = validar(ventas, clientes, productos)
    data = construir_analisis(ventas, clientes, productos)

    data["anual"].to_csv(OUT / "kpis_anuales.csv", index=False, encoding="utf-8")
    data["categoria"].to_csv(OUT / "kpis_categoria_2026.csv", index=False, encoding="utf-8")
    data["canal"].to_csv(OUT / "kpis_canal.csv", index=False, encoding="utf-8")
    (OUT / "control_calidad.json").write_text(
        json.dumps(control, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    (OUT / "resumen.json").write_text(
        json.dumps(data["resumen"], ensure_ascii=False, indent=2), encoding="utf-8"
    )

    print("Proyecto 01 · Análisis comercial")
    print(f"Periodo: {data['resumen']['periodo']['desde']} a {data['resumen']['periodo']['hasta']}")
    print(f"Ventas: S/ {data['resumen']['ventas_totales_pen']:,.2f}")
    print(f"Margen: S/ {data['resumen']['margen_total_pen']:,.2f} "
          f"({data['resumen']['margen_total_pct']:.2f}%)")
    print(f"Variación YTD ventas: {data['resumen']['variacion_ytd_ventas_pct']:.2f}%")
    print(f"Top 20 clientes: {data['resumen']['top20_participacion_ventas_pct']:.2f}% de ventas")
    print(f"Archivos generados en: {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
