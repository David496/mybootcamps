-- ============================================================================
-- PROYECTO 03 · ANÁLISIS FINANCIERO
-- Andes Retail Perú S.A.C. · PostgreSQL 15+
-- ----------------------------------------------------------------------------
-- Objetivo: construir una capa analítica reproducible para responder:
--   1. ¿Cuánto vende la empresa, cuánto le cuesta y cuánto margen genera?
--   2. ¿Cómo se compara el gasto real con el presupuesto por área y cuenta?
--   3. ¿Dónde están las desviaciones relevantes y qué las explica?
--   4. ¿Cómo se compone el resultado operativo (puente de valor)?
--
-- Ejecución (desde la raíz del repositorio):
--   psql -U postgres -d bootcamp -f proyectos/03-analisis-financiero/sql/analisis_financiero.sql
--
-- Requisitos:
--   - PostgreSQL 15 o superior.
--   - Los CSV de ../../datasets/raw/ deben existir.
--   - El usuario debe poder crear el esquema fin.
--
-- Adaptaciones:
--   SQL Server: usar SCHEMA, NVARCHAR/DECIMAL, BULK INSERT y GETDATE();
--               FULL OUTER JOIN, COALESCE y window functions son equivalentes.
--   MySQL 8:    usar DECIMAL, DATE_FORMAT, LOAD DATA INFILE y
--               STORED/VIEW; FULL OUTER JOIN no existe: emular con UNION.
-- ============================================================================

\set ON_ERROR_STOP on
SET client_encoding = 'UTF8';
SET search_path TO public;

DROP SCHEMA IF EXISTS fin CASCADE;
CREATE SCHEMA fin;
COMMENT ON SCHEMA fin IS 'Capa analítica del proyecto 03: finanzas y control presupuestal';

-- ----------------------------------------------------------------------------
-- 1. STAGING: réplica fiel de los archivos de origen
-- ----------------------------------------------------------------------------
CREATE TABLE fin.ventas_raw (
    venta_id             text,
    linea                integer,
    fecha                date,
    cliente_id           text,
    producto_id          text,
    vendedor_id          text,
    canal                text,
    cantidad             integer,
    precio_unitario_pen  numeric(12,2),
    descuento_pct        numeric(6,4),
    costo_unitario_pen   numeric(12,2),
    venta_neta_pen       numeric(14,2),
    costo_total_pen      numeric(14,2),
    margen_bruto_pen     numeric(14,2),
    cargado_en           timestamptz DEFAULT now()
);

CREATE TABLE fin.productos_raw (
    producto_id          text,
    nombre               text,
    categoria            text,
    subcategoria         text,
    precio_lista_pen     numeric(12,2),
    costo_unitario_pen   numeric(12,2),
    activo               text,
    proveedor_id         text,
    cargado_en           timestamptz DEFAULT now()
);

CREATE TABLE fin.clientes_raw (
    cliente_id           text,
    nombre               text,
    segmento             text,
    ciudad               text,
    departamento         text,
    fecha_alta           date,
    canal_adquisicion    text,
    email                text,
    telefono             text,
    cargado_en           timestamptz DEFAULT now()
);

CREATE TABLE fin.gastos_raw (
    gasto_id             text,
    fecha                date,
    anio                 integer,
    mes                  integer,
    area                 text,
    cuenta               text,
    proveedor            text,
    centro_costo         text,
    monto_pen            numeric(14,2),
    estado               text,
    cargado_en           timestamptz DEFAULT now()
);

CREATE TABLE fin.presupuesto_raw (
    anio                 integer,
    mes                  integer,
    area                 text,
    cuenta               text,
    presupuesto_pen      numeric(14,2),
    cargado_en           timestamptz DEFAULT now()
);

