# Roadmap del bootcamp

> Plan de estudio de 24 semanas a tiempo parcial (12-18 h/semana), con una ruta intensiva alternativa de 16 semanas. El orden prioriza dependencias reales: no se enseña DAX sin modelo de datos, ni funciones de ventana sin agregaciones, ni experimentación sin estadística básica.

---

## 1. Cómo leer este roadmap

Cada semana indica:

- **Foco:** el concepto que debe quedar claro.
- **Práctica:** lo que debes producir con tus manos.
- **Entregable:** evidencia verificable (archivo, consulta, dashboard, documento).
- **Criterio de salida:** señal mínima para avanzar.

No hay exámenes. La evaluación es por entregables y revisión crítica. Si un entregable no funciona, se corrige antes de seguir; no se avanza "porque toca".

### Distribución del tiempo semanal

| Bloque | Horas | Actividad |
|---|---:|---|
| Lectura y toma de notas | 3-4 | Conceptos, documentación oficial |
| Práctica guiada | 5-6 | Ejercicios, laboratorios, código |
| Proyecto | 4-6 | Aplicación a un caso |
| Revisión y documentación | 2 | README, diccionario, hallazgos |

---

## 2. Ruta de 24 semanas

### Fase 1 — Fundamentos y herramientas base (semanas 1-6)

| Semana | Módulo | Foco | Práctica / entregable |
|---|---|---|---|
| 1 | 01 | Dato, información, BI, roles y ciclo analítico | Caso: transformar una queja comercial en 5 preguntas analíticas |
| 2 | 02 | Excel: referencias, funciones, tablas, validación | Libro de análisis de ventas con tablas y formato condicional |
| 3 | 02 | Búsquedas, agregaciones condicionales, dinámicas | Reporte comercial con BUSCARX/SUMAR.SI.CONJUNTO y tabla dinámica |
| 4 | 02 | Power Query, Power Pivot, introducción a DAX | Automatizar la limpieza de un CSV y construir un modelo simple |
| 5 | 03 | Relacional, claves, normalización, OLTP/OLAP | Modelo entidad-relación de ventas, clientes y productos |
| 6 | 03-04 | SELECT, filtros, orden, agregaciones | 20 consultas SQL sobre el dataset de ventas |

**Entregable de fase:** mini-proyecto de análisis comercial en Excel + primer script SQL reproducible + README con preguntas y hallazgos.

### Fase 2 — SQL, estadística y calidad (semanas 7-11)

| Semana | Módulo | Foco | Práctica / entregable |
|---|---|---|---|
| 7 | 04 | JOIN, subconsultas, NULL, CASE | Consultas de ventas por cliente, producto y canal |
| 8 | 04 | CTE, funciones de ventana, cohortes | Ranking, acumulados, variación mensual y retención |
| 9 | 04 | Optimización, índices, planes, motores | Analizar `EXPLAIN`, reescribir una consulta lenta |
| 10 | 05 | Descriptiva, distribuciones, probabilidad | Análisis univariado y bivariado del dataset |
| 11 | 05-06 | Inferencia, correlación, calidad y limpieza | Informe de calidad + prueba de hipótesis sencilla |

**Entregable de fase:** [Proyecto 01 - Análisis comercial](proyectos/01-analisis-comercial/README.md) y un informe de quality gate de datos.

### Fase 3 — BI profesional (semanas 12-16)

| Semana | Módulo | Foco | Práctica / entregable |
|---|---|---|---|
| 12 | 07 | Arquitectura, conexiones, Power Query | Conectar CSV/PostgreSQL y documentar transformaciones |
| 13 | 07 | Modelo estrella, calendario, relaciones | Modelo semántico con hechos y dimensiones |
| 14 | 07 | DAX: contexto, CALCULATE, time intelligence | 15-20 medidas documentadas |
| 15 | 07-09 | Visualización, UX, storytelling | Dashboard de ventas con narrativa y accesibilidad |
| 16 | 07 | Service, RLS, actualización, rendimiento | Publicar, configurar seguridad y documentar |

