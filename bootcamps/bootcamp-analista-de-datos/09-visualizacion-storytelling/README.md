# Módulo 09 — Visualización de datos y storytelling

> Un tablero no es un adorno: es la interfaz donde alguien toma una decisión. Si esa interfaz confunde, la decisión se posterga o se toma con la intuición equivocada.

## Introducción

La visualización de datos es la última milla del trabajo analítico. De nada sirve una consulta SQL impecable, un modelo estadístico bien ajustado o un pipeline confiable si el resultado no se entiende y no mueve a la acción. Este módulo enseña a convertir datos en representaciones visuales correctas, accesibles y persuasivas, y a organizarlas en dashboards e informes que cuentan una historia con contexto, conflicto y resolución.

El enfoque no es decorativo. La pregunta central es siempre: **¿qué decisión debe facilitar esta visualización?** A partir de ella se eligen las métricas, el tipo de gráfico, la escala, el color, el nivel de detalle y el formato de entrega. Un gráfico puede ser estéticamente atractivo y, aun así, ser engañoso o inútil. También puede ser sobrio y simple, y ser exactamente lo que el comité de dirección necesita.

El módulo se apoya en el dataset sintético del bootcamp de una empresa ficticia, **Comercial Andina S.A.C.**, distribuidora peruana de tecnología, mobiliario, insumos y servicios. Entre enero de 2024 y noviembre de 2026 registra 6,500 líneas de venta, 3,304 pedidos y S/ 40,550,916.45 de venta neta, con un margen bruto de 34.54%. Esos datos permiten comparar un tablero mal diseñado con uno que realmente explica el negocio.

## Objetivos de aprendizaje

Al finalizar el módulo, el estudiante será capaz de:

- Explicar cómo la percepción visual y los principios de la Gestalt condicionan la lectura de un gráfico.
- Elegir el tipo de gráfico adecuado según la pregunta, el tipo de variable y la comparación requerida.
- Aplicar color, tipografía, jerarquía y espaciado con criterios funcionales y accesibles.
- Detectar gráficos engañosos: ejes truncados, doble escala, volumen 3D, áreas desproporcionadas y colores sin significado.
- Diseñar dashboards estratégicos, operativos y analíticos con una audiencia y una cadencia definidas.
- Construir una narrativa de negocio con estructura contexto-conflicto-resolución.
- Redactar un informe ejecutivo breve, con hallazgos, implicancias y recomendaciones.
- Verificar accesibilidad básica: contraste, etiquetas, alternativas textuales y uso no exclusivo del color.

## Importancia profesional

En Perú, muchas empresas están digitalizando sus áreas comerciales y financieras. El analista suele ser la persona que traduce una base de datos o un archivo Excel en la lámina que ve el gerente general. Esa lámina compite por atención con decenas de estímulos y suele revisarse en pocos minutos, a veces desde el celular. La claridad no es un lujo: es la condición para que el análisis tenga efecto.

También es una habilidad diferenciadora en entrevistas y portafolios. Un reclutador puede evaluar en segundos si un tablero tiene jerarquía, si las cifras están bien etiquetadas y si el gráfico elegido responde a una pregunta. Un dashboard ordenado comunica criterio profesional antes de que el candidato explique una sola línea de código.

Finalmente, la visualización es una herramienta de control. Un KPI mal representado puede ocultar una caída de margen, una concentración de clientes o un problema de inventario. La responsabilidad del analista incluye no solo calcular bien, sino representar sin distorsionar.

## Conocimientos previos

- Manejo básico de Excel o Google Sheets: tablas, filtros, gráficos y formato.
- Conocimientos de Power BI o Tableau a nivel de carga de datos y creación de visuales.
- SQL básico para obtener agregados por periodo, categoría y cliente.
- Estadística descriptiva: media, mediana, porcentaje, variación porcentual y distribución.
- Nociones de modelos de negocio: ingreso, costo, margen, cliente y canal.

## Mapa de temas

| Archivo | Contenido | Resultado esperado |
|---|---|---|
| [01-percepcion-diseno.md](01-percepcion-diseno.md) | Percepción visual, elección de gráficos, color, accesibilidad, jerarquía y ejemplos de dashboards malos y buenos. | Justificar cada decisión visual con una razón funcional y detectar representaciones engañosas. |
| [02-dashboards-narrativa.md](02-dashboards-narrativa.md) | Tipos de dashboard, wireframe, interactividad, narrativa contexto-conflicto-resolución e informe ejecutivo. | Diseñar un dashboard y escribir la historia que lo acompaña. |

