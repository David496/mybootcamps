# 01 — Arquitectura de red y servidores

Este documento define la infraestructura de Andes Soluciones S.A.C. para las sedes de Lima y Arequipa. Incluye topología, VLAN, direccionamiento, routing, VPN, servidores, virtualización, Active Directory, Microsoft 365, permisos, impresoras y respaldo. Las configuraciones de switch y firewall son ejemplos adaptables al fabricante; se validan en laboratorio antes de aplicarlas.

## 1. Principios de diseño

| Principio | Aplicación |
|---|---|
| Segmentación | VLAN separadas para usuarios, servidores, gestión, voz, invitados e impresoras |
| Mínimo privilegio | Permisos por grupo, administración separada y accesos justificados |
| Defensa en profundidad | Firewall, segmentación, Defender, MFA y respaldo |
| Alta disponibilidad razonable | Dos DC, dos hosts, enlaces redundantes y respaldo probado |
| Simplicidad operativa | Nombres claros, documentación viva y automatización |
| Recuperación | RTO/RPO definidos, copias 3-2-1 y pruebas trimestrales |
| Escalabilidad | Direccionamiento con espacio libre y VLAN preparadas para crecimiento |

## 2. Topología

```mermaid
flowchart TB
  subgraph LIMA["Lima — 55 usuarios"]
    ISP1["ISP principal<br/>300/150 Mbps"]
    ISP1B["ISP respaldo<br/>LTE/5G"]
    FW1["Firewall Lima<br/>HA lógica"]
    CORE1["Core L3<br/>Switch principal"]
    ACC1["Access switches<br/>VLAN 10/50/60/70"]
    V30["VLAN 30 Servidores<br/>192.168.30.0/24"]
    HV1["HV-LIMA01"]
    HV2["HV-LIMA02"]
    NAS["NAS respaldo<br/>4 TB"]
    ISP1 --> FW1
    ISP1B --> FW1
    FW1 --> CORE1
    CORE1 --> ACC1
    CORE1 --> V30
    V30 --> HV1
    V30 --> HV2
    V30 --> NAS
  end
  subgraph AQP["Arequipa — 25 usuarios"]
    ISP2["ISP 100/50 Mbps"]
    FW2["Firewall Arequipa"]
    CORE2["Switch L3"]
    ACC2["Access switches<br/>VLAN 110/120/130"]
    V140["VLAN 140 Servidores<br/>192.168.23.0/24"]
    HV3["HV-AQP01"]
    ISP2 --> FW2
    FW2 --> CORE2
    CORE2 --> ACC2
    CORE2 --> V140
    V140 --> HV3
  end
  FW1 <-->|"IPsec IKEv2"| FW2
  FW1 --> M365["Microsoft 365"]
  FW2 --> M365
  FW1 --> CLOUD[("Copia inmutable<br/>Azure Blob / B2")]
```

## 3. VLAN y direccionamiento

| VLAN | Nombre | Subred | Gateway | Servicios |
|---|---|---|---|---|
| 10 | Usuarios Lima | 192.168.10.0/24 | 192.168.10.1 | DHCP, DNS, archivos, ERP |
| 30 | Servidores Lima | 192.168.30.0/24 | 192.168.30.1 | AD, DNS, DHCP, archivos, ERP, backup, monitoreo |
| 40 | Gestión | 192.168.40.0/24 | 192.168.40.1 | Switches, iDRAC/iLO, hipervisores |
| 50 | Voz Lima | 192.168.50.0/24 | 192.168.50.1 | Teléfonos IP, QoS |
| 60 | Invitados Lima | 192.168.60.0/24 | 192.168.60.1 | Solo Internet, sin LAN |
| 70 | Impresoras/IoT Lima | 192.168.70.0/24 | 192.168.70.1 | Impresoras, cámaras, sensores |
| 110 | Usuarios Arequipa | 192.168.20.0/24 | 192.168.20.1 | DHCP relay, DNS local |
| 120 | Voz Arequipa | 192.168.21.0/24 | 192.168.21.1 | Teléfonos IP |
| 130 | Invitados Arequipa | 192.168.22.0/24 | 192.168.22.1 | Solo Internet |
| 140 | Servidores Arequipa | 192.168.23.0/24 | 192.168.23.1 | DC02, FS02 |

