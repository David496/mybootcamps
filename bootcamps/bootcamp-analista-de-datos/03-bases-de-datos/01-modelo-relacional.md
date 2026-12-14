# Modelo relacional: tablas, claves y relaciones

> Si no puedes dibujar las entidades y sus claves, todavía no entiendes el dataset. Este archivo construye el modelo mental que necesitas antes de escribir joins.

---

## 1. De una hoja de cálculo a un modelo relacional

Una hoja plana mezcla todo:

| venta_id | fecha | cliente | ciudad | producto | categoria | cantidad | precio |
|---|---|---|---|---|---|---|---|
| F001 | 2026-01-10 | C001 | Lima | Laptop | Tecnología | 2 | 2500 |

Problemas:

- El nombre y la ciudad del cliente se repiten en cada venta.
- Si cambia la ciudad, hay que actualizar muchas filas.
- El producto y la categoría se repiten.
- Es fácil introducir inconsistencias.

Un modelo relacional separa entidades:

- `clientes(cliente_id, nombre, ciudad, ...)`.
- `productos(producto_id, nombre, categoria, ...)`.
- `ventas(venta_id, fecha, cliente_id, ...)`.
- `venta_detalle(venta_id, producto_id, cantidad, precio, ...)`.

---

## 2. Entidades y atributos

### Entidad

Objeto del negocio sobre el que se guarda información: cliente, producto, venta, proveedor, empleado.

### Atributo

Propiedad de la entidad: nombre, precio, fecha, categoría.

### Instancia

Un valor concreto: el cliente C001, el producto PR001.

### Identificador

Atributo(s) que distinguen una instancia de otra.

---

## 3. Claves

### Clave primaria (PK)

- Identifica de forma única una fila.
- No puede ser nula.
- Debe ser estable.
- Ejemplo: `cliente_id`.

```sql
CREATE TABLE clientes (
    cliente_id VARCHAR(10) PRIMARY KEY,
    nombre     VARCHAR(120) NOT NULL,
    segmento   VARCHAR(30)  NOT NULL
);
```

### Clave foránea (FK)

- Referencia la PK de otra tabla.
- Puede ser nula si la relación es opcional.
- Ejemplo: `ventas.cliente_id` referencia `clientes.cliente_id`.

```sql
CREATE TABLE ventas (
    venta_id     VARCHAR(10),
    linea        INTEGER,
    fecha        DATE NOT NULL,
    cliente_id   VARCHAR(10) NOT NULL,
    producto_id  VARCHAR(10) NOT NULL,
    cantidad     INTEGER NOT NULL CHECK (cantidad > 0),
    venta_neta   NUMERIC(12,2) NOT NULL CHECK (venta_neta >= 0),
    PRIMARY KEY (venta_id, linea),
    FOREIGN KEY (cliente_id) REFERENCES clientes(cliente_id),
    FOREIGN KEY (producto_id) REFERENCES productos(producto_id)
);
```

### Clave única (UNIQUE)

Evita duplicados sin ser la PK. Ejemplo: correo electrónico de un cliente.

```sql
ALTER TABLE clientes ADD CONSTRAINT uq_clientes_email UNIQUE (email);
```

### Clave compuesta

Varias columnas forman la identidad. En `ventas`, `(venta_id, linea)` identifica una línea.

### Clave sustituta vs natural

- **Natural:** código del negocio (RUC, DNI, SKU).
- **Sustituta:** número artificial (surrogate key), común en data warehouses.

Ventajas de la sustituta:

- No cambia si cambia el negocio.
- Es pequeña y eficiente.
- Permite historizar dimensiones.

Desventaja: no tiene significado para el usuario; requiere mapeo.

---

## 4. Restricciones

| Restricción | Para qué | Ejemplo |
|---|---|---|
| `NOT NULL` | Obligar un valor | `fecha DATE NOT NULL` |
| `UNIQUE` | Evitar duplicados | `email UNIQUE` |
| `CHECK` | Validar regla | `cantidad > 0` |
| `DEFAULT` | Valor por defecto | `estado DEFAULT 'Pendiente'` |
| `PRIMARY KEY` | Identidad | `cliente_id` |
| `FOREIGN KEY` | Integridad | `cliente_id REFERENCES clientes` |

### Acciones referenciales

```sql
FOREIGN KEY (cliente_id) REFERENCES clientes(cliente_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
```

- `RESTRICT`: impide borrar si hay hijos.
- `CASCADE`: borra/actualiza hijos.
- `SET NULL`: pone la FK en nulo.
- `NO ACTION`: comportamiento por defecto.

**Cuidado:** `CASCADE` puede borrar datos valiosos. En analítica, normalmente se restringe.

---

## 5. Relaciones

### Uno a uno (1:1)

Una fila de A se relaciona con una de B. Ejemplo: `empleado` y `datos_contacto` (si se separan por privacidad).

```sql
CREATE TABLE empleados (
    empleado_id VARCHAR(10) PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL
);

CREATE TABLE datos_contacto (
    empleado_id VARCHAR(10) PRIMARY KEY,
    email VARCHAR(120) UNIQUE,
    telefono VARCHAR(20),
    FOREIGN KEY (empleado_id) REFERENCES empleados(empleado_id)
);
```

### Uno a muchos (1:N)

Un cliente tiene muchas ventas; una venta pertenece a un cliente.

```mermaid
erDiagram
    CLIENTES ||--o{ VENTAS : realiza
    CLIENTES {
        string cliente_id PK
        string nombre
    }
    VENTAS {
        string venta_id PK
        string cliente_id FK
        date fecha
    }
```

