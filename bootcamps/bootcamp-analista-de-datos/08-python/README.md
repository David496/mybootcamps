# Módulo 08 — Python para análisis de datos

> Python no reemplaza Excel ni SQL: los complementa. Sirve para automatizar lo repetitivo, analizar volúmenes que una hoja no soporta, conectar APIs y construir procesos reproducibles.

---

## 1. Introducción

Un analista no necesita ser desarrollador, pero sí escribir scripts claros, usar pandas con criterio, leer archivos, consumir APIs, conectarse a bases de datos y dejar un proceso que otra persona pueda ejecutar. Python es el lenguaje más usado para análisis de datos y aparece cada vez más en ofertas peruanas, a menudo como "deseable" y cada vez más como "requisito".

Este módulo va de los fundamentos del lenguaje a un pipeline reproducible con logs y validaciones. Se practica con los CSV del bootcamp y con la API simulada de productos.

## 2. Objetivos de aprendizaje

1. Usar tipos, variables, condicionales, bucles y funciones.
2. Leer y escribir archivos CSV, JSON y Excel.
3. Manejar errores y registrar mensajes.
4. Crear entornos virtuales e instalar dependencias.
5. Cargar, seleccionar, filtrar y transformar datos con pandas.
6. Agrupar, combinar y analizar series temporales.
7. Detectar y tratar nulos, duplicados y tipos.
8. Consumir una API con `requests` y validar el JSON.
9. Conectarse a PostgreSQL desde Python.
10. Construir un pipeline idempotente con logs y validaciones.
11. Documentar y versionar el código.
12. Evitar errores comunes de rendimiento y reproducibilidad.

## 3. Importancia profesional

En una entrevista pueden pedirte:

- "¿Cómo lees un CSV de 2 GB?"
- "¿Qué diferencia hay entre `merge` y `concat`?"
- "¿Cómo evitas duplicar filas al unir tablas?"
- "¿Cómo automatizas un reporte mensual?"
- "¿Qué haces si la API falla?"
- "¿Cómo aseguras que el script se pueda volver a ejecutar?"

Un analista que escribe código legible y valida resultados transmite confianza. Uno que solo copia snippets, no.

## 4. Conocimientos previos

- Módulo 04: SQL y tablas.
- Módulo 05: estadística descriptiva.
- Módulo 06: calidad de datos.
- Lógica básica de programación (deseable).

## 5. Mapa del módulo

| Archivo | Contenido |
|---|---|
| [01-python-fundamentos.md](01-python-fundamentos.md) | Tipos, control, funciones, archivos, errores, entorno |
| [02-pandas-analisis.md](02-pandas-analisis.md) | DataFrame, limpieza, groupby, merge, fechas, EDA |
| [03-apis-sql-automatizacion.md](03-apis-sql-automatizacion.md) | APIs, SQL, pipeline, logs, idempotencia |

## 6. Desarrollo conceptual

### 6.1 Por qué Python

- Automatización.
- Análisis reproducible.
- Ecosistema de librerías.
- Integración con APIs y bases de datos.
- Puente hacia machine learning.
- Demanda creciente en el mercado.

### 6.2 Qué debe saber un analista

No necesitas:

- Frameworks web.
- Desarrollo de aplicaciones.
- Ingeniería de software avanzada.

Sí necesitas:

- Leer y escribir archivos.
- Transformar datos con pandas.
- Hacer consultas SQL desde código.
- Consumir APIs.
- Manejar errores.
- Escribir funciones y scripts.
- Documentar.
- Versionar.

### 6.3 Entorno

- Python 3.11+.
- Entorno virtual (`.venv`).
- `requirements.txt`.
- Editor (VS Code) o notebook (Jupyter).
- Git.

### 6.4 pandas

pandas introduce dos estructuras:

- **Series:** una columna.
- **DataFrame:** tabla.

Operaciones esenciales:

- Selección y filtrado.
- Limpieza.
- Agrupación.
- Combinación.
- Fechas.
- Exportación.

### 6.5 Reproducibilidad

Un script reproducible:

