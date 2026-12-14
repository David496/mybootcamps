# Modelo de datos, Power Pivot y DAX en Excel

> Cuando Excel deja de ser una sola tabla y se convierte en un modelo con relaciones, aparece la necesidad de pensar como un analista de BI: hechos, dimensiones, medidas y contexto de filtro.

---

## 1. Qué es Power Pivot

Power Pivot es el motor de modelado de datos de Excel. Permite:

- Cargar tablas al modelo de datos.
- Crear relaciones.
- Escribir medidas en DAX.
- Analizar millones de filas con compresión.
- Usar tablas dinámicas sobre el modelo.

No todas las ediciones de Excel incluyen Power Pivot. Verifica tu licencia y versión.

---

## 2. Modelo relacional vs modelo analítico

En una hoja plana, todo está en una tabla. En un modelo analítico, separas:

- **Hechos:** eventos medibles (ventas, movimientos).
- **Dimensiones:** contexto (cliente, producto, fecha, canal).

### Esquema estrella simple

```mermaid
erDiagram
    CLIENTES ||--o{ VENTAS : compra
    PRODUCTOS ||--o{ VENTAS : contiene
    CALENDARIO ||--o{ VENTAS : fecha
    VENTAS {
        string venta_id
        string cliente_id
        string producto_id
        date fecha
        decimal venta_neta
        decimal margen
    }
```

Ventajas:

- Menos redundancia.
- Medidas consistentes.
- Mejor rendimiento.
- Filtros que se propagan correctamente.

---

## 3. Cargar datos al modelo

1. Power Query → Cargar a → Modelo de datos.
2. En Power Pivot → Administrar.
3. Revisa las tablas.
4. Crea relaciones arrastrando claves.
5. Verifica cardinalidad y dirección de filtro.

### Reglas

- Una dimensión debe tener una clave única.
- La tabla de hechos puede repetir la clave.
- Las relaciones deben ser de uno a muchos.
- Evita relaciones muchos a muchos sin justificación.
- La dirección de filtro debe ir de dimensión a hecho.
- Una tabla calendario debe estar marcada como tabla de fechas.

---

## 4. Medidas vs columnas calculadas

| Aspecto | Columna calculada | Medida |
|---|---|---|
| Se calcula | Fila por fila | En el contexto del filtro |
| Se almacena | Sí | No |
| Uso | Atributos, claves, categorías | Agregaciones, KPIs |
| Ejemplo | `margen_pct = margen / venta` | `Margen % = DIVIDE(SUM(Ventas[margen]), SUM(Ventas[venta]))` |

**Regla:** si necesitas un valor agregado que cambie con los filtros, usa una medida. Si necesitas un atributo por fila, usa una columna calculada.

---

## 5. DAX básico

### Agregaciones

```dax
Ventas Netas := SUM(Ventas[venta_neta_pen])
Margen Bruto := SUM(Ventas[margen_bruto_pen])
Transacciones := DISTINCTCOUNT(Ventas[venta_id])
Ticket Promedio := DIVIDE([Ventas Netas], [Transacciones])
Margen % := DIVIDE([Margen Bruto], [Ventas Netas])
```

`DIVIDE` maneja la división por cero y devuelve blanco o un valor alternativo.

### CALCULATE

`CALCULATE` cambia el contexto de filtro:

```dax
Ventas Online :=
CALCULATE(
    [Ventas Netas],
    Ventas[canal] = "Online"
)
```

```dax
Ventas 2026 :=
CALCULATE(
    [Ventas Netas],
    Calendario[Anio] = 2026
)
```

### Variables

```dax
Variacion % :=
VAR Actual = [Ventas Netas]
VAR Anterior = CALCULATE([Ventas Netas], DATEADD(Calendario[Fecha], -1, YEAR))
RETURN
DIVIDE(Actual - Anterior, Anterior)
```

### Time intelligence

Requiere una tabla calendario continua y marcada como tabla de fechas.

```dax
Ventas YTD := TOTALYTD([Ventas Netas], Calendario[Fecha])
Ventas Año Anterior := CALCULATE([Ventas Netas], SAMEPERIODLASTYEAR(Calendario[Fecha]))
Variación YoY := DIVIDE([Ventas Netas] - [Ventas Año Anterior], [Ventas Año Anterior])
```

