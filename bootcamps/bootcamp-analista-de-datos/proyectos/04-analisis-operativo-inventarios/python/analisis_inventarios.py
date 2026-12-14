#!/usr/bin/env python3
"""Proyecto 04 · Análisis operativo e inventarios.

Genera archivos en proyectos/04-analisis-operativo-inventarios/output/.

Uso:
    python proyectos/04-analisis-operativo-inventarios/python/analisis_inventarios.py
"""

from __future__ import annotations

import json
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[3]
RAW = ROOT / "datasets" / "raw"
OUT = Path(__file__).resolve().parents[1] / "output"


def cargar() -> tuple[pd.DataFrame, pd.DataFrame, pd.DataFrame]:
    movimientos = pd.read_csv(
        RAW / "inventario_movimientos.csv", parse_dates=["fecha"]
    )
    productos = pd.read_csv(RAW / "productos.csv")
    proveedores = pd.read_csv(RAW / "proveedores.csv")
    return movimientos, productos, proveedores


def construir_flujo(
    movimientos: pd.DataFrame, productos: pd.DataFrame, proveedores: pd.DataFrame
) -> pd.DataFrame:
    mov = movimientos.merge(
        productos[
            ["producto_id", "nombre", "categoria", "proveedor_id", "costo_unitario_pen"]
        ].rename(
            columns={
                "costo_unitario_pen": "costo_maestro",
                "nombre": "producto",
                "proveedor_id": "proveedor_producto",
            }
        ),
        on="producto_id",
        how="left",
    )
    mov["valor_movimiento"] = mov["cantidad"] * mov["costo_unitario_pen"]

    flujo = (
        mov.groupby(["producto_id", "producto", "categoria"], dropna=False)
        .apply(
            lambda d: pd.Series(
                {
                    "entradas": d.loc[d.tipo_movimiento == "Entrada", "cantidad"].sum(),
                    "salidas": d.loc[d.tipo_movimiento == "Salida", "cantidad"].sum(),
                    "ajustes": d.loc[d.tipo_movimiento == "Ajuste", "cantidad"].sum(),
                    "movimientos": len(d),
                    "valor_salidas_pen": d.loc[
                        d.tipo_movimiento == "Salida", "valor_movimiento"
                    ].sum(),
                }
            ),
            include_groups=False,
        )
        .reset_index()
    )
    flujo["balance_movimientos"] = flujo["entradas"] - flujo["salidas"] + flujo["ajustes"]
    flujo = flujo.merge(
        productos[["producto_id", "proveedor_id"]], on="producto_id", how="left"
    ).merge(
        proveedores[["proveedor_id", "lead_time_dias"]],
        on="proveedor_id",
        how="left",
    )
    return mov, flujo


