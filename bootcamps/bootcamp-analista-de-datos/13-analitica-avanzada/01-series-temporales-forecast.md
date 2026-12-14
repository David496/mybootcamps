# Series temporales y pronóstico

## Qué es y para qué sirve

Una **serie temporal** es una secuencia de valores ordenados en el tiempo: ventas mensuales, demanda diaria de un producto, tráfico web por hora, morosidad semanal o consumo de energía. A diferencia de una muestra transversal, aquí el orden importa: los valores cercanos suelen parecerse, y el pasado contiene información sobre el futuro.

El **pronóstico** (forecasting) consiste en estimar valores futuros a partir de patrones históricos y de supuestos sobre lo que seguirá igual. Sirve para presupuestar, planificar compras, dimensionar personal, fijar metas, anticipar flujo de caja y detectar desviaciones. En un bootcamp de analítica, es una de las habilidades con retorno más directo: casi toda empresa tiene algo que pronosticar.

No es adivinar. Es construir una proyección condicional: “si la tendencia y la estacionalidad observadas continúan, esperamos este rango de ventas”. La calidad del pronóstico depende de la calidad de los datos, de la estabilidad del contexto y de la honestidad con que se reporte la incertidumbre.

## Cómo funciona: conceptos y métodos

### Componentes de una serie

Una serie suele descomponerse en:

- **Nivel:** valor base alrededor del cual fluctúa la serie.
- **Tendencia (T):** dirección de largo plazo, creciente o decreciente.
- **Estacionalidad (S):** patrón que se repite en un periodo fijo, por ejemplo, diciembre o los fines de semana.
- **Ciclo (C):** oscilación de varios años, menos regular que la estacionalidad.
- **Ruido o componente irregular (R):** variación no explicada.

El modelo **aditivo** supone que los componentes se suman:

$$Y_t = T_t + S_t + R_t$$

El modelo **multiplicativo** supone que la estacionalidad escala con el nivel:

$$Y_t = T_t \times S_t \times R_t$$

Usa el aditivo cuando la amplitud estacional es aproximadamente constante; el multiplicativo cuando los picos crecen con la tendencia. Si hay valores cero o negativos, el multiplicativo se complica y suele preferirse el aditivo.

Antes de modelar, fija la **frecuencia** (diaria, semanal, mensual) y verifica que cada periodo esté completo. Una serie mensual construida con meses de 28 a 31 días puede ocultar efectos de calendario; para comparaciones finas, usa ventas por día hábil o normaliza por días.

### Descomposición y media móvil

La descomposición separa tendencia, estacionalidad y residuo para entender la serie y detectar anomalías. Una herramienta básica es la **media móvil centrada**. Para una ventana impar de tamaño $2k+1$:

$$MA_t = \frac{y_{t-k} + \cdots + y_t + \cdots + y_{t+k}}{2k+1}$$

Para una serie mensual con estacionalidad anual, una media móvil de 12 meses no queda centrada en un mes exacto. Se usa la **media móvil centrada 2×12**:

$$MA_t = \frac{0{,}5y_{t-6} + y_{t-5} + \cdots + y_{t+5} + 0{,}5y_{t+6}}{12}$$

El resultado suaviza la estacionalidad y deja ver la tendencia. Restando la media móvil al valor observado se obtiene el componente estacional (modelo aditivo); dividiendo, el factor estacional (modelo multiplicativo). `statsmodels` implementa `seasonal_decompose` y `STL`, una descomposición más flexible y robusta.

### Suavizado exponencial y Holt-Winters

El suavizado exponencial simple asigna más peso a lo reciente:

$$\ell_t = \alpha y_t + (1-\alpha)\ell_{t-1}, \quad 0 < \alpha < 1$$

**Holt** añade una tendencia:

$$\ell_t = \alpha y_t + (1-\alpha)(\ell_{t-1}+b_{t-1})$$
$$b_t = \beta(\ell_t-\ell_{t-1}) + (1-\beta)b_{t-1}$$

