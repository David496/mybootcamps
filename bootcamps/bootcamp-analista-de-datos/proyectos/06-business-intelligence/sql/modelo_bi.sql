-- ============================================================================
-- PROYECTO 06 · MODELO ANALÍTICO BI (ESQUEMA ESTRELLA)
-- Andes Retail Perú S.A.C. · PostgreSQL 15+
-- ----------------------------------------------------------------------------
-- Construye el esquema bi con:
--   8 dimensiones, 4 tablas de hechos, vistas de KPI, controles de calidad
--   y una demostración de seguridad a nivel de fila (RLS).
--
-- Ejecución desde la raíz del repositorio:
--   psql -U postgres -d bootcamp -f proyectos/06-business-intelligence/sql/modelo_bi.sql
--
-- Advertencia: los datos son sintéticos. El modelo es una práctica de diseño;
-- no representa el data warehouse de una empresa real.
-- ============================================================================

\set ON_ERROR_STOP on
SET client_encoding = 'UTF8';
SET search_path TO public;

DROP SCHEMA IF EXISTS bi CASCADE;
CREATE SCHEMA bi;
COMMENT ON SCHEMA bi IS 'Proyecto 06: modelo estrella para Business Intelligence';

-- ============================================================================
-- 1. STAGING (columnas de texto para carga controlada)
-- ============================================================================
CREATE TABLE bi.stg_clientes (
    cliente_id        text,
    nombre            text,
    segmento          text,
    ciudad            text,
    departamento      text,
    fecha_alta        text,
    canal_adquisicion text,
    email             text,
    telefono          text
);

CREATE TABLE bi.stg_productos (
    producto_id        text,
    nombre             text,
    categoria          text,
    subcategoria       text,
    precio_lista_pen   text,
    costo_unitario_pen text,
    activo             text,
    proveedor_id       text
);

CREATE TABLE bi.stg_vendedores (
    vendedor_id   text,
    nombre        text,
    zona          text,
    fecha_ingreso text
);

CREATE TABLE bi.stg_ventas (
    venta_id            text,
    linea               text,
    fecha               text,
    cliente_id          text,
    producto_id         text,
    vendedor_id         text,
    canal               text,
    cantidad            text,
    precio_unitario_pen text,
    descuento_pct       text,
    costo_unitario_pen  text,
    venta_neta_pen      text,
    costo_total_pen     text,
    margen_bruto_pen    text
);

CREATE TABLE bi.stg_presupuesto (
    anio            text,
    mes             text,
    area            text,
    cuenta          text,
    presupuesto_pen text
);

CREATE TABLE bi.stg_gastos (
    gasto_id     text,
    fecha        text,
    anio         text,
    mes          text,
    area         text,
    cuenta       text,
    proveedor    text,
    centro_costo text,
    monto_pen    text,
    estado       text
);

CREATE TABLE bi.stg_inventario (
    movimiento_id      text,
    fecha              text,
    producto_id        text,
    almacen            text,
    tipo_movimiento    text,
    cantidad           text,
    costo_unitario_pen text,
    proveedor_id       text,
    documento          text
);

\copy bi.stg_clientes (cliente_id, nombre, segmento, ciudad, departamento, fecha_alta, canal_adquisicion, email, telefono) FROM 'datasets/raw/clientes.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy bi.stg_productos (producto_id, nombre, categoria, subcategoria, precio_lista_pen, costo_unitario_pen, activo, proveedor_id) FROM 'datasets/raw/productos.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy bi.stg_vendedores (vendedor_id, nombre, zona, fecha_ingreso) FROM 'datasets/raw/vendedores.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy bi.stg_ventas (venta_id, linea, fecha, cliente_id, producto_id, vendedor_id, canal, cantidad, precio_unitario_pen, descuento_pct, costo_unitario_pen, venta_neta_pen, costo_total_pen, margen_bruto_pen) FROM 'datasets/raw/ventas.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy bi.stg_presupuesto (anio, mes, area, cuenta, presupuesto_pen) FROM 'datasets/raw/presupuesto.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy bi.stg_gastos (gasto_id, fecha, anio, mes, area, cuenta, proveedor, centro_costo, monto_pen, estado) FROM 'datasets/raw/gastos.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy bi.stg_inventario (movimiento_id, fecha, producto_id, almacen, tipo_movimiento, cantidad, costo_unitario_pen, proveedor_id, documento) FROM 'datasets/raw/inventario_movimientos.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

