# 01 — Inventario y reportes

Este documento construye la primera parte del kit: scripts que leen información del equipo, consolidan una flota y generan reportes útiles para soporte e inventario. Todos los scripts son de solo lectura salvo que se indique lo contrario.

---

## 1. Objetivo

Automatizar la recolección de datos de hardware, sistema operativo, discos y red para:

- Reducir el tiempo de inventario manual.
- Detectar equipos con poco espacio o datos incompletos.
- Alimentar una hoja de inventario o una CMDB.
- Generar evidencia para mantenimiento y auditoría.

---

## 2. Modelo de datos

| Campo | Fuente | Ejemplo |
|---|---|---|
| Equipo | `$env:COMPUTERNAME` | `CL01` |
| Usuario | `Win32_ComputerSystem.UserName` | `ANDES\atorres` |
| Dominio | `Win32_ComputerSystem.Domain` | `andes.local` |
| Fabricante / Modelo | `Win32_ComputerSystem` | `Dell Inc. / OptiPlex 7010` |
| Serie | `Win32_BIOS.SerialNumber` | `ABC1234` |
| SO / Versión | `Win32_OperatingSystem` | `Windows 11 Pro / 10.0.22631` |
| CPU / Núcleos / Hilos | `Win32_Processor` | `Intel Core i5 / 6 / 12` |
| RAM GB | `TotalPhysicalMemory` | `16` |
| Discos | `Win32_LogicalDisk` | `C: 120/237 GB` |
| IP / MAC / Gateway / DNS | `Get-NetIPConfiguration` | `192.168.10.101` |
| Último arranque | `LastBootUpTime` | `2026-11-30 08:12` |
| Fecha de inventario | `Get-Date` | `2026-12-11 09:00` |

---

## 3. Script 1 — Inventario local

Guardar como `scripts/Get-InventarioEquipo.ps1`.

```powershell
<#
.SYNOPSIS
    Recopila el inventario de un equipo Windows y lo exporta a CSV.
.DESCRIPTION
    Consulta hardware, sistema operativo, discos y red mediante CIM y cmdlets
    de red. No modifica la configuración del equipo.
.PARAMETER OutputPath
    Ruta del CSV de salida. Por defecto: ..\reportes\inventario-<EQUIPO>.csv
.PARAMETER Append
    Agrega una fila al CSV existente en lugar de sobrescribirlo.
.EXAMPLE
    .\Get-InventarioEquipo.ps1 -OutputPath .\reportes\CL01.csv
#>
[CmdletBinding()]
param(
    [string]$OutputPath = (Join-Path $PSScriptRoot "..\reportes\inventario-$env:COMPUTERNAME.csv"),
    [switch]$Append,
    [string]$LogPath = (Join-Path $PSScriptRoot "..\logs\inventario.log")
)

$ErrorActionPreference = "Stop"

function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $dir = Split-Path $LogPath -Parent
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    $line = "{0} [{1}] {2}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Level, $Message
    Add-Content -Path $LogPath -Value $line -Encoding UTF8
}

try {
    Write-Log "Inicio de inventario en $env:COMPUTERNAME"

    $os    = Get-CimInstance Win32_OperatingSystem
    $cs    = Get-CimInstance Win32_ComputerSystem
    $bios  = Get-CimInstance Win32_BIOS
    $cpu   = Get-CimInstance Win32_Processor | Select-Object -First 1
    $discos = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3"
    $adaptador = Get-NetAdapter | Where-Object Status -eq "Up" | Select-Object -First 1
    $net   = Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway } | Select-Object -First 1

    $infoDiscos = ($discos | ForEach-Object {
        "{0} {1:N1}/{2:N1} GB" -f $_.DeviceID, ($_.FreeSpace/1GB), ($_.Size/1GB)
    }) -join "; "

    $ip = if ($net) { ($net.IPv4Address.IPAddress -join ",") } else { "" }
    $gw = if ($net) { ($net.IPv4DefaultGateway.NextHop -join ",") } else { "" }
    $dns = if ($net) { ($net.DNSServer.ServerAddresses -join ",") } else { "" }

    $registro = [pscustomobject]@{
        Equipo           = $env:COMPUTERNAME
        Usuario          = $cs.UserName
        Dominio          = $cs.Domain
        Fabricante       = $cs.Manufacturer
        Modelo           = $cs.Model
        Serie            = $bios.SerialNumber
        SistemaOperativo = $os.Caption
        VersionSO        = $os.Version
        Arquitectura     = $os.OSArchitecture
        CPU              = $cpu.Name
        Nucleos          = $cpu.NumberOfCores
        Hilos            = $cpu.NumberOfLogicalProcessors
        RAMGB            = [math]::Round($cs.TotalPhysicalMemory/1GB, 1)
        Discos           = $infoDiscos
        Adaptador        = if ($adaptador) { $adaptador.Name } else { "" }
        MAC              = if ($adaptador) { $adaptador.MacAddress } else { "" }
        IP               = $ip
        Gateway          = $gw
        DNS              = $dns
        UltimoArranque   = $os.LastBootUpTime
        FechaInventario  = Get-Date
    }

    $dir = Split-Path $OutputPath -Parent
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }

    if ($Append) {
        $registro | Export-Csv -Path $OutputPath -NoTypeInformation -Encoding UTF8 -Append
    } else {
        $registro | Export-Csv -Path $OutputPath -NoTypeInformation -Encoding UTF8
    }

    Write-Log "Inventario completado: $OutputPath"
    $registro
}
catch {
    Write-Log "ERROR: $($_.Exception.Message)" "ERROR"
    throw
}
```