**Holt-Winters** añade estacionalidad. En la versión aditiva, con periodo $m$:

$$\ell_t = \alpha(y_t-s_{t-m}) + (1-\alpha)(\ell_{t-1}+b_{t-1})$$
$$b_t = \beta(\ell_t-\ell_{t-1}) + (1-\beta)b_{t-1}$$
$$s_t = \gamma(y_t-\ell_{t-1}-b_{t-1}) + (1-\gamma)s_{t-m}$$
$$\hat{y}_{t+h} = \ell_t + h b_t + s_{t+h-m(k+1)}$$

donde $k = \lfloor (h-1)/m \rfloor$. En la versión multiplicativa, las operaciones de resta se reemplazan por divisiones y el pronóstico multiplica por el factor estacional. Los parámetros $\alpha$, $\beta$ y $\gamma$ se estiman minimizando el error; `statsmodels` los calcula con `ExponentialSmoothing`.

Holt-Winters es útil cuando hay tendencia y estacionalidad estables, con al menos dos ciclos completos. Es fácil de explicar y rápido de ajustar. Su debilidad es que una estacionalidad fija puede quedarse corta ante cambios de hábito o shocks.

### ARIMA y SARIMA, conceptualmente

**ARIMA(p,d,q)** combina tres ideas:

- **AR(p):** el valor actual depende de los $p$ valores anteriores.
- **I(d):** se diferencia la serie $d$ veces para volverla estacionaria.
- **MA(q):** el valor actual depende de los $q$ errores pasados.

Con el operador de rezago $B$, una forma compacta es:

$$\phi(B)(1-B)^d y_t = c + \theta(B)\varepsilon_t$$

donde $\phi(B)=1-\phi_1B-\cdots-\phi_pB^p$ y $\theta(B)=1+\theta_1B+\cdots+\theta_qB^q$.

La **estacionalidad** se incorpora con **SARIMA(p,d,q)(P,D,Q)m**: se añaden componentes autorregresivos, diferenciación y medias móviles en el rezago estacional $m$. Para datos mensuales, $m=12$.

La serie debe ser **estacionaria** en media y varianza para que el modelo tenga sentido. La prueba de Dickey-Fuller aumentada (ADF) contrasta la hipótesis nula de raíz unitaria: un p-valor pequeño sugiere que la serie es estacionaria, aunque la prueba tiene limitaciones. Los gráficos de autocorrelación (ACF) y autocorrelación parcial (PACF) ayudan a proponer órdenes: en un AR(p) puro, la ACF decae y la PACF se corta después de $p$; en un MA(q), ocurre lo contrario. En la práctica, se comparan candidatos con AIC/BIC y se revisan los residuos (deben parecer ruido blanco; la prueba de Ljung-Box ayuda).

ARIMA no “entiende” el negocio: modela autocorrelación. Puede producir pronósticos razonables a corto plazo y intervals amplios a medida que el horizonte crece. Con 29 meses de historia, un SARIMA estacional completo es frágil; es mejor empezar con un ARIMA simple y un baseline estacional.

### Evaluación y validación

Nunca evalúes con validación cruzada aleatoria: estarías entrenando con el futuro. Usa una **partición temporal**: entrena con el pasado y prueba con los últimos periodos. Mejor aún, **backtesting de origen móvil**: para cada corte, entrenas con lo disponible y pronosticas el siguiente horizonte, avanzando ventana a ventana.

Métricas habituales, con $e_t = y_t - \hat{y}_t$:

$$MAE = \frac{1}{n}\sum |e_t|, \quad RMSE = \sqrt{\frac{1}{n}\sum e_t^2}, \quad MAPE = \frac{1}{n}\sum \left|\frac{e_t}{y_t}\right| \times 100$$

