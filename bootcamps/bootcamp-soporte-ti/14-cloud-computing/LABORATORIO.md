# Laboratorio 14 — Desplegar, verificar y eliminar una carga en Azure

## 1. Objetivo del laboratorio

Crear una infraestructura mínima en Azure con Azure CLI: resource group, red virtual, subred, NSG restringido, VM Linux, storage account y un blob. Verificar el estado con consultas reales, simular un bloqueo de red, medir métricas y eliminar todos los recursos para evitar cargos. El laboratorio demuestra el ciclo completo de soporte cloud: aprovisionar, validar, diagnosticar y limpiar.

## 2. Escenario empresarial

Andes Soluciones S.A.C. evaluará durante una semana una aplicación web interna en Azure. TI debe preparar un entorno de laboratorio aislado, con acceso SSH solo desde la IP de la oficina, almacenamiento privado para archivos de prueba y métricas de CPU. La gerencia exige que no queden recursos encendidos al finalizar y que se documente el costo estimado.

## 3. Requisitos

| Recurso | Requisito |
|---|---|
| Cuenta Azure | Suscripción activa o cuenta gratuita con crédito |
| Permisos | Colaborador en la suscripción o en un resource group de laboratorio |
| Azure CLI | Versión 2.50 o superior (`az version`) |
| Cliente SSH | OpenSSH incluido en Windows 10/11 |
| Navegador | Para portal, presupuesto y costos |
| Equipo | 16 GB RAM; el laboratorio no requiere VM local |
| Tiempo estimado | 60–90 minutos |

> **Advertencia de costo:** una VM `Standard_B1s` y una storage account generan cargos mientras existan. El laboratorio está diseñado para ejecutarse en una región económica y eliminarse el mismo día. Verificar la calculadora oficial y el presupuesto antes de empezar. No usar la suscripción de producción de Andes.

## 4. Topología

```mermaid
flowchart TB
  Admin[Equipo del estudiante<br/>IP pública autorizada] -->|SSH 22| PIP[IP pública VM-CLOUD01]
  subgraph Azure[RG-Andes-Cloud-Lab / eastus]
    subgraph VNet[VNet 10.30.0.0/16]
      subgraph SUB[Subred App 10.30.1.0/24]
        NSG[NSG-Cloud] --> VM[VM-CLOUD01<br/>Ubuntu 22.04 / B1s]
      end
    end
    SA[Storage Account<br/>contenedor datos]
    MON[Azure Monitor]
    VM --> MON
    VM -. rol RBAC .-> SA
  end
```

## 5. Preparación y variables

```powershell
az version
az login
az account list -o table
az account set --subscription "NOMBRE_O_ID_DE_LA_SUSCRIPCION"
az account show --query "{Nombre:name, Id:id}" -o table
```

Definir variables para evitar errores de tipeo:

```powershell
$RG      = "RG-Andes-Cloud-Lab"
$LOC     = "eastus"
$VNET    = "VNet-Andes-Cloud"
$SUBNET  = "Subnet-App"
$NSG     = "NSG-Cloud"
$VM      = "VM-CLOUD01"
$SA      = "andeslab$((Get-Random -Maximum 99999))"
$MYIP    = (Invoke-RestMethod "https://api.ipify.org").Trim()

$RG
$SA
$MYIP
```

Verificar que la IP obtenida sea la de salida real de la oficina o red del estudiante. Si se usa una red móvil, puede cambiar durante el laboratorio y el SSH dejará de funcionar; en ese caso se actualiza la regla del NSG.

## 6. Crear el resource group

```powershell
az group create --name $RG --location $LOC

az group update --name $RG --tags Environment=Lab Owner=SoporteTI CostCenter=TI-LAB `
  DataClassification=Public

az group show --name $RG --query "{Nombre:name, Ubicacion:location, Tags:tags}" -o json
```

Resultado esperado: `provisioningState` exitoso y las cuatro etiquetas presentes. Si la región no está disponible o la suscripción no la permite, elegir otra región cercana.

## 7. Crear red, subred y NSG

```powershell
az network vnet create `
  --resource-group $RG `
  --name $VNET `
  --address-prefixes 10.30.0.0/16 `
  --subnet-name $SUBNET `
  --subnet-prefixes 10.30.1.0/24

az network nsg create --resource-group $RG --name $NSG

az network nsg rule create `
  --resource-group $RG `
  --nsg-name $NSG `
  --name Allow-SSH-Admin `
  --priority 100 `
  --source-address-prefixes "$MYIP/32" `
  --destination-port-ranges 22 `
  --protocol Tcp `
  --access Allow `
  --direction Inbound

az network vnet subnet update `
  --resource-group $RG `
  --vnet-name $VNET `
  --name $SUBNET `
  --network-security-group $NSG
```

Verificación:

```powershell
az network vnet subnet show -g $RG --vnet-name $VNET -n $SUBNET `
  --query "{Subred:name, Prefijo:addressPrefix, NSG:networkSecurityGroup.id}" -o table

az network nsg rule list -g $RG --nsg-name $NSG -o table
```

