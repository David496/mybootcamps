# 02 — Azure: recursos, redes y máquinas virtuales

## Introducción

Azure es la plataforma cloud de Microsoft y la más cercana al ecosistema de Andes Soluciones S.A.C. por su integración con Active Directory, Microsoft 365 y Windows Server. Esta lección explica cómo se organiza una suscripción, cómo se diseña una red virtual, cómo se crea una VM y un almacenamiento, y cómo se verifica que todo funciona. Los comandos son reales y se ejecutan con Azure CLI; el laboratorio los aplica con control de costos.

## Objetivos de la lección

Al terminar, el estudiante podrá:

1. Describir la jerarquía de Azure: tenant, management group, suscripción, resource group y recurso.
2. Crear y etiquetar un resource group.
3. Diseñar una VNet con subredes y NSG.
4. Crear una VM Linux con SSH y verificar su estado.
5. Crear una storage account y subir un blob con autenticación de Entra ID.
6. Consultar métricas y actividad con Azure Monitor.
7. Diagnosticar una VM inaccesible y un error de permisos de almacenamiento.
8. Eliminar los recursos del laboratorio sin dejar cargos.

## 1. Jerarquía de Azure

```mermaid
flowchart TB
  T[Tenant / Entra ID] --> MG[Management groups]
  MG --> S[Suscripciones]
  S --> RG[Resource groups]
  RG --> R[Recursos: VM, VNet, Storage, NSG]
  R --> REG[Región]
```

| Nivel | Función | Ejemplo |
|---|---|---|
| **Tenant** | Instancia de Entra ID; identidades y dominios | `andes.onmicrosoft.com` |
| **Management group** | Agrupa suscripciones para políticas y permisos | `MG-Andes-Produccion` |
| **Suscripción** | Unidad de facturación, cuota y acceso | `Sub-Andes-Prod` |
| **Resource group** | Contenedor lógico con ciclo de vida común | `RG-Andes-Prod` |
| **Recurso** | Servicio desplegado | `VM-APP01`, `VNet-Andes` |

Un recurso pertenece a un solo resource group y a una sola región. El resource group no tiene ubicación propia de datos, pero se elige una región para su metadata. Borrar un resource group elimina todos sus recursos: es cómodo para laboratorios y peligroso en producción si no se revisa el alcance.

### Convención de nombres y etiquetas

Una convención útil para Andes:

```text
<recurso>-<carga>-<ambiente>-<región>-<secuencia>
vm-app-prod-eastus-01
vnet-andes-prod-eastus
nsg-app-prod-eastus
standesprod001
```

Reglas prácticas:

- Nombres cortos, sin espacios ni caracteres especiales.
- La storage account debe ser única globalmente, de 3 a 24 caracteres, minúsculas y alfanuméricos.
- Etiquetar con `Environment`, `Owner`, `CostCenter`, `DataClassification` y `CreatedBy`.
- No incluir datos personales en nombres ni etiquetas.

## 2. Instalar y autenticar Azure CLI

```powershell
# Windows: instalar con winget
winget install -e --id Microsoft.AzureCLI

# Verificar
az version

# Iniciar sesión (abre el navegador)
az login

# Ver la suscripción activa
az account show -o table
az account list -o table
```

Si hay varias suscripciones:

```powershell
az account set --subscription "Sub-Andes-Lab"
az account show --query "{Nombre:name, Id:id, Tenant:tenantId}" -o table
```

Salida esperada: nombre, ID y tenant de la suscripción seleccionada. Nunca se comparten capturas con el ID completo ni tokens en la documentación.

## 3. Resource groups

```powershell
# Crear un grupo para el laboratorio
az group create --name RG-Andes-Lab --location eastus

# Etiquetar
az group update --name RG-Andes-Lab --tags Environment=Lab Owner=soporte CostCenter=TI-001

# Listar y ver
az group list -o table
az group show --name RG-Andes-Lab -o json
```

`--location` acepta nombres como `eastus`, `westus2`, `brazilsouth` o `eastus2`. La región debe elegirse por latencia, residencia y disponibilidad de servicios; para un laboratorio se usa una región cercana y económica, y se elimina al terminar.

## 4. Red virtual, subredes y NSG