-- \copy lee rutas relativas al directorio desde donde se ejecuta psql.
-- Ejecutar siempre desde la raíz del repositorio.
\copy fin.ventas_raw (venta_id, linea, fecha, cliente_id, producto_id, vendedor_id, canal, cantidad, precio_unitario_pen, descuento_pct, costo_unitario_pen, venta_neta_pen, costo_total_pen, margen_bruto_pen) FROM 'datasets/raw/ventas.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy fin.productos_raw (producto_id, nombre, categoria, subcategoria, precio_lista_pen, costo_unitario_pen, activo, proveedor_id) FROM 'datasets/raw/productos.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy fin.clientes_raw (cliente_id, nombre, segmento, ciudad, departamento, fecha_alta, canal_adquisicion, email, telefono) FROM 'datasets/raw/clientes.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy fin.gastos_raw (gasto_id, fecha, anio, mes, area, cuenta, proveedor, centro_costo, monto_pen, estado) FROM 'datasets/raw/gastos.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy fin.presupuesto_raw (anio, mes, area, cuenta, presupuesto_pen) FROM 'datasets/raw/presupuesto.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

CREATE INDEX idx_fin_ventas_fecha     ON fin.ventas_raw (fecha);
CREATE INDEX idx_fin_ventas_producto  ON fin.ventas_raw (producto_id);
CREATE INDEX idx_fin_gastos_periodo   ON fin.gastos_raw (anio, mes);
CREATE INDEX idx_fin_ppto_periodo     ON fin.presupuesto_raw (anio, mes);

-- ----------------------------------------------------------------------------
-- 2. CAPA TIPADA Y REGLAS DE NEGOCIO
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW fin.venta AS
SELECT
    v.venta_id,
    v.linea,
    v.fecha,
    date_trunc('month', v.fecha)::date              AS periodo,
    EXTRACT(YEAR  FROM v.fecha)::integer             AS anio,
    EXTRACT(MONTH FROM v.fecha)::integer             AS mes,
    v.cliente_id,
    v.producto_id,
    v.vendedor_id,
    v.canal,
    v.cantidad,
    v.precio_unitario_pen,
    v.descuento_pct,
    v.costo_unitario_pen,
    v.venta_neta_pen,
    v.costo_total_pen,
    v.margen_bruto_pen,
    ROUND(v.cantidad * v.precio_unitario_pen, 2)     AS venta_bruta_pen,
    ROUND(v.cantidad * v.precio_unitario_pen
          - v.venta_neta_pen, 2)                     AS descuento_pen,
    ROUND(v.margen_bruto_pen
          / NULLIF(v.venta_neta_pen, 0) * 100, 2)    AS margen_bruto_pct,
    (v.fecha >= DATE '2026-01-01'
     AND v.fecha <= DATE '2026-11-30')               AS es_2026_ytd
FROM fin.ventas_raw v;

COMMENT ON VIEW fin.venta IS
'Granularidad: una línea de venta (venta_id + linea). venta_neta_pen ya incluye descuento.';

CREATE OR REPLACE VIEW fin.gasto AS
SELECT
    g.gasto_id,
    g.fecha,
    date_trunc('month', g.fecha)::date              AS periodo,
    g.anio,
    g.mes,
    g.area,
    g.cuenta,
    g.proveedor,
    g.centro_costo,
    g.monto_pen,
    g.estado,
    (g.estado = 'Pagado')                            AS es_pagado
FROM fin.gastos_raw g;

COMMENT ON VIEW fin.gasto IS
'Granularidad: un documento de gasto. monto_pen es el valor devengado; estado indica pagado/pendiente.';

CREATE OR REPLACE VIEW fin.presupuesto AS
SELECT
    p.anio,
    p.mes,
    make_date(p.anio, p.mes, 1)                     AS periodo,
    p.area,
    p.cuenta,
    p.presupuesto_pen
FROM fin.presupuesto_raw p;

CREATE OR REPLACE VIEW fin.producto AS
SELECT producto_id, nombre, categoria, subcategoria,
       precio_lista_pen, costo_unitario_pen, activo, proveedor_id
FROM fin.productos_raw;

