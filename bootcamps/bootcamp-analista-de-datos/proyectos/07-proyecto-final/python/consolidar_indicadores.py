#!/usr/bin/env python3
"""Proyecto 07 · Consolidación del caso final de portafolio.

Calcula los indicadores ejecutivos del caso Andes Retail a partir de los CSV
originales, valida la calidad y genera un paquete de entrega para el portafolio.

Uso:
    python proyectos/07-proyecto-final/python/consolidar_indicadores.py

Salida en proyectos/07-proyecto-final/output/:
    kpi_ejecutivo.json
    puente_ytd_categoria.csv
    scorecard.csv
    prioridades.csv
    resumen_ejecutivo.md
"""

from __future__ import annotations

import json
from pathlib import Path

import pandas as pd

PROJECT = Path(__file__).resolve().parents[1]
ROOT = Path(__file__).resolve().parents[3]
RAW = ROOT / "datasets" / "raw"
OUT = PROJECT / "output"

VENTA_TOTAL_ESPERADA = 40_550_916.45
MARGEN_TOTAL_ESPERADO = 14_007_125.30
TOLERANCIA = 0.05


def pen(valor: float) -> str:
    """Formatea un monto en soles con separadores de Perú."""
    texto = f"{valor:,.2f}"
    return "S/ " + texto.replace(",", "X").replace(".", ",").replace("X", ".")


def pct(valor: float) -> str:
    return f"{valor:.2f} %".replace(".", ",")


def entero(valor: int) -> str:
    return f"{valor:,}".replace(",", ".")


def cargar() -> dict[str, pd.DataFrame]:
    return {
        "ventas": pd.read_csv(RAW / "ventas.csv", parse_dates=["fecha"]),
        "clientes": pd.read_csv(RAW / "clientes.csv", parse_dates=["fecha_alta"]),
        "productos": pd.read_csv(RAW / "productos.csv"),
        "gastos": pd.read_csv(RAW / "gastos.csv", parse_dates=["fecha"]),
        "presupuesto": pd.read_csv(RAW / "presupuesto.csv"),
        "campanias": pd.read_csv(
            RAW / "campanias_marketing.csv", parse_dates=["fecha_inicio", "fecha_fin"]
        ),
        "inventario": pd.read_csv(
            RAW / "inventario_movimientos.csv", parse_dates=["fecha"]
        ),
    }


def calidad(datos: dict[str, pd.DataFrame]) -> dict:
    v = datos["ventas"]
    ppto = datos["presupuesto"]
    gastos = datos["gastos"]
    inv = datos["inventario"]

    gastos_sin_ppto = len(
        gastos.merge(
            ppto, on=["anio", "mes", "area", "cuenta"], how="left"
        ).query("presupuesto_pen.isna()")
    )
    controles = {
        "filas_ventas": len(v),
        "duplicados_venta_linea": int(v.duplicated(["venta_id", "linea"]).sum()),
        "clientes_huerfanos": int(
            (~v["cliente_id"].isin(datos["clientes"]["cliente_id"])).sum()
        ),
        "productos_huerfanos": int(
            (~v["producto_id"].isin(datos["productos"]["producto_id"])).sum()
        ),
        "ventas_negativas": int((v["venta_neta_pen"] < 0).sum()),
        "margen_mayor_que_venta": int(
            (v["margen_bruto_pen"] > v["venta_neta_pen"]).sum()
        ),
        "descuentos_fuera_rango": int((~v["descuento_pct"].between(0, 0.30)).sum()),
        "presupuesto_duplicado": int(
            ppto.duplicated(["anio", "mes", "area", "cuenta"]).sum()
        ),
        "gastos_sin_presupuesto": int(gastos_sin_ppto),
        "fechas_fuera_rango": int(
            (
                ~v["fecha"].between("2024-01-01", "2026-11-30")
            ).sum()
        ),
        "inventario_movimientos": len(inv),
        "inventario_duplicados": int(inv.duplicated(["movimiento_id"]).sum()),
    }
    controles["incidencias_totales"] = (
        controles["duplicados_venta_linea"]
        + controles["clientes_huerfanos"]
        + controles["productos_huerfanos"]
        + controles["ventas_negativas"]
        + controles["margen_mayor_que_venta"]
        + controles["descuentos_fuera_rango"]
        + controles["presupuesto_duplicado"]
        + controles["gastos_sin_presupuesto"]
        + controles["fechas_fuera_rango"]
        + controles["inventario_duplicados"]
    )
    controles["estado"] = "OK" if controles["incidencias_totales"] == 0 else "REVISAR"
    return controles