El MAE está en unidades de la serie y es fácil de comunicar. El RMSE penaliza más los errores grandes. El MAPE es porcentual, pero se distorsiona con valores cercanos a cero y es asimétrico: sobreestimar 10 % y subestimar 10 % no pesan igual. Reporta también el **sesgo** (error medio) para saber si el modelo sobreestima o subestima sistemáticamente.

Compara siempre contra baselines:

- **Naive:** el último valor observado.
- **Estacional naive:** el valor del mismo periodo del ciclo anterior.
- **Media móvil:** promedio de los últimos $k$ periodos.

Si tu modelo no supera al estacional naive, no justifica la complejidad.

## Cuándo y dónde se usa

- **Ventas y presupuesto:** proyectar ingresos por línea, canal o región.
- **Demanda e inventario:** planificar compras y stock de seguridad.
- **Finanzas:** estimar flujo de caja y cobranza.
- **Operaciones:** dimensionar turnos, call centers y capacidad logística.
- **Marketing:** anticipar leads y tráfico por campaña.
- **Riesgo:** proyectar morosidad o siniestralidad, con cautela regulatoria.

El horizonte razonable depende de la frecuencia y del contexto. Como heurística, no pronostiques más allá de un tercio de la historia disponible, y exige al menos dos ciclos estacionales completos para estimar estacionalidad. No es una ley: es una advertencia contra la falsa precisión.

## Ejemplo numérico: descomposición trimestral

Supón ventas trimestrales en millones de soles:

| Trimestre | Ventas | MA centrada 4T | $Y-MA$ |
|---|---:|---:|---:|
| 2024 Q1 | 10,0 | — | — |
| 2024 Q2 | 12,0 | — | — |
| 2024 Q3 | 11,0 | 12,125 | −1,125 |
| 2024 Q4 | 15,0 | 12,375 | +2,625 |
| 2025 Q1 | 11,0 | 12,625 | −1,625 |
| 2025 Q2 | 13,0 | 13,000 | 0,000 |
| 2025 Q3 | 12,0 | 13,375 | −1,375 |
| 2025 Q4 | 17,0 | 13,625 | +3,375 |
| 2026 Q1 | 12,0 | 13,875 | −1,875 |
| 2026 Q2 | 14,0 | 14,250 | −0,250 |
| 2026 Q3 | 13,0 | — | — |
| 2026 Q4 | 19,0 | — | — |

La media móvil del Q3 2024 es $(0{,}5\times10+12+11+15+0{,}5\times11)/4 = 12{,}125$. Promediando las desviaciones por trimestre se obtiene: Q1 −1,75; Q2 −0,125; Q3 −1,25; Q4 +3,0. La suma no es cero (−0,125), así que se normaliza restando la media (−0,03125): Q1 −1,72; Q2 −0,09; Q3 −1,22; Q4 +3,03.

Interpretación: el cuarto trimestre está unos S/ 3,03 millones por encima de la tendencia, y el primero unos S/ 1,72 millones por debajo. Si la tendencia estimada para 2026 Q2 es 14,25 y se proyecta un crecimiento de 0,30 por trimestre, el pronóstico para 2027 Q1 es:

$$14{,}25 + 3(0{,}30) + (-1{,}72) = 13{,}43 \text{ millones}$$

Es una estimación condicional, no una promesa. El intervalo de incertidumbre debe acompañarla.

## Ejemplo completo en Python

El siguiente script usa las ventas mensuales sintéticas del bootcamp. Requiere `pandas`, `numpy`, `matplotlib` y `statsmodels`.