### Contexto de fila vs contexto de filtro

- **Contexto de fila:** la fila actual en una columna calculada o en una iteradora.
- **Contexto de filtro:** los filtros que afectan una medida en un visual.

`CALCULATE` convierte filtros en contexto de filtro y modifica el existente.

---

## 6. Ejemplo de modelo para ventas

### Tablas

- `Ventas`: una fila por línea.
- `Clientes`: una fila por cliente.
- `Productos`: una fila por producto.
- `Calendario`: una fila por fecha.

### Relaciones

- `Clientes[cliente_id]` 1 → * `Ventas[cliente_id]`.
- `Productos[producto_id]` 1 → * `Ventas[producto_id]`.
- `Calendario[Fecha]` 1 → * `Ventas[fecha]`.

### Medidas

```dax
Ventas Netas := SUM(Ventas[venta_neta_pen])
Costo Total := SUM(Ventas[costo_total_pen])
Margen Bruto := [Ventas Netas] - [Costo Total]
Margen % := DIVIDE([Margen Bruto], [Ventas Netas])
Clientes Activos := DISTINCTCOUNT(Ventas[cliente_id])
Ticket Promedio := DIVIDE([Ventas Netas], DISTINCTCOUNT(Ventas[venta_id]))
```

---

## 7. Reportes gerenciales en Excel

### Estructura

1. **Portada:** título, periodo, fuente, responsable.
2. **Resumen ejecutivo:** 3-5 KPIs y una conclusión.
3. **Detalle:** tablas y gráficos por dimensión.
4. **Metodología:** definiciones, filtros, supuestos.
5. **Validación:** totales de control.

### Diseño

- Una idea por gráfico.
- Títulos que digan el hallazgo, no solo la dimensión.
- Colores consistentes.
- Etiquetas claras.
- Sin 3D ni efectos innecesarios.
- Segmentadores visibles.
- Orden lógico: resumen → detalle → metodología.

### Ejemplo de título

- Malo: "Ventas por mes".
- Bueno: "Las ventas crecieron 8 % en octubre, impulsadas por Online".

---

## 8. Rendimiento

- Carga solo las columnas necesarias.
- Filtra filas antes de cargar.
- Evita columnas calculadas innecesarias.
- Usa medidas en lugar de columnas para agregados.
- Reduce el número de filas si no necesitas detalle.
- Revisa relaciones y cardinalidad.
- Evita `FILTER` sobre tablas completas si puedes filtrar por columnas.
- Divide modelos grandes si es necesario.

---

## 9. Errores frecuentes

- Crear relaciones por columnas con tipos distintos.
- Duplicar claves en la dimensión.
- Usar `SUM` de una columna que ya es un total.
- Escribir medidas que dependen del filtro visual sin entender el contexto.
- Usar `CALCULATE` con una condición que no filtra la tabla correcta.
- No marcar la tabla de fechas.
- Crear 30 medidas sin documentación.
- Usar Power Pivot para datos que cambian cada hora.

---

## 10. Práctica

1. Carga `ventas.csv`, `clientes.csv`, `productos.csv` al modelo.
2. Crea relaciones.
3. Crea una tabla calendario.
4. Escribe 8 medidas.
5. Construye una tabla dinámica con ventas, margen y ticket por canal.
6. Agrega un segmentador de año.
7. Valida el total contra el CSV.
8. Documenta las medidas.

## 11. Referencias

- Microsoft Support. *Power Pivot: data modeling in Excel*. <https://support.microsoft.com/en-us/office/power-pivot-powerful-data-analysis-and-data-modeling-in-excel-a9c2b6a4-1c9f-4b4e-9c1a-6a0c1f3f0f5f>
- Microsoft Learn. *DAX documentation*. <https://learn.microsoft.com/en-us/dax/>
- Microsoft Learn. *Create a date table*. <https://learn.microsoft.com/en-us/power-bi/guidance/model-date-tables>
- Ferrari, A. y Russo, M. *The Definitive Guide to DAX*.

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Relacionado:** [07-power-bi](../07-power-bi/README.md)
