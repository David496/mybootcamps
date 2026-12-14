# Microsoft Fabric y Azure para analistas

> Fabric promete unificar datos y BI en una sola plataforma. La promesa es real, pero tiene letra pequeña: capacidad, licencias, regiones y gobierno. Este archivo explica lo que un analista necesita saber para trabajar en entornos Microsoft sin creer marketing.

---

## 1. Cloud computing: IaaS, PaaS y SaaS

| Modelo | Tú administras | Proveedor administra | Ejemplo |
|---|---|---|---|
| IaaS | SO, motor, datos, apps | Hardware, red, virtualización | VM en Azure, EC2 |
| PaaS | Datos, esquemas, apps | SO, motor, parches | Azure SQL, BigQuery, Fabric |
| SaaS | Configuración y uso | Todo lo demás | Power BI Service, Microsoft 365 |

Para analítica, casi todo es PaaS/SaaS. IaaS aparece en sistemas heredados o requisitos de control total.

---

## 2. Almacenamiento

### Objetos

Buckets o contenedores con archivos inmutables. Ideales para lakes.

- Azure Data Lake Storage Gen2.
- Amazon S3.
- Google Cloud Storage.
- OneLake (Fabric).

### Archivos y bloques

- Archivos: sistemas jerárquicos compartidos.
- Bloques: discos de VM, para bases transaccionales.

### Formatos

| Formato | Uso | Ventaja | Límite |
|---|---|---|---|
| CSV | Intercambio | Legible | Pesado, sin tipos |
| Parquet | Analítica | Columnar, comprimido | Binario |
| Delta Lake | Lakehouse | ACID, time travel | Requiere motor compatible |
| JSON | APIs | Flexible | Costoso para escanear |

---

## 3. Azure

### Servicios relevantes

- **Azure SQL Database:** base administrada.
- **Azure Data Lake Storage Gen2:** lake.
- **Azure Data Factory:** ingesta y orquestación.
- **Azure Synapse Analytics:** warehouse y big data.
- **Microsoft Fabric:** plataforma unificada.
- **Power BI:** consumo.
- **Entra ID:** identidad.
- **Key Vault:** secretos.

### Flujo típico

```text
ERP → Data Factory → ADLS Gen2 → Synapse/Fabric → Power BI
```

### Identidad

- Entra ID (antes Azure AD).
- Roles y grupos.
- MFA.
- Mínimo privilegio.
- Identidades administradas para servicios.

---

## 4. Microsoft Fabric

### Componentes

| Componente | Función |
|---|---|
| OneLake | Almacenamiento único |
| Lakehouse | Archivos + tablas Delta |
| Warehouse | SQL analítico |
| Dataflows Gen2 | Transformación visual |
| Notebooks | Spark/Python |
| Data Factory | Pipelines |
| Real-Time Analytics | Streaming |
| Power BI | Modelos y reportes |
| Data Activator | Alertas |

### OneLake

- Un solo lago lógico para la organización.
- Acceso vía `onelake://`.
- Los elementos de Fabric viven en workspaces.
- Shortcuts para acceder a datos externos sin copiar.

### Direct Lake

Power BI lee archivos Delta en OneLake sin importar todo el modelo. Combina frescura y rendimiento. Puede caer a DirectQuery si el modelo no es compatible.

### Licencias

- Fabric requiere **capacidad** (F2 o superior) o Premium P1+.
- Power BI Pro no habilita Fabric por sí solo.
- Las capacidades tienen costo mensual.
- Existe prueba gratuita sujeta a condiciones.
- Copilot requiere capacidad F2+ o P1+ y habilitación.

**No presentes Fabric como gratuito.** Verifica precios y condiciones en la fuente oficial.

---

## 5. Flujo de trabajo en Fabric

1. Crear workspace.
2. Asignar capacidad.
3. Crear lakehouse.
4. Cargar archivos a OneLake.
5. Transformar con notebooks o dataflows.
6. Crear tablas Delta.
7. Crear modelo semántico.
8. Publicar reporte.
9. Configurar actualización.
10. Aplicar permisos.

### Ejemplo de carga

