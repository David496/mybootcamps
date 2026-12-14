# Perfilamiento y dimensiones de calidad

> Perfilar es hacer visible lo que no sabes del dataset. Sin perfilado, la limpieza es adivinanza.

---

## 1. Perfilado básico

### Con pandas

```python
import pandas as pd

df = pd.read_csv("datasets/raw/ventas.csv", parse_dates=["fecha"])
print(df.shape)
print(df.dtypes)
print(df.isna().sum().sort_values(ascending=False).head(10))
print(df.describe(include="all").T)
print(df.nunique().sort_values(ascending=False))
```

### Con SQL

```sql
SELECT
    COUNT(*) AS filas,
    COUNT(DISTINCT venta_id) AS ventas_distintas,
    COUNT(*) FILTER (WHERE fecha IS NULL) AS fechas_nulas,
    MIN(fecha) AS fecha_min,
    MAX(fecha) AS fecha_max
FROM ventas;
```

### Qué buscar

- Columnas con un solo valor (no aportan).
- Columnas con muchos nulos.
- Tipos inesperados (fecha como texto).
- Claves que no son únicas.
- Categorías con variantes.
- Rangos imposibles.

---

## 2. Completitud

### Métrica

```text
completitud = valores no nulos / total de filas
```

```sql
SELECT
    COUNT(*) AS total,
    COUNT(segmento) AS con_segmento,
    COUNT(*) - COUNT(segmento) AS sin_segmento,
    ROUND(100.0 * COUNT(segmento) / COUNT(*), 2) AS completitud_pct
FROM clientes;
```

### Interpretación

Un nulo puede significar:

- No aplica.
- No se registró.
- Se perdió en la integración.
- El cliente no quiso responder.

Cada caso requiere una decisión distinta. No imputes hasta entender.

---

## 3. Unicidad

### Duplicados exactos

```python
df.duplicated().sum()
df[df.duplicated(keep=False)].sort_values("venta_id").head(20)
```

### Duplicados por clave

```python
df.duplicated(subset=["venta_id", "linea"]).sum()
```

```sql
SELECT venta_id, linea, COUNT(*) AS veces
FROM ventas
GROUP BY venta_id, linea
HAVING COUNT(*) > 1;
```

### Claves de dimensión

```sql
SELECT cliente_id, COUNT(*) AS veces
FROM clientes
GROUP BY cliente_id
HAVING COUNT(*) > 1;
```

Si una dimensión tiene duplicados, cualquier join con hechos puede multiplicar filas. Este es el error más costoso en reporting.

### Duplicados "de negocio"

Dos registros con distinto ID pero mismo cliente, correo o RUC pueden ser duplicados reales. Detecta con reglas:

```sql
SELECT lower(trim(nombre)) AS nombre_norm, COUNT(*)
FROM clientes
GROUP BY 1
HAVING COUNT(*) > 1;
```

---

## 4. Consistencia

### Formatos

| Problema | Ejemplo | Solución |
|---|---|---|
| Mayúsculas | `Lima`, `LIMA`, `lima` | `UPPER`/`LOWER` + `TRIM` |
| Espacios | `" Lima "` | `TRIM` |
| Fechas | `2026-01-05`, `05/01/2026` | Parseo explícito |
| Decimales | `1234.5`, `1234,5` | Normalizar separador |
| Categorías | `Online`, `online`, `On-line` | Mapeo documentado |
| Nulos | `NULL`, `""`, `"N/A"`, `-1` | Regla explícita |

### Reglas de negocio

```sql
-- Descuentos fuera de rango
SELECT * FROM ventas WHERE descuento_pct < 0 OR descuento_pct > 1;

-- Cantidades no positivas
SELECT * FROM ventas WHERE cantidad <= 0;

-- Ventas netas negativas
SELECT * FROM ventas WHERE venta_neta_pen < 0;

-- Fechas futuras
SELECT * FROM ventas WHERE fecha > CURRENT_DATE;
```

### Consistencia aritmética

```sql
SELECT COUNT(*) AS inconsistentes
FROM ventas
WHERE ABS(venta_neta_pen - cantidad * precio_unitario_pen * (1 - descuento_pct)) > 0.01
   OR ABS(margen_bruto_pen - (venta_neta_pen - costo_total_pen)) > 0.01;
```

Debe devolver 0 en el dataset sintético. Si no, investiga redondeos o reglas.

---

## 5. Validez

La validez comprueba que los valores pertenecen al dominio permitido.

```sql
SELECT DISTINCT canal FROM ventas;
SELECT DISTINCT tipo_movimiento FROM inventario_movimientos;
SELECT DISTINCT area FROM gastos;
```

Si aparece una categoría no documentada, decide:

- ¿Es un error de captura?
- ¿Es una categoría nueva legítima?
- ¿Debe mapearse a otra?

### Dominios con CHECK