CREATE OR REPLACE VIEW fin.cliente AS
SELECT cliente_id, nombre, segmento, ciudad, departamento,
       fecha_alta, canal_adquisicion
FROM fin.clientes_raw;

-- ----------------------------------------------------------------------------
-- 3. ESTADO DE RESULTADOS MENSUAL
--    Nota: "resultado operativo" = margen bruto - gastos operativos.
--    No incluye depreciación, intereses ni impuesto a la renta; por eso no es
--    una utilidad neta contable. Se etiqueta como margen neto simplificado.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW fin.pl_mensual AS
WITH v AS (
    SELECT periodo,
           SUM(venta_neta_pen)  AS ingresos_pen,
           SUM(costo_total_pen) AS costo_ventas_pen,
           SUM(margen_bruto_pen) AS margen_bruto_pen
    FROM fin.venta
    GROUP BY periodo
), g AS (
    SELECT periodo, SUM(monto_pen) AS gastos_operativos_pen
    FROM fin.gasto
    GROUP BY periodo
)
SELECT
    COALESCE(v.periodo, g.periodo)                   AS periodo,
    EXTRACT(YEAR  FROM COALESCE(v.periodo, g.periodo))::integer AS anio,
    EXTRACT(MONTH FROM COALESCE(v.periodo, g.periodo))::integer AS mes,
    COALESCE(v.ingresos_pen, 0)                      AS ingresos_pen,
    COALESCE(v.costo_ventas_pen, 0)                  AS costo_ventas_pen,
    COALESCE(v.margen_bruto_pen, 0)                  AS margen_bruto_pen,
    COALESCE(g.gastos_operativos_pen, 0)             AS gastos_operativos_pen,
    COALESCE(v.margen_bruto_pen, 0)
      - COALESCE(g.gastos_operativos_pen, 0)         AS resultado_operativo_pen,
    ROUND(COALESCE(v.margen_bruto_pen, 0)
          / NULLIF(v.ingresos_pen, 0) * 100, 2)      AS margen_bruto_pct,
    ROUND((COALESCE(v.margen_bruto_pen, 0)
           - COALESCE(g.gastos_operativos_pen, 0))
          / NULLIF(v.ingresos_pen, 0) * 100, 2)      AS margen_neto_pct,
    ROUND(COALESCE(g.gastos_operativos_pen, 0)
          / NULLIF(v.ingresos_pen, 0) * 100, 2)      AS opex_pct_ventas,
    ROUND(COALESCE(v.costo_ventas_pen, 0)
          / NULLIF(v.ingresos_pen, 0) * 100, 2)      AS costo_ventas_pct,
    (COALESCE(v.periodo, g.periodo) >= DATE '2026-01-01') AS es_2026
FROM v
FULL OUTER JOIN g USING (periodo)
ORDER BY 1;

COMMENT ON VIEW fin.pl_mensual IS
'P&L mensual. margen_neto_pct es margen operativo antes de depreciación e impuestos.';

CREATE OR REPLACE VIEW fin.pl_anual AS
SELECT
    anio,
    COUNT(*)                                          AS meses_con_datos,
    SUM(ingresos_pen)                                 AS ingresos_pen,
    SUM(costo_ventas_pen)                             AS costo_ventas_pen,
    SUM(margen_bruto_pen)                             AS margen_bruto_pen,
    SUM(gastos_operativos_pen)                        AS gastos_operativos_pen,
    SUM(resultado_operativo_pen)                      AS resultado_operativo_pen,
    ROUND(SUM(margen_bruto_pen) / NULLIF(SUM(ingresos_pen), 0) * 100, 2) AS margen_bruto_pct,
    ROUND(SUM(resultado_operativo_pen) / NULLIF(SUM(ingresos_pen), 0) * 100, 2) AS margen_neto_pct,
    ROUND(SUM(gastos_operativos_pen) / NULLIF(SUM(ingresos_pen), 0) * 100, 2) AS opex_pct_ventas,
    (anio < 2026)                                     AS es_anio_completo
