-- ============================================================================
-- PROYECTO 01 · ANÁLISIS COMERCIAL Y DE VENTAS
-- Andes Retail Perú S.A.C. · PostgreSQL 15+
-- ----------------------------------------------------------------------------
-- Objetivo:
--   1. Medir evolución anual y mensual de ventas, margen y ticket.
--   2. Comparar enero-noviembre 2025 vs 2026 (periodos comparables).
--   3. Analizar canal, categoría, departamento, vendedor y concentración.
--   4. Verificar calidad e integridad de los datos.
--
-- Ejecución, desde la raíz del repositorio:
--   psql -U postgres -d bootcamp -f proyectos/01-analisis-comercial/sql/analisis_comercial.sql
--
-- Requisitos:
--   - PostgreSQL 15+.
--   - CSV en datasets/raw/.
--   - Permiso para crear el esquema com.
--
-- Adaptaciones:
--   SQL Server: cambiar \copy por BULK INSERT; DATE_TRUNC -> DATETRUNC;
--               LIMIT -> TOP; usar DECIMAL en lugar de numeric si se prefiere.
--   MySQL 8:    LOAD DATA INFILE; DATE_TRUNC -> DATE_FORMAT; no usar FULL JOIN.
-- ============================================================================

\set ON_ERROR_STOP on
SET client_encoding = 'UTF8';
SET search_path TO public;

DROP SCHEMA IF EXISTS com CASCADE;
CREATE SCHEMA com;
COMMENT ON SCHEMA com IS 'Proyecto 01: capa analítica comercial';

-- ----------------------------------------------------------------------------
-- 1. STAGING
-- ----------------------------------------------------------------------------
CREATE TABLE com.ventas_raw (
    venta_id            text,
    linea               integer,
    fecha               date,
    cliente_id          text,
    producto_id         text,
    vendedor_id         text,
    canal               text,
    cantidad            integer,
    precio_unitario_pen numeric(12,2),
    descuento_pct       numeric(6,4),
    costo_unitario_pen  numeric(12,2),
    venta_neta_pen      numeric(14,2),
    costo_total_pen     numeric(14,2),
    margen_bruto_pen    numeric(14,2)
);

CREATE TABLE com.clientes_raw (
    cliente_id        text,
    nombre            text,
    segmento          text,
    ciudad            text,
    departamento      text,
    fecha_alta        date,
    canal_adquisicion text,
    email             text,
    telefono          text
);

CREATE TABLE com.productos_raw (
    producto_id        text,
    nombre             text,
    categoria          text,
    subcategoria       text,
    precio_lista_pen   numeric(12,2),
    costo_unitario_pen numeric(12,2),
    activo             text,
    proveedor_id       text
);

CREATE TABLE com.vendedores_raw (
    vendedor_id   text,
    nombre        text,
    zona          text,
    fecha_ingreso date
);

\copy com.ventas_raw (venta_id, linea, fecha, cliente_id, producto_id, vendedor_id, canal, cantidad, precio_unitario_pen, descuento_pct, costo_unitario_pen, venta_neta_pen, costo_total_pen, margen_bruto_pen) FROM 'datasets/raw/ventas.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy com.clientes_raw (cliente_id, nombre, segmento, ciudad, departamento, fecha_alta, canal_adquisicion, email, telefono) FROM 'datasets/raw/clientes.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy com.productos_raw (producto_id, nombre, categoria, subcategoria, precio_lista_pen, costo_unitario_pen, activo, proveedor_id) FROM 'datasets/raw/productos.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy com.vendedores_raw (vendedor_id, nombre, zona, fecha_ingreso) FROM 'datasets/raw/vendedores.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

CREATE INDEX idx_com_ventas_fecha    ON com.ventas_raw (fecha);
CREATE INDEX idx_com_ventas_cliente  ON com.ventas_raw (cliente_id);
CREATE INDEX idx_com_ventas_producto ON com.ventas_raw (producto_id);
CREATE INDEX idx_com_ventas_canal    ON com.ventas_raw (canal);

