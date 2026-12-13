# Lección 02 — Administración del sistema: procesos, servicios, archivos y usuarios locales

## Introducción y objetivos

La mayor parte del diagnóstico de soporte consiste en responder preguntas concretas: qué versión de Windows tiene el equipo, cuánta memoria libre queda, qué proceso consume recursos, qué servicio está detenido, qué evento se registró a las 08:12, quién es miembro del grupo de administradores locales o qué archivo ocupa el disco. PowerShell responde esas preguntas con objetos que se pueden filtrar, comparar y exportar.

Al terminar la lección, el estudiante podrá:

1. Consultar sistema operativo, hardware, memoria, discos y red con CIM y cmdlets nativos.
2. Identificar procesos por consumo de CPU y memoria, y distinguir CPU acumulada de uso actual.
3. Revisar servicios, dependencias, tipo de inicio y cuenta de ejecución.
4. Analizar archivos, tamaños, fechas y permisos NTFS.
5. Consultar el registro de eventos del sistema y de seguridad con `Get-WinEvent`.
6. Administrar usuarios y grupos locales con `Get-LocalUser` y `Get-LocalGroup`.
7. Ejecutar un diagnóstico de lentitud ordenado, seguro y documentado.

## 1. Fuentes de información del sistema

| Fuente | Qué aporta | Herramienta |
|---|---|---|
| CIM/WMI | Hardware, sistema operativo, discos, red, servicios | `Get-CimInstance` |
| Cmdlets de Windows | Procesos, servicios, red, almacenamiento, usuarios | `Get-Process`, `Get-Service`, `Get-NetIPConfiguration` |
| Registro de Windows | Configuración, versiones, inicio | `Get-ItemProperty` |
| Registro de eventos | Errores, advertencias, inicios de sesión | `Get-WinEvent` |
| Sistema de archivos | Tamaño, fechas, permisos | `Get-ChildItem`, `Get-Acl` |
| .NET | Fechas, rutas, cultura, entorno | `[System.Environment]`, `[System.IO.Path]` |

`Get-CimInstance` es preferible a `Get-WmiObject` en PowerShell 5.1 y 7.x. `Get-WmiObject` solo existe en Windows PowerShell y está en desuso.

## 2. Sistema operativo, hardware y discos

```powershell
Get-CimInstance Win32_OperatingSystem |
    Select-Object Caption, Version, BuildNumber, LastBootUpTime,
        TotalVisibleMemorySize, FreePhysicalMemory

Get-CimInstance Win32_ComputerSystem |
    Select-Object Manufacturer, Model, TotalPhysicalMemory, UserName, Domain

Get-CimInstance Win32_Processor |
    Select-Object Name, NumberOfCores, NumberOfLogicalProcessors, MaxClockSpeed

Get-CimInstance Win32_BIOS |
    Select-Object SerialNumber, SMBIOSBIOSVersion, ReleaseDate
```

La memoria de CIM se expresa en kilobytes. Para calcular el uso:

```powershell
$os = Get-CimInstance Win32_OperatingSystem
$totalGB = [math]::Round($os.TotalVisibleMemorySize / 1MB, 2)
$libreGB = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
$usoPct = [math]::Round((1 - ($os.FreePhysicalMemory / $os.TotalVisibleMemorySize)) * 100, 2)
[pscustomobject]@{ TotalGB = $totalGB; LibreGB = $libreGB; UsoPct = $usoPct }
```

Discos lógicos y físicos:

```powershell
Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" |
    Select-Object DeviceID, VolumeName, FileSystem,
        @{Name = 'TotalGB'; Expression = { [math]::Round($_.Size / 1GB, 2) } },
        @{Name = 'LibreGB'; Expression = { [math]::Round($_.FreeSpace / 1GB, 2) } },
        @{Name = 'LibrePct'; Expression = { [math]::Round(($_.FreeSpace / $_.Size) * 100, 2) } }

Get-PhysicalDisk |
    Select-Object FriendlyName, MediaType, HealthStatus, OperationalStatus,
        @{Name = 'SizeGB'; Expression = { [math]::Round($_.Size / 1GB, 2) } }

Get-Volume |
    Select-Object DriveLetter, FileSystemLabel, FileSystem, HealthStatus, SizeRemaining, Size
```

