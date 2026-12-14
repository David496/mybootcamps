# Proyectos del bootcamp

Siete proyectos que recorren el ciclo completo de un analista de datos: desde el análisis comercial hasta un caso final integrador defendible en entrevista. Cada proyecto usa los datasets sintéticos del repositorio, tiene código reproducible, un informe con cifras calculadas y una descripción para el CV.

> **Datos:** sintéticos, semilla `20261212`. No representan una empresa real. Ver [DATASETS.md](../DATASETS.md).
> **Fecha de documentación:** 2026-12-12.

---

## Índice

| # | Proyecto | Pregunta central | Herramientas | Entregables |
|---|---|---|---|---|
| 01 | [Análisis comercial](01-analisis-comercial/README.md) | ¿Cómo evolucionan ventas, margen y mix? | PostgreSQL, Python | SQL, script, informe |
| 02 | [Clientes y marketing](02-analisis-clientes-marketing/README.md) | ¿Qué clientes retener y qué campañas funcionan? | SQL, Python | RFM, cohortes, ROAS, informe |
| 03 | [Análisis financiero](03-analisis-financiero/README.md) | ¿Cómo se ejecuta el presupuesto y qué explica el resultado? | SQL, Python | P&L, presupuesto vs. real, informe |
| 04 | [Operaciones e inventarios](04-analisis-operativo-inventarios/README.md) | ¿Qué productos priorizar y qué datos faltan? | SQL, Python | ABC, flujo, alertas, informe |
| 05 | [Integración SQL + Python](05-sql-python-integracion/README.md) | ¿Cómo automatizar un pipeline analítico confiable? | PostgreSQL, pandas | Pipeline, marts, controles |
| 06 | [Business Intelligence](06-business-intelligence/README.md) | ¿Cómo construir una sola fuente de verdad? | PostgreSQL, Power BI, DAX | Modelo estrella, DAX, RLS, tablero |
| 07 | [Proyecto final](07-proyecto-final/README.md) | ¿Puedes integrar todo y defenderlo? | SQL, Python, BI | Caso integrado, plan 90 días, defensa |

---

## Ruta sugerida

```text
01 Comercial
  → 02 Clientes y marketing
  → 03 Financiero
  → 04 Operaciones
  → 05 Integración SQL + Python
  → 06 Business Intelligence
  → 07 Caso final y portafolio
```

Cada proyecto asume los anteriores, pero puede ejecutarse de forma independiente porque todos parten de los mismos CSV.

---

## Qué demuestra cada proyecto

### 01 — Análisis comercial

- Limpieza y perfilado de 6 500 líneas de venta.
- KPIs de ventas, margen, ticket, unidades y descuento.
- Análisis por año, categoría, canal, departamento y vendedor.
- Comparación YTD honesta (enero-noviembre).
- Informe ejecutivo con hallazgos y recomendaciones.

**Ideal para demostrar:** SQL analítico, definición de KPIs y narrativa comercial.

### 02 — Clientes y marketing

- Segmentación RFM de 12 meses.
- Cohortes de retención con primera compra.
- Riesgo de clientes y valor en riesgo.
- Embudo de campañas: CTR, CPL, CAC, conversión y ROAS.
- Recomendaciones de retención y reasignación.

**Ideal para demostrar:** análisis de clientes, marketing analytics y pensamiento de retención.

### 03 — Análisis financiero

- P&L simplificado y estructura de costos.
- Presupuesto vs. real por área y cuenta.
- Ejecución, desviación y semáforo.
- Detección de limitaciones de calibración.
- Recomendaciones de control presupuestal.

**Ideal para demostrar:** finanzas para analistas, control y rigor con supuestos.

### 04 — Operaciones e inventarios

- Análisis ABC de productos.
- Flujo de entradas, salidas y ajustes.
- Punto de reorden y alertas.
- Diagnóstico de calidad: servicios en inventario, sin stock inicial.
- Recomendaciones de datos y compras.

**Ideal para demostrar:** supply chain básica, ABC y detección de problemas semánticos.

### 05 — Integración SQL + Python

- Pipeline reproducible con staging, marts y validaciones.
- SQL para transformar; Python para orquestar y controlar.
- 9 controles automáticos, 35 meses y 4 categorías.
- Documentación de linaje y ejecución.

**Ideal para demostrar:** automatización, calidad y diseño de pipelines.

### 06 — Business Intelligence

- Modelo estrella de 8 dimensiones y 4 hechos.
- 40+ medidas DAX y RLS por departamento.
- Especificación de tablero de 6 páginas.
- 12 controles de reconciliación.
- Gobierno, actualización y rendimiento.

**Ideal para demostrar:** modelado dimensional, Power BI, DAX y seguridad.

### 07 — Proyecto final

- Diagnóstico integrado de ventas, clientes, marketing, finanzas y operaciones.
- Plan de 90 días priorizado por impacto y esfuerzo.
- Presentación de 5, 10 y 15 minutos.
- Defensa ante entrevista técnica y de negocio.
- Checklist de publicación del portafolio.

**Ideal para demostrar:** criterio, comunicación y capacidad de defender límites.

---

## Cómo ejecutar un proyecto

Desde la raíz del repositorio:

```bash
# Python
python proyectos/01-analisis-comercial/python/analisis_comercial.py

# SQL (PostgreSQL 15+)
psql -U postgres -d bootcamp -f proyectos/01-analisis-comercial/sql/analisis_comercial.sql
```

Cada README indica los comandos exactos y las salidas esperadas.

---

## Estándar de entrega

Todo proyecto debe incluir:

1. **README** con contexto, preguntas, datos, estructura y cómo ejecutarlo.
2. **SQL** comentado y reproducible.
3. **Python** que valide totales y falle si no reconcilian.
4. **Informe** con resumen ejecutivo, metodología, hallazgos, recomendaciones y limitaciones.
5. **Salidas** generadas por el código (CSV, JSON o Markdown).
6. **Descripción para el CV** verificable.
7. **Limitaciones** explícitas: datos sintéticos, calibración, stock, atribución.

---

## Uso en el portafolio

- Publica el repositorio con los siete proyectos.
- Usa el proyecto 07 como caso principal y enlaza los demás como evidencia de habilidades.
- Añade capturas reales de tus tableros, no imágenes inventadas.
- En el CV, describe resultados concretos: cifras, controles, decisiones.
- En la entrevista, prepara una versión de 60 segundos y otra de 10 minutos.

Ver [PORTAFOLIO.md](../PORTAFOLIO.md) y [21-empleabilidad](../21-empleabilidad/README.md).

---

## Advertencia

Los datos son **sintéticos** y fueron generados con fines educativos. Las cifras no describen una empresa real ni el mercado peruano. Varias limitaciones son intencionales para practicar calidad de datos:

- El gasto no está calibrado con el margen.
- No hay stock inicial.
- `fecha_alta` es inconsistente en 41 de 80 clientes.
- La atribución de campañas es declarada.
- Los servicios aparecen en movimientos de inventario.

Aprender a detectarlas y declararlas es parte del objetivo.

---

**Volver:** [README del bootcamp](../README.md) · **Datasets:** [DATASETS.md](../DATASETS.md) · **Roadmap:** [ROADMAP.md](../ROADMAP.md)
