# -*- coding: utf-8 -*-
"""
Genera los datasets sintéticos del bootcamp.

Uso:
    python scripts/generar_datasets.py

Salida:
    datasets/raw/*.csv
    datasets/raw/api_productos.json

Los datos son completamente ficticios. No contienen información real de
personas ni de empresas. La semilla fija permite reproducir exactamente los
mismos archivos.
"""

from __future__ import annotations

import csv
import json
import math
import random
from collections import defaultdict
from datetime import date, timedelta
from pathlib import Path

SEMILLA = 20261212
RNG = random.Random(SEMILLA)
RAIZ = Path(__file__).resolve().parents[1]
SALIDA = RAIZ / "datasets" / "raw"
SALIDA.mkdir(parents=True, exist_ok=True)

DEPARTAMENTOS = {
    "Lima": ["Lima", "Miraflores", "San Isidro", "Surco", "Callao"],
    "Arequipa": ["Arequipa", "Cayma"],
    "La Libertad": ["Trujillo", "Víctor Larco"],
    "Cusco": ["Cusco", "Wanchaq"],
    "Piura": ["Piura", "Castilla"],
    "Junín": ["Huancayo", "El Tambo"],
}

CATEGORIAS = {
    "Tecnología": {
        "subcategorias": ["Laptops", "Monitores", "Accesorios", "Redes"],
        "margen": (0.22, 0.42),
        "precio": (280, 4200),
    },
    "Mobiliario": {
        "subcategorias": ["Sillas", "Escritorios", "Archivadores", "Salas de espera"],
        "margen": (0.28, 0.52),
        "precio": (180, 2600),
    },
    "Insumos": {
        "subcategorias": ["Papelería", "Limpieza", "Seguridad industrial"],
        "margen": (0.18, 0.38),
        "precio": (12, 340),
    },
    "Servicios": {
        "subcategorias": ["Soporte técnico", "Implementación", "Capacitación"],
        "margen": (0.40, 0.68),
        "precio": (450, 8500),
    },
}

NOMBRES_PRODUCTOS = [
    "Laptop Pro 14", "Laptop Essential 15", "Monitor 24 Full HD", "Monitor 27 QHD",
    "Docking Station USB-C", "Teclado inalámbrico", "Mouse ergonómico", "Switch 24 puertos",
    "Router WiFi 6", "Silla ergonómica", "Silla operativa", "Escritorio ejecutivo 1.6 m",
    "Escritorio operativo 1.2 m", "Archivador metálico", "Sofá modular 3 cuerpos",
    "Papel bond A4 80 g", "Tóner negro", "Detergente industrial", "Guantes de seguridad",
    "Casco de protección", "Soporte técnico mensual", "Implementación de red",
    "Capacitación Power BI", "Mantenimiento preventivo",
]

CANALES = ["Tienda", "Online", "Corporativo", "Distribuidor"]
CANALES_PESO = [0.28, 0.27, 0.31, 0.14]
SEGMENTOS = ["Corporativo", "Pyme", "Retail"]
SEGMENTOS_PESO = [0.34, 0.46, 0.20]
VENDEDORES = [
    ("V01", "Andrea Salazar", "Lima"),
    ("V02", "Bruno Quispe", "Lima"),
    ("V03", "Carla Mendoza", "Arequipa"),
    ("V04", "Diego Huamán", "La Libertad"),
    ("V05", "Elena Rojas", "Cusco"),
    ("V06", "Fabián Torres", "Piura"),
]
PROVEEDORES = [
    ("P01", "Andes Suministros", "Insumos", 7),
    ("P02", "TecnoPerú Distribuciones", "Tecnología", 10),
    ("P03", "Muebles del Sur", "Mobiliario", 14),
    ("P04", "Servicios Integrales Lima", "Servicios", 5),
    ("P05", "Importadora Pacífico", "Tecnología", 21),
]


def escribir_csv(nombre: str, campos: list[str], filas: list[dict]) -> None:
    ruta = SALIDA / nombre
    with ruta.open("w", newline="", encoding="utf-8") as archivo:
        escritor = csv.DictWriter(archivo, fieldnames=campos)
        escritor.writeheader()
        escritor.writerows(filas)
    print(f"creado: {ruta.name:32s} {len(filas):7d} filas")


def fecha_aleatoria(inicio: date, fin: date) -> date:
    return inicio + timedelta(days=RNG.randint(0, (fin - inicio).days))


