# 01 — Implementación de la estación de trabajo

Este documento ejecuta el alta completa de la estación de **Lucía Ramírez**, analista de Ventas de Andes Soluciones S.A.C. El objetivo no es solo instalar Windows: es dejar un equipo conforme al estándar, con evidencia de cada fase y con el usuario trabajando desde el primer inicio de sesión.

## 1. Resultado esperado

Al finalizar, la estación debe cumplir esta ficha:

| Dato | Valor de referencia |
|---|---|
| Nombre del equipo | `WS-VENTAS-01` |
| Usuaria | Lucía Ramírez (`ANDES\lramirez`) |
| Sistema operativo | Windows 11 Pro 24H2, compilación 26100 o superior |
| Dominio | `andes.local` |
| Red | `192.168.10.0/24`, puerta de enlace `192.168.10.1` |
| DNS | `192.168.10.10` |
| Servidor de archivos | `SRV-FS01` (192.168.10.11) |
| Impresora | `\\SRV-FS01\PRN-Ventas` |
| Cifrado | BitLocker activo con TPM y clave de recuperación respaldada |
| Inventario | Activo `WS-LIM-0142` registrado en GLPI |

## 2. Preparación del técnico y del puesto

Antes de tocar el equipo, confirmar:

1. Ticket de alta aprobado por Recursos Humanos y jefatura de Ventas.
2. Usuario creado en Active Directory y agregado al grupo `GG-Ventas` (ver [Proyecto 02](../proyecto-02-infraestructura-windows-server/02-active-directory-dns-dhcp-gpo.md)).
3. Reserva DHCP o dirección estática asignada por el administrador de red.
4. Licencia de Windows 11 Pro y de Microsoft 365 asignada a la usuaria.
5. USB de 16 GB, equipo de destino, cargador y cable de red.
6. Acceso a la cuenta administrativa de soporte; nunca usar la cuenta de la usuaria para tareas administrativas.
7. Carpeta de evidencias `C:\Soporte\WS-VENTAS-01\` con subcarpetas `Capturas`, `Logs` y `Documentos`.

No se debe formatear el equipo sin confirmar que no contiene datos pendientes de migración. Si el equipo anterior existe, el respaldo y la transferencia se coordinan antes de la instalación.

## 3. Fase 1 — Evaluación del hardware

### 3.1 Requisitos de Windows 11

| Componente | Mínimo oficial | Recomendado para empresa |
|---|---|---|
| Procesador | 1 GHz, 2 núcleos, 64 bits | Intel Core i5 / AMD Ryzen 5, 4 núcleos o más |
| RAM | 4 GB | 16 GB |
| Almacenamiento | 64 GB | SSD NVMe de 256 GB o más |
| Firmware | UEFI con Secure Boot | UEFI actualizado |
| TPM | TPM 2.0 | TPM 2.0 habilitado y propiedad del equipo |
| Gráficos | DirectX 12 con WDDM 2.0 | Gráficos integrados o dedicados compatibles |
| Pantalla | 9 pulgadas, 720p | 14 pulgadas Full HD o superior |

### 3.2 Comandos de evaluación

Ejecutar PowerShell como administrador:

```powershell
# Identificación general del equipo
Get-ComputerInfo |
  Select-Object CsManufacturer, CsModel, CsTotalPhysicalMemory,
                OsName, OsVersion, OsBuildNumber, BiosFirmwareType, CsSystemType

# Procesador
Get-CimInstance Win32_Processor |
  Select-Object Name, NumberOfCores, NumberOfLogicalProcessors, MaxClockSpeed

# Memoria instalada y módulos
Get-CimInstance Win32_PhysicalMemory |
  Select-Object BankLabel, Capacity, Speed, Manufacturer, PartNumber

# Disco físico y salud
Get-PhysicalDisk |
  Select-Object FriendlyName, MediaType, BusType, Size, HealthStatus

# TPM y Secure Boot
Get-Tpm | Select-Object TpmPresent, TpmReady, TpmEnabled, TpmActivated, TpmOwned
Confirm-SecureBootUEFI

