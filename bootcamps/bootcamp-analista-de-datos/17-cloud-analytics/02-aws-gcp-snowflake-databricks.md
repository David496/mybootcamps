# AWS, GCP, Snowflake y Databricks

> La nube no es un proveedor: es un conjunto de servicios. Este archivo compara las plataformas que más aparecen en ofertas y explica qué necesita saber un analista, sin convertirse en arquitecto cloud.

---

## 1. Mapa de servicios

| Necesidad | AWS | GCP | Azure | Snowflake | Databricks |
|---|---|---|---|---|---|
| Almacenamiento | S3 | Cloud Storage | ADLS | Stages internos | DBFS / Volumes |
| Warehouse | Redshift | BigQuery | Synapse / Fabric | Snowflake | SQL Warehouse |
| Lakehouse | Lake Formation + Athena | BigLake | Fabric Lakehouse | Iceberg tables | Delta Lake |
| ETL | Glue | Dataflow / Dataproc | Data Factory | Snowpipe / Tasks | Workflows |
| Catálogo | Glue Catalog | Data Catalog | Purview | Horizon | Unity Catalog |
| BI | QuickSight | Looker | Power BI | Integraciones | Dashboards |
| ML | SageMaker | Vertex AI | Azure ML | Snowpark ML | MLflow |

No necesitas todos. Elige un camino y profundiza.

---

## 2. AWS

### Servicios clave

- **S3:** almacenamiento de objetos. Base del lake.
- **Glue:** catálogo y ETL.
- **Athena:** SQL sobre S3.
- **Redshift:** warehouse columnar.
- **QuickSight:** BI.
- **Lambda:** funciones serverless.
- **IAM:** identidades y permisos.

### Flujo típico

```text
Fuente → S3 (raw) → Glue/Spark → S3 (curated) → Athena/Redshift → QuickSight
```

### Costos

- S3: almacenamiento y solicitudes.
- Athena: por TB escaneado.
- Redshift: por clúster o serverless.
- Transferencia de datos.

### Buenas prácticas

- Particionar S3 por fecha.
- Formato Parquet/ORC.
- Comprimir.
- Evitar `SELECT *`.
- IAM de mínimo privilegio.
- Etiquetar recursos.
- Presupuestos y alertas.

---

## 3. GCP

### Servicios clave

- **Cloud Storage:** objetos.
- **BigQuery:** warehouse serverless.
- **Dataflow:** streaming/batch.
- **Dataproc:** Spark gestionado.
- **Looker Studio / Looker:** BI.
- **Vertex AI:** ML.
- **IAM.**

### BigQuery

- Separa almacenamiento y cómputo.
- SQL estándar.
- Particiones y clustering.
- Precios por consulta o por slot.
- Integración con Looker Studio.

```sql
CREATE TABLE `proyecto.dataset.ventas`
PARTITION BY fecha
CLUSTER BY canal AS
SELECT * FROM `proyecto.staging.ventas`;
```

### Costos

- Almacenamiento activo y a largo plazo.
- Consultas por bytes escaneados (on-demand).
- Slots reservados.
- Streaming.

**Cuidado:** una consulta sin filtro de partición puede costar mucho.

---

## 4. Snowflake

### Conceptos

- **Cuenta:** organización.
- **Base de datos → esquema → tabla.**
- **Virtual warehouse:** cómputo.
- **Stage:** almacenamiento de archivos.
- **Snowpipe:** carga continua.
- **Time travel:** consulta versiones anteriores.
- **Clonación de cero copia.**

### Arquitectura

Separación de almacenamiento y cómputo. Varios warehouses pueden consultar los mismos datos sin competir.

```sql
CREATE WAREHOUSE wh_analistas
  WAREHOUSE_SIZE = 'XSMALL'
  AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE;

CREATE DATABASE analytics;
CREATE SCHEMA analytics.marts;
```

### Costos

- Créditos por warehouse encendido.
- Almacenamiento.
- Servicios cloud subyacentes.

**Buenas prácticas:**

- Auto-suspend agresivo.
- Tamaño adecuado.
- Evitar `SELECT *`.
- Monitorear créditos.
- Separar cargas y consultas.

---

## 5. Databricks

### Conceptos

- **Workspace.**
- **Cluster:** cómputo.
- **Notebook:** código.
- **Delta Lake:** tablas transaccionales.
- **Unity Catalog:** gobierno.
- **SQL Warehouse:** consultas SQL.
- **Jobs:** orquestación.
- **MLflow:** experimentos.

### Delta Lake

