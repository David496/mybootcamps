-- ============================================================
-- Bootcamp Analista de Datos — esquema de práctica (PostgreSQL)
-- Ejecutar desde psql en la raíz del repositorio:
--   psql -U postgres -d bootcamp_datos -f 04-sql/00-setup.sql
-- Ajusta las rutas si ejecutas desde otra carpeta.
-- ============================================================

DROP TABLE IF EXISTS ventas CASCADE;
DROP TABLE IF EXISTS inventario_movimientos CASCADE;
DROP TABLE IF EXISTS campanias_marketing CASCADE;
DROP TABLE IF EXISTS gastos CASCADE;
DROP TABLE IF EXISTS presupuesto CASCADE;
DROP TABLE IF EXISTS productos CASCADE;
DROP TABLE IF EXISTS proveedores CASCADE;
DROP TABLE IF EXISTS vendedores CASCADE;
DROP TABLE IF EXISTS clientes CASCADE;

CREATE TABLE clientes (
    cliente_id       VARCHAR(10) PRIMARY KEY,
    nombre           VARCHAR(120) NOT NULL,
    segmento         VARCHAR(30) NOT NULL,
    ciudad           VARCHAR(80),
    departamento     VARCHAR(80),
    fecha_alta       DATE,
    canal_adquisicion VARCHAR(50),
    email            VARCHAR(120),
    telefono         VARCHAR(20)
);

CREATE TABLE proveedores (
    proveedor_id    VARCHAR(10) PRIMARY KEY,
    razon_social    VARCHAR(120) NOT NULL,
    categoria       VARCHAR(50),
    lead_time_dias  INTEGER,
    activo          VARCHAR(5)
);

CREATE TABLE productos (
    producto_id         VARCHAR(10) PRIMARY KEY,
    nombre              VARCHAR(120) NOT NULL,
    categoria           VARCHAR(50),
    subcategoria        VARCHAR(50),
    precio_lista_pen    NUMERIC(12,2),
    costo_unitario_pen  NUMERIC(12,2),
    activo              VARCHAR(5),
    proveedor_id        VARCHAR(10) REFERENCES proveedores(proveedor_id)
);

CREATE TABLE vendedores (
    vendedor_id     VARCHAR(10) PRIMARY KEY,
    nombre          VARCHAR(120) NOT NULL,
    zona            VARCHAR(80),
    fecha_ingreso   DATE
);

CREATE TABLE ventas (
    venta_id             VARCHAR(10) NOT NULL,
    linea                INTEGER NOT NULL,
    fecha                DATE NOT NULL,
    cliente_id           VARCHAR(10) REFERENCES clientes(cliente_id),
    producto_id          VARCHAR(10) REFERENCES productos(producto_id),
    vendedor_id          VARCHAR(10) REFERENCES vendedores(vendedor_id),
    canal                VARCHAR(30),
    cantidad             INTEGER CHECK (cantidad > 0),
    precio_unitario_pen  NUMERIC(12,2),
    descuento_pct        NUMERIC(5,4) CHECK (descuento_pct BETWEEN 0 AND 1),
    costo_unitario_pen   NUMERIC(12,2),
    venta_neta_pen       NUMERIC(14,2),
    costo_total_pen      NUMERIC(14,2),
    margen_bruto_pen     NUMERIC(14,2),
    PRIMARY KEY (venta_id, linea)
);

CREATE TABLE presupuesto (
    anio             INTEGER NOT NULL,
    mes              INTEGER NOT NULL CHECK (mes BETWEEN 1 AND 12),
    area             VARCHAR(50) NOT NULL,
    cuenta           VARCHAR(80) NOT NULL,
    presupuesto_pen  NUMERIC(14,2),
    PRIMARY KEY (anio, mes, area, cuenta)
);

CREATE TABLE gastos (
    gasto_id      VARCHAR(10) PRIMARY KEY,
    fecha         DATE,
    anio          INTEGER,
    mes           INTEGER,
    area          VARCHAR(50),
    cuenta        VARCHAR(80),
    proveedor     VARCHAR(120),
    centro_costo  VARCHAR(20),
    monto_pen     NUMERIC(14,2),
    estado        VARCHAR(20)
);

CREATE TABLE inventario_movimientos (
    movimiento_id       VARCHAR(10) PRIMARY KEY,
    fecha               DATE,
    producto_id         VARCHAR(10) REFERENCES productos(producto_id),
    almacen             VARCHAR(30),
    tipo_movimiento     VARCHAR(20),
    cantidad            INTEGER,
    costo_unitario_pen  NUMERIC(12,2),
    proveedor_id        VARCHAR(10) REFERENCES proveedores(proveedor_id),
    documento           VARCHAR(30)
);

CREATE TABLE campanias_marketing (
    campania_id             VARCHAR(10) PRIMARY KEY,
    nombre                  VARCHAR(120),
    fecha_inicio            DATE,
    fecha_fin               DATE,
    canal                   VARCHAR(50),
    segmento_objetivo       VARCHAR(30),
    impresiones             INTEGER,
    clics                   INTEGER,
    leads                   INTEGER,
    conversiones            INTEGER,
    costo_pen               NUMERIC(14,2),
    ingresos_atribuidos_pen NUMERIC(14,2)
);

-- Carga desde archivos locales. En psql, \copy lee desde el cliente.
-- Si ejecutas este script con -f, las rutas son relativas al directorio actual.
\copy clientes FROM 'datasets/raw/clientes.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
\copy proveedores FROM 'datasets/raw/proveedores.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
\copy productos FROM 'datasets/raw/productos.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
\copy vendedores FROM 'datasets/raw/vendedores.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
\copy ventas FROM 'datasets/raw/ventas.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
\copy presupuesto FROM 'datasets/raw/presupuesto.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
\copy gastos FROM 'datasets/raw/gastos.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
\copy inventario_movimientos FROM 'datasets/raw/inventario_movimientos.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8', FORCE_NULL (proveedor_id));
\copy campanias_marketing FROM 'datasets/raw/campanias_marketing.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');

-- Índices básicos
CREATE INDEX idx_ventas_fecha ON ventas(fecha);
CREATE INDEX idx_ventas_cliente ON ventas(cliente_id);
CREATE INDEX idx_ventas_producto ON ventas(producto_id);
CREATE INDEX idx_ventas_canal ON ventas(canal);
CREATE INDEX idx_inventario_producto ON inventario_movimientos(producto_id);
CREATE INDEX idx_gastos_periodo ON gastos(anio, mes);

-- Verificación
SELECT 'clientes' AS tabla, COUNT(*) AS filas FROM clientes
UNION ALL SELECT 'productos', COUNT(*) FROM productos
UNION ALL SELECT 'ventas', COUNT(*) FROM ventas
UNION ALL SELECT 'presupuesto', COUNT(*) FROM presupuesto
UNION ALL SELECT 'gastos', COUNT(*) FROM gastos
UNION ALL SELECT 'inventario', COUNT(*) FROM inventario_movimientos
UNION ALL SELECT 'campanias', COUNT(*) FROM campanias_marketing;