# Tipo de partición y firmware
Get-Disk | Select-Object Number, FriendlyName, PartitionStyle, OperationalStatus
```

### 3.3 Interpretación y veredicto

- `BiosFirmwareType` debe ser `Uefi`. Si devuelve `Bios`, el equipo está en modo legacy y no cumple.
- `PartitionStyle` debe ser `GPT`. Un disco `MBR` obliga a convertir o reinstalar.
- `TpmPresent` y `TpmReady` deben ser `True`. Si el TPM está deshabilitado, se habilita en el firmware (Intel PTT o AMD fTPM).
- `Confirm-SecureBootUEFI` debe devolver `True`. Si el cmdlet falla, Secure Boot está desactivado o el arranque es legacy.
- El disco debe reportar `HealthStatus = Healthy`. Un disco con advertencias no se entrega; se reemplaza.

**Veredicto del caso:** HP ProBook 450 G10, Core i5-1335U, 16 GB, SSD NVMe 512 GB, TPM 2.0, UEFI y Secure Boot activos. **Apto.**

## 4. Fase 2 — Instalación de Windows 11 Pro

### 4.1 Creación del medio

1. Descargar la herramienta oficial **Media Creation Tool** desde la página de Microsoft.
2. Insertar el USB de 16 GB y ejecutar la herramienta.
3. Elegir "Crear medios de instalación para otro equipo".
4. Seleccionar idioma español, edición Windows 11 y arquitectura 64 bits.
5. Esperar la descarga y verificación; el USB queda formateado.

No se usa una ISO modificada ni un instalador de terceros. Si se emplea Rufus, se configura esquema GPT y destino UEFI, con la ISO oficial.

### 4.2 Instalación

1. Conectar el USB y encender el equipo. Entrar al menú de arranque (en HP, `F9`; en Dell, `F12`; en Lenovo, `F12`).
2. Elegir el USB en modo UEFI.
3. Seleccionar idioma, formato de hora y teclado (Español, Perú).
4. Elegir "Instalar ahora" e introducir la clave de producto o seleccionar "No tengo clave" si la licencia está en el firmware.
5. Aceptar el contrato y elegir "Personalizada: instalar solo Windows".
6. Eliminar todas las particiones del disco de instalación hasta dejar espacio sin asignar.
7. Seleccionar el espacio sin asignar y continuar. Windows crea las particiones UEFI, MSR, sistema y recuperación.
8. Esperar la instalación y el reinicio.

**Advertencia:** eliminar particiones borra todos los datos del disco. Confirmar antes que no hay información pendiente y que existe respaldo verificado.

### 4.3 Configuración inicial

1. Seleccionar región Perú y distribución de teclado Español.
2. En Windows 11 Pro, elegir "Configurar para uso laboral" y la opción de unirse a un dominio cuando esté disponible. Si el flujo exige una cuenta local, crear una cuenta temporal de instalación y unir el equipo al dominio en la Fase 8.
3. Omitir los servicios opcionales no aprobados (publicidad, ubicación, diagnóstico ampliado).
4. Asignar nombre temporal `WS-VENTAS-01` y contraseña robusta a la cuenta local.
5. Al terminar, comprobar la versión:

```powershell
winver
Get-ComputerInfo | Select-Object OsName, OsVersion, OsBuildNumber, WindowsProductName
```

### 4.4 Ajustes iniciales del sistema

```powershell
# Zona horaria de Perú
Set-TimeZone -Id "SA Pacific Standard Time"

# Nombre del equipo
Rename-Computer -NewName "WS-VENTAS-01" -Restart

# Comprobar activación
Get-CimInstance SoftwareLicensingProduct |
  Where-Object PartialProductKey -ne $null |
  Select-Object Name, LicenseStatus
```

`LicenseStatus = 1` indica licencia activada. Si el equipo se activa por KMS o por suscripción, validar con el área de licenciamiento antes de continuar.

## 5. Fase 3 — Drivers y firmware

### 5.1 Origen de los drivers

| Fuente | Uso | Criterio |
|---|---|---|
| Windows Update | Drivers genéricos y firmados | Primera opción |
| Herramienta del fabricante | Paquete completo del modelo | HP Image Assistant, Dell Command Update o Lenovo Commercial Vantage |
| Sitio oficial del fabricante | Driver puntual | Solo si el paquete general no resuelve |
| `pnputil` | Instalación de INF descargados | Verificar firma y hash |

No se descargan drivers de blogs, foros ni sitios de "drivers universales".

### 5.2 Instalación y verificación

```powershell
# Ver dispositivos con error
Get-PnpDevice -Status Error |
  Select-Object FriendlyName, InstanceId, Status, Class

