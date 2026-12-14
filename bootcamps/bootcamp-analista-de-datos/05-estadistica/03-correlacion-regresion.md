# Correlación y regresión lineal

> La correlación mide si dos variables se mueven juntas. La regresión intenta explicar una variable en función de otras. Ninguna de las dos prueba causalidad por sí sola.

---

## 1. Covarianza

```text
cov(X,Y) = Σ[(xᵢ − x̄)(yᵢ − ȳ)] / (n−1)
```

- Positiva: cuando X sube, Y tiende a subir.
- Negativa: cuando X sube, Y tiende a bajar.
- Cercana a cero: no hay relación lineal clara.

Problema: depende de las unidades. No puedes comparar covarianzas entre pares de variables con escalas distintas.

---

## 2. Coeficiente de correlación de Pearson

```text
r = cov(X,Y) / (σx · σy)
```

- Rango: −1 a 1.
- Mide **asociación lineal**.
- Simétrico: `r(X,Y) = r(Y,X)`.
- No implica causalidad.
- Sensible a outliers.

### Interpretación

| r | Interpretación aproximada |
|---|---|
| 0.0-0.2 | Muy débil o nula |
| 0.2-0.4 | Débil |
| 0.4-0.6 | Moderada |
| 0.6-0.8 | Fuerte |
| 0.8-1.0 | Muy fuerte |

Los umbrales son orientativos. En ciencias sociales, 0.3 puede ser relevante; en física, no.

### r²

El cuadrado de r indica la proporción de varianza lineal compartida. `r = 0.6` → `r² = 0.36`: el 36 % de la variabilidad de una variable se asocia linealmente con la otra.

---

## 3. Correlación de Spearman

Mide asociación monótona usando rangos. Útil para:

- Variables ordinales.
- Relaciones no lineales pero monótonas.
- Datos con outliers.

```python
from scipy import stats
rho, p = stats.spearmanr(x, y)
```

Si Pearson y Spearman difieren mucho, sospecha de outliers o de una relación no lineal.

---

## 4. Correlación no es causalidad

### Ejemplo clásico

Las ventas de helado y los ahogamientos correlacionan. La causa común es la temperatura, no el helado.

### Explanaciones alternativas

1. **Causalidad inversa:** Y causa X.
2. **Variable de confusión:** Z causa X e Y.
3. **Selección:** la muestra se eligió de forma sesgada.
4. **Coincidencia:** con muchas variables, algunas correlacionan por azar.
5. **Relación no lineal:** Pearson no la detecta.

### Cómo fortalecer un argumento causal

- Experimento aleatorizado.
- Cuasi-experimento (diferencias en diferencias, regresión discontinua).
- Variables instrumentales.
- Control de confusores.
- Teoría y mecanismo plausible.
- Replicación.

Para un analista junior, lo correcto suele ser decir: "hay asociación, no podemos afirmar causalidad con estos datos".

---

## 5. Regresión lineal simple

Modelo:

```text
y = β0 + β1·x + ε
```

- `β0`: intercepto.
- `β1`: cambio esperado en y por unidad de x.
- `ε`: error.

### Supuestos

1. Linealidad en parámetros.
2. Independencia de errores.
3. Homocedasticidad (varianza constante).
4. Normalidad de residuos (para inferencia en muestras pequeñas).
5. No colinealidad perfecta (en múltiple).
6. No valores influyentes extremos.

### Estimación

Mínimos cuadrados ordinarios (OLS): minimiza la suma de errores al cuadrado.

```python
import statsmodels.formula.api as smf
modelo = smf.ols("margen_bruto_pen ~ descuento_pct", data=ventas).fit()
print(modelo.summary())
```

### Interpretación

Si `β1 = -12000`, un aumento de 1 punto porcentual en descuento se asocia con S/ 12 000 menos de margen, en promedio, manteniendo el resto constante (en el modelo simple, sin otros controles).

**Cuidado:** el coeficiente no es causal automáticamente.

---

## 6. Regresión múltiple

```text
y = β0 + β1x1 + β2x2 + ... + βk xk + ε
```

Permite controlar otras variables observadas.

```python
modelo = smf.ols(
    "margen_bruto_pen ~ descuento_pct + cantidad + C(canal) + C(categoria)",
    data=ventas
).fit()
```

- `C(canal)` crea variables dummy.
- La categoría de referencia se omite para evitar colinealidad perfecta.
- Interpreta cada coeficiente "manteniendo las demás variables constantes".

### Multicolinealidad

Si dos predictores están muy correlacionados, los coeficientes se vuelven inestables. Revisa VIF (Variance Inflation Factor); valores altos (>5 o >10 según criterio) indican problema.