def redondear(valor: float, decimales: int = 2) -> float:
    return round(valor + 1e-9, decimales)


# ---------------------------------------------------------------------------
# Dimensiones
# ---------------------------------------------------------------------------
clientes: list[dict] = []
for i in range(1, 81):
    depto = RNG.choices(list(DEPARTAMENTOS), weights=[0.52, 0.12, 0.10, 0.09, 0.10, 0.07])[0]
    ciudad = RNG.choice(DEPARTAMENTOS[depto])
    segmento = RNG.choices(SEGMENTOS, weights=SEGMENTOS_PESO)[0]
    alta = fecha_aleatoria(date(2022, 1, 1), date(2025, 12, 31))
    clientes.append({
        "cliente_id": f"C{i:03d}",
        "nombre": f"Cliente Sintético {i:03d}",
        "segmento": segmento,
        "ciudad": ciudad,
        "departamento": depto,
        "fecha_alta": alta.isoformat(),
        "canal_adquisicion": RNG.choice(["Orgánico", "Referido", "Campaña", "Fuerza de ventas"]),
        "email": f"cliente{i:03d}@example.com",
        "telefono": f"9{RNG.randint(10000000, 99999999)}",
    })

productos: list[dict] = []
for i, nombre in enumerate(NOMBRES_PRODUCTOS, start=1):
    # Asignación explícita por bloques para mantener categorías coherentes.
    if i <= 9:
        categoria = "Tecnología"
    elif i <= 15:
        categoria = "Mobiliario"
    elif i <= 20:
        categoria = "Insumos"
    else:
        categoria = "Servicios"
    subcategoria = CATEGORIAS[categoria]["subcategorias"][(i - 1) % len(CATEGORIAS[categoria]["subcategorias"])]
    precio_min, precio_max = CATEGORIAS[categoria]["precio"]
    costo_pct = RNG.uniform(*CATEGORIAS[categoria]["margen"])
    precio = redondear(RNG.uniform(precio_min, precio_max), 0)
    productos.append({
        "producto_id": f"PR{i:03d}",
        "nombre": nombre,
        "categoria": categoria,
        "subcategoria": subcategoria,
        "precio_lista_pen": precio,
        "costo_unitario_pen": redondear(precio * (1 - costo_pct)),
        "activo": "Sí" if i not in (7, 18) else "No",
        "proveedor_id": RNG.choice(PROVEEDORES)[0],
    })

vendedores = [
    {"vendedor_id": vid, "nombre": nombre, "zona": zona,
     "fecha_ingreso": fecha_aleatoria(date(2020, 1, 1), date(2025, 6, 30)).isoformat()}
    for vid, nombre, zona in VENDEDORES
]

proveedores = [
    {"proveedor_id": pid, "razon_social": nombre, "categoria": categoria,
     "lead_time_dias": lead, "activo": "Sí"}
    for pid, nombre, categoria, lead in PROVEEDORES
]

# ---------------------------------------------------------------------------
# Ventas: 2024-01-01 a 2026-11-30
# ---------------------------------------------------------------------------
inicio_ventas = date(2024, 1, 1)
fin_ventas = date(2026, 11, 30)
ventas: list[dict] = []
numero_venta = 0

while len(ventas) < 6500:
    numero_venta += 1
    fecha = fecha_aleatoria(inicio_ventas, fin_ventas)
    cliente = RNG.choice(clientes)
    # Estacionalidad: más ventas en marzo, julio, noviembre y diciembre.
    if fecha.month in (11, 12, 7, 3) and RNG.random() > 0.72:
        continue
    vendedor = RNG.choice(vendedores)
    canal = RNG.choices(CANALES, weights=CANALES_PESO)[0]
    lineas = RNG.randint(1, 3)
    productos_venta = RNG.sample(productos, lineas)
    for linea, producto in enumerate(productos_venta, start=1):
        cantidad = RNG.randint(1, 8) if producto["categoria"] != "Servicios" else RNG.randint(1, 3)
        descuento = RNG.choices([0, 0.05, 0.10, 0.15, 0.20], weights=[0.38, 0.24, 0.20, 0.12, 0.06])[0]
        if cliente["segmento"] == "Corporativo" and RNG.random() < 0.35:
            descuento = min(0.25, descuento + 0.05)
        precio = float(producto["precio_lista_pen"])
        costo = float(producto["costo_unitario_pen"])
        ingreso = cantidad * precio * (1 - descuento)
        costo_total = cantidad * costo
        ventas.append({
            "venta_id": f"F{numero_venta:06d}",
            "linea": linea,
            "fecha": fecha.isoformat(),
            "cliente_id": cliente["cliente_id"],
            "producto_id": producto["producto_id"],
            "vendedor_id": vendedor["vendedor_id"],
            "canal": canal,
            "cantidad": cantidad,
            "precio_unitario_pen": redondear(precio),
            "descuento_pct": descuento,
            "costo_unitario_pen": redondear(costo),
            "venta_neta_pen": redondear(ingreso),
            "costo_total_pen": redondear(costo_total),
            "margen_bruto_pen": redondear(ingreso - costo_total),
        })
        if len(ventas) >= 6500:
            break