### 3.1 Rangos reservados

| Rango | Uso |
|---|---|
| `.1–.9` | Gateways e infraestructura de red |
| `.10–.29` | Servidores y hosts |
| `.30–.39` | Dispositivos de gestión |
| `.40–.59` | Impresoras y periféricos |
| `.60–.99` | Reservas DHCP |
| `.100–.200` | Pool DHCP de usuarios |
| `.201–.254` | Crecimiento y pruebas |

## 4. Configuración de switching

Ejemplo con sintaxis Cisco IOS. Los nombres de interfaces deben ajustarse al modelo.

```text
enable
configure terminal

vlan 10
 name USUARIOS-LIMA
vlan 30
 name SERVIDORES-LIMA
vlan 40
 name GESTION
vlan 50
 name VOZ-LIMA
vlan 60
 name INVITADOS-LIMA
vlan 70
 name IMPRESORAS-IOT

interface range GigabitEthernet1/0/1-20
 switchport mode access
 switchport access vlan 10
 spanning-tree portfast
 no shutdown

interface range GigabitEthernet1/0/21-22
 switchport mode trunk
 switchport trunk allowed vlan 10,30,40,50,60,70
 spanning-tree mode rapid-pvst

interface Vlan10
 ip address 192.168.10.1 255.255.255.0
 no shutdown
 ip helper-address 192.168.30.10

interface Vlan30
 ip address 192.168.30.1 255.255.255.0
 no shutdown

ip routing
end
write memory
```

Verificación:

```text
show vlan brief
show interfaces trunk
show ip interface brief
show ip route
show ip dhcp relay information binding
```

### 4.1 Reglas entre VLAN

| Origen | Destino | Permiso |
|---|---|---|
| Usuarios | Servidores | DNS, Kerberos, LDAP, SMB, ERP, impresión |
| Usuarios | Internet | HTTP/HTTPS, correo, Teams |
| Invitados | Internet | Solo HTTP/HTTPS y DNS |
| Invitados | LAN/servidores | Denegado |
| Gestión | Todos | Solo desde jump host |
| Voz | Servidor de telefonía | Puertos definidos por el proveedor |
| Impresoras/IoT | Servidores de impresión | 445/9100 |

Ejemplo conceptual de ACL de protección de servidores. Los puertos RPC dinámicos requieren reglas adicionales o inspección del firewall.

```text
ip access-list extended SERVERS-IN
 permit udp 192.168.10.0 0.0.0.255 host 192.168.30.10 eq 53
 permit tcp 192.168.10.0 0.0.0.255 host 192.168.30.10 eq 53
 permit tcp 192.168.10.0 0.0.0.255 host 192.168.30.10 eq 88
 permit tcp 192.168.10.0 0.0.0.255 host 192.168.30.10 eq 389
 permit tcp 192.168.10.0 0.0.0.255 host 192.168.30.10 eq 636
 permit tcp 192.168.10.0 0.0.0.255 host 192.168.30.11 eq 445
 permit tcp 192.168.10.0 0.0.0.255 host 192.168.30.12 eq 443
 permit tcp 192.168.20.0 0.0.0.255 host 192.168.30.11 eq 445
 permit tcp 192.168.40.0 0.0.0.255 host 192.168.30.0 0.0.0.255 eq 3389
 deny ip any any log
```

La ACL se aplica en la interfaz de servidores y se prueba con un equipo de cada VLAN. Un bloqueo accidental de DNS o Kerberos deja a los usuarios sin inicio de sesión.

## 5. VPN site-to-site

| Parámetro | Valor |
|---|---|
| Tipo | IPsec IKEv2 |
| Cifrado fase 1 | AES-256 |
| Integridad fase 1 | SHA-256 |
| DH | Grupo 14 o superior |
| Cifrado fase 2 | AES-256-GCM |
| Vida útil | 8 h fase 1, 1 h fase 2 |
| Redes locales Lima | 192.168.10.0/24, 192.168.30.0/24, 192.168.40.0/24, 192.168.50.0/24, 192.168.60.0/24, 192.168.70.0/24 |
| Redes locales Arequipa | 192.168.20.0/24, 192.168.21.0/24, 192.168.22.0/24, 192.168.23.0/24 |
| Rutas | Estáticas o BGP según el firewall |

