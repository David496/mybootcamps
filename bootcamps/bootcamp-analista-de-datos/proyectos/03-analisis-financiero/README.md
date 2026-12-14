# Proyecto 03 — Análisis financiero y control presupuestal

> **Pregunta central:** ¿cómo se compone el resultado, qué áreas ejecutan su presupuesto y dónde están las desviaciones que requieren acción?

**Rol simulado:** Analista financiero / FP&A junior en Andes Retail Perú S.A.C.
**Herramientas:** PostgreSQL, Python (pandas), Excel/Power BI.
**Datos:** ventas 2024-2026, 700 registros de gastos y 700 de presupuesto por área y cuenta.

---

## 1. Contexto de negocio

La gerencia financiera necesita cerrar el año 2026 y preparar el presupuesto 2027. Hay tres preocupaciones:

1. El ingreso cayó y el margen bruto se mantuvo; ¿el resultado operativo se deterioró?
2. Todas las áreas reportan ejecución por debajo del presupuesto; ¿es ahorro real o subejecución que oculta problemas?
3. ¿Qué cuentas explican la mayor parte del gasto y dónde conviene enfocar el control?

El análisis debe ser reproducible, reconciliar con los totales y distinguir claramente entre **margen bruto**, **resultado operativo** y **utilidad neta contable**.

## 2. Preguntas de negocio

1. ¿Cuál es el ingreso, costo de ventas y margen bruto por año y mes?
2. ¿Cómo se compara el gasto real con el presupuesto por año, área y cuenta?
3. ¿Qué desviaciones son favorables o desfavorables y de qué magnitud?
4. ¿Qué áreas y cuentas concentran el gasto?
5. ¿Cuál es el punto de equilibrio simple?
6. ¿Qué limitaciones tiene el dataset para concluir sobre rentabilidad?
7. ¿Qué recomendaciones se derivan para el presupuesto 2027?

## 3. Datos utilizados

| Archivo | Granularidad | Filas | Uso |
|---|---|---|---|
| `datasets/raw/ventas.csv` | Línea de venta | 6 500 | Ingresos, costo, margen |
| `datasets/raw/gastos.csv` | Documento de gasto | 700 | Gasto real por área/cuenta |
| `datasets/raw/presupuesto.csv` | Área-mes-cuenta | 700 | Presupuesto |
| `datasets/raw/productos.csv` | Producto | 24 | Categoría, costo |

**Controles:** venta neta total `S/ 40 550 916,45`; margen bruto `S/ 14 007 125,30`; gasto total `S/ 30 245 088,97`; presupuesto total `S/ 32 155 807,68`.

**Advertencia crítica:** el gasto sintético se generó de forma independiente de la escala del margen bruto. El resultado operativo calculado es negativo (aprox. `-S/ 16,24 M` acumulado), lo que **no es una conclusión de negocio**: es una limitación de calibración del dataset. El informe usa el margen bruto y la ejecución presupuestal; no afirma que la empresa real tenga pérdidas.

**Naturaleza:** datos 100 % sintéticos, semilla `20261212`.

## 4. Estructura

```text
03-analisis-financiero/
├── README.md
├── sql/
│   └── analisis_financiero.sql      # capa completa existente (600+ líneas)
├── python/
│   └── analisis_financiero.py
├── docs/
│   └── informe.md
└── output/
```

## 5. Cómo ejecutarlo

### SQL

Desde la raíz del repositorio:

```bash
psql -U postgres -d bootcamp -f proyectos/03-analisis-financiero/sql/analisis_financiero.sql
```

El script:

1. Crea el esquema `fin` y carga los CSV con `\copy`.
2. Construye vistas tipadas (`venta`, `gasto`, `presupuesto`, `producto`, `cliente`).
3. Calcula el P&L mensual y anual.
4. Compara presupuesto vs. real con clasificación de desviación y alerta.
5. Analiza margen por categoría, canal, cliente y vendedor.
6. Calcula variaciones YoY, KPI anual, punto de equilibrio y puente del resultado.
7. Ejecuta controles de calidad y reconciliación.
8. Termina con consultas listas para dashboard.

### Python

```bash
python proyectos/03-analisis-financiero/python/analisis_financiero.py
```

Genera `output/pl_anual.csv`, `output/presupuesto_area.csv`, `output/margen_categoria.csv`, `output/control_calidad.json` y `output/resumen.json`.

## 6. Metodología

### 6.1 P&L

```text
Ingresos netos
- Costo de ventas
= Margen bruto
- Gastos operativos
= Resultado operativo (antes de depreciación e impuestos)
```

No se calcula utilidad neta: faltan depreciación, intereses, impuesto a la renta y otros resultados.

### 6.2 Presupuesto vs. real

- Se agrega el presupuesto y el gasto por `anio, mes, area, cuenta`.
- **Desviación** = real - presupuesto.
- **Ejecución %** = real / presupuesto.
- **Favorable** si el gasto es menor o igual al presupuesto; **desfavorable** si lo supera.
- **Alerta alta** si la desviación absoluta supera 15 %; **media** entre 5 % y 15 %.

