# Módulo 05 — Estadística aplicada al análisis de datos

> La estadística no es una colección de fórmulas: es la forma de medir, comparar y decidir con incertidumbre. Un analista que no entiende variabilidad puede convertir una anécdota en una conclusión falsa.

---

## 1. Introducción

Cada vez que calculas un promedio, comparas dos meses o dices que un cliente "está en riesgo", estás usando estadística. Este módulo enseña los fundamentos con ejemplos numéricos y de negocio, sin asumir formación matemática avanzada.

El objetivo no es convertirte en estadístico, sino en un analista que:

- Entiende qué mide cada indicador.
- Distingue señal de ruido.
- Reconoce cuándo una diferencia es relevante.
- Comunica incertidumbre.
- No confunde correlación con causalidad.

## 2. Objetivos de aprendizaje

1. Diferenciar población, muestra y unidad de análisis.
2. Clasificar variables y escalas de medición.
3. Calcular e interpretar medidas de tendencia central y dispersión.
4. Construir tablas de frecuencia, histogramas y boxplots.
5. Detectar valores atípicos con criterios estadísticos.
6. Entender probabilidad, probabilidad condicional y Bayes.
7. Reconocer distribuciones normal, binomial y Poisson.
8. Calcular e interpretar intervalos de confianza.
9. Plantear una prueba de hipótesis y leer un valor p.
10. Interpretar correlación, covarianza y regresión lineal.
11. Aplicar todo a KPIs, tendencias y comparaciones de negocio.
12. Reconocer limitaciones y errores comunes.

## 3. Importancia profesional

En una entrevista pueden pedirte:

- "El ticket promedio subió. ¿Eso significa que el negocio mejoró?"
- "¿Cómo sabes que la campaña funcionó?"
- "¿Qué diferencia hay entre media y mediana?"
- "¿Por qué no deberías eliminar todos los outliers?"
- "¿Qué significa un valor p de 0.03?"

Un analista que responde con matices transmite rigor. Uno que dice "el promedio subió, entonces funcionó" transmite riesgo.

## 4. Conocimientos previos

- Aritmética: suma, división, porcentajes.
- Lectura de tablas y gráficos.
- Módulo 01: métricas y KPIs.
- Disposición a calcular a mano antes de usar software.

## 5. Mapa del módulo

| Archivo | Contenido |
|---|---|
| [01-descriptiva.md](01-descriptiva.md) | Población, variables, medidas, distribuciones, outliers |
| [02-probabilidad-inferencia.md](02-probabilidad-inferencia.md) | Probabilidad, Bayes, distribuciones, IC, hipótesis |
| [03-correlacion-regresion.md](03-correlacion-regresion.md) | Covarianza, correlación, regresión, supuestos |
| [04-estadistica-empresarial.md](04-estadistica-empresarial.md) | Tendencias, grupos, KPIs, causalidad, errores |

## 6. Desarrollo conceptual

### 6.1 Población y muestra

- **Población:** conjunto completo que te interesa (todos los clientes de la empresa).
- **Muestra:** subconjunto que observas (clientes encuestados).
- **Unidad de análisis:** qué representa una fila (cliente, transacción, producto, mes).

Una muestra mal seleccionada produce conclusiones sesgadas aunque el cálculo sea correcto.

### 6.2 Variables

| Tipo | Ejemplo | Operaciones |
|---|---|---|
| Cualitativa nominal | canal, ciudad | Frecuencias, moda |
| Cualitativa ordinal | satisfacción (bajo/medio/alto) | Frecuencias, mediana |
| Cuantitativa discreta | número de compras | Media, mediana, conteos |
| Cuantitativa continua | monto, tiempo | Media, desviación, percentiles |

### 6.3 Escalas de medición

- **Nominal:** etiquetas sin orden (canal).
- **Ordinal:** orden sin distancia constante (nivel socioeconómico).
- **Intervalo:** distancia constante, cero arbitrario (temperatura en °C).
- **Razón:** distancia constante, cero absoluto (ventas en soles).

No calcules promedios de variables nominales. No interpretes una escala ordinal como si las distancias fueran iguales.

### 6.4 Medidas de tendencia central

- **Media:** suma / n. Sensible a outliers.
- **Mediana:** valor central al ordenar. Robusta.
- **Moda:** valor más frecuente.

Ejemplo: ventas `[100, 120, 130, 150, 5000]`.

- Media = 1100.
- Mediana = 130.
- La media está inflada por el valor extremo.

### 6.5 Medidas de dispersión

- **Rango:** máximo - mínimo.
- **Varianza:** promedio de desviaciones al cuadrado.
- **Desviación estándar:** raíz de la varianza; misma unidad que los datos.
- **IQR:** Q3 - Q1.
- **Coeficiente de variación:** desviación / media; útil para comparar escalas.

