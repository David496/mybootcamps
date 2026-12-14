# APIs, SQL y automatización de pipelines

> Un analista que solo abre archivos a mano escala poco. La automatización convierte un análisis puntual en un proceso que se repite sin errores.

---

## 1. Consumir una API con requests

```python
import requests

url = "https://jsonplaceholder.typicode.com/posts"
respuesta = requests.get(url, timeout=10)
respuesta.raise_for_status()
datos = respuesta.json()
print(type(datos), len(datos))
```

### Buenas prácticas

- Define `timeout`.
- Verifica el código de estado.
- Maneja errores de red.
- No hardcodees tokens.
- Respeta límites de la API.
- Registra la fecha y la fuente.

```python
try:
    r = requests.get(url, timeout=10)
    r.raise_for_status()
except requests.exceptions.Timeout:
    logging.error("Timeout al consultar la API")
    raise
except requests.exceptions.HTTPError as exc:
    logging.error("Error HTTP: %s", exc)
    raise
```

---

## 2. JSON anidado

```python
data = {
    "productos": [
        {"id": "P001", "nombre": "Laptop", "atributos": {"ram": 16, "ssd": 512}},
        {"id": "P002", "nombre": "Mouse", "atributos": {"ram": None, "ssd": None}},
    ]
}
```

### Normalizar con pandas

```python
import pandas as pd

df = pd.json_normalize(data["productos"], sep="_")
print(df.columns)
# id, nombre, atributos_ram, atributos_ssd
```

Si la estructura es más compleja, recorre y construye una lista de diccionarios planos.

---

## 3. API simulada del bootcamp

El archivo `datasets/raw/api_productos.json` imita una respuesta:

```python
import json
from pathlib import Path

ruta = Path("datasets/raw/api_productos.json")
data = json.loads(ruta.read_text(encoding="utf-8"))
print(data.keys())
```

Puedes practicar el mismo procesamiento que harías con una API real, sin depender de internet.

---

## 4. SQL desde Python

### SQLAlchemy

```python
import os
from sqlalchemy import create_engine

usuario = os.getenv("DB_USER", "postgres")
clave = os.getenv("DB_PASSWORD")
host = os.getenv("DB_HOST", "localhost")
puerto = os.getenv("DB_PORT", "5432")
base = os.getenv("DB_NAME", "bootcamp_datos")

engine = create_engine(
    f"postgresql+psycopg2://{usuario}:{clave}@{host}:{puerto}/{base}"
)
```

### Leer con pandas

```python
import pandas as pd

consulta = """
SELECT canal, SUM(venta_neta_pen) AS venta
FROM ventas
WHERE fecha >= DATE '2026-01-01'
GROUP BY canal
ORDER BY venta DESC;
"""
df = pd.read_sql(consulta, engine)
```

### Parámetros

No concatenes valores de usuario en SQL. Usa parámetros:

```python
from sqlalchemy import text

consulta = text("""
    SELECT *
    FROM ventas
    WHERE fecha >= :inicio AND fecha < :fin
""")
df = pd.read_sql(consulta, engine, params={"inicio": "2026-01-01", "fin": "2027-01-01"})
```

### Escribir

```python
df.to_sql("resumen_canal", engine, if_exists="replace", index=False)
```

Para cargas grandes, usa `COPY` o herramientas especializadas.

---

## 5. Variables de entorno

```python
from dotenv import load_dotenv
import os

load_dotenv()
clave = os.getenv("DB_PASSWORD")
if not clave:
    raise RuntimeError("Falta DB_PASSWORD")
```

Archivo `.env` (nunca en Git):

```text
DB_USER=postgres
DB_PASSWORD=tu_clave
DB_HOST=localhost
DB_PORT=5432
DB_NAME=bootcamp_datos
```

`.gitignore` debe incluir `.env`.

---

## 6. Estructura de un pipeline

```text
src/
├── __init__.py
├── config.py        # rutas, constantes
├── carga.py         # CSV, API, SQL
├── validacion.py    # tests de calidad
├── limpieza.py      # transformaciones
├── analisis.py      # KPIs
└── pipeline.py      # orquestación
```

### pipeline.py

```python
import logging
from pathlib import Path

from .carga import cargar_ventas, cargar_clientes
from .limpieza import limpiar_ventas
from .validacion import validar_ventas
from .analisis import resumen_canal

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(message)s",
    handlers=[
        logging.FileHandler("output/pipeline.log", encoding="utf-8"),
        logging.StreamHandler(),
    ],
)

def ejecutar() -> None:
    logging.info("Inicio")
    ventas = cargar_ventas(Path("datasets/raw/ventas.csv"))
    logging.info("Ventas cargadas: %s filas", len(ventas))
    validar_ventas(ventas)
    ventas = limpiar_ventas(ventas)
    resumen = resumen_canal(ventas)
    salida = Path("output/resumen_canal.csv")
    salida.parent.mkdir(parents=True, exist_ok=True)
    resumen.to_csv(salida, index=False)
    logging.info("Salida escrita en %s", salida)

if __name__ == "__main__":
    ejecutar()
```

---

## 7. Idempotencia

Un pipeline idempotente puede ejecutarse varias veces sin duplicar datos.

### Estrategias

- Sobrescribir el archivo de salida (`if_exists="replace"`).
- Borrar la partición del periodo antes de insertar.
- Usar `UPSERT` por clave.
- Calcular una huella (hash) del archivo de entrada.

