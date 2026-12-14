-- ============================================================================
-- PROYECTO 04 · ANÁLISIS OPERATIVO E INVENTARIOS
-- Andes Retail Perú S.A.C. · PostgreSQL 15+
-- ----------------------------------------------------------------------------
-- Objetivo:
--   1. Analizar entradas, salidas y ajustes por producto, categoría y almacén.
--   2. Calcular el balance de movimientos (NO es stock real: falta apertura).
--   3. Clasificar el consumo por valor (ABC).
--   4. Estimar punto de reorden con lead time y demanda diaria.
--   5. Detectar problemas de calidad: servicios con inventario, balances
--      negativos, ajustes y costos inconsistentes.
--
-- Ejecución, desde la raíz del repositorio:
--   psql -U postgres -d bootcamp -f proyectos/04-analisis-operativo-inventarios/sql/analisis_inventarios.sql
--
-- Advertencia: sin stock inicial no se puede calcular inventario ni rotación.
-- ============================================================================

\set ON_ERROR_STOP on
SET client_encoding = 'UTF8';
SET search_path TO public;

DROP SCHEMA IF EXISTS ops CASCADE;
CREATE SCHEMA ops;
COMMENT ON SCHEMA ops IS 'Proyecto 04: operaciones, movimientos e inventario';

-- ----------------------------------------------------------------------------
-- 1. STAGING
-- ----------------------------------------------------------------------------
CREATE TABLE ops.productos_raw (
    producto_id        text,
    nombre             text,
    categoria          text,
    subcategoria       text,
    precio_lista_pen   numeric(12,2),
    costo_unitario_pen numeric(12,2),
    activo             text,
    proveedor_id       text
);

CREATE TABLE ops.proveedores_raw (
    proveedor_id   text,
    razon_social   text,
    categoria      text,
    lead_time_dias integer,
    activo         text
);

CREATE TABLE ops.inventario_raw (
    movimiento_id       text,
    fecha               date,
    producto_id         text,
    almacen             text,
    tipo_movimiento     text,
    cantidad            integer,
    costo_unitario_pen  numeric(12,2),
    proveedor_id        text,
    documento           text
);

\copy ops.productos_raw (producto_id, nombre, categoria, subcategoria, precio_lista_pen, costo_unitario_pen, activo, proveedor_id) FROM 'datasets/raw/productos.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy ops.proveedores_raw (proveedor_id, razon_social, categoria, lead_time_dias, activo) FROM 'datasets/raw/proveedores.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy ops.inventario_raw (movimiento_id, fecha, producto_id, almacen, tipo_movimiento, cantidad, costo_unitario_pen, proveedor_id, documento) FROM 'datasets/raw/inventario_movimientos.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

CREATE INDEX idx_ops_inv_producto ON ops.inventario_raw (producto_id);
CREATE INDEX idx_ops_inv_fecha    ON ops.inventario_raw (fecha);
CREATE INDEX idx_ops_inv_almacen  ON ops.inventario_raw (almacen);

-- ----------------------------------------------------------------------------
-- 2. VISTA DE MOVIMIENTOS
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW ops.movimiento AS
SELECT
    i.movimiento_id,
    i.fecha,
    EXTRACT(YEAR FROM i.fecha)::integer          AS anio,
    i.producto_id,
    p.nombre                                      AS producto,
    p.categoria,
    p.subcategoria,
    p.proveedor_id                                AS proveedor_producto,
    i.proveedor_id,
    pr.razon_social                               AS proveedor,
    pr.lead_time_dias,
    i.almacen,
    i.tipo_movimiento,
    i.cantidad,
    i.costo_unitario_pen,
    ROUND(i.cantidad * i.costo_unitario_pen, 2)   AS valor_movimiento_pen,
    i.documento
FROM ops.inventario_raw i
LEFT JOIN ops.productos_raw p USING (producto_id)
LEFT JOIN ops.proveedores_raw pr ON pr.proveedor_id = p.proveedor_id;

COMMENT ON VIEW ops.movimiento IS
'Movimiento individual. cantidad puede ser negativa en ajustes.';

