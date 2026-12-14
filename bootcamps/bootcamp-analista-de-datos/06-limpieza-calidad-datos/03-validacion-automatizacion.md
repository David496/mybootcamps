# Validación, automatización y monitoreo

> Una limpieza que no se valida es una hipótesis. Una validación que no se automatiza se olvida. Este archivo cierra el ciclo de calidad.

---

## 1. Qué es un test de datos

Un test de datos es una regla verificable que se ejecuta sobre el dataset y devuelve éxito o fallo.

Ejemplos:

- `cliente_id` no debe ser nulo.
- `cliente_id` debe ser único en `clientes`.
- `venta_neta_pen` debe ser mayor o igual a 0.
- `descuento_pct` debe estar entre 0 y 1.
- Toda venta debe tener un cliente existente.
- El total de ventas del mes debe estar entre un rango esperado.
- La fecha máxima no debe ser anterior a ayer.

---

## 2. Tipos de tests

| Tipo | Pregunta | Ejemplo |
|---|---|---|
| Schema | ¿Existen las columnas y tipos? | `fecha` es DATE |
| Not null | ¿Faltan valores? | `venta_id` no nulo |
| Unique | ¿Hay duplicados? | `cliente_id` único |
| Accepted values | ¿El dominio es válido? | canal en 4 valores |
| Range | ¿Está en rango? | descuento 0-1 |
| Referential | ¿Las FK existen? | venta → cliente |
| Business rule | ¿Se cumple la fórmula? | venta = cantidad × precio × (1−d) |
| Freshness | ¿Está actualizado? | fecha_max ≥ hoy − 2 días |
| Volume | ¿El volumen es razonable? | 6 000-7 000 filas |
| Distribution | ¿La distribución cambió? | % Online entre 25 % y 40 % |

---

## 3. Tests en SQL

### Not null y unique

```sql
-- Debe devolver 0
SELECT COUNT(*) FROM clientes WHERE cliente_id IS NULL;
SELECT COUNT(*) FROM (
    SELECT cliente_id FROM clientes GROUP BY cliente_id HAVING COUNT(*) > 1
) d;
```

### Dominio

```sql
SELECT COUNT(*) FROM ventas
WHERE canal NOT IN ('Tienda', 'Online', 'Corporativo', 'Distribuidor');
```

### Rango

```sql
SELECT COUNT(*) FROM ventas
WHERE descuento_pct < 0 OR descuento_pct > 1
   OR cantidad <= 0
   OR venta_neta_pen < 0;
```

### Integridad

```sql
SELECT COUNT(*) FROM ventas v
LEFT JOIN clientes c ON c.cliente_id = v.cliente_id
WHERE c.cliente_id IS NULL;
```

### Fórmula

```sql
SELECT COUNT(*) FROM ventas
WHERE ABS(venta_neta_pen - cantidad * precio_unitario_pen * (1 - descuento_pct)) > 0.01;
```

### Frescura

```sql
SELECT MAX(fecha) AS fecha_max,
       CURRENT_DATE - MAX(fecha) AS dias_retraso
FROM ventas;
```

---

## 4. Tests en pandas

```python
import pandas as pd

def validar_ventas(df: pd.DataFrame) -> dict:
    resultados = {}
    resultados["sin_nulos_clave"] = not df[["venta_id", "linea", "fecha"]].isna().any().any()
    resultados["sin_duplicados"] = not df.duplicated(subset=["venta_id", "linea"]).any()
    resultados["descuento_valido"] = df["descuento_pct"].between(0, 1).all()
    resultados["cantidad_positiva"] = (df["cantidad"] > 0).all()
    resultados["venta_no_negativa"] = (df["venta_neta_pen"] >= 0).all()
    resultados["fecha_valida"] = pd.api.types.is_datetime64_any_dtype(df["fecha"])
    return resultados

ventas = pd.read_csv("datasets/raw/ventas.csv", parse_dates=["fecha"])
for nombre, ok in validar_ventas(ventas).items():
    print(f"{'OK' if ok else 'FALLO'}  {nombre}")
```

