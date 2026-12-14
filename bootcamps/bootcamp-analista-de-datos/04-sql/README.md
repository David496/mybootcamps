# Módulo 04 — SQL desde cero hasta nivel avanzado

> SQL es la habilidad técnica más rentable para un analista. No porque sea difícil, sino porque casi todas las preguntas de negocio viven en una base de datos. Este módulo va de `SELECT` a funciones de ventana, optimización y diferencias entre motores.

---

## 1. Introducción

SQL (Structured Query Language) permite consultar, combinar, agregar y transformar datos en bases relacionales. Es declarativo: describes **qué** quieres, no **cómo** recorrer los datos. El motor decide el plan de ejecución.

En Perú, SQL aparece en la mayoría de las ofertas de Analista de Datos, BI, Operaciones y Finanzas. Un candidato junior debe poder escribir un join, agrupar, filtrar, usar una CTE y explicar un `NULL`. Un candidato semi senior debe dominar ventanas, optimización y modelado.

## 2. Objetivos de aprendizaje

1. Entender cómo funciona un motor SQL y cómo conectarse.
2. Escribir consultas con `SELECT`, `FROM`, `WHERE`, `ORDER BY`, `DISTINCT`, `LIMIT`/`TOP`.
3. Usar operadores, `BETWEEN`, `IN`, `LIKE`, `IS NULL`.
4. Agregar con `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`, `GROUP BY`, `HAVING`.
5. Usar `CASE`, funciones de texto, fecha, número y conversión.
6. Manejar `NULL`, `COALESCE`, `NULLIF`.
7. Combinar tablas con todos los tipos de `JOIN`.
8. Escribir subconsultas, correlacionadas, `EXISTS`, `NOT EXISTS`, `UNION`.
9. Usar CTE, CTE recursivas, tablas temporales y vistas.
10. Dominar funciones de ventana.
11. Resolver análisis de ventas, clientes, productos, inventario, cohortes y KPIs.
12. Optimizar consultas y adaptarse a PostgreSQL, SQL Server y MySQL.

## 3. Importancia profesional

SQL es el denominador común entre herramientas. Power BI, Python, dbt y Excel se conectan a bases de datos. Si entiendes SQL, puedes:

- Validar un dashboard contra la fuente.
- Construir un modelo analítico.
- Automatizar un reporte.
- Investigar una anomalía.
- Trabajar con volúmenes que Excel no soporta.
- Entender el trabajo de un data engineer.

## 4. Conocimientos previos

- Módulo 03: tablas, claves, relaciones, normalización.
- Lógica básica de filtros y agregaciones.
- Nonecesitas memorizar sintaxis: necesitas practicar.

## 5. Entorno de trabajo

### PostgreSQL (recomendado)

1. Instala PostgreSQL y pgAdmin/DBeaver.
2. Crea la base `bootcamp_datos`.
3. Ejecuta `00-setup.sql` (incluido en este módulo) o carga los CSV.
4. Verifica:

```sql
SELECT version();
```

### SQL Server

- SQL Server Developer/Express.
- SSMS o Azure Data Studio.
- Diferencias: `TOP`, `GETDATE()`, `ISNULL`, `DATEPART`, `FORMAT`, `STRING_AGG`.

### MySQL

- MySQL Community Server.
- MySQL Workbench.
- Diferencias: `LIMIT`, `IFNULL`, `DATE_FORMAT`, backticks, `AUTO_INCREMENT`.

### SQLite (solo práctica)

- Sin servidor, ideal para empezar.
- Limitaciones en tipos, fechas y funciones de ventana (según versión).

## 6. Mapa del módulo

| Archivo | Contenido |
|---|---|
| [01-fundamentos-select.md](01-fundamentos-select.md) | SELECT, filtros, orden, operadores, NULL |
| [02-agregaciones-null.md](02-agregaciones-null.md) | Agregaciones, GROUP BY, HAVING, CASE, funciones, NULL |
| [03-joins-subconsultas.md](03-joins-subconsultas.md) | JOINs, subconsultas, EXISTS, UNION |
| [04-cte-ventanas.md](04-cte-ventanas.md) | CTE, recursión, temporales, vistas, window functions |
| [05-sql-analitico.md](05-sql-analitico.md) | Casos completos de negocio y KPIs |
| [06-optimizacion-motores.md](06-optimizacion-motores.md) | Índices, EXPLAIN, optimización, motores |

## 7. Orden de ejecución lógico

SQL se escribe en un orden, pero se evalúa en otro:

```text
FROM → JOIN → WHERE → GROUP BY → HAVING → SELECT → DISTINCT → ORDER BY → LIMIT
```

Esto explica por qué:

- No puedes usar un alias de `SELECT` en `WHERE` (en la mayoría de motores).
- `HAVING` filtra después de agrupar.
- `ORDER BY` puede usar alias.
- `LIMIT` se aplica al final.

---

## 8. Caso empresarial

**Comercial Andina S.A.C.** vende tecnología, mobiliario, insumos y servicios en cuatro canales. La gerencia pide:

