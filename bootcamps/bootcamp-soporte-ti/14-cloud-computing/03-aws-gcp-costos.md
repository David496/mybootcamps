# 03 — AWS, GCP y gestión de costos

## Introducción

Azure no es la única opción. Andes Soluciones S.A.C. puede encontrar mejores condiciones en AWS o Google Cloud para cargas específicas, o puede necesitar integrarse con un cliente que ya opera en otra nube. Esta lección presenta la infraestructura global y los servicios equivalentes de AWS y GCP, muestra comandos reales de sus CLI y desarrolla el criterio para estimar, monitorear y reducir costos.

## Objetivos de la lección

Al terminar, el estudiante podrá:

1. Describir la infraestructura global de AWS y GCP.
2. Identificar los servicios equivalentes entre Azure, AWS y GCP.
3. Ejecutar comandos de inventario en AWS CLI y `gcloud`.
4. Explicar los modelos de precio de cómputo y almacenamiento.
5. Estimar el costo mensual de una carga pequeña con supuestos explícitos.
6. Configurar etiquetas, presupuestos y alertas.
7. Detectar y corregir las causas más comunes de sobrecosto.
8. Comparar proveedores sin sesgo y documentar la decisión.

## 1. Infraestructura global de AWS

AWS organiza su infraestructura en:

- **Regiones:** áreas geográficas aisladas (por ejemplo, `us-east-1`, `sa-east-1`).
- **Zonas de disponibilidad (AZ):** uno o más centros de datos separados dentro de una región, con energía y red independientes.
- **Puntos de presencia (edge):** ubicaciones para CloudFront y servicios de borde.
- **Local Zones y Outposts:** extensiones cercanas o infraestructura en las instalaciones del cliente.

Los nombres de región y zona se usan en las APIs: `us-east-1a`, `us-east-1b`. Una instancia se crea en una zona concreta; un servicio regional puede distribuirse automáticamente.

Servicios base:

| Necesidad | Servicio AWS |
|---|---|
| Máquinas virtuales | Amazon EC2 |
| Almacenamiento de objetos | Amazon S3 |
| Almacenamiento en bloque | Amazon EBS |
| Almacenamiento de archivos | Amazon EFS |
| Red virtual | Amazon VPC |
| Identidad y permisos | AWS IAM / IAM Identity Center |
| Base relacional administrada | Amazon RDS |
| Monitoreo | Amazon CloudWatch |
| Serverless | AWS Lambda |
| Contenedores | Amazon ECS / EKS |

## 2. AWS CLI: instalación y primeros comandos

Instalar AWS CLI v2 desde el instalador oficial y verificar:

```bash
aws --version
aws configure
# AWS Access Key ID, Secret Access Key, región y formato de salida
```

Para laboratorios se recomienda **AWS CloudShell** o un usuario IAM con permisos mínimos y MFA, no la cuenta root. Verificar la identidad:

```bash
aws sts get-caller-identity
```

Salida esperada: `UserId`, `Account` y `Arn` del usuario o rol. Si el ARN es de root, detenerse y corregir.

### Listar regiones e instancias

```bash
# Regiones disponibles
aws ec2 describe-regions \
  --query "Regions[].RegionName" \
  --output table

# Instancias en ejecución
aws ec2 describe-instances \
  --filters "Name=instance-state-name,Values=running" \
  --query "Reservations[].Instances[].{ID:InstanceId,Tipo:InstanceType,Zona:Placement.AvailabilityZone,IP:PublicIpAddress}" \
  --output table

# Todas las instancias, incluidas las detenidas
aws ec2 describe-instances \
  --query "Reservations[].Instances[].{ID:InstanceId,Estado:State.Name,Tipo:InstanceType}" \
  --output table
```

La salida de `describe-instances` es anidada: `Reservations` contiene `Instances`. La sintaxis `--query` con JMESPath permite extraer solo los campos necesarios. Sin `--query`, el JSON puede ser enorme y difícil de leer.

### Crear y usar un bucket S3

