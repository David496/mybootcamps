# Glosario de datos, BI y analítica

> Términos que aparecen en ofertas, entrevistas y proyectos. No es un diccionario exhaustivo; está orientado a un analista junior que necesita hablar con precisión.

---

## A

**ACID.** Propiedades de una transacción de base de datos: atomicidad, consistencia, aislamiento y durabilidad.

**Agregación.** Operación que resume muchas filas en un valor: `SUM`, `AVG`, `COUNT`, `MIN`, `MAX`.

**Algoritmo.** Conjunto de pasos para resolver un problema o aprender un patrón a partir de datos.

**Análisis descriptivo.** Describe qué pasó (ventas por mes, ticket promedio).

**Análisis diagnóstico.** Busca por qué pasó (caída de margen por categoría, cliente o canal).

**Análisis predictivo.** Estima qué podría pasar (forecast, probabilidad de churn).

**Análisis prescriptivo.** Recomienda acciones (qué precio, qué cliente priorizar).

**Analytics Engineer.** Rol que transforma datos en modelos analíticos confiables usando SQL, dbt, Git y buenas prácticas de ingeniería.

**Anomalía.** Valor o patrón que se desvía de lo esperado; requiere contexto antes de llamarlo error.

**API.** Interfaz que permite a un programa solicitar datos o servicios a otro.

**Atribución.** Asignar un resultado (venta, conversión) a un canal o campaña. Depende de un modelo y tiene limitaciones.

## B

**Base de datos relacional.** Colección de tablas con filas, columnas, claves y relaciones.

**BI (Business Intelligence).** Conjunto de procesos, tecnologías y prácticas para convertir datos en información útil para decidir.

**BigQuery.** Data warehouse serverless de Google Cloud.

**Boxplot.** Gráfico que muestra mediana, cuartiles y valores atípicos.

## C

**CAC (Customer Acquisition Cost).** Costo de adquirir un cliente: inversión / nuevos clientes.

**Calidad de datos.** Grado en que los datos cumplen requisitos de exactitud, completitud, consistencia, validez y unicidad.

**Cardinalidad.** Número de valores distintos de una columna; en relaciones, tipo de correspondencia (1:1, 1:N, N:M).

**Cohorte.** Grupo de individuos que comparten un evento en el tiempo (por ejemplo, alta en un mes).

**CTE (Common Table Expression).** Consulta temporal nombrada con `WITH` para organizar SQL.

**Churn.** Pérdida de clientes o usuarios en un periodo. Su definición depende de la ventana y del negocio.

**CLV / LTV.** Valor de vida del cliente; ingreso o margen esperado durante su relación.

**Correlación.** Relación estadística entre dos variables; no implica causalidad.

**Cubo OLAP.** Estructura multidimensional para analizar datos por dimensiones.

## D

**DAX.** Lenguaje de fórmulas de Power BI para medidas y columnas calculadas.

**Data Analyst.** Profesional que obtiene, limpia, analiza y comunica datos para responder preguntas de negocio.

**Data Engineer.** Profesional que construye y mantiene pipelines, almacenamiento y plataformas de datos.

**Data Lake.** Repositorio que almacena datos en bruto, estructurados y no estructurados.

**Data Mart.** Subconjunto de un data warehouse orientado a un área o caso.

**Data Warehouse.** Repositorio analítico integrado, histórico y orientado a consultas.

**DataFrame.** Estructura tabular de pandas con filas y columnas etiquetadas.

**Dataset.** Conjunto de datos organizado para un análisis.

**Dimensión.** Contexto que describe un hecho: cliente, producto, fecha, canal.

**Dimensión calendario.** Tabla con fechas, años, meses y atributos para análisis temporal.

**DirectQuery.** Modo de Power BI que consulta la fuente en tiempo real en lugar de importar.

**Direct Lake.** Modo de Power BI/Fabric que lee archivos Delta de OneLake con rendimiento cercano a Import.

**DW / DWH.** Abreviatura de Data Warehouse.

## E

**EDA (Exploratory Data Analysis).** Análisis exploratorio para entender distribución, relaciones, valores faltantes y anomalías.

**ELT.** Extract, Load, Transform: se carga primero y se transforma en el destino.

**ETL.** Extract, Transform, Load: se transforma antes de cargar.

**Escalabilidad.** Capacidad de un sistema para crecer en datos o usuarios sin degradarse.

**Esquema estrella.** Modelo con una tabla de hechos central y dimensiones alrededor.

**Esquema copo de nieve.** Esquema estrella con dimensiones normalizadas en subdimensiones.

**Estadística inferencial.** Métodos para generalizar de una muestra a una población, con incertidumbre.

**Experimento A/B.** Prueba controlada que compara dos variantes para estimar un efecto causal.

## F

**Fact table / tabla de hechos.** Tabla central con eventos medibles (ventas, movimientos) y claves a dimensiones.

**Filtro.** Condición que restringe las filas o valores que participan en un cálculo.

**Forecast.** Pronóstico de valores futuros.

**Funnel.** Secuencia de etapas (impresión → clic → lead → conversión) para analizar conversión.

## G

**Grano / granularidad.** Nivel de detalle que representa una fila (una venta, una línea, un día, un cliente).

**Gobierno de datos.** Políticas, roles y procesos para gestionar disponibilidad, calidad, seguridad y uso de datos.

## H

**Hecho.** Evento de negocio medible (una venta, una atención, un movimiento).