- Tiene instrucciones claras.
- Declara dependencias.
- No depende de rutas absolutas personales.
- No requiere pasos manuales ocultos.
- Registra errores.
- Produce el mismo resultado.

### 6.6 Buenas prácticas

- Funciones pequeñas.
- Nombres claros.
- `pathlib` en lugar de concatenar rutas.
- `logging` en lugar de `print` en producción.
- Validaciones.
- Manejo de excepciones.
- No hardcodear credenciales.
- Tests básicos.

## 7. Funcionamiento interno: del archivo al resultado

```mermaid
flowchart LR
    A[CSV / API / SQL] --> B[Lectura]
    B --> C[Validación]
    C --> D[Limpieza]
    D --> E[Transformación]
    E --> F[Agregación]
    F --> G[Exportación]
    G --> H[Log]
```

Cada etapa debe poder ejecutarse y verificarse por separado.

## 8. Herramientas

- Python 3.11+.
- pandas, NumPy.
- matplotlib, Seaborn.
- requests.
- SQLAlchemy, psycopg2.
- openpyxl.
- JupyterLab o VS Code.
- pytest (opcional).
- Git.

Instalación:

```bash
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
```

## 9. Caso empresarial: reporte automatizado

Comercial Andina recibe cada mes:

- Un CSV de ventas.
- Un JSON de productos desde una API.
- Una tabla de clientes en PostgreSQL.

El analista debe generar:

- Ventas y margen por canal.
- Top 10 productos.
- Validación de huérfanos.
- Archivo Excel con formato.
- Log de ejecución.

**Solución:** pipeline en Python con funciones, validaciones, logs y salida versionada.

## 10. Procedimiento paso a paso

1. Crea el entorno virtual.
2. Instala dependencias.
3. Carga los datos.
4. Perfila y valida.
5. Limpia y transforma.
6. Agrupa y calcula KPIs.
7. Cruza fuentes.
8. Exporta.
9. Registra el resultado.
10. Documenta cómo ejecutar.

## 11. Buenas prácticas

- Usa `pathlib`.
- Define funciones con una responsabilidad.
- Valida antes de transformar.
- Registra filas antes y después.
- No silencies excepciones.
- No hardcodees contraseñas.
- Usa `if __name__ == "__main__":`.
- Escribe un README de ejecución.
- Versiona el código, no los datos generados.
- Prueba con un subconjunto.

## 12. Errores frecuentes

- Usar `print` para depurar y dejarlo en producción.
- Ignorar tipos al leer CSV.
- Hacer `merge` sin validar cardinalidad.
- Modificar el DataFrame original sin querer.
- Usar bucles fila por fila en lugar de vectorización.
- No manejar zonas horarias.
- Guardar credenciales en el código.
- No fijar versiones.
- Depender de una ruta absoluta.
- No documentar.

## 13. Limitaciones

Python es potente, pero no siempre es la mejor herramienta:

- Para reportes interactivos, Power BI.
- Para transformaciones simples, SQL o Power Query.
- Para datos masivos distribuidos, Spark.
- Para estadística inferencial formal, R o statsmodels.

El objetivo es elegir la herramienta adecuada, no usar Python para todo.

## 14. Documentación

Cada script debe incluir:

- Objetivo.
- Entradas.
- Salidas.
- Requisitos.
- Cómo ejecutar.
- Supuestos.
- Validaciones.
- Limitaciones.
- Autor y fecha.

## 15. Glosario

**Python, intérprete, variable, tipo, lista, diccionario, función, módulo, paquete, entorno virtual, pandas, Series, DataFrame, índice, groupby, merge, API, JSON, SQLAlchemy, logging, excepción, idempotencia, vectorización.**

## 16. Referencias

- Python. <https://docs.python.org/3/>
- pandas. <https://pandas.pydata.org/docs/>
- NumPy. <https://numpy.org/doc/stable/>
- requests. <https://requests.readthedocs.io/>
- SQLAlchemy. <https://docs.sqlalchemy.org/>
- McKinney, W. *Python for Data Analysis*.

**Consultado:** 2026-12-12.

---

**Siguiente:** [01-python-fundamentos.md](01-python-fundamentos.md) · **Volver:** [README](../README.md)
