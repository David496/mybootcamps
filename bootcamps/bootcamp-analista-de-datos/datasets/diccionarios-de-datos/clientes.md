# Diccionario de datos — clientes

**Archivo:** `datasets/raw/clientes.csv`
**Grano:** un cliente.
**Periodo de alta:** 2022-2025.
**Datos personales:** ficticios. Los correos usan `@example.com`; los teléfonos no corresponden a personas reales.

| Campo | Tipo | Nulo | Descripción | Ejemplo |
|---|---|---|---|---|
| `cliente_id` | texto | No | PK del cliente. | C001 |
| `nombre` | texto | No | Nombre ficticio. | Cliente Sintético 001 |
| `segmento` | texto | No | Corporativo, Pyme o Retail. | Corporativo |
| `ciudad` | texto | No | Ciudad de residencia/operación. | San Isidro |
| `departamento` | texto | No | Departamento del Perú. | Lima |
| `fecha_alta` | fecha | No | Fecha de alta del cliente. | 2022-11-19 |
| `canal_adquisicion` | texto | No | Orgánico, Referido, Campaña o Fuerza de ventas. | Fuerza de ventas |
| `email` | texto | No | Correo ficticio. | cliente001@example.com |
| `telefono` | texto | No | Teléfono ficticio de 9 dígitos. | 995717394 |

## Reglas de negocio

- Un cliente puede tener muchas ventas.
- `fecha_alta` permite calcular antigüedad y cohortes de alta.
- La ausencia de compras recientes no implica churn definitivo; define una ventana (por ejemplo, 90 o 180 días).
- `canal_adquisicion` es declarativo; no prueba atribución causal.
- El segmento es una clasificación comercial, no una verdad absoluta.

## Métricas que se pueden construir

| Métrica | Fórmula |
|---|---|
| Clientes activos | Clientes con al menos una compra en la ventana |
| Frecuencia | N.º de compras / cliente en el periodo |
| Ticket promedio | Ingreso total / n.º de compras |
| Recencia | Días desde la última compra hasta la fecha de corte |
| RFM | Scores de Recencia, Frecuencia y Valor monetario |
| Retención por cohorte | Clientes que vuelven a comprar en el mes N / clientes de la cohorte |
| Churn | Clientes sin compras en la ventana / clientes al inicio |

## Consultas de validación

```sql
SELECT segmento, COUNT(*) AS clientes
FROM clientes
GROUP BY segmento
ORDER BY clientes DESC;

SELECT COUNT(*) AS correos_duplicados
FROM (
  SELECT email FROM clientes GROUP BY email HAVING COUNT(*) > 1
) t;

SELECT MIN(fecha_alta), MAX(fecha_alta) FROM clientes;
```

## Limitaciones

- No hay fecha de baja ni motivo de churn.
- No hay datos demográficos ni ingresos.
- No hay relación directa entre cliente y campaña.
- El universo es pequeño (80 clientes); las conclusiones no generalizan.