FROM fin.pl_mensual
GROUP BY anio
ORDER BY anio;

-- ----------------------------------------------------------------------------
-- 4. PRESUPUESTO VS REAL
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW fin.presupuesto_vs_real AS
WITH p AS (
    SELECT anio, mes, area, cuenta, SUM(presupuesto_pen) AS presupuesto_pen
    FROM fin.presupuesto
    GROUP BY anio, mes, area, cuenta
), r AS (
    SELECT anio, mes, area, cuenta, SUM(monto_pen) AS real_pen
    FROM fin.gasto
    GROUP BY anio, mes, area, cuenta
)
SELECT
    COALESCE(p.anio, r.anio)                          AS anio,
    COALESCE(p.mes, r.mes)                            AS mes,
    make_date(COALESCE(p.anio, r.anio), COALESCE(p.mes, r.mes), 1) AS periodo,
    COALESCE(p.area, r.area)                          AS area,
    COALESCE(p.cuenta, r.cuenta)                      AS cuenta,
    COALESCE(p.presupuesto_pen, 0)                    AS presupuesto_pen,
    COALESCE(r.real_pen, 0)                           AS real_pen,
    COALESCE(r.real_pen, 0) - COALESCE(p.presupuesto_pen, 0) AS desviacion_pen,
    ROUND((COALESCE(r.real_pen, 0) - COALESCE(p.presupuesto_pen, 0))
          / NULLIF(p.presupuesto_pen, 0) * 100, 2)    AS desviacion_pct,
    ROUND(COALESCE(r.real_pen, 0)
          / NULLIF(p.presupuesto_pen, 0) * 100, 2)    AS ejecucion_pct,
    CASE
        WHEN p.presupuesto_pen IS NULL THEN 'Sin presupuesto'
        WHEN ABS((COALESCE(r.real_pen, 0) - p.presupuesto_pen)
                 / NULLIF(p.presupuesto_pen, 0)) <= 0.05 THEN 'Dentro de tolerancia'
        WHEN COALESCE(r.real_pen, 0) > p.presupuesto_pen THEN 'Sobreejecución'
        ELSE 'Subejecución'
    END                                                AS situacion,
    CASE
        WHEN p.presupuesto_pen IS NULL THEN 'Sin referencia'
        WHEN COALESCE(r.real_pen, 0) <= p.presupuesto_pen THEN 'Favorable'
        ELSE 'Desfavorable'
    END                                                AS impacto,
    CASE
        WHEN p.presupuesto_pen IS NULL THEN 'Sin alerta'
        WHEN ABS((COALESCE(r.real_pen, 0) - p.presupuesto_pen)
                 / NULLIF(p.presupuesto_pen, 0)) > 0.15 THEN 'Alta'
        WHEN ABS((COALESCE(r.real_pen, 0) - p.presupuesto_pen)
                 / NULLIF(p.presupuesto_pen, 0)) > 0.05 THEN 'Media'
        ELSE 'Baja'
    END                                                AS nivel_alerta
FROM p
FULL OUTER JOIN r
  ON p.anio = r.anio AND p.mes = r.mes
 AND p.area = r.area AND p.cuenta = r.cuenta;

CREATE OR REPLACE VIEW fin.resumen_area AS
SELECT
    anio,
    area,
    SUM(presupuesto_pen)                             AS presupuesto_pen,
    SUM(real_pen)                                    AS real_pen,
    SUM(desviacion_pen)                              AS desviacion_pen,
    ROUND(SUM(real_pen) / NULLIF(SUM(presupuesto_pen), 0) * 100, 2) AS ejecucion_pct,
    ROUND(SUM(real_pen) - SUM(presupuesto_pen), 2)   AS ahorro_desviacion_pen
FROM fin.presupuesto_vs_real
GROUP BY anio, area
ORDER BY anio, area;