def kpis_anuales(v: pd.DataFrame) -> pd.DataFrame:
    d = v.copy()
    d["anio"] = d["fecha"].dt.year
    anual = (
        d.groupby("anio")
        .agg(
            ventas_pen=("venta_neta_pen", "sum"),
            margen_pen=("margen_bruto_pen", "sum"),
            ordenes=("venta_id", "nunique"),
            clientes=("cliente_id", "nunique"),
            unidades=("cantidad", "sum"),
        )
        .reset_index()
    )
    anual["margen_pct"] = anual["margen_pen"] / anual["ventas_pen"] * 100
    anual["ticket_promedio_pen"] = anual["ventas_pen"] / anual["ordenes"]
    return anual.round(2)


def puente_ytd(v: pd.DataFrame) -> pd.DataFrame:
    d = v.copy()
    d["anio"] = d["fecha"].dt.year
    d["mes"] = d["fecha"].dt.month
    d = d[(d["mes"] <= 11) & (d["anio"].isin([2025, 2026]))]
    d = d.merge(
        pd.read_csv(RAW / "productos.csv")[["producto_id", "categoria"]],
        on="producto_id",
        how="left",
    )
    tabla = (
        d.pivot_table(
            index="categoria",
            columns="anio",
            values="venta_neta_pen",
            aggfunc="sum",
            fill_value=0,
        )
        .rename(columns={2025: "ytd_2025_pen", 2026: "ytd_2026_pen"})
        .reset_index()
    )
    margen = (
        d.pivot_table(
            index="categoria",
            columns="anio",
            values="margen_bruto_pen",
            aggfunc="sum",
            fill_value=0,
        )
        .rename(columns={2025: "margen_2025_pen", 2026: "margen_2026_pen"})
        .reset_index()
    )
    tabla = tabla.merge(margen, on="categoria", how="left")
    tabla["variacion_pen"] = tabla["ytd_2026_pen"] - tabla["ytd_2025_pen"]
    tabla["variacion_pct"] = (
        tabla["variacion_pen"] / tabla["ytd_2025_pen"].replace(0, pd.NA) * 100
    )
    tabla["participacion_2026_pct"] = (
        tabla["ytd_2026_pen"] / tabla["ytd_2026_pen"].sum() * 100
    )
    tabla["margen_pct"] = tabla["margen_2026_pen"] / tabla["ytd_2026_pen"] * 100
    return tabla.round(2).sort_values("ytd_2026_pen", ascending=False)


def riesgo_clientes(v: pd.DataFrame) -> dict:
    referencia = v["fecha"].max() + pd.Timedelta(days=1)
    reciente = v[v["fecha"] > referencia - pd.Timedelta(days=365)]
    rfm = (
        reciente.groupby("cliente_id")
        .agg(
            ultima_compra=("fecha", "max"),
            frecuencia=("venta_id", "nunique"),
            monetario=("venta_neta_pen", "sum"),
        )
        .reset_index()
    )
    rfm["recencia"] = (referencia - rfm["ultima_compra"]).dt.days
    rfm["r"] = pd.qcut(
        rfm["recencia"].rank(method="first"), 5, labels=[5, 4, 3, 2, 1]
    ).astype(int)
    rfm["f"] = pd.qcut(
        rfm["frecuencia"].rank(method="first"), 5, labels=[1, 2, 3, 4, 5]
    ).astype(int)
    riesgo = rfm[(rfm["r"] <= 2) & (rfm["f"] >= 3)]
    inactividad = (v["fecha"].max() - v.groupby("cliente_id")["fecha"].max()).dt.days
    return {
        "clientes_en_riesgo": int(len(riesgo)),
        "ventas_12m_en_riesgo_pen": round(float(riesgo["monetario"].sum()), 2),
        "participacion_riesgo_pct": round(
            float(riesgo["monetario"].sum() / rfm["monetario"].sum() * 100), 2
        ),
        "clientes_mas_90_dias": int((inactividad > 90).sum()),
        "clientes_mas_60_dias": int((inactividad > 60).sum()),
    }


