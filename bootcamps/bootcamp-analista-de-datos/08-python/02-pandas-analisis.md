# pandas: análisis y transformación de datos

> pandas es la navaja suiza del analista en Python. Su poder está en combinar operaciones claras sobre tablas, no en escribir código largo.

---

## 1. Series y DataFrame

```python
import pandas as pd

s = pd.Series([100, 200, 300], name="ventas")
df = pd.DataFrame({
    "canal": ["Online", "Tienda", "Online"],
    "venta": [100, 200, 300],
})
```

- **Series:** arreglo etiquetado de una dimensión.
- **DataFrame:** tabla con índice y columnas.
- El índice identifica filas; no es una columna de negocio salvo que lo definas.

---

## 2. Lectura y escritura

```python
ventas = pd.read_csv("datasets/raw/ventas.csv", parse_dates=["fecha"])
clientes = pd.read_csv("datasets/raw/clientes.csv")
productos = pd.read_csv("datasets/raw/productos.csv")

ventas.to_csv("output/ventas_limpias.csv", index=False)
ventas.to_excel("output/ventas.xlsx", index=False)
```

### Opciones útiles

```python
pd.read_csv(
    ruta,
    sep=",",
    encoding="utf-8",
    dtype={"cliente_id": "string", "producto_id": "string"},
    parse_dates=["fecha"],
    na_values=["", "NA", "N/A", "NULL"],
)
```

No dejes que pandas adivine tipos en columnas críticas como IDs: `"001"` puede convertirse en `1`.

### Archivos grandes

```python
for chunk in pd.read_csv(ruta, chunksize=100_000):
    procesar(chunk)
```

O usa `pyarrow`/DuckDB para volúmenes mayores.

---

## 3. Exploración inicial

```python
df.shape
df.head()
df.tail()
df.sample(5, random_state=42)
df.info()
df.describe(include="all").T
df.isna().sum()
df.nunique()
df["canal"].value_counts(dropna=False)
```

### Regla

Antes de transformar, responde:

- ¿Cuántas filas?
- ¿Qué tipos?
- ¿Nulos?
- ¿Duplicados?
- ¿Rangos?
- ¿Categorías?

---

## 4. Selección y filtrado

```python
df["venta_neta_pen"]                       # Series
df[["venta_id", "fecha", "venta_neta_pen"]] # DataFrame
df.loc[df["canal"] == "Online"]            # por etiqueta/condición
df.iloc[0:10]                              # por posición
df.query("canal == 'Online' and venta_neta_pen > 1000")
```

### Condiciones múltiples

```python
filtro = (df["canal"] == "Online") & (df["fecha"] >= "2026-01-01")
df.loc[filtro]
```

Usa `&`, `|`, `~` y paréntesis. No uses `and`/`or` con Series.

### isin

```python
df[df["canal"].isin(["Online", "Corporativo"])]
```

---

## 5. Columnas calculadas

```python
df["margen_pct"] = df["margen_bruto_pen"] / df["venta_neta_pen"]
df["anio"] = df["fecha"].dt.year
df["mes"] = df["fecha"].dt.month
df["anio_mes"] = df["fecha"].dt.to_period("M").astype(str)
```

### np.where

```python
import numpy as np

df["rango_venta"] = np.where(
    df["venta_neta_pen"] >= 10000, "Alta",
    np.where(df["venta_neta_pen"] >= 3000, "Media", "Baja")
)
```

Para muchas condiciones, `pd.cut` o `np.select` son más legibles.

```python
df["rango_venta"] = pd.cut(
    df["venta_neta_pen"],
    bins=[0, 3000, 10000, float("inf")],
    labels=["Baja", "Media", "Alta"],
    right=False,
)
```

---

## 6. Nulos

```python
df.isna().sum()
df["segmento"].isna().mean() * 100
df.dropna(subset=["cliente_id"])
df["segmento"] = df["segmento"].fillna("Sin segmento")
df["telefono_missing"] = df["telefono"].isna()
```