Dos grupos con la misma media pueden tener comportamientos muy distintos. La dispersión importa.

### 6.6 Distribuciones

- **Normal:** campana simétrica; muchos fenómenos aproximados.
- **Binomial:** número de éxitos en n ensayos con probabilidad p.
- **Poisson:** número de eventos en un intervalo (llamadas, llegadas).
- **Sesgada a la derecha:** cola larga de valores altos (ingresos, ticket).
- **Uniforme:** todos los valores igual de probables.

No asumas normalidad sin evidencia. Muchos datos de negocio son sesgados.

### 6.7 Inferencia

La inferencia permite generalizar de una muestra a una población, con un margen de error. Se apoya en:

- Distribuciones de muestreo.
- Intervalos de confianza.
- Pruebas de hipótesis.
- Supuestos.

### 6.8 Correlación y causalidad

La correlación mide asociación lineal entre dos variables. No prueba que una cause la otra. Puede haber:

- Causalidad inversa.
- Variable confusora.
- Coincidencia.
- Sesgo de selección.

Para causalidad se necesita diseño experimental, cuasi-experimental o supuestos explícitos.

## 7. Funcionamiento interno: de los datos a la decisión

```mermaid
flowchart LR
    A[Datos] --> B[Descriptiva]
    B --> C[Visualización]
    C --> D[Hipótesis]
    D --> E[Inferencia/modelo]
    E --> F[Interpretación]
    F --> G[Decisión]
    G --> H[Monitoreo]
```

La estadística no termina en el cálculo; termina en una decisión con incertidumbre declarada.

## 8. Herramientas

- Excel: `PROMEDIO`, `MEDIANA`, `DESVEST.M`, `CUARTIL.INC`, tablas dinámicas.
- SQL: agregaciones, percentiles, desviación estándar.
- Python: pandas, NumPy, SciPy, statsmodels, matplotlib/Seaborn.
- R (opcional): muy usado en estadística.
- Power BI: medidas y visualizaciones.

## 9. Caso empresarial

Comercial Andina quiere saber si el ticket promedio subió por una campaña o por unos pocos clientes corporativos.

- Calcula media y mediana del ticket antes/después.
- Segmenta por tipo de cliente.
- Compara distribuciones, no solo promedios.
- Identifica outliers.
- Prueba si la diferencia es consistente.
- Concluye con cautela: la campaña puede coincidir con una estacionalidad.

## 10. Buenas prácticas

- Visualiza antes de calcular.
- Reporta n, media, mediana y dispersión.
- No elimines outliers sin investigar.
- Interpreta en unidades del negocio.
- Declara supuestos.
- Distingue significancia estadística de relevancia práctica.
- Usa intervalos de confianza, no solo valores puntuales.
- Documenta la fuente y el periodo.

## 11. Errores frecuentes

- Promediar promedios.
- Usar media con distribuciones muy sesgadas sin decirlo.
- Comparar grupos no comparables.
- Ignorar el tamaño de muestra.
- Confundir significancia con importancia.
- Hacer múltiples pruebas y reportar solo la significativa (p-hacking).
- Confundir correlación con causalidad.
- Eliminar outliers para "mejorar" el resultado.

## 12. Limitaciones

La estadística depende de la calidad de los datos y de los supuestos. Un modelo sofisticado con datos sesgados produce resultados seguros pero equivocados. La incertidumbre no desaparece por usar software.

## 13. Documentación

Incluye:

- Pregunta.
- Población y muestra.
- Variables y escalas.
- Método.
- Fórmulas.
- Supuestos.
- Resultados.
- Interpretación.
- Limitaciones.

## 14. Glosario

**Población, muestra, variable, escala, media, mediana, moda, varianza, desviación estándar, IQR, percentil, distribución, probabilidad, Bayes, intervalo de confianza, hipótesis, valor p, correlación, covarianza, regresión, outlier, sesgo.**

## 15. Referencias

- OpenStax. *Introductory Statistics*. <https://openstax.org/details/books/introductory-statistics>
- Khan Academy. *Statistics and probability*. <https://www.khanacademy.org/math/statistics-probability>
- NIST/SEMATECH. *e-Handbook of Statistical Methods*. <https://www.itl.nist.gov/div898/handbook/>
- Diez, D., Barr, C. y Çetinkaya-Rundel, M. *OpenIntro Statistics*. <https://www.openintro.org/book/os/>

**Consultado:** 2026-12-12.

---

**Siguiente:** [01-descriptiva.md](01-descriptiva.md) · **Volver:** [README](../README.md)
