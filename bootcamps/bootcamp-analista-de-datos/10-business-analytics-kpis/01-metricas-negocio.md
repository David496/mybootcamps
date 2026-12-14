# Métricas de negocio y unit economics

> Elegir la métrica correcta es una decisión de negocio, no una decisión técnica. Una métrica mal elegida puede mejorar mientras el negocio empeora.

---

## 1. Del objetivo al indicador

### Preguntas iniciales

1. ¿Qué queremos lograr?
2. ¿Qué decisión se toma con este indicador?
3. ¿Quién es responsable?
4. ¿Con qué frecuencia se revisa?
5. ¿Qué comportamiento incentiva?
6. ¿Qué efecto perverso puede generar?
7. ¿Qué guardarraíl lo acompaña?

### Ejemplo

| Objetivo | Métrica | Guardarraíl |
|---|---|---|
| Crecer en ventas | Ventas netas | Margen bruto, devoluciones |
| Mejorar rentabilidad | Margen % | Volumen, satisfacción |
| Retener clientes | Retención 90 días | Valor del cliente |
| Adquirir clientes | Nuevos clientes | CAC, churn temprano |
| Optimizar inventario | Rotación | Quiebres, obsolescencia |

---

## 2. Sistema de KPIs

### Pirámide

```text
Nivel 1: Resultado (ventas, margen, EBITDA)
Nivel 2: Impulsores (clientes, frecuencia, ticket, conversión)
Nivel 3: Operativos (tiempo de entrega, quiebres, tickets de soporte)
Nivel 4: Calidad (nulos, retrasos, reclamos)
```

### Reglas

- Máximo 5-7 KPIs en un tablero gerencial.
- Cada KPI tiene dueño.
- Cada KPI tiene definición versionada.
- Cada KPI tiene una acción asociada.
- Cada KPI tiene un guardarraíl.

---

## 3. Métricas comerciales

### Ventas netas

```text
ventas netas = ventas brutas − descuentos − devoluciones
```

En el dataset no hay devoluciones; decláralo.

### Ticket promedio

```text
ticket = ventas netas / número de pedidos
```

No es `AVG(venta_neta_pen)` por línea. Una línea no es un pedido.

### Unidades por pedido

```text
UPO = unidades / pedidos
```

### Crecimiento

```text
crecimiento % = (actual − anterior) / anterior
```

Define la base: mes anterior, mismo mes del año anterior, YTD.

### Margen bruto

```text
margen bruto = ventas netas − costo de ventas
margen % = margen bruto / ventas netas
```

### Descuento promedio ponderado

```text
descuento ponderado = Σ(venta_neta × descuento) / Σ(venta_neta)
```

Un promedio simple de descuentos puede engañar si las líneas tienen montos muy distintos.

### Participación

```text
participación = ventas del segmento / ventas totales
```

---

## 4. Unit economics

### CLV simple

```text
CLV = ticket × frecuencia anual × años de relación × margen %
```

Ejemplo:

- Ticket: S/ 300.
- Frecuencia: 4 compras/año.
- Años: 3.
- Margen: 30 %.

```text
CLV = 300 × 4 × 3 × 0.30 = S/ 1 080
```

Es una aproximación. No incluye descuento temporal, churn ni variación de ticket.

### CAC

```text
CAC = inversión en adquisición / nuevos clientes
```

Incluye marketing, ventas y herramientas atribuibles. Si no puedes separar, declara el supuesto.

### Ratio CLV/CAC

```text
CLV/CAC = CLV / CAC
```

Un ratio mayor a 3 suele considerarse saludable en SaaS, pero depende del sector. No lo apliques como regla universal.

### Payback

```text
payback (meses) = CAC / margen mensual por cliente
```

Si el payback es mayor que la vida esperada del cliente, el modelo no es sostenible.

---

## 5. Métricas de marketing

| Métrica | Fórmula | Cuidado |
|---|---|---|
| CTR | clics / impresiones | Mide interés, no conversión |
| CPL | costo / leads | Depende de la calidad del lead |
| Tasa de conversión | conversiones / leads | Define qué es conversión |
| CAC | costo / nuevos clientes | Atribución |
| ROAS | ingresos atribuidos / costo | No descuenta margen |
| ROI | (ingreso − costo) / costo | Requiere costos completos |
| Frecuencia | impresiones / alcance | Saturación |

### ROAS vs margen

Un ROAS de 4 puede ser malo si el margen es 10 %:

```text
Ingreso atribuido: S/ 4 000
Costo campaña: S/ 1 000
Margen 10 %: S/ 400
ROAS = 4
Margen después de campaña = 400 − 1 000 = −600
```

Siempre contrasta con margen.