`Get-PhysicalDisk` y `Get-Volume` pertenecen al módulo `Storage` y están disponibles en Windows 8/Server 2012 y posteriores. En equipos virtuales, `MediaType` puede mostrar `Unspecified`.

Tiempo encendido:

```powershell
$os = Get-CimInstance Win32_OperatingSystem
$uptime = (Get-Date) - $os.LastBootUpTime
"Encendido hace {0} días, {1} horas" -f [math]::Floor($uptime.TotalDays), $uptime.Hours
```

Un equipo con muchos días encendido y memoria libre baja es candidato a reinicio programado, pero el reinicio debe coordinarse con el usuario.

## 3. Red

```powershell
Get-NetAdapter |
    Select-Object Name, InterfaceDescription, Status, LinkSpeed, MacAddress

Get-NetIPConfiguration |
    Select-Object InterfaceAlias,
        @{Name = 'IPv4'; Expression = { $_.IPv4Address.IPAddress } },
        @{Name = 'Gateway'; Expression = { $_.IPv4DefaultGateway.NextHop } },
        @{Name = 'DNS'; Expression = { $_.DNSServer.ServerAddresses -join ', ' } }

Get-NetIPConfiguration -Detailed
```

`Get-NetIPConfiguration` requiere el módulo `NetTCPIP`. En PowerShell 7 sobre Windows puede no cargarse de forma nativa; si falla, ejecutar en Windows PowerShell 5.1 o usar CIM:

```powershell
Get-CimInstance Win32_NetworkAdapterConfiguration -Filter "IPEnabled=True" |
    Select-Object Description, MACAddress, IPAddress, DefaultIPGateway, DNSServerSearchOrder
```

Pruebas de conectividad:

```powershell
Test-Connection -ComputerName 192.168.10.1 -Count 2
Test-Connection -ComputerName SRV-DC01.andes.local -Count 2
Test-NetConnection -ComputerName SRV-DC01 -Port 389
Resolve-DnsName SRV-DC01.andes.local
```

`Test-NetConnection` muestra `TcpTestSucceeded`, útil para distinguir un problema de DNS de uno de puerto o firewall. `Test-Connection` usa ICMP; si el firewall bloquea ping, un fallo no demuestra que el servicio esté caído.

## 4. Procesos

```powershell
Get-Process |
    Sort-Object WorkingSet64 -Descending |
    Select-Object -First 10 Name, Id,
        @{Name = 'RAM_MB'; Expression = { [math]::Round($_.WorkingSet64 / 1MB, 1) } },
        @{Name = 'CPUSeg'; Expression = { [math]::Round($_.CPU, 1) } }

Get-Process -Name explorer | Select-Object Id, ProcessName, StartTime, Path
Get-Process | Where-Object { $_.MainWindowTitle } |
    Select-Object Id, ProcessName, MainWindowTitle
```

La propiedad `CPU` es el tiempo total de procesador acumulado en segundos, no un porcentaje. Para uso actual:

```powershell
Get-CimInstance Win32_PerfFormattedData_PerfProc_Process |
    Where-Object { $_.Name -ne '_Total' -and $_.Name -ne 'Idle' } |
    Sort-Object PercentProcessorTime -Descending |
    Select-Object -First 10 Name, IDProcess, PercentProcessorTime
```

Para cerrar un proceso se requiere autorización del usuario y confirmar que no hay trabajo sin guardar:

```powershell
Stop-Process -Id 1234 -WhatIf
Stop-Process -Id 1234 -Confirm
```