**Histograma.** Gráfico de distribución de frecuencias.

## I

**Idempotencia.** Propiedad de un proceso que puede ejecutarse varias veces y produce el mismo resultado.

**Índice.** Estructura de base de datos que acelera búsquedas a costa de escritura y espacio.

**Ingeniería de features.** Creación de variables derivadas para mejorar un modelo.

**Integridad referencial.** Garantía de que una clave foránea apunta a una clave primaria válida.

## J

**JOIN.** Operación SQL que combina filas de dos o más tablas según una condición.

**JSON.** Formato de datos semiestructurado basado en pares clave-valor.

## K

**KPI (Key Performance Indicator).** Métrica clave vinculada a un objetivo estratégico, con definición, fórmula, meta, frecuencia y responsable.

**K-means.** Algoritmo de clustering que agrupa puntos en k grupos minimizando distancias al centroide.

## L

**Lakehouse.** Arquitectura que combina data lake y warehouse sobre almacenamiento abierto.

**Lago de datos / Data Lake.** Ver *Data Lake*.

**Linaje de datos.** Trazabilidad del origen y las transformaciones de un dato.

**LLM.** Modelo de lenguaje grande; genera texto a partir de patrones aprendidos.

## M

**Machine Learning.** Métodos que aprenden patrones de datos para predecir, clasificar o agrupar.

**Medida.** Cálculo dinámico en Power BI que se evalúa según el contexto de filtro.

**Metadata / metadatos.** Datos que describen otros datos: nombre, tipo, origen, dueño, definición.

**Modelo dimensional.** Diseño de datos para análisis, con hechos y dimensiones.

**Modelo semántico.** Capa que expone tablas, relaciones y medidas a herramientas de BI.

**Muestra.** Subconjunto de una población usado para estimar algo.

## N

**Normalización.** Organización de tablas para reducir redundancia y anomalías de actualización.

**NULL.** Valor desconocido o ausente en SQL; no es cero ni cadena vacía.

**Nube / Cloud.** Servicios de cómputo y almacenamiento bajo demanda.

## O

**OLAP.** Procesamiento analítico orientado a consultas agregadas y multidimensionales.

**OLTP.** Procesamiento transaccional orientado a operaciones diarias.

**Outlier.** Valor atípico; puede ser error, evento raro o señal de negocio.

## P

**Pandas.** Librería de Python para manipulación y análisis de datos tabulares.

**Pipeline.** Serie de pasos automatizados para mover y transformar datos.

**Power Query.** Herramienta de extracción y transformación de datos en Excel y Power BI.

**Power Pivot.** Motor de modelo de datos y DAX en Excel.

**Predictivo.** Ver *Análisis predictivo*.

**Procedimiento almacenado.** Bloque de SQL guardado y ejecutable en el servidor.

## Q

**Query folding.** Capacidad de Power Query de traducir transformaciones a una consulta nativa de la fuente.

## R

**Rango intercuartílico (IQR).** Diferencia entre el tercer y primer cuartil; base para detectar outliers.

**Regresión.** Modelo que estima la relación entre una variable objetivo y una o más predictoras.

**Retención.** Proporción de clientes/usuarios que vuelven después de un periodo.

**RFM.** Segmentación por Recencia, Frecuencia y Valor monetario.

**RLS (Row-Level Security).** Seguridad que filtra filas según el usuario o rol.

**ROAS.** Retorno de la inversión publicitaria: ingresos atribuidos / costo.

**Rotación de inventario.** Costo de ventas / inventario promedio.

## S

**SCD (Slowly Changing Dimension).** Técnica para manejar cambios históricos en dimensiones.

**Scikit-learn.** Librería de machine learning en Python.

**Sesgo.** Error sistemático en datos, muestreo, medición o interpretación.

**Snowflake.** Plataforma cloud de data warehouse.

**Spark.** Motor distribuido de procesamiento de datos.

**SQL.** Lenguaje para consultar y manipular bases de datos relacionales.

**Star schema.** Ver *Esquema estrella*.

**Stock.** Unidades disponibles de un producto en un almacén.

## T

**Tabla de hechos.** Ver *Fact table*.

**Tableau.** Herramienta de visualización y BI.

**Time intelligence.** Funciones DAX para comparar periodos (YTD, mismo periodo año anterior).

**Transformación.** Cambio aplicado a los datos: limpieza, conversión, agregación, join.

## U

**Upsert.** Operación que inserta si el registro no existe o actualiza si existe.

## V

**Validación.** Comprobación de que los datos o resultados cumplen reglas y expectativas.

**Variable categórica.** Variable con valores discretos (canal, región, segmento).

**Variable numérica.** Variable medida en escala numérica (ingreso, cantidad, tiempo).

**Ventana (SQL).** Conjunto de filas relacionadas con la fila actual para calcular rankings, acumulados o comparaciones.

## W

**Window function.** Función SQL que calcula sobre una ventana sin colapsar las filas.

**Workspace.** Espacio de Power BI donde se publican y comparten reportes y modelos.

## X / Z

**XML.** Formato de datos semiestructurado con etiquetas.

**Z-score.** Número de desviaciones estándar respecto a la media; útil para normalizar y detectar outliers.

---

**Relacionado:** [README](README.md) · [Estadística](05-estadistica/README.md) · [SQL](04-sql/README.md) · [Power BI](07-power-bi/README.md)
