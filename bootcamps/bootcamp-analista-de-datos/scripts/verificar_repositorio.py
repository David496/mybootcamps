#!/usr/bin/env python3
"""Verificador del repositorio del bootcamp.

Comprueba:
- Existencia de archivos y carpetas clave.
- Que cada módulo (01-21) y proyecto (01-07) tenga README.
- Codificación UTF-8 válida y ausencia de caracteres de reemplazo.
- Enlaces relativos en Markdown que apunten a archivos existentes.
- Integridad básica de los datasets: filas, columnas y totales de control.
- Ausencia de marcadores de plantilla evidentes.

Uso:
    python scripts/verificar_repositorio.py

Devuelve código 0 si no hay errores; 1 si hay errores.
"""

from __future__ import annotations

import csv
import json
import re
import sys
import unicodedata
from pathlib import Path
from urllib.parse import unquote

ROOT = Path(__file__).resolve().parent.parent
ERRORES: list[str] = []
ADVERTENCIAS: list[str] = []
OK: list[str] = []

MODULOS_ESPERADOS = [
    "01-fundamentos-data-analytics",
    "02-excel-profesional",
    "03-bases-de-datos",
    "04-sql",
    "05-estadistica",
    "06-limpieza-calidad-datos",
    "07-power-bi",
    "08-python",
    "09-visualizacion-storytelling",
    "10-business-analytics-kpis",
    "11-etl-elt",
    "12-data-warehouse",
    "13-analitica-avanzada",
    "14-machine-learning",
    "15-herramientas-bi",
    "16-git-github",
    "17-cloud-analytics",
    "18-gobierno-seguridad-datos",
    "19-ia-para-analistas",
    "20-comunicacion-stakeholders",
    "21-empleabilidad",
]

PROYECTOS_ESPERADOS = [
    "01-analisis-comercial",
    "02-analisis-clientes-marketing",
    "03-analisis-financiero",
    "04-analisis-operativo-inventarios",
    "05-sql-python-integracion",
    "06-business-intelligence",
    "07-proyecto-final",
]

ARCHIVOS_RAIZ = [
    "README.md",
    "ROADMAP.md",
    "PERFIL-PROFESIONAL.md",
    "HERRAMIENTAS.md",
    "DATASETS.md",
    "CERTIFICACIONES.md",
    "MERCADO-LABORAL-PERU.md",
    "PORTAFOLIO.md",
    "GLOSARIO.md",
    "REFERENCIAS.md",
    "requirements.txt",
    ".gitignore",
    "scripts/generar_datasets.py",
    "scripts/verificar_repositorio.py",
    "datasets/README.md",
]

PLANTILLAS = [
    "ficha-de-proyecto.md",
    "definicion-kpi.md",
    "informe-ejecutivo.md",
    "documentacion-consulta-sql.md",
    "checklist-calidad-datos.md",
    "guion-presentacion.md",
]

RECURSOS = ["enlaces.md", "herramientas-gratuitas.md", "libros.md", "glosario-visual.md"]

DATASETS_ESPERADOS = {
    "clientes.csv": 80,
    "productos.csv": 24,
    "vendedores.csv": 6,
    "proveedores.csv": 5,
    "ventas.csv": 6500,
    "presupuesto.csv": 700,
    "gastos.csv": 700,
    "inventario_movimientos.csv": 1800,
    "campanias_marketing.csv": 24,
}

COLUMNAS_CLAVE = {
    "ventas.csv": [
        "venta_id", "linea", "fecha", "cliente_id", "producto_id",
        "vendedor_id", "canal", "cantidad", "precio_unitario_pen",
        "descuento_pct", "costo_unitario_pen", "venta_neta_pen",
        "costo_total_pen", "margen_bruto_pen",
    ],
    "clientes.csv": ["cliente_id", "nombre", "segmento", "ciudad", "departamento"],
    "productos.csv": ["producto_id", "nombre", "categoria", "precio_lista_pen", "costo_unitario_pen"],
}

