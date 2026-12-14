# Dato, información y el ecosistema de disciplinas

> Qué es realmente un dato, por qué no es lo mismo que información, y cómo se reparten el trabajo Data Analytics, BI, Data Science, Data Engineering y Analytics Engineering.

---

## 1. Qué es un dato

Un dato es una representación de un hecho, evento o característica. Puede ser un número, una fecha, un texto, una imagen o un registro de una transacción. Por sí solo, no explica nada.

Ejemplos:

| Dato | Contexto | Información |
|---|---|---|
| `1250` | Venta neta de la tienda de Lima el 2026-11-15 | La tienda de Lima vendió S/ 1 250 el 15 de noviembre |
| `0.18` | Descuento aplicado a un cliente corporativo | El cliente recibió 18 % de descuento |
| `-3` | Stock de un producto | El stock calculado es negativo: hay un problema de datos o de reposición |
| `42` | Edad de un cliente | Dato personal; requiere protección |

### Dato, información, conocimiento y sabiduría

```mermaid
flowchart LR
    A[Dato: 1250] --> B[Información: venta de Lima]
    B --> C[Conocimiento: cayó por falta de stock]
    C --> D[Decisión: reponer categoría A]
    D --> E[Resultado: recuperar margen]
```

- **Dato:** materia prima.
- **Información:** dato con contexto y significado.
- **Conocimiento:** información interpretada, relacionada con un modelo o experiencia.
- **Decisión:** acción elegida entre alternativas.
- **Sabiduría:** capacidad de decidir bien de forma sostenida, considerando consecuencias.

En analítica, la mayoría del trabajo consiste en pasar de dato a información y de información a conocimiento defendible.

---

## 2. Tipos de datos

### 2.1 Por estructura

| Tipo | Característica | Ejemplo | Cómo se analiza |
|---|---|---|---|
| Estructurado | Esquema fijo, tablas, tipos | Ventas, clientes | SQL, pandas, Excel |
| Semiestructurado | Etiquetas/claves, esquema flexible | JSON, XML, logs | Python, Power Query, parseo |
| No estructurado | Sin esquema tabular | Texto libre, imágenes, audio | NLP, visión, búsqueda |

### 2.2 Por naturaleza

- **Cuantitativos:** números (ingreso, cantidad, tiempo).
- **Cualitativos:** categorías o texto (canal, segmento, comentario).
- **Discretos:** valores contables (número de hijos, unidades).
- **Continuos:** valores medibles con decimales (monto, temperatura).
- **Temporales:** fechas y series de tiempo.
- **Geoespaciales:** latitud, longitud, distrito.
- **Datos personales:** identifican o hacen identificable a una persona; requieren protección legal y ética.

### 2.3 Por fuente

- **Internos:** ERP, CRM, ventas, inventario, RRHH.
- **Externos:** APIs, encuestas, datos abiertos, proveedores.
- **Generados por usuarios:** formularios, clics, reseñas.
- **Generados por sensores:** IoT, logs, GPS.

---

## 3. Data Analytics

**Definición operativa:** proceso de examinar datos para describir, explicar, predecir o recomendar algo, con un propósito de decisión.

Incluye:

- Formular preguntas.
- Obtener y preparar datos.
- Explorar y visualizar.
- Aplicar métodos estadísticos o de ML.
- Interpretar resultados.
- Comunicar hallazgos.

No es solo "reportar". Un reporte muestra lo que pasó; un análisis busca por qué y qué hacer.

### Tipos de análisis

| Tipo | Pregunta | Ejemplo | Riesgo |
|---|---|---|---|
| Descriptivo | ¿Qué pasó? | Ventas por mes | Quedarse en el pasado |
| Diagnóstico | ¿Por qué pasó? | Caída por categoría | Confundir causa con correlación |
| Predictivo | ¿Qué podría pasar? | Pronóstico de demanda | Sobreconfiar en el modelo |
| Prescriptivo | ¿Qué deberíamos hacer? | Priorizar clientes | Ignorar restricciones del negocio |

---

## 4. Business Intelligence

BI es el conjunto de procesos, tecnologías y prácticas para **entregar información confiable y comprensible** a las personas que toman decisiones. Incluye:

- Extracción y transformación de datos.
- Modelo de datos.
- Métricas y semántica.
- Reportes y dashboards.
- Distribución, permisos y actualización.
- Gobierno básico.

