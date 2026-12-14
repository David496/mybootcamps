# Orquestación y herramientas de pipeline

> Un pipeline sin orquestación depende de que alguien se acuerde de ejecutarlo. La orquestación convierte una secuencia de comandos en un proceso observable, programado y recuperable.

---

## 1. Qué resuelve un orquestador

- **Programación:** ejecutar a una hora o ante un evento.
- **Dependencias:** esperar a que la carga termine antes de transformar.
- **Reintentos:** volver a intentar fallos transitorios.
- **Paralelismo:** ejecutar tareas independientes a la vez.
- **Historial:** saber qué corrió, cuándo y con qué resultado.
- **Alertas:** avisar al responsable.
- **Reprocesamiento:** volver a ejecutar un periodo sin duplicar.

Sin orquestador, un `cron` y un script pueden bastar para un proceso mensual simple. Con varias fuentes, dependencias y SLAs, conviene una herramienta.

---

## 2. Comparación de herramientas

| Herramienta | Enfoque | Curva de aprendizaje | Cuándo usarla |
|---|---|---|---|
| cron / Task Scheduler | Programación simple | Baja | Un script, una frecuencia |
| GitHub Actions | CI/CD y jobs programados | Media | Repositorios, tareas livianas |
| Apache Airflow | DAGs en Python | Alta | Pipelines complejos, equipos grandes |
| Prefect | Flujos en Python | Media | Equipos pequeños, código Python |
| Dagster | Assets y linaje | Media-alta | Data platform con foco en activos |
| dbt | Transformación SQL y tests | Media | ELT dentro del warehouse |
| dbt Cloud / Airflow + dbt | Orquestación de dbt | Media | Producción |

No elijas la herramienta más compleja para impresionar. Elige la que tu equipo puede mantener.

---

## 3. Airflow: conceptos

- **DAG:** grafo acíclico dirigido; define tareas y dependencias.
- **Task:** unidad de trabajo.
- **Operator:** plantilla de tarea (`PythonOperator`, `SQLOperator`, etc.).
- **Scheduler:** decide qué ejecutar.
- **Executor:** ejecuta.
- **XCom:** intercambio pequeño de metadatos entre tareas.

```python
from datetime import datetime
from airflow import DAG
from airflow.operators.python import PythonOperator

def extraer():
    ...

def transformar():
    ...

with DAG(
    dag_id="pipeline_ventas",
    start_date=datetime(2026, 1, 1),
    schedule="0 6 1 * *",
    catchup=False,
    default_args={"retries": 2},
) as dag:
    t1 = PythonOperator(task_id="extraer", python_callable=extraer)
    t2 = PythonOperator(task_id="transformar", python_callable=transformar)
    t1 >> t2
```

### Buenas prácticas

- Tareas idempotentes.
- No pasar DataFrames por XCom.
- Parametrizar fechas de ejecución.
- Usar `catchup=False` salvo que necesites backfill.
- Separar lógica de negocio del DAG.
- Probar tareas localmente.

---

## 4. Prefect: flujos en Python

```python
from prefect import flow, task

@task(retries=2, retry_delay_seconds=30)
def extraer():
    ...

@task
def transformar():
    ...

@flow(name="ventas-mensual")
def pipeline():
    extraer()
    transformar()

if __name__ == "__main__":
    pipeline()
```

Prefect permite decorar funciones existentes con menos infraestructura que Airflow. Es útil para equipos que ya trabajan en Python.

---

## 5. dbt: transformación versionada

dbt organiza modelos SQL con dependencias mediante `ref()`.

```sql
-- models/marts/fct_ventas.sql
{{ config(materialized='table') }}

SELECT
    venta_id,
    linea,
    fecha,
    cliente_id,
    producto_id,
    canal,
    cantidad,
    venta_neta_pen,
    margen_bruto_pen
FROM {{ ref('stg_ventas') }}
```