CREATE OR REPLACE VIEW fin.alertas_desviacion AS
SELECT anio, mes, area, cuenta, presupuesto_pen, real_pen,
       desviacion_pen, desviacion_pct, ejecucion_pct, situacion, impacto, nivel_alerta
FROM fin.presupuesto_vs_real
WHERE nivel_alerta IN ('Alta', 'Media')
  AND presupuesto_pen > 0
ORDER BY ABS(desviacion_pct) DESC, anio DESC, mes DESC;

-- ----------------------------------------------------------------------------
-- 5. MARGEN POR CATEGORÍA, CANAL, CLIENTE Y VENDEDOR
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW fin.margen_categoria AS
WITH base AS (
    SELECT p.categoria,
           SUM(v.venta_neta_pen)  AS ingresos_pen,
           SUM(v.costo_total_pen) AS costo_ventas_pen,
           SUM(v.margen_bruto_pen) AS margen_bruto_pen,
           COUNT(*)                AS lineas
    FROM fin.venta v
    JOIN fin.producto p USING (producto_id)
    GROUP BY p.categoria
), total AS (
    SELECT SUM(ingresos_pen) AS ingresos_total, SUM(margen_bruto_pen) AS margen_total
    FROM base
)
SELECT b.*,
       ROUND(b.ingresos_pen / NULLIF(t.ingresos_total, 0) * 100, 2) AS participacion_ingresos_pct,
       ROUND(b.margen_bruto_pen / NULLIF(t.margen_total, 0) * 100, 2) AS participacion_margen_pct,
       ROUND(b.margen_bruto_pen / NULLIF(b.ingresos_pen, 0) * 100, 2) AS margen_bruto_pct,
       ROUND(b.costo_ventas_pen / NULLIF(b.ingresos_pen, 0) * 100, 2) AS costo_ventas_pct
FROM base b
CROSS JOIN total t
ORDER BY b.ingresos_pen DESC;

CREATE OR REPLACE VIEW fin.margen_canal AS
SELECT
    v.canal,
    SUM(v.venta_neta_pen)                            AS ingresos_pen,
    SUM(v.margen_bruto_pen)                          AS margen_bruto_pen,
    COUNT(DISTINCT v.venta_id)                       AS ordenes,
    ROUND(SUM(v.margen_bruto_pen) / NULLIF(SUM(v.venta_neta_pen), 0) * 100, 2) AS margen_bruto_pct,
    ROUND(SUM(v.venta_neta_pen) / NULLIF(COUNT(DISTINCT v.venta_id), 0), 2) AS ticket_promedio_pen
FROM fin.venta v
GROUP BY v.canal
ORDER BY ingresos_pen DESC;

CREATE OR REPLACE VIEW fin.margen_cliente AS
SELECT
    c.segmento,
    c.departamento,
    COUNT(DISTINCT v.cliente_id)                      AS clientes_activos,
    COUNT(DISTINCT v.venta_id)                        AS ordenes,
    SUM(v.venta_neta_pen)                             AS ingresos_pen,
    SUM(v.margen_bruto_pen)                           AS margen_bruto_pen,
    ROUND(SUM(v.venta_neta_pen) / NULLIF(COUNT(DISTINCT v.cliente_id), 0), 2) AS ingreso_promedio_cliente_pen,
    ROUND(SUM(v.margen_bruto_pen) / NULLIF(SUM(v.venta_neta_pen), 0) * 100, 2) AS margen_bruto_pct
FROM fin.venta v
JOIN fin.cliente c USING (cliente_id)
GROUP BY c.segmento, c.departamento
ORDER BY ingresos_pen DESC;

CREATE OR REPLACE VIEW fin.top_clientes AS
WITH base AS (
    SELECT v.anio, v.cliente_id, c.nombre, c.segmento, c.departamento,
           SUM(v.venta_neta_pen) AS ingresos_pen,
           SUM(v.margen_bruto_pen) AS margen_bruto_pen
    FROM fin.venta v
    JOIN fin.cliente c USING (cliente_id)
    GROUP BY v.anio, v.cliente_id, c.nombre, c.segmento, c.departamento
)
SELECT *,
       RANK() OVER (PARTITION BY anio ORDER BY ingresos_pen DESC) AS ranking_anual,
       ROUND(ingresos_pen / SUM(ingresos_pen) OVER (PARTITION BY anio) * 100, 2) AS participacion_pct
