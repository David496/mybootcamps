# Proyecto 05 — Integración SQL + Python y pipeline reproducible

> **Pregunta central:** ¿cómo convertir un proceso manual de reportes en un pipeline validado, reproducible y auditable que entregue los mismos números cada vez?

**Rol simulado:** Analista de datos con responsabilidad de automatización en Andes Retail Perú S.A.C.
**Herramientas:** Python (pandas, sqlite3), SQL (PostgreSQL y SQLite), Git.
**Datos:** los mismos CSV sintéticos del bootcamp.

---

## 1. Contexto de negocio

Cada cierre mensual, un analista descarga ventas, clientes y productos, los pega en Excel, cruza tablas, arma el reporte y lo envía. El proceso tarda horas, depende de una persona y produce diferencias entre versiones. La gerencia pide automatizarlo sin perder control.

El objetivo no es "usar Python porque sí": es **separar extracción, validación, transformación y entrega**, con evidencia de que los números cuadran.

## 2. Preguntas de negocio y técnicas

1. ¿Cómo se automatiza la carga y validación de los CSV?
2. ¿Cómo se garantiza que los totales coincidan con la fuente?
3. ¿Dónde se transforman los datos: Python o SQL?
4. ¿Cómo se entrega un mart listo para BI?
5. ¿Qué pasa si un archivo viene incompleto o con duplicados?
6. ¿Cómo se registra una ejecución para auditoría?

## 3. Arquitectura

```text
CSV (raw)
   │
   ▼
[1] Extract (Python/pandas)
   │
   ▼
[2] Validate (contratos, duplicados, FKs, totales)
   │  falla → error y salida distinta de cero
   ▼
[3] Load staging (SQLite local / PostgreSQL producción)
   │
   ▼
[4] Transform (SQL: vistas de marts)
   │
   ▼
[5] Export (CSV/JSON) → Power BI / Excel
   │
   ▼
[6] Log + resumen de ejecución
```

### Decisiones de diseño

- **Fail-fast:** si la validación falla, no se publica ningún mart.
- **Idempotencia:** cada ejecución recrea la base local y sobrescribe las salidas.
- **Separación:** Python orquesta y valida; SQL transforma y agrega.
- **Trazabilidad:** log con fecha, filas, controles y duración.
- **Sin secretos:** no hay credenciales en el código.
- **Dos motores:** SQLite para demo local sin instalar nada; PostgreSQL para producción.

## 4. Estructura

```text
05-sql-python-integracion/
├── README.md
├── sql/
│   ├── consultas_mart.sql          # vistas SQLite/estándar
│   └── pipeline_postgresql.sql     # versión producción PostgreSQL
├── python/
│   └── pipeline.py
├── docs/
│   └── informe.md
└── output/
    ├── analytics.db
    ├── kpi_mensual.csv
    ├── kpi_categoria.csv
    ├── kpi_cliente.csv
    ├── resumen_ejecucion.json
    └── pipeline.log
```

## 5. Cómo ejecutarlo

### Demo local (sin servidor de base de datos)

```bash
python proyectos/05-sql-python-integracion/python/pipeline.py
```

Crea `output/analytics.db` (SQLite), ejecuta las vistas de `sql/consultas_mart.sql`, exporta los CSV y escribe el log. Si algo falla, devuelve código 1.

### PostgreSQL (producción)

Desde la raíz:

```bash
psql -U postgres -d bootcamp -f proyectos/05-sql-python-integracion/sql/pipeline_postgresql.sql
```

Crea el esquema `intg`, carga los CSV con `\copy`, valida y construye vistas de marts. Requiere PostgreSQL 15+ y permisos de creación.

## 6. Contrato de datos

### `ventas.csv`

| Columna | Tipo | Regla |
|---|---|---|
| `venta_id` | texto | no nulo |
| `linea` | entero | no nulo; único con `venta_id` |
| `fecha` | fecha | entre 2024-01-01 y 2026-11-30 |
| `cliente_id` | texto | debe existir en clientes |
| `producto_id` | texto | debe existir en productos |
| `venta_neta_pen` | decimal | ≥ 0 |
| `margen_bruto_pen` | decimal | ≤ venta neta |

### Controles de aceptación