### Ejecución

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\Get-InventarioEquipo.ps1 -OutputPath ".\reportes\CL01.csv"
Import-Csv ".\reportes\CL01.csv" | Format-List
```

**Verificación:** el CSV debe tener una fila y todas las columnas; `Serie`, `IP` y `RAMGB` no deben estar vacíos en un equipo físico o VM correctamente configurada.

---

## 4. Script 2 — Inventario de flota por WinRM

Guardar como `scripts/Get-InventarioFlota.ps1`.

```powershell
<#
.SYNOPSIS
    Inventaría una lista de equipos Windows de forma remota y genera CSV/HTML.
.PARAMETER ComputerListPath
    Archivo de texto con un equipo por línea. Ignora líneas vacías y comentarios (#).
.PARAMETER OutputPath
    Ruta del CSV consolidado.
.PARAMETER HtmlPath
    Ruta del reporte HTML.
.PARAMETER Credential
    Credencial opcional para WinRM. Si se omite, usa la sesión actual.
.EXAMPLE
    .\Get-InventarioFlota.ps1 -ComputerListPath ..\config\equipos.txt
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$ComputerListPath,
    [string]$OutputPath = (Join-Path $PSScriptRoot "..\reportes\inventario-flota.csv"),
    [string]$HtmlPath = (Join-Path $PSScriptRoot "..\reportes\inventario-flota.html"),
    [System.Management.Automation.PSCredential]$Credential,
    [string]$LogPath = (Join-Path $PSScriptRoot "..\logs\inventario-flota.log")
)

$ErrorActionPreference = "Stop"

function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $dir = Split-Path $LogPath -Parent
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    Add-Content -Path $LogPath -Value ("{0} [{1}] {2}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Level, $Message) -Encoding UTF8
}

if (-not (Test-Path $ComputerListPath)) { throw "No existe la lista: $ComputerListPath" }

$equipos = Get-Content $ComputerListPath |
    ForEach-Object { $_.Trim() } |
    Where-Object { $_ -and -not $_.StartsWith("#") } |
    Select-Object -Unique

Write-Log "Inicio de inventario de flota: $($equipos.Count) equipos"

$bloque = {
    $os = Get-CimInstance Win32_OperatingSystem
    $cs = Get-CimInstance Win32_ComputerSystem
    $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
    $discos = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3"
    $net = Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway } | Select-Object -First 1
    [pscustomobject]@{
        Equipo          = $env:COMPUTERNAME
        Usuario         = $cs.UserName
        SistemaOperativo= $os.Caption
        VersionSO       = $os.Version
        CPU             = $cpu.Name
        Nucleos         = $cpu.NumberOfCores
        RAMGB           = [math]::Round($cs.TotalPhysicalMemory/1GB,1)
        DiscoLibreGB    = [math]::Round(($discos | Measure-Object FreeSpace -Sum).Sum/1GB,1)
        DiscoTotalGB    = [math]::Round(($discos | Measure-Object Size -Sum).Sum/1GB,1)
        IP              = if ($net) { ($net.IPv4Address.IPAddress -join ",") } else { "" }
        UltimoArranque  = $os.LastBootUpTime
        Fecha           = Get-Date
    }
}

$resultados = foreach ($equipo in $equipos) {
    Write-Host "Consultando $equipo..." -ForegroundColor Cyan
    try {
        $params = @{
            ComputerName = $equipo
            ScriptBlock  = $bloque
            ErrorAction  = "Stop"
        }
        if ($Credential) { $params.Credential = $Credential }

        $ok = Test-WSMan -ComputerName $equipo -ErrorAction Stop
        Invoke-Command @params
        Write-Log "OK: $equipo"
    }
    catch {
        Write-Log "ERROR en $equipo : $($_.Exception.Message)" "ERROR"
        [pscustomobject]@{
            Equipo          = $equipo
            Usuario         = ""
            SistemaOperativo= "ERROR"
            VersionSO       = ""
            CPU             = ""
            Nucleos         = $null
            RAMGB           = $null
            DiscoLibreGB    = $null
            DiscoTotalGB    = $null
            IP              = ""
            UltimoArranque  = $null
            Fecha           = Get-Date
        }
    }
}

