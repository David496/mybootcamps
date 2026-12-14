# Estadística descriptiva: medir y describir datos

> Antes de inferir, describir. La estadística descriptiva responde: cómo se distribuyen los datos, dónde está el centro, cuánto varían y qué casos son atípicos.

---

## 1. Población, muestra y unidad de análisis

- **Población:** todos los elementos sobre los que quieres concluir. Ejemplo: todas las ventas de 2026.
- **Muestra:** subconjunto observado. Ejemplo: 500 ventas auditadas.
- **Unidad de análisis:** qué representa una fila. Ejemplo: una línea de venta, un cliente, un mes.
- **Variable:** característica medida. Ejemplo: venta neta, canal, antigüedad.
- **Observación:** un valor de una variable en una unidad.

**Error frecuente:** mezclar niveles. Si una fila es una línea de venta y calculas el ticket promedio por línea, no estás midiendo el ticket por transacción.

---

## 2. Tipos de variables y escalas

| Tipo | Ejemplo | Operaciones válidas | Operaciones inválidas |
|---|---|---|---|
| Nominal | canal, ciudad | Frecuencias, moda | Media, mediana |
| Ordinal | satisfacción baja/media/alta | Frecuencias, mediana, percentiles | Media aritmética sin justificar |
| Discreta | número de compras | Media, mediana, conteos | — |
| Continua | monto, tiempo | Media, desviación, percentiles | — |

### Escalas

- **Nominal:** etiquetas sin orden.
- **Ordinal:** orden, distancias no necesariamente iguales.
- **Intervalo:** distancias iguales, cero arbitrario.
- **Razón:** distancias iguales, cero absoluto (ventas en soles).

La escala determina qué gráfico y qué estadístico tienen sentido.

---

## 3. Tablas de frecuencia

Para variables categóricas:

| Canal | Líneas | % |
|---|---:|---:|
| Online | 2 100 | 32.3 |
| Tienda | 1 900 | 29.2 |
| Corporativo | 1 400 | 21.5 |
| Distribuidor | 1 100 | 16.9 |
| **Total** | **6 500** | **100.0** |

Reglas:

- Incluye total y porcentajes.
- Ordena por frecuencia si no hay orden natural.
- Agrupa categorías raras en "Otros" solo si tiene sentido.
- No uses gráficos de torta con más de 5 categorías.

### Histograma

Para variables continuas:

1. Define número de bins (regla de Sturges: `1 + 3.322·log10(n)`).
2. Examina forma: simétrica, sesgada, bimodal.
3. Busca huecos y picos.
4. No confundas bins con categorías de negocio.

---

## 4. Medidas de tendencia central

### Media

```text
media = Σx / n
```

Sensible a valores extremos.

### Mediana

Valor que divide la muestra ordenada en dos mitades. Robusta a outliers.

### Moda

Valor más frecuente. Útil para categorías; puede haber varias.

### Ejemplo

Ventas: `[100, 120, 130, 150, 5000]`

- Media = 1 100.
- Mediana = 130.
- Moda = no hay (todos distintos).

**Interpretación:** la media está inflada por un cliente corporativo. Para describir al cliente típico, la mediana es mejor. Para el total facturado, la media no importa: importa la suma.

### Media recortada

Elimina un porcentaje de valores extremos antes de promediar. Útil cuando hay outliers conocidos, pero debe declararse.

---

## 5. Medidas de dispersión

| Medida | Fórmula | Interpretación |
|---|---|---|
| Rango | máx − mín | Amplitud total; sensible a outliers |
| Varianza | Σ(x − media)² / (n−1) | Unidades al cuadrado |
| Desviación estándar | √varianza | Dispersión en unidades originales |
| IQR | Q3 − Q1 | Rango del 50 % central |
| Coeficiente de variación | σ / media | Dispersión relativa |

### Por qué importa

Dos sucursales con venta promedio de S/ 50 000 pueden ser muy distintas:

- Sucursal A: todos los días entre S/ 45 000 y S/ 55 000.
- Sucursal B: días de S/ 5 000 y días de S/ 95 000.

La media es igual; la gestión es diferente.

### Percentiles

- P25 (Q1): 25 % de los valores están por debajo.
- P50 (mediana).
- P75 (Q3).
- P90/P95: cola alta; útil para acuerdos de nivel de servicio.

---

## 6. Forma de la distribución

### Asimetría

- **Simétrica:** media ≈ mediana.
- **Sesgada a la derecha:** cola de valores altos; media > mediana (ingresos, ticket).
- **Sesgada a la izquierda:** cola de valores bajos; media < mediana.

### Curtosis