```powershell
# VNet con una subred de aplicación
az network vnet create \
  --resource-group RG-Andes-Lab \
  --name VNet-Andes-Lab \
  --address-prefixes 10.20.0.0/16 \
  --subnet-name Subnet-App \
  --subnet-prefixes 10.20.1.0/24

# Grupo de seguridad
az network nsg create \
  --resource-group RG-Andes-Lab \
  --name NSG-App-Lab

# Permitir SSH solo desde la IP pública de la oficina (reemplazar por la IP real)
az network nsg rule create \
  --resource-group RG-Andes-Lab \
  --nsg-name NSG-App-Lab \
  --name Allow-SSH-Admin \
  --priority 100 \
  --source-address-prefixes 203.0.113.10/32 \
  --destination-port-ranges 22 \
  --protocol Tcp \
  --access Allow \
  --direction Inbound

# Asociar el NSG a la subred
az network vnet subnet update \
  --resource-group RG-Andes-Lab \
  --vnet-name VNet-Andes-Lab \
  --name Subnet-App \
  --network-security-group NSG-App-Lab

# Ver reglas
az network nsg rule list \
  --resource-group RG-Andes-Lab \
  --nsg-name NSG-App-Lab \
  -o table
```

> **Seguridad:** `203.0.113.10/32` es una dirección de documentación (RFC 5737). Reemplazarla por la IP pública real de la oficina; nunca usar `0.0.0.0/0` para SSH o RDP. Si la IP de salida cambia, actualizar la regla o usar VPN/bastión.

Azure crea reglas por defecto que permiten tráfico dentro de la VNet y deniegan el resto de entrada. Las reglas se evalúan por prioridad: menor número, mayor prioridad. Una regla de denegación explícita puede bloquear incluso el tráfico interno si se configura mal.

## 5. Crear una VM Linux

```powershell
az vm create \
  --resource-group RG-Andes-Lab \
  --name VM-LAB01 \
  --image Ubuntu2204 \
  --size Standard_B1s \
  --vnet-name VNet-Andes-Lab \
  --subnet Subnet-App \
  --nsg NSG-App-Lab \
  --admin-username azureuser \
  --generate-ssh-keys \
  --public-ip-sku Standard
```

Parámetros importantes:

| Parámetro | Significado |
|---|---|
| `--image` | Imagen base; `Ubuntu2204` es un alias estable |
| `--size` | Tamaño; `Standard_B1s` tiene 1 vCPU y 1 GiB |
| `--vnet-name` / `--subnet` | Red existente |
| `--nsg` | NSG existente (si se omite, Azure crea uno) |
| `--admin-username` | Usuario administrador local de la VM |
| `--generate-ssh-keys` | Genera par SSH si no existe en `~/.ssh` |
| `--public-ip-sku` | SKU de IP pública; Standard es la recomendada actual |

Salida esperada: JSON con `publicIpAddress`, `fqdns` y `ssh` (comando de conexión). Guardar la IP solo en el inventario del laboratorio.

```powershell
# Ver la VM y su estado
az vm list -d -o table
az vm show -d --resource-group RG-Andes-Lab --name VM-LAB01 -o table

# Ver la IP pública y el estado de energía
az vm show -d -g RG-Andes-Lab -n VM-LAB01 \
  --query "{Nombre:name, IP:publicIps, Estado:powerState, Tamano:hardwareProfile.vmSize}" -o table
```

Conexión SSH desde Windows 10/11 (incluye OpenSSH):

```powershell
ssh azureuser@<IP_PUBLICA>
```

Si el puerto 22 está bloqueado por el NSG, la conexión se queda esperando. No se debe abrir el puerto a todo Internet para “ver si funciona”.

## 6. Almacenamiento: storage account y blobs

```powershell
az storage account create \
  --name andeslabstorage01 \
  --resource-group RG-Andes-Lab \
  --location eastus \
  --sku Standard_LRS \
  --kind StorageV2 \
  --access-tier Hot \
  --min-tls-version TLS1_2 \
  --allow-blob-public-access false
```

| Opción | Valor | Motivo |
|---|---|---|
| `--sku Standard_LRS` | Redundancia local | Laboratorio; bajo costo |
| `--kind StorageV2` | Uso general v2 | Blobs, files, queues y tables |
| `--access-tier Hot` | Acceso frecuente | Pruebas de lectura/escritura |
| `--min-tls-version TLS1_2` | Seguridad | Evita versiones obsoletas |
| `--allow-blob-public-access false` | Privacidad | Ningún contenedor público por defecto |

Opciones de redundancia:

| SKU | Copias | Alcance | Uso |
|---|---|---|---|
| `LRS` | 3 dentro de un centro de datos | Local | Laboratorio, datos reconstruibles |
| `ZRS` | 3 zonas de la región | Regional | Producción con alta disponibilidad |
| `GRS` | 6, dos regiones | Geográfico | Continuidad regional |
| `GZRS` | Zonas + región secundaria | Máximo | Crítico, mayor costo |

### Autenticación con Entra ID