-- ============================================================================
-- 2. DIMENSIONES
-- ============================================================================
CREATE TABLE bi.dim_tiempo (
    fecha          date PRIMARY KEY,
    anio           integer NOT NULL,
    trimestre      integer NOT NULL,
    mes            integer NOT NULL,
    nombre_mes     text NOT NULL,
    anio_mes       text NOT NULL,
    dia            integer NOT NULL,
    dia_semana     integer NOT NULL,
    nombre_dia     text NOT NULL,
    es_fin_semana  boolean NOT NULL
);

INSERT INTO bi.dim_tiempo
SELECT
    d::date,
    EXTRACT(YEAR FROM d)::integer,
    EXTRACT(QUARTER FROM d)::integer,
    EXTRACT(MONTH FROM d)::integer,
    CASE EXTRACT(MONTH FROM d)::integer
        WHEN 1 THEN 'Enero' WHEN 2 THEN 'Febrero' WHEN 3 THEN 'Marzo'
        WHEN 4 THEN 'Abril' WHEN 5 THEN 'Mayo' WHEN 6 THEN 'Junio'
        WHEN 7 THEN 'Julio' WHEN 8 THEN 'Agosto' WHEN 9 THEN 'Septiembre'
        WHEN 10 THEN 'Octubre' WHEN 11 THEN 'Noviembre' WHEN 12 THEN 'Diciembre'
    END,
    to_char(d, 'YYYY-MM'),
    EXTRACT(DAY FROM d)::integer,
    EXTRACT(ISODOW FROM d)::integer - 1,
    CASE EXTRACT(ISODOW FROM d)::integer
        WHEN 1 THEN 'Lunes' WHEN 2 THEN 'Martes' WHEN 3 THEN 'Miércoles'
        WHEN 4 THEN 'Jueves' WHEN 5 THEN 'Viernes' WHEN 6 THEN 'Sábado'
        WHEN 7 THEN 'Domingo'
    END,
    EXTRACT(ISODOW FROM d)::integer IN (6, 7)
FROM generate_series(DATE '2024-01-01', DATE '2026-12-31', INTERVAL '1 day') AS d;

CREATE TABLE bi.dim_cliente (
    cliente_key       integer PRIMARY KEY,
    cliente_id        text NOT NULL UNIQUE,
    nombre            text,
    segmento          text,
    ciudad            text,
    departamento      text,
    fecha_alta        date,
    canal_adquisicion text
);

INSERT INTO bi.dim_cliente
SELECT
    (ROW_NUMBER() OVER (ORDER BY cliente_id))::integer,
    cliente_id, nombre, segmento, ciudad, departamento,
    fecha_alta::date, canal_adquisicion
FROM bi.stg_clientes;

CREATE TABLE bi.dim_producto (
    producto_key       integer PRIMARY KEY,
    producto_id        text NOT NULL UNIQUE,
    nombre             text,
    categoria          text,
    subcategoria       text,
    precio_lista_pen   numeric(12,2),
    costo_unitario_pen numeric(12,2),
    proveedor_id       text,
    tipo               text NOT NULL CHECK (tipo IN ('Físico', 'Servicio'))
);

INSERT INTO bi.dim_producto
SELECT
    (ROW_NUMBER() OVER (ORDER BY producto_id))::integer,
    producto_id, nombre, categoria, subcategoria,
    precio_lista_pen::numeric(12,2),
    costo_unitario_pen::numeric(12,2),
    proveedor_id,
    CASE WHEN categoria = 'Servicios' THEN 'Servicio' ELSE 'Físico' END
FROM bi.stg_productos;