# ---------------------------------------------------------------------------
# Presupuesto y gastos
# ---------------------------------------------------------------------------
cuentas = {
    "Comercial": ["Sueldos", "Comisiones", "Publicidad", "Viajes"],
    "Operaciones": ["Sueldos", "Alquiler", "Mantenimiento", "Movilidad"],
    "Tecnología": ["Sueldos", "Licencias", "Infraestructura", "Servicios cloud"],
    "Marketing": ["Publicidad", "Eventos", "Agencias", "Contenido"],
    "Administración": ["Sueldos", "Servicios", "Legal", "Seguros"],
}
presupuesto: list[dict] = []
gastos: list[dict] = []
for anio in range(2024, 2027):
    for mes in range(1, 13):
        if anio == 2026 and mes > 11:
            continue
        for area, lista_cuentas in cuentas.items():
            for cuenta in lista_cuentas:
                base = {
                    "Comercial": 42000, "Operaciones": 55000, "Tecnología": 38000,
                    "Marketing": 30000, "Administración": 25000,
                }[area]
                if cuenta in ("Sueldos", "Alquiler", "Infraestructura"):
                    base *= 1.7
                if cuenta in ("Eventos", "Agencias"):
                    base *= 0.6
                estacional = 1.18 if mes in (11, 12) and area in ("Comercial", "Marketing") else 1.0
                presupuesto_mes = base * estacional * RNG.uniform(0.88, 1.12)
                ejecucion = presupuesto_mes * RNG.uniform(0.72, 1.16)
                presupuesto.append({
                    "anio": anio, "mes": mes, "area": area, "cuenta": cuenta,
                    "presupuesto_pen": redondear(presupuesto_mes),
                })
                gastos.append({
                    "gasto_id": f"G{len(gastos)+1:06d}",
                    "fecha": date(anio, mes, RNG.randint(1, 28)).isoformat(),
                    "anio": anio, "mes": mes, "area": area, "cuenta": cuenta,
                    "proveedor": RNG.choice(["Proveedor Andino", "Servicios Lima", "Cloud Perú",
                                             "Consultora Norte", "Suministros SAC"]),
                    "centro_costo": RNG.choice(["CC-100", "CC-200", "CC-300"]),
                    "monto_pen": redondear(ejecucion),
                    "estado": RNG.choices(["Pagado", "Pendiente"], weights=[0.82, 0.18])[0],
                })

# ---------------------------------------------------------------------------
# Inventario
# ---------------------------------------------------------------------------
almacenes = ["ALM-LIMA", "ALM-AREQUIPA", "ALM-TRUJILLO"]
inventario: list[dict] = []
for _ in range(1800):
    producto = RNG.choice(productos)
    fecha = fecha_aleatoria(date(2025, 1, 1), date(2026, 11, 30))
    tipo = RNG.choices(["Entrada", "Salida", "Ajuste"], weights=[0.42, 0.50, 0.08])[0]
    cantidad = RNG.randint(1, 40)
    if tipo == "Ajuste":
        cantidad = RNG.randint(-5, 5)
        if cantidad == 0:
            cantidad = 1
    proveedor_id = producto["proveedor_id"] if tipo == "Entrada" else ""
    inventario.append({
        "movimiento_id": f"M{len(inventario)+1:06d}",
        "fecha": fecha.isoformat(),
        "producto_id": producto["producto_id"],
        "almacen": RNG.choice(almacenes),
        "tipo_movimiento": tipo,
        "cantidad": cantidad,
        "costo_unitario_pen": producto["costo_unitario_pen"],
        "proveedor_id": proveedor_id,
        "documento": f"DOC-{RNG.randint(10000, 99999)}",
    })