VENTA_TOTAL_ESPERADA = 40_550_916.45
MARGEN_TOTAL_ESPERADO = 14_007_125.30
TOLERANCIA = 0.05


def error(msg: str) -> None:
    ERRORES.append(msg)


def advertencia(msg: str) -> None:
    ADVERTENCIAS.append(msg)


def check_existencia() -> None:
    for rel in ARCHIVOS_RAIZ:
        p = ROOT / rel
        if not p.is_file():
            error(f"Falta archivo raíz: {rel}")
    for modulo in MODULOS_ESPERADOS:
        p = ROOT / modulo / "README.md"
        if not p.is_file():
            error(f"Falta README del módulo: {modulo}/README.md")
    for proyecto in PROYECTOS_ESPERADOS:
        p = ROOT / "proyectos" / proyecto / "README.md"
        if not p.is_file():
            error(f"Falta README del proyecto: proyectos/{proyecto}/README.md")
    for plantilla in PLANTILLAS:
        p = ROOT / "plantillas" / plantilla
        if not p.is_file():
            error(f"Falta plantilla: plantillas/{plantilla}")
    for recurso in RECURSOS:
        p = ROOT / "recursos" / recurso
        if not p.is_file():
            error(f"Falta recurso: recursos/{recurso}")
    if not ERRORES:
        OK.append("Estructura de archivos y carpetas completa")


def check_utf8() -> None:
    extensiones = {".md", ".sql", ".py", ".csv", ".json", ".txt", ".dax"}
    revisados = 0
    for p in ROOT.rglob("*"):
        if not p.is_file() or p.suffix.lower() not in extensiones:
            continue
        if ".git" in p.parts:
            continue
        revisados += 1
        try:
            texto = p.read_text(encoding="utf-8")
        except UnicodeDecodeError as exc:
            error(f"UTF-8 inválido: {p.relative_to(ROOT)} ({exc})")
            continue
        if "\ufffd" in texto:
            error(f"Carácter de reemplazo U+FFFD: {p.relative_to(ROOT)}")
    OK.append(f"Codificación UTF-8 revisada en {revisados} archivos")


LINK_RE = re.compile(r"(?<!\!)\[[^\]]*\]\(([^)]+)\)")
IMAGE_RE = re.compile(r"!\[[^\]]*\]\(([^)]+)\)")


def _limpiar_destino(destino: str) -> str:
    destino = destino.strip()
    if destino.startswith("<") and ">" in destino:
        destino = destino[1:destino.index(">")]
    else:
        # Quita títulos tipo  archivo.md "Título"
        partes = destino.split()
        if partes:
            destino = partes[0]
    destino = destino.split("#", 1)[0]
    return unquote(destino)


def check_enlaces() -> None:
    revisados = 0
    for p in ROOT.rglob("*.md"):
        if ".git" in p.parts:
            continue
        texto = p.read_text(encoding="utf-8")
        destinos = LINK_RE.findall(texto) + IMAGE_RE.findall(texto)
        for destino in destinos:
            destino = _limpiar_destino(destino)
            if not destino:
                continue
            if re.match(r"^(https?:|mailto:|tel:|#)", destino):
                continue
            if destino.startswith(("data:", "javascript:")):
                continue
            if "{" in destino or "}" in destino:
                continue
            objetivo = (p.parent / destino).resolve()
            try:
                objetivo.relative_to(ROOT.resolve())
            except ValueError:
                advertencia(
                    f"Enlace fuera del repositorio en {p.relative_to(ROOT)}: {destino}"
                )
                continue
            revisados += 1
            if not objetivo.exists():
                error(f"Enlace roto en {p.relative_to(ROOT)}: {destino}")
    OK.append(f"Enlaces relativos revisados: {revisados}")