### Cuidado

- `fillna(0)` en una columna de ventas puede convertir "no registrado" en "venta cero".
- `dropna()` global puede eliminar filas valiosas.
- Documenta cada decisión.

---

## 7. Duplicados

```python
df.duplicated().sum()
df[df.duplicated(keep=False)]
df.drop_duplicates(subset=["venta_id", "linea"], keep="first")
```

Antes de eliminar, investiga el origen. Un duplicado puede venir de un join, no del archivo.

---

## 8. Tipos y texto

```python
df["fecha"] = pd.to_datetime(df["fecha"], errors="coerce")
df["cliente_id"] = df["cliente_id"].astype("string").str.strip().str.upper()
df["canal"] = df["canal"].str.strip().str.title()
df["nombre"].str.len()
df["nombre"].str.contains("Laptop", case=False, na=False)
```

### Fechas

```python
df["fecha"].dt.year
df["fecha"].dt.month
df["fecha"].dt.day_name()
df["fecha"].dt.to_period("M")
```

### Errores de conversión

```python
invalidas = df.loc[df["fecha"].isna(), "fecha_original"]
```

Si `errors="coerce"`, los valores inválidos se vuelven `NaT`. Regístralos.

---

## 9. Ordenar y renombrar

```python
df.sort_values(["canal", "venta_neta_pen"], ascending=[True, False])
df.rename(columns={"venta_neta_pen": "venta_neta"})
df.columns = df.columns.str.strip().str.lower()
```

---

## 10. GroupBy

```python
resumen = (
    df.groupby("canal", as_index=False)
      .agg(
          venta=("venta_neta_pen", "sum"),
          margen=("margen_bruto_pen", "sum"),
          pedidos=("venta_id", "nunique"),
          lineas=("venta_id", "size"),
      )
)
resumen["margen_pct"] = resumen["margen"] / resumen["venta"]
resumen["ticket"] = resumen["venta"] / resumen["pedidos"]
```

### Múltiples dimensiones

```python
df.groupby(["anio", "mes", "canal"], as_index=False).agg(
    venta=("venta_neta_pen", "sum")
)
```

### aggregate con varias funciones

```python
df.groupby("canal")["venta_neta_pen"].agg(["sum", "mean", "median", "count"])
```

### transform

```python
df["participacion_canal"] = (
    df["venta_neta_pen"] /
    df.groupby("canal")["venta_neta_pen"].transform("sum")
)
```

`transform` devuelve un valor por fila, manteniendo el índice.

---

## 11. Merge y concat

### Merge

```python
ventas_clientes = ventas.merge(
    clientes,
    on="cliente_id",
    how="left",
    validate="many_to_one",
    suffixes=("", "_cliente"),
)
```

`validate` detecta cardinalidad inesperada:

- `one_to_one`
- `one_to_many`
- `many_to_one`
- `many_to_many`

### Verificar filas

```python
antes = len(ventas)
despues = len(ventas_clientes)
assert antes == despues, f"El merge cambió filas: {antes} -> {despues}"
```

### Concat

```python
pd.concat([ventas_2025, ventas_2026], ignore_index=True)
```

- `axis=0`: apilar filas.
- `axis=1`: unir columnas por índice (cuidado con desalineación).

### Join vs merge

`merge` es la función principal para unir por claves. `join` usa el índice y es menos explícito para análisis.

---

## 12. Pivot y melt

### Pivot

```python
pivot = df.pivot_table(
    index="canal",
    columns="anio",
    values="venta_neta_pen",
    aggfunc="sum",
    fill_value=0,
)
```

### Melt

```python
largo = pivot.reset_index().melt(
    id_vars="canal",
    var_name="anio",
    value_name="venta",
)
```

Formato largo para graficar; formato ancho para reportes.

---

## 13. Series temporales

```python
diario = (
    df.set_index("fecha")
      .resample("D")["venta_neta_pen"]
      .sum()
)
mensual = diario.resample("MS").sum()
media_movil_7 = diario.rolling(7).mean()
variacion = mensual.pct_change()
```