```sql
CREATE TABLE ventas (
  venta_id STRING,
  linea INT,
  fecha DATE,
  venta_neta_pen DECIMAL(14,2)
)
USING DELTA
PARTITIONED BY (fecha);

MERGE INTO ventas AS t
USING staging_ventas AS s
ON t.venta_id = s.venta_id AND t.linea = s.linea
WHEN MATCHED THEN UPDATE SET *
WHEN NOT MATCHED THEN INSERT *;
```

### Medallion

```text
Bronze → Silver → Gold
```

### Costos

- DBUs por tipo de cluster.
- Almacenamiento cloud.
- SQL warehouses.

**Buenas prácticas:**

- Apagar clusters.
- Autoscaling.
- Unity Catalog para permisos.
- Delta para transacciones.
- Optimizar archivos (compactación).

---

## 6. Comparación para un analista

| Pregunta | AWS | GCP | Snowflake | Databricks |
|---|---|---|---|---|
| ¿Dónde practico SQL? | Athena/Redshift | BigQuery | Snowflake trial | SQL Warehouse |
| ¿Curva de entrada? | Media | Baja | Baja-media | Media |
| ¿Costos impredecibles? | Sí, si no se monitorea | Sí, por bytes | Sí, por créditos | Sí, por DBUs |
| ¿Gobierno? | IAM + Lake Formation | IAM + Dataplex | RBAC + Horizon | Unity Catalog |
| ¿Fuerte en? | Ecosistema amplio | Serverless, simplicidad | SQL, separación | Spark, lakehouse |

---

## 7. Qué estudiar primero

Para un analista junior:

1. Un warehouse: BigQuery o Snowflake.
2. SQL en la nube y particiones.
3. Almacenamiento de objetos (S3/GCS).
4. Un orquestador (Airflow/Prefect o dbt Cloud).
5. Gobierno básico: IAM, roles, catálogo.
6. Costos.

No necesitas certificarte en todo. Un proyecto con BigQuery o Snowflake bien documentado demuestra más que diez cursos.

---

## 8. Práctica gratuita

| Plataforma | Opción |
|---|---|
| BigQuery | Nivel gratuito con límites; verificar condiciones |
| Snowflake | Prueba de 30 días con créditos; verificar |
| Databricks | Community Edition con límites; verificar |
| AWS | Nivel gratuito limitado; verificar |
| GCP | Créditos iniciales; verificar |

**Aclaración:** las condiciones cambian. Verifica límites, vencimiento y costos en la fuente oficial antes de practicar. No dejes recursos encendidos.

---

## 9. Seguridad

- IAM de mínimo privilegio.
- Roles separados por función.
- MFA.
- Cifrado en reposo y tránsito.
- Claves rotadas.
- Auditoría.
- Sin credenciales en notebooks.
- Datos personales enmascarados.
- Retención definida.

---

## 10. Costos: errores comunes

- Dejar un warehouse encendido.
- Consultar tablas completas sin filtro.
- Duplicar datos.
- Usar instancias grandes para pruebas.
- No borrar archivos temporales.
- No configurar alertas.
- Ignorar la transferencia de datos.
- Mantener clusters de desarrollo.

---

## 11. Caso: elegir plataforma

Comercial Andina quiere migrar su DW de PostgreSQL a la nube. Requisitos:

- 50 GB de datos.
- 20 usuarios.
- Reportes diarios.
- Presupuesto limitado.
- Equipo sin experiencia cloud.

### Opciones

| Opción | Ventaja | Riesgo |
|---|---|---|
| BigQuery + Looker Studio | Bajo mantenimiento, prueba | Costos por consulta |
| Snowflake + Power BI | SQL potente, separación | Créditos |
| Fabric | Integración Microsoft | Licencias |
| Mantener PostgreSQL | Costo conocido | Escalabilidad |

La decisión requiere prueba con datos reales y estimación de costos. No se elige por popularidad.

---

## 12. Ejercicio

1. Compara BigQuery y Snowflake para el caso.
2. Estima costos con 50 GB y 20 usuarios.
3. Diseña una arquitectura de capas.
4. Define roles y permisos.
5. Escribe una consulta particionada.
6. Documenta tres riesgos.
7. Propón un plan de migración por fases.

---

## 13. Referencias

- AWS. *Analytics*. <https://aws.amazon.com/big-data/datalakes-and-analytics/>
- Google Cloud. *BigQuery*. <https://cloud.google.com/bigquery/docs>
- Snowflake. *Documentation*. <https://docs.snowflake.com/>
- Databricks. *Documentation*. <https://docs.databricks.com/>
- Microsoft Learn. *Fabric*. <https://learn.microsoft.com/en-us/fabric/>
- Delta Lake. <https://docs.delta.io/>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [01-fabric-azure.md](01-fabric-azure.md) · **Siguiente módulo:** [18-gobierno-seguridad-datos](../18-gobierno-seguridad-datos/README.md)
