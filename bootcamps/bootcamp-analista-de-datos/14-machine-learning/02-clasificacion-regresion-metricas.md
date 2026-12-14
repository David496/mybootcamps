# Clasificación, regresión y métricas

> La métrica correcta depende de la decisión. Un modelo con 95 % de accuracy puede ser inútil si nunca detecta el evento que importa.

---

## 1. Clasificación: matriz de confusión

|  | Predicho negativo | Predicho positivo |
|---|---|---|
| **Real negativo** | Verdadero negativo (TN) | Falso positivo (FP) |
| **Real positivo** | Falso negativo (FN) | Verdadero positivo (TP) |

### Métricas

| Métrica | Fórmula | Pregunta |
|---|---|---|
| Accuracy | (TP+TN)/total | ¿Cuánto acierta en total? |
| Precisión | TP/(TP+FP) | De los positivos predichos, ¿cuántos lo son? |
| Recall / sensibilidad | TP/(TP+FN) | De los positivos reales, ¿cuántos detecto? |
| Especificidad | TN/(TN+FP) | De los negativos reales, ¿cuántos descarto? |
| F1 | 2·P·R/(P+R) | Equilibrio precisión-recall |

### Cuándo priorizar cada una

| Caso | Métrica prioritaria | Por qué |
|---|---|---|
| Fraude | Recall | No dejar pasar fraudes |
| Campaña | Precisión | No gastar en quien no comprará |
| Churn | Recall + valor | No perder clientes valiosos |
| Diagnóstico | Recall | No omitir casos |
| Spam | Precisión | No bloquear correos legítimos |

Siempre revisa ambas y el costo de cada error.

---

## 2. Umbral

Un clasificador devuelve probabilidad; el umbral decide la clase.

```python
from sklearn.metrics import precision_recall_curve

precision, recall, umbrales = precision_recall_curve(y_test, probabilidades)
```

Bajar el umbral aumenta recall y reduce precisión. El umbral óptimo depende del costo.

### Curva ROC

- Eje X: 1 − especificidad (falsos positivos).
- Eje Y: sensibilidad (recall).
- AUC: probabilidad de que un positivo aleatorio tenga mayor score que un negativo aleatorio.

### Curva PR

- Más informativa con desbalance.
- PR-AUC resume el trade-off.

```python
from sklearn.metrics import roc_auc_score, average_precision_score

print("ROC-AUC:", roc_auc_score(y_test, proba))
print("PR-AUC:", average_precision_score(y_test, proba))
```

**Cuidado:** ROC-AUC puede verse alta con clases muy desbalanceadas aunque el modelo sea malo en la clase positiva. Usa PR-AUC.

---

## 3. Ejemplo completo de clasificación

```python
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import StandardScaler, OneHotEncoder
from sklearn.compose import ColumnTransformer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import classification_report, roc_auc_score

ventas = pd.read_csv("datasets/raw/ventas.csv", parse_dates=["fecha"])
corte = ventas["fecha"].max()

# Etiqueta: el cliente compró en los últimos 90 días
ultima = ventas.groupby("cliente_id")["fecha"].max()
y = ((corte - ultima).dt.days <= 90).astype(int)

# Features simples por cliente
base = ventas.groupby("cliente_id").agg(
    frecuencia=("venta_id", "nunique"),
    monetario=("venta_neta_pen", "sum"),
    ticket=("venta_neta_pen", "mean"),
    margen=("margen_bruto_pen", "sum"),
)

X = base.loc[y.index]
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.25, random_state=42, stratify=y
)

modelo = Pipeline([
    ("escalar", StandardScaler()),
    ("logistica", LogisticRegression(class_weight="balanced", max_iter=1000)),
])
modelo.fit(X_train, y_train)

proba = modelo.predict_proba(X_test)[:, 1]
pred = (proba >= 0.5).astype(int)
print(classification_report(y_test, pred))
print("ROC-AUC:", roc_auc_score(y_test, proba))
```

**Nota:** este ejemplo es ilustrativo. La etiqueta y las features deben diseñarse con cuidado para evitar fuga.

---

## 4. Regresión: métricas

| Métrica | Fórmula | Interpretación | Sensible a outliers |
|---|---|---|---|
| MAE | media de \|y − ŷ\| | Error promedio en unidades | Menos |
| RMSE | raíz de la media de (y − ŷ)² | Penaliza errores grandes | Más |
| MAPE | media de \|y − ŷ\| / \|y\| | Error porcentual | Sí, y falla con ceros |
| R² | 1 − SS_res/SS_tot | Varianza explicada | No directamente |
| R² ajustado | Penaliza predictores | Comparación entre modelos | No |

### Cuándo usar

- **MAE:** interpretación simple, robusta.
- **RMSE:** si los errores grandes son costosos.
- **MAPE:** comunicación porcentual, con cuidado.
- **R²:** comparación descriptiva, no única medida.

### Ejemplo

```python
from sklearn.metrics import mean_absolute_error, mean_squared_error, r2_score
import numpy as np

pred = modelo.predict(X_test)
print("MAE:", mean_absolute_error(y_test, pred))
print("RMSE:", np.sqrt(mean_squared_error(y_test, pred)))
print("R²:", r2_score(y_test, pred))
```