-- ----------------------------------------------------------------------------
-- 3. FLUJO POR PRODUCTO (balance, no stock)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW ops.flujo_producto AS
SELECT
    p.producto_id,
    p.nombre                                      AS producto,
    p.categoria,
    p.proveedor_id,
    pr.lead_time_dias,
    COALESCE(SUM(CASE WHEN m.tipo_movimiento = 'Entrada' THEN m.cantidad END), 0) AS entradas,
    COALESCE(SUM(CASE WHEN m.tipo_movimiento = 'Salida'  THEN m.cantidad END), 0) AS salidas,
    COALESCE(SUM(CASE WHEN m.tipo_movimiento = 'Ajuste'  THEN m.cantidad END), 0) AS ajustes,
    COALESCE(SUM(m.cantidad), 0)                  AS balance_movimientos,
    COALESCE(SUM(CASE WHEN m.tipo_movimiento = 'Salida'
                      THEN m.cantidad * m.costo_unitario_pen END), 0) AS valor_salidas_pen,
    COUNT(m.movimiento_id)                        AS movimientos
FROM ops.productos_raw p
LEFT JOIN ops.movimiento m USING (producto_id)
LEFT JOIN ops.proveedores_raw pr ON pr.proveedor_id = p.proveedor_id
GROUP BY p.producto_id, p.nombre, p.categoria, p.proveedor_id, pr.lead_time_dias;

