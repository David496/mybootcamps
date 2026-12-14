# JOINs, subconsultas y combinaciones

> Un join mal hecho es la causa número uno de cifras infladas. Antes de unir tablas, entiende la cardinalidad y valida cuántas filas esperas.

---

## 1. Por qué unir tablas

Las tablas normalizadas separan entidades. Para responder preguntas necesitas combinarlas:

- Ventas + clientes → segmento, ciudad.
- Ventas + productos → categoría, costo.
- Ventas + vendedores → zona.
- Ventas + calendario → mes, trimestre.

---

## 2. INNER JOIN

Devuelve solo las filas que coinciden en ambas tablas.

```sql
SELECT
    v.venta_id,
    v.fecha,
    c.nombre AS cliente,
    c.segmento,
    v.venta_neta_pen
FROM ventas v
INNER JOIN clientes c
    ON c.cliente_id = v.cliente_id
WHERE v.fecha >= DATE '2026-01-01';
```

### Validación

```sql
SELECT COUNT(*) FROM ventas;
SELECT COUNT(*) FROM ventas v JOIN clientes c ON c.cliente_id = v.cliente_id;
```

Si el segundo conteo es mayor, hay claves duplicadas en `clientes`.

---

## 3. LEFT JOIN

Devuelve todas las filas de la tabla izquierda y las coincidencias de la derecha. Si no hay coincidencia, las columnas de la derecha son `NULL`.

```sql
SELECT
    c.cliente_id,
    c.nombre,
    COUNT(v.venta_id) AS compras
FROM clientes c
LEFT JOIN ventas v
    ON v.cliente_id = c.cliente_id
GROUP BY c.cliente_id, c.nombre
ORDER BY compras DESC;
```

### Encontrar huérfanos

```sql
SELECT c.cliente_id, c.nombre
FROM clientes c
LEFT JOIN ventas v ON v.cliente_id = c.cliente_id
WHERE v.cliente_id IS NULL;
```

### Cuidado con filtrar la tabla derecha en WHERE

```sql
-- Se comporta como INNER JOIN: elimina los clientes sin ventas
SELECT c.cliente_id, v.venta_id
FROM clientes c
LEFT JOIN ventas v ON v.cliente_id = c.cliente_id
WHERE v.canal = 'Online';
```

Si quieres conservar los clientes sin ventas, mueve la condición al `ON`:

```sql
LEFT JOIN ventas v
    ON v.cliente_id = c.cliente_id
   AND v.canal = 'Online';
```

---

## 4. RIGHT JOIN

Es el espejo de LEFT JOIN. Se usa menos porque se puede reescribir como LEFT invirtiendo el orden.

```sql
SELECT ...
FROM ventas v
RIGHT JOIN clientes c ON c.cliente_id = v.cliente_id;
```

Prefiere `LEFT JOIN` para legibilidad.

---

## 5. FULL OUTER JOIN

Devuelve todas las filas de ambas tablas, con `NULL` donde no hay coincidencia.

```sql
SELECT
    c.cliente_id,
    v.cliente_id AS cliente_venta
FROM clientes c
FULL OUTER JOIN ventas v ON v.cliente_id = c.cliente_id
WHERE c.cliente_id IS NULL OR v.cliente_id IS NULL;
```

MySQL no soporta `FULL OUTER JOIN` directamente; se emula con `UNION` de LEFT y RIGHT.

---

## 6. CROSS JOIN

Producto cartesiano: cada fila de A con cada fila de B.

```sql
SELECT c.cliente_id, p.producto_id
FROM clientes c
CROSS JOIN productos p;
```

Útil para generar combinaciones (por ejemplo, cliente × mes) cuando se necesita una base completa. Cuidado con el tamaño: 1 000 × 1 000 = 1 000 000 filas.

---

## 7. SELF JOIN

Una tabla consigo misma. Ejemplo: empleados y su jefe.

```sql
SELECT
    e.empleado_id,
    e.nombre AS empleado,
    j.nombre AS jefe
FROM empleados e
LEFT JOIN empleados j
    ON j.empleado_id = e.jefe_id;
```

En ventas, puede servir para comparar una fila con otra de la misma tabla (por ejemplo, ventas del mismo cliente en fechas distintas), aunque las funciones de ventana suelen ser mejores.

---

## 8. Cardinalidad y duplicados

Antes de unir, pregúntate:

| Pregunta | Cómo verificarlo |
|---|---|
| ¿La clave es única en la dimensión? | `SELECT clave, COUNT(*) ... HAVING COUNT(*) > 1` |
| ¿Cuántas filas espero? | Conteo antes/después |
| ¿La relación es 1:N o N:M? | Revisar el modelo |
| ¿Puede haber nulos? | `IS NULL` |
| ¿Hay claves con espacios o tipos distintos? | Comparar longitudes/tipos |

### Consulta de duplicados

```sql
SELECT cliente_id, COUNT(*) AS veces
FROM clientes
GROUP BY cliente_id
HAVING COUNT(*) > 1;
```

### Join que multiplica

Si `productos` tuviera dos filas para `PR001`, un join con ventas duplicaría las ventas de ese producto. Detecta con:

```sql
SELECT
    (SELECT COUNT(*) FROM ventas) AS filas_ventas,
    (SELECT COUNT(*) FROM ventas v JOIN productos p ON p.producto_id = v.producto_id) AS filas_join;
```

---

## 9. Subconsultas

### En SELECT

```sql
SELECT
    c.cliente_id,
    c.nombre,
    (SELECT COUNT(*) FROM ventas v WHERE v.cliente_id = c.cliente_id) AS compras
FROM clientes c;
```