```yaml
# models/marts/schema.yml
version: 2

models:
  - name: fct_ventas
    columns:
      - name: venta_id
        tests:
          - not_null
      - name: margen_bruto_pen
        tests:
          - not_null
```

### Ventajas

- Linaje automático.
- Tests declarativos.
- Documentación.
- Versionado en Git.
- Materializaciones (view, table, incremental).

### Límites

- Requiere SQL y disciplina.
- No reemplaza la orquestación.
- Los modelos mal diseñados siguen siendo malos.

---

## 6. Programación y dependencias

### Frecuencia

| Proceso | Frecuencia típica |
|---|---|
| Carga de ventas | Diaria o mensual |
| Cierre financiero | Mensual |
| Campañas | Según campaña |
| Inventario | Diaria |
| Reporte gerencial | Mensual/semanal |

### Dependencias externas

- Llegada del archivo.
- Disponibilidad de la API.
- Cierre del sistema origen.
- Ventana de mantenimiento del warehouse.

Documenta la hora de corte y qué pasa si el insumo llega tarde.

---

## 7. Secretos y configuración

- Variables de entorno.
- Secret manager (AWS Secrets Manager, Azure Key Vault, GCP Secret Manager).
- Conexiones gestionadas por el orquestador.
- Nunca credenciales en el repositorio.
- Rotación periódica.
- Permisos mínimos.

```python
import os

DB_HOST = os.environ["DB_HOST"]
DB_USER = os.environ["DB_USER"]
DB_PASSWORD = os.environ["DB_PASSWORD"]
```

Si falta una variable, falla al inicio con un mensaje claro.

---

## 8. Monitoreo y alertas

### Qué monitorear

- Estado de la ejecución.
- Duración vs histórico.
- Filas procesadas.
- Tests fallidos.
- Frescura del dato.
- Costo (en nube).

### Canales de alerta

- Correo.
- Slack/Teams.
- Ticket.
- PagerDuty para criticidad alta.

### Diseño de alertas

- Una alerta, una acción.
- Incluye enlace al log y al runbook.
- Evita alertas duplicadas.
- Define severidad.
- Revisa falsos positivos.

---

## 9. Runbook

```text
Proceso: pipeline_ventas_mensual
Responsable: equipo de datos
Frecuencia: día 1 de cada mes, 06:00 America/Lima

Si falla:
1. Abrir la ejecución en el orquestador.
2. Revisar la tarea fallida y el log.
3. Si es timeout de red, reintentar.
4. Si es archivo faltante, contactar al área comercial.
5. Si es test de calidad, no publicar y escalar.
6. Reprocesar el periodo.
7. Confirmar totales contra finanzas.
8. Registrar el incidente.
```

---

## 10. Costos y eficiencia

- Ejecuta solo lo necesario.
- Evita reprocesar todo por un cambio pequeño.
- Usa particiones.
- Apaga entornos de desarrollo.
- Revisa el costo por ejecución.
- No mantengas clústeres encendidos sin uso.
- Monitorea consultas costosas.

---

## 11. Ejercicio

1. Elige una herramienta para un pipeline mensual de tres fuentes y justifica.
2. Dibuja el DAG con dependencias.
3. Escribe el seudocódigo de cada tarea.
4. Define reintentos y alertas.
5. Escribe un runbook de 10 líneas.
6. Identifica tres secretos y cómo los gestionarías.
7. Explica qué harías si el archivo llega dos días tarde.

---

## 12. Referencias

- Apache Airflow. <https://airflow.apache.org/docs/>
- Prefect. <https://docs.prefect.io/>
- dbt. <https://docs.getdbt.com/>
- Dagster. <https://docs.dagster.io/>
- GitHub Actions. <https://docs.github.com/en/actions>
- Kleppmann, M. *Designing Data-Intensive Applications*.

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [02-pipelines-validacion.md](02-pipelines-validacion.md) · **Siguiente módulo:** [12-data-warehouse](../12-data-warehouse/README.md)
