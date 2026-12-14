# Pipelines: idempotencia, validación y observabilidad

> Un pipeline que funciona una vez en tu laptop no es un pipeline. Es una demostración. La diferencia está en los controles.

---

## 1. Ciclo de vida de una ejecución

```text
1. Verificar insumos
2. Extraer
3. Validar extracción
4. Cargar a raw
5. Transformar a staging
6. Validar staging
7. Construir marts
8. Validar marts
9. Publicar
10. Registrar resultado
```

Si un paso falla, los siguientes no deberían ejecutarse. Un pipeline debe fallar de forma segura, no dejar datos a medias.

---

## 2. Idempotencia

### Definición

Ejecutar el pipeline N veces produce el mismo estado final que ejecutarlo una vez.

### Estrategias

#### Truncate + insert

```sql
TRUNCATE TABLE staging.stg_ventas;
INSERT INTO staging.stg_ventas
SELECT ... FROM raw.ventas;
```

Simple y seguro para tablas pequeñas/medianas. Bloquea la tabla durante la carga.

#### Delete + insert por partición

```sql
DELETE FROM marts.fct_ventas
WHERE fecha >= DATE '2026-11-01' AND fecha < DATE '2026-12-01';

INSERT INTO marts.fct_ventas
SELECT ... WHERE fecha >= DATE '2026-11-01' AND fecha < DATE '2026-12-01';
```

Mejor para tablas grandes.

#### MERGE / UPSERT

```sql
INSERT INTO marts.fct_ventas (...)
SELECT ... FROM staging.stg_ventas
ON CONFLICT (venta_id, linea)
DO UPDATE SET
    venta_neta_pen = EXCLUDED.venta_neta_pen,
    margen_bruto_pen = EXCLUDED.margen_bruto_pen;
```

Requiere una clave única.

#### Sobrescritura de archivo

```python
df.to_parquet("output/ventas.parquet", index=False)
```

Sobrescribe. Asegúrate de que el archivo no se lea mientras se escribe (escritura atómica o temporal).

---

## 3. Manejo de errores

### Errores transitorios

- Timeout de red.
- Bloqueo de base de datos.
- Límite de API.

Reintenta con espera exponencial.

```python
import time

def reintentar(func, intentos=3):
    for i in range(intentos):
        try:
            return func()
        except (TimeoutError, ConnectionError) as exc:
            if i == intentos - 1:
                raise
            time.sleep(2 ** i)
```

### Errores de datos

- Columna faltante.
- Tipo inválido.
- Total fuera de rango.

No reintentes: corrigen el dato o se bloquea la publicación.

### Errores de código

- Bug.
- Cambio de esquema.

Fallan rápido y alertan.

---

## 4. Validaciones

### En extracción

- ¿El archivo existe?
- ¿Tiene las columnas esperadas?
- ¿El número de filas es razonable?
- ¿El hash cambió?

### En staging

- Tipos correctos.
- Sin duplicados por clave.
- Sin nulos en columnas obligatorias.
- Dominios válidos.
- Fórmulas consistentes.

### En marts

- Totales cuadran con staging.
- Grano correcto.
- Sin huérfanos.
- Métricas no negativas donde corresponde.
- Comparación con periodo anterior dentro de rango.

---

## 5. Logs

```python
import logging
from pathlib import Path

def configurar_logs(ruta: Path) -> None:
    ruta.parent.mkdir(parents=True, exist_ok=True)
    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s | %(levelname)s | %(name)s | %(message)s",
        handlers=[
            logging.FileHandler(ruta, encoding="utf-8"),
            logging.StreamHandler(),
        ],
    )
```

### Qué registrar

- Inicio/fin.
- Pipeline y versión.
- Archivo, hash y filas.
- Cada validación.
- Duración.
- Error con traza.
- Usuario o sistema que ejecuta.

### Qué no registrar

- Contraseñas.
- Tokens.
- Datos personales completos.

---

## 6. Tabla de control

```sql
CREATE TABLE control.ejecuciones (
    ejecucion_id BIGSERIAL PRIMARY KEY,
    pipeline TEXT NOT NULL,
    version TEXT,
    inicio TIMESTAMP NOT NULL,
    fin TIMESTAMP,
    estado TEXT CHECK (estado IN ('EN_PROCESO','OK','ADVERTENCIA','FALLIDO')),
    filas_leidas INTEGER,
    filas_escritas INTEGER,
    archivo_origen TEXT,
    hash_origen TEXT,
    mensaje TEXT
);
```