FROM base;

CREATE OR REPLACE VIEW fin.margen_vendedor AS
SELECT
    v.anio,
    v.vendedor_id,
    vd.nombre AS vendedor,
    vd.zona,
    COUNT(DISTINCT v.venta_id)                        AS ordenes,
    SUM(v.venta_neta_pen)                             AS ingresos_pen,
    SUM(v.margen_bruto_pen)                           AS margen_bruto_pen,
    ROUND(SUM(v.venta_neta_pen) / NULLIF(COUNT(DISTINCT v.venta_id), 0), 2) AS ticket_promedio_pen,
    ROUND(SUM(v.margen_bruto_pen) / NULLIF(SUM(v.venta_neta_pen), 0) * 100, 2) AS margen_bruto_pct
FROM fin.venta v
JOIN (VALUES
    ('V01','Andrea Salazar','Lima'),
    ('V02','Bruno Quispe','Lima'),
    ('V03','Carla Mendoza','Arequipa'),
    ('V04','Diego Huamán','La Libertad'),
    ('V05','Elena Rojas','Cusco'),
    ('V06','Fabián Torres','Piura')
) AS vd(vendedor_id, nombre, zona) USING (vendedor_id)
GROUP BY v.anio, v.vendedor_id, vd.nombre, vd.zona
ORDER BY v.anio, ingresos_pen DESC;

-- ----------------------------------------------------------------------------
-- 6. VARIACIONES, KPI Y PUENTE DEL RESULTADO
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW fin.yoy_mensual AS
SELECT
    periodo,
    anio,
    mes,
    ingresos_pen,
    margen_bruto_pen,
    resultado_operativo_pen,
    LAG(ingresos_pen, 12) OVER (ORDER BY periodo)           AS ingresos_anio_anterior_pen,
    LAG(margen_bruto_pen, 12) OVER (ORDER BY periodo)       AS margen_anio_anterior_pen,
    ROUND((ingresos_pen - LAG(ingresos_pen, 12) OVER (ORDER BY periodo))
          / NULLIF(LAG(ingresos_pen, 12) OVER (ORDER BY periodo), 0) * 100, 2) AS variacion_ingresos_yoy_pct,
    ROUND((margen_bruto_pen - LAG(margen_bruto_pen, 12) OVER (ORDER BY periodo))
          / NULLIF(LAG(margen_bruto_pen, 12) OVER (ORDER BY periodo), 0) * 100, 2) AS variacion_margen_yoy_pct,
    ROUND(margen_bruto_pct - LAG(margen_bruto_pct, 12) OVER (ORDER BY periodo), 2) AS variacion_margen_pp
FROM fin.pl_mensual;

CREATE OR REPLACE VIEW fin.kpi_anual AS
WITH p AS (
    SELECT anio, SUM(presupuesto_pen) AS presupuesto_pen
    FROM fin.presupuesto
    GROUP BY anio
)
SELECT
    a.anio,
    a.meses_con_datos,
    a.es_anio_completo,
    a.ingresos_pen,
    a.costo_ventas_pen,
    a.margen_bruto_pen,
    a.gastos_operativos_pen,
    a.resultado_operativo_pen,
    a.margen_bruto_pct,
    a.margen_neto_pct,
    a.opex_pct_ventas,
    p.presupuesto_pen,
    ROUND(p.presupuesto_pen / NULLIF(a.ingresos_pen, 0) * 100, 2) AS presupuesto_sobre_ventas_pct,
    ROUND((a.gastos_operativos_pen - p.presupuesto_pen)
          / NULLIF(p.presupuesto_pen, 0) * 100, 2) AS desviacion_presupuesto_pct,
    ROUND(a.ingresos_pen / NULLIF(a.meses_con_datos, 0), 2) AS ingreso_promedio_mensual_pen,
    ROUND(a.gastos_operativos_pen / NULLIF(a.meses_con_datos, 0), 2) AS gasto_promedio_mensual_pen
