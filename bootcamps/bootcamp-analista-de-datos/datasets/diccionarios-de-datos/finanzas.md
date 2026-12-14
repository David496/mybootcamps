# Diccionario de datos — finanzas

**Archivos:** `datasets/raw/presupuesto.csv`, `datasets/raw/gastos.csv`
**Grano:** presupuesto y gasto mensual por área y cuenta.
**Periodo:** 2024-01 a 2026-11.
**Moneda:** PEN.

---

## presupuesto.csv

| Campo | Tipo | Nulo | Descripción |
|---|---|---|---|
| `anio` | entero | No | Año fiscal |
| `mes` | entero | No | Mes 1-12 |
| `area` | texto | No | Comercial, Operaciones, Tecnología, Marketing, Administración |
| `cuenta` | texto | No | Cuenta de gasto |
| `presupuesto_pen` | decimal | No | Presupuesto aprobado del mes |

**PK lógica:** `(anio, mes, area, cuenta)`.

### Cuentas por área

| Área | Cuentas |
|---|---|
| Comercial | Sueldos, Comisiones, Publicidad, Viajes |
| Operaciones | Sueldos, Alquiler, Mantenimiento, Movilidad |
| Tecnología | Sueldos, Licencias, Infraestructura, Servicios cloud |
| Marketing | Publicidad, Eventos, Agencias, Contenido |
| Administración | Sueldos, Servicios, Legal, Seguros |

---

## gastos.csv

| Campo | Tipo | Nulo | Descripción |
|---|---|---|---|
| `gasto_id` | texto | No | PK |
| `fecha` | fecha | No | Fecha del gasto |
| `anio`, `mes` | entero | No | Periodo contable |
| `area`, `cuenta` | texto | No | Clasificación |
| `proveedor` | texto | No | Proveedor ficticio |
| `centro_costo` | texto | No | CC-100, CC-200, CC-300 |
| `monto_pen` | decimal | No | Gasto real |
| `estado` | texto | No | Pagado o Pendiente |

---

## Reglas de negocio

- El presupuesto es una referencia; el gasto real es la ejecución.
- **Ejecución presupuestaria:** `gasto_real / presupuesto`.
- **Desviación absoluta:** `gasto_real - presupuesto`.
- **Desviación relativa:** `(gasto_real - presupuesto) / presupuesto`.
- Un valor positivo en gastos significa sobreejecución (malo, salvo que sea inversión justificada). En ingresos, positivo es favorable.
- No todas las cuentas son comparables: un gasto de capital se trata distinto de uno operativo.
- Los gastos aún no pagados pueden corresponder a devengo; no los ignores sin criterio.

## Cálculo de márgenes

```text
margen_bruto = ventas_netas - costo_de_ventas
margen_bruto_% = margen_bruto / ventas_netas
margen_neto = margen_bruto - gastos_operativos
margen_neto_% = margen_neto / ventas_netas
```

El dataset de ventas ya trae `costo_total_pen` (costo de ventas) y `margen_bruto_pen`. Los gastos operativos están en `gastos.csv`. Para calcular el margen neto, debes unir ambos y decidir qué gastos son operativos. No incluyas impuestos que no existen en el dataset.

## Consultas de validación

```sql
-- Presupuesto vs real por área y año
SELECT p.anio, p.area,
       SUM(p.presupuesto_pen) AS presupuesto,
       SUM(g.monto_pen) AS real,
       SUM(g.monto_pen) - SUM(p.presupuesto_pen) AS desviacion
FROM presupuesto p
JOIN gastos g
  ON p.anio = g.anio AND p.mes = g.mes
 AND p.area = g.area AND p.cuenta = g.cuenta
GROUP BY p.anio, p.area
ORDER BY p.anio, p.area;

-- Gastos por estado
SELECT estado, COUNT(*), SUM(monto_pen) FROM gastos GROUP BY estado;
```

## Limitaciones

- No hay ingresos presupuestados; solo gastos. Para un presupuesto comercial completo, añade una tabla de ingresos.
- No hay impuestos, depreciación, intereses ni tipo de cambio.
- Los centros de costo no tienen una tabla descriptiva.
- Los datos son sintéticos y no representan una empresa real.
- El margen neto calculado es una aproximación gerencial, no un estado financiero auditado.

## Uso en el Proyecto 03

El proyecto financiero debe:

1. Calcular ingresos, costo de ventas, margen bruto y margen neto.
2. Comparar presupuesto vs real por área, cuenta y mes.
3. Identificar sobreejecuciones y subejecuciones.
4. Analizar variaciones mes a mes y año a año.
5. Construir un dashboard gerencial con semáforos y narrativa.
6. Declarar que no es contabilidad oficial.