La VPN transporta solo el tráfico entre sedes. La navegación a Internet de cada sede sale por su propio enlace, salvo que se configure un break-out centralizado por seguridad. Si se centraliza, dimensionar el enlace y evitar que la sede secundaria dependa de Lima para todo.

**Verificación:**

```powershell
Test-NetConnection -ComputerName 192.168.30.10 -Port 389
Test-NetConnection -ComputerName 192.168.23.10 -Port 53
tracert 192.168.23.10
```

En los firewalls, revisar estado de la asociación de seguridad, bytes transmitidos, reintentos y logs de fase 1/2.

## 6. Servidores y virtualización

### 6.1 Hosts

| Host | Ubicación | CPU | RAM | Almacenamiento | Rol |
|---|---|---|---|---|---|
| `HV-LIMA01` | Lima | 2 × Xeon Silver, 16 núcleos | 128 GB | 2 × 1.92 TB SSD RAID 1 | Producción |
| `HV-LIMA02` | Lima | 2 × Xeon Silver, 16 núcleos | 128 GB | 2 × 1.92 TB SSD RAID 1 | Producción y réplica |
| `HV-AQP01` | Arequipa | 1 × Xeon E-2300, 8 núcleos | 64 GB | 2 × 960 GB SSD RAID 1 | Sucursal |

Los hosts usan Hyper-V Server o Windows Server con el rol Hyper-V. Se administran desde Windows Admin Center o PowerShell, no desde la consola local salvo contingencia.

### 6.2 Distribución de VM

| VM | Host | Réplica | Notas |
|---|---|---|---|
| `SRV-DC01` | HV-LIMA01 | Réplica en HV-LIMA02 | FSMO principal, DNS, DHCP |
| `SRV-DC02` | HV-AQP01 | — | DC del sitio Arequipa, DNS local |
| `SRV-FS01` | HV-LIMA01 | Réplica en HV-LIMA02 | Archivos, impresión, DFS |
| `SRV-FS02` | HV-AQP01 | — | DFS Replica, archivos locales |
| `SRV-APP01` | HV-LIMA02 | Réplica en HV-LIMA01 | ERP |
| `SRV-BKP01` | HV-LIMA02 | — | Veeam y repositorio |
| `SRV-MON01` | HV-LIMA01 | — | Zabbix y GLPI |

### 6.3 Red de los hosts

- Dos adaptadores físicos en teaming para el tráfico de VM.
- Un adaptador dedicado a gestión o VLAN 40.
- Un switch virtual externo por VLAN o trunk con VLAN tagging.
- No se conecta la VLAN de gestión al mismo switch virtual que las VM de usuario sin reglas.

### 6.4 Almacenamiento y energía

- RAID 1 para sistema operativo y RAID 10 para datos cuando el presupuesto lo permita.
- UPS con monitoreo SNMP y apagado ordenado de hosts.
- NAS para respaldo local y copia externa.
- Prueba de batería de UPS cada trimestre.

## 7. Active Directory

### 7.1 Sitios y replicación

```powershell
# Crear sitio y subred de Arequipa
New-ADReplicationSite -Name "Arequipa"
New-ADReplicationSubnet -Name "192.168.20.0/24" -Site "Arequipa"
New-ADReplicationSubnet -Name "192.168.23.0/24" -Site "Arequipa"

# Mover el DC de Arequipa al sitio correcto
Move-ADDirectoryServer -Identity "SRV-DC02" -Site "Arequipa"

# Verificar
Get-ADReplicationSite -Filter *
Get-ADReplicationSubnet -Filter *
Get-ADReplicationPartnerMetadata -Target "SRV-DC01" |
  Select-Object Server, Partner, LastReplicationSuccess, LastReplicationResult
```

