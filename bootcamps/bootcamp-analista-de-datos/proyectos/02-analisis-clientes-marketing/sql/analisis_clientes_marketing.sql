-- ============================================================================
-- PROYECTO 02 · ANÁLISIS DE CLIENTES Y MARKETING
-- Andes Retail Perú S.A.C. · PostgreSQL 15+
-- ----------------------------------------------------------------------------
-- Objetivo:
--   1. Segmentar clientes con RFM (recencia, frecuencia, monetario).
--   2. Medir retención por cohorte de primera compra.
--   3. Identificar clientes en riesgo y valor en juego.
--   4. Evaluar campañas por canal: CTR, CPL, CAC, conversión y ROAS.
--
-- Ejecución, desde la raíz del repositorio:
--   psql -U postgres -d bootcamp -f proyectos/02-analisis-clientes-marketing/sql/analisis_clientes_marketing.sql
--
-- Nota: el dataset no tiene bajas ni cancelaciones. "Churn" se aproxima por
-- inactividad; la definición debe validarse con negocio.
-- ============================================================================

\set ON_ERROR_STOP on
SET client_encoding = 'UTF8';
SET search_path TO public;

DROP SCHEMA IF EXISTS mkt CASCADE;
CREATE SCHEMA mkt;
COMMENT ON SCHEMA mkt IS 'Proyecto 02: clientes, RFM, cohortes y marketing';