```python
# Notebook de Fabric (PySpark)
df = spark.read.format("csv") \
    .option("header", "true") \
    .option("inferSchema", "true") \
    .load("Files/raw/ventas.csv")

df.write.format("delta").mode("overwrite").saveAsTable("ventas")
```

### SQL en warehouse

```sql
SELECT
    canal,
    SUM(venta_neta_pen) AS ventas,
    SUM(margen_bruto_pen) AS margen
FROM ventas
WHERE fecha >= DATE '2026-01-01'
GROUP BY canal
ORDER BY ventas DESC;
```

---

## 6. Seguridad en Fabric

- Roles de workspace: Admin, Member, Contributor, Viewer.
- Permisos a nivel de elemento.
- RLS en modelos semánticos.
- Sensibilidad de datos (Microsoft Purview).
- Acceso a OneLake.
- Auditoría.
- Separación dev/test/prod.

### Buenas prácticas

- Mínimo privilegio.
- No dar Admin para "que funcione".
- Usar grupos, no cuentas personales.
- Revisar accesos periódicamente.
- Clasificar datos.
- No conectar datos personales a workspaces personales.

---

## 7. Costos

### Qué genera costo

- Capacidad de Fabric (mensual).
- Almacenamiento adicional.
- Power BI Pro/PPU por usuario.
- Salida de datos.
- Servicios Azure auxiliares.

### Cómo controlar

- Dimensionar la capacidad según uso.
- Pausar capacidades de desarrollo si es posible.
- Evitar consultas que escanean todo.
- Revisar métricas de capacidad.
- Separar cargas.
- Presupuestos y alertas.

---

## 8. Comparación con Azure Synapse

| Aspecto | Fabric | Synapse |
|---|---|---|
| Enfoque | Plataforma unificada | Analytics empresarial |
| Almacenamiento | OneLake | ADLS |
| BI | Power BI integrado | Power BI separado |
| Complejidad | Menor | Mayor |
| Madurez | Más reciente | Más establecida |

Fabric no reemplaza automáticamente Synapse en todas las organizaciones. Evalúa migración, costo y soporte.

---

## 9. Qué debe dominar un analista

- Navegar workspaces y lakehouses.
- Consultar tablas Delta con SQL.
- Entender actualización y frescura.
- Crear medidas en Power BI.
- Respetar permisos.
- Documentar linaje.
- Evitar consultas costosas.
- No administrar capacidad sin apoyo de TI.

---

## 10. Práctica

1. Crea una cuenta de prueba de Fabric (si está disponible en tu país).
2. Crea un workspace y un lakehouse.
3. Sube `ventas.csv`.
4. Crea una tabla Delta.
5. Consulta con SQL.
6. Crea un modelo semántico simple.
7. Publica un reporte.
8. Documenta límites encontrados y costos.

Si no puedes acceder, documenta el flujo y practica los conceptos en PostgreSQL.

---

## 11. Errores frecuentes

- Creer que Fabric es gratis.
- Ignorar la capacidad.
- Dar permisos excesivos.
- Subir datos personales a un workspace de prueba.
- No documentar el linaje.
- Duplicar datos en varios lakehouses.
- Consultar sin filtros.
- No revisar costos.
- Confundir OneLake con una carpeta local.
- Asumir que Direct Lake siempre es más rápido.

---

## 12. Referencias

- Microsoft Learn. *¿Qué es Microsoft Fabric?* <https://learn.microsoft.com/es-es/fabric/get-started/microsoft-fabric-overview>
- Microsoft Learn. *Licencias de Fabric*. <https://learn.microsoft.com/es-es/fabric/enterprise/licenses>
- Microsoft Learn. *OneLake*. <https://learn.microsoft.com/es-es/fabric/onelake/onelake-overview>
- Microsoft Learn. *Direct Lake*. <https://learn.microsoft.com/en-us/fabric/get-started/direct-lake-overview>
- Microsoft. *Precios de Fabric*. <https://azure.microsoft.com/es-es/pricing/details/microsoft-fabric/>
- Microsoft Learn. *Copilot en Fabric*. <https://learn.microsoft.com/en-us/fabric/fundamentals/copilot-enable-fabric>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [02-aws-gcp-snowflake-databricks.md](02-aws-gcp-snowflake-databricks.md)
