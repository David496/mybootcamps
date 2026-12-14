# CTE, tablas temporales y funciones de ventana

> Las funciones de ventana son el salto de nivel en SQL: permiten ranking, comparaciones con la fila anterior, acumulados y deduplicación sin perder el detalle. Antes de usarlas, domina `GROUP BY`.

---

## 1. CTE (Common Table Expressions)

Una CTE es una consulta nombrada que existe durante la ejecución.

```sql
WITH ventas_2026 AS (
    SELECT *
    FROM ventas
    WHERE fecha >= DATE '2026-01-01'
      AND fecha <  DATE '2027-01-01'
)
SELECT canal, SUM(venta_neta_pen) AS venta
FROM ventas_2026
GROUP BY canal;
```

Ventajas:

- Divide problemas complejos.
- Mejora legibilidad.
- Permite reutilizar una lógica en la misma consulta.
- Facilita depuración.

### Varias CTE

```sql
WITH base AS (
    SELECT * FROM ventas WHERE fecha >= DATE '2026-01-01'
),
por_canal AS (
    SELECT canal, SUM(venta_neta_pen) AS venta
    FROM base
    GROUP BY canal
)
SELECT *
FROM por_canal
ORDER BY venta DESC;
```

### CTE vs subconsulta

Una CTE se lee de arriba abajo y puede nombrarse. Una subconsulta anidada se vuelve ilegible con 3+ niveles. Para consultas complejas, usa CTE.

### Materialización

En PostgreSQL, una CTE puede materializarse o inlinearse según la versión y el planificador. No asumas que siempre es más rápida; mide.

---

## 2. CTE recursiva

Se referencia a sí misma. Útil para jerarquías (empleado → jefe), calendarios, series.

```sql
WITH RECURSIVE jerarquia AS (
    -- Caso base: el gerente general (sin jefe)
    SELECT empleado_id, nombre, jefe_id, 1 AS nivel
    FROM empleados
    WHERE jefe_id IS NULL

    UNION ALL

    -- Caso recursivo
    SELECT e.empleado_id, e.nombre, e.jefe_id, j.nivel + 1
    FROM empleados e
    JOIN jerarquia j ON j.empleado_id = e.jefe_id
)
SELECT * FROM jerarquia ORDER BY nivel, nombre;
```

### Serie de fechas

```sql
WITH RECURSIVE fechas AS (
    SELECT DATE '2026-01-01' AS fecha
    UNION ALL
    SELECT fecha + INTERVAL '1 day'
    FROM fechas
    WHERE fecha < DATE '2026-01-31'
)
SELECT * FROM fechas;
```

En SQL Server se usa `WITH` sin `RECURSIVE`; en MySQL 8+ se usa `WITH RECURSIVE`.

**Cuidado:** una recursión sin condición de corte puede consumir recursos. Limita la profundidad.

---

## 3. Tablas temporales y vistas

### Tabla temporal

```sql
CREATE TEMP TABLE ventas_2026 AS
SELECT * FROM ventas
WHERE fecha >= DATE '2026-01-01';

SELECT COUNT(*) FROM ventas_2026;
```

- Vive durante la sesión (PostgreSQL).
- Útil para exploración y pasos intermedios.
- No reemplaza una tabla del warehouse.

### Vista

```sql
CREATE VIEW v_ventas_canal AS
SELECT canal, SUM(venta_neta_pen) AS venta
FROM ventas
GROUP BY canal;
```

Una vista guarda la definición, no los datos. Útil para estandarizar métricas.

### Tabla materializada

```sql
CREATE MATERIALIZED VIEW mv_ventas_canal AS
SELECT canal, SUM(venta_neta_pen) AS venta
FROM ventas
GROUP BY canal;
```

Guarda datos; requiere refresco. Útil para agregaciones costosas.

---

## 4. Funciones de ventana

Una función de ventana calcula sobre un conjunto de filas relacionadas con la fila actual, **sin colapsar** las filas.

