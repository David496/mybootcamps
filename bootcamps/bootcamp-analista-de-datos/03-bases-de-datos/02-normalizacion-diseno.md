# Normalización, diseño y objetos de base de datos

> Normalizar no es un ejercicio académico: es evitar que una actualización deje datos contradictorios. Desnormalizar tampoco es un pecado: es una decisión de rendimiento que debe justificarse.

---

## 1. Normalización

La normalización organiza columnas y tablas para reducir redundancia y anomalías. Se aplica en formas normales.

### Primera forma normal (1NF)

Reglas:

- Cada columna contiene un valor atómico.
- No hay grupos repetidos.
- Cada fila es única.

**Mal:**

| cliente_id | teléfonos |
|---|---|
| C001 | 999111222, 988333444 |

**Bien:**

| cliente_id | telefono |
|---|---|
| C001 | 999111222 |
| C001 | 988333444 |

O mejor, una tabla `telefonos_cliente` si un cliente puede tener varios.

### Segunda forma normal (2NF)

- Cumple 1NF.
- Todos los atributos no clave dependen de **toda** la clave primaria, no de una parte.

**Mal:** tabla `venta_detalle(venta_id, producto_id, cantidad, nombre_producto)`. `nombre_producto` depende solo de `producto_id`, no de la clave completa.

**Bien:** `nombre_producto` va a `productos`.

### Tercera forma normal (3NF)

- Cumple 2NF.
- No hay dependencias transitivas: un atributo no clave no depende de otro atributo no clave.

**Mal:** `ventas(venta_id, cliente_id, ciudad_cliente)`. `ciudad_cliente` depende de `cliente_id`, no de `venta_id`.

**Bien:** `clientes(cliente_id, ciudad)`.

### Forma normal de Boyce-Codd (BCNF)

Una versión más estricta de 3NF para casos con claves candidatas múltiples. En la práctica, la mayoría de los modelos de negocio bien diseñados llegan a 3NF/BCNF.

### Ejemplo de normalización

**Tabla plana:**

| venta_id | fecha | cliente | ciudad | producto | categoria | cantidad | precio | total |
|---|---|---|---|---|---|---|---|---|
| F001 | 2026-01-10 | C001 | Lima | Laptop | Tecnología | 2 | 2500 | 5000 |

**Modelo normalizado:**

- `clientes(cliente_id, nombre, ciudad)`.
- `productos(producto_id, nombre, categoria, precio)`.
- `ventas(venta_id, fecha, cliente_id)`.
- `venta_detalle(venta_id, producto_id, cantidad, precio_unitario)`.

---

## 2. Desnormalización

Desnormalizar es introducir redundancia deliberada para mejorar lectura o simplificar análisis.

### Cuándo

- Un data warehouse necesita consultas rápidas.
- Se quiere evitar joins costosos en reportes.
- Se guarda un histórico (precio al momento de la venta).
- Se modela un esquema estrella.

### Cuándo no

- En un sistema transaccional con muchas escrituras.
- Sin control de integridad.
- Sin documentar la regla de actualización.

### Ejemplo legítimo

En `venta_detalle`, guardar `precio_unitario` y `costo_unitario` del momento de la venta no es redundancia: es un **hecho histórico**. El precio actual del producto puede cambiar; la venta debe conservar el precio original.

---

## 3. Diagrama entidad-relación (ERD)

Un ERD muestra entidades, atributos y relaciones.

```mermaid
erDiagram
    CLIENTES ||--o{ VENTAS : realiza
    VENDEDORES ||--o{ VENTAS : atiende
    VENTAS ||--|{ VENTA_DETALLE : contiene
    PRODUCTOS ||--o{ VENTA_DETALLE : incluido
    PROVEEDORES ||--o{ PRODUCTOS : suministra
    ALMACENES ||--o{ MOVIMIENTOS : registra
    PRODUCTOS ||--o{ MOVIMIENTOS : mueve

    CLIENTES {
        string cliente_id PK
        string nombre
        string segmento
        string ciudad
    }
    VENTAS {
        string venta_id PK
        date fecha
        string cliente_id FK
        string vendedor_id FK
    }
    VENTA_DETALLE {
        string venta_id PK,FK
        string producto_id PK,FK
        int cantidad
        decimal precio_unitario
    }
    PRODUCTOS {
        string producto_id PK
        string nombre
        string categoria
        decimal precio_lista
    }
```

### Cómo leer cardinalidad

- `||--o{`: uno a muchos (uno obligatorio, muchos opcionales).
- `||--|{`: uno a muchos (muchos obligatorios).
- `}o--o{`: muchos a muchos.

---

## 4. Índices

Un índice acelera búsquedas y joins, a costa de espacio y escritura.

### Cuándo crear

- Columnas usadas en `WHERE`, `JOIN`, `ORDER BY`.
- Claves foráneas.
- Columnas de alta selectividad.

### Cuándo evitar

- Tablas pequeñas.
- Columnas con pocos valores distintos (por ejemplo, `activo`).
- Tablas con muchas escrituras y pocas lecturas.

```sql
CREATE INDEX idx_ventas_fecha ON ventas(fecha);
CREATE INDEX idx_ventas_cliente ON ventas(cliente_id);
CREATE INDEX idx_ventas_producto ON ventas(producto_id);
```

### Índices compuestos

```sql
CREATE INDEX idx_ventas_canal_fecha ON ventas(canal, fecha);
```

El orden importa: sirve para filtrar por `canal` y luego por `fecha`, o solo por `canal`, pero no necesariamente solo por `fecha`.

