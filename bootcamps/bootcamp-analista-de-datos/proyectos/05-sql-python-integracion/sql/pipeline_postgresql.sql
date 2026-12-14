-- ============================================================================
-- PROYECTO 05 · PIPELINE SQL PARA POSTGRESQL (PRODUCCIÓN)
-- Andes Retail Perú S.A.C. · PostgreSQL 15+
-- ----------------------------------------------------------------------------
-- Este script representa la fase de load + transform de producción.
-- El pipeline Python (python/pipeline.py) hace extract + validate y puede
-- ejecutar la versión SQLite para demo local.
--
-- Ejecución, desde la raíz del repositorio:
--   psql -U postgres -d bootcamp -f proyectos/05-sql-python-integracion/sql/pipeline_postgresql.sql
--
-- Idempotencia: recrea el esquema intg en cada ejecución.
-- ============================================================================

\set ON_ERROR_STOP on
SET client_encoding = 'UTF8';
SET search_path TO public;

DROP SCHEMA IF EXISTS intg CASCADE;
CREATE SCHEMA intg;
COMMENT ON SCHEMA intg IS 'Proyecto 05: integración SQL + Python';

-- ----------------------------------------------------------------------------
-- 1. STAGING
-- ----------------------------------------------------------------------------
CREATE TABLE intg.ventas (
    venta_id            text NOT NULL,
    linea               integer NOT NULL,
    fecha               date NOT NULL,
    cliente_id          text NOT NULL,
    producto_id         text NOT NULL,
    vendedor_id         text,
    canal               text,
    cantidad            integer NOT NULL CHECK (cantidad > 0),
    precio_unitario_pen numeric(12,2) NOT NULL CHECK (precio_unitario_pen >= 0),
    descuento_pct       numeric(6,4) NOT NULL CHECK (descuento_pct BETWEEN 0 AND 0.30),
    costo_unitario_pen  numeric(12,2) NOT NULL CHECK (costo_unitario_pen >= 0),
    venta_neta_pen      numeric(14,2) NOT NULL CHECK (venta_neta_pen >= 0),
    costo_total_pen     numeric(14,2) NOT NULL CHECK (costo_total_pen >= 0),
    margen_bruto_pen    numeric(14,2) NOT NULL,
    PRIMARY KEY (venta_id, linea)
);

CREATE TABLE intg.clientes (
    cliente_id        text PRIMARY KEY,
    nombre            text,
    segmento          text,
    ciudad            text,
    departamento      text,
    fecha_alta        date,
    canal_adquisicion text,
    email             text,
    telefono          text
);

CREATE TABLE intg.productos (
    producto_id        text PRIMARY KEY,
    nombre             text,
    categoria          text,
    subcategoria       text,
    precio_lista_pen   numeric(12,2),
    costo_unitario_pen numeric(12,2),
    activo             text,
    proveedor_id       text
);

\copy intg.ventas (venta_id, linea, fecha, cliente_id, producto_id, vendedor_id, canal, cantidad, precio_unitario_pen, descuento_pct, costo_unitario_pen, venta_neta_pen, costo_total_pen, margen_bruto_pen) FROM 'datasets/raw/ventas.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy intg.clientes (cliente_id, nombre, segmento, ciudad, departamento, fecha_alta, canal_adquisicion, email, telefono) FROM 'datasets/raw/clientes.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy intg.productos (producto_id, nombre, categoria, subcategoria, precio_lista_pen, costo_unitario_pen, activo, proveedor_id) FROM 'datasets/raw/productos.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

CREATE INDEX idx_intg_ventas_fecha    ON intg.ventas (fecha);
CREATE INDEX idx_intg_ventas_cliente  ON intg.ventas (cliente_id);
CREATE INDEX idx_intg_ventas_producto ON intg.ventas (producto_id);

-- ----------------------------------------------------------------------------
-- 2. VALIDACIÓN
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW intg.control_calidad AS
SELECT 'Filas de ventas' AS control, COUNT(*)::numeric AS valor, '6500' AS esperado,
       CASE WHEN COUNT(*) = 6500 THEN 'OK' ELSE 'ERROR' END AS estado
FROM intg.ventas
UNION ALL
SELECT 'Venta neta total', ROUND(SUM(venta_neta_pen), 2), '40550916.45',
       CASE WHEN ABS(SUM(venta_neta_pen) - 40550916.45) <= 0.05 THEN 'OK' ELSE 'ERROR' END