CREATE TABLE bi.dim_vendedor (
    vendedor_key  integer PRIMARY KEY,
    vendedor_id   text NOT NULL UNIQUE,
    nombre        text,
    zona          text,
    fecha_ingreso date
);

INSERT INTO bi.dim_vendedor
SELECT
    (ROW_NUMBER() OVER (ORDER BY vendedor_id))::integer,
    vendedor_id, nombre, zona, fecha_ingreso::date
FROM bi.stg_vendedores;

CREATE TABLE bi.dim_canal (
    canal_key integer PRIMARY KEY,
    canal     text NOT NULL UNIQUE
);

INSERT INTO bi.dim_canal (canal_key, canal) VALUES
    (1, 'Corporativo'), (2, 'Distribuidor'), (3, 'Online'), (4, 'Tienda');

CREATE TABLE bi.dim_geografia (
    geografia_key integer PRIMARY KEY,
    ciudad        text NOT NULL,
    departamento  text NOT NULL,
    UNIQUE (ciudad, departamento)
);

INSERT INTO bi.dim_geografia
SELECT
    (ROW_NUMBER() OVER (ORDER BY departamento, ciudad))::integer,
    ciudad, departamento
FROM (SELECT DISTINCT ciudad, departamento FROM bi.stg_clientes) g;

CREATE TABLE bi.dim_area (
    area_key integer PRIMARY KEY,
    area     text NOT NULL UNIQUE
);

INSERT INTO bi.dim_area (area_key, area) VALUES
    (1, 'Administración'), (2, 'Comercial'), (3, 'Marketing'),
    (4, 'Operaciones'), (5, 'Tecnología');

CREATE TABLE bi.dim_cuenta (
    cuenta_key integer PRIMARY KEY,
    cuenta     text NOT NULL UNIQUE
);

INSERT INTO bi.dim_cuenta
SELECT (ROW_NUMBER() OVER (ORDER BY cuenta))::integer, cuenta
FROM (SELECT DISTINCT cuenta FROM bi.stg_gastos) c;

-- ============================================================================
-- 3. HECHOS
-- ============================================================================
CREATE TABLE bi.fact_ventas (
    venta_id            text NOT NULL,
    linea               integer NOT NULL,
    fecha               date NOT NULL REFERENCES bi.dim_tiempo (fecha),
    cliente_key         integer NOT NULL REFERENCES bi.dim_cliente (cliente_key),
    producto_key        integer NOT NULL REFERENCES bi.dim_producto (producto_key),
    vendedor_key        integer NOT NULL REFERENCES bi.dim_vendedor (vendedor_key),
    canal_key           integer NOT NULL REFERENCES bi.dim_canal (canal_key),
    geografia_key       integer NOT NULL REFERENCES bi.dim_geografia (geografia_key),
    cantidad            integer NOT NULL CHECK (cantidad > 0),
    precio_unitario_pen numeric(12,2) NOT NULL,
    descuento_pct       numeric(6,4) NOT NULL,
    costo_unitario_pen  numeric(12,2) NOT NULL,
    venta_neta_pen      numeric(14,2) NOT NULL,
    costo_total_pen     numeric(14,2) NOT NULL,
    margen_bruto_pen    numeric(14,2) NOT NULL,
    PRIMARY KEY (venta_id, linea)
);

INSERT INTO bi.fact_ventas
SELECT
    v.venta_id,
    v.linea::integer,
    v.fecha::date,
    c.cliente_key,
    p.producto_key,
    ve.vendedor_key,
    ca.canal_key,
    g.geografia_key,
    v.cantidad::integer,
    v.precio_unitario_pen::numeric(12,2),
    v.descuento_pct::numeric(6,4),
    v.costo_unitario_pen::numeric(12,2),
    v.venta_neta_pen::numeric(14,2),
    v.costo_total_pen::numeric(14,2),
    v.margen_bruto_pen::numeric(14,2)
