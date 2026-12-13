# 01 — Arquitectura e instalación de la infraestructura

Este documento construye el laboratorio desde el hardware anfitrión hasta los dos servidores listos para promover el dominio. El orden importa: primero la red virtual y el NAT, después las máquinas virtuales, luego el sistema operativo, la red fija, las actualizaciones y la administración remota.

## 1. Objetivo

Disponer de un host Hyper-V con un switch interno `LAN-Andes`, salida a Internet mediante NAT y dos VM:

| Servidor | Rol previsto | vCPU | RAM | Disco |
|---|---|---|---|---|
| `SRV-DC01` | AD DS, DNS, DHCP | 2 | 4 GB | 80 GB |
| `SRV-FS01` | Archivos, impresoras, datos | 2 | 4 GB | 80 GB sistema + 200 GB datos |

Al finalizar, ambos equipos deben tener nombre definitivo, IP estática, hora correcta, actualizaciones aplicadas, RDP y WinRM habilitados, y conectividad entre sí y con Internet.

## 2. Requisitos del host

| Recurso | Mínimo del laboratorio | Recomendado |
|---|---|---|
| CPU | 4 núcleos con VT-x/AMD-V y SLAT | 8 núcleos |
| RAM | 16 GB | 32 GB |
| Disco libre | 200 GB SSD | 500 GB SSD |
| Sistema operativo | Windows 11 Pro/Enterprise o Windows Server | Windows 11 Pro 24H2 |
| Red | Adaptador físico con Internet | Red cableada estable |
| Software | Hyper-V, PowerShell, cliente RDP | Windows Admin Center opcional |

Con 16 GB, el host queda con aproximadamente 8 GB para el sistema anfitrión y las dos VM. Cerrar aplicaciones pesadas antes de encender ambas. Con 32 GB el laboratorio es cómodo y permite añadir una tercera VM de cliente.

### 2.1 Comprobaciones previas

```powershell
# Virtualización habilitada en firmware
Get-ComputerInfo -Property HyperVRequirementVirtualizationFirmwareEnabled,
                         HyperVRequirementSecondLevelAddressTranslation,
                         HyperVRequirementVMMonitorModeExtensions

# Edición y memoria del host
Get-ComputerInfo | Select-Object WindowsProductName, CsTotalPhysicalMemory, OsBuildNumber

# Espacio libre
Get-Volume | Where-Object DriveLetter -in "C","D" |
  Select-Object DriveLetter, FileSystemLabel, @{N="LibreGB";E={[math]::Round($_.SizeRemaining/1GB,1)}}
```

Si la virtualización está deshabilitada, se activa en el firmware (Intel VT-x, AMD-V, SVM o IOMMU). No se debe intentar instalar Hyper-V sin ella.

## 3. Instalación de Hyper-V

```powershell
# Habilitar el rol completo; requiere reinicio
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All -All -NoRestart

# Reiniciar el host
Restart-Computer

# Verificar el servicio y los switches existentes
Get-Service vmms | Select-Object Name, Status, StartType
Get-VMSwitch | Select-Object Name, SwitchType, NetAdapterInterfaceDescription
```

Hyper-V crea el switch `Default Switch` con NAT automático, pero su rango y su puerta de enlace pueden cambiar tras reinicios. Para un laboratorio reproducible se crea un switch interno con NAT propio.

## 4. Red virtual y NAT

```powershell
$switchName = "LAN-Andes"

# Crear switch interno
New-VMSwitch -Name $switchName -SwitchType Internal

# Asignar la puerta de enlace del laboratorio al adaptador virtual del host
$adapter = Get-NetAdapter | Where-Object Name -like "vEthernet ($switchName)*"
New-NetIPAddress -InterfaceIndex $adapter.ifIndex `
  -IPAddress 192.168.10.1 -PrefixLength 24

# Crear NAT para salida a Internet
New-NetNat -Name "NAT-Andes" -InternalIPInterfaceAddressPrefix "192.168.10.0/24"

# Verificación
Get-NetNat | Select-Object Name, InternalIPInterfaceAddressPrefix, Active
Get-NetIPAddress -InterfaceIndex $adapter.ifIndex |
  Select-Object InterfaceAlias, IPAddress, PrefixLength
