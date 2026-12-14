# Módulo 03 — Fundamentos de bases de datos y modelado relacional

> SQL no se entiende de verdad sin saber qué hay debajo: tablas, claves, relaciones, integridad y la diferencia entre un sistema que registra operaciones y uno que analiza información.

---

## 1. Introducción

Una base de datos es una colección organizada de datos que puede consultarse, actualizarse y protegerse. La mayoría de los sistemas empresariales —ERP, CRM, ventas, inventario, RRHH— se apoyan en bases de datos relacionales.

Este módulo enseña el modelo relacional con ejemplos de ventas, clientes, productos, compras, inventarios, empleados y operaciones. No busca convertirte en administrador de bases de datos, sino darte el criterio para consultar, modelar y detectar problemas.

## 2. Objetivos de aprendizaje

1. Explicar qué es una base de datos y un SGBD.
2. Diferenciar SQL y NoSQL.
3. Identificar tablas, filas, columnas, registros y campos.
4. Definir claves primarias, foráneas y restricciones.
5. Modelar relaciones 1:1, 1:N y N:M.
6. Aplicar integridad referencial.
7. Normalizar hasta tercera forma normal y justificar una desnormalización.
8. Leer y dibujar un diagrama entidad-relación.
9. Entender índices, vistas, procedimientos, transacciones y ACID.
10. Diferenciar bases transaccionales (OLTP) y analíticas (OLAP).

## 3. Importancia profesional

Un analista pasa buena parte del día lidiando con tablas mal modeladas, claves duplicadas, relaciones ambiguas y datos huérfanos. Entender el modelo te permite:

- Escribir joins correctos.
- Detectar duplicados.
- Explicar por qué un total no coincide.
- Diseñar un modelo analítico.
- Hablar con data engineers y desarrolladores.

## 4. Conocimientos previos

- Ninguno específico.
- Manejo básico de Excel.
- Lógica de tablas y filas.

## 5. Mapa del módulo

| Archivo | Contenido |
|---|---|
| [01-modelo-relacional.md](01-modelo-relacional.md) | Tablas, tipos, claves, restricciones, relaciones, integridad |
| [02-normalizacion-diseno.md](02-normalizacion-diseno.md) | 1NF-3NF, desnormalización, ERD, índices, vistas, transacciones |
| [03-oltp-olap.md](03-oltp-olap.md) | Transaccional vs analítico, esquemas, rendimiento |

## 6. Desarrollo conceptual

### 6.1 Base de datos y SGBD

- **Base de datos:** conjunto organizado de datos.
- **SGBD (Sistema Gestor de Bases de Datos):** software que permite crear, consultar, actualizar y administrar bases (PostgreSQL, SQL Server, MySQL, Oracle).
- **SQL:** lenguaje estándar para interactuar con bases relacionales.

### 6.2 SQL vs NoSQL

| Aspecto | SQL / relacional | NoSQL |
|---|---|---|
| Esquema | Fijo, definido | Flexible |
| Consistencia | Fuerte (ACID) | Variable (BASE en algunos) |
| Estructura | Tablas y relaciones | Documentos, clave-valor, grafos, columnas |
| Consultas | SQL | APIs específicas |
| Uso típico | ERP, finanzas, transacciones | Logs, catálogos, tiempo real, contenido |
| Ejemplos | PostgreSQL, MySQL, SQL Server | MongoDB, Redis, Cassandra, Neo4j |

No es una guerra: muchas empresas usan ambos. El analista suele consultar el warehouse relacional y, a veces, datos semiestructurados.

### 6.3 Tablas, filas y columnas

- **Tabla:** conjunto de registros del mismo tipo.
- **Fila/registro:** una instancia.
- **Columna/campo:** atributo con un tipo.
- **Dominio:** conjunto de valores permitidos.
- **Esquema:** definición de tablas, columnas, tipos y restricciones.

### 6.4 Tipos de datos

| Tipo | Uso | Ejemplo |
|---|---|---|
| `INTEGER` | Enteros | cantidad |
| `NUMERIC/DECIMAL` | Dinero, medidas exactas | venta_neta |
| `REAL/DOUBLE` | Medidas aproximadas | temperatura |
| `VARCHAR/TEXT` | Texto | nombre, correo |
| `DATE/TIMESTAMP` | Fechas y horas | fecha_venta |
| `BOOLEAN` | Verdadero/falso | activo |
| `JSON/JSONB` | Semiestructurado (PostgreSQL) | atributos de producto |
| `UUID` | Identificador único | id de pedido |

**Regla:** el dinero no se guarda en `FLOAT` si necesitas exactitud; usa `NUMERIC`.

### 6.5 Claves