`-WhatIf` muestra qué haría. `-Confirm` pide confirmación. Nunca cerrar procesos del sistema, antivirus, backup o controladores sin evaluar el impacto. Un proceso que se reinicia solo puede indicar un servicio o una tarea programada detrás.

Programas de inicio:

```powershell
Get-CimInstance Win32_StartupCommand |
    Select-Object Name, Command, Location, User
```

## 5. Servicios

```powershell
Get-Service |
    Where-Object Status -eq 'Stopped' |
    Sort-Object Name |
    Select-Object Name, DisplayName, StartType

Get-Service -Name Spooler |
    Select-Object Name, Status, StartType,
        @{Name = 'DependeDe'; Expression = { $_.ServicesDependedOn.Name -join ', ' } },
        @{Name = 'Dependientes'; Expression = { $_.DependentServices.Name -join ', ' } }
```

Iniciar, detener y cambiar el tipo de inicio:

```powershell
Start-Service -Name Spooler -WhatIf
Stop-Service -Name Spooler -Force -WhatIf
Restart-Service -Name Spooler -Force -WhatIf
Set-Service -Name Spooler -StartupType Automatic -WhatIf
```

`-Force` detiene también los servicios dependientes. Es una acción de impacto: usar solo con autorización y después de revisar dependencias. `Set-Service -StartupType` admite `Automatic`, `Manual`, `Disabled` y `AutomaticDelayedStart` según versión.

Para ver la ruta del ejecutable y la cuenta:

```powershell
Get-CimInstance Win32_Service -Filter "Name='Spooler'" |
    Select-Object Name, State, StartMode, StartName, ProcessId, PathName
```

`PathName` permite verificar si el binario está en la ruta esperada. `StartName` muestra la cuenta; `LocalSystem`, `NT AUTHORITY\NetworkService` y cuentas de servicio son habituales.

Servicios remotos: `Get-Service -ComputerName` usa DCOM y puede requerir firewall y credenciales. En dominio, PowerShell Remoting suele ser más flexible:

```powershell
Invoke-Command -ComputerName SRV-DC01 -ScriptBlock {
    Get-Service -Name DNS, Netlogon | Select-Object Name, Status, StartType
}
```

## 6. Archivos, tamaños y permisos

```powershell
Get-ChildItem C:\AndesTI -File -Recurse |
    Sort-Object Length -Descending |
    Select-Object -First 20 FullName,
        @{Name = 'MB'; Expression = { [math]::Round($_.Length / 1MB, 2) } },
        LastWriteTime

Get-ChildItem C:\AndesTI -File -Recurse |
    Measure-Object -Property Length -Sum -Average -Maximum
```

Archivos antiguos y temporales:

```powershell
$limite = (Get-Date).AddDays(-30)
Get-ChildItem C:\Temp -File -Recurse -ErrorAction SilentlyContinue |
    Where-Object LastWriteTime -lt $limite |
    Select-Object FullName, Length, LastWriteTime

Get-ChildItem C:\Temp -File -Recurse -ErrorAction SilentlyContinue |
    Where-Object LastWriteTime -lt $limite |
    Remove-Item -WhatIf
```

`-WhatIf` es obligatorio en el primer ensayo. Antes de borrar se confirma que la carpeta no contiene archivos de aplicación, respaldos o evidencia. La limpieza de `C:\Windows\Temp` y de perfiles de usuario tiene reglas distintas; no se debe asumir que todo lo temporal es descartable.

Permisos NTFS:

```powershell
Get-Acl C:\Compartida | Format-List
(Get-Acl C:\Compartida).Access |
    Select-Object IdentityReference, FileSystemRights, AccessControlType, IsInherited
```

`Get-Acl` muestra propietario y reglas. Para modificar permisos se usa `Set-Acl` con un objeto de seguridad construido con cuidado; en soporte es más seguro usar grupos y la consola de administración que improvisar reglas por usuario.

## 7. Registro de eventos

