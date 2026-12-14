# Fundamentos de Python para analistas

> No necesitas convertirte en ingeniero de software. Necesitas escribir scripts que otra persona pueda leer, ejecutar y corregir sin adivinar.

---

## 1. Entorno de trabajo

### Instalación

1. Descarga Python 3.11+ desde <https://www.python.org/downloads/>.
2. En Windows, marca "Add Python to PATH".
3. Verifica:

```bash
python --version
pip --version
```

### Entorno virtual

```bash
cd bootcamp-analista-de-datos
python -m venv .venv
.venv\Scripts\activate        # Windows
source .venv/bin/activate     # macOS/Linux
pip install -r requirements.txt
```

### Por qué un entorno virtual

- Aísla dependencias por proyecto.
- Evita conflictos de versiones.
- Permite reproducir el entorno.

### Verificar paquetes

```bash
pip list
pip freeze > requirements-lock.txt
```

---

## 2. Tipos y variables

```python
nombre = "Comercial Andina"      # str
ventas = 40550916.45              # float
pedidos = 3304                    # int
activo = True                     # bool
fecha = "2026-12-12"              # str (para fechas usa datetime)
sin_dato = None                   # None
```

### Conversión

```python
int("10")          # 10
float("10.5")      # 10.5
str(10)            # "10"
bool(0)            # False
bool("0")          # True (cadena no vacía)
```

Cuidado: `bool("False")` es `True`. No conviertas texto a booleano sin un mapa explícito.

---

## 3. Colecciones

### Listas

```python
canales = ["Tienda", "Online", "Corporativo"]
canales.append("Distribuidor")
canales[0]          # "Tienda"
canales[-1]         # "Distribuidor"
len(canales)        # 4
```

### Diccionarios

```python
kpis = {"ventas": 40550916.45, "margen": 14007125.30}
kpis["ticket"] = 12270.00
kpis.get("churn", 0)
```

### Tuplas

```python
periodo = (2024, 2026)
```

### Conjuntos

```python
ciudades = {"Lima", "Arequipa", "Cusco"}
```

Útiles para deduplicar y comparar membresía.

### Comprensiones

```python
canales_upper = [c.upper() for c in canales]
ventas_por_canal = {c: 0 for c in canales}
```

---

## 4. Control de flujo

### Condicionales

```python
if ventas > 40_000_000:
    categoria = "Alta"
elif ventas > 20_000_000:
    categoria = "Media"
else:
    categoria = "Baja"
```

### Bucles

```python
for canal in canales:
    print(canal)

for i, canal in enumerate(canales, start=1):
    print(i, canal)
```

### While

```python
intentos = 0
while intentos < 3:
    intentos += 1
```

Evita bucles infinitos. En análisis de datos, prefiere operaciones vectorizadas de pandas a bucles fila por fila.

---

## 5. Funciones

```python
def margen_pct(venta: float, costo: float) -> float:
    """Devuelve el margen porcentual; 0 si la venta es cero."""
    if venta == 0:
        return 0.0
    return (venta - costo) / venta
```

### Argumentos

```python
def resumen(ventas, margen=0.0, moneda="PEN"):
    return {"ventas": ventas, "margen": margen, "moneda": moneda}

resumen(1000)
resumen(1000, margen=300)
resumen(ventas=1000, moneda="USD")
```

### Buenas prácticas

- Una función, una responsabilidad.
- Nombres con verbos: `calcular_margen`, `cargar_ventas`.
- Docstring breve.
- Tipos anotados cuando ayuden.
- Evita efectos secundarios ocultos.

---

## 6. Archivos y rutas

### pathlib

```python
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent
RAW = BASE / "datasets" / "raw"
ventas_path = RAW / "ventas.csv"

if not ventas_path.exists():
    raise FileNotFoundError(f"No existe {ventas_path}")
```

`pathlib` funciona en Windows, macOS y Linux. Evita concatenar strings con `\`.

### Leer texto

```python
texto = ventas_path.read_text(encoding="utf-8")
```

### Escribir texto

```python
salida = BASE / "output" / "resumen.txt"
salida.parent.mkdir(parents=True, exist_ok=True)
salida.write_text("Ventas: 40550916.45\n", encoding="utf-8")
```

### CSV con la librería estándar

```python
import csv

with open(ventas_path, encoding="utf-8", newline="") as fh:
    lector = csv.DictReader(fh)
    primera = next(lector)
```

Para análisis, usa pandas. Para procesos simples, `csv` es suficiente.

---

## 7. JSON

```python
import json