Cuidado con el rendimiento en tablas grandes; un `LEFT JOIN` + `GROUP BY` suele ser más eficiente.

### En WHERE

```sql
SELECT *
FROM ventas
WHERE cliente_id IN (
    SELECT cliente_id FROM clientes WHERE segmento = 'Corporativo'
);
```

### Subconsulta escalar

```sql
SELECT *
FROM ventas
WHERE venta_neta_pen > (SELECT AVG(venta_neta_pen) FROM ventas);
```

### Subconsulta correlacionada

Se ejecuta para cada fila de la consulta externa.

```sql
SELECT
    c.cliente_id,
    c.nombre
FROM clientes c
WHERE EXISTS (
    SELECT 1
    FROM ventas v
    WHERE v.cliente_id = c.cliente_id
      AND v.fecha >= DATE '2026-01-01'
);
```

---

## 10. EXISTS y NOT EXISTS

`EXISTS` devuelve verdadero si la subconsulta devuelve al menos una fila. Es eficiente y seguro con `NULL`.

```sql
-- Clientes con al menos una venta
SELECT c.cliente_id, c.nombre
FROM clientes c
WHERE EXISTS (
    SELECT 1 FROM ventas v WHERE v.cliente_id = c.cliente_id
);
```

```sql
-- Clientes sin ventas
SELECT c.cliente_id, c.nombre
FROM clientes c
WHERE NOT EXISTS (
    SELECT 1 FROM ventas v WHERE v.cliente_id = c.cliente_id
);
```

### EXISTS vs IN

- `EXISTS` suele ser mejor con subconsultas correlacionadas y maneja `NULL`.
- `IN` es legible para listas pequeñas.
- `NOT IN` con `NULL` puede devolver vacío; usa `NOT EXISTS`.

---

## 11. UNION y UNION ALL

- `UNION`: combina y elimina duplicados.
- `UNION ALL`: combina y conserva duplicados (más rápido).

```sql
SELECT cliente_id, 'Venta' AS origen FROM ventas
UNION ALL
SELECT cliente_id, 'Campaña' AS origen FROM campanias_marketing;
```

Requisitos:

- Mismo número de columnas.
- Tipos compatibles.
- Orden consistente.

### Ejemplo: comparar dos periodos

```sql
SELECT '2025' AS anio, SUM(venta_neta_pen) AS venta
FROM ventas WHERE fecha >= DATE '2025-01-01' AND fecha < DATE '2026-01-01'
UNION ALL
SELECT '2026', SUM(venta_neta_pen)
FROM ventas WHERE fecha >= DATE '2026-01-01' AND fecha < DATE '2027-01-01';
```

---

## 12. Ejemplo integrador

Ventas por categoría y segmento, con margen, solo 2026.

```sql
SELECT
    p.categoria,
    c.segmento,
    COUNT(*) AS lineas,
    COUNT(DISTINCT v.venta_id) AS transacciones,
    SUM(v.venta_neta_pen) AS venta,
    SUM(v.margen_bruto_pen) AS margen,
    SUM(v.margen_bruto_pen) / NULLIF(SUM(v.venta_neta_pen), 0) AS margen_pct
FROM ventas v
JOIN productos p ON p.producto_id = v.producto_id
JOIN clientes c ON c.cliente_id = v.cliente_id
WHERE v.fecha >= DATE '2026-01-01'
  AND v.fecha <  DATE '2027-01-01'
GROUP BY p.categoria, c.segmento
ORDER BY venta DESC;
```

### Validación

1. Cuenta filas de ventas 2026.
2. Cuenta filas del join.
3. Si difieren, revisa duplicados en productos o clientes.
4. Compara la suma total contra la tabla original.

---

## 13. Buenas prácticas

- Conoce la cardinalidad antes de unir.
- Usa alias.
- Une por claves, no por nombres.
- Valida conteos.
- Prefiere `LEFT JOIN` para conservar la tabla base.
- Mueve filtros al `ON` si no quieres perder filas.
- Usa `NOT EXISTS` en lugar de `NOT IN` con nulos.
- Evita `CROSS JOIN` accidentales.
- Documenta el grano del resultado.

## 14. Errores frecuentes

- Join por una columna con duplicados.
- Filtrar la tabla derecha en `WHERE` y convertir un LEFT en INNER.
- Usar `SELECT *` con columnas duplicadas.
- `NOT IN` con NULL.
- `UNION` en vez de `UNION ALL` sin necesidad.
- Subconsultas correlacionadas en tablas enormes.
- Olvidar que un join puede cambiar el grano.

## 15. Práctica

1. Une ventas con clientes y calcula ventas por segmento.
2. Une ventas con productos y calcula margen por categoría.
3. Encuentra clientes sin ventas.
4. Encuentra productos sin ventas.
5. Compara ventas 2025 vs 2026 con `UNION ALL`.
6. Escribe una consulta con `EXISTS`.
7. Detecta un join que duplica filas.

## 16. Referencias

- PostgreSQL. *Joins*. <https://www.postgresql.org/docs/current/queries-table-expressions.html>
- PostgreSQL. *Subqueries*. <https://www.postgresql.org/docs/current/functions-subquery.html>
- Microsoft Learn. *Joins*. <https://learn.microsoft.com/en-us/sql/t-sql/queries/from-transact-sql>
- MySQL. *JOIN*. <https://dev.mysql.com/doc/refman/8.0/en/join.html>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [04-cte-ventanas.md](04-cte-ventanas.md)