La regla debe mostrar `Allow` para TCP 22 y el prefijo `/32` de la IP del estudiante. No continuar si aparece `0.0.0.0/0`.

## 8. Crear la VM Linux

```powershell
az vm create `
  --resource-group $RG `
  --name $VM `
  --image Ubuntu2204 `
  --size Standard_B1s `
  --vnet-name $VNET `
  --subnet $SUBNET `
  --nsg $NSG `
  --admin-username azureuser `
  --generate-ssh-keys `
  --public-ip-sku Standard `
  --output json
```

Guardar la IP pública:

```powershell
$IP = az vm show -d -g $RG -n $VM --query publicIps -o tsv
$IP
```

Verificar estado y conexión:

```powershell
az vm list -d -o table
az vm get-instance-view -g $RG -n $VM `
  --query "instanceView.statuses[].displayStatus" -o table

ssh -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new azureuser@$IP "hostname; uname -a; df -h /"
```

Resultado esperado: `Running` o `VM running`, y el comando remoto devuelve el hostname y el sistema Ubuntu. Si SSH falla, revisar la sección de diagnóstico antes de abrir puertos.

## 9. Crear storage account, contenedor y blob

```powershell
az storage account create `
  --name $SA `
  --resource-group $RG `
  --location $LOC `
  --sku Standard_LRS `
  --kind StorageV2 `
  --access-tier Hot `
  --min-tls-version TLS1_2 `
  --allow-blob-public-access false

$STORAGE_ID = az storage account show -g $RG -n $SA --query id -o tsv
$USER_ID = az ad signed-in-user show --query id -o tsv

az role assignment create `
  --assignee-object-id $USER_ID `
  --assignee-principal-type User `
  --role "Storage Blob Data Contributor" `
  --scope $STORAGE_ID
```

El rol puede tardar varios minutos en propagarse. Consultar:

```powershell
az role assignment list --scope $STORAGE_ID -o table

"Evidencia de laboratorio Andes $(Get-Date -Format o)" | Set-Content .\evidencia.txt

az storage container create `
  --account-name $SA `
  --name datos `
  --auth-mode login

az storage blob upload `
  --account-name $SA `
  --container-name datos `
  --name evidencia.txt `
  --file .\evidencia.txt `
  --auth-mode login

az storage blob list `
  --account-name $SA `
  --container-name datos `
  --auth-mode login `
  -o table
```

Resultado esperado: el blob `evidencia.txt` aparece con tamaño y fecha. Si aparece `AuthorizationPermissionMismatch`, esperar y reintentar; si persiste, revisar el rol y el ámbito.

## 10. Métricas y registro de actividad

```powershell
$VM_ID = az vm show -g $RG -n $VM --query id -o tsv

az monitor metrics list `
  --resource $VM_ID `
  --metric "Percentage CPU" `
  --interval PT5M `
  --aggregation Average `
  -o table

az monitor activity-log list `
  --resource-group $RG `
  --offset 1h `
  -o table
```

Si la VM acaba de crearse, esperar 5–10 minutos para ver puntos de datos. Documentar al menos un valor de CPU y dos eventos de actividad (creación de VM y creación de storage account).

## 11. Configurar presupuesto y alerta

En el portal de Azure:

1. Abrir **Cost Management + Billing** → **Cost management** → **Budgets**.
2. Crear un presupuesto para la suscripción o el resource group, por ejemplo USD 10 mensual.
3. Configurar alertas al 50 %, 80 % y 100 % del presupuesto.
4. Enviar la alerta al correo del estudiante y a un segundo destinatario.
5. Guardar y verificar que el presupuesto aparece como activo.

El presupuesto **alerta**, no bloquea el gasto. Para un laboratorio, la protección real es eliminar los recursos al finalizar y revisar el costo antes de cerrar.

## 12. Simular un incidente de red

El objetivo es comprobar que el NSG es la causa de un fallo de acceso, sin bloquear la sesión de Azure CLI.

```powershell
# 1. Ver reglas efectivas de la NIC
az network nic list-effective-nsg -g $RG -n "${VM}VMNic" -o table

# 2. Cambiar temporalmente el origen permitido a una IP de documentación
az network nsg rule update -g $RG --nsg-name $NSG -n Allow-SSH-Admin `
  --source-address-prefixes "198.51.100.77/32"

# 3. Intentar SSH: debe fallar por timeout (no por contraseña)
ssh -o ConnectTimeout=8 azureuser@$IP "hostname"

# 4. Restaurar la IP real
az network nsg rule update -g $RG --nsg-name $NSG -n Allow-SSH-Admin `
  --source-address-prefixes "$MYIP/32"

# 5. Verificar recuperación
ssh -o ConnectTimeout=10 azureuser@$IP "hostname"
```

Registrar en el informe: hora del cambio, síntoma observado, comando de diagnóstico, causa y tiempo de recuperación. Este ejercicio reproduce el caso “VM cloud inaccesible” de la lección 04.

## 13. Verificación final

