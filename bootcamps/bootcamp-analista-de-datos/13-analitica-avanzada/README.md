# Módulo 13 — Analítica avanzada

## Introducción

Los módulos anteriores te enseñaron a describir lo que pasó, a construir indicadores y a explicar un tablero. La analítica avanzada da el siguiente paso: usar métodos estadísticos y de aprendizaje automático para **explicar**, **pronosticar** y **segmentar** con un nivel de rigor que resista preguntas incómodas.

Este módulo no convierte a un analista en científico de datos de la noche a la mañana. Busca algo más útil para tu primer empleo: que puedas leer un modelo, cuestionar sus supuestos, calcular un pronóstico defendible y explicar a un gerente qué significa —y qué no significa— un resultado. La herramienta es importante; el criterio lo es más.

La idea central es simple: **todo modelo responde una pregunta de negocio dentro de un contexto**. Si no puedes nombrar la decisión que cambiará con el resultado, todavía no tienes un problema analítico; tienes una curiosidad.

## Objetivos de aprendizaje

Al finalizar el módulo podrás:

1. Formular una pregunta analítica con unidad de análisis, variable objetivo, horizonte y decisión asociada.
2. Ejecutar un análisis exploratorio (EDA) orientado a modelado, detectando faltantes, duplicados, valores atípicos y problemas de calidad.
3. Distinguir asociación de causalidad y explicar por qué una correlación no basta para recomendar una acción.
4. Ajustar e interpretar regresiones lineales, múltiples y logísticas, incluyendo coeficientes, intervalos y supuestos.
5. Descomponer una serie temporal, calcular medias móviles y construir pronósticos con Holt-Winters y ARIMA conceptual.
6. Segmentar clientes con K-means y perfilas en unidades de negocio, no solo en coordenadas.
7. Analizar cohortes, supervivencia básica y valores atípicos sin destruir información válida.
8. Diseñar y leer un test A/B con potencia, significancia y magnitud del efecto.
9. Reconocer sesgos comunes y comunicar limitaciones con honestidad.

## Importancia profesional

En Perú, las ofertas de analista de datos cada vez incluyen más Python, SQL y nociones de modelado. Bancos, retail, telecomunicaciones, fintech, salud y sector público necesitan pronosticar demanda, priorizar clientes, detectar anomalías y medir campañas. Un analista que solo produce reportes compite con muchas personas; uno que puede explicar por qué cambió un indicador, estimar el efecto de una acción y advertir cuándo un modelo no es confiable se vuelve un socio difícil de reemplazar.

También hay una razón defensiva: los modelos se usan para decidir créditos, precios, stock y campañas. Un analista que no entiende sus límites puede causar daño económico o reputacional. Este módulo insiste en la interpretación, la validación y la comunicación, no solo en ejecutar librerías.

## Conocimientos previos

- Estadística descriptiva e inferencial del módulo 05: media, mediana, desviación estándar, distribución, intervalo de confianza y prueba de hipótesis.
- Python para análisis del módulo 08: `pandas`, `matplotlib`, lectura de CSV y limpieza básica.
- SQL del módulo 04 y modelado dimensional del módulo 12.
- Indicadores de negocio del módulo 10.
- Álgebra básica: funciones lineales, logaritmos y interpretación de pendientes.

No necesitas cálculo avanzado ni teoría probabilística formal para seguir el módulo. Sí necesitas disposición a comprobar supuestos y a decir “no lo sé” cuando los datos no alcanzan.

## Mapa de temas

| Archivo | Contenido | Entregable práctico |
|---|---|---|
| [01-series-temporales-forecast.md](01-series-temporales-forecast.md) | Componentes de una serie, descomposición, media móvil, Holt-Winters, ARIMA conceptual, backtesting y pronóstico | Pronóstico mensual con intervalo y comparación contra baselines |
| [02-regresion-clustering-ab.md](02-regresion-clustering-ab.md) | Regresión lineal y logística, K-means, outliers, cohortes, supervivencia y test A/B | Modelo interpretado, segmentos accionables y lectura de un experimento |

## Desarrollo conceptual

### 1. De la pregunta al modelo

Antes de abrir un notebook, define cinco cosas:

