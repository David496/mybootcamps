# Herramientas del analista de datos

> Stack priorizado para conseguir el primer empleo, sin convertir el aprendizaje en una carrera por coleccionar software. La regla es simple: **primero dominar lo fundamental, después ampliar**.

---

## 1. Priorización en tres niveles

### Nivel A — imprescindible para comenzar

| Herramienta | Uso principal | Nivel esperado para junior |
|---|---|---|
| Excel | Análisis rápido, reportes, validación, tablas dinámicas | Intermedio-avanzado |
| SQL / PostgreSQL | Extraer, unir, agregar y analizar datos | Intermedio |
| Power BI Desktop | Modelo, DAX, visualización | Intermedio |
| Power Query | Limpieza y transformación repetible | Intermedio |
| DAX básico | Medidas, filtros, time intelligence | Básico-intermedio |
| Git / GitHub | Versionar y publicar proyectos | Básico |
| Estadística descriptiva | Medir, comparar, detectar anomalías | Intermedio |
| Python + pandas | Automatización y análisis reproducible | Básico-intermedio |

### Nivel B — diferenciador

- Power BI Service: publicación, workspaces, apps, refresh, RLS.
- SQL avanzado: CTE, window functions, optimización.
- Modelado dimensional: star schema, SCD, granularidad.
- Power Query avanzado y lenguaje M.
- Python: APIs, automatización, reportes, matplotlib/Seaborn.
- Git colaborativo: ramas, pull requests, revisión.
- Excel: Power Pivot, modelo de datos, DAX.
- Tableau o Looker Studio como segunda herramienta de visualización.
- Inglés técnico para documentación y entrevistas.

### Nivel C — especialización

- Microsoft Fabric, OneLake, Direct Lake.
- Azure, AWS, GCP, Snowflake, Databricks.
- dbt, Airflow, Prefect.
- Spark, Delta Lake, Kafka.
- Machine learning con scikit-learn.
- Gobierno de datos, catálogo, linaje.
- Analítica avanzada, experimentación y causalidad.

No es necesario dominar el nivel C para un puesto junior. Se aprende según el rol y el sector.

---

## 2. Entorno mínimo recomendado

### Hardware

- Laptop con 16 GB de RAM (8 GB funciona, pero Power BI y Python se sienten lentos).
- 20 GB libres para datasets y herramientas.
- Conexión estable a internet.

### Software gratuito

| Software | Para qué | Nota |
|---|---|---|
| Excel (Microsoft 365) | Análisis y reportes | La versión de escritorio es la relevante; alternativas como LibreOffice no cubren todas las funciones modernas |
| PostgreSQL + pgAdmin | Base de datos y SQL | Gratuito y robusto |
| DBeaver Community | Cliente SQL universal | Útil para PostgreSQL, MySQL y SQL Server |
| Power BI Desktop | BI | Gratuito en Windows; publicar requiere licencia |
| Python 3.11+ | Análisis y automatización | Instalar desde python.org |
| VS Code | Editor y notebooks | Extensiones de Python, Jupyter, SQL |
| Git | Control de versiones | Git for Windows |
| GitHub | Portafolio y colaboración | Cuenta gratuita |
| JupyterLab / Notebook | Análisis exploratorio | Se instala con pip |
| draw.io / Mermaid | Diagramas | Mermaid funciona en Markdown/GitHub |

### Alternativas de bajo costo

- Google Colab para practicar Python sin instalar nada.
- Looker Studio para dashboards gratuitos.
- Metabase o Apache Superset para BI open source.
- SQLite para practicar SQL sin servidor (útil para aprender, no reemplaza PostgreSQL).
- GitHub Codespaces o editores en la nube para proyectos pequeños.

---

## 3. Instalación paso a paso

### 3.1 PostgreSQL en Windows

