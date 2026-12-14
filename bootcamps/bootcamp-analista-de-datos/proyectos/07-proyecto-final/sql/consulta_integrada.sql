-- ============================================================================
-- PROYECTO 07 · CONSULTA INTEGRADA DEL CASO FINAL
-- Andes Retail Perú S.A.C. · PostgreSQL 15+
-- ----------------------------------------------------------------------------
-- Este script es autocontenido: carga los CSV en el esquema final y construye
-- vistas para el caso de portafolio. No depende de los esquemas de los
-- proyectos 01-06, aunque puede ejecutarse después de ellos.
--
-- Ejecución desde la raíz del repositorio:
--   psql -U postgres -d bootcamp -f proyectos/07-proyecto-final/sql/consulta_integrada.sql
--
-- Advertencia: datos sintéticos. El resultado operativo no es interpretable
-- porque el gasto no está calibrado con la escala del margen.
-- ============================================================================

\set ON_ERROR_STOP on
SET client_encoding = 'UTF8';
SET search_path TO public;

DROP SCHEMA IF EXISTS final CASCADE;
CREATE SCHEMA final;
COMMENT ON SCHEMA final IS 'Proyecto 07: caso final de portafolio';

-- ============================================================================
-- 1. STAGING
-- ============================================================================
CREATE TABLE final.stg_ventas (
    venta_id text, linea text, fecha text, cliente_id text, producto_id text,
    vendedor_id text, canal text, cantidad text, precio_unitario_pen text,
    descuento_pct text, costo_unitario_pen text, venta_neta_pen text,
    costo_total_pen text, margen_bruto_pen text
);
CREATE TABLE final.stg_clientes (
    cliente_id text, nombre text, segmento text, ciudad text, departamento text,
    fecha_alta text, canal_adquisicion text, email text, telefono text
);
CREATE TABLE final.stg_productos (
    producto_id text, nombre text, categoria text, subcategoria text,
    precio_lista_pen text, costo_unitario_pen text, activo text, proveedor_id text
);
CREATE TABLE final.stg_gastos (
    gasto_id text, fecha text, anio text, mes text, area text, cuenta text,
    proveedor text, centro_costo text, monto_pen text, estado text
);
CREATE TABLE final.stg_presupuesto (
    anio text, mes text, area text, cuenta text, presupuesto_pen text
);
CREATE TABLE final.stg_campanias (
    campania_id text, nombre text, fecha_inicio text, fecha_fin text, canal text,
    segmento_objetivo text, impresiones text, clics text, leads text,
    conversiones text, costo_pen text, ingresos_atribuidos_pen text
);
CREATE TABLE final.stg_inventario (
    movimiento_id text, fecha text, producto_id text, almacen text,
    tipo_movimiento text, cantidad text, costo_unitario_pen text,
    proveedor_id text, documento text
);

\copy final.stg_ventas FROM 'datasets/raw/ventas.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy final.stg_clientes FROM 'datasets/raw/clientes.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy final.stg_productos FROM 'datasets/raw/productos.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy final.stg_gastos FROM 'datasets/raw/gastos.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy final.stg_presupuesto FROM 'datasets/raw/presupuesto.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy final.stg_campanias FROM 'datasets/raw/campanias_marketing.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy final.stg_inventario FROM 'datasets/raw/inventario_movimientos.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

-- ============================================================================
-- 2. VISTA BASE TIPADA
-- ============================================================================
CREATE OR REPLACE VIEW final.venta AS
SELECT
    v.venta_id,
    v.linea::integer                              AS linea,
    v.fecha::date                                 AS fecha,
    EXTRACT(YEAR FROM v.fecha::date)::integer     AS anio,
    EXTRACT(MONTH FROM v.fecha::date)::integer    AS mes,
    v.cliente_id,
    c.nombre                                      AS cliente,
    c.segmento,
    c.departamento,
    v.producto_id,
    p.nombre                                      AS producto,
    p.categoria,
    v.vendedor_id,
    v.canal,
    v.cantidad::integer                           AS cantidad,
    v.precio_unitario_pen::numeric(12,2)          AS precio_unitario_pen,
    v.descuento_pct::numeric(6,4)                 AS descuento_pct,
    v.costo_unitario_pen::numeric(12,2)           AS costo_unitario_pen,
    v.venta_neta_pen::numeric(14,2)               AS venta_neta_pen,
    v.costo_total_pen::numeric(14,2)              AS costo_total_pen,
    v.margen_bruto_pen::numeric(14,2)             AS margen_bruto_pen
