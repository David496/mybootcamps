# Agregaciones, funciones y manejo de NULL

> Agregar es resumir muchas filas en una. El error más común no es escribir mal `SUM`, sino sumar filas que un join duplicó o promediar promedios.

---

## 1. Agregaciones básicas

```sql
SELECT
    COUNT(*)                    AS filas,
    COUNT(DISTINCT venta_id)    AS transacciones,
    SUM(venta_neta_pen)         AS venta_total,
    AVG(venta_neta_pen)         AS venta_promedio,
    MIN(venta_neta_pen)         AS venta_minima,
    MAX(venta_neta_pen)         AS venta_maxima
FROM ventas;
```

| Función | Qué hace | NULL |
|---|---|---|
| `COUNT(*)` | Cuenta filas | Incluye filas con NULL |
| `COUNT(col)` | Cuenta valores no nulos | Ignora NULL |
| `COUNT(DISTINCT col)` | Cuenta valores distintos no nulos | Ignora NULL |
| `SUM(col)` | Suma | Ignora NULL |
| `AVG(col)` | Promedio aritmético | Ignora NULL |
| `MIN/MAX` | Mínimo/máximo | Ignoran NULL |

### Cuidado con `AVG`

`AVG(col)` divide entre el número de valores no nulos, no entre el total de filas. Si quieres tratar NULL como cero, usa `AVG(COALESCE(col, 0))`, pero solo si cero es una interpretación válida.

---

## 2. GROUP BY

```sql
SELECT
    canal,
    COUNT(*) AS lineas,
    SUM(venta_neta_pen) AS venta
FROM ventas
GROUP BY canal
ORDER BY venta DESC;
```

Regla: toda columna no agregada del `SELECT` debe estar en `GROUP BY` (o ser funcionalmente dependiente de la clave, según el motor).

### Múltiples dimensiones

```sql
SELECT
    canal,
    DATE_TRUNC('month', fecha) AS mes,
    SUM(venta_neta_pen) AS venta
FROM ventas
WHERE fecha >= DATE '2026-01-01'
GROUP BY canal, DATE_TRUNC('month', fecha)
ORDER BY mes, canal;
```

### Agrupar por expresión

En PostgreSQL puedes agrupar por el alias o por la expresión. Para portabilidad, repite la expresión o usa una CTE.

```sql
WITH base AS (
    SELECT
        canal,
        DATE_TRUNC('month', fecha) AS mes,
        venta_neta_pen
    FROM ventas
)
SELECT canal, mes, SUM(venta_neta_pen) AS venta
FROM base
GROUP BY canal, mes;
```

---

## 3. HAVING

`WHERE` filtra filas antes de agrupar. `HAVING` filtra grupos después.

```sql
SELECT
    cliente_id,
    SUM(venta_neta_pen) AS venta
FROM ventas
WHERE fecha >= DATE '2026-01-01'
GROUP BY cliente_id
HAVING SUM(venta_neta_pen) > 50000
ORDER BY venta DESC;
```

### Error clásico

```sql
-- Incorrecto: el alias no se puede usar en WHERE en muchos motores
SELECT cliente_id, SUM(venta_neta_pen) AS venta
FROM ventas
WHERE venta > 50000
GROUP BY cliente_id;
```

Usa `HAVING` o una CTE.

---

## 4. CASE

`CASE` permite crear categorías o cálculos condicionales.

```sql
SELECT
    venta_id,
    venta_neta_pen,
    CASE
        WHEN venta_neta_pen >= 10000 THEN 'Alta'
        WHEN venta_neta_pen >= 3000  THEN 'Media'
        ELSE 'Baja'
    END AS rango_venta
FROM ventas;
```

### Agregar con CASE

```sql
SELECT
    canal,
    SUM(CASE WHEN margen_bruto_pen > 0 THEN venta_neta_pen ELSE 0 END) AS venta_rentable,
    SUM(CASE WHEN margen_bruto_pen <= 0 THEN venta_neta_pen ELSE 0 END) AS venta_no_rentable
FROM ventas
GROUP BY canal;
```

### CASE vs IF

- `CASE` es estándar y portable.
- `IF` es específico de MySQL; `IIF` de SQL Server.
- Usa `CASE` para SQL profesional.

---

## 5. Funciones de texto

| PostgreSQL | SQL Server | MySQL | Uso |
|---|---|---|---|
| `LENGTH` | `LEN` | `CHAR_LENGTH` | Longitud |
| `LOWER`/`UPPER` | `LOWER`/`UPPER` | `LOWER`/`UPPER` | Mayúsculas |
| `TRIM` | `TRIM` | `TRIM` | Espacios |
| `SUBSTRING` | `SUBSTRING` | `SUBSTRING` | Subcadena |
| `REPLACE` | `REPLACE` | `REPLACE` | Reemplazar |
| `POSITION` | `CHARINDEX` | `LOCATE` | Posición |
| `CONCAT`/`||` | `CONCAT`/`+` | `CONCAT` | Unir |
| `SPLIT_PART` | `STRING_SPLIT` | `SUBSTRING_INDEX` | Separar |
| `STRING_AGG` | `STRING_AGG` | `GROUP_CONCAT` | Agregar texto |

```sql
SELECT
    UPPER(TRIM(nombre)) AS nombre_limpio,
    LENGTH(TRIM(nombre)) AS longitud
FROM clientes;
```

---

## 6. Funciones numéricas

```sql
SELECT
    ROUND(venta_neta_pen, 2) AS redondeado,
    CEIL(venta_neta_pen) AS techo,
    FLOOR(venta_neta_pen) AS piso,
    ABS(margen_bruto_pen) AS absoluto,
    POWER(cantidad, 2) AS cuadrado
FROM ventas;
```

