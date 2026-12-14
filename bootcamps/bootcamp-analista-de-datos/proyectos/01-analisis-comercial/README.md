# Proyecto 01 — Análisis comercial y de ventas

> **Pregunta central:** ¿por qué las ventas de Andes Retail Perú caen en 2026 si el margen porcentual se mantiene estable, y dónde conviene actuar?

**Rol simulado:** Analista comercial junior en Andes Retail Perú S.A.C.
**Herramientas:** PostgreSQL, Python (pandas), Excel/Power BI para la capa visual.
**Datos:** 6 500 líneas de venta sintéticas, 80 clientes, 24 productos y 6 vendedores (2024-01-01 a 2026-11-30).

---

## 1. Contexto de negocio

Andes Retail vende tecnología, mobiliario, insumos y servicios a clientes corporativos, pymes y retail en seis departamentos del Perú. La gerencia comercial observa que el ingreso anual se estancó y que 2026 cerrará por debajo de 2025. Al mismo tiempo, el margen porcentual parece sano. La discusión interna se divide entre dos explicaciones: "vendemos menos porque el mercado está difícil" y "el problema es el mix de productos".

Tu tarea es cuantificar qué está pasando, separar efecto precio, volumen y mix, e identificar los segmentos donde una acción comercial tendría mayor retorno.

## 2. Preguntas de negocio

1. ¿Cómo evolucionan ventas netas, margen bruto y ticket promedio por año y mes?
2. ¿La caída de 2026 es de volumen, de precio o de mezcla de categorías?
3. ¿Qué canales y categorías explican la variación?
4. ¿Qué clientes concentran el ingreso y el margen? ¿Hay dependencia excesiva?
5. ¿Qué vendedores y departamentos rinden por encima o por debajo del promedio?
6. ¿El descuento está erosionando el margen?
7. ¿Qué acciones concretas se recomiendan y cómo se medirían?

## 3. Datos utilizados

| Archivo | Granularidad | Filas | Uso |
|---|---|---|---|
| `datasets/raw/ventas.csv` | Línea de venta (`venta_id` + `linea`) | 6 500 | Ingresos, costo, margen, unidades |
| `datasets/raw/clientes.csv` | Cliente | 80 | Segmento, departamento, antigüedad |
| `datasets/raw/productos.csv` | Producto | 24 | Categoría, subcategoría, costo |
| `datasets/raw/vendedores.csv` | Vendedor | 6 | Zona, fecha de ingreso |

**Control de cifras:** venta neta total `S/ 40 550 916,45`; margen bruto total `S/ 14 007 125,30`. Cualquier consulta debe reconciliar con estos totales.

**Naturaleza de los datos:** 100 % sintéticos, generados con semilla `20261212`. No representan a una empresa real. Ver `DATASETS.md`.

## 4. Estructura del proyecto

```text
01-analisis-comercial/
├── README.md
├── sql/
│   └── analisis_comercial.sql
├── python/
│   └── analisis_comercial.py
├── docs/
│   └── informe.md
└── output/            # se crea al ejecutar el script
```

## 5. Cómo ejecutarlo

### SQL (PostgreSQL 15+)

Desde la raíz del repositorio:

```bash
psql -U postgres -d bootcamp -f proyectos/01-analisis-comercial/sql/analisis_comercial.sql
```

El script crea el esquema `com`, carga los CSV con `\copy`, construye vistas y termina con consultas de dashboard. Requiere que los archivos estén en `datasets/raw/` y que ejecutes `psql` desde la raíz.

### Python

```bash
python proyectos/01-analisis-comercial/python/analisis_comercial.py
```

Genera `output/kpis_anuales.csv`, `output/kpis_categoria.csv`, `output/control_calidad.json` y `output/resumen.json`. No modifica los archivos originales.

## 6. Metodología

1. **Perfilado:** tipos, nulos, duplicados, integridad referencial.
2. **Validación:** suma de venta neta y margen contra los totales de control.
3. **Análisis descriptivo:** series anuales y mensuales, canal, categoría, departamento y vendedor.
4. **Comparación YTD:** enero-noviembre 2025 contra enero-noviembre 2026 para no comparar un año incompleto con uno completo.
5. **Concentración:** participación del top 10 y top 20 de clientes.
6. **Atribución simple:** variación de ingresos por categoría y efecto mix.
7. **Síntesis:** hallazgos, limitaciones y recomendaciones accionables.