## Desarrollo conceptual

### De los datos a la decisión

Una visualización eficaz responde tres preguntas en orden: **para quién es**, **qué debe decidir** y **qué evidencia necesita**. La audiencia determina el nivel de detalle y el vocabulario. Un jefe de almacén necesita ver quiebres y rotación por producto; un directorio necesita ver tendencia, margen y riesgo. La decisión determina la métrica y el periodo. La evidencia determina el gráfico y la anotación.

Cuando se invierte el orden —primero se elige el gráfico y después se busca qué mostrar— aparecen los tableros con veinte visuales que nadie usa. El diseño parte de la pregunta, no de la herramienta.

### Percepción y codificación visual

El ojo humano no lee gráficos como lee texto. Detecta primero posición, longitud, color y tamaño; procesa ángulos y áreas con menos precisión. Por eso una barra es mejor que un pastel para comparar valores, y una línea es mejor que una barra para mostrar una tendencia continua. La jerarquía de precisión de Cleveland y McGill sigue siendo una guía práctica: posición en una escala común, longitud, ángulo, área y color, en ese orden decreciente de exactitud.

Los principios de la Gestalt explican cómo agrupamos elementos: proximidad, similitud, continuidad, cierre y conexión. Un tablero que usa el mismo color para dos categorías distintas, o que separa lo que debería compararse, obliga al cerebro a trabajar de más. El diseño debe reducir ese esfuerzo, no aumentarlo.

### Elección del gráfico

No existe un gráfico universal. La tabla siguiente resume la relación entre pregunta y representación:

| Pregunta | Gráfico recomendado | Evitar |
|---|---|---|
| ¿Cómo cambió en el tiempo? | Línea, área apilada solo para composición | Pastel, barras agrupadas con muchas series |
| ¿Cómo se compara entre categorías? | Barras horizontales ordenadas | Pastel con muchas porciones, 3D |
| ¿Cuál es la composición? | Barra apilada 100%, árbol o tabla | Pastel con más de 5 categorías |
| ¿Cómo se distribuye? | Histograma, box plot, violin | Promedio único sin dispersión |
| ¿Existe relación? | Dispersión, burbuja con cautela | Línea que sugiere causalidad |
| ¿Dónde ocurre? | Mapa coroplético o de puntos | Mapa con colores arcoíris |
| ¿Cómo fluye? | Sankey, embudo | Barras sin etapas |

La decisión también depende de la precisión requerida. Para comparar magnitudes, barras. Para tendencia, líneas. Para composición, barras apiladas o una tabla. Para una sola cifra relevante, un KPI con contexto y comparación. Para explorar, un visual interactivo; para comunicar, una selección curada.

### Color, accesibilidad y jerarquía

El color debe tener significado, no solo variedad. Los colores categóricos distinguen grupos; los secuenciales muestran intensidad; los divergentes muestran desviaciones alrededor de un punto neutro. Una paleta de más de seis u ocho colores suele volverse ilegible. El color nunca debe ser el único canal: acompañarlo con etiquetas, formas o texto.

La accesibilidad exige contraste suficiente, tipografía legible, etiquetas directas y una descripción textual del hallazgo. Las guías WCAG recomiendan 4.5:1 para texto normal y 3:1 para texto grande y componentes gráficos. Un rojo y un verde pueden ser indistinguibles para una persona con daltonismo; usar además posición, patrón o etiqueta resuelve el problema.

La jerarquía visual se construye con tamaño, posición, contraste y espacio en blanco. El título debe enunciar el hallazgo, no describir el gráfico. “Ventas por categoría” es un rótulo; “Tecnología explica 43% del ingreso pero solo 26% del margen” es un hallazgo. La segunda frase ayuda a decidir.

### Dashboards que se usan

Un dashboard es una colección curada de visuales organizada alrededor de un proceso de decisión. Se distingue de un reporte porque es interactivo y recurrente, y de una exploración porque tiene una audiencia y un propósito definidos. Los dashboards estratégicos miran periodos largos y pocos indicadores; los operativos miran el día o la semana y buscan acción inmediata; los analíticos permiten segmentar y responder preguntas nuevas.