### Con assertions

```python
assert df["cliente_id"].notna().all(), "cliente_id tiene nulos"
assert df["cliente_id"].is_unique, "cliente_id tiene duplicados"
```

En producción, usa un framework de validación o dbt tests en lugar de asserts sueltos.

---

## 5. Tests con dbt

dbt permite declarar tests en YAML:

```yaml
models:
  - name: stg_ventas
    columns:
      - name: venta_id
        tests:
          - not_null
      - name: canal
        tests:
          - accepted_values:
              values: ['Tienda', 'Online', 'Corporativo', 'Distribuidor']
      - name: descuento_pct
        tests:
          - dbt_utils.accepted_range:
              min_value: 0
              max_value: 1
```

Y tests personalizados en SQL:

```sql
-- tests/venta_neta_coincide.sql
SELECT *
FROM {{ ref('stg_ventas') }}
WHERE ABS(venta_neta_pen - cantidad * precio_unitario_pen * (1 - descuento_pct)) > 0.01
```

Un test que devuelve filas falla. dbt muestra cuántas y cuáles.

---

## 6. Quality gate

Un quality gate decide si un dataset puede publicarse.

```python
def quality_gate(resultados: dict, bloqueantes: set[str]) -> bool:
    fallos = [k for k, v in resultados.items() if not v]
    if any(f in bloqueantes for f in fallos):
        print(f"BLOQUEADO: {fallos}")
        return False
    if fallos:
        print(f"APROBADO CON OBSERVACIONES: {fallos}")
    return True
```

### Niveles

| Nivel | Ejemplo | Acción |
|---|---|---|
| Bloqueante | Cliente duplicado, total no cuadra | No publicar |
| Alto | Nulos en columna clave | Corregir antes de publicar |
| Medio | Categoría no normalizada | Publicar con nota |
| Bajo | Nombre de columna poco claro | Mejorar luego |

El gate debe ejecutarse automáticamente antes de cargar un dashboard o un mart.

---

## 7. Monitoreo

La calidad no termina en la carga inicial.

### Métricas a monitorear

- Filas por día/mes.
- Nulos por columna.
- Duplicados.
- Frescura.
- Distribución de categorías.
- Total de ventas vs rango histórico.
- Caídas o picos abruptos.

### Alertas

- Si el volumen cae 50 % respecto a la media de 7 días.
- Si la fecha máxima tiene más de 2 días de retraso.
- Si aparecen categorías nuevas.
- Si el total del mes supera 3 desviaciones estándar.
- Si el porcentaje de nulos supera el umbral.

### Evita la fatiga de alertas

- Define umbrales realistas.
- Agrupa alertas.
- Documenta qué hacer con cada una.
- Revisa falsos positivos.

---

## 8. Linaje y trazabilidad

El linaje responde: ¿de dónde viene este número?

```mermaid
flowchart LR
    A[ERP ventas] --> B[raw.ventas]
    B --> C[staging.stg_ventas]
    C --> D[marts.fct_ventas]
    D --> E[Dashboard margen]
    B --> F[Log de carga]
```

Documenta:

- Fuente.
- Transformaciones.
- Columnas calculadas.
- Filtros.
- Responsable.
- Última ejecución.

Sin linaje, un número no se puede auditar.

---

## 9. Documentación del quality gate

| Test | Regla | Severidad | Resultado | Acción |
|---|---|---|---|---|
| Sin nulos en clave | `venta_id` y `linea` no nulos | Bloqueante | OK | — |
| Sin duplicados | `(venta_id, linea)` único | Bloqueante | OK | — |
| Descuento válido | 0 ≤ d ≤ 1 | Alto | OK | — |
| Venta no negativa | venta ≥ 0 | Alto | OK | — |
| Fórmula | diferencia ≤ 0.01 | Alto | OK | — |
| Frescura | fecha_max ≥ hoy − 2 días | Medio | Alerta | Revisar carga |

