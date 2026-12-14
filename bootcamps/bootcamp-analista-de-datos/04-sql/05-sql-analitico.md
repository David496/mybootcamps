# SQL aplicado al análisis de negocio

> Consultas completas para responder preguntas reales con el dataset del bootcamp. No son fragmentos: puedes ejecutarlas en PostgreSQL después de cargar las tablas.

---

## 1. Preparación

Asegúrate de tener las tablas:

- `clientes`, `productos`, `vendedores`, `ventas`.
- `inventario_movimientos`, `proveedores`.
- `presupuesto`, `gastos`, `campanias_marketing`.

Si usas PostgreSQL, ejecuta `00-setup.sql` o carga los CSV con `\copy`. Verifica:

```sql
SELECT 'clientes' AS tabla, COUNT(*) FROM clientes
UNION ALL SELECT 'productos', COUNT(*) FROM productos
UNION ALL SELECT 'ventas', COUNT(*) FROM ventas
UNION ALL SELECT 'inventario', COUNT(*) FROM inventario_movimientos;
```

---

## 2. Análisis de ventas

### 2.1 Ventas por mes

```sql
SELECT
    DATE_TRUNC('month', fecha) AS mes,
    COUNT(DISTINCT venta_id) AS transacciones,
    SUM(cantidad) AS unidades,
    SUM(venta_neta_pen) AS venta_neta,
    SUM(margen_bruto_pen) AS margen_bruto,
    SUM(margen_bruto_pen) / NULLIF(SUM(venta_neta_pen), 0) AS margen_pct
FROM ventas
GROUP BY 1
ORDER BY 1;
```

### 2.2 Variación mensual

```sql
WITH mensual AS (
    SELECT DATE_TRUNC('month', fecha) AS mes, SUM(venta_neta_pen) AS venta
    FROM ventas
    GROUP BY 1
)
SELECT
    mes,
    venta,
    LAG(venta) OVER (ORDER BY mes) AS venta_anterior,
    venta - LAG(venta) OVER (ORDER BY mes) AS variacion_abs,
    (venta - LAG(venta) OVER (ORDER BY mes))
        / NULLIF(LAG(venta) OVER (ORDER BY mes), 0) AS variacion_pct
FROM mensual
ORDER BY mes;
```

### 2.3 Crecimiento interanual

```sql
WITH mensual AS (
    SELECT
        EXTRACT(YEAR FROM fecha)::INT AS anio,
        EXTRACT(MONTH FROM fecha)::INT AS mes,
        SUM(venta_neta_pen) AS venta
    FROM ventas
    GROUP BY 1, 2
)
SELECT
    anio,
    mes,
    venta,
    LAG(venta, 12) OVER (ORDER BY anio, mes) AS venta_anio_anterior,
    (venta - LAG(venta, 12) OVER (ORDER BY anio, mes))
        / NULLIF(LAG(venta, 12) OVER (ORDER BY anio, mes), 0) AS yoy_pct
FROM mensual
ORDER BY anio, mes;
```

### 2.4 Acumulado anual (YTD)

```sql
WITH mensual AS (
    SELECT
        EXTRACT(YEAR FROM fecha)::INT AS anio,
        DATE_TRUNC('month', fecha) AS mes,
        SUM(venta_neta_pen) AS venta
    FROM ventas
    GROUP BY 1, 2
)
SELECT
    anio,
    mes,
    venta,
    SUM(venta) OVER (PARTITION BY anio ORDER BY mes) AS ytd
FROM mensual
ORDER BY anio, mes;
```

### 2.5 Top 10 clientes por venta

```sql
SELECT
    c.cliente_id,
    c.nombre,
    c.segmento,
    SUM(v.venta_neta_pen) AS venta,
    SUM(v.margen_bruto_pen) AS margen,
    COUNT(DISTINCT v.venta_id) AS transacciones
FROM ventas v
JOIN clientes c ON c.cliente_id = v.cliente_id
GROUP BY c.cliente_id, c.nombre, c.segmento
ORDER BY venta DESC
LIMIT 10;
```

### 2.6 Participación por canal

```sql
SELECT
    canal,
    SUM(venta_neta_pen) AS venta,
    SUM(venta_neta_pen) / SUM(SUM(venta_neta_pen)) OVER () AS participacion
FROM ventas
GROUP BY canal
ORDER BY venta DESC;
```

---

## 3. Análisis de productos y rentabilidad

### 3.1 Margen por categoría

```sql
SELECT
    p.categoria,
    SUM(v.venta_neta_pen) AS venta,
    SUM(v.margen_bruto_pen) AS margen,
    SUM(v.margen_bruto_pen) / NULLIF(SUM(v.venta_neta_pen), 0) AS margen_pct,
    SUM(v.cantidad) AS unidades
FROM ventas v
JOIN productos p ON p.producto_id = v.producto_id
GROUP BY p.categoria
ORDER BY margen DESC;
```