- `ROUND` redondea.
- `TRUNC`/`TRUNCATE` corta decimales.
- `CEIL`/`FLOOR` redondean hacia arriba/abajo.
- `MOD` obtiene el resto.

---

## 7. Funciones de fecha

### PostgreSQL

```sql
SELECT
    CURRENT_DATE AS hoy,
    DATE_TRUNC('month', fecha) AS mes,
    EXTRACT(YEAR FROM fecha) AS anio,
    EXTRACT(MONTH FROM fecha) AS mes_num,
    fecha + INTERVAL '30 days' AS fecha_mas_30,
    AGE(CURRENT_DATE, fecha) AS antiguedad;
```

### SQL Server

```sql
SELECT
    CAST(GETDATE() AS DATE) AS hoy,
    DATETRUNC(month, fecha) AS mes,
    YEAR(fecha) AS anio,
    MONTH(fecha) AS mes_num,
    DATEADD(day, 30, fecha) AS fecha_mas_30,
    DATEDIFF(day, fecha, GETDATE()) AS antiguedad;
```

### MySQL

```sql
SELECT
    CURDATE() AS hoy,
    DATE_FORMAT(fecha, '%Y-%m-01') AS mes,
    YEAR(fecha) AS anio,
    MONTH(fecha) AS mes_num,
    DATE_ADD(fecha, INTERVAL 30 DAY) AS fecha_mas_30,
    DATEDIFF(CURDATE(), fecha) AS antiguedad;
```

**Regla:** almacena fechas como `DATE`, no como texto. Si la fuente las trae como texto, conviértelas en la capa de staging.

---

## 8. Conversión de tipos

### PostgreSQL

```sql
SELECT
    CAST('2026-01-15' AS DATE) AS fecha,
    '123'::INTEGER AS numero,
    CAST(venta_neta_pen AS INTEGER) AS entero;
```

### SQL Server

```sql
SELECT
    CAST('2026-01-15' AS DATE) AS fecha,
    TRY_CAST('123' AS INTEGER) AS numero,
    CONVERT(VARCHAR(10), fecha, 23) AS fecha_iso;
```

### MySQL

```sql
SELECT
    CAST('2026-01-15' AS DATE) AS fecha,
    CAST('123' AS SIGNED) AS numero,
    DATE_FORMAT(fecha, '%Y-%m-%d') AS fecha_iso;
```

---

## 9. NULL, COALESCE y NULLIF

### COALESCE

Devuelve el primer valor no nulo.

```sql
SELECT
    cliente_id,
    COALESCE(telefono, 'Sin teléfono') AS contacto
FROM clientes;
```

```sql
SELECT
    COALESCE(NULLIF(segmento, ''), 'Sin segmento') AS segmento
FROM clientes;
```

### NULLIF

Devuelve `NULL` si dos valores son iguales. Útil para evitar división por cero.

```sql
SELECT
    SUM(margen_bruto_pen) / NULLIF(SUM(venta_neta_pen), 0) AS margen_pct
FROM ventas;
```

### Equivalencias

| PostgreSQL | SQL Server | MySQL |
|---|---|---|
| `COALESCE` | `COALESCE`/`ISNULL` | `COALESCE`/`IFNULL` |
| `NULLIF` | `NULLIF` | `NULLIF` |

---

## 10. Ejemplo integrador

Ventas, margen y ticket por canal y mes, solo canales con más de 100 líneas.

```sql
WITH base AS (
    SELECT
        DATE_TRUNC('month', fecha) AS mes,
        canal,
        venta_id,
        venta_neta_pen,
        margen_bruto_pen
    FROM ventas
    WHERE fecha >= DATE '2026-01-01'
)
SELECT
    mes,
    canal,
    COUNT(*) AS lineas,
    COUNT(DISTINCT venta_id) AS transacciones,
    SUM(venta_neta_pen) AS venta,
    SUM(margen_bruto_pen) AS margen,
    SUM(margen_bruto_pen) / NULLIF(SUM(venta_neta_pen), 0) AS margen_pct,
    SUM(venta_neta_pen) / NULLIF(COUNT(DISTINCT venta_id), 0) AS ticket_promedio
FROM base
GROUP BY mes, canal
HAVING COUNT(*) > 100
ORDER BY mes, venta DESC;
```

---

## 11. Errores frecuentes

- Sumar `venta_neta` después de un join que duplicó filas.
- Usar `COUNT(*)` cuando se necesitan valores no nulos.
- `AVG` de promedios.
- `HAVING` sin `GROUP BY`.
- `WHERE` con alias de agregación.
- `NULL` tratado como cero.
- Fechas como texto.
- `ROUND` antes de sumar y perder precisión.
- `CASE` sin `ELSE` y obtener NULL inesperado.

## 12. Práctica

1. Calcula ventas y margen por categoría.
2. Cuenta clientes distintos por canal.
3. Encuentra canales con margen % menor a 20 %.
4. Crea una categoría de ticket (alto/medio/bajo).
5. Calcula la edad de los clientes en días.
6. Usa `NULLIF` para evitar división por cero.
7. Compara `COUNT(*)` vs `COUNT(telefono)`.

## 13. Referencias

- PostgreSQL. *Aggregate functions*. <https://www.postgresql.org/docs/current/functions-aggregate.html>
- PostgreSQL. *Conditional expressions*. <https://www.postgresql.org/docs/current/functions-conditional.html>
- Microsoft Learn. *Aggregate functions*. <https://learn.microsoft.com/en-us/sql/t-sql/functions/aggregate-functions-transact-sql>
- MySQL. *Aggregate functions*. <https://dev.mysql.com/doc/refman/8.0/en/aggregate-functions.html>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [03-joins-subconsultas.md](03-joins-subconsultas.md)