### Muchos a muchos (N:M)

Un producto aparece en muchas ventas; una venta tiene muchos productos. Se resuelve con una tabla intermedia (`venta_detalle`).

```mermaid
erDiagram
    VENTAS ||--o{ VENTA_DETALLE : contiene
    PRODUCTOS ||--o{ VENTA_DETALLE : aparece
    VENTAS {
        string venta_id PK
        date fecha
    }
    VENTA_DETALLE {
        string venta_id PK,FK
        string producto_id PK,FK
        int cantidad
        decimal precio
    }
    PRODUCTOS {
        string producto_id PK
        string nombre
    }
```

---

## 6. Integridad referencial

### Qué evita

- Ventas con `cliente_id` que no existe.
- Productos con proveedor inexistente.
- Movimientos con almacén inexistente.
- Filas huérfanas después de una eliminación.

### Cómo validar si no está declarada

```sql
-- Ventas sin cliente
SELECT v.venta_id, v.cliente_id
FROM ventas v
LEFT JOIN clientes c ON c.cliente_id = v.cliente_id
WHERE c.cliente_id IS NULL;

-- Productos sin proveedor
SELECT p.producto_id, p.proveedor_id
FROM productos p
LEFT JOIN proveedores pr ON pr.proveedor_id = p.proveedor_id
WHERE pr.proveedor_id IS NULL;
```

### Integridad de dominio

Además de las claves, valida que los valores estén en el dominio:

```sql
ALTER TABLE ventas
ADD CONSTRAINT chk_canal
CHECK (canal IN ('Tienda', 'Online', 'Corporativo', 'Distribuidor'));
```

---

## 7. Ejemplo completo de esquema

```sql
CREATE TABLE clientes (
    cliente_id       VARCHAR(10) PRIMARY KEY,
    nombre           VARCHAR(120) NOT NULL,
    segmento         VARCHAR(30) NOT NULL,
    ciudad           VARCHAR(80),
    departamento     VARCHAR(80),
    fecha_alta       DATE NOT NULL,
    email            VARCHAR(120) UNIQUE,
    telefono         VARCHAR(20)
);

CREATE TABLE productos (
    producto_id      VARCHAR(10) PRIMARY KEY,
    nombre           VARCHAR(120) NOT NULL,
    categoria        VARCHAR(50) NOT NULL,
    subcategoria     VARCHAR(50),
    precio_lista     NUMERIC(12,2) NOT NULL CHECK (precio_lista >= 0),
    costo_unitario   NUMERIC(12,2) NOT NULL CHECK (costo_unitario >= 0),
    activo           BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE vendedores (
    vendedor_id      VARCHAR(10) PRIMARY KEY,
    nombre           VARCHAR(120) NOT NULL,
    zona             VARCHAR(80)
);

CREATE TABLE ventas (
    venta_id         VARCHAR(10) NOT NULL,
    linea            INTEGER NOT NULL,
    fecha            DATE NOT NULL,
    cliente_id       VARCHAR(10) NOT NULL,
    producto_id      VARCHAR(10) NOT NULL,
    vendedor_id      VARCHAR(10) NOT NULL,
    canal            VARCHAR(30) NOT NULL,
    cantidad         INTEGER NOT NULL CHECK (cantidad > 0),
    precio_unitario  NUMERIC(12,2) NOT NULL,
    descuento_pct    NUMERIC(5,4) NOT NULL DEFAULT 0 CHECK (descuento_pct BETWEEN 0 AND 1),
    costo_unitario   NUMERIC(12,2) NOT NULL,
    venta_neta       NUMERIC(14,2) NOT NULL,
    costo_total      NUMERIC(14,2) NOT NULL,
    margen_bruto     NUMERIC(14,2) NOT NULL,
    PRIMARY KEY (venta_id, linea),
    FOREIGN KEY (cliente_id) REFERENCES clientes(cliente_id),
    FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    FOREIGN KEY (vendedor_id) REFERENCES vendedores(vendedor_id)
);
```

---

## 8. Buenas prácticas

- Nombra las tablas en singular o plural, pero sé consistente.
- Usa `snake_case` para columnas.
- Define PK en todas las tablas.
- Declara FKs.
- No uses palabras reservadas como nombres.
- Documenta el significado de cada columna.
- Usa tipos adecuados.
- Mantén un historial de migraciones.

## 9. Errores frecuentes

- Creer que una tabla sin PK está bien.
- Usar el nombre como clave.
- Guardar listas separadas por comas en una columna.
- Duplicar la ciudad del cliente en ventas sin necesidad.
- No validar huérfanos.
- Usar `NULL` para representar cero.
- Crear relaciones N:M sin tabla intermedia.

## 10. Práctica

1. Dibuja el ERD de `clientes`, `productos`, `ventas`, `vendedores`.
2. Identifica PK y FK.
3. Escribe el DDL.
4. Carga una muestra de los CSV.
5. Valida huérfanos.
6. Propón una restricción para `canal`.
7. Explica qué pasaría si se borra un cliente.

## 11. Referencias

- PostgreSQL. *Constraints*. <https://www.postgresql.org/docs/current/ddl-constraints.html>
- Microsoft Learn. *Primary and foreign key constraints*. <https://learn.microsoft.com/en-us/sql/relational-databases/tables/primary-and-foreign-key-constraints>
- MySQL. *Constraints*. <https://dev.mysql.com/doc/refman/8.0/en/create-table.html>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [02-normalizacion-diseno.md](02-normalizacion-diseno.md)
