# Tablas dinámicas, limpieza y Power Query

> Power Query es la diferencia entre "limpiar el archivo otra vez cada mes" y construir un proceso que se ejecuta con un clic. Es una de las habilidades con mejor retorno para un analista.

---

## 1. Tablas dinámicas

Una tabla dinámica resume datos por filas, columnas, valores y filtros. Es la herramienta de exploración más rápida de Excel.

### Crear

1. Selecciona la tabla de datos.
2. Insertar → Tabla dinámica.
3. Elige hoja nueva.
4. Arrastra campos:
   - Filas: dimensiones (canal, categoría, mes).
   - Columnas: segunda dimensión.
   - Valores: métricas (suma de ventas, margen).
   - Filtros: segmentadores.

### Configuración importante

- **Resumir por:** suma, cuenta, promedio, máximo, etc. Verifica que sea coherente con el grano.
- **Mostrar valores como:** % del total, % de fila, diferencia respecto a...
- **Agrupar fechas:** mes, trimestre, año. Crea una tabla calendario si necesitas análisis más complejo.
- **Diseño:** filas y columnas, subtotales, diseño compacto.
- **Opciones:** actualizar al abrir, conservar formato.

### Ejemplo: ventas por canal y categoría

| Filas | Columnas | Valores |
|---|---|---|
| canal | categoria | Suma de venta_neta_pen |
| | | Suma de margen_bruto_pen |

Luego agrega una columna calculada de margen % fuera de la tabla dinámica:

```excel
=SI.ERROR(margen/venta; 0)
```

### Segmentadores

Un segmentador filtra visualmente la tabla y los gráficos conectados. Úsalos para:

- Canal.
- Región.
- Año.
- Categoría.

Conecta varios gráficos a la misma tabla dinámica para que se filtren juntos.

### Gráficos dinámicos

- Selecciona la tabla dinámica → Insertar → Gráfico dinámico.
- Elige el tipo según la pregunta:
  - Barras: comparar categorías.
  - Líneas: evolución temporal.
  - Columnas: comparar periodos.
  - Cascada: contribución a un cambio.
- Evita gráficos 3D y de torta con muchas categorías.

---

## 2. Limpieza de datos en Excel

### 2.1 Duplicados

Datos → Quitar duplicados. **Cuidado:** define qué columnas identifican un registro. En ventas, `venta_id + linea` puede ser la clave; quitar duplicados solo por `venta_id` elimina líneas válidas.

### 2.2 Texto en columnas

Datos → Texto en columnas. Útil para separar por delimitador o ancho fijo. Para datos que se repetirán, prefiere Power Query.

### 2.3 Espacios y caracteres invisibles

```excel
=ESPACIOS(A2)
=LIMPIA(A2)
=SUSTITUIR(A2;CARACTER(160);" ")
```

### 2.4 Fechas como texto

- `FECHAVALOR` convierte si el formato es reconocible.
- Si el formato es `DD/MM/AAAA`, configura la región correcta.
- En Power Query, cambia el tipo a Fecha con configuración regional.

### 2.5 Valores nulos

- No confundas celda vacía con cero.
- Decide: eliminar, imputar, dejar y documentar.
- Para métricas, un nulo puede significar "no aplica" o "no se registró"; no es lo mismo.

### 2.6 Normalización de textos

- Mayúsculas/minúsculas consistentes.
- Eliminar tildes solo si el sistema lo requiere.
- Unificar sinónimos ("Lima", "lima", "LIMA").
- Validar con una lista de categorías.

---

## 3. Power Query

Power Query es un motor de extracción, transformación y carga (ETL) integrado en Excel y Power BI. Registra cada paso y lo repite al actualizar.

### 3.1 Flujo típico

```mermaid
flowchart LR
    A[Origen CSV/Excel/SQL] --> B[Vista previa]
    B --> C[Promover encabezados]
    C --> D[Cambiar tipos]
    D --> E[Limpiar/filtrar]
    E --> F[Combinar/anexar]
    F --> G[Cargar a tabla o modelo]
```

### 3.2 Importar un CSV

1. Datos → Obtener datos → Desde archivo → Desde texto/CSV.
2. Selecciona el archivo.
3. En el editor, revisa delimitador, codificación y tipos.
4. Promueve encabezados.
5. Cambia tipos (fecha, número, texto).
6. Filtra filas inválidas.
7. Carga a una tabla o al modelo de datos.

### 3.3 Transformaciones esenciales

| Transformación | Para qué |
|---|---|
| Promover encabezados | Convertir primera fila en nombres de columna |
| Cambiar tipo | Fecha, número, texto |
| Quitar columnas | Reducir ruido y mejorar rendimiento |
| Filtrar filas | Excluir nulos, pruebas, periodos |
| Reemplazar valores | Unificar categorías |
| Dividir columna | Separar nombre completo, código |
| Extraer | Primeros/últimos caracteres, delimitador |
| Agrupar | Resumir por dimensión |
| Anular dinamización | Convertir columnas en filas |
| Dinamizar columna | Convertir filas en columnas |
| Combinar consultas | Join por clave |
| Anexar consultas | Unir tablas con mismas columnas |
| Ordenar | Preparar para visualización |

### 3.4 Combinar vs anexar

- **Combinar (merge):** une columnas de dos tablas por una clave. Equivale a `JOIN`.
- **Anexar (append):** apila filas de tablas con la misma estructura. Equivale a `UNION ALL`.

### 3.5 Ejemplo: combinar ventas con clientes