1. **Unidad de análisis:** ¿una línea de venta, un cliente, una tienda, un mes?
2. **Variable objetivo:** ¿qué quieres explicar o predecir? Debe estar medida de forma consistente.
3. **Horizonte:** ¿una semana, un trimestre, un año? El horizonte condiciona el método y la cantidad de datos.
4. **Decisión:** ¿qué harás distinto según el resultado? ¿Reponer stock, llamar a un cliente, lanzar una campaña?
5. **Costo del error:** no es lo mismo equivocarte en un pronóstico de demanda que en un modelo de crédito.

Un modelo sin decisión asociada es un ejercicio intelectual. Un modelo con decisión, en cambio, exige pensar en el costo de los falsos positivos y falsos negativos, en la facilidad de implementación y en quién revisará el resultado.

### 2. EDA y calidad de datos

El EDA para modelado no es “hacer muchos gráficos”. Es responder preguntas concretas: ¿cuántas observaciones hay por periodo?, ¿la granularidad es homogénea?, ¿hay duplicados?, ¿los faltantes son aleatorios o sistemáticos?, ¿los valores extremos son errores o eventos reales?

Revisa siempre:

- Cobertura temporal y frecuencia.
- Duplicados por clave de negocio.
- Faltantes por columna y por segmento.
- Distribuciones y asimetría.
- Valores imposibles (ventas negativas, edades de 200 años, fechas futuras).
- Consistencia entre tablas y monedas.
- Fugas de información: variables que se conocen después del evento que intentas predecir.

### 3. Correlación no es causalidad

Dos variables se correlacionan cuando cambian juntas. Eso puede deberse a causalidad, a un tercer factor (confusión), a causalidad inversa, a selección de la muestra o a simple coincidencia. Ejemplo de negocio: los clientes que usan la app compran más. ¿La app aumenta la compra o los clientes más activos son quienes adoptan la app? Sin un diseño que aísle el efecto, no lo sabes.

La regresión múltiple **ajusta** por variables observadas, pero no elimina confusores no medidos. Sirve para describir asociaciones condicionales y para pronosticar; para afirmar causalidad se necesitan experimentos o diseños cuasiexperimentales con supuestos explícitos.

### 4. Regresión: explicar y pronosticar

La regresión lineal modela una variable continua como combinación de predictores. La regresión logística modela la probabilidad de un evento binario. En ambos casos, el valor profesional está en interpretar el signo, la magnitud y la incertidumbre de los coeficientes, no solo en mirar el R².

Preguntas que debes hacerte: ¿el coeficiente tiene sentido de negocio?, ¿es estable entre periodos?, ¿hay multicolinealidad?, ¿los residuos muestran un patrón?, ¿el modelo se evaluó en datos que no vio? En el archivo 02 se desarrollan estos puntos con código y ejemplos.

### 5. Series temporales y pronóstico

Una serie temporal tiene dependencia en el tiempo: el valor de hoy se parece al de ayer y al del mismo mes del año pasado. Esa dependencia se modela con tendencia, estacionalidad, ciclos y ruido. Pronosticar es proyectar un patrón bajo supuestos; si el contexto cambia —un competidor nuevo, una regulación, una crisis— el patrón puede dejar de valer.

El flujo profesional es: graficar, descomponer, construir baselines, probar uno o dos métodos, validar en ventanas temporales y entregar un intervalo, no solo un número. Un pronóstico puntual sin rango de error transmite una precisión falsa.

### 6. Segmentación, cohortes y supervivencia

K-means agrupa observaciones parecidas, pero no decide por ti qué hacer con los grupos. El valor está en perfilar cada segmento y traducirlo a acciones: clientes de alto valor y baja frecuencia, cuentas dormidas, compradores de una sola categoría.

Las cohortes agrupan clientes por su fecha de adquisición y siguen su comportamiento en el tiempo. La supervivencia modela el tiempo hasta un evento —abandono, recompra, falla— y maneja observaciones censuradas, es decir, clientes que aún no han vivido el evento al cierre del análisis. Ambas técnicas responden preguntas que un promedio global oculta.

### 7. Experimentación y sesgos

Un test A/B compara dos versiones con asignación aleatoria. La aleatoriedad es lo que permite atribuir la diferencia al tratamiento. Sin ella, quedas en el terreno observacional. Incluso con un experimento, hay riesgos: mirar los resultados demasiadas veces, detenerse cuando el resultado es favorable, medir varias métricas sin corregir, o ignorar efectos heterogéneos.

