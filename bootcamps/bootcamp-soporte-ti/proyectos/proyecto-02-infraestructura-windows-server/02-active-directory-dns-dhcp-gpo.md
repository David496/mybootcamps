# 02 — Active Directory, DNS, DHCP y GPO

Este documento convierte dos servidores independientes en un dominio operativo. Se promueve `SRV-DC01`, se configuran DNS y DHCP, se diseña la estructura de OU, se crean usuarios y grupos, se une un cliente Windows 11, se aplican GPO y se publican carpetas compartidas con permisos coherentes.

## 1. Resultado esperado

| Elemento | Valor |
|---|---|
| Dominio | `andes.local` |
| NetBIOS | `ANDES` |
| Controlador de dominio | `SRV-DC01.andes.local` (192.168.10.10) |
| Servidor de archivos | `SRV-FS01.andes.local` (192.168.10.11) |
| Zona DNS | `andes.local`, integrada en AD |
| Ámbito DHCP | 192.168.10.100–192.168.10.200 |
| Cliente de prueba | `WS-VENTAS-01`, Windows 11 Pro |
| Usuarios de prueba | `lramirez` (Ventas), `jrios` (Administración) |
| GPO base | `WS11-Baseline-Seguridad` |

## 2. Instalación de AD DS

### 2.1 Requisitos

- `SRV-DC01` con IP fija `192.168.10.10`, gateway `192.168.10.1`.
- DNS temporal funcional para descargar actualizaciones.
- Contraseña de DSRM (Directory Services Restore Mode) robusta y custodiada.
- Hora del sistema correcta; la desviación de reloj rompe Kerberos.
- Checkpoint o respaldo previo a la promoción.

### 2.2 Instalar el rol

```powershell
# Instalar AD DS y las herramientas de administración
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools

# Verificar la instalación
Get-WindowsFeature -Name AD-Domain-Services | Select-Object Name, InstallState
```

### 2.3 Promover el bosque

```powershell
# Solicitar la contraseña de DSRM sin mostrarla en pantalla
$dsrm = Read-Host "Contraseña de DSRM" -AsSecureString

# Crear un bosque nuevo con DNS integrado
Install-ADDSForest `
  -DomainName "andes.local" `
  -DomainNetbiosName "ANDES" `
  -InstallDns `
  -CreateDnsDelegation:$false `
  -SafeModeAdministratorPassword $dsrm `
  -Force
```

El servidor se reinicia automáticamente. Al volver, iniciar sesión como `ANDES\Administrator`. La promoción crea el dominio, la zona DNS integrada, el sitio predeterminado y las políticas de dominio.

### 2.4 Verificar el dominio

```powershell
Get-ADDomain | Select-Object DNSRoot, NetBIOSName, DomainMode, DistinguishedName, PDCEmulator
Get-ADForest | Select-Object Name, ForestMode, RootDomain, GlobalCatalogs
Get-Service NTDS, DNS | Select-Object Name, Status, StartType
Get-ADDomainController -Filter * | Select-Object Name, IPv4Address, Enabled, IsGlobalCatalog
```

Todos los servicios deben estar `Running` y el DC debe aparecer habilitado y como catálogo global.

### 2.5 Ajustar DNS del controlador

```powershell
# El DC debe resolver contra sí mismo; quitar el DNS público temporal
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 127.0.0.1
Get-DnsClientServerAddress -InterfaceAlias "Ethernet" -AddressFamily IPv4
Resolve-DnsName andes.local -Type A
Resolve-DnsName srv-dc01.andes.local -Type A
```

Si `Resolve-DnsName` falla, revisar que el servicio DNS esté iniciado y que la zona `andes.local` exista.

## 3. Configuración de DNS

### 3.1 Zonas y reenviadores