FROM bi.stg_ventas v
JOIN bi.dim_cliente c      ON c.cliente_id = v.cliente_id
JOIN bi.dim_producto p     ON p.producto_id = v.producto_id
JOIN bi.dim_vendedor ve    ON ve.vendedor_id = v.vendedor_id
JOIN bi.dim_canal ca       ON ca.canal = v.canal
JOIN bi.stg_clientes sc    ON sc.cliente_id = v.cliente_id
JOIN bi.dim_geografia g    ON g.ciudad = sc.ciudad
                          AND g.departamento = sc.departamento;

CREATE TABLE bi.fact_presupuesto (
    presupuesto_key integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    anio            integer NOT NULL,
    mes             integer NOT NULL CHECK (mes BETWEEN 1 AND 12),
    fecha           date NOT NULL REFERENCES bi.dim_tiempo (fecha),
    area_key        integer NOT NULL REFERENCES bi.dim_area (area_key),
    cuenta_key      integer NOT NULL REFERENCES bi.dim_cuenta (cuenta_key),
    presupuesto_pen numeric(14,2) NOT NULL CHECK (presupuesto_pen >= 0),
    UNIQUE (anio, mes, area_key, cuenta_key)
);

INSERT INTO bi.fact_presupuesto
    (anio, mes, fecha, area_key, cuenta_key, presupuesto_pen)
SELECT
    p.anio::integer,
    p.mes::integer,
    make_date(p.anio::integer, p.mes::integer, 1),
    a.area_key,
    c.cuenta_key,
    p.presupuesto_pen::numeric(14,2)
FROM bi.stg_presupuesto p
JOIN bi.dim_area a   ON a.area = p.area
JOIN bi.dim_cuenta c ON c.cuenta = p.cuenta;

CREATE TABLE bi.fact_gastos (
    gasto_key    integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    gasto_id     text NOT NULL UNIQUE,
    fecha        date NOT NULL REFERENCES bi.dim_tiempo (fecha),
    anio         integer NOT NULL,
    mes          integer NOT NULL CHECK (mes BETWEEN 1 AND 12),
    area_key     integer NOT NULL REFERENCES bi.dim_area (area_key),
    cuenta_key   integer NOT NULL REFERENCES bi.dim_cuenta (cuenta_key),
    proveedor    text,
    centro_costo text,
    monto_pen    numeric(14,2) NOT NULL CHECK (monto_pen > 0),
    estado       text
);

INSERT INTO bi.fact_gastos
    (gasto_id, fecha, anio, mes, area_key, cuenta_key,
     proveedor, centro_costo, monto_pen, estado)
SELECT
    g.gasto_id,
    g.fecha::date,
    g.anio::integer,
    g.mes::integer,
    a.area_key,
    c.cuenta_key,
    g.proveedor,
    g.centro_costo,
    g.monto_pen::numeric(14,2),
    g.estado
FROM bi.stg_gastos g
JOIN bi.dim_area a   ON a.area = g.area
JOIN bi.dim_cuenta c ON c.cuenta = g.cuenta;

CREATE TABLE bi.fact_inventario (
    inventario_key      integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    movimiento_id       text NOT NULL UNIQUE,
    fecha               date NOT NULL REFERENCES bi.dim_tiempo (fecha),
    producto_key        integer NOT NULL REFERENCES bi.dim_producto (producto_key),
    almacen             text NOT NULL,
    tipo_movimiento     text NOT NULL,
    cantidad            integer NOT NULL,
    costo_unitario_pen  numeric(12,2) NOT NULL,
    valor_movimiento_pen numeric(14,2) NOT NULL
);

INSERT INTO bi.fact_inventario
    (movimiento_id, fecha, producto_key, almacen, tipo_movimiento,
     cantidad, costo_unitario_pen, valor_movimiento_pen)
SELECT
    i.movimiento_id,
    i.fecha::date,
    p.producto_key,
    i.almacen,
    i.tipo_movimiento,
    i.cantidad::integer,
    i.costo_unitario_pen::numeric(12,2),
    (i.cantidad::integer * i.costo_unitario_pen::numeric(12,2))::numeric(14,2)
FROM bi.stg_inventario i
JOIN bi.dim_producto p ON p.producto_id = i.producto_id;