def marketing(campanias: pd.DataFrame) -> dict:
    total = {
        "costo_pen": round(float(campanias["costo_pen"].sum()), 2),
        "ingresos_pen": round(float(campanias["ingresos_atribuidos_pen"].sum()), 2),
        "leads": int(campanias["leads"].sum()),
        "conversiones": int(campanias["conversiones"].sum()),
        "impresiones": int(campanias["impresiones"].sum()),
        "clics": int(campanias["clics"].sum()),
    }
    total["roas"] = round(total["ingresos_pen"] / total["costo_pen"], 2)
    total["ctr_pct"] = round(total["clics"] / total["impresiones"] * 100, 2)
    total["cpl_pen"] = round(total["costo_pen"] / total["leads"], 2)
    total["cac_pen"] = round(total["costo_pen"] / total["conversiones"], 2)
    total["conversion_lead_pct"] = round(
        total["conversiones"] / total["leads"] * 100, 2
    )

    canal = (
        campanias.groupby("canal")
        .agg(
            costo_pen=("costo_pen", "sum"),
            ingresos_pen=("ingresos_atribuidos_pen", "sum"),
            leads=("leads", "sum"),
            conversiones=("conversiones", "sum"),
        )
        .reset_index()
    )
    canal["roas"] = canal["ingresos_pen"] / canal["costo_pen"]
    canal = canal.sort_values("roas", ascending=False).round(2)
    total["mejor_canal"] = str(canal.iloc[0]["canal"])
    total["mejor_canal_roas"] = float(canal.iloc[0]["roas"])
    total["peor_canal"] = str(canal.iloc[-1]["canal"])
    total["peor_canal_roas"] = float(canal.iloc[-1]["roas"])
    total["por_canal"] = canal.to_dict(orient="records")
    return total


def presupuesto(gastos: pd.DataFrame, ppto: pd.DataFrame) -> dict:
    real = gastos.groupby("area")["monto_pen"].sum()
    plan = ppto.groupby("area")["presupuesto_pen"].sum()
    tabla = pd.concat([real.rename("real"), plan.rename("presupuesto")], axis=1)
    tabla["ejecucion_pct"] = tabla["real"] / tabla["presupuesto"] * 100
    tabla["desviacion"] = tabla["real"] - tabla["presupuesto"]
    tabla = tabla.sort_values("real", ascending=False)
    return {
        "presupuesto_total_pen": round(float(plan.sum()), 2),
        "gasto_total_pen": round(float(real.sum()), 2),
        "ejecucion_pct": round(float(real.sum() / plan.sum() * 100), 2),
        "desviacion_pen": round(float(real.sum() - plan.sum()), 2),
        "por_area": tabla.round(2).reset_index().to_dict(orient="records"),
    }