## 7. Hallazgos principales

Con los datos sintéticos:

- La venta neta pasó de `S/ 14,13 M` (2024) a `S/ 14,03 M` (2025) y `S/ 12,39 M` (2026, enero-noviembre). La comparación comparable enero-noviembre muestra una caída de **-4,9 %** en ventas y **-5,1 %** en margen bruto.
- El margen porcentual se mantiene entre **34,1 % y 34,8 %**. No es una crisis de rentabilidad unitaria; es una caída de volumen/ingreso.
- **Tecnología** concentra el **43,6 %** del ingreso de 2026, pero su margen es **26,4 %**, muy por debajo de **Servicios (45,3 %)** y **Mobiliario (39,0 %)**. El mix limita el margen consolidado.
- **Lima** aporta el **48,7 %** del ingreso; los 20 clientes principales concentran **30,4 %** del ingreso y **30,5 %** del margen. La dependencia es moderada, no extrema.
- El descuento promedio bajó de **6,86 %** (2024) a **6,63 %** (2026), por lo que la caída no se explica por un aumento de descuentos.
- El ticket promedio y la cantidad de órdenes caen; la categoría Tecnología explica la mayor parte de la variación absoluta por su peso.

> Estas cifras provienen del dataset sintético. No son resultados de una empresa real.

## 8. Recomendaciones

| Prioridad | Acción | Indicador de seguimiento | Plazo |
|---|---|---|---|
| 1 | Plan comercial para recuperar volumen en Tecnología sin sacrificar margen (paquetes con Servicios/Mobiliario) | Ingreso y margen por categoría | 90 días |
| 2 | Revisar la estrategia de precios y descuentos en Tecnología (margen 26 %) | Margen % y descuento promedio | 60 días |
| 3 | Programa de crecimiento en Servicios y Mobiliario, que tienen mayor margen | Participación de categorías de alto margen | 2 trimestres |
| 4 | Gestión de los 20 clientes principales con plan de cuenta | Retención y venta por cuenta | 90 días |
| 5 | Analizar la caída de órdenes por canal y departamento | Órdenes, ticket promedio, clientes activos | 30 días |

## 9. Limitaciones

- Datos sintéticos: los patrones no prueban comportamiento real de mercado.
- No hay devoluciones, notas de crédito, costos logísticos ni gastos asignados por línea.
- El margen es bruto; no incluye opex, depreciación ni impuestos.
- La comparación 2026 es enero-noviembre; no debe interpretarse como año completo.
- La atribución de la caída es descriptiva, no causal.
- Los nombres de clientes son ficticios.

## 10. Entregables

- `sql/analisis_comercial.sql`: capa analítica reproducible y consultas de dashboard.
- `python/analisis_comercial.py`: validación y exportación de KPIs.
- `docs/informe.md`: informe ejecutivo con evidencia, limitaciones y recomendaciones.
- Este README, listo para portafolio y para adaptar la descripción del CV.

## 11. Descripción para el CV

> **Análisis comercial 2024-2026 (PostgreSQL, Python).** Diseñé una capa analítica sobre 6 500 líneas de venta para explicar una caída de 4,9 % en ventas YTD. Identifiqué que el margen se mantenía estable (34,7 %) y que Tecnología, con 43,6 % del ingreso y 26,4 % de margen, limitaba la rentabilidad. Entregué un informe con recomendaciones de mix, precios y gestión de clientes clave.

## 12. Referencias

- PostgreSQL. *Documentation*. <https://www.postgresql.org/docs/>
- pandas. *Documentation*. <https://pandas.pydata.org/docs/>
- Knaflic, C. *Storytelling with Data*.
- `DATASETS.md` y `plantillas/informe-ejecutivo.md` del repositorio.

**Consultado:** 2026-12-12.

---

**Siguiente proyecto:** [02-analisis-clientes-marketing](../02-analisis-clientes-marketing/README.md) · **Volver:** [README](../../README.md)