```powershell
$STORAGE_ID = az storage account show -g RG-Andes-Lab -n andeslabstorage01 --query id -o tsv
$USER_ID = az ad signed-in-user show --query id -o tsv

az role assignment create \
  --assignee-object-id $USER_ID \
  --assignee-principal-type User \
  --role "Storage Blob Data Contributor" \
  --scope $STORAGE_ID

# La propagación del rol puede tardar varios minutos
az role assignment list --scope $STORAGE_ID -o table
```

```powershell
# Crear contenedor y subir un archivo (auth-mode login usa Entra ID)
"Contenido de prueba Andes $(Get-Date -Format o)" | Set-Content .\prueba.txt

az storage container create \
  --account-name andeslabstorage01 \
  --name datos \
  --auth-mode login

az storage blob upload \
  --account-name andeslabstorage01 \
  --container-name datos \
  --name prueba.txt \
  --file .\prueba.txt \
  --auth-mode login

az storage blob list \
  --account-name andeslabstorage01 \
  --container-name datos \
  --auth-mode login \
  -o table
```

Si aparece `AuthorizationPermissionMismatch`, el rol aún no se propagó o la cuenta no tiene el permiso de plano de datos. Se espera y se vuelve a intentar; no se recomienda usar la clave de la cuenta como solución permanente.

## 7. Monitoreo y métricas

```powershell
# ID del recurso
$VM_ID = az vm show -g RG-Andes-Lab -n VM-LAB01 --query id -o tsv

# Métricas de CPU de la última hora
az monitor metrics list \
  --resource $VM_ID \
  --metric "Percentage CPU" \
  --interval PT5M \
  --aggregation Average \
  -o table

# Estado de la instancia
az vm get-instance-view -g RG-Andes-Lab -n VM-LAB01 \
  --query "instanceView.statuses[].displayStatus" -o table

# Registro de actividad del resource group
az monitor activity-log list \
  --resource-group RG-Andes-Lab \
  --offset 1d \
  -o table
```

Métricas útiles para una VM: `Percentage CPU`, `Available Memory Bytes` (requiere agente), `Disk Read Bytes`, `Disk Write Bytes`, `Network In Total`, `Network Out Total`. Para alertas se crea un action group y una regla; en producción se integra con correo, Teams, ITSM o webhook.

## 8. Apagar, iniciar y eliminar

```powershell
# Detener sin liberar recursos (sigue facturando el cómputo reservado)
az vm stop -g RG-Andes-Lab -n VM-LAB01

# Desasignar: libera el cómputo y deja de facturarlo; conserva discos y red
az vm deallocate -g RG-Andes-Lab -n VM-LAB01

# Iniciar de nuevo
az vm start -g RG-Andes-Lab -n VM-LAB01

# Eliminar solo la VM (deja discos, IP y NIC si se crearon por separado)
az vm delete -g RG-Andes-Lab -n VM-LAB01 --yes

# Eliminar todo el laboratorio (irreversible)
az group delete --name RG-Andes-Lab --yes --no-wait
```

> **Costo:** una VM detenida pero no desasignada puede seguir generando cargos de cómputo. Los discos, IPs reservadas y storage accounts se facturan aunque la VM esté apagada. La eliminación del resource group es la forma más segura de cerrar un laboratorio, después de exportar las evidencias.

## 9. Diagnóstico de problemas

| Síntoma | Comprobación | Causa probable | Solución |
|---|---|---|---|
| SSH no conecta | `az network nic list-effective-nsg`, IP pública, estado | NSG, IP cambiada, VM detenida | Corregir regla, verificar IP, iniciar VM |
| VM en estado `Stopped` | `az vm get-instance-view` | Apagada o desasignada | `az vm start` |
| No hay IP pública | `az vm show -d` | Se creó sin IP o se eliminó | Asociar IP o usar bastión/VPN |
| `az` no autentica | `az account show` | Sesión expirada o suscripción incorrecta | `az login`, `az account set` |
| Storage 403 | `az role assignment list` | Rol no propagado o sin permiso | Esperar, asignar rol correcto |
| Nombre de storage inválido | Reglas de nombre | Mayúsculas, guiones o longitud | Usar minúsculas alfanuméricas de 3–24 |
| Cuota excedida | Error de suscripción/región | Límite de vCPU o recursos | Elegir otra región o solicitar cuota |
| Costo inesperado | Cost Management, tags | VM encendida o discos huérfanos | Apagar, eliminar, presupuestar |

## 10. Buenas prácticas

