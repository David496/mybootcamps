# 02 — Administración remota y tareas programadas

Este documento construye la segunda parte del kit: altas de usuarios en Active Directory desde un CSV, desbloqueo de cuentas, mantenimiento remoto de equipos y registro de una tarea programada. Todos los scripts con cambios admiten `-WhatIf` y registran su ejecución.

---

## 1. Objetivo

Reducir el trabajo manual del soporte sin perder control ni trazabilidad:

- Crear usuarios de forma consistente y con los grupos correctos.
- Desbloquear cuentas con evidencia y sin privilegios excesivos.
- Ejecutar mantenimiento en varios equipos desde una sola consola.
- Programar el inventario semanal o diario.

---

## 2. Prerrequisitos

| Requisito | Verificación |
|---|---|
| Dominio `andes.local` operativo | `Get-ADDomain` |
| OU `OU=Usuarios,OU=Andes,DC=andes,DC=local` | `Get-ADOrganizationalUnit -Filter *` |
| Grupos `GG-Finanzas`, `GG-Ventas`, `GG-TI`, `GG-Gerencia` | `Get-ADGroup -Filter *` |
| RSAT en el equipo del técnico | `Get-Module -ListAvailable ActiveDirectory` |
| WinRM habilitado en los equipos destino | `Test-WSMan -ComputerName CL01` |
| Cuenta de soporte delegada | Puede resetear contraseñas y leer usuarios |
| Carpeta `C:\Soporte` con permisos | `Test-Path C:\Soporte` |

---

## 3. Script 1 — Alta de usuarios desde CSV

Guardar como `scripts/New-ADUsuarioDesdeCSV.ps1`.

### Formato del CSV

`config/altas-ejemplo.csv`:

```csv
Nombre,Apellido,SamAccountName,Area,Puesto,Jefe,Grupos
Ana,Ríos,arios,Finanzas,Analista de cuentas,atorres,GG-Finanzas
Marco,Salazar,msalazar,Ventas,Ejecutivo comercial,lramos,GG-Ventas
Lucía,Paredes,lparedes,TI,Soporte L1,cmendoza,GG-TI
```

### Código

