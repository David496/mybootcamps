# Perfil profesional y roles en datos

> Qué hace realmente un analista de datos, en qué se diferencia de un científico, un ingeniero de datos y un analytics engineer, y qué competencias necesita para trabajar en Perú.

---

## 1. El mapa de roles

```mermaid
flowchart LR
    A[Fuentes: ERP, CRM, web, APIs] --> B[Data Engineer]
    B --> C[Data Warehouse / Lakehouse]
    C --> D[Analytics Engineer]
    D --> E[Modelo semántico]
    E --> F[Data Analyst / BI Analyst]
    F --> G[Decisiones de negocio]
    B --> H[Data Scientist]
    C --> H
    H --> G
    F --> I[Stakeholders]
```

Los límites no son rígidos. En una pyme, una sola persona puede hacer de todo. En una empresa grande, los roles se especializan. Un analista debe entender el ecosistema completo aunque no sea experto en cada capa.

### 1.1 Data Analyst

**Pregunta central:** ¿qué está pasando, por qué y qué deberíamos hacer con los datos?

Responsabilidades típicas:

- Entender el negocio y traducir preguntas en métricas.
- Extraer y limpiar datos de bases de datos, hojas de cálculo, APIs o sistemas.
- Validar la calidad y documentar supuestos.
- Analizar tendencias, segmentos, cohortes y desviaciones.
- Construir reportes y dashboards.
- Comunicar hallazgos y recomendaciones.
- Colaborar con BI, data engineering, marketing, finanzas u operaciones.

Herramientas: SQL, Excel, Power BI/Tableau, Python básico, Git.

### 1.2 BI Analyst / BI Developer

**Pregunta central:** ¿cómo entregamos información confiable y usable de forma sostenible?

Se enfoca más en la capa de BI:

- Modelo semántico y modelo dimensional.
- Power Query, DAX y visualización.
- Publicación, permisos, RLS, actualización.
- Requerimientos de reportes y gobierno básico.
- Performance y experiencia de usuario.

En algunas empresas, "BI Analyst" analiza datos; en otras, construye la plataforma de reportes. Hay que leer la descripción del puesto, no solo el título.

### 1.3 Analytics Engineer

**Pregunta central:** ¿cómo convertimos datos crudos en modelos analíticos confiables, versionados y testeables?

- Transforma datos con SQL/dbt.
- Diseña modelos dimensionales y capas de staging/intermediate/marts.
- Aplica tests de calidad, documentación y linaje.
- Colabora con data engineers y analistas.
- Usa Git, CI/CD y buenas prácticas de software.

Es un rol híbrido entre ingeniería y análisis. Requiere SQL avanzado, modelado, Git y comprensión de cloud.

### 1.4 Data Engineer

**Pregunta central:** ¿cómo movemos y almacenamos datos de forma segura, escalable y oportuna?

- Construye pipelines de ingestión y transformación.
- Administra warehouses, lakes y orquestadores.
- Maneja particiones, esquemas, rendimiento y costos.
- Implementa monitoreo, reintentos e idempotencia.
- Trabaja con APIs, streaming, batch y nube.

Herramientas: Python/Scala/Java, SQL, Airflow, dbt, Spark, Kafka, servicios cloud.

### 1.5 Data Scientist

**Pregunta central:** ¿qué patrón permite predecir o explicar un fenómeno con métodos estadísticos y de machine learning?

- Formula hipótesis y diseña experimentos.
- Entrena y valida modelos.
- Interpreta métricas y comunica incertidumbre.
- Trabaja con datos estructurados y no estructurados.

No es "el analista que usa Python". La diferencia está en el método, la profundidad estadística y el tipo de problemas.

### 1.6 Machine Learning Engineer

**Pregunta central:** ¿cómo llevamos modelos a producción de forma confiable?

- Ingeniería de features, entrenamiento, despliegue, monitoreo.
- MLOps, APIs, contenedores, escalabilidad.
- Colabora con data scientists y equipos de producto.

---

## 2. Comparación práctica

| Dimensión | Data Analyst | BI Analyst | Analytics Engineer | Data Engineer | Data Scientist |
|---|---|---|---|---|---|
| Foco | Responder preguntas de negocio | Entregar información confiable | Modelar datos analíticos | Mover y almacenar datos | Predecir/explicar |
| SQL | Alto | Alto | Muy alto | Muy alto | Medio-alto |
| Excel | Alto | Medio | Bajo | Bajo | Medio |
| Power BI | Alto | Muy alto | Medio | Bajo | Medio |
| Python | Medio | Bajo-medio | Medio | Alto | Muy alto |
| Estadística | Media | Media | Media | Baja-media | Alta |
| Modelado | Medio | Alto | Muy alto | Alto | Medio |
| Cloud | Básico | Básico | Medio | Alto | Medio |
| Comunicación | Muy alta | Alta | Media | Media | Alta |
| Git | Básico | Básico | Alto | Alto | Alto |

**Lectura:** un analista junior no necesita ser experto en todo. Necesita una base sólida en SQL, Excel, visualización, estadística descriptiva y comunicación, con capacidad de aprender.

---

## 3. Competencias de un analista junior

### 3.1 Técnicas