Un proyecto BI no termina cuando el dashboard se publica. Termina cuando alguien lo usa, confía en él y puede responder una pregunta sin pedir una consulta nueva.

### BI vs Data Analytics

| Dimensión | BI | Data Analytics |
|---|---|---|
| Foco | Información recurrente y confiable | Responder preguntas, a menudo ad hoc |
| Salida | Dashboard, reporte, modelo semántico | Análisis, modelo, recomendación |
| Cadencia | Diaria/semanal/mensual | Según la pregunta |
| Éxito | Adopción y confianza | Decisión informada |
| Herramientas | Power BI, Tableau, Looker | SQL, Python, Excel, estadística |

En la práctica se solapan. Un analista puede construir BI y un equipo de BI puede hacer análisis.

---

## 5. Business Analytics

Business Analytics aplica métodos analíticos a problemas de negocio, con énfasis en **explicar, predecir y optimizar**. Suele incluir:

- Análisis de rentabilidad.
- Pronósticos de demanda.
- Segmentación de clientes.
- Experimentación.
- Optimización de precios o inventario.

Es más una orientación de negocio que una herramienta. Un analista de BI puede hacer business analytics; un científico de datos también.

---

## 6. Data Science

Data Science combina:

- Estadística y probabilidad.
- Programación.
- Machine learning.
- Conocimiento de dominio.
- Comunicación.

Su objetivo es extraer conocimiento y hacer predicciones a partir de datos, muchas veces no estructurados o complejos. Un científico de datos suele diseñar experimentos, entrenar modelos y evaluar su validez.

**Diferencia práctica:** el analista responde preguntas del negocio con datos; el científico de datos construye modelos predictivos/estadísticos con mayor profundidad y suele trabajar con problemas menos definidos.

---

## 7. Data Engineering

Data Engineering construye la infraestructura para que los datos estén disponibles, íntegros y oportunos:

- Ingesta desde fuentes.
- Almacenamiento (warehouse, lake, lakehouse).
- Pipelines batch/streaming.
- Orquestación.
- Calidad y monitoreo.
- Seguridad y escalabilidad.

Un data engineer no suele ser responsable de la interpretación de negocio. Su cliente interno es el analista, el científico o la aplicación.

---

## 8. Analytics Engineering

Analytics Engineering es el puente entre Data Engineering y Analytics:

- Transforma datos crudos en modelos analíticos.
- Usa SQL y herramientas como dbt.
- Aplica tests, documentación y control de versiones.
- Diseña modelos dimensionales.
- Mantiene linaje y calidad.

Es un rol cada vez más común en equipos modernos. Para un analista, aprender sus prácticas (Git, tests, documentación) mejora la calidad de su trabajo aunque no cambie de título.

---

## 9. Comparación de roles

| Pregunta | Data Analyst | BI Analyst | Analytics Engineer | Data Engineer | Data Scientist |
|---|---|---|---|---|---|
| ¿Qué problema resuelve? | Decisión de negocio | Información confiable | Modelo analítico | Datos disponibles | Predicción/explicación |
| ¿Cuál es su salida? | Análisis/informe | Dashboard/modelo | Modelos testeables | Pipeline/plataforma | Modelo/experimento |
| ¿SQL? | Alto | Alto | Muy alto | Muy alto | Alto |
| ¿Programación? | Media | Baja-media | Media | Alta | Alta |
| ¿Estadística? | Media | Media | Media | Baja | Alta |
| ¿Negocio? | Alto | Alto | Medio | Medio | Medio-alto |

---

## 10. Ciclo de vida del dato

### 10.1 Etapas

1. **Definición:** qué dato necesitamos y para qué.
2. **Captura:** formularios, sensores, transacciones, APIs.
3. **Almacenamiento:** base de datos, archivo, lake.
4. **Procesamiento:** limpieza, integración, modelado.
5. **Análisis:** exploración, cálculos, modelos.
6. **Visualización:** dashboards, informes.
7. **Uso:** decisión, acción, seguimiento.
8. **Archivado/eliminación:** retención y privacidad.

### 10.2 Preguntas de control por etapa

| Etapa | Pregunta |
|---|---|
| Definición | ¿Qué decisión cambia con este dato? |
| Captura | ¿Quién lo genera y con qué regla? |
| Almacenamiento | ¿Dónde está, quién accede y cuánto tiempo se conserva? |
| Procesamiento | ¿Qué transformaciones se aplicaron y son reproducibles? |
| Análisis | ¿Qué supuestos y limitaciones existen? |
| Visualización | ¿Se entiende sin explicación adicional? |
| Uso | ¿Se midió el efecto? |
| Archivado | ¿Cumple la política de retención? |

