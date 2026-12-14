# Proyecto 02 — Análisis de clientes y marketing

> **Pregunta central:** ¿qué clientes generan valor, cuáles están en riesgo y en qué canales de marketing conviene invertir?

**Rol simulado:** Analista de clientes y marketing en Andes Retail Perú S.A.C.
**Herramientas:** PostgreSQL, Python (pandas), Power BI/Excel para visualización.
**Datos:** 80 clientes, 6 500 líneas de venta y 24 campañas de marketing (2024-2026).

---

## 1. Contexto de negocio

Andes Retail tiene 80 clientes activos y un programa de marketing con cinco canales: Google Ads, Meta Ads, LinkedIn, Email y Eventos. La gerencia quiere responder tres preguntas antes de aprobar el presupuesto 2027:

1. ¿Qué clientes debemos retener y cuáles podemos dejar ir?
2. ¿Estamos gastando en los canales correctos?
3. ¿Cómo se comporta la retención por cohorte?

El área comercial sospecha que los clientes "grandes" no son necesariamente los más rentables y que marketing mide clics, no ventas. Tu trabajo es aportar evidencia, no opiniones.

## 2. Preguntas de negocio

1. ¿Cómo se distribuyen los clientes según recencia, frecuencia y valor monetario (RFM)?
2. ¿Qué segmentos concentran ventas y margen?
3. ¿Qué clientes están en riesgo de abandono y cuánto valor está en juego?
4. ¿Cómo evoluciona la retención por cohorte de primera compra?
5. ¿Qué canales de marketing tienen mejor ROAS, CPL y tasa de conversión?
6. ¿Qué campañas y segmentos justifican más presupuesto?
7. ¿Qué recomendarías para 2027?

## 3. Datos utilizados

| Archivo | Granularidad | Filas | Uso |
|---|---|---|---|
| `datasets/raw/clientes.csv` | Cliente | 80 | Segmento, departamento, fecha de alta |
| `datasets/raw/ventas.csv` | Línea de venta | 6 500 | Recencia, frecuencia, monetario |
| `datasets/raw/campanias_marketing.csv` | Campaña | 24 | Inversión, leads, conversiones, ingreso atribuido |

**Nota de calidad:** 41 de 80 clientes tienen `fecha_alta` posterior a su primera compra. Para cohortes se usa la **fecha de primera compra**, no `fecha_alta`. Esa decisión debe documentarse y validarse con el área de datos.

**Naturaleza:** datos 100 % sintéticos, semilla `20261212`. No representan clientes ni campañas reales.

## 4. Estructura

```text
02-analisis-clientes-marketing/
├── README.md
├── sql/
│   └── analisis_clientes_marketing.sql
├── python/
│   └── rfm_cohortes_campanias.py
├── docs/
│   └── informe.md
└── output/
```

## 5. Cómo ejecutarlo

### SQL

Desde la raíz:

```bash
psql -U postgres -d bootcamp -f proyectos/02-analisis-clientes-marketing/sql/analisis_clientes_marketing.sql
```

Crea el esquema `mkt`, carga los CSV y construye vistas de RFM, cohortes, riesgo y campañas.

### Python

```bash
python proyectos/02-analisis-clientes-marketing/python/rfm_cohortes_campanias.py
```

Genera `output/rfm.csv`, `output/cohortes.csv`, `output/campanias.csv` y `output/resumen.json`.

## 6. Metodología

### 6.1 RFM

- **Recencia:** días desde la última compra hasta el último día del dataset.
- **Frecuencia:** número de órdenes distintas.
- **Monetario:** venta neta acumulada en los últimos 12 meses.
- Cada dimensión se divide en quintiles (1-5). Se usa una regla de negocio para asignar segmentos.
- **Ventana:** últimos 12 meses para reflejar el comportamiento reciente. Se documenta que los clientes con poca historia pueden quedar subrepresentados.

### 6.2 Churn

No se calcula un "churn" contable: el dataset no tiene bajas ni cancelaciones. Se aproxima con **inactividad**:

- **En riesgo:** sin compra en los últimos 60 días.
- **Churn probable:** sin compra en los últimos 90 días.
- **Churn extendido:** sin compra en los últimos 120 días.

Con datos reales, la definición debe acordarse con negocio.

### 6.3 Cohortes

- Cohorte = mes de **primera compra**.
- Retención en el mes *n* = clientes de la cohorte que compraron en el mes *n* / clientes de la cohorte.
- Se advierte que hay solo cuatro cohortes mensuales (ene-abr 2024) y tamaños pequeños; la curva es indicativa.

