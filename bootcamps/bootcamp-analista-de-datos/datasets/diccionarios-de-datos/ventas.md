# Diccionario de datos — ventas

**Archivo:** `datasets/raw/ventas.csv`
**Grano:** una línea de venta. Una transacción (`venta_id`) puede tener varias líneas.
**Periodo:** 2024-01-01 a 2026-11-30.
**Moneda:** soles peruanos (PEN).

| Campo | Tipo | Nulo | Regla / descripción | Ejemplo |
|---|---|---|---|---|
| `venta_id` | texto | No | Identificador de la transacción. Se repite por línea. | F000001 |
| `linea` | entero | No | Línea dentro de la venta, desde 1. | 1 |
| `fecha` | fecha | No | Fecha de la transacción en ISO 8601. | 2024-01-08 |
| `cliente_id` | texto | No | FK a `clientes.cliente_id`. | C069 |
| `producto_id` | texto | No | FK a `productos.producto_id`. | PR024 |
| `vendedor_id` | texto | No | FK a `vendedores.vendedor_id`. | V03 |
| `canal` | texto | No | Tienda, Online, Corporativo o Distribuidor. | Online |
| `cantidad` | entero | No | Unidades vendidas; mayor que 0. | 2 |
| `precio_unitario_pen` | decimal | No | Precio de lista antes del descuento. | 2724.00 |
| `descuento_pct` | decimal | No | Descuento entre 0 y 0.25 (0 % a 25 %). | 0.15 |
| `costo_unitario_pen` | decimal | No | Costo estándar del producto. | 1463.73 |
| `venta_neta_pen` | decimal | No | `cantidad * precio_unitario_pen * (1 - descuento_pct)`. | 4630.80 |
| `costo_total_pen` | decimal | No | `cantidad * costo_unitario_pen`. | 2927.46 |
| `margen_bruto_pen` | decimal | No | `venta_neta_pen - costo_total_pen`. | 1703.34 |

## Reglas de negocio

- La venta neta ya incorpora el descuento; no volver a descontarlo.
- El margen es **bruto**, no incluye gastos operativos, marketing ni impuestos.
- Para contar transacciones: `COUNT(DISTINCT venta_id)`.
- Para contar líneas: `COUNT(*)` o `COUNT(venta_id)`.
- Para ticket promedio por transacción: agregar primero por `venta_id` y luego promediar.
- No sumar `precio_unitario_pen`; sumar `venta_neta_pen`.
- Un `venta_id` con varias líneas puede tener productos distintos.

## Consultas de validación

```sql
-- ¿Hay ventas duplicadas exactas?
SELECT venta_id, linea, COUNT(*) AS veces
FROM ventas
GROUP BY venta_id, linea
HAVING COUNT(*) > 1;

-- ¿La venta neta coincide con la fórmula?
SELECT COUNT(*) AS filas_con_diferencia
FROM ventas
WHERE ABS(venta_neta_pen - cantidad * precio_unitario_pen * (1 - descuento_pct)) > 0.01;

-- Rango de fechas
SELECT MIN(fecha), MAX(fecha), COUNT(*) FROM ventas;
```

## Limitaciones

- Datos sintéticos: no representan una empresa real.
- No hay devoluciones, anulaciones, impuestos ni fletes.
- El precio y costo son estáticos por producto; no modelan promociones por fecha.
- La atribución de marketing no es individual.
- El margen bruto no es utilidad neta.