# Instalar todos los INF de una carpeta oficial
pnputil /add-driver "C:\Soporte\Drivers\*.inf" /subdirs /install

# Enumerar drivers de terceros instalados
pnputil /enum-drivers | Select-String "Fabricante|Proveedor|Nombre"

# Confirmar versión de BIOS
Get-CimInstance Win32_BIOS |
  Select-Object Manufacturer, SMBIOSBIOSVersion, ReleaseDate
```

El firmware se actualiza con la herramienta del fabricante, con el cargador conectado y sin interrumpir el proceso. Antes de actualizar, registrar la versión actual y crear un punto de restauración si el equipo ya tiene datos.

```powershell
Checkpoint-Computer -Description "Antes de actualizar BIOS" -RestorePointType MODIFY_SETTINGS
```

**Plan de reversión:** si el firmware falla, el fabricante suele ofrecer recuperación por USB o por combinación de teclas. Tener el manual del modelo a mano y no apagar el equipo durante el proceso.

## 6. Fase 4 — Actualizaciones del sistema

```powershell
# Actualizaciones instaladas
Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 15

# Estado del servicio Windows Update
Get-Service wuauserv | Select-Object Name, Status, StartType

# Módulo PSWindowsUpdate (requiere conexión a PowerShell Gallery)
Install-Module PSWindowsUpdate -Scope AllUsers -Force
Import-Module PSWindowsUpdate

# Buscar e instalar actualizaciones, incluidos productos Microsoft
Get-WindowsUpdate -MicrosoftUpdate
Install-WindowsUpdate -MicrosoftUpdate -AcceptAll -AutoReboot
```

Después del reinicio, repetir la búsqueda hasta que no queden actualizaciones críticas ni acumulativas pendientes. Verificar que la compilación sea la vigente para Windows 11 24H2.

```powershell
Get-ComputerInfo | Select-Object OsBuildNumber, OsVersion
Get-WindowsUpdateLog -LogPath "C:\Soporte\WS-VENTAS-01\Logs\WindowsUpdate.log"
```

No se desactiva Windows Update ni se usa una herramienta de "optimización" que bloquee actualizaciones. Las pausas se gestionan por GPO o por el canal corporativo.

## 7. Fase 5 — Aplicaciones corporativas

### 7.1 Inventario de software aprobado

| Aplicación | Versión | Instalación | Licencia |
|---|---|---|---|
| Microsoft 365 Apps for enterprise | Canal Enterprise mensual | ODT | Suscripción |
| Microsoft Edge | Última estable | Incluido / winget | Gratuita |
| 7-Zip | Última estable | winget | LGPL |
| Lector PDF | Última estable | winget o MSI | Según fabricante |
| Cliente ERP Andes | Versión indicada por el proveedor | MSI con parámetros | Licencia nominal |
| Cliente VPN corporativo | Última aprobada | MSI | Licencia corporativa |
| GLPI Agent | Última estable | MSI | GPLv3 |

### 7.2 Microsoft 365 con Office Deployment Tool

Descargar el ODT oficial y crear `configuration.xml`:

```xml
<Configuration>
  <Add OfficeClientEdition="64" Channel="MonthlyEnterprise">
    <Product ID="O365ProPlusRetail">
      <Language ID="es-es" />
      <ExcludeApp ID="Lync" />
    </Product>
  </Add>
  <Property Name="SharedComputerLicensing" Value="0" />
  <Property Name="PinIconsToTaskbar" Value="TRUE" />
  <Updates Enabled="TRUE" Channel="MonthlyEnterprise" />
  <Display Level="None" AcceptEULA="TRUE" />
  <Logging Level="Standard" Path="%temp%" />
</Configuration>
```

```powershell
# Ejecutar desde la carpeta donde se descomprimió el ODT
.\setup.exe /configure .\configuration.xml

# Verificar instalación
Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Office\ClickToRun\Configuration" |
  Select-Object ProductReleaseIds, VersionToReport, ClientCulture