```powershell
Get-WinEvent -FilterHashtable @{
    LogName   = 'System'
    Level     = 2
    StartTime = (Get-Date).AddHours(-24)
} -MaxEvents 50 |
    Select-Object TimeCreated, Id, LevelDisplayName, ProviderName, Message
```

Niveles: `1` crítico, `2` error, `3` advertencia, `4` información, `5` detalle. `Get-WinEvent` es preferible a `Get-EventLog`, que está en desuso y no cubre todos los canales.

Eventos de seguridad útiles (requieren permisos de administrador):

| ID | Significado |
|---|---|
| 4624 | Inicio de sesión correcto |
| 4625 | Inicio de sesión fallido |
| 4634 | Cierre de sesión |
| 4740 | Cuenta bloqueada |
| 4771 | Fallo de autenticación Kerberos |

```powershell
Get-WinEvent -FilterHashtable @{
    LogName   = 'Security'
    Id        = 4740
    StartTime = (Get-Date).AddDays(-1)
} -ErrorAction SilentlyContinue |
    Select-Object TimeCreated, Id, Message
```

El registro de seguridad puede tener auditoría deshabilitada. Si no hay eventos 4740, no se concluye que no hubo bloqueos; se revisa la política de auditoría.

## 8. Usuarios y grupos locales

```powershell
Get-LocalUser |
    Select-Object Name, Enabled, LastLogon, PasswordLastSet, Description

Get-LocalGroup |
    Select-Object Name, SID, Description

$admin = Get-LocalGroup -SID 'S-1-5-32-544'
Get-LocalGroupMember -Group $admin.Name |
    Select-Object Name, ObjectClass, PrincipalSource
```

El SID `S-1-5-32-544` identifica al grupo Administradores en cualquier idioma. Es más robusto que buscar el nombre `Administradores` o `Administrators`, que cambia según el idioma de Windows.

Crear una cuenta temporal:

```powershell
$clave = Read-Host -AsSecureString 'Contraseña temporal'
New-LocalUser -Name 'soporte.temp' -Password $clave `
    -AccountExpires (Get-Date).AddDays(7) `
    -Description 'Cuenta temporal para migración'

$usuarios = Get-LocalGroup -SID 'S-1-5-32-545'
Add-LocalGroupMember -Group $usuarios.Name -Member 'soporte.temp'
```

`S-1-5-32-545` es el grupo Usuarios. La cuenta debe tener expiración, descripción y autorización. Al terminar:

```powershell
Disable-LocalUser -Name 'soporte.temp'
Remove-LocalUser -Name 'soporte.temp' -WhatIf
```

`Remove-LocalUser` no se puede deshacer. Antes de eliminar se exporta la información necesaria y se confirma que la cuenta no es una cuenta de servicio.

## 9. Procedimiento paso a paso: diagnóstico de lentitud

**Objetivo**: identificar la causa probable de lentitud en un equipo sin borrar datos ni cerrar aplicaciones sin permiso.

**Requisitos**: acceso local o remoto, permisos de lectura, autorización del usuario y una carpeta para evidencias.

**Preparación**:

1. Registrar usuario, equipo, hora de inicio y descripción del problema.
2. Preguntar desde cuándo ocurre, si empezó tras una actualización o instalación y si afecta a otros equipos.
3. Guardar la evidencia antes de reiniciar: procesos, memoria, disco y eventos.
4. Confirmar si hay trabajo sin guardar antes de cualquier cierre.

**Pasos**:

```powershell
$salida = 'C:\AndesTI\Diagnosticos'
New-Item -ItemType Directory -Path $salida -Force | Out-Null
$sello = Get-Date -Format 'yyyyMMdd-HHmmss'

Get-CimInstance Win32_OperatingSystem |
    Select-Object Caption, Version, LastBootUpTime, FreePhysicalMemory, TotalVisibleMemorySize |
    Export-Csv "$salida\os-$sello.csv" -NoTypeInformation -Encoding UTF8 -Delimiter ';'

Get-Process |
    Sort-Object WorkingSet64 -Descending |
    Select-Object -First 25 Name, Id, CPU, WorkingSet64, StartTime |
    Export-Csv "$salida\procesos-$sello.csv" -NoTypeInformation -Encoding UTF8 -Delimiter ';'

Get-Service |
    Where-Object Status -eq 'Stopped' |
    Select-Object Name, DisplayName, StartType |
    Export-Csv "$salida\servicios-$sello.csv" -NoTypeInformation -Encoding UTF8 -Delimiter ';'

Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" |
    Select-Object DeviceID, Size, FreeSpace |
    Export-Csv "$salida\discos-$sello.csv" -NoTypeInformation -Encoding UTF8 -Delimiter ';'

Get-WinEvent -FilterHashtable @{ LogName = 'System'; Level = 2; StartTime = (Get-Date).AddHours(-24) } -MaxEvents 100 |
    Select-Object TimeCreated, Id, ProviderName, Message |
    Export-Csv "$salida\eventos-$sello.csv" -NoTypeInformation -Encoding UTF8 -Delimiter ';'
```

**Verificación**: revisar que los cinco CSV existan, que tengan filas y que la hora corresponda al incidente. Comparar memoria libre, disco libre y procesos antes y después de una acción autorizada.

**Errores esperados**: acceso denegado a procesos protegidos, eventos de seguridad sin permisos, disco lleno que impide escribir el CSV y `Get-CimInstance` bloqueado por firewall en un equipo remoto.

## 10. Comandos y salida

| Comando | Salida | Interpretación |
|---|---|---|
| `Get-CimInstance Win32_OperatingSystem` | Versión, memoria, arranque | Contexto del equipo |
| `Get-Process` | Procesos con CPU y memoria | Consumo acumulado y actual |
| `Get-Service` | Estado y tipo de inicio | Servicios detenidos o manuales |
| `Get-CimInstance Win32_LogicalDisk` | Tamaño y espacio libre | Riesgo de disco lleno |
| `Get-NetIPConfiguration` | IP, gateway y DNS | Configuración de red |
| `Get-WinEvent` | Eventos filtrados | Errores y auditoría |
| `Get-LocalUser` | Cuentas locales | Estado y última sesión |
| `Get-Acl` | Propietario y reglas | Permisos efectivos |

## 11. Diagnóstico de problemas

| Síntoma | Hipótesis | Comprobación | Acción |
|---|---|---|---|
| Equipo lento | Proceso o disco saturado | Procesos por memoria y uso actual de CPU; espacio libre | Cerrar aplicación con autorización o liberar espacio |
| Servicio no inicia | Dependencia o cuenta | `Get-Service` y `Win32_Service` | Revisar dependencias, cuenta y registro de eventos |
| Sin red | IP, gateway, DNS o firewall | `Get-NetIPConfiguration`, `Test-NetConnection` | Corregir configuración o escalar a red |
| Disco lleno | Logs, temporales, actualizaciones | Archivos más grandes por fecha | Limpiar con `-WhatIf` y autorización |
| Usuario no puede iniciar sesión | Cuenta local deshabilitada o bloqueada | `Get-LocalUser`, eventos 4625/4740 | Validar identidad y reactivar según política |
| Permiso denegado a carpeta | ACL o grupo | `Get-Acl` y pertenencia | Corregir grupo, no permisos individuales |
| Eventos ausentes | Auditoría deshabilitada o log rotado | `Get-WinEvent -ListLog Security` | Revisar política de auditoría |

## 12. Buenas prácticas y seguridad

- Diagnosticar antes de actuar; no reiniciar como primera medida.
- Registrar hora y estado antes de cualquier cambio.
- Usar `-WhatIf` y `-Confirm` en acciones destructivas.
- No cerrar procesos ni servicios críticos sin autorización.
- No borrar archivos de usuario, respaldos, logs de auditoría o evidencias.
- Revisar dependencias antes de detener un servicio.
- Usar grupos para permisos, no cuentas individuales.
- Ejecutar con la cuenta de soporte, no con una cuenta de administrador de dominio.
- Documentar cada acción y su reversión.
- Tratar la información de usuarios y equipos como dato sensible.