```python
import hashlib

def hash_archivo(ruta: Path) -> str:
    h = hashlib.sha256()
    with ruta.open("rb") as fh:
        for bloque in iter(lambda: fh.read(8192), b""):
            h.update(bloque)
    return h.hexdigest()
```

Registra el hash para saber si el archivo cambió.

---

## 8. Logs y monitoreo

### Qué registrar

- Inicio y fin.
- Archivo y hash.
- Filas leídas y escritas.
- Validaciones fallidas.
- Duración.
- Errores con traza.

```python
import time

inicio = time.perf_counter()
# proceso
duracion = time.perf_counter() - inicio
logging.info("Duración: %.2f s", duracion)
```

### Niveles

- DEBUG: detalle de desarrollo.
- INFO: hitos.
- WARNING: algo inesperado pero recuperable.
- ERROR: fallo.
- CRITICAL: fallo grave.

---

## 9. Manejo de fallos

```python
def ejecutar_con_reintentos(func, intentos=3, espera=5):
    for i in range(1, intentos + 1):
        try:
            return func()
        except Exception as exc:
            logging.warning("Intento %s falló: %s", i, exc)
            if i == intentos:
                raise
            time.sleep(espera)
```

No reintentes errores de validación (datos incorrectos): reintentar no los arregla. Reintenta fallos transitorios de red o bloqueo.

---

## 10. Programación

### Windows Task Scheduler

- Crear tarea.
- Acción: ejecutar `python.exe`.
- Argumentos: ruta del script.
- Directorio de inicio: raíz del proyecto.
- Frecuencia.
- Registrar salida.

### Cron (Linux/macOS)

```cron
0 7 1 * * cd /ruta/proyecto && .venv/bin/python -m src.pipeline >> logs/cron.log 2>&1
```

### Orquestadores

- Airflow.
- Prefect.
- Dagster.
- GitHub Actions (para tareas simples).

Para un analista, un script programado con logs suele ser suficiente al inicio.

---

## 11. Pruebas

```python
# tests/test_limpieza.py
from src.limpieza import calcular_margen_pct

def test_margen_normal():
    assert calcular_margen_pct(100, 70) == 0.3

def test_margen_venta_cero():
    assert calcular_margen_pct(0, 10) == 0.0
```

```bash
pytest -q
```

No necesitas cobertura total. Prueba las reglas críticas.

---

## 12. Ejemplo: pipeline de reporte

```python
from pathlib import Path
import logging
import pandas as pd

def cargar(ruta: Path) -> pd.DataFrame:
    return pd.read_csv(ruta, parse_dates=["fecha"])

def validar(df: pd.DataFrame) -> None:
    assert not df.duplicated(subset=["venta_id", "linea"]).any(), "Duplicados"
    assert df["venta_neta_pen"].ge(0).all(), "Ventas negativas"
    assert df["fecha"].notna().all(), "Fechas nulas"

def transformar(df: pd.DataFrame) -> pd.DataFrame:
    df = df.copy()
    df["anio_mes"] = df["fecha"].dt.to_period("M").astype(str)
    return df

def resumir(df: pd.DataFrame) -> pd.DataFrame:
    return (
        df.groupby(["anio_mes", "canal"], as_index=False)
          .agg(venta=("venta_neta_pen", "sum"),
               margen=("margen_bruto_pen", "sum"),
               pedidos=("venta_id", "nunique"))
    )

def main() -> None:
    logging.basicConfig(level=logging.INFO)
    df = cargar(Path("datasets/raw/ventas.csv"))
    validar(df)
    resumen = resumir(transformar(df))
    resumen.to_csv("output/resumen_mensual.csv", index=False)
    logging.info("Filas de salida: %s", len(resumen))

if __name__ == "__main__":
    main()
```

---

## 13. Seguridad

- No guardes credenciales en el repositorio.
- Usa variables de entorno o un secret manager.
- Aplica mínimo privilegio en la base.
- No imprimas datos personales.
- Cifra conexiones.
- Audita accesos.
- Ten un plan para rotar claves.

---

## 14. Errores frecuentes

- Concatenar SQL con datos de usuario (inyección).
- No poner timeout a las APIs.
- Reintentar errores de datos.
- No registrar la ejecución.
- Pipeline no idempotente.
- Depender de rutas absolutas.
- Mezclar credenciales en el código.
- No validar la salida.
- Programar un script que depende de una sesión abierta.
- No documentar cómo ejecutarlo.

---

## 15. Práctica

1. Consume `api_productos.json` y normalízalo con pandas.
2. Conéctate a PostgreSQL y ejecuta una consulta con parámetros.
3. Escribe un pipeline con carga, validación, transformación y salida.
4. Registra logs en archivo.
5. Ejecútalo dos veces y verifica que no duplica.
6. Simula un fallo de API y captúralo.
7. Documenta cómo programarlo.

---

## 16. Referencias

- requests. <https://requests.readthedocs.io/>
- SQLAlchemy. <https://docs.sqlalchemy.org/>
- pandas. *SQL queries*. <https://pandas.pydata.org/docs/reference/api/pandas.read_sql.html>
- Python logging. <https://docs.python.org/3/howto/logging.html>
- Prefect. <https://docs.prefect.io/>
- Apache Airflow. <https://airflow.apache.org/docs/>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [02-pandas-analisis.md](02-pandas-analisis.md) · **Siguiente módulo:** [09-visualizacion-storytelling](../09-visualizacion-storytelling/README.md)