```

La instalación puede tardar entre 15 y 40 minutos según la red. No se debe apagar el equipo ni cerrar la sesión.

### 7.3 Aplicaciones adicionales

```powershell
# Ejemplos con winget; validar el ID antes de instalar en producción
winget install --id 7zip.7zip -e --silent --accept-package-agreements --accept-source-agreements
winget install --id Adobe.Acrobat.Reader.64-bit -e --silent --accept-package-agreements --accept-source-agreements
```

Para el ERP y la VPN se usan los instaladores firmados del proveedor. Un ejemplo de instalación silenciosa, cuyos parámetros deben confirmarse con el fabricante:

```cmd
msiexec /i "ERP-Andes.msi" /qn SERVER=erp.andes.local ALLUSERS=1 /L*v "C:\Soporte\WS-VENTAS-01\Logs\erp-install.log"
```

**Verificación:** cada aplicación debe abrir, mostrar la versión esperada y, cuando aplique, conectar con su backend. No se entrega un equipo con una aplicación instalada pero sin probar.

## 8. Fase 6 — Correo y colaboración

1. Abrir Outlook y dejar que Autodiscover configure el perfil.
2. Si no se configura automáticamente, usar el applet de correo:

```powershell
# Abre la configuración de correo de Outlook (32 o 64 bits)
control.exe mlcfg64.cpl
```

3. Comprobar resolución y conectividad:

```powershell
Resolve-DnsName -Name autodiscover.andes.local -Type CNAME -ErrorAction SilentlyContinue
Resolve-DnsName -Name autodiscover.andes.local -Type A -ErrorAction SilentlyContinue
Test-NetConnection -ComputerName autodiscover.andes.local -Port 443
```

4. Enviar un correo de prueba a la cuenta de soporte y confirmar recepción.
5. Verificar que Teams inicie sesión con la cuenta corporativa y que el calendario muestre disponibilidad.
6. Confirmar que OneDrive esté iniciado y sincronizando la carpeta de trabajo.

Si Outlook queda pidiendo credenciales en bucle, revisar hora del sistema, DNS, proxy y estado de la cuenta. No se guardan contraseñas en archivos de configuración ni en scripts.

## 9. Fase 7 — Impresoras

La impresora de Ventas está publicada en `SRV-FS01`. El método preferido es la GPO de implementación de impresoras; para el alta manual:

```powershell
# Instalar la cola compartida para el usuario actual
Add-Printer -ConnectionName "\\SRV-FS01\PRN-Ventas"

# Verificar la cola y el driver
Get-Printer | Where-Object Name -like "*PRN-Ventas*" |
  Select-Object Name, DriverName, PortName, Shared, Published

# Imprimir una página de prueba
rundll32 printui.dll,PrintUIEntry /k /n "\\SRV-FS01\PRN-Ventas"
```

Si el driver no está disponible y la GPO de Point and Print lo permite, Windows lo descarga del servidor. Si falla:

```powershell
# Ver la cola desde el servidor (requiere permisos)
Get-Printer -ComputerName SRV-FS01 | Select-Object Name, DriverName, PortName, PrinterStatus
Get-SmbConnection -ServerName SRV-FS01
Test-NetConnection -ComputerName SRV-FS01 -Port 445
```

**Advertencia:** las restricciones de Point and Print existen para evitar la instalación de drivers maliciosos. No se deben desactivar de forma global; se habilitan solo los servidores de impresión aprobados.

## 10. Fase 8 — Red y unión al dominio

### 10.1 Verificación de red

```powershell
Get-NetAdapter | Select-Object Name, Status, LinkSpeed, MacAddress
Get-NetIPConfiguration | Select-Object InterfaceAlias, IPv4Address, IPv4DefaultGateway, DNSServer
ipconfig /all

# Pruebas de conectividad
Test-NetConnection -ComputerName 192.168.10.10 -Port 389
Test-NetConnection -ComputerName 192.168.10.11 -Port 445
Resolve-DnsName -Name andes.local -Type A
Resolve-DnsName -Name srv-dc01.andes.local -Type A
```

La estación debe tener como DNS únicamente a `192.168.10.10` (y al secundario aprobado, si existe). Un DNS público impide resolver el dominio y rompe la unión.

### 10.2 Unión al dominio

```powershell
# Ejecutar como administrador; solicitar credenciales de una cuenta con permiso de unión
$cred = Get-Credential -UserName "ANDES\soporte" -Message "Credenciales de unión al dominio"

Add-Computer -DomainName "andes.local" `
  -OUPath "OU=Estaciones,OU=Equipos,OU=Andes,DC=andes,DC=local" `
  -Credential $cred -Restart -Force
