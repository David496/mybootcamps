# Cohortes, churn y funnels

> Retener es más barato que adquirir, pero solo si sabes a quién retener y qué significa "irse". Este archivo cubre las tres herramientas que responden esas preguntas.

---

## 1. Cohortes

Una cohorte es un grupo de clientes que comparte un evento en el tiempo: primera compra, alta, primera campaña.

### Cohorte de primera compra

```sql
WITH primera AS (
    SELECT cliente_id, DATE_TRUNC('month', MIN(fecha)) AS cohorte
    FROM ventas
    GROUP BY cliente_id
),
actividad AS (
    SELECT DISTINCT
        v.cliente_id,
        p.cohorte,
        DATE_TRUNC('month', v.fecha) AS mes_actividad
    FROM ventas v
    JOIN primera p ON p.cliente_id = v.cliente_id
)
SELECT
    cohorte,
    mes_actividad,
    COUNT(DISTINCT cliente_id) AS clientes_activos
FROM actividad
GROUP BY cohorte, mes_actividad
ORDER BY cohorte, mes_actividad;
```

### Matriz de retención

| Cohorte | M0 | M1 | M2 | M3 |
|---|---:|---:|---:|---:|
| 2026-01 | 20 | 8 | 5 | 4 |
| 2026-02 | 25 | 10 | 6 | — |
| 2026-03 | 18 | 7 | — | — |

Cada fila es una cohorte; cada columna, meses desde la primera compra. Normaliza por el tamaño inicial para comparar porcentajes.

### Interpretación

- M0 siempre es 100 % (por definición).
- La caída entre M0 y M1 mide la retención temprana.
- Si cohortes recientes retienen peor, hay un problema de adquisición u onboarding.
- No compares cohortes con distinta madurez (una cohorte de hace un mes no tiene M6).

---

## 2. Churn

### Definición

Churn es la proporción de clientes que dejan de comprar en una ventana definida.

```text
churn = clientes perdidos / clientes al inicio del periodo
```

### Ventana

La ventana depende del ciclo de compra:

- Suscripción mensual: 30 días.
- Retail recurrente: 90-180 días.
- Compra industrial: 365 días.

No existe una ventana universal. Define y documenta.

### SQL

```sql
WITH corte AS (
    SELECT DATE '2026-12-01' AS fecha_corte
),
clientes AS (
    SELECT
        cliente_id,
        MAX(fecha) AS ultima_compra
    FROM ventas
    GROUP BY cliente_id
)
SELECT
    COUNT(*) AS clientes,
    COUNT(*) FILTER (
        WHERE ultima_compra < fecha_corte - INTERVAL '90 days'
    ) AS churn_90,
    COUNT(*) FILTER (
        WHERE ultima_compra < fecha_corte - INTERVAL '90 days'
    )::NUMERIC / NULLIF(COUNT(*), 0) AS tasa_churn_90
FROM clientes CROSS JOIN corte;
```

### Churn por cohorte

```sql
WITH primera AS (
    SELECT cliente_id, DATE_TRUNC('month', MIN(fecha)) AS cohorte
    FROM ventas GROUP BY cliente_id
),
ultima AS (
    SELECT cliente_id, MAX(fecha) AS ultima_compra
    FROM ventas GROUP BY cliente_id
)
SELECT
    p.cohorte,
    COUNT(*) AS clientes,
    COUNT(*) FILTER (
        WHERE u.ultima_compra < DATE '2026-12-01' - INTERVAL '90 days'
    ) AS churn,
    COUNT(*) FILTER (
        WHERE u.ultima_compra < DATE '2026-12-01' - INTERVAL '90 days'
    )::NUMERIC / NULLIF(COUNT(*), 0) AS tasa
FROM primera p
JOIN ultima u ON u.cliente_id = p.cliente_id
GROUP BY p.cohorte
ORDER BY p.cohorte;
```

### Cuidado

- Un cliente estacional no es churn.
- Un cliente que compra cada 6 meses puede parecer perdido con ventana de 90 días.
- El churn calculado sobre la base actual excluye a quienes nunca volvieron y ya no están; define la población.
- No confundas churn de clientes con churn de ingresos (MRR churn).

---

## 3. Retención vs churn

```text
retención = 1 − churn
```

Solo si la población y la ventana son consistentes.

### Retención por ingresos

```text
retención de ingresos = ingresos del periodo de clientes de la cohorte / ingresos iniciales
```

Puede ser más informativa que la retención de clientes si pocos clientes grandes se van.

---

## 4. Funnel

### Etapas

```text
Impresiones → Clics → Leads → Oportunidades → Conversiones → Recompra
```

### SQL con el dataset de campañas