## 13. Errores que debe evitar un profesional

1. Interpretar `CPU` de `Get-Process` como porcentaje actual.
2. Detener un servicio con `-Force` sin revisar dependencias.
3. Borrar `C:\Temp` completo porque “es temporal”.
4. Cambiar permisos NTFS con `icacls` sin respaldo de la ACL.
5. Deshabilitar la auditoría para “limpiar” eventos.
6. Crear cuentas locales sin expiración ni justificación.
7. Usar `Administrators` como nombre fijo en un Windows en español.
8. Confundir un ping fallido con un servicio caído.
9. Ejecutar `Get-WinEvent` sobre Security sin permisos y asumir que no hay eventos.
10. Reiniciar un servidor en horario productivo sin ventana de cambio.

## 14. Ejemplo práctico guiado: reporte de estado del equipo

```powershell
[CmdletBinding()]
param(
    [string]$Salida = 'C:\AndesTI\Diagnosticos'
)

$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Path $Salida -Force | Out-Null
$sello = Get-Date -Format 'yyyyMMdd-HHmmss'

$os = Get-CimInstance Win32_OperatingSystem
$discos = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3"
$servicios = Get-Service | Where-Object Status -eq 'Stopped'

$resumen = [pscustomobject]@{
    Equipo      = $env:COMPUTERNAME
    Usuario     = $env:USERNAME
    Windows     = $os.Caption
    Version     = $os.Version
    UptimeDias  = [math]::Round(((Get-Date) - $os.LastBootUpTime).TotalDays, 2)
    RAMTotalGB  = [math]::Round($os.TotalVisibleMemorySize / 1MB, 2)
    RAMLibreGB  = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
    DiscosBajos = ($discos | Where-Object { ($_.FreeSpace / $_.Size) -lt 0.15 }).Count
    ServiciosDetenidos = $servicios.Count
    Fecha       = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
}

$resumen | Format-List
$resumen | Export-Csv "$Salida\resumen-$sello.csv" -NoTypeInformation -Encoding UTF8 -Delimiter ';'
$discos | Select-Object DeviceID, Size, FreeSpace |
    Export-Csv "$Salida\discos-$sello.csv" -NoTypeInformation -Encoding UTF8 -Delimiter ';'
```

El script devuelve un resumen legible y dos CSV. No modifica el equipo. `DiscosBajos` cuenta unidades con menos de 15 % libre; el umbral es una política de Andes Soluciones y debe ajustarse según el tipo de equipo.

## 15. Preguntas de repaso

1. ¿Por qué se prefiere `Get-CimInstance` sobre `Get-WmiObject`?
2. ¿Qué diferencia hay entre `CPU` y `PercentProcessorTime`?
3. ¿Cómo se consultan las dependencias de un servicio?
4. ¿Qué significa el SID `S-1-5-32-544`?
5. ¿Por qué un ping fallido no confirma que un servicio esté caído?
6. ¿Qué precauciones se toman antes de borrar archivos temporales?
7. ¿Qué eventos de seguridad indican un bloqueo de cuenta?
8. ¿Cómo se verifica que un CSV de diagnóstico tiene datos?

## 16. Referencias

- [Get-CimInstance](https://learn.microsoft.com/es-es/powershell/module/cimcmdlets/get-ciminstance) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-Process](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.management/get-process) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-Service](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.management/get-service) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-WinEvent](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.diagnostics/get-winevent) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-LocalUser](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.localaccounts/get-localuser) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-Acl](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.security/get-acl) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-NetIPConfiguration](https://learn.microsoft.com/es-es/powershell/module/nettcpip/get-netipconfiguration) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-PhysicalDisk](https://learn.microsoft.com/es-es/powershell/module/storage/get-physicaldisk) — Microsoft Learn. Consultado: 2026-12-11.