```

Si la OU aún no existe, omitir `-OUPath` y mover el equipo después desde ADUC. No usar la cuenta de la usuaria para unir el equipo.

### 10.3 Verificación posterior

```powershell
whoami
nltest /dsgetdc:andes.local
gpupdate /force
gpresult /r
Get-ComputerInfo | Select-Object CsDomain, CsDomainRole
```

El resultado debe mostrar `CsDomain = andes.local` y `CsDomainRole = Member Workstation`. `nltest` debe localizar un controlador de dominio accesible.

## 11. Fase 9 — Cuenta, perfil y datos

1. Cerrar la sesión administrativa.
2. Iniciar sesión con `ANDES\lramirez`. La primera vez se crea el perfil y puede tardar varios minutos por las GPO.
3. Cambiar la contraseña temporal en el primer inicio si está configurado `ChangePasswordAtLogon`.
4. Verificar la pertenencia a grupos:

```powershell
whoami /groups
whoami /user
```

5. Configurar OneDrive con la cuenta corporativa y activar la copia de seguridad de Escritorio, Documentos e Imágenes si la política lo permite.
6. Comprobar acceso a la carpeta del área:

```powershell
Test-Path "\\SRV-FS01\Ventas"
Get-ChildItem "\\SRV-FS01\Ventas" | Select-Object -First 10 Name, Length, LastWriteTime
```

7. Confirmar que la cuenta es estándar y que no pertenece al grupo de administradores:

```powershell
# El SID S-1-5-32-544 corresponde a Administradores, sin depender del idioma
Get-LocalGroupMember -SID S-1-5-32-544 |
  Select-Object Name, ObjectClass, PrincipalSource
```

La cuenta de la usuaria no debe aparecer en esa lista.

### 11.1 Cuenta administrativa local de contingencia

Si la política corporativa lo permite, crear una cuenta local de soporte con contraseña única y custodiada, o usar Windows LAPS para administrarla:

```powershell
$pwd = Read-Host "Contraseña de la cuenta local de soporte" -AsSecureString
New-LocalUser -Name "SoporteLocal" -Password $pwd -FullName "Soporte local" `
  -Description "Cuenta de contingencia administrada por TI" -PasswordNeverExpires:$false

Add-LocalGroupMember -SID S-1-5-32-544 -Member "SoporteLocal"
```

No se reutiliza la misma contraseña entre equipos. En dominios con Windows Server 2025 o con Microsoft Entra ID, se prefiere Windows LAPS para rotación y auditoría automáticas.

## 12. Fase 10 — Seguridad del endpoint

### 12.1 BitLocker

Requisitos: TPM 2.0 listo, Secure Boot activo, Windows 11 Pro, partición de sistema correcta y usuario con permisos administrativos.

```powershell
# Comprobar estado del TPM y de la protección
Get-Tpm | Select-Object TpmReady, TpmEnabled, TpmActivated
Get-BitLockerVolume -MountPoint "C:" |
  Select-Object MountPoint, VolumeStatus, ProtectionStatus, EncryptionPercentage

# Activar BitLocker con protector TPM y contraseña de recuperación
Enable-BitLocker -MountPoint "C:" -EncryptionMethod XtsAes256 -UsedSpaceOnly `
  -TpmProtector -SkipHardwareTest

# Agregar un protector de recuperación numérico
Add-BitLockerKeyProtector -MountPoint "C:" -RecoveryPasswordProtector

# Ver los protectores y sus identificadores
(Get-BitLockerVolume -MountPoint "C:").KeyProtector |
  Select-Object KeyProtectorType, KeyProtectorId

# Respaldar la clave en AD DS (requiere GPO y esquema extendido)
Backup-BitLockerKeyProtector -MountPoint "C:" -KeyProtectorId "{GUID-DEL-PROTECTOR}"
```

La clave de recuperación se respalda en Active Directory antes de entregar el equipo. Se comprueba en ADUC, en las propiedades del objeto de equipo, pestaña "BitLocker Recovery". También se puede consultar con:

```powershell
Get-ADComputer -Identity "WS-VENTAS-01" -Properties msFVE-RecoveryInformation |
  Select-Object -ExpandProperty msFVE-RecoveryInformation
```

**Advertencia:** `Disable-BitLocker` inicia el descifrado y deja el equipo sin protección hasta completar. Solo se usa con autorización y con un plan de re-cifrado.

### 12.2 Microsoft Defender

```powershell
Get-MpComputerStatus |
  Select-Object AMServiceEnabled, AntivirusEnabled, RealTimeProtectionEnabled,
                AntivirusSignatureVersion, AntivirusSignatureLastUpdated