```powershell
# Zona directa integrada en AD (creada por la promoción; se valida)
Get-DnsServerZone | Select-Object ZoneName, ZoneType, IsReverseLookupZone, IsDsIntegrated

# Zona inversa para 192.168.10.0/24
Add-DnsServerPrimaryZone -NetworkId "192.168.10.0/24" -ReplicationScope "Domain"

# Reenviadores para nombres de Internet (usar los aprobados por la organización)
Set-DnsServerForwarder -IPAddress "1.1.1.1", "8.8.8.8"
Get-DnsServerForwarder

# Habilitar limpieza de registros obsoletos
Set-DnsServerScavenging -ScavengingState $true -ApplyOnAllZones
Get-DnsServerScavenging
```

**Advertencia:** los reenviadores públicos son aceptables en un laboratorio. En producción se usan los resolvers corporativos aprobados por seguridad, y se filtran las consultas salientes.

### 3.2 Registros y verificación

```powershell
# Registros de host del DC y del servidor de archivos
Get-DnsServerResourceRecord -ZoneName "andes.local" -RRType A |
  Select-Object HostName, RecordType, RecordData

# Registros de servicio de AD
Get-DnsServerResourceRecord -ZoneName "andes.local" -RRType SRV |
  Where-Object HostName -like "_ldap*" |
  Select-Object HostName, RecordData

# Resolución directa e inversa
Resolve-DnsName srv-dc01.andes.local
Resolve-DnsName 192.168.10.10
Resolve-DnsName srv-fs01.andes.local
```

La zona inversa debe devolver `srv-dc01.andes.local` para `192.168.10.10`. Si el registro PTR no aparece, el cliente puede seguir funcionando, pero los registros de auditoría y algunas aplicaciones pierden trazabilidad.

### 3.3 Registro del servidor de archivos

`SRV-FS01` se registra en DNS al unirse al dominio. Antes de unirlo, se puede crear un registro A provisional o confiar en el registro dinámico seguro. Verificar después de la unión:

```powershell
Resolve-DnsName srv-fs01.andes.local
Get-DnsServerResourceRecord -ZoneName "andes.local" -Name "srv-fs01" -RRType A
```

## 4. Instalación y configuración de DHCP

### 4.1 Requisitos

- `SRV-DC01` con IP estática.
- Rol DHCP instalado y autorizado en AD.
- Rango de direcciones reservado por el administrador de red.
- Exclusiones y reservas documentadas.

### 4.2 Instalar el rol

```powershell
Install-WindowsFeature -Name DHCP -IncludeManagementTools
Set-Service DHCPServer -StartupType Automatic
Start-Service DHCPServer

# Autorizar el servidor en Active Directory
Add-DhcpServerInDC -DnsName "srv-dc01.andes.local" -IPAddress 192.168.10.10
Get-DhcpServerInDC
```

La autorización evita que un servidor DHCP no aprobado entregue direcciones en el dominio. Si el comando falla, verificar que el servicio esté iniciado y que la cuenta tenga permisos de administrador del dominio.

### 4.3 Crear el ámbito

```powershell
$scopeId = "192.168.10.0"

Add-DhcpServerv4Scope `
  -Name "Clientes LAN Andes" `
  -StartRange "192.168.10.100" `
  -EndRange "192.168.10.200" `
  -SubnetMask "255.255.255.0" `
  -LeaseDuration "8.00:00:00" `
  -State Active

# Opciones del ámbito: gateway, DNS y sufijo de dominio
Set-DhcpServerv4OptionValue -ScopeId $scopeId `
  -Router "192.168.10.1" `
  -DnsServer "192.168.10.10" `
  -DnsDomain "andes.local"

# Verificación
Get-DhcpServerv4Scope | Select-Object ScopeId, Name, StartRange, EndRange, State
Get-DhcpServerv4OptionValue -ScopeId $scopeId |
  Select-Object OptionId, Name, Value