```

**Cómo funciona:** las VM envían el tráfico a `192.168.10.1`; el host traduce las direcciones al adaptador físico mediante NAT. Las VM pueden salir a Internet, pero los equipos externos no pueden iniciar conexiones hacia ellas. Es adecuado para un laboratorio y no para producción.

**Advertencia:** si ya existe otro NAT con el mismo prefijo, `New-NetNat` falla. Consultar `Get-NetNat` y eliminar solo el NAT del laboratorio con `Remove-NetNat -Name "NAT-Andes"` cuando se desmonte el entorno.

## 5. Creación de las máquinas virtuales

### 5.1 Carpetas y discos

```powershell
$base = "D:\Hyper-V\Andes"
New-Item -ItemType Directory -Path "$base\SRV-DC01", "$base\SRV-FS01" -Force

# Discos del sistema
New-VHD -Path "$base\SRV-DC01\SRV-DC01.vhdx" -SizeBytes 80GB -Dynamic
New-VHD -Path "$base\SRV-FS01\SRV-FS01.vhdx" -SizeBytes 80GB -Dynamic

# Disco de datos del servidor de archivos
New-VHD -Path "$base\SRV-FS01\SRV-FS01-Datos.vhdx" -SizeBytes 200GB -Dynamic
```

### 5.2 SRV-DC01

```powershell
New-VM -Name "SRV-DC01" -Generation 2 -MemoryStartupBytes 4GB `
  -VHDPath "$base\SRV-DC01\SRV-DC01.vhdx" -SwitchName "LAN-Andes" `
  -Path "$base\SRV-DC01"

Set-VMProcessor -VMName "SRV-DC01" -Count 2
Set-VMMemory -VMName "SRV-DC01" -StartupBytes 4GB -DynamicMemoryEnabled $false
Set-VMFirmware -VMName "SRV-DC01" -EnableSecureBoot On
Add-VMDvdDrive -VMName "SRV-DC01" -Path "D:\ISO\WindowsServer2022.iso"
Set-VMFirmware -VMName "SRV-DC01" -FirstBootDevice (Get-VMDvdDrive -VMName "SRV-DC01")
Start-VM -VMName "SRV-DC01"
```

### 5.3 SRV-FS01

```powershell
New-VM -Name "SRV-FS01" -Generation 2 -MemoryStartupBytes 4GB `
  -VHDPath "$base\SRV-FS01\SRV-FS01.vhdx" -SwitchName "LAN-Andes" `
  -Path "$base\SRV-FS01"

Set-VMProcessor -VMName "SRV-FS01" -Count 2
Set-VMMemory -VMName "SRV-FS01" -StartupBytes 4GB -DynamicMemoryEnabled $false
Set-VMFirmware -VMName "SRV-FS01" -EnableSecureBoot On
Add-VMHardDiskDrive -VMName "SRV-FS01" -Path "$base\SRV-FS01\SRV-FS01-Datos.vhdx"
Add-VMDvdDrive -VMName "SRV-FS01" -Path "D:\ISO\WindowsServer2022.iso"
Set-VMFirmware -VMName "SRV-FS01" -FirstBootDevice (Get-VMDvdDrive -VMName "SRV-FS01")
Start-VM -VMName "SRV-FS01"
```

### 5.4 Verificación de las VM

```powershell
Get-VM | Select-Object Name, State, Generation, ProcessorCount,
  @{N="RAM_GB";E={[math]::Round($_.MemoryStartup/1GB,1)}},
  @{N="Uptime";E={$_.Uptime}}