```python
# Requiere: pandas, numpy, matplotlib, statsmodels
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from statsmodels.tsa.seasonal import seasonal_decompose
from statsmodels.tsa.holtwinters import ExponentialSmoothing
from statsmodels.tsa.arima.model import ARIMA

RUTA = "datasets/raw/ventas.csv"
ventas = pd.read_csv(RUTA, parse_dates=["fecha"])

# Serie mensual: suma de ventas netas por mes
serie = (ventas.set_index("fecha")["venta_neta_pen"]
         .resample("MS").sum()
         .rename("ventas"))
serie.index.freq = "MS"

print("Meses:", len(serie))
print("Desde:", serie.index.min().date(), "Hasta:", serie.index.max().date())

# 1) Visualización y descomposición
serie.plot(title="Ventas mensuales (S/)", figsize=(10, 4))
plt.ylabel("S/")
plt.show()

descomposicion = seasonal_decompose(serie, model="additive", period=12)
descomposicion.plot()
plt.show()

# 2) Partición temporal: últimos 6 meses como prueba
train, test = serie.iloc[:-6], serie.iloc[-6:]

# 3) Baselines
naive = pd.Series(train.iloc[-1], index=test.index)
estacional_naive = pd.Series(train.iloc[-12:-6].values, index=test.index)

# 4) Holt-Winters aditivo
hw = ExponentialSmoothing(
    train,
    trend="add",
    seasonal="add",
    seasonal_periods=12,
    initialization_method="estimated",
).fit()
pron_hw = hw.forecast(6)

# 5) ARIMA simple (con 29 meses, un SARIMA estacional es frágil)
arima = ARIMA(train, order=(1, 1, 1)).fit()
pron_arima = arima.forecast(6)
intervalos_arima = arima.get_forecast(6).summary_frame()

# 6) Métricas
def metricas(y_real, y_pred):
    error = y_real - y_pred
    mae = error.abs().mean()
    rmse = np.sqrt((error ** 2).mean())
    mape = (error.abs() / y_real).mean() * 100
    sesgo = error.mean()
    return {
        "MAE": round(mae, 2),
        "RMSE": round(rmse, 2),
        "MAPE_%": round(mape, 2),
        "Sesgo": round(sesgo, 2),
    }

print("Naive:", metricas(test, naive))
print("Estacional naive:", metricas(test, estacional_naive))
print("Holt-Winters:", metricas(test, pron_hw))
print("ARIMA:", metricas(test, pron_arima))
print(intervalos_arima)

# 7) Pronóstico final con todo el histórico
modelo_final = ExponentialSmoothing(
    serie,
    trend="add",
    seasonal="add",
    seasonal_periods=12,
    initialization_method="estimated",
).fit()

# La historia termina en noviembre de 2026:
# forecast(4) cubre dic-2026 a mar-2027; descartamos diciembre.
pronostico_q1_2027 = modelo_final.forecast(4).iloc[1:]
print(pronostico_q1_2027)
```

Al ejecutarlo, compara los errores. Si Holt-Winters tiene menor MAE que ARIMA y que el estacional naive, es un candidato razonable; si no, quédate con el baseline. No elijas por el nombre del método. Revisa además si el modelo sobreestima o subestima de forma sistemática y si los residuos muestran algún patrón.

Para intervalos con Holt-Winters, `statsmodels` no siempre ofrece una API tan directa como ARIMA. Una opción práctica es usar los intervalos de ARIMA como referencia y, para Holt-Winters, aproximar una banda con la desviación de los residuos, dejando claro que es una aproximación. También puedes simular trayectorias con `simulate`, pero eso ya requiere más cuidado metodológico.

## Interpretación de resultados

1. **Lee la serie antes del modelo.** ¿Hay un salto por un cambio de precios, una campaña o un cliente nuevo? Un modelo no corrige un dato mal documentado.
2. **Distingue tendencia de estacionalidad.** Un crecimiento de diciembre a enero puede ser estacional, no una aceleración permanente.
3. **Traduce a negocio.** “Esperamos vender entre S/ 1,05 y 1,18 millones en enero” es más útil que “el modelo dio 1,11”.
4. **Reporta el error histórico.** Si el MAE es S/ 80 000, el gerente debe saber que el pronóstico tiene ese margen típico.
5. **Explica los supuestos.** Precio constante, ausencia de quiebres de stock, misma cartera de clientes, campañas similares.
6. **No prometas precisión falsa.** Un intervalo amplio es información valiosa: indica que el futuro es incierto.