def clasificar_abc(flujo: pd.DataFrame) -> pd.DataFrame:
    abc = flujo[
        (flujo["categoria"] != "Servicios") & (flujo["valor_salidas_pen"] > 0)
    ].copy()
    abc = abc.sort_values("valor_salidas_pen", ascending=False)
    abc["participacion_pct"] = abc["valor_salidas_pen"] / abc["valor_salidas_pen"].sum() * 100
    abc["acumulado_pct"] = abc["participacion_pct"].cumsum()
    abc["clase_abc"] = abc["acumulado_pct"].apply(
        lambda x: "A" if x <= 80 else ("B" if x <= 95 else "C")
    )
    return abc.round(2)


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    movimientos, productos, proveedores = cargar()
    mov, flujo = construir_flujo(movimientos, productos, proveedores)
    abc = clasificar_abc(flujo)

    dias = (movimientos["fecha"].max() - movimientos["fecha"].min()).days + 1
    flujo["demanda_diaria"] = flujo["salidas"] / dias
    flujo["punto_reorden_sugerido"] = (
        flujo["demanda_diaria"] * flujo["lead_time_dias"] * 1.5
    ).round(0)
    flujo["situacion"] = "No aplica: servicio"
    fisico = flujo["categoria"] != "Servicios"
    flujo.loc[fisico & (flujo["balance_movimientos"] < 0), "situacion"] = (
        "Revisar: balance negativo"
    )
    flujo.loc[
        fisico
        & (flujo["balance_movimientos"] >= 0)
        & (flujo["balance_movimientos"] < flujo["punto_reorden_sugerido"]),
        "situacion",
    ] = "Reponer"
    flujo.loc[
        fisico
        & (flujo["balance_movimientos"] >= 0)
        & (flujo["balance_movimientos"] >= flujo["punto_reorden_sugerido"]),
        "situacion",
    ] = "Cobertura suficiente (aparente)"

    servicios = mov[mov["categoria"] == "Servicios"]
    fisicos = flujo[flujo["categoria"] != "Servicios"]

    control = {
        "movimientos_totales": int(len(movimientos)),
        "entradas": int(mov.loc[mov.tipo_movimiento == "Entrada", "cantidad"].sum()),
        "salidas": int(mov.loc[mov.tipo_movimiento == "Salida", "cantidad"].sum()),
        "ajustes": int(mov.loc[mov.tipo_movimiento == "Ajuste", "cantidad"].sum()),
        "movimientos_servicios": int(len(servicios)),
        "productos_servicio": int(servicios["producto_id"].nunique()),
        "productos_fisicos": int(len(fisicos)),
        "productos_balance_negativo": int((fisicos["balance_movimientos"] < 0).sum()),
        "ajustes_negativos": int(
            mov[(mov.tipo_movimiento == "Ajuste") & (mov.cantidad < 0)]["cantidad"].sum()
        ),
        "ajustes_positivos": int(
            mov[(mov.tipo_movimiento == "Ajuste") & (mov.cantidad > 0)]["cantidad"].sum()
        ),
        "dias_periodo": int(dias),
        "valor_salidas_fisicas_pen": round(
            float(fisicos["valor_salidas_pen"].sum()), 2
        ),
        "costo_coincide_maestro": bool(
            (
                abs(mov["costo_unitario_pen"] - mov["costo_maestro"]) <= 1
            ).all()
        ),
        "advertencia": (
            "Sin stock inicial no se puede calcular inventario real ni rotación. "
            "El balance de movimientos negativo en 12 de 20 productos físicos "
            "evidencia que falta la apertura o hay movimientos no registrados."
        ),
    }

    resumen = {
        "productos_a": int((abc["clase_abc"] == "A").sum()),
        "participacion_a_pct": round(
            float(abc.loc[abc["clase_abc"] == "A", "valor_salidas_pen"].sum()
                  / abc["valor_salidas_pen"].sum() * 100), 2
        ),
        "top_producto": abc.iloc[0]["producto"],
        "top_producto_valor_pen": round(float(abc.iloc[0]["valor_salidas_pen"]), 2),
        "productos_reponer": int((flujo["situacion"] == "Reponer").sum()),
        "productos_revisar": int((flujo["situacion"] == "Revisar: balance negativo").sum()),
    }

    flujo.round(2).to_csv(OUT / "flujo_producto.csv", index=False, encoding="utf-8")
    abc.to_csv(OUT / "abc.csv", index=False, encoding="utf-8")
    flujo[
        [
            "producto_id", "producto", "categoria", "salidas", "demanda_diaria",
            "lead_time_dias", "punto_reorden_sugerido", "balance_movimientos", "situacion",
        ]
    ].round(2).to_csv(OUT / "punto_reorden.csv", index=False, encoding="utf-8")
    (OUT / "calidad.json").write_text(
        json.dumps(control, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    (OUT / "resumen.json").write_text(
        json.dumps(resumen, ensure_ascii=False, indent=2), encoding="utf-8"
    )

    print("Proyecto 04 · Inventarios")
    print(f"Movimientos: {control['movimientos_totales']} · "
          f"salidas {control['salidas']} · entradas {control['entradas']}")
    print(f"Servicios con movimientos: {control['movimientos_servicios']} "
          f"({control['productos_servicio']} productos)")
    print(f"Productos físicos con balance negativo: "
          f"{control['productos_balance_negativo']} de {control['productos_fisicos']}")
    print(f"Clase A: {resumen['productos_a']} productos, "
          f"{resumen['participacion_a_pct']:.2f}% del valor de salidas")
    print("ADVERTENCIA: sin stock inicial no se calcula inventario real ni rotación.")
    print(f"Archivos generados en: {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