-- ----------------------------------------------------------------------------
-- 2. CAPA TIPADA
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW com.venta AS
SELECT
    v.venta_id,
    v.linea,
    v.fecha,
    date_trunc('month', v.fecha)::date             AS periodo,
    EXTRACT(YEAR  FROM v.fecha)::integer            AS anio,
    EXTRACT(MONTH FROM v.fecha)::integer            AS mes,
    v.cliente_id,
    c.nombre                                        AS cliente,
    c.segmento,
    c.departamento,
    c.canal_adquisicion,
    v.producto_id,
    p.nombre                                        AS producto,
    p.categoria,
    p.subcategoria,
    v.vendedor_id,
    vd.nombre                                       AS vendedor,
    vd.zona                                         AS zona_vendedor,
    v.canal,
    v.cantidad,
    v.precio_unitario_pen,
    v.descuento_pct,
    v.costo_unitario_pen,
    v.venta_neta_pen,
    v.costo_total_pen,
    v.margen_bruto_pen,
    ROUND(v.cantidad * v.precio_unitario_pen, 2)    AS venta_bruta_pen,
    ROUND(v.cantidad * v.precio_unitario_pen
          - v.venta_neta_pen, 2)                    AS descuento_pen,
    ROUND(v.margen_bruto_pen
          / NULLIF(v.venta_neta_pen, 0) * 100, 2)   AS margen_bruto_pct
FROM com.ventas_raw v
LEFT JOIN com.clientes_raw  c  USING (cliente_id)
LEFT JOIN com.productos_raw p  USING (producto_id)
LEFT JOIN com.vendedores_raw vd USING (vendedor_id);

COMMENT ON VIEW com.venta IS
'Granularidad: línea de venta (venta_id + linea). venta_neta_pen ya tiene descuento aplicado.';

-- ----------------------------------------------------------------------------
-- 3. KPIs ANUALES
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW com.kpi_anual AS
SELECT
    anio,
    COUNT(DISTINCT venta_id)                         AS ordenes,
    COUNT(*)                                         AS lineas,
    COUNT(DISTINCT cliente_id)                       AS clientes_activos,
    SUM(cantidad)                                    AS unidades,
    ROUND(SUM(venta_neta_pen), 2)                    AS ventas_pen,
    ROUND(SUM(margen_bruto_pen), 2)                  AS margen_pen,
    ROUND(SUM(venta_neta_pen)
          / NULLIF(COUNT(DISTINCT venta_id), 0), 2)  AS ticket_promedio_pen,
    ROUND(SUM(margen_bruto_pen)
          / NULLIF(SUM(venta_neta_pen), 0) * 100, 2) AS margen_pct,
    ROUND(AVG(descuento_pct) * 100, 2)               AS descuento_promedio_pct,
    ROUND(SUM(venta_neta_pen)
          / NULLIF(COUNT(DISTINCT cliente_id), 0), 2) AS venta_promedio_cliente_pen
FROM com.venta
GROUP BY anio
ORDER BY anio;

-- Comparación justa: enero a noviembre de cada año.
CREATE OR REPLACE VIEW com.kpi_ytd AS
SELECT
    anio,
    COUNT(DISTINCT venta_id)                         AS ordenes,
    COUNT(DISTINCT cliente_id)                       AS clientes_activos,
    ROUND(SUM(venta_neta_pen), 2)                    AS ventas_pen,
    ROUND(SUM(margen_bruto_pen), 2)                  AS margen_pen,
    ROUND(SUM(margen_bruto_pen)
          / NULLIF(SUM(venta_neta_pen), 0) * 100, 2) AS margen_pct,
    ROUND(SUM(venta_neta_pen)
          / NULLIF(COUNT(DISTINCT venta_id), 0), 2)  AS ticket_promedio_pen
FROM com.venta
WHERE mes <= 11
GROUP BY anio
ORDER BY anio;

