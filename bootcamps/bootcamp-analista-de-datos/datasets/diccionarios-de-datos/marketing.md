# Diccionario de datos — marketing

**Archivo:** `datasets/raw/campanias_marketing.csv`
**Grano:** una campaña.
**Periodo:** 2025-01 a 2026-11.
**Moneda:** PEN.

| Campo | Tipo | Nulo | Descripción |
|---|---|---|---|
| `campania_id` | texto | No | PK |
| `nombre` | texto | No | Nombre descriptivo |
| `fecha_inicio` | fecha | No | Inicio |
| `fecha_fin` | fecha | No | Fin |
| `canal` | texto | No | Google Ads, Meta Ads, Email, LinkedIn, Eventos |
| `segmento_objetivo` | texto | No | Corporativo, Pyme, Retail |
| `impresiones` | entero | No | Impresiones estimadas |
| `clics` | entero | No | Clics |
| `leads` | entero | No | Leads generados |
| `conversiones` | entero | No | Conversiones atribuidas |
| `costo_pen` | decimal | No | Inversión |
| `ingresos_atribuidos_pen` | decimal | No | Ingreso atribuido |

## Métricas

```text
CTR = clics / impresiones
tasa_conversion_lead = leads / clics
tasa_conversion = conversiones / leads
CAC = costo / conversiones
CPL = costo / leads
ROAS = ingresos_atribuidos / costo
```

### Lectura correcta

- **CTR** mide atracción, no ventas.
- **CPL** puede mejorar si se compran leads de baja calidad; mídelo junto con la conversión.
- **CAC** depende de la definición de conversión (lead, venta, cliente).
- **ROAS** usa ingresos atribuidos; si la atribución es débil, el ROAS es una estimación.
- Una campaña con buen CTR y mal CAC no es necesariamente buena.
- No compares campañas de canales distintos sin normalizar objetivos y ventanas de atribución.

## Consultas de validación

```sql
SELECT canal,
       COUNT(*) AS campanias,
       SUM(costo_pen) AS costo,
       SUM(conversiones) AS conversiones,
       ROUND(SUM(costo_pen) / NULLIF(SUM(conversiones), 0), 2) AS cac
FROM campanias_marketing
GROUP BY canal
ORDER BY cac;

-- Campañas con más conversiones que leads (posible error)
SELECT campania_id, leads, conversiones
FROM campanias_marketing
WHERE conversiones > leads;
```

## Limitaciones

- No hay relación individual entre campaña y cliente/venta.
- Los ingresos atribuidos son una simulación; no permiten causalidad.
- No hay ventana de atribución, impresiones únicas ni frecuencia.
- No hay datos de calidad de lead, segmentación demográfica ni creatividades.
- El dataset es pequeño (24 campañas) y no representa el mercado.

## Uso en el Proyecto 02

- Analizar funnel por canal y segmento.
- Calcular CAC, CPL, ROAS y tasas de conversión.
- Comparar campañas por eficiencia, no solo por volumen.
- Cruzar con clientes y ventas solo a nivel agregado y con supuestos explícitos.
- Declarar que la atribución es correlacional, no causal.