La replicación entre sitios se programa fuera del horario laboral o según el ancho de banda. El DC de Arequipa debe ser catálogo global si los usuarios necesitan iniciar sesión cuando el enlace WAN falla.

### 7.2 FSMO

| Rol | Titular | Contingencia |
|---|---|---|
| Schema Master | SRV-DC01 | Procedimiento documentado |
| Domain Naming Master | SRV-DC01 | SRV-DC02 |
| PDC Emulator | SRV-DC01 | SRV-DC02 |
| RID Master | SRV-DC01 | SRV-DC02 |
| Infrastructure Master | SRV-DC02 | SRV-DC01 |

No se mueven los roles sin justificación y ventana de mantenimiento. La pérdida del PDC Emulator afecta la sincronización de contraseñas y la hora.

### 7.3 Estructura de OU

```text
andes.local
└── Andes
    ├── Usuarios
    │   ├── Administracion
    │   ├── Ventas
    │   ├── Operaciones
    │   ├── Soporte
    │   └── Gerencia
    ├── Grupos
    ├── Equipos
    │   ├── Lima
    │   └── Arequipa
    ├── Servidores
    └── Servicios
```

### 7.4 GPO

| GPO | Objetivo | Enlace |
|---|---|---|
| `WS11-Baseline-Seguridad` | Firewall, Defender, bloqueo, USB | OU Equipos |
| `WS11-BitLocker` | Cifrado y custodia de clave | OU Equipos |
| `WS11-LAPS` | Contraseña local administrada | OU Equipos |
| `WS11-Impresoras` | Despliegue de colas | OU Usuarios |
| `WS11-Unidades` | Mapeo de unidades | OU Usuarios |
| `SRV-Baseline` | Auditoría, RDP restringido, firewall | OU Servidores |
| `WS11-Office` | Configuración de Microsoft 365 | OU Usuarios |

Las GPO se prueban en una OU piloto. Los cambios se documentan con fecha, autor, motivo y plan de reversión.

## 8. DHCP y DNS

### 8.1 Ámbitos

| Ámbito | Rango | Gateway | DNS | Relay |
|---|---|---|---|---|
| Lima Usuarios | 192.168.10.100–200 | 192.168.10.1 | 192.168.30.10 | Local |
| Arequipa Usuarios | 192.168.20.100–180 | 192.168.20.1 | 192.168.23.10, 192.168.30.10 | Firewall Arequipa |
| Lima Voz | 192.168.50.100–150 | 192.168.50.1 | 192.168.30.10 | Local |
| Arequipa Voz | 192.168.21.100–140 | 192.168.21.1 | 192.168.23.10 | Local |

```powershell
# Ámbito de Arequipa en el DC de Lima
Add-DhcpServerv4Scope -Name "Usuarios Arequipa" `
  -StartRange 192.168.20.100 -EndRange 192.168.20.180 `
  -SubnetMask 255.255.255.0 -State Active

Set-DhcpServerv4OptionValue -ScopeId 192.168.20.0 `
  -Router 192.168.20.1 `
  -DnsServer 192.168.23.10, 192.168.30.10 `
  -DnsDomain andes.local

# Failover entre DC01 y DC02
Add-DhcpServerv4Failover -Name "FO-Usuarios" `
  -ScopeId 192.168.20.0 `
  -PartnerServerName "srv-dc02.andes.local" `
  -SharedSecret "CAMBIAR_SECRETO" `
  -Mode HotStandby -ServerRole Active -Force
