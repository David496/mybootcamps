# Fundamentos de Machine Learning

> Antes de elegir un algoritmo, formula el problema. La mayoría de los fracasos de ML no son de modelado: son de definición, datos o validación.

---

## 1. Supervisado, no supervisado y refuerzo

| Tipo | Tiene etiqueta | Objetivo | Ejemplo |
|---|---|---|---|
| Supervisado | Sí | Predecir/clasificar | Churn, ventas |
| No supervisado | No | Descubrir estructura | Segmentación |
| Refuerzo | Recompensa | Decidir secuencialmente | Pricing dinámico |

En analítica de negocio, predominan los dos primeros.

---

## 2. Formular el problema

### Preguntas

1. ¿Cuál es la unidad de análisis?
2. ¿Cuál es el evento que quieres predecir?
3. ¿En qué momento se hace la predicción?
4. ¿Qué información estará disponible en ese momento?
5. ¿Qué acción se tomará con el resultado?
6. ¿Qué error cuesta más: falso positivo o falso negativo?
7. ¿Cómo medirás el éxito?

### Ejemplo

| Elemento | Definición |
|---|---|
| Unidad | Cliente-mes |
| Etiqueta | Compra en los próximos 30 días |
| Corte | Último día del mes |
| Features | Compras, recencia, ticket, categoría |
| Decisión | Llamada comercial al top 100 |
| Métrica | Recall en top 20 % + PR-AUC |

---

## 3. Etiqueta

La etiqueta es la definición más importante. Debe ser:

- Consistente en el tiempo.
- Observada, no inventada.
- Disponible para el periodo de entrenamiento.
- Alineada con la decisión.

### Ejemplos

- Churn: sin compras en 90 días. ¿Se mide al corte o después?
- Propensión: compra en 30 días. ¿Incluye devoluciones?
- Fraude: etiqueta confirmada por investigación, no solo sospecha.

Una etiqueta mal definida invalida el mejor modelo.

---

## 4. Features

### Tipos

- Numéricas.
- Categóricas.
- Fechas.
- Texto.
- Derivadas (ratios, diferencias, ventanas).

### Buenas prácticas

- Disponibles al momento de predecir.
- Con significado de negocio.
- Sin fuga.
- Documentadas.
- Tratamiento de nulos explícito.
- Escalado cuando el modelo lo requiere.

### Fuga de información

| Fuga | Por qué |
|---|---|
| `fecha_baja` para predecir churn | Ocurre después |
| Monto de la compra para predecir compra | Es la etiqueta |
| Media calculada con todo el dataset | Usa futuro |
| ID de cliente como feature | Memoriza |
| Target encoding sin folds | Filtra la etiqueta |

### Detectarla

- Métricas sospechosamente altas.
- Features con importancia excesiva.
- Diferencias grandes entre train y test.
- Revisión temporal de cada variable.

---

## 5. División de datos

### Aleatoria

Para datos independientes y bien mezclados.

```python
from sklearn.model_selection import train_test_split

X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42, stratify=y
)
```

### Temporal

Para series y eventos en el tiempo.

```text
Train: 2024-01 a 2025-06
Validación: 2025-07 a 2025-12
Test: 2026-01 a 2026-06
```

### Por grupos

Evita que el mismo cliente, tienda o producto esté en train y test.

```python
from sklearn.model_selection import GroupKFold
```

### Validación cruzada

```python
from sklearn.model_selection import cross_val_score

scores = cross_val_score(modelo, X, y, cv=5, scoring="roc_auc")
print(scores.mean(), scores.std())
```

En series temporales, usa `TimeSeriesSplit`. Nunca mezcles futuro con pasado.

---

## 6. Overfitting y underfitting

### Señales

| Situación | Train | Test | Diagnóstico |
|---|---|---|---|
| Overfitting | Muy bueno | Malo | Modelo demasiado complejo |
| Underfitting | Malo | Malo | Modelo demasiado simple |
| Correcto | Bueno | Similar | Generaliza |

### Soluciones

- Más datos.
- Menos features.
- Regularización.
- Modelo más simple.
- Early stopping.
- Validación adecuada.

### Curva de aprendizaje

```python
from sklearn.model_selection import learning_curve

train_sizes, train_scores, test_scores = learning_curve(
    modelo, X, y, cv=5, scoring="roc_auc"
)
```

Si train y validación convergen bajo, faltan features o el modelo es simple. Si hay una brecha grande, hay overfitting.

---

## 7. Baseline

Siempre compara contra algo simple:

- Clasificación: predecir la clase mayoritaria; regresión logística simple.
- Regresión: predecir la media; último valor; mismo periodo del año anterior.
- Pronóstico: media móvil; naive estacional.

Un modelo complejo que no supera al baseline no aporta.

```python
from sklearn.dummy import DummyClassifier

baseline = DummyClassifier(strategy="most_frequent")
baseline.fit(X_train, y_train)
print(baseline.score(X_test, y_test))
```

---

## 8. Preprocesamiento

### Numéricas

- Imputación (mediana, media, modelo).
- Escalado (StandardScaler, MinMaxScaler).
- Transformación (log) para distribuciones sesgadas.
- Discretización con criterio.

### Categóricas

- One-hot encoding.
- Ordinal encoding cuando hay orden.
- Target encoding con validación.
- Agrupación de categorías raras.

### Pipeline

```python
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.impute import SimpleImputer
from sklearn.linear_model import LogisticRegression

pipe = Pipeline([
    ("imputar", SimpleImputer(strategy="median")),
    ("escalar", StandardScaler()),
    ("modelo", LogisticRegression(max_iter=1000)),
])
pipe.fit(X_train, y_train)
```

El pipeline evita que el preprocesamiento se ajuste con datos de test.

---

## 9. Desbalance de clases

Si el evento es raro (fraude 0.5 %), accuracy engaña.

### Estrategias

- Métricas adecuadas (recall, PR-AUC, F1).
- Pesos de clase.
- Remuestreo (oversampling/undersampling).
- SMOTE con cuidado (solo en train).
- Ajuste del umbral.

```python
LogisticRegression(class_weight="balanced")
```

---

## 10. Interpretabilidad

- Coeficientes (lineales).
- Importancia de variables (árboles).
- SHAP.
- PDP (partial dependence).
- Ejemplos locales.

La interpretabilidad no es opcional en decisiones que afectan personas. Un modelo que no se puede explicar puede ser rechazado por negocio, auditoría o regulación.

---

## 11. Ejercicio

1. Formula un problema de churn con unidad, etiqueta, features y decisión.
2. Identifica tres posibles fugas.
3. Divide los datos temporalmente.
4. Entrena un baseline y un modelo simple.
5. Compara métricas.
6. Revisa overfitting con una curva de aprendizaje.
7. Documenta supuestos y limitaciones.

---

## 12. Referencias

- scikit-learn. *Model selection*. <https://scikit-learn.org/stable/model_selection.html>
- scikit-learn. *Preprocessing*. <https://scikit-learn.org/stable/modules/preprocessing.html>
- Google. *Machine Learning Crash Course*. <https://developers.google.com/machine-learning/crash-course>
- James et al. *An Introduction to Statistical Learning*. <https://www.statlearning.com/>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [02-clasificacion-regresion-metricas.md](02-clasificacion-regresion-metricas.md)