```bash
# Crear bucket (nombre único global, minúsculas)
aws s3 mb s3://andes-lab-soporte-2026

# Bloquear acceso público
aws s3api put-public-access-block \
  --bucket andes-lab-soporte-2026 \
  --public-access-block-configuration \
  "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"

# Subir y listar
echo "Prueba Andes $(date -Iseconds)" > prueba.txt
aws s3 cp prueba.txt s3://andes-lab-soporte-2026/
aws s3 ls s3://andes-lab-soporte-2026/

# Descargar y comparar
aws s3 cp s3://andes-lab-soporte-2026/prueba.txt ./prueba-descargada.txt
diff prueba.txt prueba-descargada.txt

# Limpiar
aws s3 rm s3://andes-lab-soporte-2026/prueba.txt
aws s3 rb s3://andes-lab-soporte-2026
```

`aws s3 ls` sin argumentos lista los buckets de la cuenta. `aws s3 ls s3://bucket/` lista objetos. El bloqueo de acceso público es obligatorio por defecto en cuentas nuevas y debe mantenerse salvo para sitios estáticos deliberadamente públicos.

## 3. Infraestructura global de Google Cloud

GCP organiza los recursos en:

- **Proyecto:** unidad base de facturación, cuotas y permisos.
- **Región:** área geográfica (`us-central1`, `southamerica-east1`).
- **Zona:** dominio de fallo dentro de la región (`us-central1-a`).
- **Recursos globales:** algunos servicios, como ciertas redes y buckets, no están atados a una zona.

| Necesidad | Servicio GCP |
|---|---|
| Máquinas virtuales | Compute Engine |
| Almacenamiento de objetos | Cloud Storage |
| Almacenamiento en bloque | Persistent Disk |
| Almacenamiento de archivos | Filestore |
| Red virtual | VPC |
| Identidad y permisos | Cloud IAM / Cloud Identity |
| Base relacional administrada | Cloud SQL |
| Monitoreo | Cloud Monitoring |
| Serverless | Cloud Functions / Cloud Run |
| Contenedores | Google Kubernetes Engine |

### `gcloud`: instalación y comandos

```bash
gcloud version
gcloud auth login
gcloud config set project andes-lab-2026
gcloud config list
```

```bash
# Regiones y zonas
gcloud compute regions list
gcloud compute zones list

# Instancias
gcloud compute instances list

# Crear una VM pequeña
gcloud compute instances create vm-lab01 \
  --zone=us-central1-a \
  --machine-type=e2-micro \
  --image-family=ubuntu-2204-lts \
  --image-project=ubuntu-os-cloud \
  --boot-disk-size=10GB

# Detener y eliminar
gcloud compute instances stop vm-lab01 --zone=us-central1-a
gcloud compute instances delete vm-lab01 --zone=us-central1-a --quiet
```

```bash
# Cloud Storage
gcloud storage buckets create gs://andes-lab-soporte-2026 \
  --location=us-central1 \
  --uniform-bucket-level-access

echo "Prueba Andes" > prueba.txt
gcloud storage cp prueba.txt gs://andes-lab-soporte-2026/
gcloud storage ls gs://andes-lab-soporte-2026/

gcloud storage rm gs://andes-lab-soporte-2026/prueba.txt
gcloud storage buckets delete gs://andes-lab-soporte-2026
```

`e2-micro` es un tamaño pequeño y elegible para capas gratuitas en determinadas regiones; verificar las condiciones vigentes antes de asumir costo cero. La capa gratuita cambia y tiene límites por mes.

## 4. Equivalencias entre proveedores

| Capacidad | Azure | AWS | Google Cloud |
|---|---|---|---|
| VM | Virtual Machines | EC2 | Compute Engine |
| Objeto | Blob Storage | S3 | Cloud Storage |
| Bloque | Managed Disks | EBS | Persistent Disk |
| Archivos | Azure Files | EFS | Filestore |
| Red | VNet | VPC | VPC |
| Firewall | NSG / Azure Firewall | Security Groups / NACL | Firewall rules |
| Identidad | Entra ID | IAM / IAM Identity Center | Cloud IAM |
| Kubernetes | AKS | EKS | GKE |
| Serverless | Functions | Lambda | Cloud Functions / Cloud Run |
| SQL administrado | Azure SQL | RDS | Cloud SQL |
| NoSQL | Cosmos DB | DynamoDB | Firestore / Bigtable |
| Monitoreo | Azure Monitor | CloudWatch | Cloud Monitoring |
| CLI | `az` | `aws` | `gcloud` |
| Infraestructura como código | Bicep / ARM | CloudFormation | Deployment Manager / Terraform |

