# Regresión, clustering y experimentación

> Este archivo cierra el módulo con las técnicas que más se piden a un analista: explicar una variable, segmentar clientes y leer un experimento sin engañarse.

---

## 1. Regresión lineal: del coeficiente a la decisión

### Modelo

```text
y = β0 + β1x1 + ... + βkxk + ε
```

### Ejemplo: margen porcentual

```python
import pandas as pd
import statsmodels.formula.api as smf

ventas = pd.read_csv("datasets/raw/ventas.csv", parse_dates=["fecha"])
ventas["margen_pct"] = ventas["margen_bruto_pen"] / ventas["venta_neta_pen"]

modelo = smf.ols(
    "margen_pct ~ descuento_pct + cantidad + C(canal) + C(categoria)",
    data=ventas,
).fit()

print(modelo.summary())
```

### Cómo leer la salida

| Elemento | Interpretación |
|---|---|
| Coeficiente | Cambio esperado en y por unidad de x, con lo demás constante |
| Error estándar | Incertidumbre del coeficiente |
| p-valor | Evidencia contra β = 0; no mide importancia |
| IC 95 % | Rango plausible del coeficiente |
| R² | Proporción de varianza explicada |
| R² ajustado | Penaliza predictores adicionales |
| F | Si el modelo en conjunto aporta |

### Ejemplo de interpretación

Si el coeficiente de `descuento_pct` es −0.42:

> "Cada punto porcentual adicional de descuento se asocia con 0.42 puntos porcentuales menos de margen, manteniendo canal, categoría y cantidad constantes (IC 95 %: −0.55 a −0.29)."

No digas "el descuento causa". Di "se asocia" salvo que tengas diseño causal.

### Diagnóstico

```python
import matplotlib.pyplot as plt
import seaborn as sns

residuos = modelo.resid
ajustados = modelo.fittedvalues

sns.scatterplot(x=ajustados, y=residuos)
plt.axhline(0, color="red")
plt.xlabel("Valores ajustados")
plt.ylabel("Residuos")
plt.title("Residuos vs ajustados")
plt.show()
```

Busca:

- Embudo: heterocedasticidad.
- Curva: no linealidad.
- Outliers: puntos influyentes.
- QQ-plot con colas pesadas: normalidad dudosa.

### Multicolinealidad

```python
from statsmodels.stats.outliers_influence import variance_inflation_factor

X = modelo.model.exog
vif = [variance_inflation_factor(X, i) for i in range(X.shape[1])]
print(vif)
```

VIF > 5 o > 10 (según criterio) indica que los coeficientes pueden ser inestables.

### Validación

- Dividir en train/test.
- En series temporales, respetar el orden.
- Comparar con un baseline (media, último valor).
- Revisar estabilidad entre periodos.

---

## 2. Regresión logística

### Cuándo usarla

Cuando la variable objetivo es binaria: compra/no compra, churn/no churn, fraude/no fraude.

### Modelo

```text
log(p/(1−p)) = β0 + β1x1 + ... + βkxk
```

### Interpretación

- `exp(β)` es el odds ratio.
- Un odds ratio > 1 aumenta la probabilidad relativa de éxito.
- El efecto sobre la probabilidad absoluta depende del punto de partida.

```python
import statsmodels.api as sm
import numpy as np

df = ventas.copy()
df["alta_venta"] = (df["venta_neta_pen"] > df["venta_neta_pen"].median()).astype(int)

X = pd.get_dummies(df[["descuento_pct", "cantidad", "canal"]], drop_first=True)
X = sm.add_constant(X)
modelo_log = sm.Logit(df["alta_venta"], X).fit(disp=False)
print(np.exp(modelo_log.params))
```

### Evaluación

- Matriz de confusión.
- Precisión, recall, F1.
- AUC-ROC.
- Calibración.
- Umbral elegido según costo de errores.

**Cuidado:** una accuracy alta puede ocultar que el modelo no detecta la clase minoritaria. En churn o fraude, recall suele importar más.

---

## 3. K-means: segmentación

