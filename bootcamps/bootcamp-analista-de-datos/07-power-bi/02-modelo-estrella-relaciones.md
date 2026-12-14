# Modelo estrella, relaciones y tabla calendario

> El modelo es el corazón del reporte. Un visual mal elegido se corrige en minutos; un modelo mal diseñado contamina todas las medidas.

---

## 1. Por qué un modelo dimensional

Un modelo plano (una sola tabla ancha) parece simple, pero:

- Repite datos.
- Aumenta el tamaño.
- Dificulta filtros cruzados.
- Genera medidas inconsistentes.
- No escala.

Un modelo estrella separa:

- **Hechos:** eventos medibles (ventas, movimientos, gastos).
- **Dimensiones:** contexto (cliente, producto, fecha, canal).

```mermaid
erDiagram
    DimClientes ||--o{ FactVentas : filtra
    DimProductos ||--o{ FactVentas : filtra
    DimFecha ||--o{ FactVentas : filtra
    DimVendedores ||--o{ FactVentas : filtra
    FactVentas {
        string venta_id
        int linea
        date fecha
        string cliente_id
        string producto_id
        string vendedor_id
        decimal venta_neta_pen
        decimal margen_bruto_pen
    }
```

---

## 2. Grano

El grano es lo que representa una fila de la tabla de hechos.

En `FactVentas`: **una línea de venta** (`venta_id` + `linea`).

Consecuencias:

- `SUM(venta_neta_pen)` es correcto.
- `COUNTROWS(FactVentas)` cuenta líneas, no pedidos.
- Para contar pedidos: `DISTINCTCOUNT(FactVentas[venta_id])`.
- Para ticket promedio: ventas / pedidos distintos.

Si no defines el grano, cualquier medida puede ser incorrecta.

---

## 3. Dimensiones

### DimClientes

- `cliente_id` (clave)
- nombre
- segmento
- ciudad
- departamento
- fecha_alta
- canal_adquisicion

### DimProductos

- `producto_id`
- nombre
- categoria
- subcategoria
- precio_lista_pen
- costo_unitario_pen
- proveedor_id

### DimVendedores

- `vendedor_id`
- nombre
- zona

### DimFecha

- `Fecha` (clave)
- anio
- trimestre
- mes
- nombre_mes
- dia
- dia_semana
- es_fin_semana
- anio_mes

### Dimensión de canal

Puedes crear `DimCanal` con los cuatro valores. Es opcional si el canal está en la tabla de hechos, pero una dimensión permite agregar atributos y orden.

---

## 4. Crear la tabla calendario en DAX

```dax
DimFecha =
VAR FechaMin = MIN(FactVentas[fecha])
VAR FechaMax = MAX(FactVentas[fecha])
RETURN
ADDCOLUMNS(
    CALENDAR(FechaMin, FechaMax),
    "Anio", YEAR([Date]),
    "Mes", MONTH([Date]),
    "NombreMes", FORMAT([Date], "MMMM"),
    "Trimestre", "T" & QUARTER([Date]),
    "DiaSemana", WEEKDAY([Date], 2),
    "NombreDia", FORMAT([Date], "dddd"),
    "AnioMes", FORMAT([Date], "YYYY-MM"),
    "EsFinSemana", WEEKDAY([Date], 2) >= 6
)
```

Luego:

1. Ordena `NombreMes` por `Mes`.
2. Marca `DimFecha` como tabla de fechas.
3. Relaciona `DimFecha[Date]` 1 → * `FactVentas[fecha]`.

### Por qué una tabla calendario

- Time intelligence (`TOTALYTD`, `SAMEPERIODLASTYEAR`).
- Mostrar meses sin ventas.
- Comparar periodos.
- Agregar atributos de calendario.
- Evitar depender de la fecha de la tabla de hechos.

---

## 5. Relaciones

### Cardinalidad

- 1 → *: dimensión a hechos. La más común.
- 1 → 1: poco frecuente.
- * → *: evitar; suele indicar un modelo mal diseñado.

### Dirección del filtro

- **Single:** de dimensión a hechos. Es la recomendada.
- **Both:** bidireccional. Puede generar ambigüedad y rendimiento deficiente. Úsala solo con justificación.

### Activas e inactivas

Puedes tener varias relaciones entre dos tablas, pero solo una activa. Usa `USERELATIONSHIP` para activar otra en una medida.

```dax
Ventas por fecha de entrega :=
CALCULATE(
    [Ventas],
    USERELATIONSHIP(FactVentas[fecha_entrega], DimFecha[Date])
)
```

### Integridad

Si hay hechos sin dimensión, aparecen en blanco. Decide:

- Corregir la dimensión.
- Crear un miembro "Sin asignar".
- Excluir con justificación.

---

## 6. Buenas prácticas del modelo

- Una tabla de hechos por proceso de negocio.
- Dimensiones conformadas (misma clave y significado en varios hechos).
- Nombres claros y consistentes.
- Ocultar columnas técnicas en la vista de informe.
- No crear relaciones muchos a muchos sin necesidad.
- Evitar columnas calculadas en hechos si una medida basta.
- Reducir cardinalidad: no guardes timestamps si solo necesitas fecha.
- Documentar cada relación.
- Validar totales contra SQL.

---

## 7. Modelo en Power BI desde los CSV

1. Carga `FactVentas` con las columnas necesarias.
2. Carga `DimClientes`, `DimProductos`, `DimVendedores`.
3. Crea `DimFecha` con DAX.
4. Crea relaciones 1 → *.
5. Oculta claves en las dimensiones.
6. Ordena campos.
7. Crea jerarquías (categoría → subcategoría → producto).
8. Crea medidas base.
9. Valida.

### Validación

```dax
Total Ventas := SUM(FactVentas[venta_neta_pen])
```

Debe coincidir con:

```sql
SELECT SUM(venta_neta_pen) FROM ventas;
```

Si no coincide, revisa filtros, tipos y filas excluidas.

---

## 8. Relaciones y filtros: ejemplo

Un visual de ventas por categoría:

- `DimProductos[categoria]` en el eje.
- `[Ventas]` en valores.
- El filtro viaja de `DimProductos` a `FactVentas`.
- Si hay una relación activa, funciona.
- Si la relación está inactiva, el filtro no se aplica.

### Depuración

- ¿La relación está activa?
- ¿La cardinalidad es correcta?
- ¿Hay filas en blanco?
- ¿El filtro es single o both?
- ¿La medida ignora el filtro con `ALL`?

---

## 9. Esquema copo de nieve

Una dimensión normalizada en varias tablas (por ejemplo, producto → subcategoría → categoría) forma un copo de nieve.

- **Ventaja:** menos redundancia.
- **Desventaja:** más joins y relaciones; peor rendimiento y usabilidad.

En BI, se prefiere **desnormalizar** la dimensión en una sola tabla (`DimProductos` con categoría y subcategoría). El modelo estrella es más simple para el usuario.

---

## 10. Seguridad a nivel de fila (introducción)

RLS se aplica sobre el modelo:

```dax
[Departamento] = "Lima"
```

o dinámica:

```dax
[Email] = USERPRINCIPALNAME()
```

Se configura en `Modelado → Administrar roles` y se prueba con "Ver como". En el servicio se asignan usuarios o grupos a roles. Ver archivo 04.

---

## 11. Rendimiento del modelo

- Elimina columnas innecesarias.
- Reduce cardinalidad.
- Evita relaciones bidireccionales.
- Prefiere medidas a columnas calculadas.
- No uses `SELECT *` en Power Query.
- Revisa el tamaño del modelo.
- Usa DAX Studio para analizar consultas.
- Separa hechos grandes de dimensiones pequeñas.

---

## 12. Errores frecuentes

- Modelo plano con todo en una tabla.
- Varias tablas de hechos sin dimensiones conformadas.
- Relaciones muchos a muchos.
- Filtrar por una columna de hechos cuando existe dimensión.
- No marcar la tabla de fechas.
- `NombreMes` ordenado alfabéticamente.
- Ocultar mal las claves.
- Duplicar medidas con nombres distintos.
- No validar totales.

---

## 13. Ejercicio

1. Construye el modelo estrella con los CSV.
2. Documenta grano, claves y relaciones.
3. Crea la tabla calendario.
4. Valida ventas totales contra SQL.
5. Crea una jerarquía de producto.
6. Escribe 5 medidas base.
7. Explica por qué no usarías una relación bidireccional.

---

## 14. Referencias

- Microsoft Learn. *Star schema guidance*. <https://learn.microsoft.com/en-us/power-bi/guidance/star-schema>
- Microsoft Learn. *Create and manage relationships*. <https://learn.microsoft.com/en-us/power-bi/transform-model/desktop-create-and-manage-relationships>
- Microsoft Learn. *Date tables*. <https://learn.microsoft.com/en-us/power-bi/guidance/model-date-tables>
- Kimball y Ross. *The Data Warehouse Toolkit*.

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [01-arquitectura-conexiones.md](01-arquitectura-conexiones.md) · **Siguiente:** [03-dax-contexto-medidas.md](03-dax-contexto-medidas.md)