---

## 11. Proceso de análisis en la práctica

### Paso 1: contexto

No empieces con "dame los datos". Pregunta:

- ¿Qué decisión se quiere tomar?
- ¿Quién la toma?
- ¿Qué alternativas existen?
- ¿Qué evidencia cambiaría la decisión?
- ¿Qué restricciones hay (tiempo, privacidad, presupuesto)?

### Paso 2: pregunta

Una buena pregunta es específica, medible y acotada:

- Mala: "¿cómo van las ventas?"
- Buena: "¿qué categorías explican la caída del margen bruto entre agosto y octubre de 2026 en Lima?"

### Paso 3: datos

Define:

- Fuente y propietario.
- Periodo.
- Grano.
- Cobertura.
- Calidad.
- Definiciones.

### Paso 4: preparación

Limpia, valida y documenta. No borres datos sin entender por qué existen.

### Paso 5: análisis

Empieza simple: totales, tendencias, segmentos, comparaciones. Luego investiga causas. No empieces con un modelo complejo.

### Paso 6: validación

- ¿El total coincide con finanzas?
- ¿Hay duplicados?
- ¿El periodo es comparable?
- ¿El resultado cambia si uso mediana en vez de media?
- ¿Hay una explicación alternativa?

### Paso 7: comunicación

Una conclusión debe tener:

- Hallazgo.
- Evidencia.
- Interpretación.
- Limitación.
- Recomendación.

### Paso 8: seguimiento

Un análisis sin seguimiento es una opinión con gráficos. Define cómo se medirá el efecto de la acción.

---

## 12. Ejemplo integrador

**Contexto:** una empresa de retail quiere saber por qué el margen cayó 4 puntos en el último trimestre.

**Preguntas:**

1. ¿La caída es por precio, costo o mezcla?
2. ¿Qué categorías contribuyen más?
3. ¿Afecta a todos los canales?
4. ¿Los descuentos explican la caída?
5. ¿Qué clientes concentran el margen?

**Datos:** ventas, productos, clientes, presupuesto.

**Análisis:**

- Margen por mes y categoría.
- Descomposición de la variación: efecto precio, costo y mix.
- Comparación de descuento promedio por canal.
- Contribución de cada categoría a la caída total.

**Conclusión posible:** "El 60 % de la caída se explica por mayores descuentos en dos categorías de tecnología, no por un aumento general de costos."

**Recomendación:** revisar la política de descuentos y establecer un límite por categoría, con seguimiento semanal.

**Limitación:** no hay datos de competencia ni elasticidad; la recomendación debe probarse.

---

## 13. Buenas prácticas

- Documenta la pregunta antes de los datos.
- Define el grano de cada tabla.
- Separa datos crudos, procesados y resultados.
- Usa nombres claros.
- Valida totales contra una fuente independiente.
- Distingue "no hay evidencia" de "evidencia de que no".
- Presenta la incertidumbre.
- Revisa sesgos.

## 14. Errores frecuentes

- Empezar por la herramienta.
- Aceptar la primera explicación.
- Usar datos de un periodo incompleto.
- Comparar grupos no comparables.
- Ocultar exclusiones.
- Confundir precisión con exactitud.
- Convertir una correlación en una recomendación causal.
- No medir el resultado de la acción.

## 15. Glosario

**Analítica, BI, Business Analytics, Data Science, Data Engineering, Analytics Engineering, pipeline, dato estructurado, semiestructurado, no estructurado, granularidad, fuente, linaje, calidad, KPI, dimensión, hecho, stakeholder.**

## 16. Referencias

- Microsoft Learn. *Introduction to data analytics*. <https://learn.microsoft.com/en-us/training/modules/introduction-to-data-analytics/>
- Microsoft Learn. *What is business intelligence?* <https://learn.microsoft.com/en-us/power-bi/fundamentals/service-what-is-business-intelligence>
- IBM. *What is data science?* <https://www.ibm.com/think/topics/data-science>
- DAMA International. *DAMA-DMBOK*.
- Kimball, R. y Ross, M. *The Data Warehouse Toolkit*.

**Consultado:** 2026-12-12.

---

**Volver al módulo:** [README.md](README.md) · **Siguiente:** [02-perfiles-proceso-preguntas.md](02-perfiles-proceso-preguntas.md)