```powershell
<#
.SYNOPSIS
    Crea usuarios de Active Directory desde un CSV, con OU y grupos por área.
.DESCRIPTION
    Valida cada fila, evita duplicados y registra el resultado. Requiere el módulo
    ActiveDirectory y permisos delegados para crear usuarios en la OU indicada.
.PARAMETER CsvPath
    Ruta del CSV de altas.
.PARAMETER BaseOU
    OU raíz donde están las OU de área. Por defecto: OU=Usuarios,OU=Andes,DC=andes,DC=local
.PARAMETER Domain
    Sufijo UPN. Por defecto: andes.local
.EXAMPLE
    .\New-ADUsuarioDesdeCSV.ps1 -CsvPath ..\config\altas-ejemplo.csv -WhatIf
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory)]
    [string]$CsvPath,
    [string]$BaseOU = "OU=Usuarios,OU=Andes,DC=andes,DC=local",
    [string]$Domain = "andes.local",
    [string]$LogPath = (Join-Path $PSScriptRoot "..\logs\altas-usuarios.log")
)

$ErrorActionPreference = "Stop"

function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $dir = Split-Path $LogPath -Parent
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    Add-Content -Path $LogPath -Value ("{0} [{1}] {2}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Level, $Message) -Encoding UTF8
}

if (-not (Test-Path $CsvPath)) { throw "No existe el CSV: $CsvPath" }
if (-not (Get-Module -ListAvailable ActiveDirectory)) { throw "Falta el módulo ActiveDirectory (RSAT)." }

$areas = @{
    "Finanzas" = "OU=Finanzas,$BaseOU"
    "Ventas"   = "OU=Ventas,$BaseOU"
    "TI"       = "OU=TI,$BaseOU"
    "Gerencia" = "OU=Gerencia,$BaseOU"
}

$filas = Import-Csv -Path $CsvPath
$password = Read-Host "Contraseña temporal para los nuevos usuarios" -AsSecureString
$creados = 0
$omitidos = 0
$errores = 0

foreach ($fila in $filas) {
    $sam = $fila.SamAccountName.Trim().ToLower()
    $area = $fila.Area.Trim()
    try {
        if (-not $sam -or -not $fila.Nombre -or -not $fila.Apellido) {
            throw "Fila incompleta: Nombre, Apellido y SamAccountName son obligatorios."
        }
        if (-not $areas.ContainsKey($area)) { throw "Área no configurada: $area" }
        if (-not (Get-ADOrganizationalUnit -Identity $areas[$area] -ErrorAction SilentlyContinue)) {
            throw "No existe la OU: $($areas[$area])"
        }

        $existente = Get-ADUser -Filter "SamAccountName -eq '$sam'" -ErrorAction SilentlyContinue
        if ($existente) {
            Write-Log "OMITIDO: $sam ya existe" "WARN"
            $omitidos++
            continue
        }

        $grupo = "GG-$area"
        if (-not (Get-ADGroup -Identity $grupo -ErrorAction SilentlyContinue)) {
            throw "No existe el grupo: $grupo"
        }

        if ($PSCmdlet.ShouldProcess($sam, "Crear usuario en $($areas[$area])")) {
            $parametros = @{
                Name                  = "$($fila.Nombre) $($fila.Apellido)"
                GivenName             = $fila.Nombre
                Surname               = $fila.Apellido
                DisplayName           = "$($fila.Nombre) $($fila.Apellido)"
                SamAccountName        = $sam
                UserPrincipalName     = "$sam@$Domain"
                EmailAddress          = "$sam@andes.com.pe"
                Path                  = $areas[$area]
                AccountPassword       = $password
                Enabled               = $true
                ChangePasswordAtLogon = $true
                Department            = $area
                Title                 = $fila.Puesto
            }

            if ($fila.Jefe) {
                $jefe = Get-ADUser -Identity $fila.Jefe -ErrorAction SilentlyContinue
                if ($jefe) { $parametros.Manager = $jefe.DistinguishedName }
                else { Write-Log "Jefe no encontrado para $sam : $($fila.Jefe)" "WARN" }
            }

            New-ADUser @parametros
            Add-ADGroupMember -Identity $grupo -Members $sam

            if ($fila.Grupos) {
                foreach ($g in ($fila.Grupos -split ";")) {
                    $g = $g.Trim()
                    if ($g -and (Get-ADGroup -Identity $g -ErrorAction SilentlyContinue)) {
                        Add-ADGroupMember -Identity $g -Members $sam
                    } elseif ($g) {
                        Write-Log "Grupo adicional no encontrado para $sam : $g" "WARN"
                    }
                }
            }

            Write-Log "CREADO: $sam en $area, grupo $grupo"
            $creados++
        }
    }
    catch {
        Write-Log "ERROR en $sam : $($_.Exception.Message)" "ERROR"
        $errores++
    }
}

Write-Log "Resumen: creados=$creados omitidos=$omitidos errores=$errores"
[pscustomobject]@{
    Creados  = $creados
    Omitidos = $omitidos
    Errores  = $errores
}
```

### Ejecución segura

```powershell
# 1. Simular
.\New-ADUsuarioDesdeCSV.ps1 -CsvPath "..\config\altas-ejemplo.csv" -WhatIf

# 2. Ejecutar en el laboratorio
.\New-ADUsuarioDesdeCSV.ps1 -CsvPath "..\config\altas-ejemplo.csv"

# 3. Verificar
Get-ADUser arios -Properties Department, Title, Manager | Select-Object Name, Department, Title, Manager
Get-ADGroupMember GG-Finanzas | Select-Object Name
```

**Verificación:** el usuario existe, está habilitado, pertenece a `GG-Finanzas` y no existe un duplicado al volver a ejecutar.

---

## 4. Script 2 — Desbloqueo controlado de cuentas

Guardar como `scripts/Unlock-ADCuentas.ps1`.

```powershell
<#
.SYNOPSIS
    Desbloquea cuentas bloqueadas de Active Directory y registra la acción.
.DESCRIPTION
    Busca cuentas bloqueadas, muestra el impacto y solicita confirmación si se
    usa -Confirm. Con -WhatIf solo enumera las cuentas.
.EXAMPLE
    .\Unlock-ADCuentas.ps1 -WhatIf
.EXAMPLE
    .\Unlock-ADCuentas.ps1 -Confirm:$false
#>
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = "Medium")]
param(
    [string]$LogPath = (Join-Path $PSScriptRoot "..\logs\desbloqueos.log")
)

$ErrorActionPreference = "Stop"

function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $dir = Split-Path $LogPath -Parent
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    Add-Content -Path $LogPath -Value ("{0} [{1}] {2}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Level, $Message) -Encoding UTF8
}

$bloqueadas = Search-ADAccount -LockedOut -UsersOnly
if (-not $bloqueadas) {
    Write-Host "No hay cuentas bloqueadas." -ForegroundColor Green
    return
}

foreach ($cuenta in $bloqueadas) {
    if ($PSCmdlet.ShouldProcess($cuenta.SamAccountName, "Desbloquear cuenta")) {
        try {
            Unlock-ADAccount -Identity $cuenta.SamAccountName
            Write-Log "DESBLOQUEADA: $($cuenta.SamAccountName)"
            [pscustomobject]@{ Cuenta = $cuenta.SamAccountName; Estado = "Desbloqueada"; Fecha = Get-Date }
        }
        catch {
            Write-Log "ERROR al desbloquear $($cuenta.SamAccountName): $($_.Exception.Message)" "ERROR"
            [pscustomobject]@{ Cuenta = $cuenta.SamAccountName; Estado = "Error"; Fecha = Get-Date }
        }
    }
}
```