```sql
SELECT
    venta_id,
    fecha,
    canal,
    venta_neta_pen,
    SUM(venta_neta_pen) OVER (PARTITION BY canal ORDER BY fecha) AS acumulado_canal
FROM ventas;
```

### Sintaxis

```sql
funcion() OVER (
    PARTITION BY ...
    ORDER BY ...
    ROWS BETWEEN ... AND ...
)
```

- `PARTITION BY`: divide en grupos.
- `ORDER BY`: ordena dentro de la ventana.
- `ROWS/RANGE`: define el marco.

---

## 5. ROW_NUMBER, RANK y DENSE_RANK

```sql
SELECT
    canal,
    venta_id,
    venta_neta_pen,
    ROW_NUMBER() OVER (PARTITION BY canal ORDER BY venta_neta_pen DESC) AS fila,
    RANK()       OVER (PARTITION BY canal ORDER BY venta_neta_pen DESC) AS ranking,
    DENSE_RANK() OVER (PARTITION BY canal ORDER BY venta_neta_pen DESC) AS ranking_denso
FROM ventas;
```

| Función | Empates |
|---|---|
| `ROW_NUMBER` | Asigna números únicos, arbitrarios en empate |
| `RANK` | Empates comparten número; salta el siguiente |
| `DENSE_RANK` | Empates comparten número; no salta |

### Top N por grupo

```sql
WITH ranked AS (
    SELECT
        canal,
        venta_id,
        venta_neta_pen,
        ROW_NUMBER() OVER (PARTITION BY canal ORDER BY venta_neta_pen DESC) AS rn
    FROM ventas
)
SELECT *
FROM ranked
WHERE rn <= 3;
```

### Deduplicar

```sql
WITH duplicados AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY venta_id, linea
            ORDER BY fecha DESC
        ) AS rn
    FROM ventas
)
SELECT *
FROM duplicados
WHERE rn = 1;
```

---

## 6. LAG y LEAD

Comparan la fila actual con la anterior o siguiente.

```sql
SELECT
    mes,
    venta,
    LAG(venta) OVER (ORDER BY mes) AS venta_mes_anterior,
    LEAD(venta) OVER (ORDER BY mes) AS venta_mes_siguiente,
    venta - LAG(venta) OVER (ORDER BY mes) AS variacion
FROM (
    SELECT DATE_TRUNC('month', fecha) AS mes, SUM(venta_neta_pen) AS venta
    FROM ventas
    GROUP BY 1
) t
ORDER BY mes;
```

### Variación porcentual

```sql
WITH mensual AS (
    SELECT DATE_TRUNC('month', fecha) AS mes, SUM(venta_neta_pen) AS venta
    FROM ventas
    GROUP BY 1
)
SELECT
    mes,
    venta,
    LAG(venta) OVER (ORDER BY mes) AS anterior,
    (venta - LAG(venta) OVER (ORDER BY mes))
        / NULLIF(LAG(venta) OVER (ORDER BY mes), 0) AS variacion_pct
FROM mensual
ORDER BY mes;
```

### LAG con offset y default

```sql
LAG(venta, 12) OVER (ORDER BY mes)  -- mismo mes del año anterior si hay 12 meses
LAG(venta, 1, 0) OVER (ORDER BY mes) -- 0 si no hay anterior
```

---

## 7. SUM/AVG OVER

### Acumulado

```sql
SELECT
    fecha,
    venta_neta_pen,
    SUM(venta_neta_pen) OVER (ORDER BY fecha) AS acumulado
FROM ventas;
```

Con partición:

```sql
SUM(venta_neta_pen) OVER (PARTITION BY canal ORDER BY fecha) AS acumulado_canal
```

### Media móvil

```sql
SELECT
    fecha,
    venta_neta_pen,
    AVG(venta_neta_pen) OVER (
        ORDER BY fecha
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS media_movil_7
FROM ventas;
```

### Marco de ventana

| Marco | Significado |
|---|---|
| `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` | Desde el inicio hasta la fila actual |
| `ROWS BETWEEN 6 PRECEDING AND CURRENT ROW` | Últimas 7 filas |
| `ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING` | Anterior, actual y siguiente |
| `ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING` | Todo el grupo |