1. Descarga el instalador desde [postgresql.org/download/windows](https://www.postgresql.org/download/windows/).
2. Ejecuta el instalador y conserva la contraseña del usuario `postgres`.
3. Instala pgAdmin y DBeaver.
4. Abre pgAdmin, crea una base de datos `bootcamp_datos`.
5. Crea el esquema y carga los CSV con `COPY` o con la interfaz de importación.
6. Verifica la conexión:

```sql
SELECT version();
```

> En Windows, `COPY` lee archivos del servidor. Si tu archivo está en tu equipo, usa `\copy` desde `psql` o la opción de importación de pgAdmin.

### 3.2 Python y entorno virtual

```bash
python -m venv .venv
# Windows PowerShell
.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install pandas numpy matplotlib seaborn plotly openpyxl requests sqlalchemy psycopg2-binary scipy statsmodels scikit-learn jupyterlab
```

Guarda las versiones:

```bash
pip freeze > requirements.txt
```

En el repositorio hay un `requirements.txt` de referencia. Ajusta las versiones a las que realmente uses.

### 3.3 Power BI Desktop

1. Descarga desde [Microsoft Power BI Desktop](https://powerbi.microsoft.com/desktop/).
2. Instala y abre.
3. Verifica que puedes conectarte a CSV y a PostgreSQL.
4. Para publicar necesitas una cuenta de Power BI y, según el escenario, licencia Pro o capacidad Premium/Fabric.

### 3.4 Git y GitHub

```bash
git --version
git config --global user.name "Tu Nombre"
git config --global user.email "tu-correo@example.com"
```

Crea un repositorio en GitHub y conéctalo con `git remote add origin`.

---

## 4. Qué aprender primero en cada herramienta

### Excel

1. Referencias absolutas y relativas.
2. Tablas estructuradas.
3. `BUSCARX`, `INDICE`/`COINCIDIR`, `SUMAR.SI.CONJUNTO`, `CONTAR.SI.CONJUNTO`, `SI.ERROR`.
4. Tablas dinámicas y segmentadores.
5. Power Query: importar, limpiar, combinar, anexar.
6. Modelo de datos y medidas básicas.

### SQL

1. `SELECT`, `WHERE`, `ORDER BY`.
2. `GROUP BY`, `HAVING`, agregaciones.
3. `JOIN` y validación de duplicados.
4. Subconsultas y CTE.
5. Funciones de ventana.
6. `EXPLAIN` e índices.

### Power BI

1. Conectar y transformar.
2. Modelo estrella y calendario.
3. Relaciones y direcciones de filtro.
4. Medidas y `CALCULATE`.
5. Visualización y storytelling.
6. Service, RLS y actualización.

### Python

1. Tipos, listas, diccionarios, funciones.
2. pandas: `read_csv`, `head`, `info`, `loc`, `groupby`, `merge`, `to_datetime`, `pivot_table`.
3. Limpieza y validaciones.
4. Gráficos.
5. Automatización y lectura de SQL/APIs.

---

## 5. Herramientas por etapa del proceso

| Etapa | Herramientas | Entregable |
|---|---|---|
| Entender el problema | Entrevistas, Jira, Confluence, Miro | Documento de requerimientos |
| Obtener datos | SQL, Power Query, Python, APIs, Excel | Dataset crudo + fuente documentada |
| Perfilar y limpiar | Excel, pandas, Power Query, SQL | Quality report |
| Modelar | SQL, Power BI, dbt | Modelo dimensional/semántico |
| Analizar | SQL, pandas, Excel, estadística | Notebook/informe |
| Visualizar | Power BI, Tableau, Looker Studio | Dashboard |
| Automatizar | Python, Airflow, dbt, Power Query | Pipeline |
| Versionar | Git/GitHub | Repositorio |
| Comunicar | PowerPoint, Word, Notion, dashboard | Informe/presentación |

---

## 6. Criterios para elegir una herramienta

1. **¿Qué problema resuelve?** No empieces por la herramienta.
2. **¿Qué usa la empresa?** Aprende lo que pide el mercado, no lo que es más divertido.
3. **¿Cuál es el costo total?** Licencias, capacitación, infraestructura, mantenimiento.
4. **¿Cómo se integra?** Conectores, seguridad, gobierno, actualización.
5. **¿Qué tan reproducible es?** ¿Puede otra persona ejecutar tu análisis?
6. **¿Escala?** ¿Funciona con 10 000 filas y con 10 millones?
7. **¿Quién lo mantiene?** Una herramienta que nadie sabe mantener es una deuda.

---

## 7. Errores frecuentes con el stack

- Instalar 20 herramientas y no dominar ninguna.
- Usar Python para algo que Excel resuelve en 2 minutos (y viceversa).
- Hacer todo en Power BI sin entender SQL.
- Modelar en Excel con 50 000 filas y fórmulas volátiles.
- Publicar un dashboard sin permisos ni actualización.
- Usar una API sin manejar errores, límites ni credenciales.
- Subir datos sensibles a GitHub.
- Copiar código de IA sin validar dependencias ni resultados.

---

## 8. Requisitos y licencias: lo que debes verificar

| Producto | Realidad |
|---|---|
| Power BI Desktop | Gratuito; crear/publicar en el servicio requiere licencia |
| Power BI Pro | Licencia por usuario; necesaria para compartir en muchos escenarios |
| Power BI Premium / Fabric | Capacidad organizacional; costos según SKU y región |
| Copilot en Power BI | Requiere capacidad Fabric F2+ o Premium P1+ pagada y habilitación; no basta Pro/PPU |
| Excel | Licencia Microsoft 365 o versión perpetua; funciones modernas dependen de la versión |
| Tableau Public | Gratuito, pero los datos/publicaciones son públicos; no para datos confidenciales |
| Tableau Desktop | Licencia comercial; Tableau Desktop Specialist es una certificación de entrada |
| Looker Studio | Gratuito; Looker (empresarial) es otro producto |
| PostgreSQL / MySQL / SQLite | Software libre |
| SQL Server | Ediciones gratuitas/Developer; producción según licencia |
| Snowflake / Databricks / BigQuery | Modelos de consumo/cloud; costs variables |
| dbt | dbt Core es open source; dbt Cloud es comercial |

**Regla:** antes de invertir en una certificación o licencia, verifica la página oficial y el precio en tu país. Las condiciones cambian.

---

**Relacionado:** [README](README.md) · [Roadmap](ROADMAP.md) · [Certificaciones](CERTIFICACIONES.md) · [Referencias](REFERENCIAS.md) · [Recursos gratuitos](recursos/herramientas-gratuitas.md)
