# Limpieza y transformación con criterio

> Limpiar no es borrar. Es aplicar reglas explícitas que acercan los datos a su propósito, midiendo y documentando el efecto.

---

## 1. Principios

1. **Conserva el crudo.** Nunca sobrescribas el archivo original.
2. **Separa capas.** `raw` → `staging` → `marts`.
3. **Una regla, una justificación.**
4. **Mide antes y después.** Filas, nulos, totales.
5. **Automatiza.** Script o consulta versionada.
6. **Documenta.** Qué cambió, cuántas filas, por qué.
7. **Valida.** No confíes en que la transformación funcionó.

---

## 2. Tratamiento de nulos

### Diagnóstico

```python
df.isna().sum()
df["segmento"].value_counts(dropna=False)
```

### Opciones

| Opción | Cuándo | Riesgo |
|---|---|---|
| Eliminar fila | El nulo impide el análisis y es poco frecuente | Pierdes información de otras columnas |
| Eliminar columna | Casi toda nula o irrelevante | Puedes perder una variable útil |
| Imputar con valor de negocio | Existe un valor por defecto justificado | Distorsiona distribuciones |
| Imputar con media/mediana | Análisis exploratorio, con justificación | Reduce varianza, oculta incertidumbre |
| Dejar nulo y documentar | El nulo significa "no aplica" | Requiere manejar en cálculos |
| Modelar el nulo | El hecho de faltar es informativo | Complejidad |

### Regla

No imputes una columna clave para un KPI sin aprobación del dueño del dato. Un nulo en `venta_neta` no es cero: es un problema.

### Ejemplo

```python
# Crear indicador antes de imputar
df["telefono_missing"] = df["telefono"].isna()

# Imputar solo para un análisis específico, documentado
df["telefono_contacto"] = df["telefono"].fillna("Sin registro")
```

---

## 3. Duplicados

### Exactos

```python
df = df.drop_duplicates()
```

### Por clave

```python
df = df.drop_duplicates(subset=["venta_id", "linea"], keep="first")
```

Pero antes pregúntate:

- ¿Por qué hay duplicados?
- ¿Cuál conservar?
- ¿Los registros difieren en alguna columna?
- ¿El duplicado viene del origen o de un join?

### Deduplicación con criterio y orden

```sql
WITH ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY cliente_id
               ORDER BY fecha_actualizacion DESC
           ) AS rn
    FROM clientes_staging
)
SELECT * FROM ranked WHERE rn = 1;
```

Documenta el criterio de orden: el más reciente, el más completo, el validado.

### Duplicados después de un join

Si `ventas` tiene 6 500 filas y el join con `clientes` devuelve 6 600, hay 100 filas extra. No lo arregles con `DISTINCT`; investiga la dimensión.

---

## 4. Tipos de datos

### Fechas

```python
df["fecha"] = pd.to_datetime(df["fecha"], errors="coerce", format="%Y-%m-%d")
invalidas = df["fecha"].isna().sum()
```

```sql
-- PostgreSQL
ALTER TABLE ventas
ALTER COLUMN fecha TYPE DATE USING fecha::DATE;
```

Si hay fechas ambiguas (`01/02/2026`), define el formato antes de convertir. No dejes que el motor adivine.

### Números

```python
df["venta_neta_pen"] = (
    df["venta_neta_pen"]
    .astype(str)
    .str.replace("S/", "", regex=False)
    .str.replace(",", "", regex=False)
    .astype(float)
)
```

Cuidado con separadores decimales: en algunos archivos `1.234,56` significa mil doscientos treinta y cuatro con cincuenta y seis.

### Texto

```python
df["canal"] = df["canal"].str.strip().str.title()
```

### Booleanos

```python
mapa = {"Sí": True, "Si": True, "No": False, "N": False}
df["activo"] = df["activo"].map(mapa)
```

Si aparecen valores no mapeados, se convierten en `NaN`. Verifica.

---

## 5. Normalización de categorías

### Problema

```text
Online, online, ON LINE, On-line, Web
```

### Solución

1. Define el catálogo canónico.
2. Crea un mapeo explícito.
3. Aplica y registra los no mapeados.
4. Valida que no queden variantes.

```python
mapa_canal = {
    "online": "Online",
    "web": "Online",
    "on line": "Online",
    "tienda": "Tienda",
    "corporativo": "Corporativo",
    "distribuidor": "Distribuidor",
}
df["canal_limpio"] = df["canal"].str.strip().str.lower().map(mapa_canal)
df.loc[df["canal_limpio"].isna(), "canal"].unique()
```

No uses `title()` a ciegas: puede romper siglas (`B2B` → `B2b`).

---

## 6. Valores atípicos

### No elimines por reflejo

Un outlier puede ser:

- El cliente más importante.
- Un error de decimal.
- Un pedido de prueba.
- Un evento extraordinario.

### Estrategia

