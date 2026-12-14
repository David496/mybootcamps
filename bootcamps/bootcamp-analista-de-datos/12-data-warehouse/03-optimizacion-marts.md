# Optimización, validación y mantenimiento de marts

> Un modelo correcto pero lento no se usa. Un modelo rápido pero incorrecto es peor. Optimizar empieza por validar y entender las consultas reales.

---

## 1. Antes de optimizar

1. ¿El modelo es correcto?
2. ¿El grano es el adecuado?
3. ¿Las consultas son las que realmente se usan?
4. ¿Dónde está el cuello de botella?
5. ¿Cuál es la meta de tiempo?

No optimices por intuición. Mide.

---

## 2. Diagnóstico

### PostgreSQL

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT canal, SUM(venta_neta_pen)
FROM fact_ventas
WHERE fecha_key BETWEEN 20260101 AND 20261231
GROUP BY canal;
```

Busca:

- Seq Scan en tablas grandes.
- Joins costosos.
- Filtros que no usan índices.
- Ordenamientos y agregaciones.
- Estimaciones vs filas reales.

### Herramientas

- `EXPLAIN` / `EXPLAIN ANALYZE`.
- `pg_stat_statements`.
- Query profiler del warehouse.
- Power BI Performance Analyzer.
- DAX Studio.

---

## 3. Índices

```sql
CREATE INDEX idx_fact_ventas_fecha ON fact_ventas (fecha_key);
CREATE INDEX idx_fact_ventas_cliente ON fact_ventas (cliente_key);
CREATE INDEX idx_dim_cliente_natural ON dim_cliente (cliente_id);
```

### Criterios

- Indexa columnas usadas en filtros y joins.
- No indexes todo: cada índice cuesta escritura y espacio.
- Considera índices compuestos para consultas frecuentes.
- Revisa el uso real de índices.

---

## 4. Particiones

Para tablas grandes, dividir por fecha reduce el escaneo.

```sql
CREATE TABLE fact_ventas (
    ...
) PARTITION BY RANGE (fecha_key);

CREATE TABLE fact_ventas_2026 PARTITION OF fact_ventas
FOR VALUES FROM (20260101) TO (20270101);
```

### Beneficios

- Poda de particiones.
- Cargas y borrados por periodo.
- Mantenimiento más simple.

### Cuidado

- Demasiadas particiones pequeñas.
- Consultas que no filtran por la clave de partición.
- Complejidad operativa.

---

## 5. Agregados y tablas materializadas

Si una consulta se repite y es costosa:

```sql
CREATE MATERIALIZED VIEW mart_ventas_mensual AS
SELECT
    fecha_key / 100 AS anio_mes,
    canal,
    SUM(venta_neta_pen) AS ventas,
    SUM(margen_bruto_pen) AS margen,
    COUNT(DISTINCT venta_id) AS pedidos
FROM fact_ventas
GROUP BY 1, 2;

CREATE UNIQUE INDEX ON mart_ventas_mensual (anio_mes, canal);
```

```sql
REFRESH MATERIALIZED VIEW CONCURRENTLY mart_ventas_mensual;
```

### Regla

Un agregado debe tener el mismo grano que la pregunta. No crees veinte agregados "por si acaso".

---

## 6. Modelo para BI

- Dimensiones desnormalizadas.
- Pocas relaciones.
- Cardinalidad baja cuando sea posible.
- Evitar columnas calculadas en hechos.
- Ocultar columnas técnicas.
- Nombres claros.
- Jerarquías útiles.

### Medidas vs columnas

En Power BI:

- Medida: se calcula según el contexto.
- Columna calculada: se almacena por fila.

Prefiere medidas para agregaciones. Usa columnas para atributos.

---

## 7. Validación del modelo

### Grano

```sql
SELECT COUNT(*) AS filas,
       COUNT(DISTINCT (venta_id, linea)) AS claves