```

### 4.4 Reservas

Las reservas se usan para equipos que deben conservar la misma IP sin configuración manual: impresoras, estaciones de recepción, equipos de laboratorio y dispositivos de monitoreo.

```powershell
Add-DhcpServerv4Reservation -ScopeId $scopeId `
  -IPAddress "192.168.10.150" `
  -ClientId "A4-BB-6D-11-22-33" `
  -Description "Impresora Ventas" `
  -Name "PRN-Ventas"

Get-DhcpServerv4Reservation -ScopeId $scopeId |
  Select-Object IPAddress, ClientId, Name, Description
```

La MAC se obtiene con `Get-NetAdapter | Select-Object Name, MacAddress` en el dispositivo o desde la etiqueta del equipo. Una MAC mal copiada impide que la reserva se use.

### 4.5 Verificar la asignación

En el cliente Windows 11:

```powershell
ipconfig /release
ipconfig /renew
Get-NetIPConfiguration | Select-Object InterfaceAlias, IPv4Address, IPv4DefaultGateway, DNSServer
```

En el servidor:

```powershell
Get-DhcpServerv4Lease -ScopeId "192.168.10.0" |
  Select-Object IPAddress, ClientId, HostName, AddressState, LeaseExpiryTime
```

## 5. Estructura de unidades organizativas

```mermaid
flowchart TB
  ROOT["DC=andes,DC=local"]
  A["OU=Andes"]
  U["OU=Usuarios"]
  G["OU=Grupos"]
  E["OU=Equipos"]
  S["OU=Servicios"]
  UA["Administracion"]
  UV["Ventas"]
  US["Soporte"]
  UG["Gerencia"]
  EE["Estaciones"]
  ES["Servidores"]
  ROOT --> A
  A --> U
  A --> G
  A --> E
  A --> S
  U --> UA
  U --> UV
  U --> US
  U --> UG
  E --> EE
  E --> ES
```

### 5.1 Crear las OU

```powershell
$domainDN = "DC=andes,DC=local"

New-ADOrganizationalUnit -Name "Andes" -Path $domainDN `
  -ProtectedFromAccidentalDeletion $true

$base = "OU=Andes,$domainDN"

foreach ($ou in "Usuarios","Grupos","Equipos","Servicios") {
  New-ADOrganizationalUnit -Name $ou -Path $base `
    -ProtectedFromAccidentalDeletion $true
}

foreach ($area in "Administracion","Ventas","Soporte","Gerencia") {
  New-ADOrganizationalUnit -Name $area -Path "OU=Usuarios,$base" `
    -ProtectedFromAccidentalDeletion $true
}

foreach ($tipo in "Estaciones","Servidores") {
  New-ADOrganizationalUnit -Name $tipo -Path "OU=Equipos,$base" `
    -ProtectedFromAccidentalDeletion $true
}

Get-ADOrganizationalUnit -Filter * |
  Select-Object Name, DistinguishedName
```

La protección contra eliminación accidental evita borrar una OU con un clic. Para eliminar una OU de laboratorio, primero se quita la protección con `Set-ADOrganizationalUnit -Identity ... -ProtectedFromAccidentalDeletion $false`.

## 6. Usuarios y grupos

### 6.1 Convenciones

| Elemento | Convención | Ejemplo |
|---|---|---|
| SamAccountName | Inicial del nombre + apellido | `lramirez` |
| UPN | `samaccountname@andes.local` | `lramirez@andes.local` |
| Grupo global de área | `GG-<Área>` | `GG-Ventas` |
| Grupo local de recurso | `DL-<Recurso>-<Permiso>` | `DL-Ventas-Modificar` |
| Cuenta administrativa | `adm-<usuario>` | `adm-soporte` |
| Estación | `WS-<Área>-NN` | `WS-VENTAS-01` |
| Servidor | `SRV-<Rol>NN` | `SRV-DC01` |

### 6.2 Crear usuarios desde CSV

Archivo `C:\Soporte\usuarios.csv`:

```csv
Nombre,Apellido,SamAccountName,Area,Cargo
Lucia,Ramirez,lramirez,Ventas,Analista de Ventas
Jorge,Rios,jrios,Administracion,Asistente Administrativo
Ana,Torres,atorres,Soporte,Tecnica de Soporte
Carlos,Mendoza,cmendoza,Gerencia,Gerente General
```

```powershell
$tempPassword = Read-Host "Contraseña temporal para altas" -AsSecureString

