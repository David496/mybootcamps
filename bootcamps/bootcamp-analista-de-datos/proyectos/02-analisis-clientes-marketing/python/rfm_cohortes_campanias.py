#!/usr/bin/env python3
"""Proyecto 02 · Clientes, RFM, cohortes y campañas.

Genera archivos en proyectos/02-analisis-clientes-marketing/output/.

Uso:
    python proyectos/02-analisis-clientes-marketing/python/rfm_cohortes_campanias.py
"""

from __future__ import annotations

import json
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[3]
RAW = ROOT / "datasets" / "raw"
OUT = Path(__file__).resolve().parents[1] / "output"


def cargar() -> tuple[pd.DataFrame, pd.DataFrame, pd.DataFrame]:
    ventas = pd.read_csv(RAW / "ventas.csv", parse_dates=["fecha"])
    clientes = pd.read_csv(RAW / "clientes.csv", parse_dates=["fecha_alta"])
    campanias = pd.read_csv(
        RAW / "campanias_marketing.csv", parse_dates=["fecha_inicio", "fecha_fin"]
    )
    return ventas, clientes, campanias


def segmento_rfm(row: pd.Series) -> str:
    r, f = row["r_score"], row["f_score"]
    if r >= 4 and f >= 4:
        return "Campeones"
    if r >= 4 and f >= 3:
        return "Leales"
    if r >= 3 and f <= 2:
        return "Nuevos/prometedores"
    if r <= 2 and f >= 4:
        return "En riesgo (valiosos)"
    if r <= 2 and f >= 3:
        return "En riesgo"
    if r <= 2 and f <= 2:
        return "Hibernando"
    return "Necesitan atención"


def calcular_rfm(ventas: pd.DataFrame) -> pd.DataFrame:
    referencia = ventas["fecha"].max() + pd.Timedelta(days=1)
    reciente = ventas[ventas["fecha"] > referencia - pd.Timedelta(days=365)]
    rfm = (
        reciente.groupby("cliente_id")
        .agg(
            ultima_compra=("fecha", "max"),
            frecuencia=("venta_id", "nunique"),
            monetario_pen=("venta_neta_pen", "sum"),
            margen_pen=("margen_bruto_pen", "sum"),
        )
        .reset_index()
    )
    rfm["recencia_dias"] = (referencia - rfm["ultima_compra"]).dt.days
    rfm["r_score"] = pd.qcut(
        rfm["recencia_dias"].rank(method="first"), 5, labels=[5, 4, 3, 2, 1]
    ).astype(int)
    rfm["f_score"] = pd.qcut(
        rfm["frecuencia"].rank(method="first"), 5, labels=[1, 2, 3, 4, 5]
    ).astype(int)
    rfm["m_score"] = pd.qcut(
        rfm["monetario_pen"].rank(method="first"), 5, labels=[1, 2, 3, 4, 5]
    ).astype(int)
    rfm["segmento_rfm"] = rfm.apply(segmento_rfm, axis=1)
    rfm["rfm_codigo"] = (
        rfm["r_score"].astype(str) + rfm["f_score"].astype(str) + rfm["m_score"].astype(str)
    )
    return rfm.sort_values("monetario_pen", ascending=False)


def calcular_cohortes(ventas: pd.DataFrame) -> tuple[pd.DataFrame, pd.DataFrame]:
    primera = ventas.groupby("cliente_id")["fecha"].min().rename("primera_compra")
    v = ventas[["cliente_id", "fecha"]].copy()
    v["primera_compra"] = v["cliente_id"].map(primera)
    v["cohorte"] = v["primera_compra"].dt.to_period("M")
    v["periodo"] = v["fecha"].dt.to_period("M")
    v["mes_vida"] = (
        (v["periodo"].dt.year - v["cohorte"].dt.year) * 12
        + (v["periodo"].dt.month - v["cohorte"].dt.month)
    )

    tamano = (
        v[["cliente_id", "cohorte"]]
        .drop_duplicates()
        .groupby("cohorte")["cliente_id"]
        .nunique()
        .rename("clientes_cohorte")
    )
    activos = (
        v.groupby(["cohorte", "mes_vida"])["cliente_id"]
        .nunique()
        .rename("clientes_activos")
        .reset_index()
    )
    activos["clientes_cohorte"] = activos["cohorte"].map(tamano)
    activos["retencion_pct"] = (
        activos["clientes_activos"] / activos["clientes_cohorte"] * 100
    ).round(1)

    curva = (
        v.groupby("mes_vida")["cliente_id"]
        .nunique()
        .rename("clientes_activos")
        .reset_index()
    )
    curva["clientes_base"] = v["cliente_id"].nunique()
    curva["retencion_pct"] = (
        curva["clientes_activos"] / curva["clientes_base"] * 100
    ).round(1)
    return activos, curva