def inventario(inv: pd.DataFrame, productos: pd.DataFrame) -> dict:
    d = inv.merge(
        productos[["producto_id", "nombre", "categoria"]], on="producto_id", how="left"
    )
    servicios = d[d["categoria"] == "Servicios"]
    fisico = d[d["categoria"] != "Servicios"]
    flujo = (
        fisico.groupby(["producto_id", "nombre", "categoria"])
        .apply(
            lambda x: pd.Series(
                {
                    "entradas": x.loc[x.tipo_movimiento == "Entrada", "cantidad"].sum(),
                    "salidas": x.loc[x.tipo_movimiento == "Salida", "cantidad"].sum(),
                    "ajustes": x.loc[x.tipo_movimiento == "Ajuste", "cantidad"].sum(),
                    "valor_salidas": (
                        x.loc[x.tipo_movimiento == "Salida", "cantidad"]
                        * x.loc[x.tipo_movimiento == "Salida", "costo_unitario_pen"]
                    ).sum(),
                }
            ),
            include_groups=False,
        )
        .reset_index()
    )
    flujo["balance"] = flujo["entradas"] - flujo["salidas"] + flujo["ajustes"]
    total = flujo["valor_salidas"].sum()
    flujo = flujo.sort_values("valor_salidas", ascending=False)
    flujo["acumulado_pct"] = flujo["valor_salidas"].cumsum() / total * 100
    return {
        "movimientos": len(inv),
        "movimientos_servicios": int(len(servicios)),
        "productos_servicio": int(servicios["producto_id"].nunique()),
        "productos_fisicos": int(len(flujo)),
        "productos_balance_negativo": int((flujo["balance"] < 0).sum()),
        "valor_salidas_fisicas_pen": round(float(total), 2),
        "productos_clase_a": int((flujo["acumulado_pct"] <= 80).sum() + 1),
        "participacion_clase_a_pct": round(
            float(
                flujo.loc[flujo["acumulado_pct"] <= 80, "valor_salidas"].sum()
                / total
                * 100
            ),
            2,
        ),
        "advertencia": (
            "Sin stock inicial no se calcula inventario real ni rotación. "
            "Los servicios no deberían tener movimientos físicos."
        ),
    }


def scorecard(k: dict) -> pd.DataFrame:
    filas = [
        {
            "dominio": "Comercial",
            "indicador": "Ventas netas acumuladas",
            "valor": pen(k["ventas"]["total_pen"]),
            "referencia": "S/ 40 550 916,45",
            "lectura": "Base de todos los análisis",
            "estado": "OK",
        },
        {
            "dominio": "Comercial",
            "indicador": "Margen bruto",
            "valor": f"{pen(k['ventas']['margen_pen'])} ({pct(k['ventas']['margen_pct'])})",
            "referencia": "34,5 %",
            "lectura": "Estable; el mix limita la mejora",
            "estado": "OK",
        },
        {
            "dominio": "Comercial",
            "indicador": "Variación YTD 2026 vs 2025",
            "valor": pct(k["ytd"]["variacion_ventas_pct"]),
            "referencia": "0 %",
            "lectura": "Caída de ingreso, no de margen porcentual",
            "estado": "ALERTA",
        },
        {
            "dominio": "Clientes",
            "indicador": "Ventas 12M en riesgo",
            "valor": pen(k["riesgo"]["ventas_12m_en_riesgo_pen"]),
            "referencia": "17 clientes",
            "lectura": "Prioridad de retención",
            "estado": "ALERTA",
        },
        {
            "dominio": "Marketing",
            "indicador": "ROAS global",
            "valor": f"{k['marketing']['roas']:.2f}".replace(".", ","),
            "referencia": "1,92",
            "lectura": "Google y Meta por encima; Email por debajo de 1",
            "estado": "OK",
        },
        {
            "dominio": "Finanzas",
            "indicador": "Ejecución presupuestal",
            "valor": pct(k["presupuesto"]["ejecucion_pct"]),
            "referencia": "100 %",
            "lectura": "Subejecución general; revisar por cuenta",
            "estado": "REVISAR",
        },
        {
            "dominio": "Operaciones",
            "indicador": "Productos con balance negativo",
            "valor": f"{k['inventario']['productos_balance_negativo']} de {k['inventario']['productos_fisicos']}",
            "referencia": "0",
            "lectura": "Falta stock inicial; no es quiebre real",
            "estado": "REVISAR",
        },
        {
            "dominio": "Calidad",
            "indicador": "Incidencias estructurales",
            "valor": str(k["calidad"]["incidencias_totales"]),
            "referencia": "0",
            "lectura": "Integridad correcta; el problema es de calibración",
            "estado": k["calidad"]["estado"],
        },
    ]
    return pd.DataFrame(filas)