```sql
SELECT
    canal,
    SUM(impresiones) AS impresiones,
    SUM(clics) AS clics,
    SUM(leads) AS leads,
    SUM(conversiones) AS conversiones,
    SUM(clics)::NUMERIC / NULLIF(SUM(impresiones), 0) AS ctr,
    SUM(leads)::NUMERIC / NULLIF(SUM(clics), 0) AS tasa_lead,
    SUM(conversiones)::NUMERIC / NULLIF(SUM(leads), 0) AS tasa_conversion
FROM campanias_marketing
GROUP BY canal
ORDER BY conversiones DESC;
```

### Interpretación

- La etapa con mayor caída absoluta puede no ser la de mayor impacto.
- Calcula el efecto de mejorar cada tasa en el resultado final.
- Compara canales con el mismo periodo y definición.

### Ejemplo de priorización

| Etapa | Tasa actual | Volumen | Mejora potencial |
|---|---:|---:|---:|
| CTR | 2.0 % | 1 000 000 | +0.5 pts → +5 000 clics |
| Lead | 10 % | 20 000 | +2 pts → +4 000 leads |
| Conversión | 5 % | 2 000 | +1 pt → +400 conversiones |

La mejora con mayor impacto depende del valor por conversión, no solo del porcentaje.

---

## 5. Campañas y atribución

### Métricas

```text
CAC = costo / conversiones
ROAS = ingresos atribuidos / costo
ROI = (margen atribuido − costo) / costo
```

### Atribución

- **Último clic:** simple, pero ignora el descubrimiento.
- **Primer clic:** valora la adquisición.
- **Lineal:** reparte entre etapas.
- **Basada en datos:** modelos, requieren volumen.

El dataset trae `ingresos_atribuidos_pen`, que es una simulación. Declara que no es una atribución causal.

### Evaluación

1. ¿La campaña tenía grupo de control?
2. ¿El periodo es comparable?
3. ¿Se midió margen, no solo ingresos?
4. ¿El CAC es sostenible?
5. ¿El efecto se mantiene después de la campaña?

Sin grupo de control, di "asociación", no "causa".

---

## 6. Análisis de cohortes en pandas

```python
import pandas as pd

ventas = pd.read_csv("datasets/raw/ventas.csv", parse_dates=["fecha"])
ventas["mes"] = ventas["fecha"].dt.to_period("M")

primera = ventas.groupby("cliente_id")["mes"].min().rename("cohorte")
base = ventas.join(primera, on="cliente_id")
base["indice"] = (
    (base["mes"].dt.year - base["cohorte"].dt.year) * 12
    + (base["mes"].dt.month - base["cohorte"].dt.month)
)

tabla = (
    base.groupby(["cohorte", "indice"])["cliente_id"]
    .nunique()
    .unstack(fill_value=0)
)
retencion = tabla.div(tabla[0], axis=0)
print(retencion.round(3))
```

---

## 7. Comunicación

### Para gerencia

> "La retención a 90 días cayó de 42 % a 35 % en las cohortes de 2026. La caída se concentra en clientes adquiridos por campañas de descuento. Recomendamos revisar la calidad del lead y el onboarding, no aumentar el descuento."

### Para marketing

> "El canal email tiene el mayor CTR, pero el canal corporativo tiene mejor conversión a cliente rentable. Optimizar solo CTR nos llevaría a invertir en el canal equivocado."

### Para el equipo técnico

> "Churn definido como sin compras en 90 días, corte 2026-12-01, población de clientes con al menos una compra. Cohortes por mes de primera compra. No se excluyeron clientes estacionales; limitación declarada."

---

## 8. Errores frecuentes

- Calcular churn sin ventana.
- Mezclar churn de clientes e ingresos.
- Comparar cohortes con distinta madurez.
- Usar M0 = 100 % y olvidar el tamaño absoluto.
- Atribuir ingresos de campaña sin control.
- Optimizar CTR sin conversión.
- Ignorar el margen en ROAS.
- No documentar la definición.
- Presentar correlación como causalidad.

---

## 9. Práctica

1. Construye la matriz de retención por cohorte mensual.
2. Calcula churn a 90 y 180 días.
3. Compara churn por canal de adquisición.
4. Calcula el funnel por canal.
5. Evalúa CAC y ROAS por campaña.
6. Escribe 3 recomendaciones con métrica de seguimiento.
7. Declara 3 limitaciones.

---

## 10. Referencias

- Hyndman y Athanasopoulos. *Forecasting: Principles and Practice*.
- Kohavi, Tang y Xu. *Trustworthy Online Controlled Experiments*.
- Google Analytics. *Cohort analysis*. <https://support.google.com/analytics/answer/6074676>
- Croll y Yoskovitz. *Lean Analytics*.
- Fader, P. *Customer Centricity*.

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [02-analisis-clientes-rfm-clv.md](02-analisis-clientes-rfm-clv.md) · **Siguiente módulo:** [11-etl-elt](../11-etl-elt/README.md)