**Cuidado:** un gasto por debajo del presupuesto no siempre es bueno. Puede ser ahorro, subejecución o falta de inversión. Se analiza por cuenta.

### 6.3 Punto de equilibrio

`Ventas de equilibrio = Gastos operativos / Margen bruto %`.

Es un cálculo simplificado: asume mix y margen constantes. No reemplaza un modelo financiero.

### 6.4 Calidad

- Duplicados en ventas y presupuesto.
- Gastos sin presupuesto.
- Importes negativos.
- Fechas fuera del periodo.
- Reconciliación de totales.

## 7. Hallazgos principales

- Venta neta acumulada: **S/ 40 550 916,45**. Margen bruto: **S/ 14 007 125,30 (34,54 %)**.
- Gasto real acumulado: **S/ 30 245 088,97** frente a un presupuesto de **S/ 32 155 807,68**: ejecución **94,06 %**, con un ahorro/apartamiento de **S/ 1 910 718,71**.
- **Todas las áreas** ejecutan por debajo del 100 %. Operaciones es la de menor ejecución (**92,91 %**) y la mayor en monto (**S/ 9,63 M**). Administración ejecuta **93,17 %**; Comercial, **95,45 %**; Marketing, **95,05 %**; Tecnología, **94,39 %**.
- **Sueldos** concentra **S/ 9 010 816,94 (29,8 %)** del gasto, seguido por Alquiler (S/ 2 962 270,68) y Publicidad (S/ 2 501 557,31). El control debe empezar por las cuentas de mayor peso.
- El margen bruto por categoría es heterogéneo: Servicios **45,29 %**, Mobiliario **38,96 %**, Tecnología **26,38 %**, Insumos **23,65 %**. La mezcla explica gran parte del margen consolidado.
- El resultado operativo calculado es **negativo (-S/ 16,24 M)**, pero es una **inconsistencia del dataset sintético** (gastos no calibrados con el margen), no un hallazgo de negocio. Se reporta para transparencia y se excluye de las recomendaciones de rentabilidad.

> Cifras sobre datos sintéticos. No son estados financieros reales.

## 8. Recomendaciones

| Prioridad | Acción | Indicador | Plazo |
|---|---|---|---|
| 1 | Auditar la calidad del dato de gastos y su calibración con ventas | Resultado operativo coherente | 30 días |
| 2 | Revisar subejecución de Operaciones y Administración: ¿ahorro o falta de inversión? | Ejecución y calidad de servicio | 60 días |
| 3 | Analizar las 10 cuentas de mayor gasto (Sueldos, Alquiler, Publicidad) | Gasto por cuenta y tendencia | 60 días |
| 4 | Incorporar centro de costo y proveedor en el control mensual | Cobertura de análisis | 45 días |
| 5 | Usar margen bruto por categoría para decisiones de mix | Margen % y participación | 90 días |
| 6 | Conciliar gasto con contabilidad antes de publicar | Diferencias | Mensual |

**No se recomienda** recortar áreas a partir del resultado operativo calculado, porque el dato no es confiable. Sería un error de análisis.

## 9. Limitaciones

- Datos sintéticos y gastos no calibrados con la escala de ventas: el resultado operativo no es realista.
- No hay balance general, flujo de efectivo, depreciación, intereses ni impuestos.
- El gasto es devengado; `Pagado`/`Pendiente` no equivale a flujo de caja.
- El presupuesto es estático; no hay forecast ni versiones.
- No se incluyen asignaciones por línea de producto ni rentabilidad por cliente después de opex.
- El punto de equilibrio es simplificado.
- La clasificación favorable/desfavorable es contable, no estratégica.

## 10. Entregables

- `sql/analisis_financiero.sql`: 600+ líneas, 8 secciones, vistas y consultas de dashboard.
- `python/analisis_financiero.py`: P&L, presupuesto y validaciones.
- `docs/informe.md`: informe ejecutivo con la advertencia de calibración.
- Este README.

## 11. Descripción para el CV

> **Control presupuestal y análisis financiero (PostgreSQL, Python).** Construí una capa analítica de 600+ líneas SQL para P&L mensual, presupuesto vs. real y desviaciones por área/cuenta sobre 700 gastos y 700 registros presupuestales. Detecté una ejecución global de 94,06 % y una inconsistencia de calibración en el dataset sintético, que documenté para evitar conclusiones erróneas de rentabilidad.

## 12. Referencias

- PostgreSQL. *Documentation*. <https://www.postgresql.org/docs/>
- Kaplan, R. y Norton, D. *The Balanced Scorecard*.
- Microsoft. *Financial analysis*. <https://learn.microsoft.com/en-us/power-bi/>
- `plantillas/informe-ejecutivo.md`.

**Consultado:** 2026-12-12.

---

**Anterior:** [02-analisis-clientes-marketing](../02-analisis-clientes-marketing/README.md) · **Siguiente:** [04-analisis-operativo-inventarios](../04-analisis-operativo-inventarios/README.md) · **Volver:** [README](../../README.md)