def prioridades() -> pd.DataFrame:
    filas = [
        {
            "prioridad": 1,
            "iniciativa": "Plan de retención para 17 clientes en riesgo",
            "impacto": "Alto",
            "esfuerzo": "Medio",
            "horizonte": "60 días",
            "responsable": "Comercial / KAM",
            "kpi": "Retención y ventas 12M de la cartera en riesgo",
        },
        {
            "prioridad": 2,
            "iniciativa": "Reasignar presupuesto de Email/Eventos a Google/Meta",
            "impacto": "Medio",
            "esfuerzo": "Bajo",
            "horizonte": "90 días",
            "responsable": "Marketing",
            "kpi": "ROAS global y CAC",
        },
        {
            "prioridad": 3,
            "iniciativa": "Mejorar mix con Servicios y Mobiliario",
            "impacto": "Alto",
            "esfuerzo": "Alto",
            "horizonte": "2 trimestres",
            "responsable": "Comercial / Producto",
            "kpi": "Margen bruto consolidado",
        },
        {
            "prioridad": 4,
            "iniciativa": "Auditar calibración de gastos y control presupuestal",
            "impacto": "Alto",
            "esfuerzo": "Medio",
            "horizonte": "30 días",
            "responsable": "Finanzas / Datos",
            "kpi": "Resultado operativo coherente",
        },
        {
            "prioridad": 5,
            "iniciativa": "Cargar stock inicial y excluir servicios",
            "impacto": "Medio",
            "esfuerzo": "Medio",
            "horizonte": "45 días",
            "responsable": "Operaciones",
            "kpi": "Productos con balance negativo = 0",
        },
        {
            "prioridad": 6,
            "iniciativa": "Publicar el tablero BI con RLS y 12 controles",
            "impacto": "Alto",
            "esfuerzo": "Medio",
            "horizonte": "30 días",
            "responsable": "BI / Datos",
            "kpi": "Controles OK y usuarios activos",
        },
    ]
    return pd.DataFrame(filas)


