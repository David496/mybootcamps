# Diccionario de datos — productos e inventario

## productos.csv

**Grano:** un producto.
**Moneda:** PEN.

| Campo | Tipo | Nulo | Descripción | Ejemplo |
|---|---|---|---|---|
| `producto_id` | texto | No | PK. | PR001 |
| `nombre` | texto | No | Nombre del producto. | Laptop Pro 14 |
| `categoria` | texto | No | Tecnología, Mobiliario, Insumos o Servicios. | Tecnología |
| `subcategoria` | texto | No | Subcategoría comercial. | Laptops |
| `precio_lista_pen` | decimal | No | Precio de lista. | 546.00 |
| `costo_unitario_pen` | decimal | No | Costo estándar. | 367.35 |
| `activo` | texto | No | Sí/No. | Sí |
| `proveedor_id` | texto | No | FK a proveedores. | P04 |

### Reglas

- El margen de lista se calcula `(precio_lista - costo_unitario) / precio_lista`.
- `activo = No` no significa que no tenga ventas históricas; no elimines esos productos de un análisis histórico.
- Los precios son sintéticos y no representan el mercado peruano.
- Un producto puede aparecer en muchas líneas de venta y movimientos.

## proveedores.csv

| Campo | Tipo | Descripción |
|---|---|---|
| `proveedor_id` | texto | PK |
| `razon_social` | texto | Nombre ficticio |
| `categoria` | texto | Categoría principal |
| `lead_time_dias` | entero | Días de reposición declarados |
| `activo` | texto | Sí/No |

## inventario_movimientos.csv

**Grano:** un movimiento de inventario.
**Periodo:** 2025-01-01 a 2026-11-30.

| Campo | Tipo | Nulo | Descripción |
|---|---|---|---|
| `movimiento_id` | texto | No | PK |
| `fecha` | fecha | No | Fecha del movimiento |
| `producto_id` | texto | No | FK a productos |
| `almacen` | texto | No | ALM-LIMA, ALM-AREQUIPA, ALM-TRUJILLO |
| `tipo_movimiento` | texto | No | Entrada, Salida, Ajuste |
| `cantidad` | entero | No | Unidades; en Ajuste puede ser negativa |
| `costo_unitario_pen` | decimal | No | Costo del movimiento |
| `proveedor_id` | texto | Sí | Vacío en salidas y ajustes |
| `documento` | texto | No | Documento ficticio |

### Reglas de stock

No existe una columna de stock inicial. Para calcular stock:

```text
stock_final = stock_inicial
            + SUM(entradas)
            - SUM(salidas)
            + SUM(ajustes)
```

Debes declarar el supuesto de `stock_inicial` (por ejemplo, 0 al inicio del periodo). Si el stock resulta negativo, investiga:

- Movimientos de salida sin entrada previa.
- Ajustes negativos.
- Diferencias de unidad.
- Fechas fuera del periodo.
- Productos que empezaron con stock antes del corte.

No “corrijas” el stock forzando un cero sin documentar la regla.

### Rotación y cobertura

```text
rotación = costo de ventas del periodo / inventario promedio
cobertura (días) = inventario promedio / costo de ventas diario
```

Necesitas definir el periodo y el inventario promedio (inicial + final)/2. Si no hay inventario inicial confiable, usa un supuesto y decláralo.

### ABC de inventario

1. Calcula el valor de consumo anual por producto (`salidas * costo`).
2. Ordena de mayor a menor.
3. Calcula el porcentaje acumulado.
4. Clasifica: A ≈ 80 % del valor, B ≈ 15 %, C ≈ 5 % (los cortes son una convención, no una ley).

## Consultas de validación

```sql
-- Movimientos por tipo
SELECT tipo_movimiento, COUNT(*), SUM(cantidad)
FROM inventario_movimientos
GROUP BY tipo_movimiento;

-- Productos con más salidas que entradas (alerta de stock)
WITH mov AS (
  SELECT producto_id,
         SUM(CASE WHEN tipo_movimiento = 'Entrada' THEN cantidad ELSE 0 END) AS entradas,
         SUM(CASE WHEN tipo_movimiento = 'Salida' THEN cantidad ELSE 0 END) AS salidas
  FROM inventario_movimientos
  GROUP BY producto_id
)
SELECT * FROM mov WHERE salidas > entradas ORDER BY salidas - entradas DESC;
```

## Limitaciones

- No hay inventario inicial, costo promedio ponderado ni valorización oficial.
- No hay lote, vencimiento ni ubicación física detallada.
- Los lead times son declarativos y pueden no coincidir con las fechas reales.
- No hay órdenes de compra ni recepciones completas.
