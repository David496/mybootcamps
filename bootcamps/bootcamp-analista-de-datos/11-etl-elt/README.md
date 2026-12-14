# Módulo 11 — ETL, ELT y procesamiento de datos

> Un análisis confiable depende de un proceso confiable. ETL/ELT es la disciplina de mover y transformar datos de forma repetible, observable y segura.

---

## 1. Introducción

ETL (Extract, Transform, Load) y ELT (Extract, Load, Transform) describen cómo los datos pasan de sistemas operativos a almacenes analíticos. La diferencia principal es dónde se transforma: antes o después de cargar.

Un analista no siempre construye pipelines, pero sí los usa, los valida y a menudo los mantiene. Entender las capas, la idempotencia, los logs y la calidad evita que un dashboard dependa de un proceso frágil que nadie sabe reparar.

## 2. Objetivos de aprendizaje

1. Diferenciar ETL, ELT y sus variantes.
2. Diseñar capas raw, staging, intermediate y marts.
3. Explicar procesos batch, micro-batch y streaming.
4. Diseñar un pipeline idempotente con validaciones y logs.
5. Manejar errores, reintentos y dependencias.
6. Entender orquestación y herramientas (Airflow, dbt, Prefect).
7. Aplicar calidad de datos en cada etapa.
8. Documentar linaje y responsabilidades.
9. Reconocer cuándo el trabajo es de un analista, un analytics engineer o un data engineer.
10. Diseñar un pipeline para el dataset del bootcamp.

## 3. Importancia profesional

En una entrevista pueden pedirte:

- "¿Qué diferencia hay entre ETL y ELT?"
- "¿Cómo evitas duplicar datos si el proceso se ejecuta dos veces?"
- "¿Qué pasa si la fuente falla a mitad de la carga?"
- "¿Cómo monitoreas un pipeline?"
- "¿Dónde transformas: en Python, en SQL o en dbt?"
- "¿Quién es responsable de la calidad?"

Un analista que entiende el proceso completo puede diagnosticar un dato raro sin esperar al equipo de ingeniería.

## 4. Conocimientos previos

- Módulo 03: bases de datos.
- Módulo 04: SQL.
- Módulo 06: calidad de datos.
- Módulo 08: Python.

## 5. Mapa del módulo

| Archivo | Contenido |
|---|---|
| [01-arquitectura-etl-elt.md](01-arquitectura-etl-elt.md) | ETL vs ELT, capas, batch/streaming, diseño |
| [02-pipelines-validacion.md](02-pipelines-validacion.md) | Idempotencia, errores, logs, tests, linaje |
| [03-orquestacion-herramientas.md](03-orquestacion-herramientas.md) | Airflow, dbt, Prefect, nube, buenas prácticas |

## 6. Desarrollo conceptual

### 6.1 ETL

```text
Extract → Transform → Load
```

- Transformación antes de cargar.
- Común en data warehouses tradicionales.
- Requiere cómputo intermedio.
- Útil cuando el destino no tiene capacidad de transformación.

### 6.2 ELT

```text
Extract → Load → Transform
```

- Carga cruda primero.
- Transformación dentro del warehouse (SQL, dbt).
- Aprovecha el poder del motor analítico.
- Común en cloud moderno.

### 6.3 Capas

| Capa | Propósito | Ejemplo |
|---|---|---|
| Raw / Bronze | Copia fiel de la fuente | `raw.ventas` |
| Staging / Silver | Limpieza, tipado, deduplicación | `stg_ventas` |
| Intermediate | Lógica reutilizable | `int_ventas_cliente` |
| Marts / Gold | Modelos para consumo | `fct_ventas`, `dim_clientes` |

No todas las empresas usan los mismos nombres. Lo importante es separar responsabilidades.

### 6.4 Batch vs streaming

- **Batch:** procesa bloques periódicos. Simple, barato, suficiente para la mayoría de reportes.
- **Micro-batch:** lotes pequeños frecuentes.
- **Streaming:** evento por evento. Complejo, costoso, útil para alertas en tiempo real.

No elijas streaming si la decisión es mensual.

### 6.5 Idempotencia

