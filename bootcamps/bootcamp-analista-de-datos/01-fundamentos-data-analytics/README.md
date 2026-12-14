# Módulo 01 — Fundamentos de Data Analytics y Business Intelligence

> Antes de escribir una consulta o abrir Power BI, necesitas entender qué problema estás resolviendo, quién tomará la decisión y qué evidencia sería suficiente. Este módulo construye ese criterio.

---

## 1. Introducción

Data Analytics y Business Intelligence no son sinónimos de "hacer gráficos". Son disciplinas que conectan datos con decisiones. Un analista competente sabe obtener datos, cuestionarlos, transformarlos, analizarlos y comunicar lo que significan. También sabe decir qué **no** puede concluir.

En una empresa, los datos rara vez llegan limpios, completos y en el formato ideal. El trabajo analítico consiste en reducir la incertidumbre con evidencia, no en producir cifras que confirmen una opinión. Ese cambio de mentalidad —de "reportar" a "explicar y recomendar"— es el primer salto profesional.

## 2. Objetivos de aprendizaje

Al finalizar el módulo podrás:

1. Diferenciar dato, información, conocimiento y decisión.
2. Clasificar datos estructurados, semiestructurados y no estructurados.
3. Explicar qué son Data Analytics, Business Intelligence, Business Analytics, Data Science, Data Engineering y Analytics Engineering.
4. Describir el ciclo de vida del dato y el proceso de análisis.
5. Formular preguntas de negocio y traducirlas en preguntas analíticas.
6. Distinguir análisis descriptivo, diagnóstico, predictivo y prescriptivo.
7. Definir métricas, KPIs y dimensiones con criterios profesionales.
8. Identificar cómo un analista comunica resultados y recomendaciones.
9. Reconocer errores frecuentes de razonamiento analítico.

## 3. Importancia profesional

En el mercado peruano, muchas ofertas de "analista" mezclan tareas de reporting, control de gestión, calidad de datos y BI. Si solo sabes ejecutar herramientas, te vuelves reemplazable. Si entiendes el negocio y puedes explicar qué decisión cambia con tu análisis, te vuelves un socio valioso.

El módulo también te prepara para entrevistas: las preguntas difíciles no son "¿qué es un KPI?", sino "¿qué métrica elegirías para medir la salud de este negocio y por qué?". Un candidato que responde con definición, fórmula, fuente y limitaciones transmite madurez.

## 4. Conocimientos previos

- Ninguno específico de datos.
- Manejo básico de hojas de cálculo.
- Curiosidad por el funcionamiento de un negocio.
- Disposición para escribir y cuestionar supuestos.

## 5. Mapa del módulo

| Archivo | Contenido |
|---|---|
| [01-datos-analytics-bi.md](01-datos-analytics-bi.md) | Dato, información, ecosistema de disciplinas, ciclo de vida |
| [02-perfiles-proceso-preguntas.md](02-perfiles-proceso-preguntas.md) | Roles, proceso analítico, preguntas, pensamiento crítico |
| [03-kpis-casos-aplicacion.md](03-kpis-casos-aplicacion.md) | KPIs, dimensiones, casos empresariales y comunicación |

## 6. Desarrollo conceptual esencial

### 6.1 Dato, información y conocimiento

- **Dato:** un registro sin contexto. `2026-11-15`, `S/ 1 250`, `Lima`.
- **Información:** datos contextualizados y procesados. "Las ventas de Lima del 15 de noviembre fueron S/ 1 250".
- **Conocimiento:** interpretación y relación con un objetivo. "La caída de Lima se explica por la rotura de stock de la categoría A; si no se repone, perderemos la meta mensual".
- **Decisión:** acción basada en el conocimiento. "Priorizar la reposición de la categoría A en Lima esta semana".

El valor no está en acumular datos, sino en convertirlos en decisiones con evidencia.

### 6.2 Tipos de datos

| Tipo | Descripción | Ejemplo | Herramienta típica |
|---|---|---|---|
| Estructurados | Filas y columnas con esquema | Tabla de ventas | SQL, Excel, pandas |
| Semiestructurados | Tienen estructura flexible | JSON de API, XML, logs | Python, Power Query |
| No estructurados | Sin esquema tabular | Texto, imágenes, audio | NLP, visión, búsqueda |

