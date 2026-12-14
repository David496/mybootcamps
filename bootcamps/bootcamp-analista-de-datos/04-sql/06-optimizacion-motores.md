# Optimización, transacciones y motores SQL

> Una consulta correcta pero lenta puede tumbar un dashboard o bloquear un sistema. Optimizar no es "agregar índices a todo": es entender el plan, el volumen y el patrón de uso.

---

## 1. Cómo lee el motor una consulta

```mermaid
flowchart LR
    A[SQL] --> B[Parser]
    B --> C[Rewrite]
    C --> D[Optimizador]
    D --> E[Plan]
    E --> F[Ejecutor]
    F --> G[Resultado]
```

El optimizador estima costos usando estadísticas de tablas e índices. Si las estadísticas están desactualizadas, el plan puede ser malo.

---

## 2. Índices

### Qué son

Estructuras (normalmente B-tree) que permiten localizar filas sin recorrer toda la tabla.

```sql
CREATE INDEX idx_ventas_fecha ON ventas(fecha);
CREATE INDEX idx_ventas_cliente ON ventas(cliente_id);
```

### Cuándo ayudan

- `WHERE` selectivo.
- `JOIN` por claves.
- `ORDER BY` que coincide con el índice.
- Búsquedas por rango.

### Cuándo no

- Tablas pequeñas.
- Columnas con baja selectividad (`activo`).
- Consultas que leen casi toda la tabla.
- Tablas con muchas escrituras (el índice se actualiza).

### Índices compuestos

```sql
CREATE INDEX idx_ventas_canal_fecha ON ventas(canal, fecha);
```

El orden importa:

- `(canal, fecha)` ayuda a filtrar por canal y luego fecha.
- También ayuda a filtrar solo por canal.
- No ayuda a filtrar solo por fecha (en general).

### Índices parciales (PostgreSQL)

```sql
CREATE INDEX idx_ventas_2026 ON ventas(fecha)
WHERE fecha >= DATE '2026-01-01';
```

Útil para subconjuntos estables.

### Índices y NULL

Los índices B-tree incluyen NULL en PostgreSQL; en otros motores el comportamiento varía. No asumas.

---

## 3. EXPLAIN

### PostgreSQL

```sql
EXPLAIN
SELECT * FROM ventas WHERE cliente_id = 'C001';

EXPLAIN ANALYZE
SELECT * FROM ventas WHERE cliente_id = 'C001';
```

`EXPLAIN` muestra el plan estimado; `ANALYZE` lo ejecuta y muestra tiempos reales.

### Qué mirar

- `Seq Scan` vs `Index Scan`.
- `Nested Loop`, `Hash Join`, `Merge Join`.
- Filas estimadas vs reales.
- Costo.
- Uso de memoria/temp.
- Filtros aplicados.

### SQL Server

```sql
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SELECT * FROM ventas WHERE cliente_id = 'C001';
```

También puedes usar el plan de ejecución gráfico en SSMS.

### MySQL

```sql
EXPLAIN SELECT * FROM ventas WHERE cliente_id = 'C001';
EXPLAIN ANALYZE SELECT ...; -- MySQL 8.0.18+
```

---

## 4. Técnicas de optimización

### 4.1 Selecciona solo lo necesario

```sql
-- Mal
SELECT * FROM ventas;

-- Bien
SELECT venta_id, fecha, venta_neta_pen FROM ventas;
```

### 4.2 Filtra temprano

```sql
WITH base AS (
    SELECT venta_id, fecha, cliente_id, venta_neta_pen
    FROM ventas
    WHERE fecha >= DATE '2026-01-01'
)
SELECT ...
FROM base ...
```

### 4.3 Evita funciones en columnas indexadas

```sql
-- Mal: puede impedir el uso del índice
WHERE EXTRACT(YEAR FROM fecha) = 2026;

-- Bien
WHERE fecha >= DATE '2026-01-01' AND fecha < DATE '2027-01-01';
```

### 4.4 Evita `SELECT DISTINCT` para ocultar duplicados

Primero entiende por qué hay duplicados. `DISTINCT` puede ser costoso y ocultar un error de join.