Get-VMNetworkAdapter -VMName "SRV-DC01" | Select-Object VMName, SwitchName, Status
```

Si la VM no arranca desde el DVD, comprobar el orden de arranque y que la ISO esté montada. En Generation 2 no se puede usar un disco MBR para arrancar; Windows Server instala GPT.

## 6. Instalación de Windows Server

Se usa **Windows Server 2022 Standard (Experiencia de escritorio)**, edición de evaluación de 180 días o licencia corporativa. Windows Server 2025 es válido si el laboratorio lo adopta; los cmdlets de AD DS y DNS son equivalentes para este alcance.

### 6.1 Pasos en la consola de la VM

1. Abrir la consola: `vmconnect.exe localhost "SRV-DC01"`.
2. Seleccionar idioma, formato de hora y teclado (Español, Perú).
3. Elegir "Instalar ahora" e introducir la clave o seleccionar la edición de evaluación.
4. Seleccionar **Windows Server 2022 Standard (Experiencia de escritorio)**. La opción Server Core no se usa en este laboratorio porque se requiere interfaz para algunas validaciones.
5. Aceptar los términos y elegir "Personalizada: instalar solo Windows".
6. Seleccionar el disco de 80 GB sin asignar y continuar.
7. Esperar la instalación; la VM se reinicia varias veces.
8. Definir la contraseña del administrador local con al menos 12 caracteres y complejidad.
9. Iniciar sesión.

Repetir el procedimiento en `SRV-FS01`.

### 6.2 Configuración inicial con `sconfig`

```cmd
sconfig
```

Opciones útiles:

| Opción | Acción |
|---|---|
| 1 | Cambiar nombre del equipo y unirse a un dominio |
| 2 | Configurar red (IP, máscara, gateway, DNS) |
| 5 | Configurar actualizaciones |
| 8 | Ver configuración de red |
| 9 | Fecha y hora |
| 12 | Cerrar sesión |
| 13 | Reiniciar |
| 14 | Apagar |

También se puede configurar todo por PowerShell. Se recomienda PowerShell para dejar registro de los comandos.

## 7. Configuración de SRV-DC01

### 7.1 Nombre, IP y hora

```powershell
Rename-Computer -NewName "SRV-DC01" -Restart
```

Después del reinicio:

```powershell
# IP fija
New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 192.168.10.10 `
  -PrefixLength 24 -DefaultGateway 192.168.10.1

# DNS temporal para actualizaciones; después de promover el dominio se cambia a 127.0.0.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 1.1.1.1

# Zona horaria de Perú
Set-TimeZone -Id "SA Pacific Standard Time"

# Verificación
Get-NetIPConfiguration | Select-Object InterfaceAlias, IPv4Address, IPv4DefaultGateway, DNSServer
Test-NetConnection -ComputerName 1.1.1.1 -Port 443
```

**Importante:** un controlador de dominio nunca debe usar un DNS público como resolver principal después de la promoción. Durante la instalación se usa un DNS temporal para descargar actualizaciones; al promover AD DS se configura `127.0.0.1` o la IP del propio DC.

### 7.2 Actualizaciones

```powershell
Install-Module PSWindowsUpdate -Scope AllUsers -Force
Import-Module PSWindowsUpdate
Get-WindowsUpdate -MicrosoftUpdate
Install-WindowsUpdate -MicrosoftUpdate -AcceptAll -AutoReboot
```

Repetir hasta que no existan actualizaciones críticas pendientes. Verificar:

```powershell
Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 10
Get-ComputerInfo | Select-Object OsName, OsVersion, OsBuildNumber
```

### 7.3 Administración remota

```powershell
# RDP
Set-ItemProperty -Path "HKLM:\System\CurrentControlSet\Control\Terminal Server" `
  -Name "fDenyTSConnections" -Value 0
Enable-NetFirewallRule -Name "RemoteDesktop-UserMode-In-TCP"

# WinRM
Enable-PSRemoting -Force

# Firewall activo en todos los perfiles
Set-NetFirewallProfile -Profile Domain, Private, Public -Enabled True

# Regla de ICMP para diagnóstico del laboratorio
New-NetFirewallRule -DisplayName "ICMPv4 - Laboratorio Andes" `
  -Protocol ICMPv4 -IcmpType 8 -Direction Inbound -Action Allow

# Verificación
Get-NetFirewallProfile | Select-Object Name, Enabled
Get-NetFirewallRule -Name "RemoteDesktop-UserMode-In-TCP" | Select-Object DisplayName, Enabled
Test-WSMan -ComputerName localhost
```

### 7.4 Integración con Hyper-V

```powershell
Get-VMIntegrationService -VMName "SRV-DC01" |
  Select-Object Name, Enabled, PrimaryStatusDescription

# Asegurar que el adaptador esté conectado al switch correcto
Get-VMNetworkAdapter -VMName "SRV-DC01" | Select-Object Name, SwitchName, Status
```