### 6.4 Marketing

- **CTR** = clics / impresiones.
- **CPL** = costo / leads.
- **CAC** = costo / conversiones.
- **Conversión lead→cliente** = conversiones / leads.
- **ROAS** = ingreso atribuido / costo.
- Se compara por canal y segmento, con la advertencia de que la atribución es la del dataset, no un experimento.

## 7. Hallazgos principales

- **17 clientes en riesgo** (8 "en riesgo valiosos" + 9 "en riesgo") representan **S/ 3,04 M** de venta en los últimos 12 meses, el **22,67 %** del ingreso reciente. Retenerlos es la prioridad.
- **19 campeones** generan **S/ 3,93 M** y **S/ 1,31 M** de margen en 12 meses. Son el núcleo del negocio.
- **15 clientes hibernando** aportaron S/ 1,80 M; algunos pueden reactivarse con una oferta específica.
- La retención es **75 % en el mes 1**, **66,2 % en el mes 2** y **70 % en el mes 6**; no hay una tendencia clara porque solo existen cuatro cohortes pequeñas. El dato es descriptivo, no concluyente.
- **Google Ads** tiene el mejor ROAS (**2,35**) y **Meta Ads** le sigue (**2,29**). **Email** está por debajo de 1 (**0,91**) y **Eventos** en **1,17**.
- La inversión total en campañas es **S/ 362 143,28** con **S/ 696 259,19** de ingreso atribuido: ROAS global **1,92**. No es un desastre, pero hay canales que destruyen valor.
- **Pyme** es el segmento con más conversiones (685) y ROAS 2,26; **Retail** tiene ROAS 1,41 y el mayor costo por conversión.

> Cifras calculadas sobre datos sintéticos. No son resultados reales.

## 8. Recomendaciones

| Prioridad | Acción | Indicador | Meta | Plazo |
|---|---|---|---|---|
| 1 | Plan de retención para los 17 clientes en riesgo | Retención de la cartera en riesgo | ≥ 60 % | 60 días |
| 2 | Reasignar parte del presupuesto de Email/Eventos a Google/Meta | ROAS global | ≥ 2,2 | 90 días |
| 3 | Programa de fidelización para campeones | Frecuencia y margen | +5 % | 2 trimestres |
| 4 | Reactivación de clientes hibernando con oferta personalizada | Tasa de reactivación | ≥ 20 % | 90 días |
| 5 | Revisar la atribución y el seguimiento de campañas | Cobertura de ingreso atribuido | ≥ 90 % | 60 días |
| 6 | Corregir `fecha_alta` y unificar definición de cohorte | Consistencia | 100 % | 30 días |

## 9. Limitaciones

- Datos sintéticos; no hay comportamiento real de compra ni estacionalidad verificable.
- No existen bajas, cancelaciones ni encuestas de satisfacción.
- La ventana de 12 meses deja fuera historia valiosa y puede penalizar a clientes estacionales.
- Las cohortes tienen tamaños pequeños y solo cuatro meses de entrada; la curva no es concluyente.
- La atribución de campañas es la del archivo, no un experimento controlado.
- No se incluyen costos de atención, descuentos de retención ni valor de vida completo.

## 10. Entregables

- `sql/analisis_clientes_marketing.sql`: RFM, cohortes, riesgo y ROI.
- `python/rfm_cohortes_campanias.py`: cálculo reproducible y exportación.
- `docs/informe.md`: informe ejecutivo.
- Este README.

## 11. Descripción para el CV

> **Análisis de clientes y marketing (SQL, Python).** Segmenté 80 clientes con RFM y análisis de cohortes, identifiqué 17 clientes en riesgo que representaban S/ 3,04 M (22,67 % del ingreso reciente) y evalué 24 campañas con ROAS, CPL y CAC. Recomendé reasignar presupuesto a Google/Meta y ejecutar un plan de retención priorizado por valor.

## 12. Referencias

- PostgreSQL. *Window functions*. <https://www.postgresql.org/docs/current/tutorial-window.html>
- pandas. *Groupby*. <https://pandas.pydata.org/docs/user_guide/groupby.html>
- Hughes, A. *Strategic Database Marketing* (RFM).
- `plantillas/definicion-kpi.md` y `plantillas/informe-ejecutivo.md`.

**Consultado:** 2026-12-12.

---

**Anterior:** [01-analisis-comercial](../01-analisis-comercial/README.md) · **Siguiente:** [03-analisis-financiero](../03-analisis-financiero/README.md) · **Volver:** [README](../../README.md)
