# Probabilidad e inferencia para analistas

> La inferencia permite decir algo sobre una población a partir de una muestra, con un margen de error. También permite detectar cuándo una diferencia es tan pequeña que podría ser ruido.

---

## 1. Probabilidad básica

- **Experimento:** acción con resultados posibles (lanzar una moneda, mostrar una campaña).
- **Espacio muestral:** todos los resultados posibles.
- **Evento:** subconjunto de resultados.
- **Probabilidad:** número entre 0 y 1.

### Reglas

```text
P(A o B) = P(A) + P(B) − P(A y B)
P(A y B) = P(A) · P(B|A)
P(no A) = 1 − P(A)
```

### Ejemplo de negocio

En una campaña:

- P(clic) = 0.04.
- P(compra | clic) = 0.12.
- P(compra y clic) = 0.04 × 0.12 = 0.0048 (0.48 % de las impresiones).

---

## 2. Probabilidad condicional y Bayes

```text
P(A|B) = P(B|A) · P(A) / P(B)
```

### Ejemplo: prueba de detección de fraude

- 1 % de las transacciones son fraudulentas: P(F) = 0.01.
- La alerta detecta el 90 % de fraudes: P(A|F) = 0.90.
- La alerta marca el 5 % de transacciones legítimas: P(A|no F) = 0.05.

¿Qué probabilidad hay de que una transacción marcada sea fraude?

```text
P(A) = 0.90×0.01 + 0.05×0.99 = 0.009 + 0.0495 = 0.0585
P(F|A) = 0.90×0.01 / 0.0585 = 0.1538 → 15.4 %
```

Aunque la prueba parece "90 % precisa", solo el 15 % de las alertas son fraude, porque la base es pequeña. Este es el **problema de la tasa base**, clave en analítica y en IA.

---

## 3. Variables aleatorias y distribuciones

### Discretas

- **Bernoulli:** un ensayo con éxito/fracaso (clic/no clic).
- **Binomial:** número de éxitos en n ensayos independientes con probabilidad p.
- **Poisson:** número de eventos en un intervalo (llamadas por hora, pedidos por día).

### Continuas

- **Uniforme:** todos los intervalos de igual longitud tienen igual probabilidad.
- **Normal:** campana simétrica; media y desviación estándar la definen.
- **Exponencial:** tiempo entre eventos (llegadas, duración de una llamada).
- **Log-normal:** variable positiva con cola a la derecha (ingresos, ticket).

### normalidad

No asumas normalidad. Verifica con:

- Histograma.
- Q-Q plot.
- Asimetría y curtosis.
- Pruebas formales (Shapiro-Wilk para muestras pequeñas).

Con n grande, el teorema central del límite ayuda con la distribución de la media, no con la distribución de los datos individuales.

---

## 4. Teorema central del límite

La distribución de la media muestral se aproxima a una normal a medida que n crece, aunque la población no sea normal, siempre que las observaciones sean independientes y la varianza sea finita.

Consecuencia:

```text
media muestral ≈ Normal(μ, σ/√n)
```

El **error estándar** (`σ/√n`) disminuye con la raíz de n: para reducirlo a la mitad, necesitas cuatro veces más muestra.

---

## 5. Intervalos de confianza

Un intervalo de confianza del 95 % para una media (aproximado):

```text
media ± 1.96 · (s / √n)
```

### Interpretación correcta

"Si repitiéramos el muestreo muchas veces, el 95 % de los intervalos construidos contendría la media poblacional." **No** significa "hay 95 % de probabilidad de que la media esté en este intervalo" en sentido bayesiano estricto.

### Ejemplo

Ticket promedio de una muestra de 100 clientes: S/ 320, desviación S/ 90.

```text
EE = 90 / √100 = 9
IC 95 % ≈ 320 ± 1.96×9 = [302.4, 337.6]
```

Interpretación: el ticket promedio poblacional probablemente está en ese rango; la estimación puntual es 320.

### Factores que afectan el ancho

- Más n → intervalo más angosto.
- Más variabilidad → más ancho.
- Más confianza (99 %) → más ancho.

---

## 6. Pruebas de hipótesis

### Pasos

1. Define H0 (hipótesis nula) y H1 (alternativa).
2. Elige el nivel de significancia α (habitualmente 0.05).
3. Selecciona la prueba adecuada.
4. Calcula el estadístico y el valor p.
5. Decide y, sobre todo, interpreta en contexto.

### Ejemplo

H0: el ticket promedio no cambió después de la campaña (μ_antes = μ_después).
H1: el ticket promedio cambió.

Si p = 0.03 y α = 0.05, rechazas H0 al 5 %. Pero:

- No sabes si el cambio es grande.
- No sabes si la campaña lo causó.
- Con muchas pruebas, algún p < 0.05 aparece por azar.

### Valor p

Es la probabilidad de observar un resultado al menos tan extremo como el obtenido, **si H0 es cierta**. No es la probabilidad de que H0 sea verdadera.

### Errores

| Decisión | H0 verdadera | H0 falsa |
|---|---|---|
| Rechazar H0 | Error tipo I (α) | Correcto |
| No rechazar H0 | Correcto | Error tipo II (β) |

La potencia es `1 − β`: probabilidad de detectar un efecto cuando existe.

---

## 7. Elegir la prueba