Mide el peso de las colas. Una curtosis alta indica más valores extremos de lo esperado bajo normalidad. No la interpretes sin contexto.

### Multimodalidad

Dos picos pueden indicar dos poblaciones mezcladas (por ejemplo, clientes corporativos y minoristas). Segmenta antes de concluir.

---

## 7. Valores atípicos

### Criterios

- **Tukey:** fuera de `[Q1 − 1.5·IQR, Q3 + 1.5·IQR]`.
- **Z-score:** `|x − media| / σ > 3`.
- **Regla de negocio:** venta mayor a un umbral definido.
- **Distancia de Mahalanobis:** multivariado (avanzado).

### Qué hacer

1. Investigar: ¿error de captura, evento real, cliente excepcional?
2. Documentar.
3. Decidir: mantener, corregir, excluir o analizar por separado.
4. Nunca eliminar automáticamente para "mejorar" el resultado.

### Ejemplo

Una venta de S/ 5 000 000 en un dataset con mediana de S/ 800 puede ser:

- Un contrato corporativo legítimo → mantener y segmentar.
- Un error de decimal → corregir.
- Un duplicado → eliminar la fila duplicada, no el valor.

---

## 8. Análisis bivariado descriptivo

### Categórica × numérica

Compara distribuciones por grupo: boxplot de ticket por canal.

### Numérica × numérica

Dispersión y correlación (ver archivo 03).

### Categórica × categórica

Tabla de contingencia:

| Canal | Rentable | No rentable |
|---|---:|---:|
| Online | 1 800 | 300 |
| Tienda | 1 500 | 400 |

Los porcentajes por fila suelen ser más informativos que los conteos absolutos.

---

## 9. Ejemplo completo con el dataset

Pregunta: ¿cómo se distribuye la venta neta por línea?

```python
import pandas as pd

ventas = pd.read_csv("datasets/raw/ventas.csv", parse_dates=["fecha"])
s = ventas["venta_neta_pen"]

print(s.describe(percentiles=[0.25, 0.5, 0.75, 0.9, 0.95, 0.99]))
print("Mediana:", s.median())
print("IQR:", s.quantile(0.75) - s.quantile(0.25))
print("Asimetría:", s.skew())
```

Interpretación esperada:

- Media mayor que mediana → sesgo a la derecha.
- P99 muy superior al P75 → cola de ventas grandes.
- Decidir si el análisis debe separar líneas corporativas.

```sql
SELECT
    COUNT(*) AS lineas,
    ROUND(AVG(venta_neta_pen), 2) AS media,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY venta_neta_pen)::NUMERIC, 2) AS mediana,
    ROUND(STDDEV_SAMP(venta_neta_pen), 2) AS desv_std,
    ROUND(MIN(venta_neta_pen), 2) AS minimo,
    ROUND(MAX(venta_neta_pen), 2) AS maximo
FROM ventas;
```

---

## 10. Cómo reportar descriptiva

Incluye siempre:

- n (tamaño de muestra).
- Media y mediana.
- Desviación estándar o IQR.
- Mínimo y máximo (o P1/P99).
- Nulos.
- Periodo y filtros.
- Una visualización.

Ejemplo de frase:

> "La venta neta por línea tiene una mediana de S/ 3 420 y una media de S/ 6 239; la diferencia indica sesgo por ventas corporativas. El 50 % central está entre S/ 1 850 y S/ 7 900 (IQR S/ 6 050). Se analizó por separado el segmento corporativo."

---

## 11. Errores frecuentes

- Reportar solo el promedio.
- Promediar promedios de grupos de distinto tamaño.
- Usar media en variables ordinales.
- Eliminar outliers sin investigar.
- Confundir desviación estándar con error estándar.
- Comparar distribuciones con distinto n sin mencionarlo.
- Ocultar nulos.
- Graficar un histograma con bins que esconden la bimodalidad.

---

## 12. Práctica

1. Calcula n, media, mediana, desviación e IQR de `venta_neta_pen`.
2. Haz un histograma y describe la forma.
3. Compara la distribución por canal con boxplots.
4. Identifica outliers con Tukey y clasifícalos por segmento.
5. Escribe un párrafo de 5 líneas con los hallazgos y una limitación.

---

## 13. Referencias

- OpenStax. *Introductory Statistics*, capítulos 1-3.
- OpenIntro. *OpenIntro Statistics*, capítulos 1-2.
- NIST/SEMATECH. *Measures of Scale* y *Exploratory Data Analysis*.
- pandas. *Descriptive statistics*. <https://pandas.pydata.org/docs/user_guide/basics.html#descriptive-statistics>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [02-probabilidad-inferencia.md](02-probabilidad-inferencia.md)