**Buenas prácticas:**

- Verificar la identidad del usuario antes de desbloquear, según el procedimiento de la organización.
- Revisar el evento de bloqueo (`4740`) para descartar un ataque de fuerza bruta.
- No desbloquear de forma masiva sin revisar el origen.

```powershell
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4740} -MaxEvents 5 |
  Select-Object TimeCreated, Message
```

---

## 5. Script 3 — Mantenimiento remoto controlado

Guardar como `scripts/Invoke-MantenimientoEquipos.ps1`.

```powershell
<#
.SYNOPSIS
    Ejecuta mantenimiento básico en equipos remotos: temporales, spooler y disco.
.DESCRIPTION
    Elimina archivos de la carpeta Temp con más de N días, verifica el servicio
    Spooler y reporta el espacio libre. Requiere WinRM y permisos de administrador
    local en los equipos destino.
.PARAMETER ComputerName
    Lista de equipos.
.PARAMETER DiasTemporales
    Antigüedad mínima de los archivos a eliminar. Por defecto: 7.
.PARAMETER ReiniciarSpooler
    Reinicia el servicio Spooler si está detenido o con errores.
.EXAMPLE
    .\Invoke-MantenimientoEquipos.ps1 -ComputerName CL01,CL02 -WhatIf
#>
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = "Medium")]
param(
    [Parameter(Mandatory)]
    [string[]]$ComputerName,
    [ValidateRange(1,365)][int]$DiasTemporales = 7,
    [switch]$ReiniciarSpooler,
    [string]$LogPath = (Join-Path $PSScriptRoot "..\logs\mantenimiento.log")
)

$ErrorActionPreference = "Stop"

function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $dir = Split-Path $LogPath -Parent
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    Add-Content -Path $LogPath -Value ("{0} [{1}] {2}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Level, $Message) -Encoding UTF8
}

$bloque = {
    param($dias, $reiniciarSpooler)
    $temp = Join-Path $env:WINDIR "Temp"
    $limpiados = 0
    $errores = 0
    try {
        $archivos = Get-ChildItem -Path $temp -Recurse -Force -File -ErrorAction SilentlyContinue |
                    Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-$dias) }
        foreach ($a in $archivos) {
            try {
                Remove-Item -Path $a.FullName -Force -ErrorAction Stop
                $limpiados++
            } catch {
                $errores++
            }
        }
    } catch {
        $errores++
    }

    $spooler = Get-Service -Name Spooler -ErrorAction SilentlyContinue
    if ($spooler) {
        if ($reiniciarSpooler) {
            Restart-Service -Name Spooler -Force -ErrorAction SilentlyContinue
        } elseif ($spooler.Status -ne "Running") {
            Start-Service -Name Spooler -ErrorAction SilentlyContinue
        }
        $spooler.Refresh()
    }

    $disco = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'" -ErrorAction SilentlyContinue
    [pscustomobject]@{
        Equipo          = $env:COMPUTERNAME
        ArchivosLimpiados = $limpiados
        ErroresLimpieza = $errores
        Spooler         = if ($spooler) { $spooler.Status } else { "No encontrado" }
        DiscoLibreGB    = if ($disco) { [math]::Round($disco.FreeSpace/1GB,1) } else { $null }
        Fecha           = Get-Date
    }
}

$resultados = foreach ($equipo in $ComputerName) {
    try {
        if (-not (Test-WSMan -ComputerName $equipo -ErrorAction Stop)) {
            throw "WinRM no responde"
        }
        if ($PSCmdlet.ShouldProcess($equipo, "Limpiar temporales y revisar Spooler")) {
            Invoke-Command -ComputerName $equipo -ScriptBlock $bloque `
                -ArgumentList $DiasTemporales, $ReiniciarSpooler.IsPresent -ErrorAction Stop
            Write-Log "OK: $equipo"
        }
    }
    catch {
        Write-Log "ERROR en $equipo : $($_.Exception.Message)" "ERROR"
        [pscustomobject]@{
            Equipo = $equipo; ArchivosLimpiados = $null; ErroresLimpieza = $null;
            Spooler = "ERROR"; DiscoLibreGB = $null; Fecha = Get-Date
        }
    }
}