| Pregunta | Datos | Prueba |
|---|---|---|
| ¿Dos medias son distintas? | Dos grupos independientes | t de Student |
| ¿Antes y después en el mismo grupo? | Pares | t pareada |
| ¿Tres o más medias? | Grupos independientes | ANOVA |
| ¿Dos proporciones? | Conteos | z de proporciones / chi-cuadrado |
| ¿Asociación entre categóricas? | Tabla de contingencia | chi-cuadrado |
| ¿Normalidad? | Muestra | Shapiro-Wilk / Anderson-Darling |
| ¿Diferencia no paramétrica? | Orden | Mann-Whitney / Kruskal-Wallis |

### Supuestos de la t de Student

- Observaciones independientes.
- Aproximadamente normal en cada grupo (o n grande).
- Varianzas similares (o usar Welch).

Si los supuestos no se cumplen, usa alternativas no paramétricas o transforma los datos, y documenta.

---

## 8. Tamaño del efecto y relevancia

Un resultado puede ser estadísticamente significativo y comercialmente irrelevante.

| Medida | Uso |
|---|---|
| Diferencia de medias | Efecto absoluto |
| Diferencia porcentual | Efecto relativo |
| d de Cohen | Efecto estandarizado |
| Riesgo relativo | Proporciones |
| Odds ratio | Asociación en tablas 2×2 |

**Regla:** reporta siempre el efecto estimado, el intervalo de confianza y el contexto de negocio, no solo el valor p.

---

## 9. Muestreo

### Tipos

- **Aleatorio simple:** todos tienen igual probabilidad.
- **Estratificado:** divide en grupos y muestrea cada uno.
- **Por conglomerados:** selecciona grupos completos.
- **Por conveniencia:** accesible, pero sesgado.

### Sesgos

- **Supervivencia:** analizar solo a los que quedaron.
- **No respuesta:** los que no contestan difieren de los que sí.
- **Autoselección:** participan los más motivados.
- **Cobertura:** la muestra no incluye parte de la población.

El dataset de una empresa no es una muestra aleatoria de "el mercado": es su base de clientes. Cuidado al generalizar.

---

## 10. A/B testing para analistas

### Diseño

1. Define métrica primaria y guardarraíles.
2. Calcula el tamaño muestral antes de empezar.
3. Aleatoriza correctamente.
4. Define duración (evita mirar y parar antes de tiempo).
5. Analiza por intención de tratamiento.
6. Reporta efecto, IC y limitaciones.

### Errores

- Mirar el resultado cada día y detener cuando es significativo (peeking).
- Cambiar la métrica después de ver los datos.
- Múltiples comparaciones sin corrección.
- Ignorar estacionalidad.
- Contaminación entre grupos.

### Fórmula aproximada de tamaño muestral por grupo

Para comparar dos proporciones:

```text
n ≈ 16 · p(1−p) / Δ²
```

donde Δ es la diferencia mínima detectable. Es una aproximación; usa una calculadora o librería para el cálculo formal.

---

## 11. Inferencia en la práctica empresarial

- No siempre puedes experimentar: usa comparaciones antes/después con cautela.
- Un dashboard no necesita pruebas de hipótesis para cada gráfico.
- Usa intervalos de confianza para comunicar incertidumbre.
- Declara cuando una diferencia es descriptiva y no causal.
- Con datos observacionales, considera variables de confusión.

---

## 12. Ejemplo con Python

```python
import pandas as pd
from scipy import stats

ventas = pd.read_csv("datasets/raw/ventas.csv", parse_dates=["fecha"])
online = ventas.loc[ventas["canal"] == "Online", "venta_neta_pen"]
tienda = ventas.loc[ventas["canal"] == "Tienda", "venta_neta_pen"]

# t de Welch (no asume varianzas iguales)
t, p = stats.ttest_ind(online, tienda, equal_var=False)
print(f"t={t:.2f}, p={p:.4f}")

# Intervalo de confianza de la diferencia de medias
diff = online.mean() - tienda.mean()
se = (online.var(ddof=1)/len(online) + tienda.var(ddof=1)/len(tienda)) ** 0.5
ic = (diff - 1.96*se, diff + 1.96*se)
print(f"Diferencia: {diff:.2f}, IC 95%: {ic}")
```

Interpreta: si el IC incluye 0, no hay evidencia suficiente de diferencia al 5 %. Si no lo incluye, hay diferencia estadística, pero revisa magnitud y contexto.

---

## 13. Errores frecuentes

- Decir "probabilidad de que H0 sea cierta" al leer un valor p.
- Confundir significancia con relevancia.
- Ignorar el tamaño del efecto.
- Hacer múltiples pruebas y reportar solo la significativa.
- Usar una prueba paramétrica con datos muy sesgados y n pequeño.
- Comparar grupos no comparables.
- Generalizar de una muestra de conveniencia.
- Detener un experimento antes de tiempo.

---

## 14. Práctica

1. Calcula un IC 95 % para el ticket promedio por canal.
2. Compara las medias de venta entre dos canales con t de Welch.
3. Interpreta el valor p y el intervalo en una frase de negocio.
4. Diseña un A/B test para una campaña: métrica, hipótesis, duración y riesgo.
5. Explica el problema de la tasa base con un ejemplo de tu trabajo.

---

## 15. Referencias

- OpenStax. *Introductory Statistics*, capítulos 4-9.
- OpenIntro. *OpenIntro Statistics*, capítulos 4-7.
- NIST/SEMATECH. *Confidence Intervals* y *Hypothesis Testing*.
- Kohavi, Tang y Xu. *Trustworthy Online Controlled Experiments*.
- SciPy. *Statistical tests*. <https://docs.scipy.org/doc/scipy/reference/stats.html>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [01-descriptiva.md](01-descriptiva.md) · **Siguiente:** [03-correlacion-regresion.md](03-correlacion-regresion.md)