El diseño típico combina una fila de KPIs, una o dos visuales principales, filtros visibles y una zona de detalle. La regla de los cinco segundos sirve como prueba: al abrir, una persona debe entender qué pasó y qué requiere atención. Si necesita leer diez títulos para orientarse, el tablero falló.

### Narrativa y trabajo ejecutivo

Un informe ejecutivo no es un volcado de gráficos. Tiene una estructura: contexto (qué debía pasar), conflicto (qué pasó y por qué importa), resolución (qué se recomienda) y evidencia (anexos). La narrativa ordena la evidencia alrededor de una tensión y una decisión. Sin conflicto, el lector no sabe por qué debe prestar atención; sin resolución, no sabe qué hacer.

El analista debe separar observación de interpretación y de recomendación. “Las ventas cayeron 4.9% entre enero y noviembre de 2026 frente al mismo periodo de 2025” es una observación verificable. “La caída se explica por el canal Tienda” es una interpretación que requiere evidencia adicional. “Reasignar esfuerzo comercial al canal Distribuidor” es una recomendación que depende de capacidad, margen y riesgo. Mezclar los tres niveles es una fuente frecuente de errores.

## Herramientas del módulo

| Herramienta | Uso principal | Documentación |
|---|---|---|
| Power BI | Dashboards corporativos, modelado y DAX | [Microsoft Learn — Power BI](https://learn.microsoft.com/power-bi/) |
| Tableau | Análisis visual y storytelling | [Tableau Help](https://help.tableau.com/) |
| Looker Studio | Reportes web colaborativos | [Looker Studio Help](https://support.google.com/looker-studio/) |
| Python: matplotlib, seaborn, plotly | Visualización programática y automatización | [Matplotlib](https://matplotlib.org/stable/), [Plotly](https://plotly.com/python/) |
| Excel | Análisis rápido y gráficos básicos | [Microsoft Support](https://support.microsoft.com/excel) |
| ColorBrewer | Paletas accesibles para mapas y categorías | [ColorBrewer](https://colorbrewer2.org/) |

## Caso empresarial peruano: Comercial Andina S.A.C.

La gerencia comercial de Comercial Andina recibe cada lunes un tablero con doce gráficos. El primero es un pastel 3D de ventas por categoría, con una porción explotada y una leyenda al costado. El segundo muestra la evolución mensual con el eje Y truncado en S/ 700,000, de modo que una variación de 2% parece una caída catastrófica. El tercero compara ventas y margen porcentual en dos ejes, lo que invita a conclusiones falsas. Nadie sabe qué hacer con el tablero, pero todos lo aprueban.

La propuesta de rediseño parte de tres preguntas: ¿cómo evoluciona el ingreso?, ¿qué categoría sostiene el margen?, ¿dónde está el riesgo de concentración? Con los datos del periodo, la respuesta muestra que Tecnología aporta 43.0% del ingreso pero solo 26.0% de margen, mientras Servicios aporta 22.7% del ingreso y 45.1% de margen. Un pastel de ventas oculta esa diferencia; una barra ordenada de margen por categoría la hace evidente. El tablero nuevo usa una línea de venta mensual, una barra de margen por categoría, una tabla de variación por canal y una anotación que explica el hallazgo principal. Pasa de doce visuales a cinco, y de una pregunta retórica a una decisión concreta: revisar la mezcla comercial y la política de descuentos.

## Buenas prácticas

- Escribir el título como hallazgo y el subtítulo como contexto.
- Ordenar las barras por valor, salvo que exista un orden natural (meses, etapas).
- Empezar los ejes de barras en cero; si se usa un eje truncado en líneas, señalarlo explícitamente.
- Etiquetar directamente las series importantes y reducir la leyenda.
- Usar una sola escala por gráfico; si se necesitan dos unidades, separar en dos visuales.
- Mantener el mismo color para la misma categoría en todo el tablero.
- Incluir periodo, moneda, fuente y fecha de actualización.
- Probar el tablero con una persona ajena al análisis y pedirle que explique qué ve.
- Diseñar primero en blanco y negro; si funciona sin color, el color puede añadir énfasis.
- Documentar las definiciones de cada KPI y los filtros aplicados por defecto.

## Errores frecuentes

- Usar pasteles con muchas categorías o porciones de tamaños similares.
- Truncar el eje de barras para exagerar diferencias.
- Usar 3D, sombras o degradados que distorsionan áreas y longitudes.
- Colorear por estética y no por significado.
- Mezclar ventas en soles con márgenes porcentuales en un solo eje.
- Saturar con filtros y visuales que nadie usa.
- Mostrar promedios sin distribución ni tamaño de muestra.
- Ocultar el periodo, la fuente o la definición de la métrica.
- Confundir correlación con causalidad en un gráfico de líneas.
- Entregar un tablero sin una conclusión escrita.

## Limitaciones

La visualización no corrige datos malos. Un gráfico impecable sobre una tabla duplicada sigue siendo incorrecto. Tampoco reemplaza el contexto del negocio: una caída puede ser estacional, competitiva o un error de registro. Los datasets sintéticos del bootcamp permiten practicar el diseño, pero no representan el comportamiento real de una empresa peruana; las conclusiones del caso son didácticas y deben validarse con datos reales. Además, las guías de accesibilidad y las herramientas evolucionan; conviene revisar las versiones oficiales vigentes.

## Documentación y recursos

- [01-percepcion-diseno.md](01-percepcion-diseno.md): fundamentos de percepción, elección de gráficos y accesibilidad.
- [02-dashboards-narrativa.md](02-dashboards-narrativa.md): diseño de dashboards, narrativa e informe ejecutivo.
- [Microsoft Learn — Power BI](https://learn.microsoft.com/power-bi/): guías de visualización, modelado y publicación.
- [W3C — WCAG 2.2 Quick Reference](https://www.w3.org/WAI/WCAG22/quickref/): criterios de accesibilidad.
- [Financial Times — Visual Vocabulary](https://github.com/Financial-Times/chart-doctor/tree/main/visual-vocabulary): guía de selección de gráficos.
- [Storytelling with Data](https://www.storytellingwithdata.com/): recursos sobre narrativa visual.
- [ColorBrewer](https://colorbrewer2.org/): paletas para datos categóricos y secuenciales.

## Glosario

| Término | Definición |
|---|---|
| Codificación visual | Asignación de una variable a una propiedad visual: posición, longitud, color, tamaño o forma. |
| Atributo preatentivo | Característica visual que el cerebro procesa de forma rápida e inconsciente. |
| Chartjunk | Elementos decorativos que no aportan información y compiten con los datos. |
| Data-ink ratio | Proporción de tinta dedicada a los datos frente al total de tinta del gráfico. |
| Dashboard | Colección curada de visuales para monitorear y decidir sobre un proceso. |
| Jerarquía visual | Organización de elementos por importancia mediante tamaño, posición y contraste. |
| Alt text | Texto alternativo que describe el contenido de una imagen para lectores de pantalla. |
| Narrativa de datos | Secuencia contexto-conflicto-resolución que conecta evidencia con decisión. |
| KPI | Indicador clave vinculado a un objetivo, con fórmula, meta y responsable. |
| Escala truncada | Eje que no comienza en cero y exagera visualmente las diferencias. |

## Referencias

- Microsoft. *Power BI documentation*. https://learn.microsoft.com/power-bi/ (consultado 2026-12-12).
- W3C. *Web Content Accessibility Guidelines (WCAG) 2.2*. https://www.w3.org/WAI/WCAG22/quickref/ (consultado 2026-12-12).
- Financial Times. *Visual Vocabulary*. https://github.com/Financial-Times/chart-doctor/tree/main/visual-vocabulary (consultado 2026-12-12).
- Storytelling with Data. *Resources*. https://www.storytellingwithdata.com/ (consultado 2026-12-12).
- ColorBrewer. *Color Advice for Cartography*. https://colorbrewer2.org/ (consultado 2026-12-12).
- Cleveland, W. S. y McGill, R. (1984). *Graphical Perception: Theory, Experimentation, and Application to the Development of Graphical Methods*. Journal of the American Statistical Association.
- Knaflic, C. N. (2015). *Storytelling with Data: A Data Visualization Guide for Business Professionals*. Wiley.
