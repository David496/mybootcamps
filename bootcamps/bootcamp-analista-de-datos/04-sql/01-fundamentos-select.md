# SQL: fundamentos, filtros y orden

> El 90 % de las consultas diarias se construyen con seis cláusulas. Dominarlas bien vale más que memorizar funciones exóticas.

---

## 1. Cómo funciona un motor SQL

Un motor recibe una consulta, la analiza, genera un plan y ejecuta:

```mermaid
flowchart LR
    A[SQL] --> B[Parser]
    B --> C[Optimizador]
    C --> D[Plan de ejecución]
    D --> E[Acceso a datos]
    E --> F[Resultado]
```

El optimizador decide si usar un índice, en qué orden hacer joins y cómo filtrar. Por eso dos consultas que devuelven lo mismo pueden tener rendimientos muy distintos.

### Conectarse

```bash
psql -h localhost -U postgres -d bootcamp_datos
```

En DBeaver/pgAdmin: crea una conexión con host, puerto (5432), base, usuario y contraseña.

---

## 2. SELECT y FROM

```sql
SELECT cliente_id, nombre, segmento
FROM clientes;
```

- `SELECT`: columnas que quieres.
- `FROM`: tabla de origen.
- `;`: termina la sentencia (recomendado).

### Seleccionar todo (solo para explorar)

```sql
SELECT * FROM clientes LIMIT 10;
```

No uses `SELECT *` en producción: trae columnas innecesarias, rompe si cambia el esquema y dificulta la auditoría.

### Alias

```sql
SELECT
    nombre AS nombre_cliente,
    segmento AS tipo_cliente
FROM clientes;
```

---

## 3. WHERE

```sql
SELECT *
FROM ventas
WHERE canal = 'Online';
```

### Operadores de comparación

| Operador | Significado |
|---|---|
| `=` | Igual |
| `<>` o `!=` | Distinto |
| `>` | Mayor |
| `<` | Menor |
| `>=` | Mayor o igual |
| `<=` | Menor o igual |

### Operadores lógicos

```sql
SELECT *
FROM ventas
WHERE canal = 'Online'
  AND venta_neta_pen > 1000;
```

```sql
SELECT *
FROM ventas
WHERE canal = 'Online'
   OR canal = 'Corporativo';
```

`AND` tiene prioridad sobre `OR`. Usa paréntesis:

```sql
WHERE (canal = 'Online' OR canal = 'Corporativo')
  AND fecha >= DATE '2026-01-01'
```

### BETWEEN

```sql
SELECT *
FROM ventas
WHERE fecha BETWEEN DATE '2026-01-01' AND DATE '2026-03-31';
```

`BETWEEN` incluye ambos extremos. Con timestamps, cuidado: `BETWEEN '2026-01-01' AND '2026-01-31'` excluye las horas del 31 después de medianoche. Usa `>=` y `<` para rangos semiabiertos:

```sql
WHERE fecha >= DATE '2026-01-01'
  AND fecha <  DATE '2026-02-01'
```

### IN

```sql
SELECT *
FROM ventas
WHERE canal IN ('Online', 'Corporativo');
```

`NOT IN` con `NULL` es peligroso: si la lista contiene `NULL`, el resultado puede ser vacío. Usa `NOT EXISTS` o excluye nulos.

### LIKE

```sql
SELECT *
FROM productos
WHERE nombre LIKE 'Laptop%';       -- empieza con Laptop
```

```sql
WHERE nombre LIKE '%Pro%';          -- contiene Pro
WHERE nombre LIKE '_aptop%';        -- un carácter + aptop
```

- `%` = cualquier secuencia.
- `_` = un carácter.
- `ILIKE` en PostgreSQL = insensible a mayúsculas.
- En SQL Server/MySQL, `LIKE` suele ser insensible según collation.

### IS NULL

```sql
SELECT *
FROM clientes
WHERE telefono IS NULL;
```

**Nunca** uses `= NULL` ni `<> NULL`; el resultado es desconocido.

---

## 4. ORDER BY

```sql
SELECT nombre, venta_neta_pen
FROM ...
ORDER BY venta_neta_pen DESC;
```

- `ASC`: ascendente (por defecto).
- `DESC`: descendente.
- Varias columnas:

```sql
ORDER BY canal ASC, venta_neta_pen DESC;
```

- `NULLS FIRST` / `NULLS LAST` (PostgreSQL; SQL Server/MySQL tienen comportamientos propios).

### NULL en orden

En PostgreSQL, `NULL` se considera mayor que cualquier valor por defecto en `ASC` (van al final) y menor en `DESC` (van al final también, según configuración). Sé explícito si importa.

---

## 5. DISTINCT

```sql
SELECT DISTINCT canal
FROM ventas;
```

```sql
SELECT DISTINCT cliente_id, canal
FROM ventas;
```

`DISTINCT` aplica a la combinación de columnas, no solo a la primera.

### DISTINCT vs GROUP BY

```sql
SELECT canal, COUNT(*) AS filas
FROM ventas
GROUP BY canal;
```

`DISTINCT` elimina duplicados; `GROUP BY` agrupa para agregar. Para contar clientes únicos:

```sql
SELECT COUNT(DISTINCT cliente_id) AS clientes
FROM ventas;
```

---

## 6. LIMIT y TOP

### PostgreSQL / MySQL

```sql
SELECT *
FROM ventas
ORDER BY venta_neta_pen DESC
LIMIT 10;
```

### SQL Server

```sql
SELECT TOP 10 *
FROM ventas
ORDER BY venta_neta_pen DESC;
```

### Paginación

```sql
SELECT *
FROM ventas
ORDER BY fecha DESC
LIMIT 20 OFFSET 40;
```

Sin `ORDER BY`, `LIMIT` devuelve filas arbitrarias. No lo uses para "los últimos" sin ordenar por fecha.

---

## 7. Operadores y expresiones

### Aritméticos

```sql
SELECT
    cantidad * precio_unitario_pen AS venta_bruta,
    cantidad * precio_unitario_pen * (1 - descuento_pct) AS venta_neta
FROM ventas;
```

### Concatenación

```sql
-- PostgreSQL
SELECT nombre || ' (' || segmento || ')' AS etiqueta FROM clientes;

-- SQL Server
SELECT nombre + ' (' + segmento + ')' AS etiqueta FROM clientes;

-- MySQL
SELECT CONCAT(nombre, ' (', segmento, ')') AS etiqueta FROM clientes;
```

### Redondeo

```sql
SELECT ROUND(venta_neta_pen, 2) FROM ventas;
```

### Fechas

```sql
SELECT *
FROM ventas
WHERE fecha >= DATE '2026-01-01';
```

Usa literales de fecha, no cadenas ambiguas como `'01/02/2026'`.

---

## 8. NULL

`NULL` significa desconocido o ausente. No es cero, no es cadena vacía, no es falso.

### Comportamiento

```sql
SELECT NULL = NULL;        -- NULL (desconocido)
SELECT NULL <> NULL;       -- NULL
SELECT NULL + 5;           -- NULL
SELECT COALESCE(NULL, 0);  -- 0
```

### Filtrar

```sql
WHERE telefono IS NULL
WHERE telefono IS NOT NULL
```

### Agregaciones

`SUM`, `AVG`, `MIN`, `MAX` ignoran `NULL`. `COUNT(*)` cuenta filas; `COUNT(columna)` cuenta no nulos.

```sql
SELECT
    COUNT(*) AS filas,
    COUNT(telefono) AS con_telefono,
    COUNT(*) - COUNT(telefono) AS sin_telefono
FROM clientes;
```

---

## 9. Ejemplo integrador

Pregunta: ventas online de 2026 con margen positivo, ordenadas por venta.

```sql
SELECT
    venta_id,
    fecha,
    cliente_id,
    producto_id,
    venta_neta_pen,
    margen_bruto_pen
FROM ventas
WHERE canal = 'Online'
  AND fecha >= DATE '2026-01-01'
  AND fecha <  DATE '2027-01-01'
  AND margen_bruto_pen > 0
ORDER BY venta_neta_pen DESC
LIMIT 20;
```

### Validación

```sql
-- ¿Cuántas filas cumplen?
SELECT COUNT(*) FROM ventas WHERE canal = 'Online';

-- ¿Hay fechas nulas?
SELECT COUNT(*) FROM ventas WHERE fecha IS NULL;

-- ¿Hay ventas netas negativas?
SELECT COUNT(*) FROM ventas WHERE venta_neta_pen < 0;
```

---

## 10. Buenas prácticas

- Escribe palabras clave en mayúsculas.
- Indenta las cláusulas.
- Usa alias.
- Filtra por fecha.
- Evita `SELECT *`.
- Verifica el grano antes de agregar.
- Usa `IS NULL`.
- Documenta los filtros.

## 11. Errores frecuentes

- `WHERE columna = NULL`.
- `NOT IN` con nulos.
- `LIMIT` sin `ORDER BY`.
- Comparar texto con número.
- Fechas como texto.
- `BETWEEN` con timestamps.
- `DISTINCT` para ocultar duplicados que deberían investigarse.
- Olvidar paréntesis en `AND`/`OR`.

## 12. Práctica

Con `ventas`:

1. Lista las 20 ventas más altas de 2026.
2. Cuenta ventas por canal.
3. Encuentra clientes sin teléfono.
4. Lista productos que contienen "Laptop".
5. Encuentra ventas con descuento entre 10 % y 20 %.
6. Ordena por fecha descendente y muestra 10.
7. Escribe una consulta que devuelva solo ventas con margen negativo.

## 13. Referencias

- PostgreSQL. *SELECT*. <https://www.postgresql.org/docs/current/sql-select.html>
- PostgreSQL. *Comparison operators*. <https://www.postgresql.org/docs/current/functions-comparison.html>
- Microsoft Learn. *SELECT (Transact-SQL)*. <https://learn.microsoft.com/en-us/sql/t-sql/queries/select-transact-sql>
- MySQL. *SELECT*. <https://dev.mysql.com/doc/refman/8.0/en/select.html>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [02-agregaciones-null.md](02-agregaciones-null.md)