**Entregable de fase:** [Proyecto 02 - Clientes y marketing](proyectos/02-analisis-clientes-marketing/README.md) + dashboard funcional y modelo documentado.

### Fase 4 — Python, ingeniería y escala (semanas 17-20)

| Semana | Módulo | Foco | Práctica / entregable |
|---|---|---|---|
| 17 | 08 | Python: tipos, control, funciones, archivos | Scripts de limpieza y reporte |
| 18 | 08 | pandas: selección, merge, groupby, fechas | Análisis exploratorio reproducible |
| 19 | 08-11 | APIs, SQL desde Python, ETL, validaciones | Pipeline con logs e idempotencia |
| 20 | 11-12 | ETL/ELT, DW, modelado dimensional, SCD | Diseño de DW y DDL de staging + star schema |

**Entregable de fase:** [Proyecto 05 - Integración SQL + Python](proyectos/05-sql-python-integracion/README.md) y diseño del DW del [Proyecto 06](proyectos/06-business-intelligence/README.md).

### Fase 5 — Analítica avanzada y especialización (semanas 21-22)

| Semana | Módulo | Foco | Práctica / entregable |
|---|---|---|---|
| 21 | 13-14 | Series temporales, regresión, clustering, ML | Pronóstico simple, segmentación e interpretación |
| 22 | 15-17 | Herramientas BI, Git, cloud | Comparativa, repo publicado y lectura de arquitectura cloud |

**Entregable de fase:** notebook de analítica avanzada + README técnico + comparativa de herramientas.

### Fase 6 — Profesionalización y empleabilidad (semanas 23-24)

| Semana | Módulo | Foco | Práctica / entregable |
|---|---|---|---|
| 23 | 18-20 | Gobierno, ética, IA, stakeholders | Política de uso de datos + presentación ejecutiva |
| 24 | 21 | CV, portafolio, entrevistas, búsqueda | CV ATS, LinkedIn, portafolio y simulaciones |

**Entregable final:** [Proyecto 07 - Proyecto final](proyectos/07-proyecto-final/README.md), portafolio publicado, CV adaptado y guion de entrevista.

---

## 3. Ruta intensiva de 16 semanas

| Semanas | Contenido | Entregable |
|---|---|---|
| 1-2 | Módulos 01-02 | Análisis en Excel |
| 3-4 | Módulos 03-04 | Modelo relacional + SQL analítico |
| 5 | Módulo 05 | Informe estadístico |
| 6 | Módulo 06 | Quality gate |
| 7-8 | Módulo 07 | Dashboard y modelo semántico |
| 9-10 | Módulo 08 | Pipeline en Python |
| 11 | Módulos 09-10 | Storytelling y KPIs |
| 12 | Módulos 11-12 | Diseño DW/ETL |
| 13 | Módulos 13-14 | Analítica avanzada |
| 14 | Módulos 15-17 | Comparativa, Git, cloud |
| 15 | Módulos 18-20 | Gobierno, IA, comunicación |
| 16 | Módulo 21 + proyecto final | Portafolio y postulación |

La ruta intensiva exige 25-30 h/semana. No es recomendable para quien trabaja a tiempo completo sin bloques protegidos de estudio.

---

## 4. Dependencias entre temas

```mermaid
flowchart TD
    A[Fundamentos] --> B[Excel]
    A --> C[Bases de datos]
    C --> D[SQL básico]
    D --> E[SQL avanzado]
    B --> F[Power Query]
    F --> G[Power BI]
    C --> G
    E --> G
    A --> H[Estadística]
    H --> I[Analítica avanzada]
    G --> J[Dashboards]
    J --> K[Storytelling]
    D --> L[Python/pandas]
    L --> M[ETL]
    C --> N[Data Warehouse]
    M --> N
    N --> O[Modelo semántico]
    O --> G
    H --> P[Machine Learning]
    L --> P
    G --> Q[Portafolio]
    K --> Q
    Q --> R[Empleabilidad]
```