FROM fin.pl_anual a
LEFT JOIN p USING (anio)
ORDER BY a.anio;

-- Punto de equilibrio simple: gastos operativos / margen bruto %.
-- Indica cuánto habría que vender para cubrir la estructura con el margen actual.
CREATE OR REPLACE VIEW fin.punto_equilibrio AS
SELECT anio,
       gastos_operativos_pen,
       margen_bruto_pct,
       ROUND(gastos_operativos_pen / NULLIF(margen_bruto_pct / 100, 0), 2) AS ventas_equilibrio_pen,
       ROUND(gastos_operativos_pen / NULLIF(margen_bruto_pct / 100, 0) - ingresos_pen, 2) AS brecha_pen
FROM fin.pl_anual;

CREATE OR REPLACE VIEW fin.puente_resultado AS
WITH base AS (
    SELECT * FROM fin.pl_anual WHERE anio = 2025
), opex AS (
    SELECT area, SUM(real_pen) AS monto
    FROM fin.presupuesto_vs_real
    WHERE anio = 2025
    GROUP BY area
)
SELECT 1 AS orden, 'Ingresos netos'::text AS concepto, ingresos_pen AS monto_pen FROM base
UNION ALL
SELECT 2, 'Costo de ventas', -costo_ventas_pen FROM base
UNION ALL
SELECT 3, 'Margen bruto', margen_bruto_pen FROM base
UNION ALL
SELECT 4, 'Gastos: ' || area, -monto FROM opex
UNION ALL
SELECT 5, 'Resultado operativo', resultado_operativo_pen FROM base
ORDER BY orden, concepto;

-- ----------------------------------------------------------------------------
-- 7. CALIDAD DE DATOS Y CONTROL
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW fin.calidad_datos AS
SELECT 'Ventas: filas duplicadas por venta_id + linea' AS control,
       COUNT(*)::bigint AS incidencias,
       'Crítico' AS severidad
FROM (
    SELECT venta_id, linea FROM fin.ventas_raw
    GROUP BY venta_id, linea HAVING COUNT(*) > 1
) d
UNION ALL
SELECT 'Ventas: importe neto negativo', COUNT(*), 'Crítico'
FROM fin.ventas_raw WHERE venta_neta_pen < 0
UNION ALL
SELECT 'Ventas: margen mayor que venta neta', COUNT(*), 'Alto'
FROM fin.ventas_raw WHERE margen_bruto_pen > venta_neta_pen
UNION ALL
SELECT 'Ventas: producto inexistente en maestro', COUNT(*), 'Alto'
FROM fin.ventas_raw v
LEFT JOIN fin.productos_raw p USING (producto_id)
WHERE p.producto_id IS NULL
UNION ALL
SELECT 'Ventas: cliente inexistente en maestro', COUNT(*), 'Alto'
FROM fin.ventas_raw v
LEFT JOIN fin.clientes_raw c USING (cliente_id)
WHERE c.cliente_id IS NULL
UNION ALL
SELECT 'Ventas: descuento fuera de [0, 0.30]', COUNT(*), 'Medio'
FROM fin.ventas_raw WHERE descuento_pct < 0 OR descuento_pct > 0.30
UNION ALL
SELECT 'Gastos: monto negativo o cero', COUNT(*), 'Crítico'
FROM fin.gastos_raw WHERE monto_pen <= 0
UNION ALL
SELECT 'Gastos: área/cuenta sin presupuesto', COUNT(*), 'Medio'
FROM fin.gastos_raw g
LEFT JOIN fin.presupuesto_raw p
  ON g.anio = p.anio AND g.mes = p.mes AND g.area = p.area AND g.cuenta = p.cuenta