-- ============================================================================
-- 4. ÍNDICES
-- ============================================================================
CREATE INDEX ix_ventas_fecha      ON bi.fact_ventas (fecha);
CREATE INDEX ix_ventas_cliente    ON bi.fact_ventas (cliente_key);
CREATE INDEX ix_ventas_producto   ON bi.fact_ventas (producto_key);
CREATE INDEX ix_ventas_vendedor   ON bi.fact_ventas (vendedor_key);
CREATE INDEX ix_ventas_canal      ON bi.fact_ventas (canal_key);
CREATE INDEX ix_ventas_geo        ON bi.fact_ventas (geografia_key);
CREATE INDEX ix_gastos_fecha      ON bi.fact_gastos (fecha);
CREATE INDEX ix_gastos_area       ON bi.fact_gastos (area_key);
CREATE INDEX ix_ppto_fecha        ON bi.fact_presupuesto (fecha);
CREATE INDEX ix_inv_fecha         ON bi.fact_inventario (fecha);
CREATE INDEX ix_inv_producto      ON bi.fact_inventario (producto_key);

-- ============================================================================
-- 5. VISTAS PARA EL MODELO SEMÁNTICO Y EL DASHBOARD
-- ============================================================================
CREATE OR REPLACE VIEW bi.vw_ventas_mes AS
SELECT
    t.anio, t.mes, t.anio_mes, t.nombre_mes,
    COUNT(DISTINCT v.venta_id)                     AS ordenes,
    COUNT(DISTINCT v.cliente_key)                  AS clientes,
    SUM(v.cantidad)                                AS unidades,
    ROUND(SUM(v.venta_neta_pen), 2)                AS ventas_pen,
    ROUND(SUM(v.margen_bruto_pen), 2)              AS margen_pen,
    ROUND(SUM(v.margen_bruto_pen)
          / NULLIF(SUM(v.venta_neta_pen), 0) * 100, 2) AS margen_pct,
    ROUND(SUM(v.venta_neta_pen)
          / NULLIF(COUNT(DISTINCT v.venta_id), 0), 2)  AS ticket_promedio_pen
FROM bi.fact_ventas v
JOIN bi.dim_tiempo t ON t.fecha = v.fecha
GROUP BY t.anio, t.mes, t.anio_mes, t.nombre_mes;

CREATE OR REPLACE VIEW bi.vw_kpi_categoria AS
SELECT
    p.categoria,
    COUNT(DISTINCT v.venta_id)                     AS ordenes,
    SUM(v.cantidad)                                AS unidades,
    ROUND(SUM(v.venta_neta_pen), 2)                AS ventas_pen,
    ROUND(SUM(v.margen_bruto_pen), 2)              AS margen_pen,
    ROUND(SUM(v.margen_bruto_pen)
          / NULLIF(SUM(v.venta_neta_pen), 0) * 100, 2) AS margen_pct,
    ROUND(SUM(v.venta_neta_pen)
          / SUM(SUM(v.venta_neta_pen)) OVER () * 100, 2) AS participacion_pct
FROM bi.fact_ventas v
JOIN bi.dim_producto p ON p.producto_key = v.producto_key
GROUP BY p.categoria;

CREATE OR REPLACE VIEW bi.vw_kpi_canal AS
SELECT
    c.canal,
    COUNT(DISTINCT v.venta_id)                     AS ordenes,
    ROUND(SUM(v.venta_neta_pen), 2)                AS ventas_pen,
    ROUND(SUM(v.margen_bruto_pen), 2)              AS margen_pen,
    ROUND(SUM(v.margen_bruto_pen)
          / NULLIF(SUM(v.venta_neta_pen), 0) * 100, 2) AS margen_pct,
    ROUND(SUM(v.venta_neta_pen)
          / SUM(SUM(v.venta_neta_pen)) OVER () * 100, 2) AS participacion_pct
FROM bi.fact_ventas v
JOIN bi.dim_canal c ON c.canal_key = v.canal_key
GROUP BY c.canal;