Los servicios de integración permiten apagado ordenado, sincronización de hora y copia de archivos. La sincronización de hora del host es útil en el laboratorio; en producción, el DC debe sincronizarse con una fuente NTP confiable.

## 8. Configuración de SRV-FS01

```powershell
Rename-Computer -NewName "SRV-FS01" -Restart
```

Después del reinicio:

```powershell
New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 192.168.10.11 `
  -PrefixLength 24 -DefaultGateway 192.168.10.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 192.168.10.10
Set-TimeZone -Id "SA Pacific Standard Time"

# Actualizaciones
Install-Module PSWindowsUpdate -Scope AllUsers -Force
Import-Module PSWindowsUpdate
Install-WindowsUpdate -MicrosoftUpdate -AcceptAll -AutoReboot

# Administración remota
Set-ItemProperty -Path "HKLM:\System\CurrentControlSet\Control\Terminal Server" `
  -Name "fDenyTSConnections" -Value 0
Enable-NetFirewallRule -Name "RemoteDesktop-UserMode-In-TCP"
Enable-PSRemoting -Force
Set-NetFirewallProfile -Profile Domain, Private, Public -Enabled True
```

En este punto, `SRV-FS01` todavía no puede resolver `andes.local` porque el dominio no existe. Se deja preparado y se une después de promover el DC. El DNS `192.168.10.10` responderá cuando AD DS y DNS estén operativos.

### 8.1 Preparar el disco de datos

```powershell
Get-Disk | Select-Object Number, FriendlyName, PartitionStyle, Size, OperationalStatus

# Inicializar y formatear el disco de 200 GB (verificar el número correcto)
Initialize-Disk -Number 1 -PartitionStyle GPT
New-Partition -DiskNumber 1 -UseMaximumSize -AssignDriveLetter |
  Format-Volume -FileSystem NTFS -NewFileSystemLabel "Datos" -Confirm:$false

Get-Volume | Where-Object FileSystemLabel -eq "Datos" |
  Select-Object DriveLetter, FileSystemLabel, Size, SizeRemaining
```

**Advertencia:** `Initialize-Disk` borra la estructura de particiones del disco seleccionado. Confirmar el número con `Get-Disk` y no usar el disco del sistema.

## 9. Conectividad entre servidores

Antes de promover el dominio:

```powershell
# Desde SRV-DC01
Test-NetConnection -ComputerName 192.168.10.11 -Port 445
ping 192.168.10.11

# Desde SRV-FS01
Test-NetConnection -ComputerName 192.168.10.10 -Port 3389
ping 192.168.10.10

# Salida a Internet desde ambas VM
Test-NetConnection -ComputerName 1.1.1.1 -Port 443
```

Si falla la comunicación:

| Comprobación | Comando |
|---|---|
| Switch conectado | `Get-VMNetworkAdapter -VMName SRV-DC01` |
| IP y gateway | `Get-NetIPConfiguration` |
| NAT activo | `Get-NetNat` |
| Firewall | `Get-NetFirewallProfile` |
| ICMP permitido | Regla `ICMPv4 - Laboratorio Andes` |

## 10. Checkpoints y respaldo

```powershell
# Antes de promover el dominio
Checkpoint-VM -Name "SRV-DC01" -SnapshotName "Pre-ADDS"
Checkpoint-VM -Name "SRV-FS01" -SnapshotName "Pre-Dominio"
Get-VMSnapshot -VMName "SRV-DC01" | Select-Object Name, CreationTime
```

**Advertencia:** un checkpoint no es un respaldo. Revertir un controlador de dominio a un estado anterior puede provocar rollback de USN y errores de replicación. En un laboratorio con un solo DC es aceptable para practicar; en producción se usa respaldo del estado del sistema y se siguen los procedimientos de recuperación de AD.

Cuando el dominio esté operativo, el respaldo se hará con Windows Server Backup y se documentará la restauración.

## 11. Diagnóstico de instalación