1. Marca el outlier, no lo borres.
2. Investiga con el dueño del dato.
3. Decide y documenta.
4. Si excluyes, reporta el resultado con y sin exclusión.

```python
q1, q3 = df["venta_neta_pen"].quantile([0.25, 0.75])
iqr = q3 - q1
df["outlier_venta"] = (
    (df["venta_neta_pen"] < q1 - 1.5*iqr) |
    (df["venta_neta_pen"] > q3 + 1.5*iqr)
)
```

---

## 7. Estandarización de claves

### Problema

`C001`, `c001 `, `C-001` pueden referirse al mismo cliente.

### Solución

```python
df["cliente_id"] = (
    df["cliente_id"].astype(str).str.strip().str.upper()
)
```

Si hay formatos estructuralmente distintos, crea una tabla de mapeo. No fuerces una regla que puede unir clientes distintos.

### Verificación

```sql
SELECT COUNT(*) FROM ventas v
LEFT JOIN clientes c ON c.cliente_id = v.cliente_id
WHERE c.cliente_id IS NULL;
```

---

## 8. Fechas y zonas horarias

- Almacena `DATE` para días y `TIMESTAMP` para eventos.
- Define zona horaria (Perú: UTC−5, sin horario de verano).
- No compares fechas con texto.
- Para rangos, usa `>= inicio AND < fin_siguiente`.
- Documenta la fecha de corte.

```sql
WHERE fecha >= DATE '2026-01-01'
  AND fecha <  DATE '2027-01-01'
```

---

## 9. Agregaciones y granularidad

Antes de agregar:

- ¿Una fila representa una línea o una transacción?
- ¿La métrica es aditiva? (ventas sí; margen % no)
- ¿Hay que deduplicar primero?
- ¿El join multiplicó filas?

### Métricas no aditivas

No sumes porcentajes. Recalcula:

```sql
-- Mal
SUM(margen_pct)

-- Bien
SUM(margen_bruto_pen) / NULLIF(SUM(venta_neta_pen), 0)
```

---

## 10. Pipeline de limpieza en pandas

```python
import pandas as pd

def limpiar_ventas(ruta: str) -> pd.DataFrame:
    df = pd.read_csv(ruta, parse_dates=["fecha"])
    df.columns = [c.strip().lower() for c in df.columns]
    df["canal"] = df["canal"].str.strip().str.title()
    df = df.drop_duplicates(subset=["venta_id", "linea"])
    df = df[df["cantidad"] > 0]
    df["venta_neta_calc"] = (
        df["cantidad"] * df["precio_unitario_pen"] * (1 - df["descuento_pct"])
    )
    df["diferencia_venta"] = (df["venta_neta_pen"] - df["venta_neta_calc"]).abs()
    return df

ventas = limpiar_ventas("datasets/raw/ventas.csv")
print(ventas.shape)
print(ventas["diferencia_venta"].max())
```

La función debe ser idempotente: ejecutarla dos veces produce el mismo resultado.

---

## 11. Registro de cambios

| Fecha | Regla | Filas afectadas | Impacto en total | Autor |
|---|---|---:|---:|---|
| 2026-12-12 | Normalizar canal | 0 | 0 | Estudiante |
| 2026-12-12 | Eliminar duplicados exactos | 0 | 0 | Estudiante |
| 2026-12-12 | Excluir cantidad <= 0 | 0 | 0 | Estudiante |

En el dataset sintético muchos controles dan 0. En un dataset real, el registro es esencial.

---

## 12. Errores frecuentes

- Sobrescribir el archivo original.
- Imputar sin documentar.
- `dropna()` global sin análisis.
- `drop_duplicates()` sin definir clave.
- Convertir fechas con formatos ambiguos.
- Normalizar texto con reglas que rompen siglas.
- Eliminar outliers para mejorar el R².
- Sumar porcentajes.
- Olvidar validar después de limpiar.
- No registrar filas afectadas.

---

## 13. Práctica

1. Crea una copia de trabajo de `ventas.csv`; no modifiques el original.
2. Convierte tipos y valida fechas.
3. Normaliza `canal`.
4. Verifica duplicados por `(venta_id, linea)`.
5. Recalcula `venta_neta` y compara con la columna original.
6. Marca outliers de venta neta.
7. Genera un registro de cambios con filas afectadas.
8. Escribe una función reproducible y pruébala dos veces.

---

## 14. Referencias

- pandas. *Data cleaning*. <https://pandas.pydata.org/docs/user_guide/missing_data.html>
- pandas. *Duplicated values*. <https://pandas.pydata.org/docs/reference/api/pandas.DataFrame.duplicated.html>
- PostgreSQL. *Data types*. <https://www.postgresql.org/docs/current/datatype.html>
- DAMA International. *DAMA-DMBOK*.

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [01-perfilamiento-calidad.md](01-perfilamiento-calidad.md) · **Siguiente:** [03-validacion-automatizacion.md](03-validacion-automatizacion.md)
