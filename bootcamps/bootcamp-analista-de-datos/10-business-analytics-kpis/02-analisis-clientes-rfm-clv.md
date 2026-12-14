# Análisis de clientes: RFM, segmentación y CLV

> No todos los clientes valen lo mismo. Tratarlos como un promedio lleva a invertir en los que no responden y descuidar a los que sostienen el negocio.

---

## 1. Por qué segmentar

Un promedio global oculta:

- Clientes de alto valor y bajo valor.
- Compradores frecuentes y ocasionales.
- Clientes leales y en riesgo.
- Distintos márgenes por segmento.

Segmentar permite:

- Priorizar esfuerzo comercial.
- Diseñar campañas diferenciadas.
- Asignar presupuesto.
- Medir retención por grupo.
- Evitar recomendaciones genéricas.

---

## 2. RFM

### Definición

| Componente | Pregunta | Cálculo |
|---|---|---|
| Recencia (R) | ¿Cuándo compró por última vez? | Días desde la última compra |
| Frecuencia (F) | ¿Cuántas veces compró? | Pedidos distintos |
| Monetario (M) | ¿Cuánto gastó? | Suma de ventas netas |

### Construcción

```sql
WITH base AS (
    SELECT
        cliente_id,
        MAX(fecha) AS ultima_compra,
        COUNT(DISTINCT venta_id) AS frecuencia,
        SUM(venta_neta_pen) AS monetario
    FROM ventas
    GROUP BY cliente_id
),
rfm AS (
    SELECT
        cliente_id,
        ultima_compra,
        frecuencia,
        monetario,
        NTILE(5) OVER (ORDER BY ultima_compra DESC) AS r,
        NTILE(5) OVER (ORDER BY frecuencia DESC) AS f,
        NTILE(5) OVER (ORDER BY monetario DESC) AS m
    FROM base
)
SELECT * FROM rfm;
```

### Puntajes

- 5 = mejor (más reciente, más frecuente, más monetario).
- 1 = peor.

### Segmentos

| Segmento | Regla | Acción |
|---|---|---|
| Campeones | R≥4, F≥4, M≥4 | Fidelizar, pedir referidos |
| Leales | R≥3, F≥3 | Upsell, programas de puntos |
| Potenciales | R≥4, F≤2 | Onboarding, segunda compra |
| En riesgo | R≤2, F≥3 | Reactivación |
| Perdidos | R≤2, F≤2 | Campaña de bajo costo o archivar |
| Ocasionales | resto | Nutrición |

Las reglas son orientativas. Ajusta según el ciclo de compra.

### RFM en pandas

```python
import pandas as pd

corte = ventas["fecha"].max() + pd.Timedelta(days=1)
rfm = ventas.groupby("cliente_id").agg(
    recencia=("fecha", lambda s: (corte - s.max()).days),
    frecuencia=("venta_id", "nunique"),
    monetario=("venta_neta_pen", "sum"),
)
rfm["r"] = pd.qcut(rfm["recencia"], 5, labels=[5,4,3,2,1]).astype(int)
rfm["f"] = pd.qcut(rfm["frecuencia"].rank(method="first"), 5, labels=[1,2,3,4,5]).astype(int)
rfm["m"] = pd.qcut(rfm["monetario"], 5, labels=[1,2,3,4,5]).astype(int)
rfm["rfm"] = rfm[["r","f","m"]].sum(axis=1)
```

**Cuidado:** `qcut` falla si hay muchos valores repetidos. Usa `rank(method="first")` o `duplicates="drop"`.

---

## 3. Segmentación por valor

Además de RFM, puedes segmentar por:

- Ventas acumuladas.
- Margen acumulado.
- Ticket promedio.
- Categoría preferida.
- Canal.
- Departamento.

### Regla 80/20

```sql
WITH cliente_venta AS (
    SELECT cliente_id, SUM(venta_neta_pen) AS venta
    FROM ventas
    GROUP BY cliente_id
),
acumulado AS (
    SELECT
        cliente_id,
        venta,
        SUM(venta) OVER (ORDER BY venta DESC) / SUM(venta) OVER () AS acum
    FROM cliente_venta
)
SELECT
    COUNT(*) FILTER (WHERE acum <= 0.80) AS clientes_80,
    COUNT(*) AS clientes_total
FROM acumulado;
```

No asumas que siempre se cumple 80/20. Verifícalo.

---

## 4. CLV

### CLV histórico

```text
CLV histórico = margen acumulado del cliente
```

Es lo que ya generó. Útil para comparar.

### CLV simple prospectivo

```text
CLV = ticket × frecuencia anual × años esperados × margen %
```

### CLV con retención

```text
CLV = margen anual × (retención / (1 + tasa_descuento − retención))
```

Es un modelo simplificado. Declara los supuestos.

### CLV por segmento

Calcula CLV para cada segmento RFM. No uses un único CLV para toda la base.

### Errores

- Usar ingresos en lugar de margen.
- Ignorar el churn.
- Asumir vida infinita.
- No descontar el tiempo.
- Presentar el CLV como un dato exacto.