### Idea

Agrupa observaciones en k clusters minimizando la distancia al centroide.

### Pasos

1. Seleccionar variables.
2. Escalar.
3. Elegir k.
4. Ajustar.
5. Perfilar clusters.
6. Traducir a acciones.

```python
import pandas as pd
from sklearn.preprocessing import StandardScaler
from sklearn.cluster import KMeans

ventas = pd.read_csv("datasets/raw/ventas.csv", parse_dates=["fecha"])
corte = ventas["fecha"].max() + pd.Timedelta(days=1)

clientes = (
    ventas.groupby("cliente_id")
    .agg(
        recencia=("fecha", lambda s: (corte - s.max()).days),
        frecuencia=("venta_id", "nunique"),
        monetario=("venta_neta_pen", "sum"),
        margen=("margen_bruto_pen", "sum"),
    )
    .reset_index()
)

variables = ["recencia", "frecuencia", "monetario"]
X = StandardScaler().fit_transform(clientes[variables])

kmeans = KMeans(n_clusters=4, random_state=42, n_init=10)
clientes["cluster"] = kmeans.fit_predict(X)

perfil = clientes.groupby("cluster").agg(
    clientes=("cliente_id", "count"),
    recencia_media=("recencia", "mean"),
    frecuencia_media=("frecuencia", "mean"),
    monetario_medio=("monetario", "mean"),
    margen_medio=("margen", "mean"),
).round(1)
print(perfil)
```

### Elegir k

- Codo (inercia).
- Silhouette.
- Interpretabilidad de negocio.
- Estabilidad con distintas semillas.

No elijas k solo porque el gráfico se ve bonito.

### Perfilar

Un cluster no es "0, 1, 2": es un grupo con una historia.

| Cluster | Perfil | Acción |
|---|---|---|
| 0 | Recientes, alta frecuencia, alto valor | Fidelizar |
| 1 | Antiguos, baja frecuencia, alto valor | Reactivar |
| 2 | Recientes, baja frecuencia, bajo valor | Onboarding |
| 3 | Antiguos, baja frecuencia, bajo valor | Bajo costo o archivar |

### Cuidado

- Escalar es obligatorio si las variables tienen unidades distintas.
- Los outliers distorsionan los centroides.
- K-means asume clusters esféricos y de tamaño similar.
- La interpretación es humana, no automática.

---

## 4. Outliers y valores influyentes

### Detección

- IQR.
- Z-score.
- Distancia de Mahalanobis.
- Isolation Forest (avanzado).
- Reglas de negocio.

### Decisión

| Causa | Acción |
|---|---|
| Error de captura | Corregir |
| Duplicado | Eliminar fila |
| Cliente corporativo legítimo | Mantener y segmentar |
| Evento extraordinario | Analizar por separado |
| Dato imposible | Excluir con justificación |

Nunca elimines outliers solo para mejorar el R². Documenta el impacto.

---

## 5. Cohortes y supervivencia

### Cohortes

Agrupa por mes de primera compra y sigue la actividad.

```python
ventas["mes"] = ventas["fecha"].dt.to_period("M")
primera = ventas.groupby("cliente_id")["mes"].min().rename("cohorte")
base = ventas.join(primera, on="cliente_id")
base["indice"] = (
    (base["mes"].dt.year - base["cohorte"].dt.year) * 12
    + (base["mes"].dt.month - base["cohorte"].dt.month)
)
matriz = base.groupby(["cohorte", "indice"])["cliente_id"].nunique().unstack(fill_value=0)
retencion = matriz.div(matriz[0], axis=0)
print(retencion.round(3))
```

### Supervivencia

Modela el tiempo hasta un evento (churn, recompra) con datos censurados.

```python
from lifelines import KaplanMeierFitter

kmf = KaplanMeierFitter()
kmf.fit(durations=tiempos, event_observed=eventos)
kmf.plot_survival_function()
```

- **Censura:** el cliente aún no vivió el evento al cierre.
- **Kaplan-Meier:** curva de supervivencia.
- **Log-rank:** compara curvas entre grupos.
- **Cox:** modelo con covariables.