### 4.5 Agrega antes de unir

Si necesitas totales por cliente, agrega ventas y luego une con clientes. Unir primero y agregar después puede multiplicar filas.

### 4.6 Usa `EXISTS` en lugar de `IN` con subconsultas grandes

```sql
SELECT c.*
FROM clientes c
WHERE EXISTS (
    SELECT 1 FROM ventas v WHERE v.cliente_id = c.cliente_id
);
```

### 4.7 Evita `OR` que rompe índices

```sql
-- Puede ser menos eficiente
WHERE canal = 'Online' OR canal = 'Corporativo';

-- Mejor
WHERE canal IN ('Online', 'Corporativo');
```

### 4.8 Paginación eficiente

`LIMIT/OFFSET` con offsets grandes puede ser lento. Para paginación profunda, usa claves (keyset pagination):

```sql
SELECT *
FROM ventas
WHERE fecha < :ultima_fecha
ORDER BY fecha DESC
LIMIT 20;
```

### 4.9 Estadísticas

En PostgreSQL:

```sql
ANALYZE ventas;
```

Estadísticas actualizadas ayudan al optimizador.

### 4.10 Particionamiento

Para tablas enormes, dividir por fecha o rango puede reducir lecturas.

```sql
-- Ejemplo conceptual PostgreSQL declarativo
CREATE TABLE ventas_2026 PARTITION OF ventas
FOR VALUES FROM ('2026-01-01') TO ('2027-01-01');
```

No particiones sin necesidad: agrega complejidad.

---

## 5. Transacciones y bloqueos

### Transacción

```sql
BEGIN;
UPDATE inventario SET cantidad = cantidad - 1 WHERE producto_id = 'PR001';
INSERT INTO movimientos (...) VALUES (...);
COMMIT;
```

Si falla:

```sql
ROLLBACK;
```

### Bloqueos

- **Exclusivo:** impide lectura/escritura.
- **Compartido:** permite lectura, bloquea escritura.
- **Deadlock:** dos transacciones esperan recursos de la otra; el motor aborta una.

### Buenas prácticas

- Transacciones cortas.
- Mismo orden de acceso a tablas.
- Evita transacciones interactivas largas.
- No dejes transacciones abiertas.
- Monitorea bloqueos.

### Concurrencia

Los niveles de aislamiento afectan lo que una transacción ve. Para analítica, una réplica o snapshot puede evitar bloqueos.

---

## 6. Seguridad

- Principio de mínimo privilegio.
- Roles separados para lectura y escritura.
- No uses el usuario `postgres`/`sa` para aplicaciones.
- No guardes credenciales en el código.
- Usa variables de entorno o secret managers.
- Audita accesos.
- Cifra conexiones.
- Enmascara datos sensibles en entornos de prueba.
- RLS en Power BI no reemplaza la seguridad de la base.

```sql
CREATE ROLE analista_lectura;
GRANT CONNECT ON DATABASE bootcamp_datos TO analista_lectura;
GRANT USAGE ON SCHEMA public TO analista_lectura;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO analista_lectura;
```

---

## 7. SQL dinámico

Construir SQL con cadenas puede ser útil para automatización, pero es riesgoso.

```sql
-- PostgreSQL, ejemplo conceptual
DO $$
DECLARE
    tabla TEXT := 'ventas';
BEGIN
    EXECUTE format('SELECT COUNT(*) FROM %I', tabla);
END $$;
```

Riesgos:

- Inyección SQL si se concatenan valores de usuario.
- Errores de sintaxis difíciles de detectar.
- Falta de validación.

Buenas prácticas:

- Usa parámetros.
- Valida identificadores contra una lista blanca.
- Evita SQL dinámico si una consulta estática sirve.
- Documenta.

---

## 8. Procedimientos y funciones

### PostgreSQL

```sql
CREATE OR REPLACE FUNCTION total_ventas(p_anio INT)
RETURNS NUMERIC
LANGUAGE SQL
AS $$
    SELECT COALESCE(SUM(venta_neta_pen), 0)
    FROM ventas
    WHERE EXTRACT(YEAR FROM fecha) = p_anio;
$$;
```