Un analista trabaja principalmente con datos estructurados y semiestructurados, pero debe entender que la calidad y el contexto también aplican a texto e imágenes.

### 6.3 El ecosistema de disciplinas

- **Data Analytics:** proceso de examinar datos para responder preguntas, detectar patrones y apoyar decisiones.
- **Business Intelligence:** conjunto de procesos y herramientas para entregar información confiable y visual a la organización.
- **Business Analytics:** aplicación de análisis (a menudo predictivo y prescriptivo) a problemas de negocio.
- **Data Science:** combina estadística, programación y conocimiento de negocio para explicar, predecir y experimentar.
- **Data Engineering:** construye y opera la infraestructura y los pipelines que mueven y almacenan datos.
- **Analytics Engineering:** modela datos analíticos con prácticas de ingeniería (SQL, dbt, tests, Git).

Las fronteras son difusas en empresas pequeñas. Lo importante es saber qué problema resuelve cada rol y cuándo pedir ayuda.

### 6.4 Ciclo de vida del dato

```mermaid
flowchart LR
    A[Necesidad] --> B[Captura / origen]
    B --> C[Almacenamiento]
    C --> D[Procesamiento]
    D --> E[Análisis]
    E --> F[Visualización]
    F --> G[Decisión]
    G --> H[Monitoreo]
    H --> A
```

En cada etapa hay riesgos: origen incompleto, almacenamiento duplicado, transformación mal documentada, análisis sesgado, visualización engañosa, decisión sin seguimiento.

### 6.5 Proceso analítico

1. **Entender el contexto:** área, decisión, stakeholders, restricciones.
2. **Definir la pregunta:** qué se quiere saber y para qué.
3. **Identificar datos:** fuentes, granularidad, periodo, calidad.
4. **Preparar:** limpiar, validar, transformar, documentar.
5. **Analizar:** descriptivo, diagnóstico, comparaciones, modelos.
6. **Validar:** contrastar con otras fuentes, revisar supuestos, buscar explicaciones alternativas.
7. **Comunicar:** hallazgos, evidencia, incertidumbre, recomendación.
8. **Medir el impacto:** ¿la decisión cambió algo? ¿qué aprendimos?

## 7. Funcionamiento interno: cómo se conecta todo

Un dashboard es la punta del iceberg. Debajo hay una fuente (ERP, CRM, archivo), un proceso de extracción, una capa de limpieza, un modelo de datos, métricas y reglas. Si una capa falla, el número visible puede ser incorrecto aunque el gráfico se vea bien.

Por eso el analista debe preguntar:

- ¿De dónde viene este número?
- ¿Qué grano tiene la tabla?
- ¿Qué filtros se aplicaron?
- ¿Qué se excluyó?
- ¿Cómo se calcula la métrica?
- ¿Qué cambiaría si el supuesto no se cumple?

## 8. Herramientas del módulo

No necesitas instalar nada para los conceptos, pero practicarás con:

- Excel o Google Sheets para tablas simples.
- PostgreSQL para consultas.
- Power BI para visualización.
- GitHub para documentar.

## 9. Caso empresarial: Comercial Andina S.A.C.

**Contexto:** distribuidora peruana de tecnología, mobiliario, insumos y servicios. La gerencia comercial observa que la venta crece, pero el margen no. Pide un análisis.

**Pregunta de negocio:** "¿Por qué crece la venta y no el margen, y qué deberíamos hacer?"

**Preguntas analíticas:**

1. ¿Cómo evolucionaron ventas, costo y margen por mes?
2. ¿Qué categorías y productos explican la caída del margen?
3. ¿El efecto viene de descuentos, mezcla de productos o costos?
4. ¿Qué canales y segmentos tienen peor margen?
5. ¿Qué acciones se pueden probar y cómo medir su efecto?

**Datos:** `ventas.csv`, `productos.csv`, `clientes.csv`.