$resultados | Format-Table -AutoSize
$resultados | Export-Csv -Path (Join-Path $PSScriptRoot "..\reportes\mantenimiento.csv") -NoTypeInformation -Encoding UTF8
```

**Advertencia:** la limpieza de `%WINDIR%\Temp` puede afectar aplicaciones en uso. Ejecutar primero en un piloto, fuera del horario de atención, y revisar el resultado. No se eliminan carpetas, solo archivos con antigüedad mayor al umbral.

---

## 6. Script 4 — Tarea programada de inventario

Guardar como `scripts/Register-TareaInventario.ps1`.

```powershell
<#
.SYNOPSIS
    Registra una tarea diaria que ejecuta el inventario de flota.
.PARAMETER ScriptPath
    Ruta de Get-InventarioFlota.ps1.
.PARAMETER ComputerListPath
    Ruta de equipos.txt.
.PARAMETER Hora
    Hora de ejecución diaria, formato HH:mm. Por defecto: 06:30.
.EXAMPLE
    .\Register-TareaInventario.ps1 -ScriptPath .\Get-InventarioFlota.ps1 `
      -ComputerListPath ..\config\equipos.txt -Hora "06:30"
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory)][string]$ScriptPath,
    [Parameter(Mandatory)][string]$ComputerListPath,
    [ValidatePattern("^\d{2}:\d{2}$")][string]$Hora = "06:30",
    [string]$TaskName = "Andes-Inventario-Diario"
)

$ErrorActionPreference = "Stop"
if (-not (Test-Path $ScriptPath)) { throw "No existe el script: $ScriptPath" }
if (-not (Test-Path $ComputerListPath)) { throw "No existe la lista: $ComputerListPath" }

$argumentos = "-NoProfile -ExecutionPolicy Bypass -File `"$ScriptPath`" -ComputerListPath `"$ComputerListPath`""
$accion = New-ScheduledTaskAction -Execute "pwsh.exe" -Argument $argumentos
$disparador = New-ScheduledTaskTrigger -Daily -At $Hora
$ajustes = New-ScheduledTaskSettingsSet -StartWhenAvailable -DontStopIfGoingOnBatteries -AllowStartIfOnBatteries