Los sesgos más frecuentes en analítica son el de supervivencia (analizar solo a quienes siguen activos), el de selección (comparar grupos que ya eran distintos), el de confirmación (buscar evidencia para la hipótesis favorita), la paradoja de Simpson (la relación se invierte al segmentar) y la fuga de información. En el archivo 02 se explican con ejemplos y mitigaciones.

### 8. Ética, privacidad y uso responsable

Trabajarás con datos de personas. En Perú, la Ley 29733 de Protección de Datos Personales establece obligaciones sobre consentimiento, finalidad y seguridad. No necesitas ser abogado, pero sí debes preguntar si tienes base legal para usar una variable, si puedes reidentificar a alguien y si el modelo podría discriminar a un grupo.

Un modelo puede ser técnicamente correcto y socialmente inaceptable. La revisión humana, la documentación de supuestos y la posibilidad de impugnar una decisión son parte del trabajo.

## Herramientas del módulo

| Herramienta | Uso en el módulo |
|---|---|
| `pandas` | Manipulación, agregación temporal, cohortes y uniones |
| `numpy` | Cálculos numéricos y métricas |
| `statsmodels` | Regresión, logística, descomposición, Holt-Winters y ARIMA |
| `scikit-learn` | K-means, escalado, métricas y validación |
| `matplotlib` / `seaborn` | Visualización exploratoria y diagnósticos |
| `lifelines` | Kaplan-Meier y pruebas de supervivencia |
| Jupyter Notebook | Narrativa reproducible del análisis |
| Git | Versionado de notebooks y scripts |

Los ejemplos usan los archivos sintéticos de `datasets/raw/`, en particular `ventas.csv`, `clientes.csv` y `productos.csv`. No son datos reales de una empresa peruana; fueron generados para el bootcamp.

## Caso empresarial peruano

**Comercial Andina S.A.C.** es una distribuidora ficticia de tecnología, mobiliario e insumos con operaciones en Lima, Arequipa, Trujillo y Cusco. Su base sintética contiene 6 500 líneas de venta entre enero de 2024 y noviembre de 2026, 80 clientes y cuatro canales. La gerencia comercial quiere preparar el presupuesto 2027 y reducir la dependencia de unos pocos clientes.

Preguntas del caso:

1. **Pronóstico:** ¿cuánto se espera vender entre enero y marzo de 2027? Se necesita un rango, no solo un número.
2. **Rentabilidad:** ¿qué factores se asocian con un margen porcentual más bajo: descuento, canal, segmento o categoría?
3. **Retención:** ¿qué clientes tienen mayor riesgo de no volver a comprar en los próximos 90 días?
4. **Segmentación:** ¿qué grupos de clientes justifican una acción comercial distinta?
5. **Experimento:** ¿un descuento adicional de 10 % aumenta la recompra lo suficiente para pagar el margen sacrificado?

Entregables esperados: un notebook reproducible, una nota ejecutiva de una página con supuestos y limitaciones, y un tablero con los segmentos y el pronóstico. El caso no busca “la respuesta correcta”, sino una cadena de decisiones defendible.

## Buenas prácticas

1. Empieza por la pregunta y la decisión, no por el algoritmo.
2. Documenta la granularidad, el periodo, las exclusiones y la versión de los datos.
3. Separa datos de entrenamiento, validación y prueba; en series temporales, respeta el orden cronológico.
4. Incluye baselines simples: promedio, último valor, mismo mes del año anterior.
5. Reporta métricas de error y también el significado de negocio.
6. Revisa supuestos y diagnósticos antes de interpretar coeficientes.
7. Cuantifica la incertidumbre con intervalos o intervalos de confianza.
8. Versiona el código y fija semillas aleatorias para que el análisis sea reproducible.
9. Pide revisión a alguien que no haya construido el modelo.
10. Cierra con limitaciones y próximos pasos concretos.

## Errores frecuentes