Import-Csv "C:\Soporte\usuarios.csv" | ForEach-Object {
  $ou = "OU=$($_.Area),OU=Usuarios,OU=Andes,DC=andes,DC=local"
  New-ADUser `
    -Name "$($_.Nombre) $($_.Apellido)" `
    -GivenName $_.Nombre `
    -Surname $_.Apellido `
    -SamAccountName $_.SamAccountName `
    -UserPrincipalName "$($_.SamAccountName)@andes.local" `
    -Path $ou `
    -Department $_.Area `
    -Title $_.Cargo `
    -AccountPassword $tempPassword `
    -Enabled $true `
    -ChangePasswordAtLogon $true
}

Get-ADUser -Filter * -SearchBase "OU=Usuarios,OU=Andes,DC=andes,DC=local" |
  Select-Object Name, SamAccountName, DistinguishedName, Enabled
```

La contraseña temporal se comparte por un canal seguro y se obliga el cambio en el primer inicio. No se envía por correo sin cifrar ni se escribe en el repositorio.

### 6.3 Crear grupos y aplicar AGDLP

AGDLP significa cuentas (A) en grupos globales (G), grupos globales en grupos locales de dominio (DL) y permisos (P) asignados a los grupos locales. Este modelo simplifica la auditoría.

```powershell
$groupOU = "OU=Grupos,OU=Andes,DC=andes,DC=local"

# Grupos globales por área
foreach ($area in "Ventas","Administracion","Soporte","Gerencia") {
  New-ADGroup -Name "GG-$area" -SamAccountName "GG-$area" `
    -GroupScope Global -GroupCategory Security -Path $groupOU
}