- 6 500 filas.
- 0 duplicados en `venta_id + linea`.
- 0 referencias huérfanas.
- Venta neta total `S/ 40 550 916,45` ± S/ 0,05.
- Margen bruto total `S/ 14 007 125,30` ± S/ 0,05.

Si un control falla, el pipeline se detiene y reporta el motivo.

## 7. Qué hace el pipeline

1. Lee los tres CSV con tipos y fechas.
2. Verifica columnas obligatorias y filas.
3. Valida duplicados, FKs, importes y fechas.
4. Reconciliación contra totales de control.
5. Carga tablas `ventas`, `clientes`, `productos` en SQLite.
6. Ejecuta las vistas SQL de marts.
7. Exporta:
   - `kpi_mensual.csv`: 35 meses (2024-01 a 2026-11).
   - `kpi_categoria.csv`: 4 categorías.
   - `kpi_cliente.csv`: 80 clientes.
8. Escribe `resumen_ejecucion.json` y `pipeline.log`.
9. Devuelve 0 si todo está bien; 1 si falla.

## 8. Resultado de la ejecución de referencia

- Filas extraídas: **6 500 ventas, 80 clientes, 24 productos**.
- Controles: **9/9 correctos**.
- Meses en el mart: **35**.
- Categorías: **4**.
- Clientes: **80**.
- Duración: **1,07 s** en la ejecución de referencia (depende del equipo).
- Salidas: 3 CSV, 1 base SQLite, 1 JSON, 1 log.

> Los tiempos son referenciales y dependen del equipo. No se promete un SLA.

## 9. Manejo de errores

| Error | Respuesta |
|---|---|
| Falta un archivo | Mensaje claro y código 1 |
| Falta una columna | Lista de columnas faltantes |
| Duplicados | Cuenta y detiene |
| FK huérfana | Cuenta y detiene |
| Total no coincide | Diferencia y detiene |
| SQL inválido | Rollback de la transacción y código 1 |
| Error inesperado | Log con traza y código 1 |

**No se publica un mart parcial.** Si falla la transformación, se conserva la ejecución anterior o se marca como inválida.

## 10. Buenas prácticas aplicadas

- Funciones pequeñas y nombres explícitos.
- Tipos y docstrings.
- Logging, no `print` para diagnóstico.
- Sin credenciales en código.
- Sin modificar los CSV originales.
- Validación antes de transformar.
- SQL versionado en archivos.
- Salidas reproducibles.
- Código de salida para CI.

## 11. Limitaciones

- SQLite es una demo local; no reemplaza PostgreSQL en concurrencia y permisos.
- Carga completa (full refresh), no incremental.
- Sin orquestador (Airflow/Prefect) ni scheduler.
- Sin tests unitarios formales; las validaciones son de datos.
- Sin conexión a API ni base transaccional real.
- Datos sintéticos.
- El pipeline no envía correos ni publica en Power BI Service.

## 12. Entregables

- `python/pipeline.py`: extract, validate, load, transform, export.
- `sql/consultas_mart.sql`: vistas de marts.
- `sql/pipeline_postgresql.sql`: versión producción.
- `docs/informe.md`: resultados y decisiones.
- Este README.

## 13. Descripción para el CV

> **Pipeline de datos SQL + Python.** Automaticé la validación y carga de 6 500 ventas, 80 clientes y 24 productos, con controles de duplicados, integridad referencial y reconciliación de totales. Separé orquestación (Python) y transformación (SQL), generé marts mensuales, por categoría y por cliente, y documenté manejo de errores, idempotencia y logging.

## 14. Referencias

- Python. *sqlite3*. <https://docs.python.org/3/library/sqlite3.html>
- pandas. *Documentation*. <https://pandas.pydata.org/docs/>
- PostgreSQL. *COPY*. <https://www.postgresql.org/docs/current/sql-copy.html>
- Google. *Data validation*. <https://cloud.google.com/dataflow/docs/>
- `plantillas/checklist-calidad-datos.md`.

**Consultado:** 2026-12-12.

---

**Anterior:** [04-analisis-operativo-inventarios](../04-analisis-operativo-inventarios/README.md) · **Siguiente:** [06-business-intelligence](../06-business-intelligence/README.md) · **Volver:** [README](../../README.md)