FROM intg.ventas
UNION ALL
SELECT 'Margen bruto total', ROUND(SUM(margen_bruto_pen), 2), '14007125.30',
       CASE WHEN ABS(SUM(margen_bruto_pen) - 14007125.30) <= 0.05 THEN 'OK' ELSE 'ERROR' END
FROM intg.ventas
UNION ALL
SELECT 'Clientes sin maestro', COUNT(*)::numeric, '0',
       CASE WHEN COUNT(*) = 0 THEN 'OK' ELSE 'ERROR' END
FROM intg.ventas v LEFT JOIN intg.clientes c USING (cliente_id)
WHERE c.cliente_id IS NULL
UNION ALL
SELECT 'Productos sin maestro', COUNT(*)::numeric, '0',
       CASE WHEN COUNT(*) = 0 THEN 'OK' ELSE 'ERROR' END
FROM intg.ventas v LEFT JOIN intg.productos p USING (producto_id)
WHERE p.producto_id IS NULL
UNION ALL
SELECT 'Margen mayor que venta neta', COUNT(*)::numeric, '0',
       CASE WHEN COUNT(*) = 0 THEN 'OK' ELSE 'ERROR' END
FROM intg.ventas WHERE margen_bruto_pen > venta_neta_pen;

-- ----------------------------------------------------------------------------
-- 3. MARTS
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW intg.kpi_mensual AS
SELECT
    date_trunc('month', fecha)::date             AS periodo,
    COUNT(DISTINCT venta_id)                     AS ordenes,
    COUNT(DISTINCT cliente_id)                   AS clientes,
    SUM(cantidad)                                AS unidades,
    ROUND(SUM(venta_neta_pen), 2)                AS ventas_pen,
    ROUND(SUM(margen_bruto_pen), 2)              AS margen_pen,
    ROUND(SUM(margen_bruto_pen)
          / NULLIF(SUM(venta_neta_pen), 0) * 100, 2) AS margen_pct,
    ROUND(SUM(venta_neta_pen)
          / NULLIF(COUNT(DISTINCT venta_id), 0), 2)  AS ticket_promedio_pen
FROM intg.ventas
GROUP BY date_trunc('month', fecha)::date
ORDER BY periodo;

CREATE OR REPLACE VIEW intg.kpi_categoria AS
SELECT
    p.categoria,
    COUNT(DISTINCT v.venta_id)                   AS ordenes,
    SUM(v.cantidad)                              AS unidades,
    ROUND(SUM(v.venta_neta_pen), 2)              AS ventas_pen,
    ROUND(SUM(v.margen_bruto_pen), 2)            AS margen_pen,
    ROUND(SUM(v.margen_bruto_pen)
          / NULLIF(SUM(v.venta_neta_pen), 0) * 100, 2) AS margen_pct,
    ROUND(SUM(v.venta_neta_pen)
          / SUM(SUM(v.venta_neta_pen)) OVER () * 100, 2) AS participacion_pct
FROM intg.ventas v
JOIN intg.productos p USING (producto_id)
GROUP BY p.categoria
ORDER BY ventas_pen DESC;

CREATE OR REPLACE VIEW intg.kpi_cliente AS
SELECT
    v.cliente_id,
    c.segmento,
    c.departamento,
    COUNT(DISTINCT v.venta_id)                   AS ordenes,
    ROUND(SUM(v.venta_neta_pen), 2)              AS ventas_pen,
    ROUND(SUM(v.margen_bruto_pen), 2)            AS margen_pen,
    ROUND(SUM(v.margen_bruto_pen)
          / NULLIF(SUM(v.venta_neta_pen), 0) * 100, 2) AS margen_pct,
    RANK() OVER (ORDER BY SUM(v.venta_neta_pen) DESC) AS ranking_ventas
FROM intg.ventas v
JOIN intg.clientes c USING (cliente_id)
GROUP BY v.cliente_id, c.segmento, c.departamento;

-- ----------------------------------------------------------------------------
-- 4. CONSULTAS DE ENTREGA
-- ----------------------------------------------------------------------------
-- Validación: todas las filas deben decir OK.
SELECT * FROM intg.control_calidad ORDER BY control;

-- Marts.
SELECT * FROM intg.kpi_mensual ORDER BY periodo;
SELECT * FROM intg.kpi_categoria ORDER BY ventas_pen DESC;
SELECT * FROM intg.kpi_cliente ORDER BY ranking_ventas LIMIT 20;

-- Serie para tablero.
SELECT periodo, ventas_pen, margen_pen, margen_pct
FROM intg.kpi_mensual
ORDER BY periodo;