```sql
SELECT total_ventas(2026);
```

### SQL Server

```sql
CREATE PROCEDURE usp_TotalVentas
    @Anio INT
AS
BEGIN
    SELECT SUM(venta_neta_pen) AS total
    FROM ventas
    WHERE YEAR(fecha) = @Anio;
END;
```

### MySQL

```sql
DELIMITER //
CREATE PROCEDURE total_ventas(IN p_anio INT)
BEGIN
    SELECT SUM(venta_neta_pen) AS total
    FROM ventas
    WHERE YEAR(fecha) = p_anio;
END //
DELIMITER ;
```

**Para analistas:** entiende qué hacen y cuándo usarlos; no conviertas toda la lógica en procedimientos.

---

## 9. Diferencias entre motores

### PostgreSQL

- Estándar y extensible.
- `DATE_TRUNC`, `FILTER`, `ILIKE`, arrays, JSONB.
- `EXPLAIN (ANALYZE, BUFFERS)`.
- MVCC robusto.
- Ideal para aprender SQL y para analítica.

### SQL Server

- Muy usado en empresas peruanas.
- `TOP`, `GETDATE`, `ISNULL`, `DATETRUNC`, `FORMAT`.
- SSMS, Azure Data Studio.
- Integración con Power BI y Microsoft Fabric.
- `IDENTITY`, `NVARCHAR`.

### MySQL

- Popular en aplicaciones web.
- `LIMIT`, `IFNULL`, `DATE_FORMAT`, backticks.
- Motores InnoDB/MyISAM.
- Menos funciones analíticas que PostgreSQL en versiones antiguas; MySQL 8+ tiene window functions y CTE.

### Oracle

- Muy usado en banca y grandes empresas.
- `ROWNUM`, `NVL`, `TO_DATE`, `FETCH FIRST`.
- PL/SQL.

**Consejo:** escribe SQL estándar; aísla diferencias en una capa de transformación.

---

## 10. Checklist de optimización

- [ ] ¿La consulta devuelve el grano correcto?
- [ ] ¿Estoy filtrando por fecha/partición?
- [ ] ¿Selecciono solo columnas necesarias?
- [ ] ¿Hay joins que multiplican filas?
- [ ] ¿Los índices existen y se usan?
- [ ] ¿Las estadísticas están actualizadas?
- [ ] ¿El plan muestra seq scans evitables?
- [ ] ¿Puedo agregar antes de unir?
- [ ] ¿Puedo usar una tabla materializada?
- [ ] ¿El resultado se puede cachear?
- [ ] ¿La consulta bloquea producción?

## 11. Errores frecuentes

- Crear un índice para cada columna.
- Ignorar el plan.
- Filtrar con funciones sobre columnas indexadas.
- Usar `SELECT *`.
- Hacer joins antes de agregar.
- Dejar transacciones abiertas.
- Usar `OFFSET` enorme.
- No actualizar estadísticas.
- Probar en un dataset pequeño y desplegar en uno enorme.

## 12. Práctica

1. Ejecuta `EXPLAIN ANALYZE` de una consulta de ventas por mes.
2. Agrega un índice en `fecha` y compara.
3. Reescribe una consulta que usa `EXTRACT` en el `WHERE`.
4. Crea una vista mensual.
5. Mide el tamaño de una tabla y sus índices.
6. Simula una transacción con `BEGIN/ROLLBACK`.
7. Escribe una función simple.

## 13. Referencias

- PostgreSQL. *Performance tips*. <https://www.postgresql.org/docs/current/performance-tips.html>
- PostgreSQL. *EXPLAIN*. <https://www.postgresql.org/docs/current/sql-explain.html>
- Use The Index, Luke. <https://use-the-index-luke.com/>
- Microsoft Learn. *Query processing architecture guide*. <https://learn.microsoft.com/en-us/sql/relational-databases/query-processing-architecture-guide>
- MySQL. *Optimization*. <https://dev.mysql.com/doc/refman/8.0/en/optimization.html>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Relacionado:** [12-data-warehouse](../12-data-warehouse/README.md)
