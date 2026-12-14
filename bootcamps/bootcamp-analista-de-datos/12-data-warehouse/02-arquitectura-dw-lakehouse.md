# Arquitectura de data warehouse y lakehouse

> Elegir arquitectura es decidir dónde viven los datos, quién los transforma y cuánto cuesta responder una pregunta. No hay una arquitectura universal: hay trade-offs.

---

## 1. Data warehouse

### Definición

Repositorio central, estructurado y orientado a análisis, que integra datos de múltiples fuentes, conserva historia y sirve a toda la organización.

### Características

- Esquema definido antes de cargar (schema-on-write).
- Datos limpios y modelados.
- Consultas SQL rápidas.
- Gobierno y seguridad centralizados.
- Costo de almacenamiento mayor que un lake, pero predecible.

### Componentes

```mermaid
flowchart LR
    A[ERP] --> D[Staging]
    B[CRM] --> D
    C[API] --> D
    D --> E[Warehouse]
    E --> F[Data marts]
    F --> G[BI]
```

---

## 2. Data mart

Un subconjunto del warehouse para un área o caso de uso.

| Tipo | Descripción | Ventaja | Riesgo |
|---|---|---|---|
| Dependiente | Se alimenta del DW | Consistencia | Depende del DW |
| Independiente | Fuente propia | Rapidez | Duplica definiciones |

En organizaciones pequeñas, un conjunto de marts bien gobernados puede ser suficiente. El riesgo es que cada área calcule "ventas" a su manera.

---

## 3. Data lake

### Definición

Almacenamiento de archivos en formato abierto (Parquet, ORC, JSON, CSV) sin esquema obligatorio al escribir.

### Ventajas

- Barato.
- Flexible.
- Acepta datos estructurados y no estructurados.
- Útil para ciencia de datos y datos crudos.

### Riesgos

- "Data swamp": datos sin catálogo ni calidad.
- Esquema en lectura: errores tardíos.
- Sin transacciones, las escrituras parciales dejan datos inconsistentes.
- Gobierno más difícil.

---

## 4. Lakehouse

Combina lo mejor de lake y warehouse:

- Almacenamiento barato en object storage.
- Formato abierto (Delta Lake, Apache Iceberg, Apache Hudi).
- Transacciones ACID.
- Esquema y evolución controlada.
- SQL analítico.
- Time travel y auditoría.

### Delta Lake

- Archivos Parquet + log de transacciones (`_delta_log`).
- ACID.
- Time travel.
- MERGE.
- Compactación.

### Medallion

| Capa | Contenido | Calidad |
|---|---|---|
| Bronze | Crudo, tal como llega | Baja, inmutable |
| Silver | Limpio, tipado, deduplicado | Media |
| Gold | Marts y agregados de negocio | Alta |

La nomenclatura varía; lo importante es separar responsabilidades.

---

## 5. Comparación

| Criterio | DW | Lake | Lakehouse |
|---|---|---|---|
| Datos | Estructurados | Cualquiera | Cualquiera |
| Esquema | On write | On read | Híbrido |
| Transacciones | Sí | No (clásico) | Sí |
| Costo | Medio/alto | Bajo | Bajo/medio |
| SQL | Excelente | Limitado | Bueno |
| Gobierno | Centralizado | Difícil | Mejor con catálogo |
| Casos | BI | Ciencia de datos, crudo | Ambos |

---

## 6. Arquitecturas cloud

### Azure

- Azure SQL / Synapse.
- Data Lake Storage Gen2.
- Microsoft Fabric (OneLake, Lakehouse, Warehouse).
- Data Factory para ingesta.
- Power BI para consumo.

### AWS

- S3 como lake.
- Glue para catálogo y ETL.
- Redshift para warehouse.
- Athena para consultas sobre S3.
- QuickSight para BI.

### GCP

- Cloud Storage.
- BigQuery como warehouse.
- Dataflow/Dataproc para procesamiento.
- Looker para BI.

### Snowflake

- Separación de cómputo y almacenamiento.
- Virtual warehouses.
- Time travel.
- Marketplace de datos.

### Databricks

- Lakehouse sobre Delta Lake.
- Spark.
- Unity Catalog.
- SQL warehouses.
- MLflow.