| Criterio | Comando o evidencia | Esperado |
|---|---|---|
| Resource group con etiquetas | `az group show` | 4 etiquetas |
| VNet y subred | `az network vnet subnet show` | 10.30.1.0/24 |
| NSG restrictivo | `az network nsg rule list` | SSH solo desde IP propia |
| VM en ejecución | `az vm get-instance-view` | `VM running` |
| SSH operativo | `ssh ... hostname` | Nombre de la VM |
| Storage privado | `az storage account show` | `allowBlobPublicAccess: false` |
| Blob cargado | `az storage blob list` | `evidencia.txt` |
| Métricas | `az monitor metrics list` | Puntos de CPU |
| Presupuesto | Portal | Activo con alertas |
| Incidente simulado | Registro | Causa y recuperación documentadas |

## 14. Limpieza y control de costos

Antes de eliminar, exportar evidencias:

```powershell
New-Item -ItemType Directory -Path .\evidencias -Force | Out-Null

az group show -n $RG -o json | Out-File .\evidencias\resource-group.json
az vm list -d -g $RG -o json | Out-File .\evidencias\vm.json
az network nsg rule list -g $RG --nsg-name $NSG -o json | Out-File .\evidencias\nsg.json
az storage account show -g $RG -n $SA -o json | Out-File .\evidencias\storage.json
az monitor metrics list --resource $VM_ID --metric "Percentage CPU" `
  --interval PT5M --aggregation Average -o json | Out-File .\evidencias\metricas.json
```

En el portal, abrir **Cost analysis**, filtrar por `RG-Andes-Cloud-Lab` y exportar el costo del periodo.

Eliminar todo:

```powershell
az group delete --name $RG --yes --no-wait

# Verificar (puede tardar varios minutos)
az group exists --name $RG
```

`az group exists` debe devolver `false` cuando termine la eliminación. Si devuelve `true`, esperar y volver a consultar; no crear otro grupo con el mismo nombre hasta confirmar.

## 15. Variante opcional: AWS y GCP

Si se dispone de cuentas de laboratorio independientes, repetir el concepto con una carga mínima:

```bash
# AWS: bucket y listado de instancias
aws sts get-caller-identity
aws s3 mb s3://andes-lab-soporte-2026
aws s3 ls
aws ec2 describe-instances \
  --filters "Name=instance-state-name,Values=running" \
  --query "Reservations[].Instances[].{ID:InstanceId,Tipo:InstanceType,Zona:Placement.AvailabilityZone}" \
  --output table
```

```bash
# GCP: listar VM y buckets
gcloud config list
gcloud compute instances list
gcloud storage buckets list
```

No es necesario crear una VM en AWS o GCP para aprobar el laboratorio. Si se crea, aplicar etiquetas, restringir el firewall y eliminar al final. La comparación de costos se documenta con precios de lista de la misma fecha.

## 16. Diagnóstico de errores frecuentes

| Error | Causa | Solución |
|---|---|---|
| `Please run az login` | Sesión expirada | `az login` y `az account set` |
| `SubscriptionNotFound` | Suscripción o ID incorrecto | `az account list -o table` |
| `LocationNotAvailableForResourceType` | Servicio no disponible en la región | Elegir otra región |
| `QuotaExceeded` | Límite de vCPU o recursos | Eliminar recursos o solicitar cuota |
| `StorageAccountAlreadyTaken` | Nombre global duplicado | Cambiar el sufijo aleatorio |
| SSH timeout | NSG, IP cambiada o VM detenida | Revisar IP y regla; `az vm start` |
| SSH `Permission denied` | Clave incorrecta o usuario distinto | Usar `azureuser` y la clave generada |
| Storage 403 | Rol no propagado | Esperar, revisar role assignment |
| `az group delete` lento | Eliminación asíncrona | `az group exists`, esperar |
| Costo inesperado | Recursos fuera del grupo | Revisar Cost Management por suscripción |

## 17. Entregables

1. Diagrama de la arquitectura creada, actualizado con nombres y rangos IP reales.
2. Salida de `az group show`, `az vm list -d`, `az network nsg rule list` y `az storage blob list`.
3. Captura o JSON de las métricas de CPU.
4. Registro del incidente de red simulado: cambio, síntoma, diagnóstico, recuperación y tiempo.
5. Presupuesto configurado y evidencia de alerta.
6. Estimación de costo del laboratorio con supuestos y fecha de consulta.
7. Evidencia de eliminación (`az group exists` = `false`).
8. Conclusiones: qué aprendió, qué cambiaría en producción y qué riesgos identificó.

## 18. Seguridad y consideraciones profesionales

- Usar una suscripción de laboratorio, nunca la de producción.
- No subir datos reales de Andes ni de clientes al storage account.
- Mantener SSH restringido a la IP propia; no abrir RDP ni SSH a Internet.
- No guardar claves, tokens ni contraseñas en el repositorio o en capturas.
- Aplicar etiquetas de ambiente y dueño para evitar recursos huérfanos.
- Revisar el costo antes y después del laboratorio.
- Eliminar todos los recursos al finalizar, incluso si el crédito gratuito cubre el mes.
- Documentar las limitaciones y los supuestos de precio; las tarifas cambian.