# Grupos locales de recurso
$dlGroups = @(
  "DL-Ventas-Modificar",
  "DL-Ventas-Leer",
  "DL-Administracion-Modificar",
  "DL-Soporte-Modificar",
  "DL-Gerencia-Leer",
  "DL-TI-Administrar"
)
foreach ($g in $dlGroups) {
  New-ADGroup -Name $g -SamAccountName $g `
    -GroupScope DomainLocal -GroupCategory Security -Path $groupOU
}

# Miembros y anidamiento
Add-ADGroupMember -Identity "GG-Ventas" -Members "lramirez"
Add-ADGroupMember -Identity "GG-Administracion" -Members "jrios"
Add-ADGroupMember -Identity "GG-Soporte" -Members "atorres"
Add-ADGroupMember -Identity "GG-Gerencia" -Members "cmendoza"

Add-ADGroupMember -Identity "DL-Ventas-Modificar" -Members "GG-Ventas"
Add-ADGroupMember -Identity "DL-Ventas-Leer" -Members "GG-Gerencia"
Add-ADGroupMember -Identity "DL-Administracion-Modificar" -Members "GG-Administracion"
Add-ADGroupMember -Identity "DL-Soporte-Modificar" -Members "GG-Soporte"
Add-ADGroupMember -Identity "DL-Gerencia-Leer" -Members "GG-Gerencia"
Add-ADGroupMember -Identity "DL-TI-Administrar" -Members "GG-Soporte"

Get-ADGroupMember -Identity "DL-Ventas-Modificar" | Select-Object Name, objectClass
```

### 6.4 Política de contraseñas

```powershell
Set-ADDefaultDomainPasswordPolicy -Identity "andes.local" `
  -MinPasswordLength 12 `
  -PasswordHistoryCount 24 `
  -MaxPasswordAge "90.00:00:00" `
  -MinPasswordAge "1.00:00:00" `
  -ComplexityEnabled $true `
  -LockoutThreshold 5 `
  -LockoutDuration "00:30:00" `
  -LockoutObservationWindow "00:30:00" `
  -ReversibleEncryptionEnabled $false

Get-ADDefaultDomainPasswordPolicy
```

Para cuentas administrativas se recomienda una política de contraseñas de grano fino (Fine-Grained Password Policy) con mayor longitud y menor vigencia. Se crea con `New-ADFineGrainedPasswordPolicy` y se aplica a un grupo de administradores.

## 7. Unión del cliente Windows 11 al dominio

### 7.1 Preparar el cliente

```powershell
# DNS debe apuntar al DC
Set-DnsClientServerAddress -InterfaceAlias "Wi-Fi" -ServerAddresses 192.168.10.10
# Si usa cable, reemplazar "Wi-Fi" por "Ethernet"

Resolve-DnsName andes.local
Test-NetConnection -ComputerName 192.168.10.10 -Port 389
```

El cliente debe estar en la misma red o tener ruta al DC. En este laboratorio, la VM o el equipo físico debe usar el switch `LAN-Andes` o una red con ruta a `192.168.10.0/24`.

### 7.2 Unir el equipo

```powershell
$cred = Get-Credential -UserName "ANDES\Administrator" `
  -Message "Credenciales para unir el equipo al dominio"

Add-Computer -DomainName "andes.local" `
  -OUPath "OU=Estaciones,OU=Equipos,OU=Andes,DC=andes,DC=local" `
  -Credential $cred -Restart -Force
```

Para unir `SRV-FS01`:

```powershell
Add-Computer -DomainName "andes.local" `
  -OUPath "OU=Servidores,OU=Equipos,OU=Andes,DC=andes,DC=local" `
  -Credential (Get-Credential -UserName "ANDES\Administrator") -Restart -Force
```

### 7.3 Verificar

```powershell
whoami
nltest /dsgetdc:andes.local
Get-ComputerInfo | Select-Object CsDomain, CsDomainRole
gpupdate /force
gpresult /r
```

En el DC:

```powershell
Get-ADComputer -Filter * | Select-Object Name, DistinguishedName, Enabled
Get-ADComputer -Identity "WS-VENTAS-01" -Properties OperatingSystem, LastLogonDate |
  Select-Object Name, OperatingSystem, LastLogonDate, DistinguishedName
```

## 8. Políticas de grupo

### 8.1 Crear y enlazar la GPO base

```powershell
$gpoName = "WS11-Baseline-Seguridad"
$targetOU = "OU=Estaciones,OU=Equipos,OU=Andes,DC=andes,DC=local"

New-GPO -Name $gpoName -Comment "Bloqueo de pantalla, USB, firewall y actualizaciones"
New-GPLink -Name $gpoName -Target $targetOU -LinkEnabled Yes

Get-GPO -Name $gpoName | Select-Object DisplayName, GpoStatus, CreationTime, ModificationTime
Get-GPInheritance -Target $targetOU | Select-Object -ExpandProperty InheritedGpoLinks
```

### 8.2 Configurar bloqueo de pantalla y protector

```powershell
$gpo = "WS11-Baseline-Seguridad"
$desktop = "HKCU\Software\Policies\Microsoft\Windows\Control Panel\Desktop"

Set-GPRegistryValue -Name $gpo -Key $desktop -ValueName "ScreenSaveActive" -Type String -Value "1"
Set-GPRegistryValue -Name $gpo -Key $desktop -ValueName "ScreenSaverIsSecure" -Type String -Value "1"
Set-GPRegistryValue -Name $gpo -Key $desktop -ValueName "ScreenSaveTimeOut" -Type String -Value "600"
```

El bloqueo se produce a los 10 minutos de inactividad. En equipos de atención al público se puede reducir a 5 minutos.

### 8.3 Bloquear almacenamiento USB

```powershell
Set-GPRegistryValue -Name $gpo `
  -Key "HKLM\SYSTEM\CurrentControlSet\Services\USBSTOR" `
  -ValueName "Start" -Type DWord -Value 4
```

**Advertencia:** esta directiva impide el uso de discos USB extraíbles. No bloquea teclados, mouse ni impresoras USB. Aplicarla solo a OU autorizadas y probar antes en un equipo piloto.

### 8.4 Firewall y Defender

```powershell
$fw = "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall"
foreach ($profile in "DomainProfile","StandardProfile","PublicProfile") {
  Set-GPRegistryValue -Name $gpo -Key "$fw\$profile" `
    -ValueName "EnableFirewall" -Type DWord -Value 1
}