### Fechas faltantes

```python
diario = diario.asfreq("D", fill_value=0)
```

No confundas un día sin ventas con un dato faltante. Decide y documenta.

### Comparación interanual

```python
mensual["variacion_yoy"] = mensual.pct_change(12)
```

Requiere serie mensual completa.

---

## 14. Análisis exploratorio

```python
import matplotlib.pyplot as plt
import seaborn as sns

sns.set_theme(style="whitegrid")
fig, ax = plt.subplots(figsize=(10, 5))
sns.lineplot(data=mensual.reset_index(), x="fecha", y="venta_neta_pen", ax=ax)
ax.set_title("Ventas mensuales")
ax.set_xlabel("Fecha")
ax.set_ylabel("Soles")
fig.tight_layout()
fig.savefig("output/ventas_mensuales.png", dpi=150)
```

### Preguntas

- ¿Tendencia?
- ¿Estacionalidad?
- ¿Outliers?
- ¿Cambios de nivel?
- ¿Segmentos con comportamiento distinto?

---

## 15. Ejemplo integrador

```python
import pandas as pd

ventas = pd.read_csv("datasets/raw/ventas.csv", parse_dates=["fecha"])
clientes = pd.read_csv("datasets/raw/clientes.csv")

base = ventas.merge(clientes, on="cliente_id", how="left", validate="many_to_one")
base["anio"] = base["fecha"].dt.year

resumen = (
    base.groupby(["anio", "segmento"], as_index=False)
        .agg(
            venta=("venta_neta_pen", "sum"),
            margen=("margen_bruto_pen", "sum"),
            pedidos=("venta_id", "nunique"),
        )
)
resumen["margen_pct"] = resumen["margen"] / resumen["venta"]
resumen["ticket"] = resumen["venta"] / resumen["pedidos"]

print(resumen.sort_values(["anio", "venta"], ascending=[True, False]))
resumen.to_csv("output/resumen_segmento.csv", index=False)
```

---

## 16. Rendimiento

- Usa tipos adecuados (`category` para dimensiones de baja cardinalidad).
- Evita `apply` fila por fila si hay una operación vectorizada.
- Filtra temprano.
- Selecciona solo columnas necesarias.
- Usa `query` para legibilidad, no para magia.
- Para archivos grandes, `chunksize`, Parquet o DuckDB.
- Mide con `%timeit` o `time.perf_counter`.

```python
df["canal"] = df["canal"].astype("category")
```

---

## 17. Errores frecuentes

- No fijar `parse_dates`.
- Perder ceros a la izquierda en IDs.
- Hacer merge sin `validate`.
- Usar `inplace=True` y perder legibilidad.
- Encadenar asignaciones sobre una vista (SettingWithCopyWarning).
- Confundir `count` (no nulos) con `size` (filas).
- Sumar porcentajes.
- Ignorar el índice al concatenar.
- Graficar sin ordenar fechas.
- No documentar filtros.

---

## 18. Práctica

1. Carga ventas, clientes y productos.
2. Perfila y documenta nulos y duplicados.
3. Cruza ventas con clientes y productos validando cardinalidad.
4. Calcula ventas, margen y ticket por canal y año.
5. Serie mensual con media móvil de 3 meses.
6. Top 10 productos por margen.
7. Exporta un Excel con dos hojas.
8. Escribe un párrafo con 3 hallazgos y una limitación.

---

## 19. Referencias

- pandas User Guide. <https://pandas.pydata.org/docs/user_guide/>
- pandas API. <https://pandas.pydata.org/docs/reference/>
- McKinney, W. *Python for Data Analysis*.
- Seaborn. <https://seaborn.pydata.org/tutorial.html>
- Matplotlib. <https://matplotlib.org/stable/tutorials/>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [01-python-fundamentos.md](01-python-fundamentos.md) · **Siguiente:** [03-apis-sql-automatizacion.md](03-apis-sql-automatizacion.md)