Las equivalencias son funcionales, no idénticas. Cambian los límites, los SLA, los modelos de precio, la red y la integración con identidad. Una migración requiere rediseñar, no solo traducir nombres.

## 5. Modelos de precio

### Cómputo

| Modelo | Azure | AWS | GCP | Característica |
|---|---|---|---|---|
| Bajo demanda | Pay-as-you-go | On-Demand | On-Demand | Máxima flexibilidad, mayor precio |
| Compromiso | Reserved Instances / Savings Plans | Reserved Instances / Savings Plans | Committed Use Discounts | 1–3 años, descuento |
| Capacidad sobrante | Spot VMs | Spot Instances | Spot VMs | Descuento alto, interrupción |
| Gratuito | Free account | Free Tier | Free Tier | Límites y vigencia |

### Almacenamiento y red

- **Costo por GB/mes** según clase: frecuente, infrecuente, archivo.
- **Operaciones:** las API de almacenamiento de objetos pueden cobrar por lectura/escritura.
- **Egress:** la salida de datos hacia Internet o hacia otra región suele cobrarse; la entrada normalmente es gratuita.
- **Discos:** se cobran aunque la VM esté apagada.
- **IPs públicas:** pueden tener cargo por hora.
- **Snapshots:** se cobran por GB almacenado.
- **Logs:** la retención prolongada y la ingesta pueden ser costosas.

## 6. Estimar un costo con supuestos

No se debe inventar un precio “actual”. Se usan los precios de lista vigentes de la calculadora oficial y se documenta la fecha. El método:

```text
Costo mensual = (horas de VM × precio hora)
              + (GB de disco × precio GB-mes)
              + (GB de almacenamiento de objetos × precio GB-mes)
              + (GB de egreso × precio GB)
              + licencias
              + soporte
              + backup
              + margen de imprevistos (10–20 %)
```

**Ejemplo con variables:** 730 horas al mes, VM de 2 vCPU/4 GB, 100 GB de disco, 500 GB de objetos en capa estándar y 200 GB de egreso. Si los precios de lista consultados son `Pv`, `Pd`, `Po` y `Pe`:

```text
Costo = 730 × Pv + 100 × Pd + 500 × Po + 200 × Pe + extras
```

Para un laboratorio de pocas horas, el costo debe ser cercano a cero si se elimina el mismo día. Para producción, el cálculo se hace a 12 y 36 meses, con y sin compromiso, y se compara con la opción local (energía, hardware, soporte, espacio, personas).

## 7. Presupuestos y alertas

### Azure

- **Cost Management + Billing:** análisis por recurso, grupo, etiqueta y periodo.
- **Budgets:** umbral de gasto con alertas por correo o action group.
- **Azure Advisor:** recomendaciones de costo y tamaño.
- **Etiquetas:** `Environment`, `Owner`, `CostCenter`.

```powershell
# Consulta de consumo (requiere permisos de facturación)
az consumption usage list --top 10 -o table
```

La CLI de consumo depende del tipo de contrato; si no devuelve datos, usar el portal. El presupuesto se configura en el portal o con la API de Cost Management.

### AWS

- **AWS Cost Explorer:** análisis y pronóstico.
- **AWS Budgets:** límites y alertas.
- **Cost Anomaly Detection:** detecta picos inusuales.
- **Tags:** `Environment`, `Owner`, `CostCenter`; activar cost allocation tags.
- **Savings Plans / Reserved Instances:** compromiso.

```bash
# Costo diario del mes (Cost Explorer API puede generar un cargo mínimo por request)
aws ce get-cost-and-usage \
  --time-period Start=2026-12-01,End=2026-12-11 \
  --granularity DAILY \
  --metrics "UnblendedCost" \
  --query "ResultsByTime[].{Fecha:TimePeriod.Start,Costo:Total.UnblendedCost.Amount}" \
  --output table
```

### Google Cloud