def calcular_campanias(campanias: pd.DataFrame) -> tuple[pd.DataFrame, dict]:
    df = campanias.copy()
    df["ctr_pct"] = df["clics"] / df["impresiones"] * 100
    df["cpl_pen"] = df["costo_pen"] / df["leads"]
    df["cac_pen"] = df["costo_pen"] / df["conversiones"]
    df["conversion_lead_pct"] = df["conversiones"] / df["leads"] * 100
    df["roas"] = df["ingresos_atribuidos_pen"] / df["costo_pen"]

    canal = (
        df.groupby("canal")
        .agg(
            campanias=("campania_id", "count"),
            impresiones=("impresiones", "sum"),
            clics=("clics", "sum"),
            leads=("leads", "sum"),
            conversiones=("conversiones", "sum"),
            costo_pen=("costo_pen", "sum"),
            ingresos_pen=("ingresos_atribuidos_pen", "sum"),
        )
        .reset_index()
    )
    canal["ctr_pct"] = (canal["clics"] / canal["impresiones"] * 100).round(2)
    canal["cpl_pen"] = (canal["costo_pen"] / canal["leads"]).round(2)
    canal["cac_pen"] = (canal["costo_pen"] / canal["conversiones"]).round(2)
    canal["conversion_lead_pct"] = (
        canal["conversiones"] / canal["leads"] * 100
    ).round(2)
    canal["roas"] = (canal["ingresos_pen"] / canal["costo_pen"]).round(2)
    canal = canal.sort_values("roas", ascending=False).round(2)

    total = {
        "impresiones": int(df["impresiones"].sum()),
        "clics": int(df["clics"].sum()),
        "leads": int(df["leads"].sum()),
        "conversiones": int(df["conversiones"].sum()),
        "costo_pen": round(float(df["costo_pen"].sum()), 2),
        "ingresos_atribuidos_pen": round(float(df["ingresos_atribuidos_pen"].sum()), 2),
        "ctr_pct": round(float(df["clics"].sum() / df["impresiones"].sum() * 100), 2),
        "cpl_pen": round(float(df["costo_pen"].sum() / df["leads"].sum()), 2),
        "cac_pen": round(float(df["costo_pen"].sum() / df["conversiones"].sum()), 2),
        "conversion_lead_pct": round(
            float(df["conversiones"].sum() / df["leads"].sum() * 100), 2
        ),
        "roas": round(
            float(df["ingresos_atribuidos_pen"].sum() / df["costo_pen"].sum()), 2
        ),
    }
    return canal, total


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    ventas, clientes, campanias = cargar()

    rfm = calcular_rfm(ventas)
    cohortes, curva = calcular_cohortes(ventas)
    canal, total_camp = calcular_campanias(campanias)

    resumen_rfm = (
        rfm.groupby("segmento_rfm")
        .agg(
            clientes=("cliente_id", "count"),
            ventas_12m_pen=("monetario_pen", "sum"),
            margen_12m_pen=("margen_pen", "sum"),
            recencia_promedio=("recencia_dias", "mean"),
        )
        .reset_index()
        .sort_values("ventas_12m_pen", ascending=False)
        .round(2)
    )
    resumen_rfm["participacion_pct"] = (
        resumen_rfm["ventas_12m_pen"] / resumen_rfm["ventas_12m_pen"].sum() * 100
    ).round(2)

    en_riesgo = rfm[rfm["segmento_rfm"].isin(["En riesgo", "En riesgo (valiosos)"])]
    referencia = ventas["fecha"].max()
    ultima = ventas.groupby("cliente_id")["fecha"].max()
    inactividad = (referencia - ultima).dt.days

    resumen = {
        "clientes_con_compra": int(ventas["cliente_id"].nunique()),
        "clientes_rfm_12m": int(len(rfm)),
        "ventana_rfm": {
            "desde": (referencia + pd.Timedelta(days=1) - pd.Timedelta(days=365)).strftime("%Y-%m-%d"),
            "hasta": referencia.strftime("%Y-%m-%d"),
        },
        "clientes_en_riesgo": int(len(en_riesgo)),
        "ventas_en_riesgo_12m_pen": round(float(en_riesgo["monetario_pen"].sum()), 2),
        "participacion_riesgo_pct": round(
            float(en_riesgo["monetario_pen"].sum() / rfm["monetario_pen"].sum() * 100), 2
        ),
        "churn_probable_90d": int((inactividad > 90).sum()),
        "churn_probable_90d_pct": round(float((inactividad > 90).mean() * 100), 2),
        "en_riesgo_60d": int((inactividad > 60).sum()),
        "campanias": total_camp,
        "mejor_canal_roas": canal.iloc[0]["canal"],
        "peor_canal_roas": canal.iloc[-1]["canal"],
    }

    rfm.to_csv(OUT / "rfm.csv", index=False, encoding="utf-8")
    cohortes.to_csv(OUT / "cohortes.csv", index=False, encoding="utf-8")
    curva.to_csv(OUT / "curva_retencion.csv", index=False, encoding="utf-8")
    canal.to_csv(OUT / "campanias_por_canal.csv", index=False, encoding="utf-8")
    resumen_rfm.to_csv(OUT / "rfm_resumen.csv", index=False, encoding="utf-8")
    (OUT / "resumen.json").write_text(
        json.dumps(resumen, ensure_ascii=False, indent=2), encoding="utf-8"
    )

    print("Proyecto 02 · Clientes y marketing")
    print(f"Clientes con compra: {resumen['clientes_con_compra']}")
    print(f"Clientes en riesgo: {resumen['clientes_en_riesgo']} "
          f"(S/ {resumen['ventas_en_riesgo_12m_pen']:,.2f}, "
          f"{resumen['participacion_riesgo_pct']:.2f}% del ingreso 12m)")
    print(f"Churn probable >90 días: {resumen['churn_probable_90d']} "
          f"({resumen['churn_probable_90d_pct']:.2f}%)")
    print(f"ROAS global: {total_camp['roas']:.2f} · mejor canal: {resumen['mejor_canal_roas']}")
    print(f"Archivos generados en: {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