- Usar validación cruzada aleatoria en datos temporales y “predecir el pasado”.
- Incluir en el modelo variables que solo se conocen después del resultado.
- Interpretar un coeficiente correlacional como efecto causal.
- Elegir el modelo con mejor R² sin revisar residuos ni capacidad de generalización.
- Comparar métricas entre modelos evaluados con muestras distintas.
- Eliminar todos los outliers sin investigar si son errores o clientes corporativos legítimos.
- Ajustar un ARIMA con muy pocos ciclos y presentar el resultado como certeza.
- Reportar un test A/B sin tamaño de muestra, potencia ni intervalo.
- Cambiar la definición de la métrica a mitad del análisis para que “salga bien”.
- Ocultar limitaciones porque el patrocinador quiere una respuesta rápida.

## Limitaciones

Los datos del bootcamp son sintéticos y de tamaño reducido: 80 clientes y 35 meses de historia. Eso alcanza para aprender el método, pero no para estimar efectos causales estables ni para entrenar modelos complejos. Los ejemplos de pronóstico con Holt-Winters o ARIMA son ilustrativos; en producción se necesitan más ciclos, validación continua y conocimiento del negocio.

Ningún método de este módulo reemplaza el juicio humano, la auditoría de datos ni la revisión legal. Los resultados son condicionales al periodo, a las variables disponibles y a los supuestos elegidos. La analítica avanzada es una herramienta de apoyo a la decisión, no una bola de cristal.

## Documentación y recursos

| Tema | Documentación oficial |
|---|---|
| `pandas` | https://pandas.pydata.org/docs/ |
| `statsmodels` | https://www.statsmodels.org/stable/index.html |
| Descomposición estacional | https://www.statsmodels.org/stable/generated/statsmodels.tsa.seasonal.seasonal_decompose.html |
| Holt-Winters | https://www.statsmodels.org/stable/generated/statsmodels.tsa.holtwinters.ExponentialSmoothing.html |
| ARIMA | https://www.statsmodels.org/stable/generated/statsmodels.tsa.arima.model.ARIMA.html |
| `scikit-learn` | https://scikit-learn.org/stable/ |
| K-means | https://scikit-learn.org/stable/modules/generated/sklearn.cluster.KMeans.html |
| Métricas de regresión | https://scikit-learn.org/stable/modules/model_evaluation.html |
| `lifelines` | https://lifelines.readthedocs.io/en/latest/ |

## Glosario

- **Baseline:** modelo de referencia simple contra el cual se compara una propuesta.
- **Causalidad:** relación en la que un cambio en una variable produce un cambio en otra bajo condiciones controladas.
- **Censura:** situación en la que un evento no se observó durante el periodo de estudio, pero la unidad aún podría experimentarlo.
- **Coeficiente:** cambio esperado en la variable dependiente por unidad de cambio en un predictor, manteniendo lo demás constante.
- **Cohorte:** grupo de unidades que comparten un evento inicial, por ejemplo, el mes de primera compra.
- **Confusor:** variable que influye tanto en el tratamiento como en el resultado y distorsiona la asociación.
- **Estacionalidad:** patrón que se repite en intervalos regulares, como meses o días de la semana.
- **Fuga de información (leakage):** uso de datos que no estarían disponibles al momento de predecir.
- **Multicolinealidad:** correlación alta entre predictores que dificulta separar sus efectos.
- **Potencia estadística:** probabilidad de detectar un efecto de un tamaño dado cuando existe.
- **Serie estacionaria:** serie cuya media, varianza y autocorrelación no cambian sistemáticamente con el tiempo.
- **Tendencia:** dirección de largo plazo de una serie.

## Referencias oficiales

- `pandas` development team. *pandas documentation*. https://pandas.pydata.org/docs/ (consultado el 2026-12-12).
- `statsmodels` development team. *statsmodels documentation*. https://www.statsmodels.org/stable/index.html (consultado el 2026-12-12).
- `scikit-learn` developers. *scikit-learn: Machine Learning in Python*. https://scikit-learn.org/stable/ (consultado el 2026-12-12).
- Cameron Davidson-Pilon. *lifelines documentation*. https://lifelines.readthedocs.io/en/latest/ (consultado el 2026-12-12).
- Congreso de la República del Perú. *Ley 29733, Ley de Protección de Datos Personales*. https://www.gob.pe/institucion/minjus/normas-legales/243470-29733 (consultado el 2026-12-12).