### 3.2 Productos con margen negativo

```sql
SELECT
    p.producto_id,
    p.nombre,
    p.categoria,
    SUM(v.venta_neta_pen) AS venta,
    SUM(v.margen_bruto_pen) AS margen,
    SUM(v.margen_bruto_pen) / NULLIF(SUM(v.venta_neta_pen), 0) AS margen_pct
FROM ventas v
JOIN productos p ON p.producto_id = v.producto_id
GROUP BY p.producto_id, p.nombre, p.categoria
HAVING SUM(v.margen_bruto_pen) < 0
ORDER BY margen ASC;
```

### 3.3 Top 5 productos por categoría

```sql
WITH ranking AS (
    SELECT
        p.categoria,
        p.nombre,
        SUM(v.venta_neta_pen) AS venta,
        ROW_NUMBER() OVER (PARTITION BY p.categoria ORDER BY SUM(v.venta_neta_pen) DESC) AS rn
    FROM ventas v
    JOIN productos p ON p.producto_id = v.producto_id
    GROUP BY p.categoria, p.nombre
)
SELECT categoria, nombre, venta
FROM ranking
WHERE rn <= 5
ORDER BY categoria, venta DESC;
```

### 3.4 Descuento promedio por categoría

```sql
SELECT
    p.categoria,
    ROUND(AVG(v.descuento_pct) * 100, 2) AS descuento_promedio_pct,
    ROUND(SUM(v.venta_neta_pen), 2) AS venta
FROM ventas v
JOIN productos p ON p.producto_id = v.producto_id
GROUP BY p.categoria
ORDER BY descuento_promedio_pct DESC;
```

---

## 4. Análisis de clientes

### 4.1 RFM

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
SELECT
    cliente_id,
    r, f, m,
    r + f + m AS score,
    CASE
        WHEN r >= 4 AND f >= 4 AND m >= 4 THEN 'Campeón'
        WHEN r >= 3 AND f >= 3 THEN 'Leal'
        WHEN r <= 2 AND f >= 3 THEN 'En riesgo'
        WHEN r <= 2 AND f <= 2 THEN 'Perdido'
        ELSE 'Ocasional'
    END AS segmento_rfm
FROM rfm
ORDER BY score DESC;
```

### 4.2 Retención por cohorte

```sql
WITH primera AS (
    SELECT
        cliente_id,
        DATE_TRUNC('month', MIN(fecha)) AS cohorte
    FROM ventas
    GROUP BY cliente_id
),
actividad AS (
    SELECT DISTINCT
        v.cliente_id,
        p.cohorte,
        DATE_TRUNC('month', v.fecha) AS mes
    FROM ventas v
    JOIN primera p ON p.cliente_id = v.cliente_id
)
SELECT
    cohorte,
    mes,
    COUNT(DISTINCT cliente_id) AS clientes_activos
FROM actividad
GROUP BY cohorte, mes
ORDER BY cohorte, mes;
```

Para una tabla de retención porcentual, divide entre el tamaño inicial de la cohorte:

```sql
WITH primera AS (
    SELECT cliente_id, DATE_TRUNC('month', MIN(fecha)) AS cohorte
    FROM ventas GROUP BY cliente_id
),
actividad AS (
    SELECT DISTINCT v.cliente_id, p.cohorte, DATE_TRUNC('month', v.fecha) AS mes
    FROM ventas v JOIN primera p ON p.cliente_id = v.cliente_id
),
tamano AS (
    SELECT cohorte, COUNT(*) AS clientes_iniciales
    FROM primera GROUP BY cohorte
)
SELECT
    a.cohorte,
    a.mes,
    COUNT(DISTINCT a.cliente_id) AS activos,
    t.clientes_iniciales,
    COUNT(DISTINCT a.cliente_id)::NUMERIC / t.clientes_iniciales AS retencion
FROM actividad a
JOIN tamano t ON t.cohorte = a.cohorte
GROUP BY a.cohorte, a.mes, t.clientes_iniciales
ORDER BY a.cohorte, a.mes;
```

### 4.3 Churn a 90 días (definición)

```sql
WITH corte AS (
    SELECT DATE '2026-12-01' AS fecha_corte
),
ultima AS (
    SELECT cliente_id, MAX(fecha) AS ultima_compra
    FROM ventas
    GROUP BY cliente_id
)
SELECT
    COUNT(*) FILTER (WHERE ultima_compra < fecha_corte - INTERVAL '90 days') AS clientes_churn,
    COUNT(*) AS clientes_totales,
    COUNT(*) FILTER (WHERE ultima_compra < fecha_corte - INTERVAL '90 days')::NUMERIC
        / NULLIF(COUNT(*), 0) AS churn_rate