$dirCsv = Split-Path $OutputPath -Parent
$dirHtml = Split-Path $HtmlPath -Parent
foreach ($d in @($dirCsv, $dirHtml)) {
    if ($d -and -not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
}

$resultados | Export-Csv -Path $OutputPath -NoTypeInformation -Encoding UTF8

$head = @"
<style>
body { font-family: Segoe UI, Arial, sans-serif; margin: 24px; }
table { border-collapse: collapse; width: 100%; font-size: 13px; }
th { background: #1f4e79; color: white; padding: 8px; text-align: left; }
td { border: 1px solid #ccc; padding: 6px; }
tr:nth-child(even) { background: #f2f2f2; }
.error { color: #b00020; font-weight: bold; }
</style>
"@

$resultados |
    Select-Object Equipo, Usuario, SistemaOperativo, CPU, RAMGB, DiscoLibreGB, IP, UltimoArranque |
    ConvertTo-Html -Title "Inventario de flota" -Head $head `
        -PreContent "<h1>Inventario de flota — Andes Soluciones S.A.C.</h1><p>Generado: $(Get-Date)</p>" `
        -PostContent "<p>Total de equipos: $($equipos.Count)</p>" |
    Out-File -FilePath $HtmlPath -Encoding UTF8

Write-Log "Reporte generado: $OutputPath y $HtmlPath"
Write-Host "Listo: $OutputPath" -ForegroundColor Green
```

### Lista de equipos

`config/equipos.txt`:

```text
# Equipos de laboratorio
CL01
CL02
SRV-FS01
```

### Ejecución

```powershell
.\Get-InventarioFlota.ps1 -ComputerListPath "..\config\equipos.txt"
Start-Process "..\reportes\inventario-flota.html"
```

**Verificación:** el CSV debe tener una fila por equipo; los equipos inaccesibles deben aparecer con `SistemaOperativo = ERROR`, no desaparecer del reporte.

---

## 5. Script 3 — Salud de discos

Guardar como `scripts/Get-SaludDiscos.ps1`.

```powershell
<#
.SYNOPSIS
    Revisa el espacio libre de los discos y marca los que están bajo el umbral.
.PARAMETER ComputerName
    Lista de equipos. Por defecto, el equipo local.
.PARAMETER Umbral
    Porcentaje mínimo de espacio libre. Por defecto: 20.
.EXAMPLE
    .\Get-SaludDiscos.ps1 -ComputerName CL01,CL02 -Umbral 20
#>
[CmdletBinding()]
param(
    [string[]]$ComputerName = $env:COMPUTERNAME,
    [ValidateRange(1,99)][int]$Umbral = 20,
    [string]$OutputPath = (Join-Path $PSScriptRoot "..\reportes\salud-discos.csv")
)

$ErrorActionPreference = "Stop"
$resultados = foreach ($equipo in $ComputerName) {
    try {
        if ($equipo -ne $env:COMPUTERNAME -and -not (Test-Connection -ComputerName $equipo -Count 1 -Quiet)) {
            throw "Equipo no responde a ICMP"
        }
        $discos = Get-CimInstance Win32_LogicalDisk -ComputerName $equipo -Filter "DriveType=3" -ErrorAction Stop
        foreach ($d in $discos) {
            $pct = if ($d.Size -gt 0) { [math]::Round(($d.FreeSpace / $d.Size) * 100, 1) } else { 0 }
            [pscustomobject]@{
                Equipo       = $equipo
                Unidad       = $d.DeviceID
                TotalGB      = [math]::Round($d.Size/1GB,1)
                LibreGB      = [math]::Round($d.FreeSpace/1GB,1)
                Porcentaje   = $pct
                Estado       = if ($pct -lt $Umbral) { "CRITICO" } else { "OK" }
                Fecha        = Get-Date
            }
        }
    }
    catch {
        [pscustomobject]@{
            Equipo = $equipo; Unidad = ""; TotalGB = $null; LibreGB = $null;
            Porcentaje = $null; Estado = "ERROR"; Fecha = Get-Date
        }
    }
}

$dir = Split-Path $OutputPath -Parent
if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
$resultados | Export-Csv -Path $OutputPath -NoTypeInformation -Encoding UTF8
$resultados | Format-Table -AutoSize
$resultados | Where-Object Estado -eq "CRITICO"
```

**Uso en un reporte diario:**

```powershell
.\Get-SaludDiscos.ps1 -ComputerName (Get-Content "..\config\equipos.txt" | Where-Object { $_ -and $_ -notmatch '^#' }) -Umbral 20
```

---

## 6. Reporte HTML y envío

El script de flota genera un HTML autocontenido. Para enviarlo por correo desde un laboratorio con SMTP local:

```powershell
$html = Get-Content "..\reportes\inventario-flota.html" -Raw
$parametros = @{
    SmtpServer = "smtp.andes.local"
    From       = "soporte@andes.com.pe"
    To         = "jefatura.ti@andes.com.pe"
    Subject    = "Inventario semanal - $(Get-Date -Format 'yyyy-MM-dd')"
    Body       = $html
    BodyAsHtml = $true
}
Send-MailMessage @parametros
```

> `Send-MailMessage` está en desuso en PowerShell 7; para producción se recomienda Microsoft Graph o un servicio SMTP moderno. En el laboratorio sirve para demostrar el flujo.

---

## 7. Programación y almacenamiento

- Guardar los CSV en una carpeta con permisos de escritura solo para soporte.
- Nombrar los archivos con fecha: `inventario-flota-2026-12-11.csv`.
- No sobrescribir el histórico; rotar por mes.
- Validar que el CSV abra correctamente en Excel (UTF-8, separador coma).
- Subir el consolidado a GLPI o a la CMDB según el proceso del módulo 17.

---

## 8. Diagnóstico de errores

| Síntoma | Causa probable | Solución |
|---|---|---|
| `Invoke-Command` falla | WinRM deshabilitado o firewall | `Enable-PSRemoting -Force`, abrir 5985/5986 |
| Error de credenciales | Cuenta sin permiso o doble salto | Usar CredSSP solo si está aprobado; ejecutar desde el equipo de administración |
| `Test-WSMan` falla por nombre | DNS o resolución NetBIOS | Probar IP, revisar DNS |
| CSV con columnas vacías | CIM no disponible o permisos | Ejecutar como administrador local, revisar el equipo |
| HTML sin estilos | Codificación o ruta | Abrir con navegador moderno, verificar UTF-8 |
| Equipo no responde a ICMP | Firewall bloquea ping | Usar `Test-WSMan` como comprobación principal |
| `Get-CimInstance` lento | Timeout de red | Ajustar `-OperationTimeoutSec`, revisar enlace |
| Fecha en formato incorrecto | Cultura del sistema | Usar `Get-Date -Format` explícito |

---

## 9. Validación

| Prueba | Comando | Resultado esperado |
|---|---|---|
| Sintaxis | `Invoke-ScriptAnalyzer .\Get-InventarioEquipo.ps1` | Sin errores críticos |
| Ejecución local | `.\Get-InventarioEquipo.ps1` | CSV con una fila |
| Flota | `.\Get-InventarioFlota.ps1 -ComputerListPath ..\config\equipos.txt` | CSV con N filas |
| Error controlado | Incluir un equipo inexistente | Fila con `ERROR` |
| Discos | `.\Get-SaludDiscos.ps1 -Umbral 99` | Todos en `CRITICO` |
| Log | Revisar `logs/` | Fecha, nivel y mensaje |

---

## 10. Entregables

- Los tres scripts con ayuda comentada.
- `equipos.txt` y CSV de resultados.
- Reporte HTML.
- Log de ejecución.
- Captura de un caso con error controlado.
- Breve explicación de los campos del inventario.

---

## 11. Referencias

- [CIM cmdlets](https://learn.microsoft.com/powershell/module/cimcmdlets/) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-CimInstance](https://learn.microsoft.com/powershell/module/cimcmdlets/get-ciminstance) — Microsoft Learn. Consultado: 2026-12-11.
- [Invoke-Command](https://learn.microsoft.com/powershell/module/microsoft.powershell.core/invoke-command) — Microsoft Learn. Consultado: 2026-12-11.
- [Export-Csv](https://learn.microsoft.com/powershell/module/microsoft.powershell.utility/export-csv) — Microsoft Learn. Consultado: 2026-12-11.
- [ConvertTo-Html](https://learn.microsoft.com/powershell/module/microsoft.powershell.utility/convertto-html) — Microsoft Learn. Consultado: 2026-12-11.
- [PSScriptAnalyzer](https://learn.microsoft.com/powershell/utility-modules/psscriptanalyzer/overview) — Microsoft Learn. Consultado: 2026-12-11.