# ---------------------------------------------------------------------------
# Marketing
# ---------------------------------------------------------------------------
campanias: list[dict] = []
canales_mkt = ["Google Ads", "Meta Ads", "Email", "LinkedIn", "Eventos"]
for i in range(1, 25):
    inicio = fecha_aleatoria(date(2025, 1, 1), date(2026, 10, 31))
    duracion = RNG.randint(14, 75)
    fin = inicio + timedelta(days=duracion)
    canal = RNG.choice(canales_mkt)
    segmento = RNG.choice(SEGMENTOS)
    impresiones = RNG.randint(8000, 180000)
    clics = int(impresiones * RNG.uniform(0.008, 0.045))
    leads = int(clics * RNG.uniform(0.04, 0.18))
    conversiones = int(leads * RNG.uniform(0.08, 0.28))
    costo = redondear(RNG.uniform(2500, 28000))
    campanias.append({
        "campania_id": f"CAM{i:02d}",
        "nombre": f"Campaña {canal} {inicio.strftime('%Y-%m')}",
        "fecha_inicio": inicio.isoformat(),
        "fecha_fin": fin.isoformat(),
        "canal": canal,
        "segmento_objetivo": segmento,
        "impresiones": impresiones,
        "clics": clics,
        "leads": leads,
        "conversiones": conversiones,
        "costo_pen": costo,
        "ingresos_atribuidos_pen": redondear(conversiones * RNG.uniform(180, 950)),
    })

# ---------------------------------------------------------------------------
# API simulada (JSON)
# ---------------------------------------------------------------------------
api_productos = {
    "metadata": {
        "fuente": "API simulada del bootcamp",
        "generado": date(2026, 12, 12).isoformat(),
        "moneda": "PEN",
        "advertencia": "Datos ficticios para prácticas. No usar en producción.",
    },
    "data": [
        {
            "id": p["producto_id"],
            "name": p["nombre"],
            "category": p["categoria"],
            "price": p["precio_lista_pen"],
            "stock": RNG.randint(0, 180),
        }
        for p in productos
    ],
}
with (SALIDA / "api_productos.json").open("w", encoding="utf-8") as archivo:
    json.dump(api_productos, archivo, ensure_ascii=False, indent=2)
print(f"creado: api_productos.json")

# ---------------------------------------------------------------------------
# Escritura CSV
# ---------------------------------------------------------------------------
escribir_csv("clientes.csv", list(clientes[0].keys()), clientes)
escribir_csv("productos.csv", list(productos[0].keys()), productos)
escribir_csv("vendedores.csv", list(vendedores[0].keys()), vendedores)
escribir_csv("proveedores.csv", list(proveedores[0].keys()), proveedores)
escribir_csv("ventas.csv", list(ventas[0].keys()), ventas)
escribir_csv("presupuesto.csv", list(presupuesto[0].keys()), presupuesto)
escribir_csv("gastos.csv", list(gastos[0].keys()), gastos)
escribir_csv("inventario_movimientos.csv", list(inventario[0].keys()), inventario)
escribir_csv("campanias_marketing.csv", list(campanias[0].keys()), campanias)

# ---------------------------------------------------------------------------
# Resumen de control
# ---------------------------------------------------------------------------
resumen = {
    "semilla": SEMILLA,
    "fecha_generacion": date(2026, 12, 12).isoformat(),
    "filas": {
        "clientes": len(clientes),
        "productos": len(productos),
        "vendedores": len(vendedores),
        "proveedores": len(proveedores),
        "ventas": len(ventas),
        "presupuesto": len(presupuesto),
        "gastos": len(gastos),
        "inventario_movimientos": len(inventario),
        "campanias_marketing": len(campanias),
    },
    "ventas": {
        "fecha_min": min(v["fecha"] for v in ventas),
        "fecha_max": max(v["fecha"] for v in ventas),
        "venta_neta_total_pen": redondear(sum(v["venta_neta_pen"] for v in ventas)),
        "margen_bruto_total_pen": redondear(sum(v["margen_bruto_pen"] for v in ventas)),
    },
    "nota": "Datos 100% sintéticos, reproducibles con la semilla indicada.",
}
with (SALIDA / "resumen_generacion.json").open("w", encoding="utf-8") as archivo:
    json.dump(resumen, archivo, ensure_ascii=False, indent=2)
print("\nResumen:")
print(json.dumps(resumen, ensure_ascii=False, indent=2))