FROM ultima CROSS JOIN corte;
```

**Advertencia:** el churn depende de la ventana y del negocio. Un cliente puede comprar cada 6 meses y no estar perdido. Define y documenta.

### 4.4 Ticket promedio por segmento

```sql
SELECT
    c.segmento,
    COUNT(DISTINCT v.venta_id) AS transacciones,
    SUM(v.venta_neta_pen) AS venta,
    SUM(v.venta_neta_pen) / NULLIF(COUNT(DISTINCT v.venta_id), 0) AS ticket_promedio
FROM ventas v
JOIN clientes c ON c.cliente_id = v.cliente_id
GROUP BY c.segmento
ORDER BY ticket_promedio DESC;
```

---

## 5. Análisis de inventario

### 5.1 Stock por producto (supuesto inicial 0)

```sql
WITH movimientos AS (
    SELECT
        producto_id,
        SUM(CASE WHEN tipo_movimiento = 'Entrada' THEN cantidad ELSE 0 END) AS entradas,
        SUM(CASE WHEN tipo_movimiento = 'Salida' THEN cantidad ELSE 0 END) AS salidas,
        SUM(CASE WHEN tipo_movimiento = 'Ajuste' THEN cantidad ELSE 0 END) AS ajustes
    FROM inventario_movimientos
    GROUP BY producto_id
)
SELECT
    p.producto_id,
    p.nombre,
    m.entradas,
    m.salidas,
    m.ajustes,
    m.entradas - m.salidas + m.ajustes AS stock_estimado
FROM productos p
LEFT JOIN movimientos m ON m.producto_id = p.producto_id
ORDER BY stock_estimado ASC;
```

### 5.2 Productos con stock negativo

```sql
WITH stock AS (
    SELECT
        producto_id,
        SUM(CASE
            WHEN tipo_movimiento = 'Entrada' THEN cantidad
            WHEN tipo_movimiento = 'Salida' THEN -cantidad
            WHEN tipo_movimiento = 'Ajuste' THEN cantidad
        END) AS stock_estimado
    FROM inventario_movimientos
    GROUP BY producto_id
)
SELECT p.producto_id, p.nombre, s.stock_estimado
FROM stock s
JOIN productos p ON p.producto_id = s.producto_id
WHERE s.stock_estimado < 0
ORDER BY s.stock_estimado;
```

### 5.3 Rotación y ABC

```sql
WITH salidas AS (
    SELECT
        producto_id,
        SUM(CASE WHEN tipo_movimiento = 'Salida' THEN cantidad ELSE 0 END) AS unidades_salidas
    FROM inventario_movimientos
    WHERE fecha >= DATE '2026-01-01'
    GROUP BY producto_id
),
valor AS (
    SELECT
        s.producto_id,
        p.nombre,
        s.unidades_salidas,
        s.unidades_salidas * p.costo_unitario_pen AS valor_consumo
    FROM salidas s
    JOIN productos p ON p.producto_id = s.producto_id
),
abc AS (
    SELECT
        *,
        SUM(valor_consumo) OVER (ORDER BY valor_consumo DESC) /
            SUM(valor_consumo) OVER () AS acumulado
    FROM valor
)
SELECT
    producto_id,
    nombre,
    unidades_salidas,
    valor_consumo,
    acumulado,
    CASE
        WHEN acumulado <= 0.80 THEN 'A'
        WHEN acumulado <= 0.95 THEN 'B'
        ELSE 'C'
    END AS clase_abc
FROM abc
ORDER BY valor_consumo DESC;
```

---

## 6. Análisis financiero

### 6.1 Presupuesto vs real

```sql
SELECT
    g.anio,
    g.area,
    SUM(g.monto_pen) AS gasto_real,
    SUM(p.presupuesto_pen) AS presupuesto,
    SUM(g.monto_pen) - SUM(p.presupuesto_pen) AS desviacion,
    (SUM(g.monto_pen) - SUM(p.presupuesto_pen)) /
        NULLIF(SUM(p.presupuesto_pen), 0) AS desviacion_pct
FROM gastos g
JOIN presupuesto p
    ON p.anio = g.anio
   AND p.mes = g.mes
   AND p.area = g.area
   AND p.cuenta = g.cuenta
GROUP BY g.anio, g.area
ORDER BY g.anio, desviacion_pct DESC;
```

### 6.2 Margen bruto vs gastos operativos

```sql
WITH ventas_anio AS (
    SELECT EXTRACT(YEAR FROM fecha)::INT AS anio, SUM(venta_neta_pen) AS venta, SUM(margen_bruto_pen) AS margen_bruto
    FROM ventas GROUP BY 1
),
gastos_anio AS (
    SELECT anio, SUM(monto_pen) AS gastos
    FROM gastos GROUP BY anio
)
SELECT
    v.anio,
    v.venta,
    v.margen_bruto,
    g.gastos,
    v.margen_bruto - g.gastos AS margen_neto_aprox,
    (v.margen_bruto - g.gastos) / NULLIF(v.venta, 0) AS margen_neto_pct_aprox