1. Un resource group por ambiente o aplicación, con etiquetas claras.
2. NSG restrictivo desde el inicio; agregar reglas con justificación.
3. SSH con claves, no contraseñas; deshabilitar password auth en producción.
4. Usar discos administrados y cifrado por defecto.
5. Preferir identidades administradas para que las VM accedan a recursos sin secretos.
6. Habilitar diagnóstico de arranque y alertas de CPU/disco.
7. Definir presupuesto y alertas antes de crear recursos.
8. Documentar la región y la residencia de datos.
9. Automatizar con CLI o IaC; no depender de clics no registrados.
10. Eliminar recursos de prueba el mismo día.

## 11. Errores que debe evitar un profesional

- Crear recursos en la suscripción de producción para “probar”.
- Abrir SSH/RDP a `0.0.0.0/0`.
- Usar `Standard_LRS` en un servicio crítico sin evaluar el RTO.
- Confundir “detener” con “desasignar”.
- Dejar la IP pública y los discos después de eliminar la VM.
- Usar la clave de storage account en scripts y compartirla.
- No etiquetar ni documentar quién creó cada recurso.
- Asumir que Azure hace backup automático de la VM.
- Ignorar las alertas de costo y cuota.
- Cambiar un NSG sin probar desde una sesión separada.

## 12. Ejemplo práctico guiado

**Objetivo:** publicar una VM de laboratorio con SSH restringido, almacenar un archivo y medir CPU, todo dentro de `RG-Andes-Lab`.

```powershell
az group create -n RG-Andes-Lab -l eastus
az network vnet create -g RG-Andes-Lab -n VNet-Andes-Lab \
  --address-prefixes 10.20.0.0/16 --subnet-name Subnet-App --subnet-prefixes 10.20.1.0/24
az network nsg create -g RG-Andes-Lab -n NSG-App-Lab
az network nsg rule create -g RG-Andes-Lab --nsg-name NSG-App-Lab -n Allow-SSH-Admin \
  --priority 100 --source-address-prefixes 203.0.113.10/32 \
  --destination-port-ranges 22 --protocol Tcp --access Allow --direction Inbound
az network vnet subnet update -g RG-Andes-Lab --vnet-name VNet-Andes-Lab \
  -n Subnet-App --network-security-group NSG-App-Lab

az vm create -g RG-Andes-Lab -n VM-LAB01 --image Ubuntu2204 --size Standard_B1s \
  --vnet-name VNet-Andes-Lab --subnet Subnet-App --nsg NSG-App-Lab \
  --admin-username azureuser --generate-ssh-keys --public-ip-sku Standard

az vm list -d -o table
$VM_ID = az vm show -g RG-Andes-Lab -n VM-LAB01 --query id -o tsv
az monitor metrics list --resource $VM_ID --metric "Percentage CPU" \
  --interval PT5M --aggregation Average -o table
```

**Verificación:** la VM aparece en estado `Running`, la IP pública responde en el puerto 22 solo desde la IP autorizada, la métrica devuelve puntos de datos y el grupo tiene las etiquetas correctas. Al finalizar:

```powershell
az group delete --name RG-Andes-Lab --yes --no-wait
az group list -o table
```

## 13. Preguntas de repaso

1. ¿Qué diferencia hay entre tenant, suscripción y resource group?
2. ¿Por qué un resource group no debe mezclar producción y laboratorio?
3. ¿Qué hace un NSG y en qué orden evalúa las reglas?
4. ¿Por qué no se debe abrir SSH a todo Internet?
5. ¿Qué diferencia hay entre `az vm stop` y `az vm deallocate`?
6. ¿Qué SKU de storage elegiría para un laboratorio y por qué?
7. ¿Qué rol se necesita para subir blobs con Entra ID?
8. ¿Qué métrica usaría para detectar una VM saturada?
9. ¿Cómo se elimina un laboratorio sin dejar recursos?
10. ¿Qué evidencia se guarda antes de borrar el resource group?

## Referencias

- [Microsoft Learn — Azure resource hierarchy](https://learn.microsoft.com/en-us/azure/governance/management-groups/overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Resource groups](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/manage-resource-groups-portal) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Virtual network overview](https://learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Network security groups](https://learn.microsoft.com/en-us/azure/virtual-network/network-security-groups-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Azure Virtual Machines](https://learn.microsoft.com/en-us/azure/virtual-machines/overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Azure Storage redundancy](https://learn.microsoft.com/en-us/azure/storage/common/storage-redundancy) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Azure Blob Storage](https://learn.microsoft.com/en-us/azure/storage/blobs/storage-blobs-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Azure Monitor metrics](https://learn.microsoft.com/en-us/azure/azure-monitor/metrics/data-platform-metrics) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Azure CLI reference](https://learn.microsoft.com/en-us/cli/azure/) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Resource naming conventions](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/azure-best-practices/resource-naming) — Documentación oficial. Consultado: 2026-12-11.