```sql
ALTER TABLE ventas
ADD CONSTRAINT chk_ventas_canal
CHECK (canal IN ('Tienda', 'Online', 'Corporativo', 'Distribuidor'));
```

Los CHECK protegen la entrada, pero no corrigen datos históricos.

---

## 6. Exactitud

La exactitud compara el dato con la realidad o con una fuente autoritativa.

### Conciliación

| Fuente | Total | Diferencia | Explicación |
|---|---:|---:|---|
| ERP | 40 550 916.45 | — | Fuente operativa |
| Dataset | 40 550 916.45 | 0.00 | Carga completa |
| Reporte gerencial | 40 500 000.00 | 50 916.45 | Redondeo/filtro |

Sin una fuente independiente, no puedes afirmar exactitud. Puedes afirmar consistencia interna.

### Muestreo manual

Selecciona 20 registros y verifica contra el sistema original. Documenta el resultado. No es prueba estadística, pero detecta errores sistemáticos.

---

## 7. Actualidad

- ¿Cuál es la fecha de corte?
- ¿Cuándo se actualizó por última vez?
- ¿Hay retraso conocido?
- ¿El dashboard muestra la fecha de actualización?
- ¿El proceso es diario, semanal o mensual?

Un dato "correcto" de hace un mes puede ser inútil para una decisión de hoy.

---

## 8. Integridad referencial

### Huérfanos

```sql
SELECT COUNT(*) AS ventas_sin_cliente
FROM ventas v
LEFT JOIN clientes c ON c.cliente_id = v.cliente_id
WHERE c.cliente_id IS NULL;
```

```sql
SELECT COUNT(*) AS productos_sin_proveedor
FROM productos p
LEFT JOIN proveedores pr ON pr.proveedor_id = p.proveedor_id
WHERE p.proveedor_id IS NOT NULL AND pr.proveedor_id IS NULL;
```

### Cardinalidad

Antes de unir:

```sql
SELECT COUNT(*) FROM clientes;                       -- 80
SELECT COUNT(DISTINCT cliente_id) FROM clientes;      -- 80
```

Si difieren, hay duplicados. Si el join de ventas con clientes devuelve más filas que ventas, la dimensión no es única.

---

## 9. Valores atípicos

### Detección univariada

```python
q1, q3 = s.quantile([0.25, 0.75])
iqr = q3 - q1
outliers = df[(s < q1 - 1.5*iqr) | (s > q3 + 1.5*iqr)]
```

### Detección por regla de negocio

- Venta mayor a S/ 1 000 000.
- Cantidad mayor a 1 000 unidades.
- Descuento mayor a 50 %.
- Fecha anterior al inicio del negocio.

### Decisión

| Causa | Acción |
|---|---|
| Error de captura | Corregir contra fuente |
| Duplicado | Eliminar duplicado |
| Evento real | Mantener y documentar |
| Caso extremo válido | Analizar por separado |
| Dato imposible | Excluir con justificación |

---

## 10. Perfilado de texto

```python
df["nombre"].str.len().describe()
df["nombre"].str.contains(r"\s{2,}", regex=True).sum()
df["nombre"].str.strip().ne(df["nombre"]).sum()
df["nombre"].str.lower().duplicated().sum()
```

Problemas típicos:

- Espacios al inicio/fin.
- Dobles espacios.
- Caracteres invisibles.
- Tildes inconsistentes.
- Nombres con números.
- Correos inválidos.

---

## 11. Reporte de perfilado

Una tabla como esta resume el estado:

| Columna | Tipo | Nulos | Distintos | Rango / categorías | Problema | Acción |
|---|---|---:|---:|---|---|---|
| cliente_id | texto | 0 | 80 | — | Ninguno | — |
| fecha | fecha | 0 | 1 065 | 2024-01-01 a 2026-11-30 | Ninguno | — |
| descuento_pct | decimal | 0 | 8 | 0 a 0.25 | Ninguno | — |
| canal | texto | 0 | 4 | Tienda, Online, Corporativo, Distribuidor | Ninguno | — |

Para un dataset real, añade columnas de severidad y responsable.

---

## 12. Ejercicio

1. Perfila `ventas.csv`, `clientes.csv` y `productos.csv`.
2. Calcula completitud de cada columna.
3. Verifica unicidad de `cliente_id` y `producto_id`.
4. Comprueba la fórmula de venta neta y margen.
5. Busca huérfanos.
6. Identifica outliers de venta neta con Tukey.
7. Escribe un informe de 10 líneas con los 3 problemas principales y su impacto potencial.

---

## 13. Referencias

- DAMA International. *DAMA-DMBOK*, capítulos de calidad de datos.
- pandas. *Data cleaning*. <https://pandas.pydata.org/docs/user_guide/missing_data.html>
- Great Expectations. *Expectations*. <https://docs.greatexpectations.io/docs/>
- PostgreSQL. *Constraints*. <https://www.postgresql.org/docs/current/ddl-constraints.html>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [02-limpieza-transformacion.md](02-limpieza-transformacion.md)