## Errores frecuentes

- **Validación aleatoria en series temporales.** Entrena con datos futuros y obtiene métricas optimistas.
- **Fuga de información.** Usar el total del mes para predecir una venta diaria de ese mismo mes.
- **Ignorar el calendario.** Feriados, fines de semana, quincenas, campañas y días de pago cambian el patrón.
- **Sobreajustar.** Un SARIMA con muchos parámetros puede ajustar el pasado y fallar fuera de muestra.
- **No comparar con baselines.** Un modelo complejo que no supera al “mismo mes del año pasado” no aporta.
- **Confundir ingresos con volumen.** Si el precio sube, las ventas en soles crecen aunque las unidades caigan.
- **No deflactar.** Comparar soles nominales de varios años mezcla crecimiento real e inflación.
- **Usar MAPE con valores cercanos a cero.** El porcentaje se dispara y distorsiona la comparación.
- **Extrapolar una tendencia indefinidamente.** El crecimiento no es lineal para siempre.
- **Ignorar quiebres estructurales.** Pandemia, nueva regulación, entrada de un competidor o pérdida de un cliente grande.
- **No monitorear.** El modelo se degrada cuando cambia el contexto.

## Buenas prácticas

1. Grafica la serie completa y por subgrupos antes de elegir un método.
2. Fija una frecuencia y completa los periodos faltantes con una regla explícita.
3. Construye baselines simples y documenta su desempeño.
4. Usa backtesting de origen móvil, no una sola partición.
5. Reporta MAE/RMSE en unidades de negocio y, si aplica, MAPE con su caveat.
6. Acompaña el pronóstico con intervalos y con el supuesto que los sostiene.
7. Revisa residuos: autocorrelación, heterocedasticidad y valores extremos.
8. Reconciliación jerárquica: si pronosticas por categoría, verifica que la suma cuadre con el total.
9. Documenta la versión de datos, el corte y los parámetros.
10. Monitorea el error real contra el pronóstico y ajusta cuando se desvíe.
11. Separa la conversación técnica de la conversación ejecutiva; la segunda necesita decisiones, no ecuaciones.

## Limitaciones

Los métodos clásicos suponen patrones relativamente estables. Holt-Winters impone una estacionalidad fija; ARIMA es lineal y puede sufrir con series cortas o con cambios de régimen. Con 35 meses de datos y 80 clientes, los resultados del bootcamp son didácticos: no alcanzan para afirmar que un modelo funcionará en producción.

La demanda intermitente —muchos ceros y ventas esporádicas— requiere métodos específicos, como Croston o modelos de conteo, que quedan fuera del alcance de este archivo. Los pronósticos de negocio también dependen de decisiones (precios, promociones, stock) que el modelo no controla. Por eso el pronóstico debe integrarse en un proceso de planificación, no quedarse en un gráfico.

## Referencias oficiales

- `statsmodels` development team. *Seasonal decomposition*. https://www.statsmodels.org/stable/generated/statsmodels.tsa.seasonal.seasonal_decompose.html (consultado el 2026-12-12).
- `statsmodels` development team. *Exponential Smoothing*. https://www.statsmodels.org/stable/generated/statsmodels.tsa.holtwinters.ExponentialSmoothing.html (consultado el 2026-12-12).
- `statsmodels` development team. *ARIMA*. https://www.statsmodels.org/stable/generated/statsmodels.tsa.arima.model.ARIMA.html (consultado el 2026-12-12).
- `pandas` development team. *Time series / date functionality*. https://pandas.pydata.org/docs/user_guide/timeseries.html (consultado el 2026-12-12).
- Hyndman, R. J. y Athanasopoulos, G. *Forecasting: Principles and Practice*. https://otexts.com/fpp3/ (consultado el 2026-12-12).