with open("datasets/raw/api_productos.json", encoding="utf-8") as fh:
    data = json.load(fh)

print(data.keys())
```

Escribir:

```python
with open("output/resumen.json", "w", encoding="utf-8") as fh:
    json.dump(data, fh, ensure_ascii=False, indent=2)
```

`ensure_ascii=False` conserva tildes y ñ.

---

## 8. Errores y excepciones

```python
try:
    df = pd.read_csv(ruta)
except FileNotFoundError:
    print(f"No se encontró {ruta}")
except pd.errors.EmptyDataError:
    print("El archivo está vacío")
except Exception as exc:
    print(f"Error inesperado: {exc}")
    raise
```

### Reglas

- Captura lo específico, no todo con `except:`.
- No silencies errores sin registrar.
- Vuelve a lanzar (`raise`) si no puedes recuperarte.
- Usa `finally` para cerrar recursos.
- No uses excepciones para control de flujo normal.

### Validaciones con assert

```python
assert df["venta_id"].notna().all(), "venta_id tiene nulos"
```

En producción, usa validaciones explícitas y mensajes claros.

---

## 9. Logging

```python
import logging

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(message)s",
    handlers=[
        logging.FileHandler("output/pipeline.log", encoding="utf-8"),
        logging.StreamHandler(),
    ],
)

logging.info("Inicio del pipeline")
logging.warning("Se encontraron 3 filas con nulos")
logging.error("Falló la carga")
```

Ventajas frente a `print`:

- Niveles.
- Timestamp.
- Archivo y consola.
- Se puede desactivar o configurar.

---

## 10. Módulos y paquetes

```python
# archivo: utils/limpieza.py
def normalizar_canal(valor: str) -> str:
    return valor.strip().title()

# archivo: pipeline.py
from utils.limpieza import normalizar_canal
```

### Estructura sugerida

```text
proyecto/
├── datos/
├── src/
│   ├── __init__.py
│   ├── carga.py
│   ├── limpieza.py
│   ├── analisis.py
│   └── pipeline.py
├── tests/
├── requirements.txt
└── README.md
```

Para proyectos pequeños, un solo script bien organizado es suficiente. No sobreestructures.

---

## 11. Fechas y horas

```python
from datetime import date, datetime, timedelta

hoy = date.today()
inicio = date(2026, 1, 1)
fin = date(2026, 12, 31)
duracion = fin - inicio
nueva = hoy + timedelta(days=7)
```

### Zonas horarias

```python
from zoneinfo import ZoneInfo

lima = ZoneInfo("America/Lima")
ahora_lima = datetime.now(lima)
```

Perú usa UTC−5 todo el año, sin horario de verano. Aun así, declara la zona si trabajas con eventos.

---

## 12. Estilo y legibilidad

- Sigue PEP 8 en lo básico.
- Líneas de máximo ~88-100 caracteres.
- Nombres en `snake_case`.
- Constantes en `MAYÚSCULAS`.
- Espacios alrededor de operadores.
- Docstrings en funciones públicas.
- Evita abreviaturas crípticas.

```python
# Mal
def f(v,c): return (v-c)/v if v else 0

# Bien
def calcular_margen_pct(venta: float, costo: float) -> float:
    """Calcula el margen porcentual y evita división por cero."""
    return (venta - costo) / venta if venta else 0.0
```

---

## 13. Script vs notebook

| Uso | Herramienta |
|---|---|
| Exploración | Notebook |
| Proceso repetible | Script |
| Reporte narrativo | Notebook o Quarto |
| Pipeline programado | Script |
| Enseñanza | Notebook |

Un notebook puede volverse difícil de versionar y ejecutar en orden. Para producción, script + funciones + tests.

---

## 14. Ejercicio

1. Crea `.venv` e instala `requirements.txt`.
2. Escribe una función `calcular_margen_pct`.
3. Lee `ventas.csv` con `csv.DictReader` y cuenta filas.
4. Lee `api_productos.json` y muestra las claves.
5. Escribe un log en `output/`.
6. Provoca un `FileNotFoundError` y captúralo.
7. Refactoriza el código en dos módulos.

---

## 15. Referencias

- Python Tutorial. <https://docs.python.org/3/tutorial/>
- PEP 8. <https://peps.python.org/pep-0008/>
- pathlib. <https://docs.python.org/3/library/pathlib.html>
- logging. <https://docs.python.org/3/library/logging.html>
- Real Python. <https://realpython.com/>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [02-pandas-analisis.md](02-pandas-analisis.md)