- **Cloud Billing:** presupuestos, alertas y exportación a BigQuery.
- **Cost Table / Cost Breakdown:** análisis por proyecto, servicio y etiqueta.
- **Recommender:** recomendaciones de tamaño y recursos inactivos.
- **Labels:** `env`, `owner`, `cost-center`.

Los presupuestos **no bloquean** el gasto por sí solos: alertan. Para bloquear se necesita una política o automatización que deshabilite la facturación, lo que puede detener servicios críticos. La alerta debe llegar a una persona responsable, no solo a un buzón sin revisión.

## 8. Optimización de costos

| Palanca | Acción | Riesgo |
|---|---|---|
| Right-sizing | Reducir VM sobredimensionadas | Quedarse corto en picos |
| Apagado programado | Apagar laboratorios y desarrollo fuera de horario | Interrumpir tareas |
| Compromiso | Reserved/Savings/Committed | Pagar capacidad no usada |
| Spot | Cargas tolerantes a interrupciones | Pérdida de instancia |
| Ciclo de vida | Mover objetos a capas frías | Costo de recuperación |
| Limpieza | Borrar discos, IPs y snapshots huérfanos | Borrar algo necesario |
| Egress | Mantener tráfico dentro de la región | Latencia y arquitectura |
| Logs | Ajustar retención y nivel | Perder evidencia |
| Licencias | Revisar BYOL y derechos de uso | Incumplimiento |
| Arquitectura | Cache, compresión, CDN | Complejidad |

Un programa de **FinOps** se organiza en tres fases: informar (visibilidad y etiquetas), optimizar (ajuste de tamaño y compromisos) y operar (presupuestos, revisiones y cultura). El soporte técnico aporta inventario, métricas y causas de consumo; finanzas aporta el costo y el negocio la prioridad.

## 9. Monitoreo en cada nube

| Necesidad | Azure | AWS | GCP |
|---|---|---|---|
| Métricas | Azure Monitor | CloudWatch | Cloud Monitoring |
| Logs | Log Analytics | CloudWatch Logs | Cloud Logging |
| Alertas | Azure Monitor Alerts | CloudWatch Alarms | Alerting policies |
| Trazas | Application Insights | X-Ray | Cloud Trace |
| Panel | Azure Dashboard | CloudWatch Dashboard | Cloud Monitoring Dashboard |

Las métricas de infraestructura no dicen si la aplicación funciona. Se complementan con monitoreo sintético, logs de aplicación y pruebas de usuario.

## 10. Diagnóstico de problemas

| Síntoma | Comprobación | Causa probable | Acción |
|---|---|---|---|
| `aws` no encuentra credenciales | `aws sts get-caller-identity` | Perfil o variables mal configuradas | `aws configure`, revisar `~/.aws` |
| `gcloud` usa proyecto incorrecto | `gcloud config list` | Proyecto activo equivocado | `gcloud config set project` |
| S3 devuelve 403 | Política, bloqueo público, IAM | Permiso o bucket policy | Revisar rol y política |
| VM AWS no responde | Security group, IP, estado | Puerto cerrado o instancia detenida | Revisar SG y estado |
| GCP VM sin SSH | Firewall, clave, metadata | Regla o clave ausente | Revisar firewall y `gcloud compute ssh` |
| Costo subió sin cambios | Cost Explorer por servicio y tag | Recurso huérfano o egreso | Identificar y apagar/eliminar |
| Presupuesto no alerta | Correo, umbral, destinatarios | Configuración incompleta | Probar alerta y destinatarios |

## 11. Buenas prácticas y seguridad

1. No usar la cuenta root de AWS ni la cuenta global de Azure para operar.
2. Exigir MFA y roles temporales.
3. Bloquear el acceso público a buckets y storage accounts.
4. Cifrar discos y objetos; gestionar claves por separado.
5. Etiquetar desde el primer día y activar las etiquetas de costo.
6. Aplicar mínimo privilegio en IAM.
7. Habilitar logging y retención razonable.
8. Revisar el gasto semanalmente y el inventario mensualmente.
9. Automatizar apagado de entornos no productivos.
10. Documentar supuestos, fecha de precios y moneda.

## 12. Errores que debe evitar un profesional