---

## 5. CAC y rentabilidad por canal

```sql
SELECT
    canal,
    COUNT(DISTINCT cliente_id) AS clientes,
    SUM(venta_neta_pen) AS venta,
    SUM(margen_bruto_pen) AS margen
FROM ventas
GROUP BY canal;
```

Si tienes costo de adquisición por canal:

```text
CAC_canal = inversión_canal / nuevos_clientes_canal
margen_primer_año = margen_promedio_cliente × compras_primer_año
payback = CAC / margen_mensual
```

No atribuyas todos los ingresos a un canal sin un modelo de atribución. Declara el criterio.

---

## 6. Matriz de valor y retención

|  | Baja retención | Alta retención |
|---|---|---|
| **Alto valor** | Oportunidad urgente | Proteger |
| **Bajo valor** | Evaluar | Mantener con bajo costo |

Acciones:

- Alto valor / alta retención: fidelización, upsell.
- Alto valor / baja retención: reactivación prioritaria.
- Bajo valor / alta retención: eficiencia, autoservicio.
- Bajo valor / baja retención: reducir inversión.

---

## 7. Ejemplo integrador con el dataset

```python
import pandas as pd

ventas = pd.read_csv("datasets/raw/ventas.csv", parse_dates=["fecha"])
corte = ventas["fecha"].max() + pd.Timedelta(days=1)

rfm = (
    ventas.groupby("cliente_id")
    .agg(
        ultima=("fecha", "max"),
        frecuencia=("venta_id", "nunique"),
        monetario=("venta_neta_pen", "sum"),
        margen=("margen_bruto_pen", "sum"),
    )
    .reset_index()
)
rfm["recencia"] = (corte - rfm["ultima"]).dt.days
rfm["r"] = pd.qcut(rfm["recencia"], 5, labels=[5,4,3,2,1]).astype(int)
rfm["f"] = pd.qcut(rfm["frecuencia"].rank(method="first"), 5, labels=[1,2,3,4,5]).astype(int)
rfm["m"] = pd.qcut(rfm["monetario"].rank(method="first"), 5, labels=[1,2,3,4,5]).astype(int)

def segmento(row):
    r, f, m = row["r"], row["f"], row["m"]
    if r >= 4 and f >= 4 and m >= 4:
        return "Campeón"
    if r >= 3 and f >= 3:
        return "Leal"
    if r >= 4 and f <= 2:
        return "Potencial"
    if r <= 2 and f >= 3:
        return "En riesgo"
    if r <= 2 and f <= 2:
        return "Perdido"
    return "Ocasional"

rfm["segmento"] = rfm.apply(segmento, axis=1)
print(rfm.groupby("segmento").agg(
    clientes=("cliente_id", "count"),
    venta=("monetario", "sum"),
    margen=("margen", "sum"),
).sort_values("venta", ascending=False))
```

---

## 8. Comunicación

### Para gerencia

> "El 18 % de los clientes concentra el 52 % de la venta. El segmento 'En riesgo' representa S/ 3.2 millones de venta histórica y no compra desde hace más de 180 días. Recomendamos una campaña de reactivación con oferta limitada y medir recompra a 60 días."

### Para marketing

> "Los clientes adquiridos por campañas de email tienen mayor frecuencia pero menor ticket. Conviene segmentar el mensaje por valor, no enviar la misma promoción a todos."

### Para el equipo técnico

> "RFM se calculó con corte al 2026-12-01, frecuencia por pedidos distintos, monetario por venta neta. Los quintiles usan `qcut` con desempate por rango. No se excluyeron clientes sin compras porque la base solo contiene compradores."

---

## 9. Errores frecuentes

- Calcular RFM sin fecha de corte.
- Usar `COUNT(*)` en lugar de pedidos distintos.
- Segmentar con quintiles sin revisar empates.
- Ignorar el margen.
- Confundir CLV histórico con prospectivo.
- Calcular CAC sin costos completos.
- Atribuir ingresos de forma ingenua.
- No medir el efecto de la campaña.
- Presentar segmentos como verdades absolutas.

---

## 10. Práctica

1. Calcula RFM con corte al último día del dataset.
2. Describe el tamaño y valor de cada segmento.
3. Identifica los 10 clientes de mayor margen.
4. Calcula CLV histórico por segmento.
5. Estima un CLV simple con supuestos.
6. Diseña una acción para "En riesgo" y su métrica.
7. Documenta limitaciones.

---

## 11. Referencias

- Hughes, A. *Strategic Database Marketing* (RFM).
- Croll y Yoskovitz. *Lean Analytics*.
- Fader, P. *Customer Centricity*.
- SQLBI. *Customer segmentation*. <https://www.daxpatterns.com/>
- Google Analytics. *Cohort analysis*. <https://support.google.com/analytics/answer/6074676>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [01-metricas-negocio.md](01-metricas-negocio.md) · **Siguiente:** [03-cohortes-churn-funnel.md](03-cohortes-churn-funnel.md)