Update-MpSignature
Start-MpScan -ScanType QuickScan
Get-MpThreatDetection | Select-Object -Last 10 ThreatID, InitialDetectionTime, ActionSuccess
```

Si una aplicación corporativa necesita una exclusión, se documenta el motivo, se limita a la ruta o proceso y se aprueba por seguridad. No se desactiva la protección en tiempo real.

### 12.3 Firewall y UAC

```powershell
Get-NetFirewallProfile |
  Select-Object Name, Enabled, DefaultInboundAction, DefaultOutboundAction

Set-NetFirewallProfile -Profile Domain, Private, Public -Enabled True

# UAC habilitado
Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" |
  Select-Object EnableLUA, ConsentPromptBehaviorAdmin, PromptOnSecureDesktop
```

Se mantienen los tres perfiles activos. Las excepciones se crean con nombre, puerto, programa y justificación, y se revisan en la siguiente auditoría.

### 12.4 Bloqueo de pantalla y USB

```powershell
# Apagar la pantalla a los 10 minutos con corriente alterna
powercfg /change monitor-timeout-ac 10

# Bloqueo automático por GPO: se configura en la GPO WS11-Baseline
# Computer Configuration > Policies > Windows Settings > Security Settings > Local Policies > Security Options
# "Interactive logon: Machine inactivity limit" = 600 segundos

# Bloquear almacenamiento USB extraíble por directiva (equipos de alto riesgo)
# HKLM\SYSTEM\CurrentControlSet\Services\USBSTOR -> Start = 4
```

El bloqueo de USB se aplica por GPO a grupos específicos. No se aplica al área de soporte sin una excepción documentada, porque impide tareas de mantenimiento.

## 13. Fase 11 — Herramientas de soporte

| Herramienta | Uso | Verificación |
|---|---|---|
| Quick Assist | Soporte remoto asistido | `quickassist.exe` abre y solicita código |
| Windows Remote Assistance | Sesión de asistencia | `msra.exe /offerra` |
| RSAT | Administración de AD desde el cliente | `Get-ADUser` disponible |
| Sysinternals | Diagnóstico de procesos, red y discos | `procmon.exe`, `autoruns.exe` |
| WinRE | Recuperación de arranque | `reagentc /info` |
| GLPI Agent | Inventario automático | Servicio `glpi-agent` en ejecución |

```powershell
# Instalar herramientas RSAT de Active Directory
Add-WindowsCapability -Online -Name "Rsat.ActiveDirectory.DS-LDS.Tools~~~~0.0.1.0"

# Verificar el entorno de recuperación
reagentc /info

# Estado del agente de inventario
Get-Service -Name "glpi-agent" | Select-Object Name, Status, StartType
```

Quick Assist requiere conectividad con los servicios de Microsoft. Si la red lo bloquea, se usa la herramienta corporativa aprobada. Las sesiones remotas se autorizan por el usuario y se registran en el ticket.

## 14. Fase 12 — Inventario del activo

```powershell
$equipo = Get-CimInstance Win32_ComputerSystem
$bios   = Get-CimInstance Win32_BIOS
$so     = Get-CimInstance Win32_OperatingSystem
$disco  = Get-PhysicalDisk | Select-Object -First 1
$nic    = Get-NetAdapter | Where-Object Status -eq "Up" | Select-Object -First 1

$inventario = [pscustomobject]@{
  CodigoActivo   = "WS-LIM-0142"
  Usuario        = "ANDES\lramirez"
  Area           = "Ventas"
  Fabricante     = $equipo.Manufacturer
  Modelo         = $equipo.Model
  NumeroSerie    = $bios.SerialNumber
  UUID           = (Get-CimInstance Win32_ComputerSystemProduct).UUID
  CPU            = (Get-CimInstance Win32_Processor).Name
  RAM_GB         = [math]::Round($equipo.TotalPhysicalMemory / 1GB, 0)
  Disco          = $disco.FriendlyName
  Disco_GB       = [math]::Round($disco.Size / 1GB, 0)
  Sistema        = $so.Caption
  Build          = $so.BuildNumber
  MAC            = $nic.MacAddress
  FechaAlta      = (Get-Date).ToString("yyyy-MM-dd")
}