CREATE OR REPLACE VIEW bi.vw_kpi_departamento AS
SELECT
    g.departamento,
    COUNT(DISTINCT v.venta_id)                     AS ordenes,
    COUNT(DISTINCT v.cliente_key)                  AS clientes,
    ROUND(SUM(v.venta_neta_pen), 2)                AS ventas_pen,
    ROUND(SUM(v.margen_bruto_pen), 2)              AS margen_pen,
    ROUND(SUM(v.margen_bruto_pen)
          / NULLIF(SUM(v.venta_neta_pen), 0) * 100, 2) AS margen_pct,
    ROUND(SUM(v.venta_neta_pen)
          / SUM(SUM(v.venta_neta_pen)) OVER () * 100, 2) AS participacion_pct
FROM bi.fact_ventas v
JOIN bi.dim_geografia g ON g.geografia_key = v.geografia_key
GROUP BY g.departamento;

CREATE OR REPLACE VIEW bi.vw_cliente_ranking AS
SELECT
    c.cliente_id, c.nombre, c.segmento, c.departamento,
    COUNT(DISTINCT v.venta_id)                     AS ordenes,
    ROUND(SUM(v.venta_neta_pen), 2)                AS ventas_pen,
    ROUND(SUM(v.margen_bruto_pen), 2)              AS margen_pen,
    ROUND(SUM(v.margen_bruto_pen)
          / NULLIF(SUM(v.venta_neta_pen), 0) * 100, 2) AS margen_pct,
    RANK() OVER (ORDER BY SUM(v.venta_neta_pen) DESC) AS ranking,
    ROUND(SUM(v.venta_neta_pen)
          / SUM(SUM(v.venta_neta_pen)) OVER () * 100, 2) AS participacion_pct
FROM bi.fact_ventas v
JOIN bi.dim_cliente c ON c.cliente_key = v.cliente_key
GROUP BY c.cliente_id, c.nombre, c.segmento, c.departamento;

CREATE OR REPLACE VIEW bi.vw_presupuesto_area AS
WITH real AS (
    SELECT g.anio, g.area_key, SUM(g.monto_pen) AS real_pen
    FROM bi.fact_gastos g
    GROUP BY g.anio, g.area_key
), ppto AS (
    SELECT p.anio, p.area_key, SUM(p.presupuesto_pen) AS presupuesto_pen
    FROM bi.fact_presupuesto p
    GROUP BY p.anio, p.area_key
)
SELECT
    COALESCE(r.anio, p.anio)                         AS anio,
    a.area,
    ROUND(COALESCE(p.presupuesto_pen, 0), 2)         AS presupuesto_pen,
    ROUND(COALESCE(r.real_pen, 0), 2)                AS real_pen,
    ROUND(COALESCE(r.real_pen, 0) - COALESCE(p.presupuesto_pen, 0), 2) AS desviacion_pen,
    ROUND(COALESCE(r.real_pen, 0)
          / NULLIF(p.presupuesto_pen, 0) * 100, 2)   AS ejecucion_pct,
    CASE
        WHEN COALESCE(r.real_pen, 0) <= COALESCE(p.presupuesto_pen, 0)
            THEN 'Favorable'
        ELSE 'Desfavorable'
    END                                              AS calificacion
FROM real r
FULL OUTER JOIN ppto p ON p.anio = r.anio AND p.area_key = r.area_key
JOIN bi.dim_area a ON a.area_key = COALESCE(r.area_key, p.area_key);

