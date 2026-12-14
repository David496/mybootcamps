# DAX: contexto, medidas y time intelligence

> DAX no es Excel con otra sintaxis. Su dificultad central es el contexto: el mismo cálculo cambia según los filtros de la fila, del visual y de la medida.

---

## 1. Qué es DAX

DAX (Data Analysis Expressions) es el lenguaje de cálculo de Power BI, Power Pivot y Analysis Services. Permite crear:

- **Medidas:** cálculos dinámicos que responden al contexto.
- **Columnas calculadas:** valores por fila, almacenados.
- **Tablas calculadas:** tablas derivadas.

Para analistas, el 90 % del trabajo son medidas.

---

## 2. Contexto de fila y contexto de filtro

### Contexto de fila

La fila actual en una columna calculada o en una función iteradora.

```dax
Margen Unitario = FactVentas[margen_bruto_pen] / FactVentas[cantidad]
```

Cada fila evalúa sus propios valores.

### Contexto de filtro

Los filtros aplicados por el visual, la página, la segmentación o `CALCULATE`.

```dax
Ventas := SUM(FactVentas[venta_neta_pen])
```

Si el visual filtra `Canal = Online`, la medida suma solo Online.

### Transición de contexto

`CALCULATE` transforma el contexto de fila en contexto de filtro. Es la base de las medidas avanzadas.

---

## 3. Medidas base

```dax
Ventas := SUM(FactVentas[venta_neta_pen])
Costo := SUM(FactVentas[costo_total_pen])
Margen := SUM(FactVentas[margen_bruto_pen])
Margen % := DIVIDE([Margen], [Ventas])
Pedidos := DISTINCTCOUNT(FactVentas[venta_id])
Ticket Promedio := DIVIDE([Ventas], [Pedidos])
Unidades := SUM(FactVentas[cantidad])
Clientes Activos := DISTINCTCOUNT(FactVentas[cliente_id])
```

### DIVIDE

```dax
DIVIDE(numerador, denominador [, valor_alternativo])
```

Devuelve blanco si el denominador es cero o nulo. Es más seguro que `/`.

---

## 4. CALCULATE

```dax
CALCULATE(<expresión>, <filtro1>, <filtro2>, ...)
```

Ejemplos:

```dax
Ventas Online := CALCULATE([Ventas], DimCanal[canal] = "Online")
Ventas 2026 := CALCULATE([Ventas], DimFecha[Anio] = 2026)
Ventas Lima := CALCULATE([Ventas], DimClientes[departamento] = "Lima")
```

### Cómo funciona

1. Evalúa los filtros.
2. Los combina con el contexto existente.
3. Calcula la expresión en el nuevo contexto.

### Filtros sobre la tabla correcta

```dax
-- Bien: filtrar la dimensión
CALCULATE([Ventas], DimProductos[categoria] = "Tecnología")

-- Evitar: filtrar la tabla de hechos si existe dimensión
CALCULATE([Ventas], FactVentas[categoria] = "Tecnología")
```

Filtrar la dimensión permite que el filtro se propague y sea consistente.

---

## 5. Variables

```dax
Variación % :=
VAR Actual = [Ventas]
VAR Anterior = CALCULATE([Ventas], SAMEPERIODLASTYEAR(DimFecha[Date]))
RETURN
DIVIDE(Actual - Anterior, Anterior)
```

Ventajas:

- Legibilidad.
- Menos repetición.
- Mejor rendimiento (se evalúa una vez).
- Depuración más fácil.

---

## 6. Time intelligence

Requiere una tabla calendario continua y marcada como tabla de fechas, relacionada con la tabla de hechos.

```dax
Ventas YTD := TOTALYTD([Ventas], DimFecha[Date])
Ventas Año Anterior := CALCULATE([Ventas], SAMEPERIODLASTYEAR(DimFecha[Date]))
Variación YoY := DIVIDE([Ventas] - [Ventas Año Anterior], [Ventas Año Anterior])
Ventas Mes Anterior := CALCULATE([Ventas], DATEADD(DimFecha[Date], -1, MONTH))
Variación MoM := DIVIDE([Ventas] - [Ventas Mes Anterior], [Ventas Mes Anterior])
Ventas Últimos 12 Meses :=
CALCULATE([Ventas], DATESINPERIOD(DimFecha[Date], MAX(DimFecha[Date]), -12, MONTH))
```

### Cuidado

- No uses `SAMEPERIODLASTYEAR` con una tabla de fechas incompleta.
- Revisa el año fiscal si la empresa no usa calendario natural.
- `TOTALYTD` respeta el filtro de año; úsalo con una segmentación.
- Para acumulados personalizados, usa `DATESBETWEEN`.

---

## 7. ALL, ALLSELECTED, REMOVEFILTERS

```dax
Ventas Totales := CALCULATE([Ventas], ALL(DimProductos))
Participación := DIVIDE([Ventas], [Ventas Totales])
```

- `ALL(tabla)`: ignora todos los filtros de la tabla.
- `ALLSELECTED(tabla)`: ignora filtros internos pero respeta la selección externa.
- `REMOVEFILTERS(tabla)`: similar a ALL, más explícito.

### Ejemplo de participación por categoría