FROM final.stg_ventas v
LEFT JOIN final.stg_clientes c USING (cliente_id)
LEFT JOIN final.stg_productos p USING (producto_id);

-- ============================================================================
-- 3. KPI ANUAL
-- ============================================================================
CREATE OR REPLACE VIEW final.vw_kpi_anual AS
SELECT
    anio,
    COUNT(DISTINCT venta_id)                      AS ordenes,
    COUNT(DISTINCT cliente_id)                    AS clientes,
    SUM(cantidad)                                 AS unidades,
    ROUND(SUM(venta_neta_pen), 2)                 AS ventas_pen,
    ROUND(SUM(margen_bruto_pen), 2)               AS margen_pen,
    ROUND(SUM(margen_bruto_pen)
          / NULLIF(SUM(venta_neta_pen), 0) * 100, 2) AS margen_pct,
    ROUND(SUM(venta_neta_pen)
          / NULLIF(COUNT(DISTINCT venta_id), 0), 2)  AS ticket_promedio_pen
FROM final.venta
GROUP BY anio
ORDER BY anio;

-- ============================================================================
-- 4. COMPARACIÓN YTD 2025 VS 2026
-- ============================================================================
CREATE OR REPLACE VIEW final.vw_yoy_ytd AS
WITH ytd AS (
    SELECT anio,
           SUM(venta_neta_pen)  AS ventas_pen,
           SUM(margen_bruto_pen) AS margen_pen,
           COUNT(DISTINCT venta_id) AS ordenes
    FROM final.venta
    WHERE anio IN (2025, 2026) AND mes <= 11
    GROUP BY anio
), comparado AS (
    SELECT
        MAX(CASE WHEN anio = 2025 THEN ventas_pen END) AS ventas_2025_pen,
        MAX(CASE WHEN anio = 2026 THEN ventas_pen END) AS ventas_2026_pen,
        MAX(CASE WHEN anio = 2025 THEN margen_pen END) AS margen_2025_pen,
        MAX(CASE WHEN anio = 2026 THEN margen_pen END) AS margen_2026_pen,
        MAX(CASE WHEN anio = 2025 THEN ordenes END)    AS ordenes_2025,
        MAX(CASE WHEN anio = 2026 THEN ordenes END)    AS ordenes_2026
    FROM ytd
)
SELECT
    ventas_2025_pen,
    ventas_2026_pen,
    ROUND((ventas_2026_pen / NULLIF(ventas_2025_pen, 0) - 1) * 100, 2) AS var_ventas_pct,
    margen_2025_pen,
    margen_2026_pen,
    ROUND((margen_2026_pen / NULLIF(margen_2025_pen, 0) - 1) * 100, 2) AS var_margen_pct,
    ordenes_2025,
    ordenes_2026,
    ROUND((ordenes_2026::numeric / NULLIF(ordenes_2025, 0) - 1) * 100, 2) AS var_ordenes_pct
FROM comparado;