No necesitas dominar todas. Entiende los conceptos y elige una para practicar.

---

## 7. Separación de cómputo y almacenamiento

Modelo moderno:

- Los datos viven en object storage.
- El cómputo se escala por separado.
- Varios motores consultan los mismos datos.
- Pagas por almacenamiento y por uso de cómputo.

### Ventajas

- Escalabilidad.
- Costos más flexibles.
- Concurrencia.

### Riesgos

- Costos impredecibles si no se monitorea.
- Complejidad de gobierno.
- Duplicación de motores.

---

## 8. Ingesta

| Patrón | Descripción | Uso |
|---|---|---|
| Batch | Carga periódica | Reportes |
| CDC | Captura de cambios | Réplica casi real |
| Streaming | Eventos | Alertas, tiempo real |
| API | Consulta periódica | SaaS, servicios |

### CDC

Captura inserciones, actualizaciones y eliminaciones del origen. Herramientas: Debezium, Fivetran, Airbyte, conectores nativos.

**Cuidado:** CDC no corrige la calidad del origen; solo la propaga más rápido.

---

## 9. Gobierno en el lakehouse

- Catálogo de datos.
- Linaje.
- Control de acceso por tabla/columna/fila.
- Calidad y tests.
- Versionado.
- Auditoría.
- Ciclo de vida y retención.

Sin gobierno, el lakehouse se convierte en un lago con nombres bonitos.

---

## 10. Costos

- Almacenamiento: relativamente barato, pero crece.
- Cómputo: principal costo.
- Transferencia de datos: puede sorprender.
- Consultas mal optimizadas: costo directo.
- Entornos de desarrollo encendidos: desperdicio.
- Duplicación de tablas: almacenamiento y confusión.

### Buenas prácticas

- Presupuestos y alertas.
- Etiquetado de recursos.
- Apagar lo que no se usa.
- Particionar y podar.
- Revisar consultas costosas.
- Medir costo por reporte o por equipo.

---

## 11. Ejemplo: arquitectura para Comercial Andina

```text
CSV/ERP ─┐
CRM ─────┼→ Staging (PostgreSQL) → Marts → Power BI
API ─────┘
```

Para una versión cloud:

```text
ERP/CRM/API → S3/ADLS/GCS (bronze)
            → Delta/Parquet (silver)
            → Tablas gold
            → Power BI / Looker / Metabase
```

### Decisiones

- Batch mensual: suficiente.
- Warehouse: PostgreSQL para práctica; Snowflake/BigQuery en producción.
- Orquestación: script + cron al inicio; Airflow/Prefect al crecer.
- Gobierno: catálogo y permisos desde el inicio.

---

## 12. Errores frecuentes

- Elegir tecnología antes de entender el caso.
- Ignorar el gobierno.
- Duplicar datos sin necesidad.
- No monitorear costos.
- Confundir lake con warehouse.
- Cargar datos personales sin protección.
- No documentar linaje.
- Usar streaming para reportes mensuales.
- No planificar el crecimiento.
- Suponer que la nube es gratuita.

---

## 13. Ejercicio

1. Compara DW, lake y lakehouse para un retailer mediano.
2. Diseña una arquitectura para las cinco fuentes del bootcamp.
3. Define capas y responsabilidades.
4. Elige un proveedor cloud y justifica.
5. Identifica tres riesgos de costo.
6. Diseña controles de acceso.
7. Documenta el linaje de un KPI.

---

## 14. Referencias

- Databricks. *Lakehouse*. <https://www.databricks.com/glossary/data-lakehouse>
- Delta Lake. <https://docs.delta.io/>
- Snowflake. *Architecture*. <https://docs.snowflake.com/en/user-guide/intro-key-concepts>
- Microsoft Learn. *Fabric lakehouse*. <https://learn.microsoft.com/en-us/fabric/data-engineering/lakehouse-overview>
- AWS. *Analytics*. <https://aws.amazon.com/big-data/datalakes-and-analytics/>
- Google Cloud. *BigQuery*. <https://cloud.google.com/bigquery/docs>
- Kleppmann, M. *Designing Data-Intensive Applications*.

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [01-modelado-dimensional.md](01-modelado-dimensional.md) · **Siguiente:** [03-optimizacion-marts.md](03-optimizacion-marts.md)