No ignores la censura: excluir a los clientes activos sesga el resultado.

---

## 6. Test A/B

### Diseño

1. Hipótesis: "El descuento del 10 % aumenta la recompra a 60 días".
2. Métrica primaria: tasa de recompra.
3. Guardarraíles: margen, devoluciones.
4. Tamaño muestral.
5. Aleatorización.
6. Duración.
7. Análisis.

### Tamaño muestral (proporciones)

```text
n ≈ 16 · p(1−p) / Δ²
```

Para p = 0.20 y Δ = 0.03:

```text
n ≈ 16 × 0.20 × 0.80 / 0.0009 ≈ 2 844 por grupo
```

Usa una calculadora o librería para el cálculo formal; la fórmula es una aproximación.

### Análisis

```python
from scipy import stats

conversion = [120, 150]
n = [1000, 1000]
z, p = stats.proportions_ztest(conversion, n)
print(z, p)
```

### Errores

- Mirar los resultados cada día y parar cuando es significativo.
- Cambiar la métrica después de ver los datos.
- No calcular potencia.
- Ignorar múltiples comparaciones.
- Contaminación entre grupos.
- Estacionalidad no controlada.

### Lectura correcta

> "La tasa de recompra fue 15.0 % en el grupo B y 12.0 % en A (+3.0 puntos, IC 95 %: +0.6 a +5.4). El margen por cliente cayó 4 %, por lo que el efecto neto no es concluyente. Se recomienda extender el test dos semanas."

---

## 7. Sesgos frecuentes

| Sesgo | Ejemplo | Mitigación |
|---|---|---|
| Supervivencia | Analizar solo clientes activos | Incluir perdidos |
| Selección | Comparar grupos ya distintos | Aleatorizar o ajustar |
| Confirmación | Buscar solo evidencia favorable | Hipótesis previa |
| Simpson | La relación se invierte al segmentar | Estratificar |
| Fuga de información | Usar datos posteriores al evento | Revisar temporalidad |
| Survivorship en campañas | Medir solo a quienes respondieron | Intención de tratamiento |

---

## 8. Comunicación de resultados

### Estructura

1. Pregunta y decisión.
2. Datos y periodo.
3. Método.
4. Resultado con magnitud e incertidumbre.
5. Supuestos.
6. Limitaciones.
7. Recomendación y siguiente paso.

### Ejemplo

> "Se ajustó una regresión de margen porcentual sobre descuento, canal, categoría y cantidad (n = 6 500 líneas, 2024-2026). El descuento se asocia con menor margen (−0.42 pp por punto, IC 95 %: −0.55 a −0.29). No es un efecto causal: los descuentos no se asignaron al azar. Se recomienda probar un límite de descuento en las dos categorías con mayor caída y medir margen y volumen durante cuatro semanas."

---

## 9. Ejercicio integrador

Con `ventas.csv` y `clientes.csv`:

1. Ajusta una regresión de margen % y diagnostica residuos.
2. Segmenta clientes con K-means (k = 3 a 5) y perfila.
3. Compara segmentos por margen y recencia.
4. Calcula cohortes de retención.
5. Diseña un A/B test con métrica, tamaño y duración.
6. Escribe una nota ejecutiva de una página.
7. Declara tres limitaciones.

---

## 10. Referencias

- James et al. *An Introduction to Statistical Learning*. <https://www.statlearning.com/>
- statsmodels. <https://www.statsmodels.org/stable/index.html>
- scikit-learn. *Clustering*. <https://scikit-learn.org/stable/modules/clustering.html>
- lifelines. <https://lifelines.readthedocs.io/en/latest/>
- Kohavi, Tang y Xu. *Trustworthy Online Controlled Experiments*.
- Hyndman y Athanasopoulos. *Forecasting: Principles and Practice*.

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [01-series-temporales-forecast.md](01-series-temporales-forecast.md) · **Siguiente módulo:** [14-machine-learning](../14-machine-learning/README.md)