### Consulta de monitoreo

```sql
SELECT pipeline, estado, inicio, fin,
       EXTRACT(EPOCH FROM (fin - inicio)) AS segundos,
       filas_leidas, filas_escritas, mensaje
FROM control.ejecuciones
ORDER BY inicio DESC
LIMIT 20;
```

---

## 7. Linaje

El linaje documenta el recorrido de un dato.

```mermaid
flowchart LR
    A[raw.ventas] --> B[stg_ventas]
    B --> C[int_ventas_cliente]
    C --> D[fct_ventas]
    D --> E[Power BI]
```

Para cada tabla:

- Fuente.
- Transformación.
- Responsable.
- Frecuencia.
- Tests.
- Consumidores.

Herramientas como dbt generan linaje automáticamente. Si no usas dbt, documenta en Markdown o en una tabla.

---

## 8. Observabilidad

### Métricas

- Duración.
- Filas procesadas.
- Tasa de error.
- Frescura.
- Tests fallidos.
- Costo (en nube).

### Alertas

| Condición | Acción |
|---|---|
| Ejecución fallida | Notificar al responsable |
| Frescura > umbral | Revisar fuente |
| Volumen cae > 50 % | Investigar |
| Test crítico falla | Bloquear publicación |
| Duración > 2× media | Revisar rendimiento |

### Runbook

Documenta qué hacer cuando falla:

1. Revisar log.
2. Identificar etapa.
3. Verificar fuente.
4. Corregir.
5. Reprocesar.
6. Confirmar totales.
7. Registrar incidente.

---

## 9. Pruebas del pipeline

```python
# tests/test_pipeline.py
import pandas as pd
from src.validacion import validar_ventas

def test_ventas_sin_duplicados():
    df = pd.DataFrame({
        "venta_id": ["F1", "F1"],
        "linea": [1, 1],
        "venta_neta_pen": [100, 100],
    })
    assert not validar_ventas(df)["sin_duplicados"]
```

Prueba:

- Camino feliz.
- Archivo vacío.
- Columna faltante.
- Duplicados.
- Valores fuera de rango.
- Totales alterados.

---

## 10. Ejemplo de pipeline con control

```python
from datetime import datetime
from pathlib import Path
import logging
import pandas as pd

def registrar(conexion, pipeline, estado, filas, mensaje=""):
    with conexion.cursor() as cur:
        cur.execute(
            """
            INSERT INTO control.ejecuciones
                (pipeline, inicio, fin, estado, filas_leidas, filas_escritas, mensaje)
            VALUES (%s, %s, %s, %s, %s, %s, %s)
            """,
            (pipeline, datetime.now(), datetime.now(), estado, filas, filas, mensaje),
        )
    conexion.commit()

def ejecutar():
    ruta = Path("datasets/raw/ventas.csv")
    if not ruta.exists():
        logging.error("No existe %s", ruta)
        return
    df = pd.read_csv(ruta, parse_dates=["fecha"])
    if df.duplicated(subset=["venta_id", "linea"]).any():
        logging.error("Duplicados detectados")
        return
    # transformar y cargar
    logging.info("Pipeline OK: %s filas", len(df))
```

---

## 11. Errores frecuentes

- No validar la extracción.
- Insertar sin borrar la ejecución anterior.
- Reintentar errores de datos.
- Ocultar excepciones con `except: pass`.
- No registrar el hash del archivo.
- Publicar marts aunque falle un test.
- No documentar el runbook.
- Alertas sin dueño.
- Logs con datos sensibles.
- Pipeline que depende de una persona.

---

## 12. Práctica

1. Diseña una tabla de control.
2. Implementa un pipeline idempotente para `ventas.csv`.
3. Agrega cinco validaciones.
4. Simula un archivo con duplicados y verifica que falle.
5. Registra la ejecución en un log y en una tabla.
6. Documenta el linaje.
7. Escribe un runbook de 10 líneas.

---

## 13. Referencias

- dbt. *Tests*. <https://docs.getdbt.com/docs/build/tests>
- Great Expectations. <https://docs.greatexpectations.io/>
- Airflow. *Best practices*. <https://airflow.apache.org/docs/apache-airflow/stable/best-practices.html>
- Kleppmann, M. *Designing Data-Intensive Applications*.

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [01-arquitectura-etl-elt.md](01-arquitectura-etl-elt.md) · **Siguiente:** [03-orquestacion-herramientas.md](03-orquestacion-herramientas.md)