-- ============================================================================
-- 5. CATEGORÍA Y PUENTE YTD
-- ============================================================================
CREATE OR REPLACE VIEW final.vw_categoria_ytd AS
WITH base AS (
    SELECT
        categoria,
        SUM(CASE WHEN anio = 2025 THEN venta_neta_pen END)  AS ytd_2025_pen,
        SUM(CASE WHEN anio = 2026 THEN venta_neta_pen END)  AS ytd_2026_pen,
        SUM(CASE WHEN anio = 2025 THEN margen_bruto_pen END) AS margen_2025_pen,
        SUM(CASE WHEN anio = 2026 THEN margen_bruto_pen END) AS margen_2026_pen
    FROM final.venta
    WHERE anio IN (2025, 2026) AND mes <= 11
    GROUP BY categoria
), calculado AS (
    SELECT
        categoria,
        ROUND(ytd_2025_pen, 2) AS ytd_2025_pen,
        ROUND(ytd_2026_pen, 2) AS ytd_2026_pen,
        ROUND(ytd_2026_pen - ytd_2025_pen, 2) AS variacion_pen,
        ROUND((ytd_2026_pen / NULLIF(ytd_2025_pen, 0) - 1) * 100, 2) AS variacion_pct,
        ROUND(ytd_2026_pen / SUM(ytd_2026_pen) OVER () * 100, 2) AS participacion_2026_pct,
        ROUND(margen_2026_pen / NULLIF(ytd_2026_pen, 0) * 100, 2) AS margen_pct
    FROM base
)
SELECT * FROM calculado ORDER BY ytd_2026_pen DESC;

-- ============================================================================
-- 6. RIESGO DE CLIENTES (RFM SIMPLIFICADO)
-- ============================================================================
CREATE OR REPLACE VIEW final.vw_cliente_riesgo AS
WITH corte AS (
    SELECT MAX(fecha) + 1 AS fecha_corte FROM final.venta
), base AS (
    SELECT
        v.cliente_id,
        c.nombre,
        c.departamento,
        MAX(v.fecha)                          AS ultima_compra,
        COUNT(DISTINCT v.venta_id)            AS frecuencia,
        SUM(v.venta_neta_pen)                 AS monetario_pen,
        (SELECT fecha_corte FROM corte) - MAX(v.fecha) AS recencia_dias
    FROM final.venta v
    LEFT JOIN final.stg_clientes c USING (cliente_id)
    WHERE v.fecha > (SELECT fecha_corte FROM corte) - 365
    GROUP BY v.cliente_id, c.nombre, c.departamento
), scored AS (
    SELECT
        *,
        6 - NTILE(5) OVER (ORDER BY recencia_dias ASC, cliente_id) AS r_score,
        NTILE(5) OVER (ORDER BY frecuencia ASC, cliente_id)        AS f_score,
        NTILE(5) OVER (ORDER BY monetario_pen ASC, cliente_id)     AS m_score
    FROM base
)
SELECT
    cliente_id, nombre, departamento, ultima_compra, recencia_dias,
    frecuencia, ROUND(monetario_pen, 2) AS monetario_pen,
    r_score, f_score, m_score,
    CASE
        WHEN r_score <= 2 AND f_score >= 3 THEN 'En riesgo'
        WHEN r_score <= 2 AND f_score <= 2 THEN 'Hibernando'
        WHEN r_score >= 4 AND f_score >= 4 THEN 'Campeón'
        WHEN r_score >= 4 THEN 'Prometedor'
        ELSE 'Necesita atención'
    END AS segmento
FROM scored;

CREATE OR REPLACE VIEW final.vw_riesgo_resumen AS
SELECT
    segmento,
    COUNT(*) AS clientes,
    ROUND(SUM(monetario_pen), 2) AS ventas_12m_pen,
    ROUND(SUM(monetario_pen)
          / SUM(SUM(monetario_pen)) OVER () * 100, 2) AS participacion_pct
FROM final.vw_cliente_riesgo
GROUP BY segmento
ORDER BY ventas_12m_pen DESC;

-- ============================================================================
-- 7. MARKETING
-- ============================================================================
CREATE OR REPLACE VIEW final.vw_marketing_canal AS
WITH base AS (
    SELECT
        canal,
        SUM(impresiones::integer)           AS impresiones,
        SUM(clics::integer)                 AS clics,
        SUM(leads::integer)                 AS leads,
        SUM(conversiones::integer)          AS conversiones,
        SUM(costo_pen::numeric)             AS costo_pen,
        SUM(ingresos_atribuidos_pen::numeric) AS ingresos_pen
    FROM final.stg_campanias
    GROUP BY canal
)
SELECT
    canal,
    impresiones,
    clics,
    leads,
    conversiones,
    ROUND(costo_pen, 2) AS costo_pen,
    ROUND(ingresos_pen, 2) AS ingresos_pen,
    ROUND(clics::numeric / NULLIF(impresiones, 0) * 100, 2) AS ctr_pct,
    ROUND(costo_pen / NULLIF(leads, 0), 2) AS cpl_pen,
    ROUND(costo_pen / NULLIF(conversiones, 0), 2) AS cac_pen,
    ROUND(conversiones::numeric / NULLIF(leads, 0) * 100, 2) AS conversion_lead_pct,
    ROUND(ingresos_pen / NULLIF(costo_pen, 0), 2) AS roas