WHERE p.area IS NULL
UNION ALL
SELECT 'Presupuesto: combinación año-mes-área-cuenta duplicada', COUNT(*), 'Alto'
FROM (
    SELECT anio, mes, area, cuenta FROM fin.presupuesto_raw
    GROUP BY anio, mes, area, cuenta HAVING COUNT(*) > 1
) d
UNION ALL
SELECT 'Período de ventas fuera de 2024-01 a 2026-11', COUNT(*), 'Medio'
FROM fin.ventas_raw WHERE fecha < DATE '2024-01-01' OR fecha > DATE '2026-11-30';

CREATE OR REPLACE VIEW fin.control_cifras AS
SELECT 'Ventas netas (ventas_raw)' AS control, ROUND(SUM(venta_neta_pen), 2) AS valor FROM fin.ventas_raw
UNION ALL
SELECT 'Ventas netas (pl_anual)', ROUND(SUM(ingresos_pen), 2) FROM fin.pl_anual
UNION ALL
SELECT 'Margen bruto (ventas_raw)', ROUND(SUM(margen_bruto_pen), 2) FROM fin.ventas_raw
UNION ALL
SELECT 'Margen bruto (pl_anual)', ROUND(SUM(margen_bruto_pen), 2) FROM fin.pl_anual
UNION ALL
SELECT 'Gastos (gastos_raw)', ROUND(SUM(monto_pen), 2) FROM fin.gastos_raw
UNION ALL
SELECT 'Gastos (pl_anual)', ROUND(SUM(gastos_operativos_pen), 2) FROM fin.pl_anual
UNION ALL
SELECT 'Presupuesto (presupuesto_raw)', ROUND(SUM(presupuesto_pen), 2) FROM fin.presupuesto_raw;

-- ----------------------------------------------------------------------------
-- 8. CONSULTAS DE DASHBOARD (tarjetas y visuales)
-- ----------------------------------------------------------------------------
-- Q1. Tarjetas del año en curso (2026 YTD).
SELECT anio, ingresos_pen, margen_bruto_pen, margen_bruto_pct,
       gastos_operativos_pen, resultado_operativo_pen, margen_neto_pct,
       presupuesto_pen, desviacion_presupuesto_pct
FROM fin.kpi_anual
WHERE anio = 2026;

-- Q2. Serie mensual para gráfico de líneas y columnas.
SELECT periodo, ingresos_pen, margen_bruto_pen, gastos_operativos_pen,
       resultado_operativo_pen, margen_bruto_pct, margen_neto_pct
FROM fin.pl_mensual
ORDER BY periodo;

-- Q3. Presupuesto vs real por área (último año completo).
SELECT area, presupuesto_pen, real_pen, desviacion_pen, ejecucion_pct
FROM fin.resumen_area
WHERE anio = 2025
ORDER BY real_pen DESC;

-- Q4. Top 10 desviaciones absolutas del último período.
SELECT anio, mes, area, cuenta, presupuesto_pen, real_pen,
       desviacion_pen, desviacion_pct, nivel_alerta
FROM fin.presupuesto_vs_real
WHERE anio = 2026
ORDER BY ABS(desviacion_pen) DESC
LIMIT 10;

-- Q5. Mix por categoría y margen.
SELECT categoria, ingresos_pen, margen_bruto_pen, margen_bruto_pct,
       participacion_ingresos_pct, participacion_margen_pct
FROM fin.margen_categoria
ORDER BY ingresos_pen DESC;

-- Q6. Puente del resultado 2025 (waterfall).
SELECT orden, concepto, monto_pen FROM fin.puente_resultado;

-- Q7. Ventas YTD comparables (enero-noviembre de cada año).
SELECT anio, SUM(ingresos_pen) AS ingresos_ene_nov_pen,
       SUM(margen_bruto_pen) AS margen_ene_nov_pen
FROM fin.pl_mensual
WHERE mes <= 11
GROUP BY anio
ORDER BY anio;