CREATE OR REPLACE VIEW bi.vw_inventario_flujo AS
SELECT
    p.producto_id, p.nombre, p.categoria, p.tipo,
    COALESCE(SUM(CASE WHEN i.tipo_movimiento = 'Entrada' THEN i.cantidad END), 0) AS entradas,
    COALESCE(SUM(CASE WHEN i.tipo_movimiento = 'Salida'  THEN i.cantidad END), 0) AS salidas,
    COALESCE(SUM(CASE WHEN i.tipo_movimiento = 'Ajuste'  THEN i.cantidad END), 0) AS ajustes,
    COALESCE(SUM(i.cantidad), 0)                     AS balance_movimientos,
    ROUND(COALESCE(SUM(CASE WHEN i.tipo_movimiento = 'Salida'
                            THEN i.valor_movimiento_pen END), 0), 2) AS valor_salidas_pen,
    CASE
        WHEN p.tipo = 'Servicio' THEN 'No aplica: servicio'
        WHEN COALESCE(SUM(i.cantidad), 0) < 0 THEN 'Revisar: falta stock inicial'
        ELSE 'Balance no negativo (aparente)'
    END                                              AS situacion
FROM bi.dim_producto p
LEFT JOIN bi.fact_inventario i ON i.producto_key = p.producto_key
GROUP BY p.producto_id, p.nombre, p.categoria, p.tipo;

-- ============================================================================
-- 6. CONTROL DE CALIDAD DEL MODELO
-- ============================================================================
CREATE OR REPLACE VIEW bi.vw_control_modelo AS
SELECT 'Filas fact_ventas' AS control, COUNT(*)::text AS valor, '6500' AS esperado,
       CASE WHEN COUNT(*) = 6500 THEN 'OK' ELSE 'ERROR' END AS estado
FROM bi.fact_ventas
UNION ALL
SELECT 'Venta neta total', ROUND(SUM(venta_neta_pen), 2)::text, '40550916.45',
       CASE WHEN ABS(SUM(venta_neta_pen) - 40550916.45) <= 0.05 THEN 'OK' ELSE 'ERROR' END
FROM bi.fact_ventas
UNION ALL
SELECT 'Margen bruto total', ROUND(SUM(margen_bruto_pen), 2)::text, '14007125.30',
       CASE WHEN ABS(SUM(margen_bruto_pen) - 14007125.30) <= 0.05 THEN 'OK' ELSE 'ERROR' END
FROM bi.fact_ventas
UNION ALL
SELECT 'Clientes en dimensión', COUNT(*)::text, '80',
       CASE WHEN COUNT(*) = 80 THEN 'OK' ELSE 'ERROR' END
FROM bi.dim_cliente
UNION ALL
SELECT 'Productos en dimensión', COUNT(*)::text, '24',
       CASE WHEN COUNT(*) = 24 THEN 'OK' ELSE 'ERROR' END
FROM bi.dim_producto
UNION ALL
SELECT 'Filas fact_presupuesto', COUNT(*)::text, '700',
       CASE WHEN COUNT(*) = 700 THEN 'OK' ELSE 'ERROR' END
FROM bi.fact_presupuesto
UNION ALL
SELECT 'Filas fact_gastos', COUNT(*)::text, '700',
       CASE WHEN COUNT(*) = 700 THEN 'OK' ELSE 'ERROR' END
FROM bi.fact_gastos
UNION ALL
SELECT 'Filas fact_inventario', COUNT(*)::text, '1800',
       CASE WHEN COUNT(*) = 1800 THEN 'OK' ELSE 'ERROR' END
FROM bi.fact_inventario
UNION ALL
SELECT 'Fechas de hechos sin dimensión', COUNT(*)::text, '0',
       CASE WHEN COUNT(*) = 0 THEN 'OK' ELSE 'ERROR' END
FROM (
    SELECT fecha FROM bi.fact_ventas
    UNION SELECT fecha FROM bi.fact_gastos
    UNION SELECT fecha FROM bi.fact_inventario
    UNION SELECT fecha FROM bi.fact_presupuesto
) f
LEFT JOIN bi.dim_tiempo t USING (fecha)
WHERE t.fecha IS NULL
UNION ALL
SELECT 'Ventas sin cliente', COUNT(*)::text, '0',
       CASE WHEN COUNT(*) = 0 THEN 'OK' ELSE 'ERROR' END
FROM bi.fact_ventas v
LEFT JOIN bi.dim_cliente c USING (cliente_key)
WHERE c.cliente_key IS NULL
UNION ALL
SELECT 'Ventas sin producto', COUNT(*)::text, '0',
       CASE WHEN COUNT(*) = 0 THEN 'OK' ELSE 'ERROR' END