### Reglas de dependencia

- No estudies `JOIN` sin entender claves y relaciones.
- No estudies funciones de ventana sin dominar `GROUP BY` y agregaciones.
- No escribas DAX avanzado sin entender el modelo y el contexto de filtro.
- No hagas regresión sin correlación, dispersión y estadística descriptiva.
- No diseñes un DW sin comprender OLTP, granularidad y hechos/dimensiones.
- No automatices un ETL sin validaciones, logs y manejo de errores.
- No presentes un dashboard sin una pregunta de negocio y un público definido.

---

## 5. Entregables del portafolio

| # | Entregable | Mínimo verificable |
|---|---|---|
| 1 | Análisis comercial | README, SQL, Excel, dashboard, informe |
| 2 | Clientes y marketing | RFM, cohortes, churn, campañas, dashboard |
| 3 | Finanzas | Presupuesto vs real, variaciones, margen, informe |
| 4 | Inventarios | Stock, rotación, ABC, quiebres, recomendaciones |
| 5 | Integración | Pipeline reproducible con logs y salida |
| 6 | BI integral | Arquitectura, DDL, modelo, RLS, documentación |
| 7 | Proyecto final | Caso completo + presentación + defensa |

Cada proyecto debe tener:

- `README.md` con contexto y cómo ejecutarlo.
- Datos o instrucciones reproducibles.
- Código ejecutable.
- Resultados y limitaciones.
- Una narrativa de 3-5 hallazgos con recomendaciones.
- Una descripción de 3-4 líneas para el CV.

---

## 6. Lista de comprobación por semana

Copia esta lista en tu bitácora:

```markdown
### Semana N
- [ ] Leí el README y los temas del módulo.
- [ ] Reproduje todos los ejemplos.
- [ ] Resolví la práctica sin copiar la solución.
- [ ] Documenté supuestos y errores.
- [ ] Actualicé el entregable del proyecto.
- [ ] Hice commit con un mensaje claro.
- [ ] Anoté una pregunta que aún no puedo responder.
```

---

## 7. Señales de que debes frenar y reforzar

- Copias código sin poder explicar cada cláusula.
- Tus consultas devuelven filas duplicadas y no sabes por qué.
- Tu dashboard tiene 20 gráficos y ninguna conclusión.
- Usas `promedio de promedios` sin justificar.
- Afirmas causalidad a partir de una correlación.
- No puedes explicar la granularidad de tu tabla de hechos.
- Tu ETL falla y no deja logs ni permite reprocesar.
- Presentas datos sintéticos como si fueran reales.

Si aparece una de estas señales, vuelve al tema anterior y practica con un caso más pequeño.

---

## 8. Calendario de hitos

| Hito | Semana | Evidencia |
|---|---|---|
| H1: fundamentos y Excel | 4 | Análisis comercial en Excel |
| H2: SQL funcional | 8 | Repositorio con consultas y resultados |
| H3: estadística y calidad | 11 | Informe de calidad + análisis |
| H4: Power BI | 16 | Modelo + dashboard + RLS |
| H5: Python y ETL | 20 | Pipeline reproducible |
| H6: analítica avanzada | 22 | Notebook interpretado |
| H7: empleabilidad | 24 | Portafolio, CV y presentación |

---

## 9. Después del bootcamp

- Publica 3 proyectos pulidos, no 10 proyectos a medias.
- Elige un sector (retail, banca, salud, logística, educación, sector público) y adapta tu narrativa.
- Sigue practicando SQL y Power BI mientras buscas empleo.
- Aprende inglés técnico: muchas ofertas y documentación están en inglés.
- Considera PL-300 cuando tengas un dashboard real y experiencia práctica; no solo por el certificado.
- Si te interesa analytics engineering, profundiza dbt, modelado y SQL avanzado.
- Si te interesa data engineering, profundiza Python, orquestación, cloud y bases de datos.

---

**Volver al inicio:** [README.md](README.md)