- Comparar el precio de una VM sin incluir discos, red, backup y soporte.
- Usar la capa gratuita como si fuera ilimitada.
- Dejar buckets públicos “temporalmente”.
- Crear recursos en la región por defecto sin evaluar latencia.
- Ignorar el costo de egreso y de las IPs públicas.
- No etiquetar y luego no saber qué equipo consume.
- Comprar reservas antes de medir el uso real.
- Usar Spot para una base de datos sin tolerancia a interrupciones.
- Confundir presupuesto con límite duro.
- Migrar sin calcular el costo de salida del proveedor.

## 13. Ejemplo práctico guiado: comparación para Andes

**Carga:** servidor web interno con 2 vCPU, 4 GB de RAM, 100 GB de disco, 300 GB de objetos y 100 GB de egreso mensual. 730 horas al mes.

| Criterio | Azure | AWS | GCP |
|---|---|---|---|
| VM pequeña | B2s | t3.medium | e2-medium |
| Objeto | Blob Hot | S3 Standard | Cloud Storage Standard |
| Red | VNet + NSG | VPC + Security Group | VPC + Firewall |
| CLI | `az` | `aws` | `gcloud` |
| Presupuesto | Cost Management | AWS Budgets | Cloud Billing |
| Región | East US | us-east-1 | us-central1 |

**Procedimiento:**

1. Obtener el precio de lista de cada proveedor en la fecha de evaluación.
2. Calcular el costo mensual con la fórmula y agregar 15 % de imprevistos.
3. Verificar si la carga califica para capa gratuita; no asumirlo.
4. Estimar el costo a 12 y 36 meses con y sin compromiso.
5. Evaluar latencia desde Lima y residencia de datos.
6. Documentar la decisión y la fecha; los precios cambian.

**Conclusión esperada:** no hay un proveedor “siempre más barato”. La diferencia suele estar en el compromiso, el egreso, las licencias y el esfuerzo operativo. La decisión se justifica con el costo total y el riesgo, no solo con la página de precios.

## 14. Preguntas de repaso

1. ¿Qué diferencia hay entre una región y una zona de disponibilidad en AWS?
2. ¿Qué comando lista las instancias EC2 en ejecución?
3. ¿Qué comando lista los buckets S3 de la cuenta?
4. ¿Cómo se llama el proyecto en GCP y para qué sirve?
5. ¿Qué servicio de GCP equivale a una VM de Azure?
6. ¿Qué costos se olvidan con frecuencia al estimar una VM?
7. ¿Qué diferencia hay entre presupuesto y límite de gasto?
8. ¿Cuándo conviene una instancia Spot?
9. ¿Por qué el egreso de datos puede ser significativo?
10. ¿Qué etiquetas mínimas usaría en Andes?

## Referencias

- [AWS — Global infrastructure](https://aws.amazon.com/about-aws/global-infrastructure/) — Documentación oficial. Consultado: 2026-12-11.
- [AWS CLI — Command reference](https://docs.aws.amazon.com/cli/latest/reference/) — Documentación oficial. Consultado: 2026-12-11.
- [Amazon EC2 — User guide](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/concepts.html) — Documentación oficial. Consultado: 2026-12-11.
- [Amazon S3 — User guide](https://docs.aws.amazon.com/AmazonS3/latest/userguide/Welcome.html) — Documentación oficial. Consultado: 2026-12-11.
- [AWS — Cost optimization pillar](https://docs.aws.amazon.com/wellarchitected/latest/cost-optimization-pillar/welcome.html) — Documentación oficial. Consultado: 2026-12-11.
- [AWS — AWS Budgets](https://docs.aws.amazon.com/cost-management/latest/userguide/budgets-managing-costs.html) — Documentación oficial. Consultado: 2026-12-11.
- [Google Cloud — Compute Engine](https://cloud.google.com/compute/docs) — Documentación oficial. Consultado: 2026-12-11.
- [Google Cloud — Regions and zones](https://cloud.google.com/compute/docs/regions-zones) — Documentación oficial. Consultado: 2026-12-11.
- [Google Cloud — gcloud reference](https://cloud.google.com/sdk/gcloud/reference) — Documentación oficial. Consultado: 2026-12-11.
- [Google Cloud — Budgets and alerts](https://cloud.google.com/billing/docs/how-to/budgets) — Documentación oficial. Consultado: 2026-12-11.
