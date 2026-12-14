# Módulo 17 — Cloud Analytics

## Introducción

Durante años, los datos de las empresas vivieron en servidores propios. Hoy ese centro de datos se ha desplazado, total o parcialmente, a la nube: los datos se almacenan en servicios administrados, se procesan con motores que se activan por demanda y se consumen desde Power BI, Excel o una aplicación web.

Para un analista, la nube no es un tema exclusivo de ingeniería. Aunque no aprovisione clústeres, necesita saber dónde está la tabla que usa, con qué frecuencia se actualiza, quién puede verla, cuánto cuesta consultarla y qué ocurre cuando el servicio cambia.

Este módulo ofrece un mapa práctico del ecosistema cloud. El primer archivo se centra en Microsoft Fabric y Azure; el segundo amplía la mirada a AWS, Google Cloud, Snowflake y Databricks, e introduce Spark y Delta Lake.

## Objetivos de aprendizaje

Al completar el módulo, deberías poder:

1. Explicar qué es el cloud computing y diferenciar IaaS, PaaS y SaaS.
2. Distinguir almacenamiento de objetos, archivos y bloques en analítica.
3. Identificar los componentes de Microsoft Fabric: OneLake, Lakehouse, Warehouse, Dataflows Gen2, Notebooks, modelos semánticos y Direct Lake.
4. Reconocer los equivalentes en Azure, AWS, Google Cloud, Snowflake y Databricks.
5. Leer una arquitectura cloud sencilla y ubicar datos, cómputo, seguridad y costos.
6. Separar lo que un analista debe dominar de lo que corresponde a ingeniería.
7. Detectar afirmaciones engañosas sobre licencias y precios de Fabric.

## Por qué importa en el mercado peruano

Bancos, retail, telecomunicaciones, mineras, universidades y entidades públicas están migrando almacenes locales a la nube. Eso cambia el trabajo del analista: se conecta a un lakehouse o warehouse, consulta volúmenes mayores y trabaja con permisos gestionados por identidades corporativas.

En las ofertas peruanas es frecuente ver Power BI, SQL y Excel como base, y Azure, Fabric, AWS, BigQuery, Snowflake o Databricks como deseables o indispensables. Quien entiende la diferencia entre "tener acceso a una tabla" y "entender su linaje, costo y gobierno" transmite madurez profesional.

## Conocimientos previos

Conviene manejar SQL intermedio, modelado dimensional, Power BI, nociones de ETL/ELT y lectura de CSV, Parquet y JSON. No necesitas experiencia administrando servidores ni programando infraestructura.

## Mapa de temas

| Archivo | Contenido | Nivel |
|---|---|---|
| [01-fabric-azure.md](01-fabric-azure.md) | Cloud computing, IaaS/PaaS/SaaS, almacenamiento, bases administradas, Fabric y Azure | Imprescindible en entornos Microsoft; Azure avanzado, opcional |
| [02-aws-gcp-snowflake-databricks.md](02-aws-gcp-snowflake-databricks.md) | S3, Redshift, BigQuery, GCS, Snowflake, Databricks, Spark y Delta Lake | Conceptual imprescindible; detalle de ingeniería, opcional |

## Desarrollo conceptual

### La nube como modelo de consumo

Cloud computing es el uso de cómputo, almacenamiento y red a través de internet, con un proveedor que administra la infraestructura física. El cliente paga por consumo, reserva o suscripción. La nube pública son centros de datos del proveedor, organizados en regiones y zonas de disponibilidad.

Los modelos de servicio se entienden con una analogía:

- **IaaS:** el proveedor entrega máquinas virtuales, discos y redes; tú instalas sistema operativo, base de datos y herramientas. Ejemplo: una VM en Azure o EC2 en AWS.
- **PaaS:** el proveedor administra el sistema operativo y el motor; tú te concentras en datos y aplicaciones. Ejemplo: Azure SQL Database, BigQuery, Snowflake o Fabric.
- **SaaS:** usas una aplicación completa sin administrar la plataforma. Ejemplo: Power BI Service o Microsoft 365.

Para un analista, casi todo ocurre en PaaS y SaaS; IaaS aparece con sistemas heredados o cuando se requiere control total del servidor.