```dax
Participación Categoría :=
DIVIDE(
    [Ventas],
    CALCULATE([Ventas], REMOVEFILTERS(DimProductos[categoria]))
)
```

---

## 8. Iteradores: SUMX, AVERAGEX

```dax
Ventas Recalculadas := SUMX(FactVentas, FactVentas[cantidad] * FactVentas[precio_unitario_pen] * (1 - FactVentas[descuento_pct]))
Margen Promedio por Pedido := AVERAGEX(VALUES(FactVentas[venta_id]), [Margen])
```

Los iteradores recorren una tabla y evalúan una expresión por fila. Úsalos cuando la agregación simple no basta.

**Cuidado con el rendimiento:** iterar millones de filas puede ser costoso.

---

## 9. Contexto de filtro y segmentaciones

### Escenario

Un visual muestra ventas por categoría, con una segmentación de año.

- La segmentación filtra `DimFecha`.
- El filtro se propaga a `FactVentas`.
- `[Ventas]` responde.
- `[Ventas Totales]` con `ALL(DimProductos)` sigue respondiendo al año, pero no a la categoría.

Esto permite calcular participación dentro del año seleccionado.

### Depuración

- ¿Qué filtros hay en la página?
- ¿Qué filtros tiene el visual?
- ¿La medida usa `ALL`?
- ¿La relación está activa?
- ¿Hay filas en blanco?

---

## 10. Medidas de ejemplo para el proyecto

```dax
-- Base
Ventas := SUM(FactVentas[venta_neta_pen])
Margen := SUM(FactVentas[margen_bruto_pen])
Margen % := DIVIDE([Margen], [Ventas])
Pedidos := DISTINCTCOUNT(FactVentas[venta_id])
Ticket := DIVIDE([Ventas], [Pedidos])
Unidades := SUM(FactVentas[cantidad])

-- Crecimiento
Ventas LY := CALCULATE([Ventas], SAMEPERIODLASTYEAR(DimFecha[Date]))
Var YoY % := DIVIDE([Ventas] - [Ventas LY], [Ventas LY])
Ventas YTD := TOTALYTD([Ventas], DimFecha[Date])

-- Mezcla
Participación Categoría :=
DIVIDE([Ventas], CALCULATE([Ventas], REMOVEFILTERS(DimProductos[categoria])))

-- Clientes
Clientes Activos := DISTINCTCOUNT(FactVentas[cliente_id])
Ventas por Cliente := DIVIDE([Ventas], [Clientes Activos])

-- Descuento
Descuento Promedio Ponderado :=
DIVIDE(
    SUMX(FactVentas, FactVentas[venta_neta_pen] * FactVentas[descuento_pct]),
    [Ventas]
)
```

---

## 11. Columnas calculadas: cuándo sí

Usa columna calculada para:

- Atributos por fila (año, mes, rango).
- Claves para relaciones.
- Clasificaciones estáticas.

No la uses para:

- Agregaciones que deben responder a filtros.
- Cálculos costosos que pueden ser medidas.
- Valores que ya existen en la fuente.

```dax
Rango Venta =
SWITCH(
    TRUE(),
    FactVentas[venta_neta_pen] >= 10000, "Alta",
    FactVentas[venta_neta_pen] >= 3000, "Media",
    "Baja"
)
```

---

## 12. Rendimiento DAX

- Prefiere medidas a columnas calculadas.
- Evita `FILTER` sobre tablas grandes si puedes filtrar columnas.
- Usa variables.
- No abuses de `ALL` en visuals grandes.
- Reduce cardinalidad.
- Revisa el plan con DAX Studio.
- Mide el tiempo de cada medida.
- Evita medidas que se recalculan en iteradores anidados.
- Usa `SUMMARIZE`/`VALUES` con cuidado.

---

## 13. Errores frecuentes

- Usar `SUM` de una columna que ya es total.
- Olvidar `DIVIDE` y dividir por cero.
- Filtrar la tabla de hechos en lugar de la dimensión.
- Usar `ALL` y perder el filtro de año sin querer.
- Relación inactiva sin `USERELATIONSHIP`.
- `SAMEPERIODLASTYEAR` sin calendario continuo.
- Confundir `COUNTROWS` con `DISTINCTCOUNT`.
- Medidas con el mismo nombre en tablas distintas.
- No documentar las medidas.

---

## 14. Ejercicio

1. Crea 12 medidas documentadas.
2. Calcula ventas, margen, ticket y pedidos por canal.
3. Calcula YoY y YTD.
4. Calcula participación por categoría.
5. Crea una medida con `SUMX` para recalcular ventas.
6. Compara el resultado con la columna original.
7. Mide el rendimiento con DAX Studio (si está disponible).

---

## 15. Referencias

- Microsoft Learn. *DAX documentation*. <https://learn.microsoft.com/en-us/dax/>
- Microsoft Learn. *DAX guidance*. <https://learn.microsoft.com/en-us/power-bi/guidance/dax-guidance>
- Ferrari y Russo. *The Definitive Guide to DAX*.
- SQLBI. *DAX Patterns*. <https://www.daxpatterns.com/>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [02-modelo-estrella-relaciones.md](02-modelo-estrella-relaciones.md) · **Siguiente:** [04-visualizacion-service-rls.md](04-visualizacion-service-rls.md)