### Costo

- Ocupan disco.
- Ralentizan inserts/updates.
- Requieren mantenimiento.
- No siempre son usados por el planificador.

---

## 5. Vistas

Una vista es una consulta guardada. No almacena datos (salvo vistas materializadas).

```sql
CREATE VIEW v_ventas_mensuales AS
SELECT
    DATE_TRUNC('month', fecha) AS mes,
    canal,
    SUM(venta_neta) AS venta_neta,
    SUM(margen_bruto) AS margen
FROM ventas
GROUP BY 1, 2;
```

Ventajas:

- Simplifica consultas.
- Estandariza métricas.
- Restringe columnas sensibles.

Cuidado:

- Una vista mal diseñada puede ocultar complejidad y afectar rendimiento.
- No es una capa de seguridad robusta por sí sola.

### Vista materializada

Guarda el resultado físicamente. Útil para agregaciones costosas; requiere refresco.

```sql
CREATE MATERIALIZED VIEW mv_ventas_mensuales AS
SELECT ...;
REFRESH MATERIALIZED VIEW mv_ventas_mensuales;
```

---

## 6. Procedimientos y funciones

### Procedimiento almacenado

Bloque de lógica guardado en el servidor.

```sql
CREATE PROCEDURE actualizar_estado_cliente(p_cliente_id VARCHAR)
LANGUAGE SQL
AS $$
    UPDATE clientes
    SET activo = FALSE
    WHERE cliente_id = p_cliente_id;
$$;
```

### Función

Devuelve un valor y puede usarse en consultas.

```sql
CREATE FUNCTION margen_pct(venta NUMERIC, costo NUMERIC)
RETURNS NUMERIC
LANGUAGE SQL
AS $$
    SELECT CASE WHEN venta = 0 THEN NULL ELSE (venta - costo) / venta END;
$$;
```

**Para analistas:** no necesitas escribir procedimientos a diario, pero debes entender qué hacen y cuándo una lógica de negocio vive en la base.

---

## 7. Transacciones y ACID

Una transacción agrupa operaciones que deben ejecutarse juntas.

```sql
BEGIN;
UPDATE cuentas SET saldo = saldo - 100 WHERE cuenta_id = 'A';
UPDATE cuentas SET saldo = saldo + 100 WHERE cuenta_id = 'B';
COMMIT;
```

Si algo falla:

```sql
ROLLBACK;
```

### ACID

- **Atomicidad:** todo o nada.
- **Consistencia:** de un estado válido a otro.
- **Aislamiento:** las transacciones concurrentes no se interfieren indebidamente.
- **Durabilidad:** lo confirmado persiste.

### Niveles de aislamiento

| Nivel | Fenómeno permitido |
|---|---|
| Read uncommitted | Lecturas sucias |
| Read committed | Lecturas no repetibles |
| Repeatable read | Lecturas fantasma (según motor) |
| Serializable | Ninguno; más bloqueo |

Para analistas, lo importante: una consulta puede leer datos mientras otra transacción los modifica. Si necesitas una foto consistente, coordina con el equipo.

---

## 8. Rendimiento y diseño de esquemas

- Modela primero, optimiza después.
- Mide con `EXPLAIN`/`EXPLAIN ANALYZE`.
- Evita `SELECT *`.
- Filtra por columnas indexadas.
- Revisa cardinalidad y estadísticas.
- Particiona tablas grandes por fecha si el motor lo soporta.
- Archiva datos históricos que no se consultan.
- No indexes todo.
- Monitorea consultas lentas.

---

## 9. Diseño de esquemas

### Convenciones

- `snake_case`.
- Nombres en singular o plural consistente.
- PK `id` o `<entidad>_id`.
- FKs con el mismo nombre que la PK referenciada.
- Fechas `_at` o `fecha_`.
- Booleanos `es_`/`activo`.

### Separación de esquemas

En PostgreSQL:

- `raw`: datos crudos.
- `staging`: limpieza.
- `marts`: modelos analíticos.
- `public`: acceso controlado.

```sql
CREATE SCHEMA raw;
CREATE SCHEMA staging;
CREATE SCHEMA marts;
```

Esto mejora organización y permisos.

---

## 10. Errores frecuentes

- Normalizar sin entender el negocio.
- Desnormalizar sin documentar.
- Crear índices para todo.
- Usar vistas como si fueran tablas materializadas.
- No manejar transacciones.
- Confundir un procedimiento con una consulta.
- Cambiar el esquema sin migración.
- Ignorar el plan de ejecución.

## 11. Práctica

1. Toma la tabla plana de ventas y normalízala a 3NF.
2. Dibuja el ERD.
3. Escribe el DDL con PK, FK y CHECK.
4. Crea un índice para `fecha` y otro para `cliente_id`.
5. Crea una vista mensual.
6. Explica una desnormalización justificada.
7. Escribe una transacción de ejemplo.

## 12. Referencias

- PostgreSQL. *DDL*. <https://www.postgresql.org/docs/current/ddl.html>
- PostgreSQL. *Indexes*. <https://www.postgresql.org/docs/current/indexes.html>
- PostgreSQL. *Transactions*. <https://www.postgresql.org/docs/current/tutorial-transactions.html>
- Microsoft Learn. *SQL Server indexes*. <https://learn.microsoft.com/en-us/sql/relational-databases/indexes/indexes>
- Kimball, R. y Ross, M. *The Data Warehouse Toolkit*.

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [03-oltp-olap.md](03-oltp-olap.md)