---

## 6. Métricas de clientes

| Métrica | Definición | Cuidado |
|---|---|---|
| Clientes activos | Compraron en la ventana | Define ventana |
| Nuevos | Primera compra en el periodo | Distingue de reactivados |
| Retención | Volvieron / cohorte | Normaliza por cohorte |
| Churn | No compraron en X días | Depende del ciclo de compra |
| Frecuencia | Pedidos / cliente | Segmenta |
| Ticket | Ventas / pedidos | No promedies promedios |
| CLV | Valor esperado | Supuestos |

---

## 7. Métricas de operaciones

| Métrica | Fórmula | Interpretación |
|---|---|---|
| Rotación | costo de ventas / inventario promedio | Veces que rota el stock |
| Cobertura | inventario / ventas diarias | Días de stock |
| Quiebre | días sin stock / días | Disponibilidad |
| Fill rate | unidades entregadas / solicitadas | Nivel de servicio |
| Lead time | días desde pedido a entrega | Promesa al cliente |
| Entregas a tiempo | a tiempo / total | Cumplimiento |
| Costo logístico | costo / pedido | Eficiencia |

---

## 8. Métricas financieras

- Ingresos.
- Costo de ventas.
- Margen bruto.
- Gastos operativos.
- Margen operativo.
- EBITDA (si hay datos).
- Presupuesto vs real.
- Desviación absoluta y porcentual.
- Punto de equilibrio.

**Cuidado:** no presentes un margen calculado con datos parciales como utilidad neta auditable.

---

## 9. Métricas de producto digital

- DAU/MAU.
- Activación.
- Retención D1/D7/D30.
- Stickiness (DAU/MAU).
- Tiempo en producto.
- Tasa de finalización.
- Tickets de soporte.
- NPS.

No todas aplican a un negocio de retail o distribución.

---

## 10. Diseño de un tablero gerencial

### Página 1: salud del negocio

- Ventas netas.
- Margen %.
- Clientes activos.
- Ticket promedio.
- Crecimiento YoY.

### Página 2: crecimiento

- Nuevos clientes.
- CAC.
- Retención.
- Churn.
- CLV/CAC.

### Página 3: eficiencia

- Margen por canal.
- Descuento.
- Rotación.
- Quiebres.

Cada KPI con comparación (meta, periodo anterior, año anterior) y una nota de definición.

---

## 11. Ejemplo SQL: tablero de KPIs

```sql
WITH base AS (
    SELECT
        DATE_TRUNC('month', fecha) AS mes,
        canal,
        venta_id,
        cliente_id,
        venta_neta_pen,
        margen_bruto_pen
    FROM ventas
    WHERE fecha >= DATE '2026-01-01'
)
SELECT
    mes,
    canal,
    SUM(venta_neta_pen) AS ventas,
    SUM(margen_bruto_pen) AS margen,
    SUM(margen_bruto_pen) / NULLIF(SUM(venta_neta_pen), 0) AS margen_pct,
    COUNT(DISTINCT venta_id) AS pedidos,
    COUNT(DISTINCT cliente_id) AS clientes,
    SUM(venta_neta_pen) / NULLIF(COUNT(DISTINCT venta_id), 0) AS ticket,
    SUM(venta_neta_pen) / NULLIF(COUNT(DISTINCT cliente_id), 0) AS venta_por_cliente
FROM base
GROUP BY mes, canal
ORDER BY mes, canal;
```

---

## 12. Errores frecuentes

- Medir solo ventas.
- Ignorar el margen.
- Usar promedios simples en métricas ponderadas.
- Confundir pedidos con líneas.
- Definir churn sin ventana.
- Calcular CLV sin declarar supuestos.
- Comparar CAC de canales con distinto mix.
- Optimizar ROAS sin margen.
- Tener 30 KPIs.
- No asignar dueño.

---

## 13. Práctica

1. Define 10 KPIs para Comercial Andina con fórmula, meta y dueño.
2. Calcula ventas, margen, ticket y pedidos por canal.
3. Calcula el descuento promedio ponderado.
4. Calcula un CLV simple con supuestos declarados.
5. Diseña un tablero de 3 páginas.
6. Escribe un párrafo sobre el riesgo de optimizar solo ventas.

---

## 14. Referencias

- Kaplan y Norton. *The Balanced Scorecard*.
- Croll y Yoskovitz. *Lean Analytics*.
- Kaushik, A. *Web Analytics 2.0*.
- Microsoft Learn. *Power BI guidance*. <https://learn.microsoft.com/en-us/power-bi/guidance/>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [02-analisis-clientes-rfm-clv.md](02-analisis-clientes-rfm-clv.md)