- SQL: `SELECT`, `WHERE`, `JOIN`, `GROUP BY`, `HAVING`, subconsultas, CTE, funciones de ventana básicas.
- Excel: tablas, fórmulas, búsquedas, agregaciones condicionales, tablas dinámicas, Power Query.
- Power BI: conexión, limpieza, modelo estrella, relaciones, medidas DAX, visualización, publicación.
- Estadística: media, mediana, dispersión, percentiles, correlación, interpretación.
- Python: lectura de CSV/Excel, pandas, limpieza, agrupaciones, gráficos, automatización.
- Calidad: nulos, duplicados, tipos, validaciones, documentación.
- Git: repositorio, commits, README, ramas.

### 3.2 Analíticas

- Formular preguntas respondibles con datos.
- Elegir la métrica correcta y definirla sin ambigüedad.
- Detectar sesgos, datos faltantes y limitaciones.
- Distinguir señal de ruido y correlación de causalidad.
- Priorizar hallazgos por impacto.
- Traducir resultados a recomendaciones.

### 3.3 Blandas

- Comunicación oral y escrita.
- Escucha activa y levantamiento de requerimientos.
- Gestión de expectativas.
- Trabajo con áreas no técnicas.
- Curiosidad y rigor.
- Ética y confidencialidad.

---

## 4. Matriz de competencias por nivel

| Competencia | Junior | Semi Senior | Senior |
|---|---|---|---|
| SQL | Consultas con joins y agregaciones | CTE, ventanas, optimización básica | Diseño, performance, modelado |
| Excel | Fórmulas y tablas dinámicas | Power Query, modelos | Automatización y gobierno |
| Power BI | Reportes simples | Modelo + DAX + Service | Arquitectura, performance, governance |
| Estadística | Descriptiva | Inferencia y experimentos | Métodos avanzados y causalidad |
| Python | Scripts y pandas | Pipelines y automatización | Ingeniería y escalabilidad |
| Negocio | Entiende KPIs | Propone métricas | Define estrategia analítica |
| Comunicación | Reporta | Presenta a gerencia | Influence y consultoría |
| Autonomía | Tareas guiadas | Proyectos completos | Lidera iniciativas |

---

## 5. Ruta de carrera en Perú

```mermaid
flowchart TD
    A[Asistente / Practicante de Datos] --> B[Analista de Datos Junior]
    B --> C[Analista de Datos / BI]
    C --> D[Analista Senior / BI Developer]
    D --> E[Analytics Engineer / Lead BI]
    D --> F[Data Scientist Junior]
    D --> G[Data Engineer]
    E --> H[Analytics Manager / Head of Data]
```

### Sectores y particularidades

- **Banca y finanzas:** riesgo, cobranza, fraude, cumplimiento, reporting regulatorio. Suelen pedir SQL fuerte y cuidado con datos sensibles.
- **Retail:** ventas, categorías, inventario, pricing, clientes, campañas. Excel y Power BI son muy valorados.
- **Telecomunicaciones:** churn, ARPU, tráfico, reclamos, operaciones. Grandes volúmenes y SQL.
- **Educación:** matrícula, retención, rendimiento, admisión.
- **Salud:** pacientes, atenciones, camas, tiempos de espera; alta sensibilidad de datos.
- **Logística:** entregas, costos, inventario, rutas, cumplimiento.
- **Sector público:** indicadores, presupuesto, transparencia, bases de datos heterogéneas.
- **Consultoría:** múltiples clientes, entregables rápidos, comunicación ejecutiva.
- **Tecnología:** producto, growth, experimentación, métricas de uso.

---

## 6. Mitos y realidades

| Mito | Realidad |
|---|---|
| "El analista solo hace gráficos" | El gráfico es la salida; el trabajo es formular, obtener, limpiar, validar e interpretar. |
| "Power BI es lo único que importa" | SQL y criterio de negocio suelen ser más determinantes para conseguir el primer empleo. |
| "Python es obligatorio para junior" | Es un diferenciador; muchas ofertas junior piden SQL + Excel + Power BI. |
| "Más certificados = mejor" | Un portafolio sólido y capacidad de explicar pesan más que acumular badges. |
| "Los datos siempre están limpios" | La mayor parte del tiempo se invierte en entender y preparar datos. |
| "Correlación implica causalidad" | No. Se necesita diseño causal, experimentos o supuestos explícitos. |
| "La IA hará todo" | La IA acelera; alguien debe validar, contextualizar y decidir. |

---

## 7. Cómo demostrar competencias sin experiencia formal

- Proyectos con problema, datos, método, resultados y limitaciones.
- Repositorios ordenados, con README y código reproducible.
- Un dashboard publicado con una narrativa clara.
- Un análisis SQL que responda una pregunta de negocio.
- Una presentación de 5 diapositivas con hallazgos y recomendaciones.
- Colaboración open source o voluntariado de datos.
- Prácticas, freelance pequeños o automatizaciones en tu trabajo actual.

No inventes experiencia. Describe lo que hiciste con precisión: "construí un pipeline en Python que procesa 6 500 transacciones sintéticas y genera un reporte semanal" es verificable; "lideré la transformación digital de una empresa" no.

---

## 8. Qué debe poder explicar un candidato junior

1. Un proyecto de principio a fin.
2. Por qué eligió esa métrica y no otra.
3. Cómo limpió los datos y qué supuestos hizo.
4. Cómo verificó que el resultado era correcto.
5. Qué limitaciones tiene el análisis.
6. Qué recomendación daría y con qué evidencia.
7. Qué haría diferente con más tiempo o mejores datos.

---

**Relacionado:** [Mercado laboral Perú](MERCADO-LABORAL-PERU.md) · [Portafolio](PORTAFOLIO.md) · [Empleabilidad](21-empleabilidad/README.md) · [Herramientas](HERRAMIENTAS.md)