Set-GPRegistryValue -Name $gpo `
  -Key "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" `
  -ValueName "DisableRealtimeMonitoring" -Type DWord -Value 0
```

La GPO refuerza la configuración local; no reemplaza una solución de endpoint corporativa. En Windows 11, Microsoft Defender se administra preferentemente desde Intune o Defender for Endpoint si la empresa los tiene.

### 8.5 Actualizaciones

```powershell
Set-GPRegistryValue -Name $gpo `
  -Key "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" `
  -ValueName "NoAutoUpdate" -Type DWord -Value 0
```

Para controlar horarios y reinicios se usa la configuración de Windows Update for Business. En un dominio sin Intune, se configura por GPO y se documenta la ventana de mantenimiento.

### 8.6 Aplicar y verificar

```powershell
# En el cliente
gpupdate /force
gpresult /r
gpresult /h "C:\Soporte\gpresult-WS-VENTAS-01.html"

# En el servidor
Get-GPOReport -Name $gpo -ReportType Html -Path "C:\Soporte\GPO-$gpo.html"
```

Si la GPO no aparece en `gpresult`, revisar el enlace, la OU del equipo, el filtrado de seguridad y la conectividad con el DC.

### 8.7 Mapeo de unidades y despliegue de impresoras

Para mapear la unidad `V:` a la carpeta de Ventas:

1. Abrir **Group Policy Management**.
2. Editar la GPO de usuarios o crear `WS11-Preferencias-Usuario`.
3. Ir a **User Configuration > Preferences > Windows Settings > Drive Maps**.
4. Crear una unidad asignada: acción `Update`, ubicación `\\SRV-FS01\Ventas`, letra `V:`, opción `Reconnect`.
5. Enlazar la GPO a `OU=Ventas,OU=Usuarios,OU=Andes,DC=andes,DC=local`.

Para desplegar la impresora:

1. Ir a **User Configuration > Preferences > Control Panel Settings > Printers**.
2. Crear una impresora compartida con ruta `\\SRV-FS01\PRN-Ventas`.
3. Marcar `Set as default` si corresponde al área.
4. Verificar con `Get-Printer` en la sesión del usuario.

Las preferencias se aplican con `gpupdate /force` y se validan con la cuenta real, no con la cuenta administrativa.

## 9. Carpetas compartidas y permisos

### 9.1 Crear la estructura

```powershell
$root = "D:\Datos"
foreach ($carpeta in "Ventas","Administracion","Soporte","Gerencia","Publico") {
  New-Item -Path "$root\$carpeta" -ItemType Directory -Force
}

Get-ChildItem $root | Select-Object Name, FullName
```

### 9.2 Crear los recursos SMB

```powershell
New-SmbShare -Name "Ventas" -Path "D:\Datos\Ventas" `
  -FullAccess "ANDES\GG-Soporte" `
  -ChangeAccess "ANDES\DL-Ventas-Modificar" `
  -ReadAccess "ANDES\DL-Ventas-Leer"

New-SmbShare -Name "Administracion" -Path "D:\Datos\Administracion" `
  -FullAccess "ANDES\GG-Soporte" `
  -ChangeAccess "ANDES\DL-Administracion-Modificar"

New-SmbShare -Name "Soporte" -Path "D:\Datos\Soporte" `
  -FullAccess "ANDES\GG-Soporte" `
  -ChangeAccess "ANDES\DL-Soporte-Modificar"

New-SmbShare -Name "Publico" -Path "D:\Datos\Publico" `
  -FullAccess "ANDES\GG-Soporte" `
  -ReadAccess "ANDES\Domain Users"
```