CREATE OR REPLACE VIEW com.yoy_ytd AS
WITH y AS (
    SELECT * FROM com.kpi_ytd
)
SELECT
    a.anio,
    a.ventas_pen,
    b.ventas_pen                                      AS ventas_anio_anterior_pen,
    ROUND((a.ventas_pen - b.ventas_pen)
          / NULLIF(b.ventas_pen, 0) * 100, 2)         AS variacion_ventas_pct,
    a.margen_pen,
    b.margen_pen                                      AS margen_anio_anterior_pen,
    ROUND((a.margen_pen - b.margen_pen)
          / NULLIF(b.margen_pen, 0) * 100, 2)         AS variacion_margen_pct,
    a.margen_pct,
    b.margen_pct                                      AS margen_anio_anterior_pct,
    ROUND(a.margen_pct - b.margen_pct, 2)             AS variacion_margen_pp
FROM y a
LEFT JOIN y b ON a.anio = b.anio + 1
ORDER BY a.anio;

-- ----------------------------------------------------------------------------
-- 4. SERIE MENSUAL
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW com.kpi_mensual AS
SELECT
    periodo,
    anio,
    mes,
    COUNT(DISTINCT venta_id)                         AS ordenes,
    COUNT(DISTINCT cliente_id)                       AS clientes_activos,
    SUM(cantidad)                                    AS unidades,
    ROUND(SUM(venta_neta_pen), 2)                    AS ventas_pen,
    ROUND(SUM(margen_bruto_pen), 2)                  AS margen_pen,
    ROUND(SUM(margen_bruto_pen)
          / NULLIF(SUM(venta_neta_pen), 0) * 100, 2) AS margen_pct,
    ROUND(SUM(venta_neta_pen)
          / NULLIF(COUNT(DISTINCT venta_id), 0), 2)  AS ticket_promedio_pen,
    ROUND(SUM(venta_neta_pen)
          - LAG(SUM(venta_neta_pen), 12) OVER (ORDER BY periodo), 2) AS variacion_yoy_pen,
    ROUND((SUM(venta_neta_pen)
          - LAG(SUM(venta_neta_pen), 12) OVER (ORDER BY periodo))
          / NULLIF(LAG(SUM(venta_neta_pen), 12) OVER (ORDER BY periodo), 0) * 100, 2) AS variacion_yoy_pct
FROM com.venta
GROUP BY periodo, anio, mes
ORDER BY periodo;

-- ----------------------------------------------------------------------------
-- 5. DIMENSIONES DE ANÁLISIS
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW com.kpi_canal AS
SELECT
    canal,
    COUNT(DISTINCT venta_id)                         AS ordenes,
    COUNT(DISTINCT cliente_id)                       AS clientes,
    ROUND(SUM(venta_neta_pen), 2)                    AS ventas_pen,
    ROUND(SUM(margen_bruto_pen), 2)                  AS margen_pen,
    ROUND(SUM(margen_bruto_pen)
          / NULLIF(SUM(venta_neta_pen), 0) * 100, 2) AS margen_pct,
    ROUND(SUM(venta_neta_pen)
          / NULLIF(COUNT(DISTINCT venta_id), 0), 2)  AS ticket_promedio_pen,
    ROUND(SUM(venta_neta_pen)
          / SUM(SUM(venta_neta_pen)) OVER () * 100, 2) AS participacion_ventas_pct
FROM com.venta
GROUP BY canal
ORDER BY ventas_pen DESC;

CREATE OR REPLACE VIEW com.kpi_categoria AS
SELECT
    anio,
    categoria,
    COUNT(DISTINCT venta_id)                         AS ordenes,
    SUM(cantidad)                                    AS unidades,
    ROUND(SUM(venta_neta_pen), 2)                    AS ventas_pen,
    ROUND(SUM(margen_bruto_pen), 2)                  AS margen_pen,
    ROUND(SUM(margen_bruto_pen)
          / NULLIF(SUM(venta_neta_pen), 0) * 100, 2) AS margen_pct,
    ROUND(SUM(venta_neta_pen)
          / SUM(SUM(venta_neta_pen)) OVER (PARTITION BY anio) * 100, 2) AS participacion_ventas_pct,
    ROUND(SUM(margen_bruto_pen)
          / SUM(SUM(margen_bruto_pen)) OVER (PARTITION BY anio) * 100, 2) AS participacion_margen_pct