Ejecutar dos veces no debe duplicar datos. Estrategias:

- `TRUNCATE` + `INSERT`.
- `DELETE` por partición + `INSERT`.
- `MERGE`/`UPSERT`.
- Sobrescribir archivos.

### 6.6 Orquestación

Coordina tareas, dependencias, reintentos y alertas.

- Airflow (DAGs).
- Prefect (Python).
- Dagster (assets).
- dbt Cloud jobs.
- GitHub Actions.
- Cron + script (simple).

### 6.7 Observabilidad

- Logs.
- Métricas.
- Alertas.
- Linaje.
- Historial de ejecuciones.
- Calidad de datos.

## 7. Funcionamiento interno

```mermaid
flowchart LR
    A[ERP] --> B[Raw]
    C[CRM] --> B
    D[API] --> B
    B --> E[Staging]
    E --> F[Intermediate]
    F --> G[Marts]
    G --> H[BI]
    B --> I[Logs]
    E --> J[Tests]
    G --> J
```

Cada capa debe ser reproducible y validada. Si falla una transformación, no se publica el mart.

## 8. Herramientas

- Python + pandas para prototipos.
- SQL para transformaciones.
- dbt para modelos y tests.
- Airflow/Prefect para orquestación.
- Great Expectations para validación.
- PostgreSQL para práctica.
- Git para versionado.

## 9. Caso empresarial

Comercial Andina quiere un pipeline mensual que:

1. Cargue ventas, clientes y productos.
2. Valide claves y totales.
3. Limpie y normalice.
4. Construya un mart mensual por canal.
5. Registre logs.
6. No duplique datos si se ejecuta dos veces.
7. Alerte si falta un archivo o un total no cuadra.

**Diseño:** script Python para extracción y carga, SQL/dbt para transformación, tests, log y programación.

## 10. Procedimiento paso a paso

1. Define fuentes y destino.
2. Define capas y responsabilidades.
3. Diseña el esquema de staging.
4. Implementa extracción.
5. Implementa carga idempotente.
6. Implementa transformaciones.
7. Agrega tests.
8. Agrega logs y alertas.
9. Documenta linaje.
10. Programa y monitorea.

## 11. Buenas prácticas

- Separa extracción, transformación y carga.
- Versiona todo.
- Valida antes y después.
- Registra filas y duraciones.
- Usa idempotencia.
- Maneja errores transitorios con reintentos.
- No reintentes errores de datos.
- Documenta dependencias.
- Prueba con datos incompletos.
- Monitorea.

## 12. Errores frecuentes

- Pipeline no idempotente.
- Transformar en la extracción y perder trazabilidad.
- No validar tipos.
- Ocultar errores.
- Depender de una persona para ejecutar.
- No registrar ejecuciones.
- Mezclar lógica de negocio en el código de extracción.
- Cargar datos personales sin protección.
- No documentar.
- Ignorar el costo de la nube.

## 13. Limitaciones

Un pipeline de bootcamp no es un sistema de producción. No incluye alta disponibilidad, seguridad corporativa, ni volúmenes reales. El objetivo es entender los principios y practicar un diseño defendible.

## 14. Documentación

Incluye:

- Diagrama de flujo.
- Fuentes y destinos.
- Capas.
- Esquemas.
- Reglas.
- Idempotencia.
- Tests.
- Logs.
- Programación.
- Responsables.
- Limitaciones.

## 15. Glosario

**ETL, ELT, batch, streaming, raw, staging, mart, idempotencia, orquestación, DAG, linaje, observabilidad, reintento, UPSERT, MERGE, dbt, Airflow, Prefect.**

## 16. Referencias

- dbt. <https://docs.getdbt.com/>
- Apache Airflow. <https://airflow.apache.org/docs/>
- Prefect. <https://docs.prefect.io/>
- Great Expectations. <https://docs.greatexpectations.io/>
- Kimball y Ross. *The Data Warehouse Toolkit*.
- Kleppmann, M. *Designing Data-Intensive Applications*.

**Consultado:** 2026-12-12.

---

**Siguiente:** [01-arquitectura-etl-elt.md](01-arquitectura-etl-elt.md) · **Volver:** [README](../README.md)