---

## 7. Bondad de ajuste

| Métrica | Qué mide | Cuidado |
|---|---|---|
| R² | Proporción de varianza explicada | Aumenta al agregar variables |
| R² ajustado | Penaliza predictores | Mejor para comparar modelos |
| RMSE | Error en unidades de y | Sensible a outliers |
| MAE | Error absoluto promedio | Robusto, fácil de interpretar |
| p-valor global | Si el modelo explica algo | No mide calidad predictiva |

R² alto no significa que el modelo sea correcto: puede haber sobreajuste, variables omitidas o causalidad invertida.

---

## 8. Diagnóstico de residuos

Un buen modelo deja residuos:

- Centrados en cero.
- Sin patrón visible.
- Con varianza aproximadamente constante.
- Sin outliers influyentes.

### Gráficos

1. Residuos vs valores ajustados.
2. Q-Q plot de residuos.
3. Histograma de residuos.
4. Residuos vs cada predictor.
5. Distancia de Cook para influencia.

### Señales de problema

- Embudo → heterocedasticidad.
- Curva → no linealidad.
- Puntos muy alejados → outliers.
- QQ con colas pesadas → normalidad dudosa.

---

## 9. Ejemplo aplicado: descuento y margen

Pregunta: ¿el descuento se asocia con menor margen?

```python
import pandas as pd
import statsmodels.formula.api as smf

ventas = pd.read_csv("datasets/raw/ventas.csv", parse_dates=["fecha"])
ventas["margen_pct"] = ventas["margen_bruto_pen"] / ventas["venta_neta_pen"]

modelo = smf.ols("margen_pct ~ descuento_pct", data=ventas).fit()
print(modelo.params)
print(modelo.rsquared)
print(modelo.pvalues)
```

Interpretación esperada:

- Coeficiente negativo: mayor descuento, menor margen porcentual.
- Revisar R²: el descuento solo explica una parte.
- Revisar residuos y outliers.
- Añadir categoría, canal y costo para un modelo múltiple.

**Limitación:** no es un experimento. Los descuentos no se asignaron al azar; pueden aplicarse más a productos con peor rotación.

---

## 10. Regresión logística (introducción)

Cuando la variable dependiente es binaria (compra/no compra, churn/no churn):

```text
log(p/(1−p)) = β0 + β1x1 + ...
```

- Los coeficientes se interpretan como cambios en el log-odds.
- `exp(β)` es el odds ratio.
- La curva es una sigmoide entre 0 y 1.

```python
import statsmodels.api as sm
X = sm.add_constant(df[["descuento_pct", "cantidad"]])
y = df["churn"]
modelo = sm.Logit(y, X).fit()
print(modelo.summary())
```

Evalúa con matriz de confusión, precisión, recall, F1 y AUC (ver módulo 14).

---

## 11. Regularización

- **Ridge (L2):** penaliza coeficientes grandes; útil con multicolinealidad.
- **Lasso (L1):** puede llevar coeficientes a cero (selección de variables).
- **Elastic Net:** combina ambas.

En analítica de negocio, la interpretabilidad suele importar más que exprimir el R². Documenta qué variables entran y por qué.

---

## 12. Errores frecuentes

- Afirmar causalidad por una correlación.
- Usar R² como única medida.
- Incluir variables que ocurren después del resultado (fuga de información).
- No revisar residuos.
- Extrapolar fuera del rango observado.
- Ignorar multicolinealidad.
- Sobreajustar con muchas variables y pocos datos.
- Ocultar que el modelo es descriptivo, no predictivo.
- Confundir odds con probabilidad.

---

## 13. Práctica

1. Calcula la correlación de Pearson y Spearman entre descuento y margen.
2. Haz un scatter con línea de tendencia.
3. Ajusta una regresión simple y otra múltiple.
4. Compara R² ajustado y RMSE.
5. Revisa residuos.
6. Escribe una conclusión con asociación, magnitud, limitación y siguiente paso.

---

## 14. Referencias

- OpenIntro. *OpenIntro Statistics*, capítulos 7-8.
- James et al. *An Introduction to Statistical Learning*, capítulos 3-4.
- statsmodels. *OLS*. <https://www.statsmodels.org/stable/examples/notebooks/generated/ols.html>
- scikit-learn. *Linear models*. <https://scikit-learn.org/stable/modules/linear_model.html>
- NIST/SEMATECH. *Linear regression*. <https://www.itl.nist.gov/div898/handbook/pmd/section1/pmd141.htm>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [02-probabilidad-inferencia.md](02-probabilidad-inferencia.md) · **Siguiente:** [04-estadistica-empresarial.md](04-estadistica-empresarial.md)