**Análisis inicial:** calcular margen por mes, categoría y canal; descomponer la variación; comparar ticket y descuento promedio.

**Comunicación:** una página con 3 hallazgos, un gráfico de contribución y una recomendación priorizada.

## 10. Procedimiento paso a paso

1. Escribe el contexto en 5 líneas.
2. Formula una pregunta principal y 3-5 subpreguntas.
3. Define la unidad de análisis (venta, cliente, producto, mes).
4. Identifica las métricas y sus fórmulas.
5. Verifica que los datos cubran el periodo y el grano.
6. Haz un análisis descriptivo antes de buscar causas.
7. Propón al menos dos explicaciones alternativas.
8. Documenta supuestos y limitaciones.
9. Prepara una conclusión con recomendación y próximo paso.

## 11. Ejemplo de traducción de necesidad

| Necesidad del negocio | Pregunta analítica | Métrica | Decisión |
|---|---|---|---|
| "No sabemos si la promoción funcionó" | ¿Las ventas de la promoción crecieron más que las de comparación? | Uplift de ventas y margen | Repetir, ajustar o detener |
| "Se nos van los clientes" | ¿Qué segmentos dejan de comprar y después de cuánto tiempo? | Churn a 90 días | Campaña de retención |
| "El stock se acabó" | ¿Qué productos tienen mayor rotura y lead time? | Quiebres por producto | Reorden de compra |
| "El margen bajó" | ¿Qué mix, precio o costo explica la variación? | Contribución al margen | Política de descuentos |

## 12. Buenas prácticas

- Empieza por la decisión, no por el gráfico.
- Define las métricas antes de calcularlas.
- Documenta fuente, filtros y periodo.
- Separa hechos de interpretaciones.
- Presenta incertidumbre y limitaciones.
- Usa el principio de mínima sorpresa: que el número signifique lo que parece.
- Valida con una segunda fuente o un cálculo alternativo.

## 13. Errores frecuentes

- Confundir correlación con causalidad.
- Elegir la métrica porque es fácil, no porque responde la pregunta.
- Promediar promedios.
- Ocultar datos faltantes.
- Comparar periodos no comparables.
- Presentar un dashboard sin contexto.
- Usar "crecimiento" sin decir respecto a qué.
- Confundir margen bruto con utilidad neta.
- Cambiar la definición de un KPI a mitad del análisis.

## 14. Limitaciones

Los conceptos de este módulo son generales. La aplicación depende del sector, del modelo de negocio y de la calidad de los datos. No existe una métrica universal: el mismo KPI puede significar cosas distintas en dos empresas.

## 15. Documentación

Para cada análisis, deja un documento con:

- Contexto y decisión.
- Preguntas.
- Fuentes y periodo.
- Definiciones de métricas.
- Transformaciones.
- Supuestos.
- Resultados.
- Limitaciones.
- Recomendaciones.

Usa la [ficha de proyecto](../plantillas/ficha-de-proyecto.md) y la [definición de KPI](../plantillas/definicion-kpi.md).

## 16. Glosario del módulo

**Dato, información, conocimiento, decisión, KPI, métrica, dimensión, granularidad, ETL, BI, Data Analytics, Data Science, Data Engineering, Analytics Engineering, pipeline, stakeholder, data-driven.**

Ver [GLOSARIO.md](../GLOSARIO.md).

## 17. Referencias

- Microsoft Learn. *What is business intelligence?* <https://learn.microsoft.com/en-us/power-bi/fundamentals/service-what-is-business-intelligence>
- Microsoft Learn. *What is data analytics?* <https://learn.microsoft.com/en-us/training/modules/introduction-to-data-analytics/>
- IBM. *What is business intelligence?* <https://www.ibm.com/think/topics/business-intelligence>
- DAMA International. *DAMA-DMBOK: Data Management Body of Knowledge*.
- Kimball, R. y Ross, M. *The Data Warehouse Toolkit*.

**Fecha de consulta:** 2026-12-12.

---

**Siguiente:** [01-datos-analytics-bi.md](01-datos-analytics-bi.md) · **Volver:** [README](../README.md)