FROM com.venta
GROUP BY anio, categoria
ORDER BY anio, ventas_pen DESC;

CREATE OR REPLACE VIEW com.kpi_departamento AS
SELECT
    anio,
    departamento,
    COUNT(DISTINCT cliente_id)                       AS clientes,
    COUNT(DISTINCT venta_id)                         AS ordenes,
    ROUND(SUM(venta_neta_pen), 2)                    AS ventas_pen,
    ROUND(SUM(margen_bruto_pen), 2)                  AS margen_pen,
    ROUND(SUM(margen_bruto_pen)
          / NULLIF(SUM(venta_neta_pen), 0) * 100, 2) AS margen_pct,
    ROUND(SUM(venta_neta_pen)
          / SUM(SUM(venta_neta_pen)) OVER (PARTITION BY anio) * 100, 2) AS participacion_pct
FROM com.venta
GROUP BY anio, departamento
ORDER BY anio, ventas_pen DESC;

CREATE OR REPLACE VIEW com.kpi_vendedor AS
SELECT
    anio,
    vendedor_id,
    vendedor,
    zona_vendedor,
    COUNT(DISTINCT venta_id)                         AS ordenes,
    COUNT(DISTINCT cliente_id)                       AS clientes,
    ROUND(SUM(venta_neta_pen), 2)                    AS ventas_pen,
    ROUND(SUM(margen_bruto_pen), 2)                  AS margen_pen,
    ROUND(SUM(margen_bruto_pen)
          / NULLIF(SUM(venta_neta_pen), 0) * 100, 2) AS margen_pct,
    ROUND(SUM(venta_neta_pen)
          / NULLIF(COUNT(DISTINCT venta_id), 0), 2)  AS ticket_promedio_pen
FROM com.venta
GROUP BY anio, vendedor_id, vendedor, zona_vendedor
ORDER BY anio, ventas_pen DESC;