```

**Advertencia:** el relay DHCP del firewall debe apuntar a `192.168.30.10`. Si se apunta a un DNS público o a una IP antigua, la sede queda sin direcciones.

### 8.2 DNS

- Zonas `andes.local` y `_msdcs.andes.local` integradas en AD.
- Replicación a todos los DC del dominio.
- Reenviadores corporativos o resolvers públicos aprobados.
- Zona inversa para 192.168.10.0/24, 192.168.20.0/24 y 192.168.30.0/24.
- Limpieza de registros obsoletos habilitada.
- Registros estáticos para servidores e impresoras.

```powershell
Get-DnsServerZone
Get-DnsServerForwarder
Resolve-DnsName srv-dc01.andes.local
Resolve-DnsName srv-dc02.andes.local
dcdiag /test:dns /v
```

## 9. Microsoft 365 e identidad híbrida

### 9.1 Preparación

1. Verificar el dominio `andes.com.pe` en Microsoft 365.
2. Crear los registros DNS públicos: MX, SPF, DKIM, DMARC y autodiscover.
3. Definir el UPN de los usuarios como `nombre.apellido@andes.com.pe`.
4. Sincronizar solo las cuentas necesarias; excluir cuentas de servicio y administradores locales.
5. Asignar licencias por grupo cuando sea posible.

### 9.2 Entra Connect

1. Instalar Entra Connect en un servidor miembro dedicado, no en el DC.
2. Elegir **Customize** para seleccionar OU y atributos.
3. Habilitar **Password Hash Synchronization**.
4. Habilitar **Seamless Single Sign-On** si la red lo permite.
5. Ejecutar la sincronización inicial y revisar el informe.
6. Verificar usuarios y grupos en el centro de administración.

```powershell
# Estado del programador de sincronización
Import-Module ADSync
Get-ADSyncScheduler
Start-ADSyncSyncCycle -PolicyType Delta
Get-ADSyncConnectorRunStatus
```

### 9.3 Licencias con Microsoft Graph PowerShell

```powershell
Connect-MgGraph -Scopes "User.ReadWrite.All","Directory.ReadWrite.All"

$sku = Get-MgSubscribedSku | Where-Object SkuPartNumber -eq "SPB"
$user = Get-MgUser -UserId "lramirez@andes.com.pe"

Set-MgUserLicense -UserId $user.Id `
  -AddLicenses @(@{ SkuId = $sku.SkuId }) `
  -RemoveLicenses @()
```

`SPB` corresponde a Microsoft 365 Business Premium. Confirmar el identificador en el tenant antes de automatizar altas.

### 9.4 Políticas

| Política | Configuración |
|---|---|
| MFA | Obligatoria para todos los usuarios |
| Conditional Access | Bloquear países no operativos; exigir dispositivo conforme para correo |
| Defender for Business | Antivirus, EDR y respuesta automatizada |
| Intune | Cumplimiento, BitLocker, firewall y actualizaciones |
| Exchange | Anti-phishing, anti-spam, DKIM y DMARC |
| SharePoint | Acceso externo restringido y enlaces con expiración |
| Retención | 7 años para correo financiero según política |

## 10. Permisos y archivos

### 10.1 Modelo AGDLP

| Grupo global | Grupo local de dominio | Recurso | Permiso |
|---|---|---|---|
| GG-Ventas | DL-Ventas-Modificar | `\\andes.local\Datos\Ventas` | Modificar |
| GG-Ventas | DL-Ventas-Leer | `\\andes.local\Datos\Ventas` | Leer |
| GG-Administracion | DL-Admin-Modificar | `\\andes.local\Datos\Administracion` | Modificar |
| GG-Operaciones | DL-Operaciones-Modificar | `\\andes.local\Datos\Operaciones` | Modificar |
| GG-Gerencia | DL-Gerencia-Leer | `\\andes.local\Datos\Gerencia` | Leer |
| GG-Soporte | DL-TI-Administrar | Todos los recursos | Control total |

### 10.2 DFS Namespace

Para que los usuarios accedan con una ruta estable independientemente del servidor:

```text
\\andes.local\Datos\Ventas
\\andes.local\Datos\Administracion
\\andes.local\Datos\Operaciones
```

El namespace se publica en `SRV-FS01` y `SRV-FS02`; la réplica DFS mantiene los datos en ambas sedes. La ruta no cambia si un servidor se reemplaza.

### 10.3 Cuotas y enumeración

```powershell
Install-WindowsFeature FS-Resource-Manager -IncludeManagementTools

New-FsrmQuota -Path "D:\Datos\Ventas" -Size 50GB -SoftLimit
New-FsrmQuota -Path "D:\Datos\Administracion" -Size 30GB -SoftLimit