FROM fact_ventas;
-- Deben coincidir
```

### Integridad

```sql
SELECT COUNT(*) FROM fact_ventas f
LEFT JOIN dim_cliente c ON c.cliente_key = f.cliente_key
WHERE c.cliente_key IS NULL;
-- Debe ser 0
```

### Totales

```sql
SELECT SUM(venta_neta_pen) FROM fact_ventas;
-- Comparar con la fuente
```

### Consistencia entre marts

Si dos marts reportan ventas, deben coincidir en el mismo periodo y filtros. Si no, hay una definición distinta o un error.

---

## 8. Documentación del modelo

| Elemento | Contenido |
|---|---|
| Proceso | Ventas |
| Grano | Línea de venta |
| Clave | `venta_id` + `linea` |
| Medidas | venta neta, costo, margen |
| Dimensiones | fecha, cliente, producto, canal |
| SCD | Cliente tipo 2 |
| Actualización | Mensual |
| Validación | Totales vs staging, unicidad |
| Limitaciones | Sin devoluciones; descuento no incluye cupones |

---

## 9. Mantenimiento

- Revisar tamaño y crecimiento.
- Actualizar estadísticas.
- Reindexar si corresponde.
- Archivar periodos antiguos.
- Revisar consultas lentas.
- Monitorear fallos de carga.
- Validar totales después de cada carga.
- Actualizar documentación.
- Revisar permisos.

```sql
ANALYZE fact_ventas;
VACUUM (ANALYZE) fact_ventas;
```

En warehouses cloud, muchas tareas son automáticas; verifica la documentación.

---

## 10. Seguridad

- Roles por capa.
- Acceso de solo lectura a marts.
- Enmascaramiento de datos personales.
- RLS en BI.
- Auditoría de accesos.
- Retención definida.
- No copiar datos a entornos personales.

---

## 11. Ejemplo: optimizar una consulta de ventas

### Antes

```sql
SELECT c.departamento, SUM(f.venta_neta_pen)
FROM fact_ventas f
JOIN dim_cliente c ON c.cliente_key = f.cliente_key
JOIN dim_fecha d ON d.fecha_key = f.fecha_key
WHERE d.anio = 2026
GROUP BY c.departamento;
```

### Después

- Índice en `dim_fecha(anio)`.
- Índice en `fact_ventas(fecha_key)`.
- Partición por año.
- Filtrar por rango de `fecha_key` en lugar de `anio`.
- Materializar el agregado mensual.

```sql
SELECT c.departamento, SUM(f.venta_neta_pen)
FROM fact_ventas f
JOIN dim_cliente c ON c.cliente_key = f.cliente_key
WHERE f.fecha_key BETWEEN 20260101 AND 20261231
GROUP BY c.departamento;
```

Mide antes y después. No asumas.

---

## 12. Errores frecuentes

- Optimizar sin medir.
- Crear índices para todo.
- Particionar por una columna que no se filtra.
- Materializar agregados sin estrategia de refresco.
- Ignorar la validación.
- Cambiar el modelo sin actualizar documentación.
- Duplicar lógica entre marts.
- No revisar permisos.
- No monitorear crecimiento.
- Confundir rapidez de una consulta con calidad del modelo.

---

## 13. Ejercicio

1. Ejecuta `EXPLAIN ANALYZE` de tres consultas.
2. Identifica el cuello de botella.
3. Agrega un índice y mide.
4. Crea una partición por año.
5. Diseña un agregado mensual y su refresco.
6. Valida grano, integridad y totales.
7. Documenta el modelo en una página.

---

## 14. Referencias

- PostgreSQL. *Performance tips*. <https://www.postgresql.org/docs/current/performance-tips.html>
- PostgreSQL. *Partitioning*. <https://www.postgresql.org/docs/current/ddl-partitioning.html>
- Microsoft Learn. *Power BI performance*. <https://learn.microsoft.com/en-us/power-bi/guidance/>
- Kimball y Ross. *The Data Warehouse Toolkit*.
- dbt. *Materializations*. <https://docs.getdbt.com/docs/build/materializations>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [02-arquitectura-dw-lakehouse.md](02-arquitectura-dw-lakehouse.md) · **Siguiente módulo:** [13-analitica-avanzada](../13-analitica-avanzada/README.md)