-- ----------------------------------------------------------------------------
-- 4. ABC DE CONSUMO (solo productos físicos)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW ops.abc_consumo AS
WITH base AS (
    SELECT
        producto_id, producto, categoria,
        salidas,
        ROUND(valor_salidas_pen, 2) AS valor_salidas_pen
    FROM ops.flujo_producto
    WHERE categoria <> 'Servicios'
      AND valor_salidas_pen > 0
), ordenado AS (
    SELECT
        *,
        SUM(valor_salidas_pen) OVER () AS valor_total,
        SUM(valor_salidas_pen) OVER (ORDER BY valor_salidas_pen DESC
                                     ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS valor_acumulado
    FROM base
)
SELECT
    producto_id, producto, categoria, salidas, valor_salidas_pen,
    ROUND(valor_salidas_pen / NULLIF(valor_total,0) * 100, 2) AS participacion_pct,
    ROUND(valor_acumulado / NULLIF(valor_total,0) * 100, 2)   AS acumulado_pct,
    CASE
        WHEN valor_acumulado / NULLIF(valor_total,0) <= 0.80 THEN 'A'
        WHEN valor_acumulado / NULLIF(valor_total,0) <= 0.95 THEN 'B'
        ELSE 'C'
    END AS clase_abc
FROM ordenado
ORDER BY valor_salidas_pen DESC;

-- ----------------------------------------------------------------------------
-- 5. PUNTO DE REORDEN SUGERIDO
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW ops.punto_reorden AS
WITH dias AS (
    SELECT GREATEST((MAX(fecha) - MIN(fecha)) + 1, 1) AS dias_periodo
    FROM ops.inventario_raw
)
SELECT
    f.producto_id,
    f.producto,
    f.categoria,
    f.salidas,
    d.dias_periodo,
    ROUND(f.salidas::numeric / d.dias_periodo, 2)        AS demanda_diaria,
    f.lead_time_dias,
    ROUND(f.salidas::numeric / d.dias_periodo
          * f.lead_time_dias * 1.5, 0)                   AS punto_reorden_sugerido,
    f.balance_movimientos,
    CASE
        WHEN f.categoria = 'Servicios' THEN 'No aplica: servicio'
        WHEN f.balance_movimientos < 0 THEN 'Revisar: balance negativo'
        WHEN f.balance_movimientos < f.salidas::numeric / d.dias_periodo
             * f.lead_time_dias * 1.5 THEN 'Reponer'
        ELSE 'Cobertura suficiente (aparente)'
    END AS situacion
FROM ops.flujo_producto f
CROSS JOIN dias d
WHERE f.categoria <> 'Servicios';

-- ----------------------------------------------------------------------------
-- 6. ALMACENES
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW ops.kpi_almacen AS
SELECT
    almacen,
    COUNT(*)                                                       AS movimientos,
    SUM(CASE WHEN tipo_movimiento = 'Entrada' THEN cantidad ELSE 0 END) AS entradas,
    SUM(CASE WHEN tipo_movimiento = 'Salida'  THEN cantidad ELSE 0 END) AS salidas,
    SUM(CASE WHEN tipo_movimiento = 'Ajuste'  THEN cantidad ELSE 0 END) AS ajustes,
    ROUND(SUM(CASE WHEN tipo_movimiento = 'Salida'
                   THEN cantidad * costo_unitario_pen ELSE 0 END), 2) AS valor_salidas_pen
FROM ops.movimiento
GROUP BY almacen
ORDER BY valor_salidas_pen DESC;

-- ----------------------------------------------------------------------------
-- 7. CALIDAD
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW ops.calidad_datos AS
SELECT 'Servicios con movimientos de inventario' AS control,
       COUNT(*)::bigint AS incidencias, 'Crítico' AS severidad
FROM ops.movimiento WHERE categoria = 'Servicios'
UNION ALL
SELECT 'Productos físicos con balance negativo', COUNT(*), 'Crítico'
FROM ops.flujo_producto WHERE categoria <> 'Servicios' AND balance_movimientos < 0
UNION ALL
SELECT 'Ajustes negativos', COUNT(*), 'Alto'
FROM ops.movimiento WHERE tipo_movimiento = 'Ajuste' AND cantidad < 0
UNION ALL
SELECT 'Entradas sin proveedor', COUNT(*), 'Medio'
FROM ops.movimiento WHERE tipo_movimiento = 'Entrada' AND proveedor_id IS NULL
UNION ALL
SELECT 'Movimientos con costo distinto al maestro', COUNT(*), 'Alto'
FROM ops.movimiento m
JOIN ops.productos_raw p USING (producto_id)
WHERE ABS(m.costo_unitario_pen - p.costo_unitario_pen) > 1
UNION ALL
SELECT 'Movimientos duplicados', COUNT(*), 'Crítico'
FROM (SELECT movimiento_id FROM ops.inventario_raw GROUP BY 1 HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'Fechas fuera de 2025-2026', COUNT(*), 'Medio'
FROM ops.inventario_raw WHERE fecha < DATE '2025-01-01' OR fecha > DATE '2026-12-31';

-- ----------------------------------------------------------------------------
-- 8. CONSULTAS DE DASHBOARD
-- ----------------------------------------------------------------------------
-- Q1. Resumen por categoría y tipo de movimiento.
SELECT categoria, tipo_movimiento, SUM(cantidad) AS unidades,
       ROUND(SUM(cantidad * costo_unitario_pen), 2) AS valor_pen
FROM ops.movimiento
GROUP BY categoria, tipo_movimiento
ORDER BY categoria, tipo_movimiento;

-- Q2. Top 12 productos por salidas.
SELECT producto, categoria, salidas, entradas, ajustes, balance_movimientos,
       valor_salidas_pen
FROM ops.flujo_producto
WHERE categoria <> 'Servicios'
ORDER BY valor_salidas_pen DESC
LIMIT 12;

-- Q3. ABC.
SELECT clase_abc, COUNT(*) AS productos, SUM(valor_salidas_pen) AS valor_pen
FROM ops.abc_consumo
GROUP BY clase_abc
ORDER BY clase_abc;

-- Q4. Productos A.
SELECT producto, categoria, valor_salidas_pen, participacion_pct, acumulado_pct
FROM ops.abc_consumo
WHERE clase_abc = 'A'
ORDER BY valor_salidas_pen DESC;

-- Q5. Punto de reorden.
SELECT producto, categoria, salidas, demanda_diaria, lead_time_dias,
       punto_reorden_sugerido, balance_movimientos, situacion
FROM ops.punto_reorden
ORDER BY salidas DESC;

-- Q6. Almacenes.
SELECT * FROM ops.kpi_almacen;

-- Q7. Calidad.
SELECT * FROM ops.calidad_datos ORDER BY severidad, control;

-- Q8. Servicios con movimientos.
SELECT producto, COUNT(*) AS movimientos, SUM(cantidad) AS unidades
FROM ops.movimiento
WHERE categoria = 'Servicios'
GROUP BY producto
ORDER BY movimientos DESC;