$inventario | Format-List
$inventario | Export-Csv -Path "C:\Soporte\WS-VENTAS-01\Documentos\inventario.csv" `
  -NoTypeInformation -Encoding UTF8
```

El registro se completa en GLPI con los mismos datos. Si el número de serie no coincide con la etiqueta física, se investiga antes de inventariar: puede ser un equipo distinto o una carcasa reemplazada.

## 15. Fase 13 — Checklist y acta de entrega

### 15.1 Checklist de implementación

- [ ] Ticket de alta aprobado y usuario creado en AD.
- [ ] Hardware evaluado; TPM, Secure Boot y disco sanos.
- [ ] Windows 11 Pro instalado en UEFI/GPT.
- [ ] Nombre `WS-VENTAS-01`, zona horaria y licencia verificadas.
- [ ] Drivers y firmware actualizados; sin dispositivos con error.
- [ ] Actualizaciones de Windows aplicadas hasta quedar al día.
- [ ] Microsoft 365, navegador, 7-Zip, PDF, ERP y VPN instalados.
- [ ] Outlook configurado; envío y recepción probados.
- [ ] Impresora `PRN-Ventas` instalada; página de prueba impresa.
- [ ] Red validada; DNS apunta a `SRV-DC01`.
- [ ] Equipo unido a `andes.local` y usuario con sesión probada.
- [ ] Acceso a `\\SRV-FS01\Ventas` verificado.
- [ ] Cuenta estándar; administrador local separado y controlado.
- [ ] BitLocker activo y clave de recuperación respaldada en AD.
- [ ] Defender y firewall activos; sin amenazas pendientes.
- [ ] OneDrive configurado y sincronizando.
- [ ] Herramientas de soporte e inventario operativas.
- [ ] Activo registrado en GLPI con serie y MAC.
- [ ] Acta de entrega firmada por usuaria y soporte.
- [ ] Evidencias archivadas en la carpeta del proyecto.

### 15.2 Contenido mínimo del acta

| Sección | Datos |
|---|---|
| Identificación | Empresa, sede, fecha, número de ticket |
| Usuaria | Nombre, DNI o código, área, correo, usuario de red |
| Equipo | Código de activo, marca, modelo, serie, UUID |
| Software | Sistemas operativos, aplicaciones y licencias |
| Accesorios | Cargador, maletín, mouse, adaptadores |
| Seguridad | BitLocker activo, clave custodiada, Defender activo |
| Compromisos | Uso adecuado, no instalar software no autorizado, reportar incidentes |
| Firmas | Usuaria, técnico de soporte y jefatura si corresponde |

El acta se firma en dos ejemplares o se firma digitalmente. Se entrega una copia a la usuaria y se archiva otra en el expediente del activo.

## 16. Verificación final

```powershell
# Sistema y dominio
Get-ComputerInfo | Select-Object CsName, CsDomain, OsName, OsBuildNumber, BiosFirmwareType
Get-Tpm | Select-Object TpmReady, TpmEnabled
Confirm-SecureBootUEFI

# Seguridad
Get-BitLockerVolume -MountPoint "C:" | Select-Object VolumeStatus, ProtectionStatus, EncryptionPercentage
Get-MpComputerStatus | Select-Object RealTimeProtectionEnabled, AntivirusSignatureLastUpdated
Get-NetFirewallProfile | Select-Object Name, Enabled

# Red y recursos
Resolve-DnsName andes.local
Test-NetConnection SRV-FS01 -Port 445
Get-Printer | Where-Object Name -like "*PRN-Ventas*"

# Actualizaciones
Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 5
```

