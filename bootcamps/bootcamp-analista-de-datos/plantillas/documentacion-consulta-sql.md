# Plantilla — Documentación de consulta SQL

> Toda consulta que se comparte o se usa en un dashboard debe poder entenderse, validarse y reproducirse sin preguntarle al autor.

---

## 1. Encabezado

```sql
-- ============================================================
-- Proyecto: 
-- Archivo: 
-- Autor: 
-- Fecha: 
-- Versión: 
-- Motor: PostgreSQL / SQL Server / MySQL
-- ============================================================
```

---

## 2. Objetivo

**Pregunta que responde:**

**Decisión que apoya:**

**Audiencia:**

---

## 3. Fuentes

| Tabla / vista | Grano | Filas aproximadas | Notas |
|---|---|---:|---|
| | | | |

**Periodo consultado:**

**Filtros aplicados:**

**Exclusiones:**

---

## 4. Lógica

1. Se seleccionan las columnas...
2. Se filtran...
3. Se agrupan por...
4. Se calculan...
5. Se ordenan...

**Grano del resultado:**

**Una fila representa:**

---

## 5. Consulta

```sql
WITH base AS (
    SELECT ...
)
SELECT ...
FROM base
WHERE ...
GROUP BY ...
ORDER BY ...;
```

---

## 6. Validaciones

| Chequeo | Consulta / método | Resultado esperado | Resultado obtenido |
|---|---|---|---|
| Filas base | `SELECT COUNT(*) FROM ...` | | |
| Sin duplicados | `GROUP BY ... HAVING COUNT(*) > 1` | 0 filas | |
| Totales | Comparar con fuente | Igual | |
| Nulos | `IS NULL` | 0 o justificados | |
| Periodo | `MIN/MAX(fecha)` | Cobertura completa | |

---

## 7. Supuestos y limitaciones

- **Supuesto 1:**
- **Supuesto 2:**
- **Limitación 1:**
- **Limitación 2:**

---

## 8. Resultado

**Filas devueltas:**

**Columnas:**

**Tiempo de ejecución:**

**Plan relevante** (`EXPLAIN`):

---

## 9. Notas de mantenimiento

- Dependencias:
- Cambios de esquema que romperian la consulta:
- Dueño:
- Frecuencia de uso:
- Última revisión:

---

## 10. Ejemplo completo

```sql
-- ============================================================
-- Proyecto: Análisis comercial
-- Archivo: sql/ventas_por_canal.sql
-- Autor: Estudiante
-- Fecha: 2026-12-12
-- Motor: PostgreSQL
-- Objetivo: ventas, margen y ticket por canal en 2026
-- Grano: una fila por canal
-- ============================================================

SELECT
    canal,
    COUNT(DISTINCT venta_id) AS transacciones,
    SUM(venta_neta_pen) AS venta_neta,
    SUM(margen_bruto_pen) AS margen_bruto,
    SUM(margen_bruto_pen) / NULLIF(SUM(venta_neta_pen), 0) AS margen_pct,
    SUM(venta_neta_pen) / NULLIF(COUNT(DISTINCT venta_id), 0) AS ticket_promedio
FROM ventas
WHERE fecha >= DATE '2026-01-01'
  AND fecha <  DATE '2027-01-01'
GROUP BY canal
ORDER BY venta_neta DESC;
```

**Validación:** la suma de `venta_neta` por canal debe igualar la suma total del mismo periodo. Verificar con una consulta independiente.

---

**Plantilla relacionada:** [Definición de KPI](definicion-kpi.md) · [Checklist de calidad](checklist-calidad-datos.md)