FROM ventas_anio v
LEFT JOIN gastos_anio g ON g.anio = v.anio
ORDER BY v.anio;
```

**Nota:** no es un estado financiero auditado; es una aproximación gerencial.

---

## 7. Análisis de marketing

```sql
SELECT
    canal,
    COUNT(*) AS campanias,
    SUM(costo_pen) AS costo,
    SUM(leads) AS leads,
    SUM(conversiones) AS conversiones,
    SUM(costo_pen) / NULLIF(SUM(conversiones), 0) AS cac,
    SUM(ingresos_atribuidos_pen) / NULLIF(SUM(costo_pen), 0) AS roas
FROM campanias_marketing
GROUP BY canal
ORDER BY roas DESC;
```

Funnel:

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
GROUP BY canal;
```

---

## 8. Tendencias y anomalías

### 8.1 Variación vs media móvil

```sql
WITH diario AS (
    SELECT fecha, SUM(venta_neta_pen) AS venta
    FROM ventas
    GROUP BY fecha
)
SELECT
    fecha,
    venta,
    AVG(venta) OVER (ORDER BY fecha ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS media_7,
    venta - AVG(venta) OVER (ORDER BY fecha ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS desvio
FROM diario
ORDER BY fecha;
```

### 8.2 Outliers por z-score

```sql
WITH base AS (
    SELECT venta_id, venta_neta_pen
    FROM ventas
),
stats AS (
    SELECT AVG(venta_neta_pen) AS media, STDDEV_SAMP(venta_neta_pen) AS desv
    FROM base
)
SELECT
    b.venta_id,
    b.venta_neta_pen,
    (b.venta_neta_pen - s.media) / NULLIF(s.desv, 0) AS z
FROM base b CROSS JOIN stats s
WHERE ABS((b.venta_neta_pen - s.media) / NULLIF(s.desv, 0)) > 3
ORDER BY z DESC;
```

No elimines outliers automáticamente; investiga.

---

## 9. Consultas para reportes

### 9.1 Reporte mensual por canal

```sql
SELECT
    DATE_TRUNC('month', fecha) AS mes,
    canal,
    SUM(venta_neta_pen) AS venta,
    SUM(margen_bruto_pen) AS margen,
    COUNT(DISTINCT venta_id) AS transacciones
FROM ventas
WHERE fecha >= DATE '2026-01-01'
GROUP BY 1, 2
ORDER BY 1, 2;
```

### 9.2 KPIs en una fila

```sql
SELECT
    SUM(venta_neta_pen) AS venta_total,
    SUM(margen_bruto_pen) AS margen_total,
    SUM(margen_bruto_pen) / NULLIF(SUM(venta_neta_pen), 0) AS margen_pct,
    COUNT(DISTINCT venta_id) AS transacciones,
    COUNT(DISTINCT cliente_id) AS clientes,
    SUM(venta_neta_pen) / NULLIF(COUNT(DISTINCT venta_id), 0) AS ticket_promedio
FROM ventas
WHERE fecha >= DATE '2026-01-01';
```

---

## 10. Grandes volúmenes

- Filtra por partición/fecha.
- Selecciona solo columnas necesarias.
- Evita `DISTINCT` innecesario.
- Usa `EXISTS` en lugar de `IN` con subconsultas grandes.
- Agrega antes de unir si es posible.
- Revisa el plan con `EXPLAIN`.
- Considera tablas materializadas o agregaciones.
- No traigas millones de filas a Excel.

---

## 11. Errores frecuentes en análisis SQL

- Sumar ventas después de un join que duplica.
- Calcular ticket promedio como `AVG(venta_neta_pen)` por línea, no por transacción.
- Contar clientes con `COUNT(*)`.
- Comparar años con periodos incompletos.
- Usar `CURRENT_DATE` en un análisis histórico.
- Definir churn sin ventana.
- Ignorar devoluciones (no están en el dataset).
- Confundir margen bruto con utilidad neta.

## 12. Referencias

- PostgreSQL. *Aggregate expressions*. <https://www.postgresql.org/docs/current/functions-aggregate.html>
- PostgreSQL. *Window functions*. <https://www.postgresql.org/docs/current/functions-window.html>
- Microsoft Learn. *T-SQL reference*. <https://learn.microsoft.com/en-us/sql/t-sql/language-reference>
- Kimball, R. y Ross, M. *The Data Warehouse Toolkit*.

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [06-optimizacion-motores.md](06-optimizacion-motores.md)