`RANGE` se basa en valores; `ROWS` en posición física. Para fechas con huecos, `RANGE` puede ser más adecuado.

### Total del grupo sin colapsar

```sql
SELECT
    canal,
    venta_id,
    venta_neta_pen,
    SUM(venta_neta_pen) OVER (PARTITION BY canal) AS total_canal,
    venta_neta_pen / NULLIF(SUM(venta_neta_pen) OVER (PARTITION BY canal), 0) AS participacion
FROM ventas;
```

---

## 8. NTILE y percentiles

```sql
SELECT
    cliente_id,
    SUM(venta_neta_pen) AS venta,
    NTILE(4) OVER (ORDER BY SUM(venta_neta_pen) DESC) AS cuartil
FROM ventas
GROUP BY cliente_id;
```

`NTILE(n)` divide en n grupos de tamaño similar. Útil para segmentar, pero no es lo mismo que `PERCENTILE_CONT` (que calcula un valor).

---

## 9. FIRST_VALUE, LAST_VALUE

```sql
SELECT
    canal,
    fecha,
    venta_neta_pen,
    FIRST_VALUE(venta_neta_pen) OVER (
        PARTITION BY canal ORDER BY fecha
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS primera_venta
FROM ventas;
```

`LAST_VALUE` requiere un marco explícito; por defecto el marco termina en la fila actual y devolvería la misma fila.

---

## 10. Ejemplo integrador: cohortes

```sql
WITH primera_compra AS (
    SELECT
        cliente_id,
        DATE_TRUNC('month', MIN(fecha)) AS cohorte
    FROM ventas
    GROUP BY cliente_id
),
compras AS (
    SELECT
        v.cliente_id,
        pc.cohorte,
        DATE_TRUNC('month', v.fecha) AS mes_compra
    FROM ventas v
    JOIN primera_compra pc ON pc.cliente_id = v.cliente_id
)
SELECT
    cohorte,
    mes_compra,
    COUNT(DISTINCT cliente_id) AS clientes
FROM compras
GROUP BY cohorte, mes_compra
ORDER BY cohorte, mes_compra;
```

Esto es la base de una tabla de retención por cohorte. En el módulo 10 se interpreta.

---

## 11. Buenas prácticas

- Usa CTE para legibilidad.
- Nombra los pasos con claridad.
- Valida el grano antes y después de una ventana.
- Especifica el marco cuando uses acumulados.
- No uses `ROW_NUMBER` para deduplicar sin definir el orden.
- Mide el rendimiento en tablas grandes.
- No anides 10 CTE sin necesidad.

## 12. Errores frecuentes

- `ROW_NUMBER` sin `ORDER BY` determinista.
- `LAST_VALUE` con marco por defecto.
- `PARTITION BY` incorrecto.
- Confundir `RANK` con `ROW_NUMBER`.
- Usar una ventana en `WHERE` directamente (debe ir en una CTE/subconsulta).
- Olvidar que `ORDER BY` dentro de la ventana no ordena el resultado final.
- Recursión sin corte.

## 13. Práctica

1. Ranking de clientes por venta.
2. Top 3 productos por categoría.
3. Variación mensual de ventas.
4. Acumulado anual por canal.
5. Media móvil de 7 días.
6. Deduplicar ventas por `venta_id` y `linea`.
7. Cohortes de primera compra.
8. Serie de fechas con CTE recursiva.

## 14. Referencias

- PostgreSQL. *WITH queries*. <https://www.postgresql.org/docs/current/queries-with.html>
- PostgreSQL. *Window functions*. <https://www.postgresql.org/docs/current/functions-window.html>
- Microsoft Learn. *Window functions*. <https://learn.microsoft.com/en-us/sql/t-sql/queries/select-over-clause-transact-sql>
- MySQL. *Window functions*. <https://dev.mysql.com/doc/refman/8.0/en/window-functions.html>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [05-sql-analitico.md](05-sql-analitico.md)