Todos los resultados deben coincidir con los criterios de aceptación del [README](README.md#16-criterios-de-aceptación). Cualquier desviación se corrige antes de la entrega o se documenta como excepción aprobada.

## 17. Diagnóstico durante la implementación

| Problema | Causa probable | Comprobación | Solución |
|---|---|---|---|
| El USB no arranca | Secure Boot, orden de arranque o USB mal creado | Menú de arranque UEFI | Recrear el medio y seleccionar modo UEFI |
| "No se encontró ningún dispositivo" | Falta driver de almacenamiento | `diskpart` desde WinRE | Cargar driver Intel RST o cambiar modo de disco en firmware |
| No hay red tras instalar | Driver de NIC ausente | Administrador de dispositivos | Instalar driver desde USB |
| `Add-Computer` devuelve error 53 | DNS o red incorrectos | `Resolve-DnsName andes.local` | Corregir DNS y gateway |
| Error 1326 al unir | Credenciales o nombre de dominio incorrectos | `whoami`, `nltest` | Usar `ANDES\soporte` y verificar hora |
| GPO no se aplican | Equipo en OU incorrecta o DNS | `gpresult /r` | Mover el objeto y `gpupdate /force` |
| Outlook no conecta | Autodiscover o proxy | `Resolve-DnsName`, `Test-NetConnection` | Corregir DNS, proxy o perfil |
| Impresora pide credenciales | Point and Print o permisos de cola | `Get-SmbConnection` | Aplicar GPO aprobada o corregir permisos |
| BitLocker no inicia | TPM no listo o edición incorrecta | `Get-Tpm`, `winver` | Preparar TPM o actualizar licencia |
| Teams no inicia sesión | Hora, proxy o licencia | Reloj, `Test-NetConnection`, portal M365 | Sincronizar hora y validar licencia |

## 18. Reversión y recuperación

| Cambio | Reversión |
|---|---|
| Unión al dominio | `Remove-Computer -UnjoinDomainCredential (Get-Credential) -Restart -Force` |
| BitLocker | `Disable-BitLocker -MountPoint "C:"` con autorización; esperar descifrado |
| Driver problemático | `pnputil /delete-driver oemXX.inf /uninstall /force` y reinstalar el anterior |
| Actualización problemática | Desinstalar desde Windows Update o restaurar punto de restauración |
| Equipo no arranca | WinRE > Reparación de inicio o Restaurar sistema; si falla, reinstalar |
| Entrega rechazada | Corregir la desviación, repetir la prueba y actualizar el acta |

Antes de cualquier reversión, registrar el estado actual, el motivo y la autorización. No se desinstala una actualización de seguridad sin evaluación del equipo de seguridad.

## 19. Buenas prácticas

- Documentar mientras se trabaja, no al final: capturas, comandos, versiones y horas.
- Verificar el hash de los instaladores cuando el fabricante lo publique.
- Probar con la cuenta real de la usuaria, no solo con la cuenta administrativa.
- No dejar herramientas de diagnóstico ni scripts con credenciales en el equipo del usuario.
- Retirar el USB de instalación y cualquier medio externo antes de la entrega.
- Ejecutar un análisis rápido de Defender y revisar el estado de BitLocker al terminar.
- Entregar el equipo con batería cargada y con el cargador correspondiente.
- Explicar a la usuaria cómo bloquear la sesión, cómo abrir un ticket y a quién contactar.
- Adjuntar todas las evidencias al ticket y actualizar el inventario el mismo día.

## 20. Referencias

- [Requisitos de Windows 11](https://learn.microsoft.com/windows/whats-new/windows-11-requirements) — Microsoft Learn. Consultado: 2026-12-11.
- [Implementación de Windows](https://learn.microsoft.com/en-us/windows/deployment/) — Microsoft Learn. Consultado: 2026-12-11.
- [Office Deployment Tool](https://learn.microsoft.com/deployoffice/overview-office-deployment-tool) — Microsoft Learn. Consultado: 2026-12-11.
- [BitLocker](https://learn.microsoft.com/windows/security/operating-system-security/data-protection/bitlocker/) — Microsoft Learn. Consultado: 2026-12-11.
- [Backup-BitLockerKeyProtector](https://learn.microsoft.com/powershell/module/bitlocker/backup-bitlockerkeyprotector) — Microsoft Learn. Consultado: 2026-12-11.
- [Add-Computer](https://learn.microsoft.com/powershell/module/microsoft.powershell.management/add-computer) — Microsoft Learn. Consultado: 2026-12-11.
- [Add-Printer](https://learn.microsoft.com/powershell/module/printmanagement/add-printer) — Microsoft Learn. Consultado: 2026-12-11.
- [Windows LAPS](https://learn.microsoft.com/windows-server/identity/laps/laps-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [PSWindowsUpdate](https://www.powershellgallery.com/packages/PSWindowsUpdate) — PowerShell Gallery. Consultado: 2026-12-11.
- [GLPI Agent](https://glpi-agent.readthedocs.io/) — Documentación oficial. Consultado: 2026-12-11.

## 21. Documento siguiente

Continuar con la [validación y entrega](02-validacion-entrega.md), donde se ejecuta la matriz de pruebas, se recogen las evidencias y se firma el acta.