Set-SmbShare -Name "Ventas" -FolderEnumerationMode AccessBased -Force
Get-FsrmQuota
Get-SmbShare -Name "Ventas" | Select-Object Name, FolderEnumerationMode
```

Las cuotas se monitorean y se avisa al área antes de llegar al límite. La enumeración basada en acceso evita mostrar carpetas sin permiso.

## 11. Impresoras

| Cola | Modelo | Ubicación | VLAN |
|---|---|---|---|
| `PRN-LIMA-VENTAS` | Multifunción A3 | Lima, piso 2 | 70 |
| `PRN-LIMA-ADMIN` | Multifunción A4 | Lima, piso 1 | 70 |
| `PRN-LIMA-GERENCIA` | Láser color | Lima, piso 3 | 70 |
| `PRN-AQP-OPERACIONES` | Multifunción A3 | Arequipa | 70 local |

```powershell
Install-WindowsFeature Print-Server -IncludeManagementTools

Add-PrinterPort -Name "IP_192.168.70.20" -PrinterHostAddress "192.168.70.20"
Add-PrinterDriver -Name "HP Universal Printing PCL 6"
Add-Printer -Name "PRN-LIMA-VENTAS" -DriverName "HP Universal Printing PCL 6" `
  -PortName "IP_192.168.70.20" -Shared -ShareName "PRN-Ventas" `
  -Published

Set-Printer -Name "PRN-LIMA-VENTAS" -Location "Lima - Ventas" `
  -Comment "Multifunción de Ventas"

Get-Printer | Select-Object Name, DriverName, PortName, Shared, Published
```

El despliegue a usuarios se hace por GPO con **Printers** en preferencias. Para impresión segura, se configura liberación por PIN o tarjeta según el modelo.

## 12. Respaldo

### 12.1 Política 3-2-1

| Copia | Destino | Medio | Retención |
|---|---|---|---|
| 1 | Repositorio Veeam en `SRV-BKP01` | Disco local | 30 días |
| 2 | NAS de la sede | NAS distinto | 12 meses |
| 3 | Nube inmutable | Azure Blob o Backblaze B2 | 3 años |
| M365 | Herramienta de respaldo licenciada | Nube | 1 año |

### 12.2 RTO y RPO

| Servicio | RTO | RPO | Respaldo |
|---|---|---|---|
| AD DS / DNS | 2 h | 24 h | Estado del sistema diario |
| Archivos | 4 h | 4 h | Veeam cada 4 h |
| ERP | 4 h | 1 h | VM cada hora |
| Correo M365 | 8 h | 24 h | Respaldo M365 diario |
| Estaciones | 1 día | 1 día | OneDrive y configuración |

### 12.3 Configuración

1. Instalar Veeam Backup & Replication en `SRV-BKP01`.
2. Agregar los hosts Hyper-V y las VM.
3. Crear un repositorio local y uno en el NAS.
4. Configurar un job diario de VM y uno de archivos cada 4 horas.
5. Configurar copia a la nube con inmutabilidad.
6. Activar verificación de integridad y notificaciones.
7. Probar restauración de una VM y de un archivo cada trimestre.

```powershell
# Módulo de Veeam; ejecutar en el servidor de respaldo
Import-Module Veeam.Backup.PowerShell
Get-VBRJob | Select-Object Name, Type, Enabled, LastRun, LastResult
Get-VBRBackup | Select-Object Name, CreationTime, Repository
```

La restauración se prueba en una red aislada. Una copia que nunca se restauró es una hipótesis, no un respaldo.

## 13. Puertos y servicios

| Servicio | Puerto | Protocolo | Origen |
|---|---|---|---|
| DNS | 53 | UDP/TCP | Usuarios y servidores |
| DHCP | 67/68 | UDP | VLAN de usuarios |
| Kerberos | 88 | TCP/UDP | Usuarios |
| LDAP | 389 | TCP | Usuarios y aplicaciones |
| LDAPS | 636 | TCP | Usuarios y aplicaciones |
| SMB | 445 | TCP | Usuarios |
| RDP | 3389 | TCP | Solo gestión |
| WinRM | 5985/5986 | TCP | Solo gestión |
| HTTPS | 443 | TCP | Usuarios e Internet |
| SMTP | 587 | TCP | Aplicaciones |
| SNMP | 161 | UDP | Monitoreo |
| NTP | 123 | UDP | Servidores |

