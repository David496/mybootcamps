-- ============================================================================
-- PROYECTO 05 · VISTAS DE MART (SQLite / SQL estándar)
-- Se ejecutan después de cargar las tablas ventas, clientes y productos.
-- ============================================================================

DROP VIEW IF EXISTS vw_kpi_mensual;
CREATE VIEW vw_kpi_mensual AS
SELECT
    substr(fecha, 1, 7)                       AS periodo,
    COUNT(DISTINCT venta_id)                  AS ordenes,
    COUNT(DISTINCT cliente_id)                AS clientes,
    SUM(cantidad)                             AS unidades,
    ROUND(SUM(venta_neta_pen), 2)             AS ventas_pen,
    ROUND(SUM(margen_bruto_pen), 2)           AS margen_pen,
    ROUND(SUM(margen_bruto_pen)
          / NULLIF(SUM(venta_neta_pen), 0) * 100, 2) AS margen_pct,
    ROUND(SUM(venta_neta_pen)
          / NULLIF(COUNT(DISTINCT venta_id), 0), 2)  AS ticket_promedio_pen
FROM ventas
GROUP BY substr(fecha, 1, 7);

DROP VIEW IF EXISTS vw_kpi_categoria;
CREATE VIEW vw_kpi_categoria AS
SELECT
    p.categoria,
    COUNT(DISTINCT v.venta_id)                AS ordenes,
    SUM(v.cantidad)                           AS unidades,
    ROUND(SUM(v.venta_neta_pen), 2)           AS ventas_pen,
    ROUND(SUM(v.margen_bruto_pen), 2)         AS margen_pen,
    ROUND(SUM(v.margen_bruto_pen)
          / NULLIF(SUM(v.venta_neta_pen), 0) * 100, 2) AS margen_pct,
    ROUND(SUM(v.venta_neta_pen)
          / SUM(SUM(v.venta_neta_pen)) OVER () * 100, 2) AS participacion_pct
FROM ventas v
JOIN productos p ON p.producto_id = v.producto_id
GROUP BY p.categoria;

DROP VIEW IF EXISTS vw_kpi_cliente;
CREATE VIEW vw_kpi_cliente AS
SELECT
    v.cliente_id,
    c.segmento,
    c.departamento,
    COUNT(DISTINCT v.venta_id)                AS ordenes,
    ROUND(SUM(v.venta_neta_pen), 2)           AS ventas_pen,
    ROUND(SUM(v.margen_bruto_pen), 2)         AS margen_pen,
    ROUND(SUM(v.margen_bruto_pen)
          / NULLIF(SUM(v.venta_neta_pen), 0) * 100, 2) AS margen_pct,
    RANK() OVER (ORDER BY SUM(v.venta_neta_pen) DESC) AS ranking_ventas
FROM ventas v
JOIN clientes c ON c.cliente_id = v.cliente_id
GROUP BY v.cliente_id, c.segmento, c.departamento;

DROP VIEW IF EXISTS vw_control_cifras;
CREATE VIEW vw_control_cifras AS
SELECT 'ventas_netas' AS control, ROUND(SUM(venta_neta_pen), 2) AS valor FROM ventas
UNION ALL
SELECT 'margen_bruto', ROUND(SUM(margen_bruto_pen), 2) FROM ventas
UNION ALL
SELECT 'filas_ventas', COUNT(*) FROM ventas;