-- ----------------------------------------------------------------------------
-- 1. STAGING
-- ----------------------------------------------------------------------------
CREATE TABLE mkt.clientes_raw (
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

CREATE TABLE mkt.ventas_raw (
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

CREATE TABLE mkt.campanias_raw (
    campania_id             text,
    nombre                  text,
    fecha_inicio            date,
    fecha_fin               date,
    canal                   text,
    segmento_objetivo       text,
    impresiones             integer,
    clics                   integer,
    leads                   integer,
    conversiones            integer,
    costo_pen               numeric(12,2),
    ingresos_atribuidos_pen numeric(14,2)
);

\copy mkt.clientes_raw (cliente_id, nombre, segmento, ciudad, departamento, fecha_alta, canal_adquisicion, email, telefono) FROM 'datasets/raw/clientes.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy mkt.ventas_raw (venta_id, linea, fecha, cliente_id, producto_id, vendedor_id, canal, cantidad, precio_unitario_pen, descuento_pct, costo_unitario_pen, venta_neta_pen, costo_total_pen, margen_bruto_pen) FROM 'datasets/raw/ventas.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy mkt.campanias_raw (campania_id, nombre, fecha_inicio, fecha_fin, canal, segmento_objetivo, impresiones, clics, leads, conversiones, costo_pen, ingresos_atribuidos_pen) FROM 'datasets/raw/campanias_marketing.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

CREATE INDEX idx_mkt_ventas_cliente ON mkt.ventas_raw (cliente_id);
CREATE INDEX idx_mkt_ventas_fecha   ON mkt.ventas_raw (fecha);
CREATE INDEX idx_mkt_camp_canal     ON mkt.campanias_raw (canal);

-- ----------------------------------------------------------------------------
-- 2. VISTAS BASE
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW mkt.cliente AS
SELECT
    cliente_id, nombre, segmento, ciudad, departamento,
    fecha_alta, canal_adquisicion
FROM mkt.clientes_raw;

CREATE OR REPLACE VIEW mkt.venta AS
SELECT
    venta_id, linea, fecha,
    date_trunc('month', fecha)::date AS periodo,
    cliente_id, producto_id, canal,
    cantidad, venta_neta_pen, margen_bruto_pen
FROM mkt.ventas_raw;

CREATE OR REPLACE VIEW mkt.campania AS
SELECT
    campania_id, nombre, fecha_inicio, fecha_fin, canal,
    segmento_objetivo, impresiones, clics, leads, conversiones,
    costo_pen, ingresos_atribuidos_pen,
    ROUND(clics::numeric / NULLIF(impresiones,0) * 100, 2)       AS ctr_pct,
    ROUND(costo_pen / NULLIF(leads,0), 2)                        AS cpl_pen,
    ROUND(costo_pen / NULLIF(conversiones,0), 2)                 AS cac_pen,
    ROUND(conversiones::numeric / NULLIF(leads,0) * 100, 2)      AS conversion_lead_pct,
    ROUND(ingresos_atribuidos_pen / NULLIF(costo_pen,0), 2)      AS roas
FROM mkt.campanias_raw;

-- ----------------------------------------------------------------------------
-- 3. RFM (últimos 12 meses)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW mkt.rfm_base AS
WITH referencia AS (
    SELECT MAX(fecha) + 1 AS fecha_ref FROM mkt.venta
), base AS (
    SELECT
        v.cliente_id,
        MAX(v.fecha)                                      AS ultima_compra,
        (SELECT fecha_ref FROM referencia) - MAX(v.fecha) AS recencia_dias,
        COUNT(DISTINCT v.venta_id)                         AS frecuencia,
        SUM(v.venta_neta_pen)                              AS monetario_pen,
        SUM(v.margen_bruto_pen)                            AS margen_pen
    FROM mkt.venta v
    WHERE v.fecha > (SELECT fecha_ref FROM referencia) - INTERVAL '12 months'
    GROUP BY v.cliente_id
)
SELECT
    b.*,
    6 - NTILE(5) OVER (ORDER BY recencia_dias ASC)  AS r_score,
    NTILE(5) OVER (ORDER BY frecuencia ASC)         AS f_score,
    NTILE(5) OVER (ORDER BY monetario_pen ASC)      AS m_score
FROM base b;

CREATE OR REPLACE VIEW mkt.rfm AS
SELECT
    r.*,
    CONCAT(r_score, f_score, m_score) AS rfm_codigo,
    CASE
        WHEN r_score >= 4 AND f_score >= 4 THEN 'Campeones'
        WHEN r_score >= 4 AND f_score >= 3 THEN 'Leales'
        WHEN r_score >= 3 AND f_score <= 2 THEN 'Nuevos/prometedores'
        WHEN r_score <= 2 AND f_score >= 4 THEN 'En riesgo (valiosos)'
        WHEN r_score <= 2 AND f_score >= 3 THEN 'En riesgo'
        WHEN r_score <= 2 AND f_score <= 2 THEN 'Hibernando'
        ELSE 'Necesitan atención'
    END AS segmento_rfm
FROM mkt.rfm_base r;

CREATE OR REPLACE VIEW mkt.rfm_resumen AS
SELECT
    segmento_rfm,
    COUNT(*)                                AS clientes,
    ROUND(SUM(monetario_pen), 2)            AS ventas_12m_pen,
    ROUND(SUM(margen_pen), 2)               AS margen_12m_pen,
    ROUND(AVG(recencia_dias), 1)            AS recencia_promedio_dias,
    ROUND(AVG(frecuencia), 1)               AS frecuencia_promedio,
    ROUND(SUM(monetario_pen)
          / SUM(SUM(monetario_pen)) OVER () * 100, 2) AS participacion_ventas_pct
FROM mkt.rfm
GROUP BY segmento_rfm
ORDER BY ventas_12m_pen DESC;

-- ----------------------------------------------------------------------------
-- 4. RIESGO E INACTIVIDAD
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW mkt.actividad_cliente AS
WITH ref AS (
    SELECT MAX(fecha) AS fecha_ref FROM mkt.venta
)
SELECT
    c.cliente_id,
    c.nombre,
    c.segmento,
    c.departamento,
    MAX(v.fecha)                                      AS ultima_compra,
    (SELECT fecha_ref FROM ref) - MAX(v.fecha)        AS dias_inactivo,
    COUNT(DISTINCT v.venta_id)                         AS ordenes,
    ROUND(SUM(v.venta_neta_pen), 2)                    AS ventas_pen,
    ROUND(SUM(v.margen_bruto_pen), 2)                  AS margen_pen,
    CASE
        WHEN MAX(v.fecha) IS NULL THEN 'Sin compras'
        WHEN (SELECT fecha_ref FROM ref) - MAX(v.fecha) > 120 THEN 'Churn extendido'
        WHEN (SELECT fecha_ref FROM ref) - MAX(v.fecha) > 90  THEN 'Churn probable'
        WHEN (SELECT fecha_ref FROM ref) - MAX(v.fecha) > 60  THEN 'En riesgo'
        ELSE 'Activo'
    END AS estado
FROM mkt.cliente c
LEFT JOIN mkt.venta v USING (cliente_id)
GROUP BY c.cliente_id, c.nombre, c.segmento, c.departamento;

CREATE OR REPLACE VIEW mkt.riesgo_resumen AS
SELECT
    estado,
    COUNT(*)                                AS clientes,
    ROUND(SUM(ventas_pen), 2)               AS ventas_historicas_pen,
    ROUND(SUM(margen_pen), 2)               AS margen_historico_pen
FROM mkt.actividad_cliente
GROUP BY estado
ORDER BY clientes DESC;

-- Valor en juego de los clientes en riesgo (12 meses).
CREATE OR REPLACE VIEW mkt.valor_en_riesgo AS
SELECT
    COUNT(*)                                AS clientes,
    ROUND(SUM(monetario_pen), 2)            AS ventas_12m_pen,
    ROUND(SUM(margen_pen), 2)               AS margen_12m_pen
FROM mkt.rfm
WHERE segmento_rfm IN ('En riesgo', 'En riesgo (valiosos)');

-- ----------------------------------------------------------------------------
-- 5. COHORTES POR PRIMERA COMPRA
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW mkt.cohorte_cliente AS
SELECT
    cliente_id,
    MIN(fecha)                              AS primera_compra,
    date_trunc('month', MIN(fecha))::date   AS cohorte
FROM mkt.venta
GROUP BY cliente_id;

CREATE OR REPLACE VIEW mkt.retencion_cohorte AS
WITH base AS (
    SELECT
        cc.cliente_id,
        cc.cohorte,
        date_trunc('month', v.fecha)::date AS mes_actividad,
        ((EXTRACT(YEAR  FROM v.fecha)::int - EXTRACT(YEAR  FROM cc.primera_compra)::int) * 12
       + (EXTRACT(MONTH FROM v.fecha)::int - EXTRACT(MONTH FROM cc.primera_compra)::int)) AS mes_vida
    FROM mkt.cohorte_cliente cc
    JOIN mkt.venta v USING (cliente_id)
), tamano AS (
    SELECT cohorte, COUNT(DISTINCT cliente_id) AS clientes_cohorte
    FROM mkt.cohorte_cliente
    GROUP BY cohorte
), activos AS (
    SELECT cohorte, mes_vida, COUNT(DISTINCT cliente_id) AS clientes_activos
    FROM base
    GROUP BY cohorte, mes_vida
)
SELECT
    a.cohorte,
    t.clientes_cohorte,
    a.mes_vida,
    a.clientes_activos,
    ROUND(a.clientes_activos::numeric / NULLIF(t.clientes_cohorte,0) * 100, 1) AS retencion_pct
FROM activos a
JOIN tamano t USING (cohorte)
ORDER BY a.cohorte, a.mes_vida;

-- Curva promedio simple por mes de vida (ponderada por clientes).
CREATE OR REPLACE VIEW mkt.retencion_promedio AS
WITH base AS (
    SELECT
        cc.cliente_id,
        date_trunc('month', cc.primera_compra)::date AS cohorte,
        ((EXTRACT(YEAR  FROM v.fecha)::int - EXTRACT(YEAR  FROM cc.primera_compra)::int) * 12
       + (EXTRACT(MONTH FROM v.fecha)::int - EXTRACT(MONTH FROM cc.primera_compra)::int)) AS mes_vida
    FROM mkt.cohorte_cliente cc
    JOIN mkt.venta v USING (cliente_id)
), total AS (
    SELECT COUNT(*) AS clientes FROM mkt.cohorte_cliente
)
SELECT
    b.mes_vida,
    COUNT(DISTINCT b.cliente_id)                                  AS clientes_activos,
    (SELECT clientes FROM total)                                  AS clientes_base,
    ROUND(COUNT(DISTINCT b.cliente_id)::numeric
          / NULLIF((SELECT clientes FROM total),0) * 100, 1)      AS retencion_pct
FROM base b
GROUP BY b.mes_vida
ORDER BY b.mes_vida;

-- ----------------------------------------------------------------------------
-- 6. MARKETING
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW mkt.kpi_canal AS
SELECT
    canal,
    COUNT(*)                                                       AS campanias,
    SUM(impresiones)                                               AS impresiones,
    SUM(clics)                                                     AS clics,
    SUM(leads)                                                     AS leads,
    SUM(conversiones)                                              AS conversiones,
    ROUND(SUM(costo_pen), 2)                                       AS costo_pen,
    ROUND(SUM(ingresos_atribuidos_pen), 2)                         AS ingresos_pen,
    ROUND(SUM(clics)::numeric / NULLIF(SUM(impresiones),0) * 100, 2)        AS ctr_pct,
    ROUND(SUM(costo_pen) / NULLIF(SUM(leads),0), 2)                AS cpl_pen,
    ROUND(SUM(costo_pen) / NULLIF(SUM(conversiones),0), 2)         AS cac_pen,
    ROUND(SUM(conversiones)::numeric / NULLIF(SUM(leads),0) * 100, 2)      AS conversion_lead_pct,
    ROUND(SUM(ingresos_atribuidos_pen) / NULLIF(SUM(costo_pen),0), 2)      AS roas
FROM mkt.campania
GROUP BY canal
ORDER BY roas DESC;

CREATE OR REPLACE VIEW mkt.kpi_segmento AS
SELECT
    segmento_objetivo,
    COUNT(*)                                                       AS campanias,
    SUM(leads)                                                     AS leads,
    SUM(conversiones)                                              AS conversiones,
    ROUND(SUM(costo_pen), 2)                                       AS costo_pen,
    ROUND(SUM(ingresos_atribuidos_pen), 2)                         AS ingresos_pen,
    ROUND(SUM(costo_pen) / NULLIF(SUM(conversiones),0), 2)         AS cac_pen,
    ROUND(SUM(ingresos_atribuidos_pen) / NULLIF(SUM(costo_pen),0), 2)      AS roas
FROM mkt.campania
GROUP BY segmento_objetivo
ORDER BY roas DESC;

CREATE OR REPLACE VIEW mkt.ranking_campanias AS
SELECT
    campania_id, nombre, canal, segmento_objetivo,
    costo_pen, ingresos_atribuidos_pen, roas, cac_pen, conversion_lead_pct,
    RANK() OVER (ORDER BY roas DESC) AS ranking_roas
FROM mkt.campania;

-- ----------------------------------------------------------------------------
-- 7. CALIDAD
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW mkt.calidad_datos AS
SELECT 'Clientes con fecha_alta posterior a primera compra' AS control,
       COUNT(*)::bigint AS incidencias, 'Alto' AS severidad
FROM mkt.cliente c
JOIN mkt.cohorte_cliente cc USING (cliente_id)
WHERE c.fecha_alta > cc.primera_compra
UNION ALL
SELECT 'Clientes sin compras', COUNT(*), 'Medio'
FROM mkt.cliente c LEFT JOIN mkt.venta v USING (cliente_id)
WHERE v.cliente_id IS NULL
UNION ALL
SELECT 'Campañas con ROAS < 1', COUNT(*), 'Medio'
FROM mkt.campania WHERE roas < 1
UNION ALL
SELECT 'Campañas con costo cero', COUNT(*), 'Bajo'
FROM mkt.campania WHERE costo_pen <= 0;

-- ----------------------------------------------------------------------------
-- 8. CONSULTAS PARA DASHBOARD
-- ----------------------------------------------------------------------------
-- Q1. Resumen RFM.
SELECT * FROM mkt.rfm_resumen;

-- Q2. Top 15 clientes por valor y su segmento RFM.
SELECT r.cliente_id, c.nombre, c.segmento, r.segmento_rfm,
       r.recencia_dias, r.frecuencia, r.monetario_pen, r.margen_pen
FROM mkt.rfm r
JOIN mkt.cliente c USING (cliente_id)
ORDER BY r.monetario_pen DESC
LIMIT 15;

-- Q3. Valor en riesgo.
SELECT * FROM mkt.valor_en_riesgo;

-- Q4. Retención por cohorte (primeros 12 meses).
SELECT cohorte, clientes_cohorte, mes_vida, retencion_pct
FROM mkt.retencion_cohorte
WHERE mes_vida BETWEEN 0 AND 12
ORDER BY cohorte, mes_vida;

-- Q5. Curva promedio.
SELECT * FROM mkt.retencion_promedio WHERE mes_vida <= 18 ORDER BY mes_vida;

-- Q6. Canales.
SELECT * FROM mkt.kpi_canal;

-- Q7. Segmentos de campaña.
SELECT * FROM mkt.kpi_segmento;

-- Q8. Campañas con peor ROAS.
SELECT campania_id, nombre, canal, costo_pen, ingresos_pen, roas
FROM mkt.campania
ORDER BY roas ASC
LIMIT 5;

-- Q9. Calidad.
SELECT * FROM mkt.calidad_datos;