---

## 10. Automatización mensual

### Flujo

```text
1. Llega el archivo.
2. Se copia a raw con nombre y fecha.
3. Se ejecuta el pipeline.
4. Se ejecutan los tests.
5. Si pasa, se carga al warehouse.
6. Se actualiza el dashboard.
7. Se registra el resultado en un log.
8. Si falla, se notifica y no se publica.
```

### Log mínimo

```json
{
  "fecha_ejecucion": "2026-12-12T08:00:00-05:00",
  "archivo": "ventas_2026_11.csv",
  "filas": 6500,
  "tests_fallidos": [],
  "estado": "OK",
  "duracion_segundos": 12.4
}
```

---

## 11. Idempotencia

Un proceso es idempotente si ejecutarlo dos veces produce el mismo resultado, sin duplicar datos.

### Estrategias

- `TRUNCATE` + `INSERT` en staging.
- `MERGE`/`UPSERT` por clave.
- Borrar partición del periodo y recargar.
- Evitar `INSERT` ciego sin clave.

```sql
DELETE FROM ventas WHERE fecha >= DATE '2026-11-01' AND fecha < DATE '2026-12-01';
-- Luego cargar el periodo
```

Documenta la estrategia. Un pipeline no idempotente duplica datos en el segundo intento.

---

## 12. Seguridad y privacidad en la validación

- No imprimas datos personales en logs.
- Enmascara correos y teléfonos.
- Restringe el acceso a los tests que leen datos sensibles.
- No envíes muestras por canales no aprobados.
- Audita quién ejecuta y quién ve resultados.

---

## 13. Ejemplo integrador

```python
from pathlib import Path
import pandas as pd

def ejecutar_quality_gate(ruta: Path) -> bool:
    df = pd.read_csv(ruta, parse_dates=["fecha"])
    checks = {
        "filas": len(df) == 6500,
        "sin_duplicados": not df.duplicated(subset=["venta_id", "linea"]).any(),
        "sin_nulos_clave": not df[["venta_id", "linea", "fecha", "cliente_id"]].isna().any().any(),
        "descuento_valido": df["descuento_pct"].between(0, 1).all(),
        "venta_positiva": (df["venta_neta_pen"] > 0).all(),
        "fecha_max": df["fecha"].max() >= pd.Timestamp("2026-11-30"),
    }
    for nombre, ok in checks.items():
        print(f"{'OK' if ok else 'FALLO':5} {nombre}")
    return all(checks.values())

if __name__ == "__main__":
    ok = ejecutar_quality_gate(Path("datasets/raw/ventas.csv"))
    raise SystemExit(0 if ok else 1)
```

---

## 14. Errores frecuentes

- Validar solo al inicio y no en cada carga.
- Tests que nunca fallan (mal definidos).
- Alertas sin acción definida.
- Ocultar fallos para cumplir el plazo.
- No registrar la ejecución.
- Pipeline no idempotente.
- Tests costosos que se desactivan.
- No revisar falsos positivos.
- Compartir logs con datos personales.

---

## 15. Práctica

1. Escribe 8 tests SQL para `ventas`.
2. Implementa 6 validaciones en pandas.
3. Define un quality gate con severidades.
4. Simula un archivo con duplicados y otro con descuentos inválidos; verifica que el gate falle.
5. Diseña un log de ejecución.
6. Documenta el linaje de un KPI.

---

## 16. Referencias

- dbt. *Data tests*. <https://docs.getdbt.com/docs/build/tests>
- Great Expectations. <https://docs.greatexpectations.io/>
- DAMA International. *DAMA-DMBOK*.
- pandas. *Testing*. <https://pandas.pydata.org/docs/reference/testing.html>
- PostgreSQL. *Constraints*. <https://www.postgresql.org/docs/current/ddl-constraints.html>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [02-limpieza-transformacion.md](02-limpieza-transformacion.md) · **Siguiente módulo:** [07-power-bi](../07-power-bi/README.md)