`Domain Users` es un grupo integrado; en un dominio en español puede aparecer localizado, pero el nombre en inglés funciona en la mayoría de los cmdlets. Si falla, usar el SID o el nombre que devuelve `Get-ADGroup -Filter *`.

### 9.3 Permisos NTFS

```powershell
# Quitar herencia y conservar solo permisos explícitos
icacls "D:\Datos\Ventas" /inheritance:r

icacls "D:\Datos\Ventas" /grant `
  "ANDES\GG-Soporte:(OI)(CI)F" `
  "ANDES\DL-Ventas-Modificar:(OI)(CI)M" `
  "ANDES\DL-Ventas-Leer:(OI)(CI)R" `
  "NT AUTHORITY\SYSTEM:(OI)(CI)F"

# Verificar
icacls "D:\Datos\Ventas"
Get-SmbShareAccess -Name "Ventas"
```

**Regla práctica:** el share otorga `Full Control` solo a soporte y el acceso funcional a los grupos de recurso. NTFS define el permiso efectivo. Windows aplica el más restrictivo, por lo que no se debe dar `Full Control` a todos en el share "para que funcione".

### 9.4 Enumeración basada en acceso

```powershell
Set-SmbShare -Name "Ventas" -FolderEnumerationMode AccessBased -Force
Get-SmbShare -Name "Ventas" | Select-Object Name, Path, FolderEnumerationMode
```

Con la enumeración basada en acceso, el usuario solo ve las carpetas sobre las que tiene permiso. Mejora la privacidad y reduce la curiosidad accidental.

### 9.5 Verificar con el usuario

Iniciar sesión como `ANDES\lramirez`:

```powershell
Test-Path "\\SRV-FS01\Ventas"
New-Item -Path "\\SRV-FS01\Ventas\prueba-lramirez.txt" -ItemType File -Force
Set-Content "\\SRV-FS01\Ventas\prueba-lramirez.txt" "Prueba de escritura"
Remove-Item "\\SRV-FS01\Ventas\prueba-lramirez.txt" -Force
```

Si el usuario puede leer pero no escribir, revisar el grupo `DL-Ventas-Modificar` y el permiso NTFS. Si no ve la carpeta, revisar el permiso de share y la enumeración.

## 10. Administración remota

```powershell
# En SRV-FS01
Enable-PSRemoting -Force
Get-NetFirewallRule -Name "WINRM-HTTP-In-TCP" | Select-Object DisplayName, Enabled
Test-WSMan -ComputerName localhost

# Desde una estación de soporte unida al dominio
Enter-PSSession -ComputerName SRV-FS01 -Credential (Get-Credential)
Invoke-Command -ComputerName SRV-FS01 -ScriptBlock {
  Get-Service | Where-Object Status -eq "Stopped"
}
Exit-PSSession
```

En un equipo de trabajo no unido al dominio se puede usar `TrustedHosts`, pero esto debilita la autenticación. En producción se prefiere Kerberos, WinRM sobre HTTPS o un jump host administrado.

## 11. Validación rápida

```powershell
# Directorio y DNS
Get-ADDomain
dcdiag /test:dns /v
repadmin /replsummary

# DHCP
Get-DhcpServerInDC
Get-DhcpServerv4Scope
Get-DhcpServerv4Lease -ScopeId "192.168.10.0"

# GPO
Get-GPO -All | Select-Object DisplayName, GpoStatus
Get-GPInheritance -Target "OU=Estaciones,OU=Equipos,OU=Andes,DC=andes,DC=local"

# Recursos
Get-SmbShare
Get-SmbShareAccess -Name "Ventas"

# Cliente
nltest /dsgetdc:andes.local
gpresult /r
```

La validación completa se desarrolla en [03-validacion-documentacion.md](03-validacion-documentacion.md).