| Problema | Causa probable | Solución |
|---|---|---|
| La VM no arranca del DVD | Orden de arranque o ISO no montada | `Set-VMFirmware -FirstBootDevice` y verificar la ruta |
| "No se encuentra ningún disco" | Controlador de almacenamiento | Usar disco VHDX conectado a SCSI y cargar driver si aplica |
| No hay red en la VM | Switch desconectado | `Connect-VMNetworkAdapter -VMName ... -SwitchName "LAN-Andes"` |
| No hay Internet | NAT ausente o prefijo incorrecto | `Get-NetNat`, recrear NAT |
| La IP no se aplica | Adaptador con nombre distinto | `Get-NetAdapter` y usar el alias correcto |
| Windows Update falla | DNS sin resolución | Configurar DNS temporal y probar `Resolve-DnsName` |
| RDP no conecta | Firewall o servicio deshabilitado | Verificar regla y `fDenyTSConnections` |
| WinRM rechaza | Servicio detenido o firewall | `Enable-PSRemoting -Force`, `Test-WSMan` |
| Hora incorrecta | Zona horaria o integración | `Set-TimeZone`, `w32tm /resync` |
| El disco de datos no aparece | VHDX no conectado o disco sin inicializar | `Get-Disk`, `Initialize-Disk` |

## 12. Reversión

| Cambio | Reversión |
|---|---|
| Switch NAT | `Remove-NetNat -Name "NAT-Andes"` y `Remove-VMSwitch -Name "LAN-Andes"` |
| VM creada | `Stop-VM` y `Remove-VM -Name ... -Force`; borrar VHDX con autorización |
| Disco de datos formateado | Restaurar desde respaldo; no hay recuperación si no existe copia |
| Configuración de red | `Remove-NetIPAddress` y volver a DHCP con `Set-NetIPInterface -Dhcp Enabled` |
| Checkpoint | `Restore-VMSnapshot` solo en laboratorio y con la VM apagada |

Toda eliminación de VM o disco requiere autorización y confirmación de que no contiene el único respaldo de la información.

## 13. Checklist de esta fase

- [ ] Virtualización habilitada y Hyper-V instalado.
- [ ] Switch `LAN-Andes` y NAT `192.168.10.0/24` operativos.
- [ ] VM `SRV-DC01` creada con 2 vCPU, 4 GB y 80 GB.
- [ ] VM `SRV-FS01` creada con 2 vCPU, 4 GB, 80 GB y disco de datos de 200 GB.
- [ ] Windows Server 2022 Standard instalado en ambas VM.
- [ ] Nombres definitivos y zona horaria configurados.
- [ ] IP fija `.10` y `.11` con gateway `.1`.
- [ ] Actualizaciones aplicadas hasta quedar al día.
- [ ] RDP, WinRM y firewall configurados.
- [ ] Conectividad entre VM y salida a Internet verificadas.
- [ ] Disco `Datos` inicializado y formateado en `SRV-FS01`.
- [ ] Checkpoints previos a la promoción creados.

## 14. Referencias

- [Hyper-V en Windows Server](https://learn.microsoft.com/windows-server/virtualization/hyper-v/hyper-v-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [Crear un switch virtual](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/get-started/create-a-virtual-switch-for-hyper-v-virtual-machines) — Microsoft Learn. Consultado: 2026-12-11.
- [NAT con Hyper-V](https://learn.microsoft.com/virtualization/hyper-v-on-windows/user-guide/setup-nat-network) — Microsoft Learn. Consultado: 2026-12-11.
- [Instalación de Windows Server](https://learn.microsoft.com/windows-server/get-started/install-windows-server) — Microsoft Learn. Consultado: 2026-12-11.
- [Windows Server Evaluation Center](https://www.microsoft.com/evalcenter/evaluate-windows-server-2022) — Microsoft. Consultado: 2026-12-11.
- [SConfig](https://learn.microsoft.com/windows-server/administration/server-core/server-core-sconfig) — Microsoft Learn. Consultado: 2026-12-11.
- [PowerShell Remoting](https://learn.microsoft.com/powershell/scripting/learn/ps101/08-powershell-remoting) — Microsoft Learn. Consultado: 2026-12-11.

## 15. Documento siguiente

Continuar con [Active Directory, DNS, DHCP y GPO](02-active-directory-dns-dhcp-gpo.md).