if ($PSCmdlet.ShouldProcess($TaskName, "Registrar tarea diaria a las $Hora")) {
    Register-ScheduledTask -TaskName $TaskName -Action $accion -Trigger $disparador `
        -Settings $ajustes -Description "Inventario diario de flota - Andes Soluciones"
    Write-Host "Tarea registrada: $TaskName" -ForegroundColor Green
}

Get-ScheduledTask -TaskName $TaskName | Select-Object TaskName, State
```

### Verificación

```powershell
Start-ScheduledTask -TaskName "Andes-Inventario-Diario"
Get-ScheduledTaskInfo -TaskName "Andes-Inventario-Diario" | Select-Object LastRunTime, LastTaskResult
Get-Content "..\logs\inventario-flota.log" -Tail 20
```

**Resultado esperado:** `LastTaskResult = 0` y un CSV actualizado en `reportes/`. Si la tarea se ejecuta como usuario sin sesión, la cuenta necesita permiso de acceso a la red y a la lista de equipos.

---

## 7. Configuración de WinRM

### En el equipo destino (una vez, con autorización)

```powershell
Enable-PSRemoting -Force
Set-NetFirewallRule -DisplayGroup "Windows Remote Management" -Enabled True
winrm quickconfig
Get-NetFirewallRule -DisplayGroup "Windows Remote Management" | Select-Object DisplayName, Enabled
```

### En el equipo de administración

```powershell
Test-WSMan -ComputerName CL01
$sesion = New-PSSession -ComputerName CL01
Invoke-Command -Session $sesion -ScriptBlock { hostname; whoami }
Remove-PSSession $sesion
```

**En dominio:** usar autenticación Kerberos/Negotiate y no `TrustedHosts`. **En laboratorio sin dominio:** `TrustedHosts` solo con IPs concretas, nunca `*`, y solo en una red aislada.

```powershell
# Solo laboratorio aislado
Set-Item WSMan:\localhost\Client\TrustedHosts -Value "192.168.10.50,192.168.10.51"
Restart-Service WinRM
```

---

## 8. Diagnóstico

| Síntoma | Causa probable | Solución |
|---|---|---|
| `New-ADUser` acceso denegado | Cuenta sin delegación en la OU | Revisar delegación o usar cuenta autorizada |
| UPN duplicado | Sam repetido o sufijo incorrecto | Verificar `Get-ADUser -Filter` |
| `Add-ADGroupMember` falla | Grupo inexistente o cuenta no habilitada | Crear grupo, habilitar cuenta |
| `ShouldProcess` no muestra nada | Falta `-WhatIf` o el script no lo soporta | Revisar `SupportsShouldProcess` |
| WinRM no responde | Servicio detenido, firewall, red | `Enable-PSRemoting`, puerto 5985 |
| Error de doble salto | Credenciales no delegadas | Usar CredSSP solo con aprobación o ejecutar local |
| Tarea no genera CSV | Ruta relativa o permisos | Usar rutas absolutas y cuenta con acceso |
| Log vacío | Directorio inexistente | El script crea el directorio; revisar permisos |
| Spooler no reinicia | Dependencias o trabajos atascados | Revisar cola y dependencias |

---

## 9. Seguridad

- Ejecutar con una cuenta de soporte delegada, no con `Domain Admin`.
- No guardar la contraseña temporal en el CSV ni en el log.
- Usar `-WhatIf` antes de cualquier cambio masivo.
- Revisar el CSV de altas antes de ejecutar: nombres, áreas, jefes y grupos.
- Limitar WinRM a la VLAN de administración.
- Firmar los scripts si la política de la organización lo exige.
- Auditar los cambios en AD y conservar los logs.
- Probar en un equipo piloto antes de aplicar a toda la flota.
- Documentar el rollback: deshabilitar el usuario, quitar del grupo o restaurar la tarea.

---

## 10. Validación

| Prueba | Comando | Criterio |
|---|---|---|
| Alta simulada | `-WhatIf` | No crea usuarios, muestra acciones |
| Alta real | Ejecutar CSV | Usuario y grupo correctos |
| Duplicado | Repetir CSV | No duplica, registra omisión |
| Desbloqueo | `Lock-ADAccount` + script | Cuenta desbloqueada y log |
| Mantenimiento | `-WhatIf` y luego real | Limpia solo archivos antiguos |
| Tarea | `Start-ScheduledTask` | `LastTaskResult = 0` |
| Logs | Revisar carpeta | Fecha, nivel y mensaje |

---

## 11. Entregables

- `New-ADUsuarioDesdeCSV.ps1` y CSV de ejemplo.
- `Unlock-ADCuentas.ps1`.
- `Invoke-MantenimientoEquipos.ps1`.
- `Register-TareaInventario.ps1`.
- Evidencia de alta, desbloqueo y tarea programada.
- Log de cada ejecución.
- Procedimiento de rollback.

---

## 12. Referencias

- [New-ADUser](https://learn.microsoft.com/powershell/module/activedirectory/new-aduser) — Microsoft Learn. Consultado: 2026-12-11.
- [Add-ADGroupMember](https://learn.microsoft.com/powershell/module/activedirectory/add-adgroupmember) — Microsoft Learn. Consultado: 2026-12-11.
- [Unlock-ADAccount](https://learn.microsoft.com/powershell/module/activedirectory/unlock-adaccount) — Microsoft Learn. Consultado: 2026-12-11.
- [Invoke-Command](https://learn.microsoft.com/powershell/module/microsoft.powershell.core/invoke-command) — Microsoft Learn. Consultado: 2026-12-11.
- [about_ShouldProcess](https://learn.microsoft.com/en-us/powershell/scripting/learn/deep-dives/everything-about-shouldprocess) — Microsoft Learn. Consultado: 2026-12-11.
- [Register-ScheduledTask](https://learn.microsoft.com/powershell/module/scheduledtasks/register-scheduledtask) — Microsoft Learn. Consultado: 2026-12-11.
- [Módulo 15 — PowerShell](../../15-powershell-automatizacion/README.md)
- [Módulo 07 — Active Directory](../../07-active-directory/README.md)