1. Ventas y margen por mes.
2. Top 10 clientes por venta.
3. Productos con margen negativo.
4. Crecimiento mensual e interanual.
5. Retención por cohorte.
6. Canales con peor margen.
7. Consultas optimizadas para un dashboard.

Todas se resuelven con las tablas de `datasets/raw/`. El esquema de referencia:

```text
clientes(cliente_id, nombre, segmento, ciudad, departamento, fecha_alta, ...)
productos(producto_id, nombre, categoria, subcategoria, precio_lista_pen, costo_unitario_pen, ...)
vendedores(vendedor_id, nombre, zona, ...)
ventas(venta_id, linea, fecha, cliente_id, producto_id, vendedor_id, canal, cantidad, precio_unitario_pen, descuento_pct, costo_unitario_pen, venta_neta_pen, costo_total_pen, margen_bruto_pen)
inventario_movimientos(movimiento_id, fecha, producto_id, almacen, tipo_movimiento, cantidad, ...)
presupuesto(anio, mes, area, cuenta, presupuesto_pen)
gastos(gasto_id, fecha, anio, mes, area, cuenta, ...)
campanias_marketing(campania_id, ...)
```

## 9. Dialectos: lo que cambia

| Necesidad | PostgreSQL | SQL Server | MySQL |
|---|---|---|---|
| Limitar filas | `LIMIT 10` | `TOP 10` / `OFFSET FETCH` | `LIMIT 10` |
| Fecha actual | `CURRENT_DATE` | `CAST(GETDATE() AS DATE)` | `CURDATE()` |
| Concatenar | `||` | `+` / `CONCAT` | `CONCAT` |
| Nulo alternativo | `COALESCE` | `COALESCE`/`ISNULL` | `COALESCE`/`IFNULL` |
| Texto a fecha | `TO_DATE`/`CAST` | `CONVERT`/`TRY_CONVERT` | `STR_TO_DATE` |
| Fecha truncada | `DATE_TRUNC` | `DATETRUNC`/`FORMAT` | `DATE_FORMAT` |
| Identificadores | `"columna"` | `[columna]` | `` `columna` `` |
| Booleano | `TRUE/FALSE` | `BIT` | `TINYINT(1)` |

Escribe SQL estándar cuando puedas; aísla las diferencias en una capa de transformación.

## 10. Buenas prácticas

- Formatea la consulta: mayúsculas para palabras clave, saltos de línea.
- Usa alias cortos y significativos.
- Selecciona solo las columnas necesarias.
- Filtra temprano.
- Valida duplicados después de cada join.
- Usa `COUNT(DISTINCT ...)` cuando corresponda.
- Documenta supuestos.
- No uses `SELECT *` en producción.
- Prueba con un subconjunto antes de la consulta completa.
- Guarda las consultas en archivos versionados.

## 11. Errores frecuentes

- Duplicar filas por joins muchos a muchos.
- Filtrar `NULL` con `= NULL` en vez de `IS NULL`.
- Usar `COUNT(*)` cuando se necesitan valores no nulos.
- Sumar después de un join que multiplicó filas.
- Usar `HAVING` para filtrar filas que deberían ir en `WHERE`.
- Olvidar que `NULL` no es cero.
- Comparar fechas como texto.
- Usar `LIMIT` sin `ORDER BY`.
- Ignorar el plan de ejecución.

## 12. Limitaciones

SQL es potente para datos relacionales, pero no es ideal para texto no estructurado, imágenes o grafos complejos. Tampoco reemplaza la lógica de negocio: una consulta correcta puede responder la pregunta equivocada.

## 13. Documentación

Cada consulta debe incluir:

- Objetivo.
- Autor y fecha.
- Fuente y periodo.
- Grano.
- Filtros.
- Supuestos.
- Resultado esperado.
- Validación.

Usa la [plantilla de documentación de consulta SQL](../plantillas/documentacion-consulta-sql.md).

## 14. Glosario

**SELECT, FROM, WHERE, JOIN, GROUP BY, HAVING, CTE, subconsulta, window function, índice, plan de ejecución, transacción, vista, procedimiento, NULL, COALESCE, dialecto.**

## 15. Referencias

- PostgreSQL. *SQL language*. <https://www.postgresql.org/docs/current/sql.html>
- PostgreSQL. *Window functions*. <https://www.postgresql.org/docs/current/tutorial-window.html>
- Microsoft Learn. *SQL Server T-SQL reference*. <https://learn.microsoft.com/en-us/sql/t-sql/language-reference>
- MySQL. *SQL statements*. <https://dev.mysql.com/doc/refman/8.0/en/sql-statements.html>
- SQLBolt. *Learn SQL*. <https://sqlbolt.com/>
- Use The Index, Luke. <https://use-the-index-luke.com/>

**Consultado:** 2026-12-12.

---

**Siguiente:** [01-fundamentos-select.md](01-fundamentos-select.md) · **Volver:** [README](../README.md)