- **Primaria (PK):** identifica de forma única una fila; no nula.
- **Foránea (FK):** referencia a la PK de otra tabla; puede ser nula si la relación es opcional.
- **Única (UNIQUE):** evita duplicados en una columna o combinación.
- **Compuesta:** formada por varias columnas.
- **Sustituta:** identificador artificial (por ejemplo, `cliente_sk`).
- **Natural:** dato del negocio (por ejemplo, RUC, DNI, código de producto).

### 6.6 Restricciones

- `NOT NULL`: obligatorio.
- `CHECK`: valida una condición.
- `DEFAULT`: valor por defecto.
- `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`.
- `ON DELETE/UPDATE CASCADE`: propaga cambios; usar con cuidado.

### 6.7 Relaciones

- **1:1:** una fila de A se relaciona con una de B (poco común).
- **1:N:** una fila de A se relaciona con muchas de B (cliente → ventas).
- **N:M:** muchas filas de A con muchas de B; requiere tabla intermedia (ventas ↔ productos mediante líneas de venta).

### 6.8 Integridad referencial

Garantiza que una FK apunte a una PK existente. Evita:

- Ventas con cliente inexistente.
- Productos con proveedor inexistente.
- Movimientos con almacén inexistente.

Si no hay integridad declarada, el analista debe validarla con consultas.

## 7. Funcionamiento interno

Un SGBD:

1. Parsea la consulta.
2. Planifica una estrategia de ejecución.
3. Usa índices y estadísticas.
4. Lee páginas de datos.
5. Devuelve resultados.

El plan de ejecución explica por qué una consulta es lenta. Los índices aceleran lecturas, pero ralentizan escrituras y ocupan espacio.

## 8. Herramientas

- PostgreSQL + pgAdmin/DBeaver.
- MySQL Workbench.
- SQL Server Management Studio (SSMS) / Azure Data Studio.
- dbdiagram.io o draw.io para ERD.
- `datasets/raw/` para practicar.

## 9. Caso empresarial

Comercial Andina tiene:

- `clientes` (PK `cliente_id`).
- `productos` (PK `producto_id`).
- `ventas` (FK `cliente_id`, `producto_id`, `vendedor_id`).
- `vendedores` (PK `vendedor_id`).
- `inventario_movimientos` (FK `producto_id`).

Preguntas:

1. ¿Puede existir una venta sin cliente? No, si la FK es obligatoria.
2. ¿Puede un cliente tener muchas ventas? Sí, 1:N.
3. ¿Puede un producto estar en muchas ventas? Sí, N:M a través de líneas.
4. ¿Qué pasa si se elimina un cliente con ventas? La FK lo impide o se define una acción.
5. ¿Dónde está el precio? En `productos` y en la línea de venta (precio histórico).

## 10. Procedimiento de diseño

1. Identifica entidades (cliente, producto, venta).
2. Define atributos y tipos.
3. Elige claves.
4. Define relaciones y cardinalidad.
5. Normaliza.
6. Agrega restricciones.
7. Dibuja el ERD.
8. Valida con datos reales.
9. Documenta.
10. Revisa rendimiento y evolución.

## 11. Buenas prácticas

- Usa nombres claros y consistentes.
- Una PK por tabla.
- No uses datos personales como PK.
- Declara FKs.
- Documenta el modelo.
- Usa `NUMERIC` para dinero.
- Evita `SELECT *` en producción.
- Versiona los cambios de esquema.
- Prueba con datos sucios.

## 12. Errores frecuentes

- Creer que Excel es una base de datos.
- No declarar claves.
- Usar `NULL` como cero.
- Duplicar datos en varias tablas.
- Crear relaciones N:M sin tabla intermedia.
- Cambiar tipos a la ligera.
- Ignorar la integridad referencial.
- Normalizar de más un modelo analítico.

## 13. Limitaciones

El modelo relacional es excelente para transacciones, pero no siempre para análisis masivo. Para analítica se usan warehouses, columnar stores y modelado dimensional. Un esquema normalizado no es ideal para un dashboard; se transforma.

## 14. Documentación

Incluye:

- Diagrama ER.
- Diccionario de datos.
- Claves y restricciones.
- Reglas de negocio.
- Historial de cambios.
- Consultas de validación.

## 15. Glosario

**SGBD, tabla, fila, columna, PK, FK, UNIQUE, CHECK, normalización, desnormalización, ERD, índice, vista, procedimiento, transacción, ACID, OLTP, OLAP, esquema, cardinalidad, integridad referencial.**

## 16. Referencias

- PostgreSQL Documentation. <https://www.postgresql.org/docs/>
- Microsoft Learn. *SQL Server documentation*. <https://learn.microsoft.com/en-us/sql/sql-server/>
- MySQL Documentation. <https://dev.mysql.com/doc/>
- Elmasri, R. y Navathe, S. *Fundamentals of Database Systems*.
- Date, C. J. *An Introduction to Database Systems*.

**Consultado:** 2026-12-12.

---

**Siguiente:** [01-modelo-relacional.md](01-modelo-relacional.md) · **Volver:** [README](../README.md)