Siempre compara con un baseline:

```python
from sklearn.dummy import DummyRegressor

baseline = DummyRegressor(strategy="mean").fit(X_train, y_train)
print("MAE baseline:", mean_absolute_error(y_test, baseline.predict(X_test)))
```

---

## 5. Modelos comunes

### Regresión logística

- Interpretable.
- Rápida.
- Buena línea base.
- Requiere escalado y tratamiento de categóricas.

### Árbol de decisión

- Interpretable.
- Captura no linealidad.
- Propenso a overfitting.
- Controla profundidad y hojas mínimas.

### Random Forest

- Robusto.
- Menos overfitting que un árbol.
- Importancia de variables.
- Menos interpretable.

### Gradient Boosting (XGBoost, LightGBM)

- Alto rendimiento en tabulares.
- Requiere tuning.
- Más difícil de explicar.
- Cuidado con fuga y overfitting.

### KNN

- Simple.
- Costoso en predicción.
- Sensible a escala y dimensionalidad.

### SVM

- Útil en alta dimensionalidad.
- Menos común en tabulares grandes.

---

## 6. Validación y tuning

```python
from sklearn.model_selection import GridSearchCV

parametros = {
    "logistica__C": [0.01, 0.1, 1, 10],
    "logistica__penalty": ["l2"],
}
busqueda = GridSearchCV(
    modelo, parametros, cv=5, scoring="roc_auc", n_jobs=-1
)
busqueda.fit(X_train, y_train)
print(busqueda.best_params_)
```

### Reglas

- Ajusta en train/validación, no en test.
- Usa la métrica de negocio.
- Evita buscar demasiadas combinaciones.
- Revisa estabilidad entre folds.
- En temporales, usa cortes cronológicos.

---

## 7. Interpretación

### Coeficientes

```python
import numpy as np

coeficientes = modelo.named_steps["logistica"].coef_[0]
for nombre, coef in zip(X.columns, coeficientes):
    print(f"{nombre}: {coef:.3f} (OR={np.exp(coef):.2f})")
```

### Importancia de variables

```python
from sklearn.ensemble import RandomForestClassifier

rf = RandomForestClassifier(n_estimators=200, random_state=42)
rf.fit(X_train, y_train)
importancias = pd.Series(rf.feature_importances_, index=X.columns)
print(importancias.sort_values(ascending=False))
```

**Cuidado:** la importancia no indica dirección ni causalidad. Puede favorecer variables con más cardinalidad. Complementa con SHAP.

### SHAP

```python
import shap

explainer = shap.Explainer(rf)
shap_values = explainer(X_test)
shap.summary_plot(shap_values, X_test)
```

---

## 8. Evaluación por segmentos

Un modelo puede ser bueno en promedio y malo para un grupo.

```python
df_test = X_test.copy()
df_test["y"] = y_test
df_test["pred"] = pred

for segmento, grupo in df_test.groupby("canal"):
    print(segmento, "recall:", (grupo.loc[grupo.y == 1, "pred"].mean()))
```

Revisa:

- Clientes nuevos vs recurrentes.
- Canales.
- Regiones.
- Grupos demográficos (con cuidado legal).
- Tamaño de empresa.

Si hay brechas grandes, investiga antes de desplegar.

---

## 9. Comunicación

### Para negocio

> "El modelo prioriza 100 clientes; 38 de ellos compraron en el periodo de prueba, frente a 22 con la lista aleatoria. El costo por contacto es similar. Recomendamos usarlo como apoyo, no como decisión automática."

### Para técnica

> "Regresión logística con class_weight='balanced', validación temporal, ROC-AUC 0.78 y PR-AUC 0.41. El recall en el decil superior es 0.55. Se revisó fuga de las variables de compra y se excluyó el monto del periodo objetivo."

---

## 10. Errores frecuentes

- Usar accuracy con desbalance.
- Elegir el umbral sin costo.
- Optimizar en test.
- No comparar con baseline.
- Interpretar importancia como causalidad.
- Ignorar el desempeño por segmento.
- No documentar la etiqueta.
- Usar variables del futuro.
- No revisar calibración.
- Desplegar sin monitoreo.

---

## 11. Ejercicio

1. Construye un modelo de churn con etiqueta definida.
2. Divide temporalmente.
3. Entrena baseline, logística y random forest.
4. Compara ROC-AUC, PR-AUC y recall en top 20 %.
5. Revisa desempeño por canal.
6. Interpreta tres variables.
7. Escribe una recomendación con costos y limitaciones.

---

## 12. Referencias

- scikit-learn. *Metrics*. <https://scikit-learn.org/stable/modules/model_evaluation.html>
- scikit-learn. *Supervised learning*. <https://scikit-learn.org/stable/supervised_learning.html>
- SHAP. <https://shap.readthedocs.io/>
- Google. *Classification*. <https://developers.google.com/machine-learning/crash-course/classification>
- James et al. *An Introduction to Statistical Learning*. <https://www.statlearning.com/>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [01-fundamentos-ml.md](01-fundamentos-ml.md) · **Siguiente:** [03-etica-validacion-ml.md](03-etica-validacion-ml.md)