def check_datasets() -> None:
    raw = ROOT / "datasets" / "raw"
    resumen_path = raw / "resumen_generacion.json"
    if not resumen_path.is_file():
        error("Falta datasets/raw/resumen_generacion.json")
        return
    resumen = json.loads(resumen_path.read_text(encoding="utf-8"))
    filas_esperadas = resumen.get("filas", {})

    for nombre, esperadas in DATASETS_ESPERADOS.items():
        p = raw / nombre
        if not p.is_file():
            error(f"Falta dataset: datasets/raw/{nombre}")
            continue
        with p.open(encoding="utf-8", newline="") as fh:
            lector = csv.reader(fh)
            try:
                encabezados = next(lector)
            except StopIteration:
                error(f"Dataset vacío: {nombre}")
                continue
            filas = sum(1 for _ in lector)
        if filas != esperadas:
            error(f"{nombre}: {filas} filas, se esperaban {esperadas}")
        if filas != filas_esperadas.get(p.stem, esperadas):
            error(f"{nombre}: no coincide con resumen_generacion.json")
        if nombre in COLUMNAS_CLAVE:
            faltantes = [c for c in COLUMNAS_CLAVE[nombre] if c not in encabezados]
            if faltantes:
                error(f"{nombre}: faltan columnas {faltantes}")

    ventas = raw / "ventas.csv"
    if ventas.is_file():
        total_venta = 0.0
        total_margen = 0.0
        with ventas.open(encoding="utf-8", newline="") as fh:
            for fila in csv.DictReader(fh):
                total_venta += float(fila["venta_neta_pen"])
                total_margen += float(fila["margen_bruto_pen"])
        if abs(total_venta - VENTA_TOTAL_ESPERADA) > TOLERANCIA:
            error(
                f"ventas.csv: venta neta {total_venta:,.2f}, "
                f"se esperaba {VENTA_TOTAL_ESPERADA:,.2f}"
            )
        if abs(total_margen - MARGEN_TOTAL_ESPERADO) > TOLERANCIA:
            error(
                f"ventas.csv: margen {total_margen:,.2f}, "
                f"se esperaba {MARGEN_TOTAL_ESPERADO:,.2f}"
            )
    OK.append("Datasets verificados: filas, columnas y totales de control")


def check_marcadores() -> None:
    marcadores = ["TODO", "PENDIENTE", "TBD", "Lorem ipsum", "XXX"]
    for p in ROOT.rglob("*.md"):
        if ".git" in p.parts:
            continue
        texto = p.read_text(encoding="utf-8")
        for marcador in marcadores:
            if marcador in texto:
                advertencia(f"Posible marcador '{marcador}' en {p.relative_to(ROOT)}")
    OK.append("Búsqueda de marcadores de plantilla completada")


def check_tamanos() -> None:
    for p in ROOT.rglob("*.md"):
        if ".git" in p.parts:
            continue
        if p.stat().st_size < 300:
            advertencia(f"Markdown muy corto ({p.stat().st_size} bytes): {p.relative_to(ROOT)}")
    OK.append("Tamaños mínimos revisados")


def main() -> int:
    print("=" * 64)
    print("VERIFICACIÓN DEL REPOSITORIO — BOOTCAMP ANALISTA DE DATOS")
    print(f"Raíz: {ROOT}")
    print("=" * 64)

    check_existencia()
    check_utf8()
    check_enlaces()
    check_datasets()
    check_marcadores()
    check_tamanos()

    print()
    for msg in OK:
        print(f"[OK]    {msg}")
    for msg in ADVERTENCIAS:
        print(f"[AVISO] {msg}")
    for msg in ERRORES:
        print(f"[ERROR] {msg}")

    print()
    print("-" * 64)
    print(f"Resultado: {len(OK)} controles correctos, "
          f"{len(ADVERTENCIAS)} advertencias, {len(ERRORES)} errores.")
    if ERRORES:
        print("Estado: REQUIERE CORRECCIONES")
        return 1
    print("Estado: REPOSITORIO VÁLIDO")
    return 0


if __name__ == "__main__":
    sys.exit(main())