FROM bi.fact_ventas v
LEFT JOIN bi.dim_producto p USING (producto_key)
WHERE p.producto_key IS NULL
UNION ALL
SELECT 'Duplicados venta + línea', COUNT(*)::text, '0',
       CASE WHEN COUNT(*) = 0 THEN 'OK' ELSE 'ERROR' END
FROM (
    SELECT venta_id, linea FROM bi.fact_ventas
    GROUP BY venta_id, linea HAVING COUNT(*) > 1
) d;

-- ============================================================================
-- 7. SEGURIDAD A NIVEL DE FILA (DEMOSTRACIÓN)
-- ============================================================================
CREATE TABLE bi.seguridad_usuario (
    email        text PRIMARY KEY,
    rol          text NOT NULL,
    departamento text,
    activo       boolean NOT NULL DEFAULT true
);

INSERT INTO bi.seguridad_usuario (email, rol, departamento, activo) VALUES
    ('gerencia@example.com',        'Gerencia',        NULL,       true),
    ('finanzas@example.com',        'Finanzas',        NULL,       true),
    ('analista.lima@example.com',   'Comercial',       'Lima',     true),
    ('analista.arequipa@example.com','Comercial',      'Arequipa', true);

ALTER TABLE bi.dim_cliente ENABLE ROW LEVEL SECURITY;

CREATE POLICY cliente_por_departamento ON bi.dim_cliente
    FOR SELECT
    USING (
        EXISTS (
            SELECT 1
            FROM bi.seguridad_usuario s
            WHERE s.email = current_setting('app.usuario_email', true)
              AND s.activo
              AND (s.departamento IS NULL OR s.departamento = dim_cliente.departamento)
        )
    );

-- Nota: un superusuario de PostgreSQL omite RLS. Para probar la política,
-- ejecuta con un rol no superusuario o aplica la misma lógica en Power BI.
-- En el modelo semántico, el filtro de dim_cliente se propaga a fact_ventas.

-- ============================================================================
-- 8. CONSULTAS DE VALIDACIÓN Y DASHBOARD
-- ============================================================================
-- Q1. Control del modelo: todas las filas deben decir OK.
SELECT * FROM bi.vw_control_modelo ORDER BY control;

-- Q2. Evolución mensual.
SELECT anio_mes, ordenes, clientes, unidades, ventas_pen, margen_pen, margen_pct,
       ticket_promedio_pen
FROM bi.vw_ventas_mes
ORDER BY anio_mes;

-- Q3. Categoría.
SELECT * FROM bi.vw_kpi_categoria ORDER BY ventas_pen DESC;

-- Q4. Canal.
SELECT * FROM bi.vw_kpi_canal ORDER BY ventas_pen DESC;

-- Q5. Departamento.
SELECT * FROM bi.vw_kpi_departamento ORDER BY ventas_pen DESC;

-- Q6. Top 20 clientes.
SELECT * FROM bi.vw_cliente_ranking ORDER BY ranking LIMIT 20;

-- Q7. Presupuesto vs. real por año y área.
SELECT * FROM bi.vw_presupuesto_area ORDER BY anio, real_pen DESC;

-- Q8. Inventario: balance de movimientos, no stock real.
SELECT * FROM bi.vw_inventario_flujo
WHERE tipo = 'Físico'
ORDER BY valor_salidas_pen DESC;

-- Q9. Prueba de RLS (ejecutar con un rol no superusuario).
-- SET app.usuario_email = 'analista.lima@example.com';
-- SELECT departamento, COUNT(*) FROM bi.dim_cliente GROUP BY departamento;
-- RESET app.usuario_email;

ANALYZE bi.dim_tiempo;
ANALYZE bi.dim_cliente;
ANALYZE bi.dim_producto;
ANALYZE bi.fact_ventas;
ANALYZE bi.fact_gastos;
ANALYZE bi.fact_presupuesto;
ANALYZE bi.fact_inventario;