def resumen_markdown(k: dict) -> str:
    return f"""# Resumen ejecutivo — Caso final Andes Retail

**Autor:** Analista de datos · **Fecha:** 2026-12-12
**Datos:** sintéticos, semilla `20261212` · **Moneda:** PEN

---

## 1. Qué pasó

La venta neta acumulada es **{pen(k['ventas']['total_pen'])}**, con un margen bruto de **{pen(k['ventas']['margen_pen'])} ({pct(k['ventas']['margen_pct'])})**. En la comparación enero-noviembre, las ventas caen **{pct(abs(k['ytd']['variacion_ventas_pct']))}** y el margen **{pct(abs(k['ytd']['variacion_margen_pct']))}**. El margen porcentual se mantiene: el problema es de volumen y mix, no de rentabilidad unitaria.

**Tecnología** concentra **{pct(k['categorias'][0]['participacion_2026_pct'])}** del ingreso YTD con **{pct(k['categorias'][0]['margen_pct'])}** de margen. **Servicios** y **Mobiliario** tienen márgenes superiores. Lima aporta **{pct(k['geografia']['lima_participacion_pct'])}** del ingreso; el top 20 de clientes concentra **{pct(k['clientes']['top20_participacion_pct'])}**.

## 2. Qué riesgos importan

- **Clientes:** 17 clientes en riesgo representan **{pen(k['riesgo']['ventas_12m_en_riesgo_pen'])} ({pct(k['riesgo']['participacion_riesgo_pct'])})** del ingreso de los últimos 12 meses.
- **Marketing:** el ROAS global es **{str(k['marketing']['roas']).replace('.', ',')}**. Google Ads ({str(k['marketing']['mejor_canal_roas']).replace('.', ',')}) y Meta superan el promedio; Email ({str(k['marketing']['peor_canal_roas']).replace('.', ',')}) y Eventos quedan por debajo.
- **Finanzas:** el gasto real es **{pen(k['presupuesto']['gasto_total_pen'])}** frente a **{pen(k['presupuesto']['presupuesto_total_pen'])}** de presupuesto; ejecución **{pct(k['presupuesto']['ejecucion_pct'])}**.
- **Operaciones:** {k['inventario']['productos_balance_negativo']} de {k['inventario']['productos_fisicos']} productos físicos tienen balance negativo y hay {k['inventario']['movimientos_servicios']} movimientos de servicios. **No se puede calcular stock real** sin inventario inicial.

## 3. Qué hacer

1. **Retener** a los 17 clientes en riesgo con contacto personalizado y seguimiento a 60 días.
2. **Reasignar** 20-30 % del presupuesto de Email/Eventos a Google/Meta y medir incrementalidad.
3. **Mejorar el mix** con paquetes de Servicios y Mobiliario; no competir solo por volumen en Tecnología.
4. **Auditar** la calibración del gasto antes de usar el resultado operativo.
5. **Completar** stock inicial, excluir servicios del inventario y registrar transferencias.
6. **Publicar** el tablero BI con RLS y los 12 controles de calidad.

## 4. Qué no concluir

- El **resultado operativo negativo** es una limitación de calibración del dataset, no una prueba de pérdida real.
- El **balance de inventario negativo** no prueba quiebres: faltan saldos iniciales.
- La **atribución de campañas** es declarada, no experimental.
- Los datos son **sintéticos**; no representan una empresa real.

## 5. Indicadores de control

| Indicador | Valor |
|---|---:|
| Ventas netas | {pen(k['ventas']['total_pen'])} |
| Margen bruto | {pen(k['ventas']['margen_pen'])} |
| Margen % | {pct(k['ventas']['margen_pct'])} |
| Órdenes | {entero(k['ventas']['ordenes'])} |
| Ticket promedio | {pen(k['ventas']['ticket_promedio_pen'])} |
| Clientes | {k['ventas']['clientes']} |
| Ventas YTD 2026 vs 2025 | {pct(k['ytd']['variacion_ventas_pct'])} |
| ROAS | {str(k['marketing']['roas']).replace('.', ',')} |
| Ejecución presupuestal | {pct(k['presupuesto']['ejecucion_pct'])} |
| Incidencias estructurales | {k['calidad']['incidencias_totales']} |

---

**Descargo:** datos simulados con fines educativos. No presentar como análisis real.
"""


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    datos = cargar()
    calidad_datos = calidad(datos)
    anual = kpis_anuales(datos["ventas"])
    puente = puente_ytd(datos["ventas"])
    riesgo = riesgo_clientes(datos["ventas"])
    camp = marketing(datos["campanias"])
    ppto = presupuesto(datos["gastos"], datos["presupuesto"])
    inv = inventario(datos["inventario"], datos["productos"])

    ventas_total = float(datos["ventas"]["venta_neta_pen"].sum())
    margen_total = float(datos["ventas"]["margen_bruto_pen"].sum())
    if abs(ventas_total - VENTA_TOTAL_ESPERADA) > TOLERANCIA:
        raise ValueError("La venta neta no coincide con el control")
    if abs(margen_total - MARGEN_TOTAL_ESPERADO) > TOLERANCIA:
        raise ValueError("El margen bruto no coincide con el control")

    v = datos["ventas"]
    top20 = (
        v.groupby("cliente_id")["venta_neta_pen"].sum().nlargest(20).sum()
        / v["venta_neta_pen"].sum()
        * 100
    )
    top_cliente = v.groupby("cliente_id")["venta_neta_pen"].sum().idxmax()
    top_cliente_monto = v.groupby("cliente_id")["venta_neta_pen"].sum().max()
    lima = (
        v.merge(datos["clientes"], on="cliente_id")
        .query("departamento == 'Lima'")["venta_neta_pen"]
        .sum()
        / v["venta_neta_pen"].sum()
        * 100
    )

    ytd = v.copy()
    ytd["anio"] = ytd["fecha"].dt.year
    ytd["mes"] = ytd["fecha"].dt.month
    ytd = ytd[(ytd["mes"] <= 11) & (ytd["anio"].isin([2025, 2026]))]
    ytd_2025 = ytd[ytd["anio"] == 2025]
    ytd_2026 = ytd[ytd["anio"] == 2026]
    var_ventas = (
        (ytd_2026["venta_neta_pen"].sum() / ytd_2025["venta_neta_pen"].sum() - 1)
        * 100
    )
    var_margen = (
        (ytd_2026["margen_bruto_pen"].sum() / ytd_2025["margen_bruto_pen"].sum() - 1)
        * 100
    )

    k = {
        "meta": {
            "proyecto": "Caso final de portafolio — Andes Retail Perú",
            "fecha_documentacion": "2026-12-12",
            "datos": "sintéticos",
            "semilla": 20261212,
            "moneda": "PEN",
        },
        "ventas": {
            "total_pen": round(ventas_total, 2),
            "margen_pen": round(margen_total, 2),
            "margen_pct": round(margen_total / ventas_total * 100, 2),
            "ordenes": int(v["venta_id"].nunique()),
            "clientes": int(v["cliente_id"].nunique()),
            "unidades": int(v["cantidad"].sum()),
            "ticket_promedio_pen": round(
                float(v.groupby("venta_id")["venta_neta_pen"].sum().mean()), 2
            ),
            "por_anio": anual.to_dict(orient="records"),
        },
        "ytd": {
            "comparacion": "enero-noviembre 2025 vs 2026",
            "ventas_2025_pen": round(float(ytd_2025["venta_neta_pen"].sum()), 2),
            "ventas_2026_pen": round(float(ytd_2026["venta_neta_pen"].sum()), 2),
            "variacion_ventas_pct": round(float(var_ventas), 2),
            "margen_2025_pen": round(float(ytd_2025["margen_bruto_pen"].sum()), 2),
            "margen_2026_pen": round(float(ytd_2026["margen_bruto_pen"].sum()), 2),
            "variacion_margen_pct": round(float(var_margen), 2),
            "ordenes_2025": int(ytd_2025["venta_id"].nunique()),
            "ordenes_2026": int(ytd_2026["venta_id"].nunique()),
        },
        "categorias": puente.to_dict(orient="records"),
        "clientes": {
            "top20_participacion_pct": round(float(top20), 2),
            "top_cliente": str(top_cliente),
            "top_cliente_pen": round(float(top_cliente_monto), 2),
        },
        "geografia": {"lima_participacion_pct": round(float(lima), 2)},
        "riesgo": riesgo,
        "marketing": camp,
        "presupuesto": ppto,
        "inventario": inv,
        "calidad": calidad_datos,
    }

    puente.to_csv(OUT / "puente_ytd_categoria.csv", index=False, encoding="utf-8")
    scorecard(k).to_csv(OUT / "scorecard.csv", index=False, encoding="utf-8")
    prioridades().to_csv(OUT / "prioridades.csv", index=False, encoding="utf-8")
    (OUT / "kpi_ejecutivo.json").write_text(
        json.dumps(k, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    (OUT / "resumen_ejecutivo.md").write_text(
        resumen_markdown(k), encoding="utf-8"
    )

    print("Proyecto 07 · Caso final de portafolio")
    print(f"Ventas: {pen(k['ventas']['total_pen'])} · margen {pct(k['ventas']['margen_pct'])}")
    print(f"YTD 2026 vs 2025: ventas {pct(k['ytd']['variacion_ventas_pct'])} · "
          f"margen {pct(k['ytd']['variacion_margen_pct'])}")
    print(f"Clientes en riesgo: {riesgo['clientes_en_riesgo']} "
          f"({pen(riesgo['ventas_12m_en_riesgo_pen'])})")
    print(f"ROAS: {k['marketing']['roas']} · ejecución presupuestal: "
          f"{pct(k['presupuesto']['ejecucion_pct'])}")
    print(f"Calidad: {calidad_datos['estado']} "
          f"({calidad_datos['incidencias_totales']} incidencias)")
    print(f"Archivos generados en: {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