CREATE OR REPLACE VIEW com.top_clientes AS
WITH base AS (
    SELECT
        anio,
        cliente_id,
        cliente,
        segmento,
        departamento,
        COUNT(DISTINCT venta_id) AS ordenes,
        SUM(venta_neta_pen)       AS ventas_pen,
        SUM(margen_bruto_pen)     AS margen_pen
    FROM com.venta
    GROUP BY anio, cliente_id, cliente, segmento, departamento
)
SELECT
    *,
    RANK() OVER (PARTITION BY anio ORDER BY ventas_pen DESC) AS ranking,
    ROUND(ventas_pen / SUM(ventas_pen) OVER (PARTITION BY anio) * 100, 2) AS participacion_ventas_pct,
    ROUND(SUM(ventas_pen) OVER (PARTITION BY anio ORDER BY ventas_pen DESC
                                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
          / SUM(ventas_pen) OVER (PARTITION BY anio) * 100, 2) AS participacion_acumulada_pct
FROM base;

-- ----------------------------------------------------------------------------
-- 6. CALIDAD DE DATOS
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW com.calidad_datos AS
SELECT 'Duplicados venta_id + linea' AS control, COUNT(*)::bigint AS incidencias, 'Crítico' AS severidad
FROM (SELECT venta_id, linea FROM com.ventas_raw GROUP BY 1,2 HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'Venta neta negativa', COUNT(*), 'Crítico' FROM com.ventas_raw WHERE venta_neta_pen < 0
UNION ALL
SELECT 'Margen mayor que venta neta', COUNT(*), 'Alto' FROM com.ventas_raw WHERE margen_bruto_pen > venta_neta_pen
UNION ALL
SELECT 'Cliente sin maestro', COUNT(*), 'Alto'
FROM com.ventas_raw v LEFT JOIN com.clientes_raw c USING (cliente_id) WHERE c.cliente_id IS NULL
UNION ALL
SELECT 'Producto sin maestro', COUNT(*), 'Alto'
FROM com.ventas_raw v LEFT JOIN com.productos_raw p USING (producto_id) WHERE p.producto_id IS NULL
UNION ALL
SELECT 'Descuento fuera de [0, 30] %', COUNT(*), 'Medio'
FROM com.ventas_raw WHERE descuento_pct < 0 OR descuento_pct > 0.30
UNION ALL
SELECT 'Fecha fuera del periodo', COUNT(*), 'Medio'
FROM com.ventas_raw WHERE fecha < DATE '2024-01-01' OR fecha > DATE '2026-11-30';

-- Control de reconciliación con los totales publicados.
CREATE OR REPLACE VIEW com.control_cifras AS
SELECT 'Ventas netas' AS control, ROUND(SUM(venta_neta_pen), 2) AS valor FROM com.ventas_raw
UNION ALL
SELECT 'Margen bruto', ROUND(SUM(margen_bruto_pen), 2) FROM com.ventas_raw;

-- ----------------------------------------------------------------------------
-- 7. CONSULTAS DE DASHBOARD
-- ----------------------------------------------------------------------------
-- Q1. Evolución anual.
SELECT * FROM com.kpi_anual;

-- Q2. Comparación YTD (enero-noviembre).
SELECT * FROM com.yoy_ytd WHERE anio IN (2025, 2026);

-- Q3. Serie mensual 2026.
SELECT periodo, ventas_pen, margen_pen, margen_pct, ticket_promedio_pen, variacion_yoy_pct
FROM com.kpi_mensual
WHERE anio = 2026
ORDER BY periodo;

-- Q4. Canales.
SELECT * FROM com.kpi_canal;

-- Q5. Categorías 2026.
SELECT categoria, ventas_pen, margen_pen, margen_pct, participacion_ventas_pct
FROM com.kpi_categoria
WHERE anio = 2026
ORDER BY ventas_pen DESC;

-- Q6. Top 10 clientes 2026 y concentración.
SELECT ranking, cliente, segmento, departamento, ventas_pen, margen_pen, participacion_acumulada_pct
FROM com.top_clientes
WHERE anio = 2026 AND ranking <= 10
ORDER BY ranking;

-- Q7. Vendedores 2026.
SELECT * FROM com.kpi_vendedor WHERE anio = 2026 ORDER BY ventas_pen DESC;

-- Q8. Variación por categoría YTD 2025 vs 2026.
WITH y AS (
    SELECT categoria, anio, SUM(venta_neta_pen) AS ventas
    FROM com.venta
    WHERE mes <= 11 AND anio IN (2025, 2026)
    GROUP BY categoria, anio
)
SELECT
    COALESCE(a.categoria, b.categoria) AS categoria,
    ROUND(COALESCE(b.ventas, 0), 2)    AS ventas_2026,
    ROUND(COALESCE(a.ventas, 0), 2)    AS ventas_2025,
    ROUND(COALESCE(b.ventas, 0) - COALESCE(a.ventas, 0), 2) AS variacion_pen,
    ROUND((COALESCE(b.ventas, 0) - COALESCE(a.ventas, 0))
          / NULLIF(a.ventas, 0) * 100, 2) AS variacion_pct
FROM (SELECT * FROM y WHERE anio = 2025) a
FULL OUTER JOIN (SELECT * FROM y WHERE anio = 2026) b USING (categoria)
ORDER BY variacion_pen;

-- Q9. Calidad.
SELECT * FROM com.calidad_datos ORDER BY severidad, control;

-- Q10. Reconciliación.
SELECT * FROM com.control_cifras;