1. Consulta `Ventas` desde CSV.
2. Consulta `Clientes` desde CSV.
3. En `Ventas`, Inicio → Combinar consultas → `Clientes`.
4. Selecciona `cliente_id` en ambas.
5. Tipo de combinación: izquierda (mantener todas las ventas).
6. Expande `segmento`, `departamento`, `ciudad`.
7. Verifica que el número de filas no cambie.

**Regla:** antes y después del merge, cuenta filas. Si aumentan, la tabla de clientes tiene claves duplicadas.

### 3.6 Ejemplo: anexar ventas de varios meses

1. Crea una consulta por archivo o una consulta de carpeta.
2. Asegura que las columnas tengan los mismos nombres y tipos.
3. Inicio → Anexar consultas → tres o más tablas.
4. Agrega una columna `archivo_origen` si necesitas trazabilidad.
5. Carga a una tabla.

### 3.7 Parámetros

Un parámetro permite cambiar ruta, periodo o servidor sin editar la consulta.

1. Inicio → Administrar parámetros → Nuevo parámetro.
2. Nombre: `RutaDatos`, tipo texto, valor `C:\datos\`.
3. En la consulta, reemplaza la ruta fija por el parámetro.
4. Documenta cómo cambiarlo.

### 3.8 Lenguaje M

Cada paso se escribe en M. Ejemplo mínimo:

```m
let
    Origen = Csv.Document(File.Contents("C:\datos\ventas.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Encabezados = Table.PromoteHeaders(Origen, [PromoteAllScalars=true]),
    TipoCambiado = Table.TransformColumnTypes(Encabezados, {
        {"fecha", type date},
        {"cantidad", Int64.Type},
        {"venta_neta_pen", type number}
    }),
    FilasFiltradas = Table.SelectRows(TipoCambiado, each [venta_neta_pen] > 0)
in
    FilasFiltradas
```

No necesitas memorizar M al inicio, pero sí entender que cada clic genera código y que puedes editarlo.

### 3.9 Consulta nativa y Query Folding

Si la fuente es una base de datos, Power Query intenta traducir las transformaciones a SQL (query folding). Cuantas más transformaciones se plieguen, menos datos se traen y más rápido es el proceso.

- El plegado se pierde con algunas funciones personalizadas o pasos no traducibles.
- Revisa "Ver consulta nativa" para entender qué se envía.
- Filtra y selecciona columnas temprano.

### 3.10 Errores y validación

- Revisa la columna de errores en Power Query.
- No elimines errores sin investigar.
- Agrega una consulta de validación: filas, nulos, duplicados, claves huérfanas.
- Documenta cada paso con un nombre claro.

---

## 4. Automatización mensual

### Antes

Copiar archivos, limpiar a mano, pegar tablas, rehacer gráficos.

### Después

1. Guarda el archivo nuevo en la carpeta `data/raw` con el mismo nombre o patrón.
2. Abre el libro.
3. Datos → Actualizar todo.
4. Power Query limpia y combina.
5. La tabla dinámica y el dashboard se actualizan.
6. Revisa la hoja de validación.
7. Exporta el reporte.

### Consulta de carpeta

Para archivos mensuales con la misma estructura:

1. Obtener datos → Desde archivo → Desde carpeta.
2. Combina archivos.
3. Agrega columna de nombre de archivo.
4. Filtra extensiones y nombres.
5. Carga.

Esto es mucho más robusto que copiar y pegar.

---

## 5. Buenas prácticas de Power Query

- Nombra las consultas con verbos claros: `Ventas_Crudas`, `Clientes_Limpios`, `Ventas_Enriquecidas`.
- Una consulta, una responsabilidad.
- No mezcles staging y presentación.
- Documenta el origen y los filtros.
- Cambia tipos temprano.
- Elimina columnas innecesarias.
- Valida filas antes/después de combinar.
- Evita pasos redundantes.
- No uses `Columnas dinámicas` sin entender el resultado.
- Ten cuidado con columnas con nombres que cambian mes a mes.

## 6. Errores frecuentes

- Importar con tipos automáticos incorrectos.
- Combinar por una clave con espacios.
- Duplicar filas por una relación muchos a muchos.
- Anexar tablas con columnas distintas.
- Ocultar errores con "Quitar errores" sin revisar.
- Usar Power Query para una transformación que debería estar en SQL.
- No documentar la ruta del archivo.
- Actualizar y no validar.

## 7. Práctica

1. Importa `ventas.csv` y `clientes.csv` con Power Query.
2. Combina por `cliente_id`.
3. Agrega `segmento` y `departamento`.
4. Filtra ventas con `venta_neta_pen > 0`.
5. Agrupa por `canal` y `segmento`, sumando venta y margen.
6. Carga el resultado a una tabla.
7. Crea una tabla dinámica y un gráfico.
8. Documenta los pasos y validaciones.

## 8. Referencias

- Microsoft Learn. *Power Query documentation*. <https://learn.microsoft.com/en-us/power-query/>
- Microsoft Learn. *Query folding*. <https://learn.microsoft.com/en-us/power-query/query-folding-basics>
- Microsoft Support. *Create a PivotTable*. <https://support.microsoft.com/en-us/office/create-a-pivottable-to-analyze-worksheet-data-a9a84538-bfe9-40a9-a8e9-f99134456576>
- Microsoft Learn. *Power Query M function reference*. <https://learn.microsoft.com/en-us/powerquery-m/>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [04-modelo-datos-power-pivot-dax.md](04-modelo-datos-power-pivot-dax.md)