## 14. Validación de la arquitectura

```powershell
# Red y VLAN
Get-NetIPConfiguration
Test-NetConnection -ComputerName 192.168.30.10 -Port 389
Test-NetConnection -ComputerName 192.168.23.10 -Port 53

# AD y replicación
Get-ADDomainController -Filter * | Select-Object Name, Site, IPv4Address
repadmin /replsummary
dcdiag /v

# DHCP
Get-DhcpServerv4Scope
Get-DhcpServerv4Failover
Get-DhcpServerv4Lease -ScopeId 192.168.20.0

# Recursos
Get-SmbShare
Get-DfsnRoot
Get-Printer

# M365
Get-MgUser -UserId "lramirez@andes.com.pe" | Select-Object DisplayName, AccountEnabled
Get-MgSubscribedSku | Select-Object SkuPartNumber, ConsumedUnits
```

La validación completa, las pruebas de seguridad y el respaldo se detallan en [02-operacion-seguridad-respaldo.md](02-operacion-seguridad-respaldo.md).

## 15. Diagnóstico

| Síntoma | Causa probable | Solución |
|---|---|---|
| Sucursal sin DC | VPN caída o DNS malo | Revisar túnel y `Resolve-DnsName` |
| Usuario sin IP en Arequipa | Relay mal configurado | Apuntar helper a 192.168.30.10 |
| No hay routing entre VLAN | `ip routing` deshabilitado | Activar routing y revisar gateways |
| Replicación lenta | Programación o WAN | Ajustar horario y ancho de banda |
| DFS no replica | Permisos o conflicto | `Get-DfsrMembership`, logs DFSR |
| M365 no sincroniza | Entra Connect detenido | Revisar servicio y scheduler |
| Licencia no aplica | SKU o grupo incorrecto | Validar `Get-MgSubscribedSku` |
| Impresora no imprime | VLAN, IP o cola | `Test-NetConnection`, reinstalar cola |
| Respaldo falla | Espacio o credenciales | Revisar Veeam y repositorio |
| Host sin red | Teaming o switch | Revisar adaptadores y VLAN trunk |

## 16. Seguridad y reversión

- Las VLAN de invitados no tienen ruta a las redes internas.
- El acceso de gestión se limita a la VLAN 40 y a un jump host.
- Los servidores no tienen salida directa a Internet salvo actualizaciones aprobadas.
- Las contraseñas y secretos se guardan en un gestor corporativo.
- Los cambios de VLAN, VPN y firewall se hacen en ventana y con respaldo de configuración.
- La reversión de un cambio de red incluye guardar la configuración anterior y probar la conectividad desde cada VLAN.

## 17. Referencias

- [VLANs y trunking](https://www.cisco.com/c/en/us/support/docs/lan-switching/vlan/40966-vlan.html) — Cisco. Consultado: 2026-12-11.
- [IPsec](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/netsh-ipsec) — Microsoft Learn. Consultado: 2026-12-11.
- [Active Directory Sites and Services](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/active-directory-domain-servicesplan/designing-the-site-topology) — Microsoft Learn. Consultado: 2026-12-11.
- [Entra Connect](https://learn.microsoft.com/entra/identity/hybrid/connect/whatis-azure-ad-connect) — Microsoft Learn. Consultado: 2026-12-11.
- [Microsoft Graph PowerShell](https://learn.microsoft.com/powershell/microsoftgraph/) — Microsoft Learn. Consultado: 2026-12-11.
- [DFS Namespaces](https://learn.microsoft.com/windows-server/storage/dfs-namespaces/dfs-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [Print Server](https://learn.microsoft.com/en-us/troubleshoot/windows-server/printing/printing-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [Veeam Backup & Replication](https://helpcenter.veeam.com/docs/vbr/qsg/about_vbr.html) — Veeam. Consultado: 2026-12-11.

## 18. Documento siguiente

Continuar con [Operación, seguridad y respaldo](02-operacion-seguridad-respaldo.md).