FROM base
ORDER BY roas DESC;

-- ============================================================================
-- 8. PRESUPUESTO VS REAL
-- ============================================================================
CREATE OR REPLACE VIEW final.vw_presupuesto_area AS
WITH real AS (
    SELECT area, SUM(monto_pen::numeric) AS real_pen
    FROM final.stg_gastos
    GROUP BY area
), ppto AS (
    SELECT area, SUM(presupuesto_pen::numeric) AS presupuesto_pen
    FROM final.stg_presupuesto
    GROUP BY area
)
SELECT
    a.area,
    ROUND(COALESCE(p.presupuesto_pen, 0), 2) AS presupuesto_pen,
    ROUND(COALESCE(r.real_pen, 0), 2) AS real_pen,
    ROUND(COALESCE(r.real_pen, 0) - COALESCE(p.presupuesto_pen, 0), 2) AS desviacion_pen,
    ROUND(COALESCE(r.real_pen, 0) / NULLIF(p.presupuesto_pen, 0) * 100, 2) AS ejecucion_pct,
    CASE WHEN COALESCE(r.real_pen, 0) <= COALESCE(p.presupuesto_pen, 0)
         THEN 'Favorable' ELSE 'Desfavorable' END AS calificacion
FROM real r
FULL OUTER JOIN ppto p USING (area)
JOIN (SELECT DISTINCT area FROM final.stg_gastos
      UNION SELECT DISTINCT area FROM final.stg_presupuesto) a USING (area)
ORDER BY real_pen DESC;

-- ============================================================================
-- 9. INVENTARIO (FLUJO, NO STOCK)
-- ============================================================================
CREATE OR REPLACE VIEW final.vw_inventario_flujo AS
WITH mov AS (
    SELECT
        i.producto_id,
        p.nombre,
        p.categoria,
        i.tipo_movimiento,
        i.cantidad::integer AS cantidad,
        i.costo_unitario_pen::numeric(12,2) AS costo
    FROM final.stg_inventario i
    LEFT JOIN final.stg_productos p USING (producto_id)
)
SELECT
    producto_id,
    nombre,
    categoria,
    COALESCE(SUM(CASE WHEN tipo_movimiento = 'Entrada' THEN cantidad END), 0) AS entradas,
    COALESCE(SUM(CASE WHEN tipo_movimiento = 'Salida' THEN cantidad END), 0) AS salidas,
    COALESCE(SUM(CASE WHEN tipo_movimiento = 'Ajuste' THEN cantidad END), 0) AS ajustes,
    COALESCE(SUM(cantidad), 0) AS balance_movimientos,
    ROUND(COALESCE(SUM(CASE WHEN tipo_movimiento = 'Salida'
                            THEN cantidad * costo END), 0), 2) AS valor_salidas_pen,
    CASE
        WHEN categoria = 'Servicios' THEN 'No aplica: servicio'
        WHEN COALESCE(SUM(cantidad), 0) < 0 THEN 'Revisar: falta stock inicial'
        ELSE 'Balance no negativo (aparente)'
    END AS situacion
FROM mov
GROUP BY producto_id, nombre, categoria
ORDER BY valor_salidas_pen DESC;

-- ============================================================================
-- 10. SCORECARD EJECUTIVO
-- ============================================================================
CREATE OR REPLACE VIEW final.vw_scorecard AS
SELECT 'Comercial' AS dominio, 'Ventas netas' AS indicador,
       ROUND(SUM(venta_neta_pen), 2)::text AS valor, 'PEN' AS unidad