### Almacenamiento: no todo es una carpeta

- **Objetos:** unidades inmutables en buckets o contenedores, ideales para grandes volúmenes y datos semiestructurados. Ejemplos: Amazon S3, Google Cloud Storage y Azure Data Lake Storage Gen2.
- **Archivos:** sistemas jerárquicos compartidos, cómodos para documentos y flujos heredados, menos escalables para analítica masiva.
- **Bloques:** discos conectados a máquinas virtuales, apropiados para bases transaccionales, no para que varios motores analíticos lean los mismos datos.

El analista debe reconocer formatos: CSV es legible pero pesado; Parquet es columnar y eficiente; Delta Lake añade transacciones sobre Parquet; JSON sirve para APIs, no para escaneos amplios.

### Bases de datos administradas

Una base administrada (Azure SQL Database, Amazon RDS, Cloud SQL, Redshift, BigQuery, Snowflake) reduce instalación, parches y respaldos, pero no elimina la responsabilidad sobre esquemas, particiones, permisos y consultas. El proveedor protege la infraestructura; la empresa protege sus datos, accesos y configuración.

### Del lago al warehouse: Fabric y sus vecinos

Un lago almacena archivos crudos y procesados; un warehouse organiza datos con esquema y optimización para SQL; un lakehouse combina ambos. Microsoft Fabric propone una plataforma unificada sobre OneLake, con experiencias para ingeniería, warehouse, ciencia de datos, tiempo real y BI.

La promesa es atractiva: una sola copia de los datos, varios motores y Power BI integrado. La letra pequeña importa: las capacidades se pagan, el almacenamiento y las operaciones tienen reglas de consumo, y no todas las funciones están en todos los SKU ni regiones. Publicar en Fabric no es gratis por tener Power BI Pro.

### Lo imprescindible frente a lo avanzado

| Tema | Analista | Ingeniería/arquitectura |
|---|---|---|
| Identidad y permisos | Solicitar acceso, entender roles, no compartir credenciales | Diseñar RBAC y políticas con Entra ID |
| Almacenamiento | Saber dónde está la tabla, formato y frescura | Diseñar zonas, particiones y ciclo de vida |
| Cómputo | Consultas eficientes y límites | Dimensionar clústeres y capacity units |
| Orquestación | Entender dependencias y horarios | Construir pipelines, reintentos y alertas |
| Costos | Evitar consultas y reportes duplicados | Presupuestos, reservas y monitoreo |
| Gobierno | Clasificar, respetar privacidad, documentar | Catálogo, linaje, políticas y auditoría |

## Herramientas y cómo practicar

Fabric tiene prueba gratuita sujeta a condiciones; las capacidades pagadas empiezan en F2. Azure, AWS y Google Cloud ofrecen créditos o capas gratuitas con límites; Snowflake y Databricks tienen pruebas o ediciones gratuitas según el plan vigente. Practica con un lakehouse pequeño, un notebook y un modelo semántico, y verifica las condiciones oficiales antes de asumir que un servicio "es gratis".

## Caso empresarial peruano (ilustrativo)

Una cadena ficticia de tiendas de conveniencia con sede en Lima y locales en Arequipa, Trujillo y Piura vende por tienda física, e-commerce y app de delivery. Su área de BI tiene dos analistas y un ingeniero. Hoy descargan CSV del ERP y los consolidan en Excel; el cierre mensual tarda cinco días y dos personas discuten por cifras distintas.

La empresa ya paga Microsoft 365 y usa Power BI Pro. El gerente comercial quiere un tablero diario de ventas por tienda, categoría y canal. El equipo evalúa Fabric para centralizar archivos en OneLake, transformar con Dataflows Gen2, consultar con Notebooks y publicar modelos con Direct Lake.

El piloto se limita a tres meses de ventas. Se definen dueños, se clasifican las tablas, se documenta el linaje y se fija un horario de actualización. El equipo descubre que Pro no habilita capacidades de Fabric: necesita una F2 o superior, con costo mensual, y que TI habilite permisos. También descubre que una consulta sin filtros sobre todo el histórico consume recursos y afecta a otros usuarios.

La lección: la decisión debe comparar costo, tiempo, gobierno y capacidad del equipo. Un piloto acotado con métricas de éxito claras es más sensato que una migración total.