## 12. Diagnóstico

| Síntoma | Causa probable | Solución |
|---|---|---|
| `Install-ADDSForest` falla por DNS | Zona existente o DNS no funcional | Revisar `Resolve-DnsName`, eliminar zona conflictiva con autorización |
| El cliente no une el dominio | DNS del cliente incorrecto | Apuntar a 192.168.10.10 y probar `nltest` |
| Error de credenciales | Hora desincronizada o UPN incorrecto | `w32tm /resync`, usar `ANDES\usuario` |
| DHCP no responde | Servidor no autorizado o ámbito inactivo | `Add-DhcpServerInDC`, activar ámbito |
| DHCP entrega DNS incorrecto | Opción 006 mal configurada | `Set-DhcpServerv4OptionValue` |
| GPO no se aplica | Enlace, OU o filtrado | `gpresult /r`, revisar `Get-GPInheritance` |
| Usuario no accede a la carpeta | Grupo o NTFS | `Get-ADGroupMember`, `icacls` |
| `dcdiag` reporta errores DNS | Registros faltantes | `Register-DnsServerResourceRecord` o reiniciar Netlogon |
| WinRM falla | Firewall o servicio | `Enable-PSRemoting -Force`, `Test-WSMan` |
| No se puede eliminar una OU | Protección accidental | Quitar la protección con autorización |

## 13. Seguridad y reversión

- La cuenta `Administrator` del dominio se usa solo para tareas excepcionales; las tareas diarias se hacen con una cuenta administrativa delegada.
- Los grupos `GG-*` agrupan personas; los `DL-*` otorgan permisos. No se asignan permisos directamente a usuarios.
- Las GPO se prueban en una OU piloto antes de enlazarlas al dominio.
- El respaldo del estado del sistema se configura después de la validación.
- Las contraseñas de DSRM y de administrador se guardan en el gestor de secretos corporativo.

**Reversión:**

| Cambio | Reversión |
|---|---|
| Unión de cliente | `Remove-Computer -UnjoinDomainCredential (Get-Credential) -Restart` |
| GPO | Desenlazar con `Remove-GPLink` o deshabilitar el enlace |
| Compartición | `Remove-SmbShare -Name "Ventas" -Force` con autorización |
| DHCP | Desactivar ámbito con `Set-DhcpServerv4Scope -State InActive` |
| Promoción de AD | No existe una reversión simple; en laboratorio se restaura checkpoint o se reconstruye. En producción se planifica con respaldo del estado del sistema |

## 14. Referencias

- [AD DS: instalación de un nuevo bosque](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/deploy/install-active-directory-domain-services--level-100-) — Microsoft Learn. Consultado: 2026-12-11.
- [Install-ADDSForest](https://learn.microsoft.com/powershell/module/addsdeployment/install-addsforest) — Microsoft Learn. Consultado: 2026-12-11.
- [DNS Server](https://learn.microsoft.com/windows-server/networking/dns/dns-top) — Microsoft Learn. Consultado: 2026-12-11.
- [DHCP Server](https://learn.microsoft.com/windows-server/networking/technologies/dhcp/dhcp-top) — Microsoft Learn. Consultado: 2026-12-11.
- [Autorizar un servidor DHCP](https://learn.microsoft.com/en-us/windows-server/networking/technologies/dhcp/quickstart-install-configure-dhcp-server) — Microsoft Learn. Consultado: 2026-12-11.
- [Group Policy](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/active-directory-domain-servicesmanage/group-policy/group-policy-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [New-SmbShare](https://learn.microsoft.com/powershell/module/smbshare/new-smbshare) — Microsoft Learn. Consultado: 2026-12-11.
- [AGDLP](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/active-directory-domain-servicesmanage/understand-security-groups) — Microsoft Learn. Consultado: 2026-12-11.

## 15. Documento siguiente

Continuar con la [validación y documentación](03-validacion-documentacion.md).