FROM final.venta
UNION ALL
SELECT 'Comercial', 'Margen bruto', ROUND(SUM(margen_bruto_pen), 2)::text, 'PEN'
FROM final.venta
UNION ALL
SELECT 'Comercial', 'Margen %',
       ROUND(SUM(margen_bruto_pen) / NULLIF(SUM(venta_neta_pen), 0) * 100, 2)::text, '%'
FROM final.venta
UNION ALL
SELECT 'Comercial', 'Órdenes', COUNT(DISTINCT venta_id)::text, 'conteo'
FROM final.venta
UNION ALL
SELECT 'Clientes', 'Clientes con compra', COUNT(DISTINCT cliente_id)::text, 'conteo'
FROM final.venta
UNION ALL
SELECT 'Marketing', 'ROAS global',
       ROUND(SUM(ingresos_atribuidos_pen::numeric)
             / NULLIF(SUM(costo_pen::numeric), 0), 2)::text, 'ratio'
FROM final.stg_campanias
UNION ALL
SELECT 'Finanzas', 'Ejecución presupuestal %',
       ROUND(SUM(monto_pen::numeric)
             / NULLIF((SELECT SUM(presupuesto_pen::numeric)
                       FROM final.stg_presupuesto), 0) * 100, 2)::text, '%'
FROM final.stg_gastos
UNION ALL
SELECT 'Operaciones', 'Movimientos de inventario', COUNT(*)::text, 'conteo'
FROM final.stg_inventario
UNION ALL
SELECT 'Operaciones', 'Productos con balance negativo',
       COUNT(*)::text, 'conteo'
FROM final.vw_inventario_flujo
WHERE categoria <> 'Servicios' AND balance_movimientos < 0;

-- ============================================================================
-- 11. PRIORIDADES DEL PLAN DE ACCIÓN
-- ============================================================================
CREATE TABLE final.prioridades (
    prioridad   integer PRIMARY KEY,
    iniciativa  text NOT NULL,
    impacto     text NOT NULL,
    esfuerzo    text NOT NULL,
    horizonte   text NOT NULL,
    responsable text NOT NULL,
    kpi         text NOT NULL
);

INSERT INTO final.prioridades VALUES
    (1, 'Plan de retención para clientes en riesgo', 'Alto', 'Medio', '60 días', 'Comercial / KAM', 'Retención y ventas 12M'),
    (2, 'Reasignar Email/Eventos a Google/Meta', 'Medio', 'Bajo', '90 días', 'Marketing', 'ROAS y CAC'),
    (3, 'Mejorar mix con Servicios y Mobiliario', 'Alto', 'Alto', '2 trimestres', 'Comercial / Producto', 'Margen bruto'),
    (4, 'Auditar calibración de gastos', 'Alto', 'Medio', '30 días', 'Finanzas / Datos', 'Resultado coherente'),
    (5, 'Cargar stock inicial y excluir servicios', 'Medio', 'Medio', '45 días', 'Operaciones', 'Balance negativo = 0'),
    (6, 'Publicar tablero BI con RLS', 'Alto', 'Medio', '30 días', 'BI / Datos', '12 controles OK');

-- ============================================================================
-- 12. CONSULTAS PARA LA PRESENTACIÓN
-- ============================================================================
-- P1. Serie anual.
SELECT * FROM final.vw_kpi_anual;

-- P2. Comparación YTD.
SELECT * FROM final.vw_yoy_ytd;

-- P3. Categorías y variación.
SELECT * FROM final.vw_categoria_ytd;

-- P4. Segmentos de riesgo.
SELECT * FROM final.vw_riesgo_resumen;

-- P5. Marketing por canal.
SELECT * FROM final.vw_marketing_canal;

-- P6. Presupuesto por área.
SELECT * FROM final.vw_presupuesto_area;

-- P7. Inventario: prioridades y alertas.
SELECT * FROM final.vw_inventario_flujo WHERE categoria <> 'Servicios'
ORDER BY valor_salidas_pen DESC;

-- P8. Scorecard.
SELECT * FROM final.vw_scorecard;

-- P9. Plan de acción.
SELECT * FROM final.prioridades ORDER BY prioridad;

ANALYZE final.stg_ventas;
ANALYZE final.stg_gastos;
ANALYZE final.stg_inventario;