## Buenas prácticas

1. Empieza por la pregunta de negocio, no por la herramienta.
2. Dibuja el flujo: fuente, zona de datos, transformación, modelo, visualización y consumidor.
3. Documenta la frescura: hora de actualización, zona horaria y ventana de disponibilidad.
4. Aplica mínimo privilegio y revisa permisos periódicamente.
5. Controla el costo: filtra por fecha, evita `SELECT *` y reutiliza modelos.
6. Separa desarrollo, pruebas y producción.
7. Versiona notebooks, SQL y definiciones de modelos en Git.
8. Verifica la región por latencia, residencia de datos y cumplimiento.
9. Lee la documentación de licencias antes de prometer una función.

## Errores frecuentes

- Creer que Power BI Pro incluye Fabric o Copilot. Fabric requiere capacidad pagada; Copilot en Power BI requiere F2+ o P1+ pagada y habilitación.
- Asumir que el almacenamiento cloud es infinito y gratuito.
- Subir datos de la empresa con una cuenta personal a un servicio de prueba.
- Conectar Power BI a una tabla transaccional sin capa analítica y generar bloqueos.
- Duplicar extracciones porque "cada área tiene su tablero".
- Compartir cadenas de conexión o claves en un notebook.
- Creer que un lakehouse es gobernado por sí solo; sin catálogo, permisos y linaje es solo un conjunto de archivos.

## Limitaciones

Este módulo no forma arquitectos cloud ni reemplaza la documentación del proveedor. Servicios, SKU, regiones, límites y precios cambian; las referencias son conceptuales, no una cotización. Las decisiones de arquitectura requieren evaluar seguridad, cumplimiento, latencia, volumen y presupuesto. La residencia y transferencia de datos personales debe revisarse con asesoría especializada.

## Documentación y referencias

- Microsoft. *¿Qué es Microsoft Fabric?* https://learn.microsoft.com/es-es/fabric/get-started/microsoft-fabric-overview (consultado 2026-12-12).
- Microsoft. *Licencias y capacidades de Fabric.* https://learn.microsoft.com/es-es/fabric/enterprise/licenses (consultado 2026-12-12).
- Microsoft. *OneLake overview.* https://learn.microsoft.com/es-es/fabric/onelake/onelake-overview (consultado 2026-12-12).
- Microsoft. *Copilot en Fabric: habilitación.* https://learn.microsoft.com/en-us/fabric/fundamentals/copilot-enable-fabric (consultado 2026-12-12).
- Microsoft. *Precios de Microsoft Fabric.* https://azure.microsoft.com/es-es/pricing/details/microsoft-fabric/ (consultado 2026-12-12).
- AWS. *Amazon S3 User Guide.* https://docs.aws.amazon.com/AmazonS3/latest/userguide/Welcome.html (consultado 2026-12-12).
- Google Cloud. *Introducción a BigQuery.* https://cloud.google.com/bigquery/docs/introduction?hl=es-419 (consultado 2026-12-12).
- Snowflake. *Documentación oficial.* https://docs.snowflake.com/en/ (consultado 2026-12-12).
- Databricks. *Documentación oficial.* https://docs.databricks.com/ (consultado 2026-12-12).

## Glosario

- **Capacidad (Fabric):** unidad de cómputo y facturación que habilita las experiencias de Fabric.
- **Direct Lake:** modo de Power BI que lee Delta/Parquet en OneLake sin importar todo.
- **Lakehouse:** almacenamiento tipo lago con capacidades de warehouse.
- **OneLake:** capa de almacenamiento unificada de Fabric.
- **SKU:** identificador comercial de una capacidad o plan (F2, F64, P1).
- **Warehouse:** almacén estructurado y optimizado para consultas analíticas.

## Siguiente paso

Continúa con [01-fabric-azure.md](01-fabric-azure.md) y luego con [02-aws-gcp-snowflake-databricks.md](02-aws-gcp-snowflake-databricks.md). Antes de crear una cuenta de prueba, revisa el módulo [18 — Gobierno y seguridad de datos](../18-gobierno-seguridad-datos/README.md): los datos de prueba también requieren cuidado.
