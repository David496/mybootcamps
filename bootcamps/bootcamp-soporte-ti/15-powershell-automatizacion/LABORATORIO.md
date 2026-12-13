# Laboratorio 15 — Kit de automatización para soporte TI

## 1. Objetivo

Construir un kit de automatización funcional para Andes Soluciones S.A.C. que incluya:

- Un inventario de equipo exportado a CSV.
- Un reporte de cuentas locales o de Active Directory.
- Una tarea programada que ejecute el inventario y registre el resultado.
- Una consulta remota con PowerShell Remoting.
- Un script Python de reporte de disco.
- Un runbook, evidencia de ejecución y checklist de automatización responsable.

El laboratorio se puede completar en un equipo Windows con 16 GB de RAM. Las partes de Active Directory, un segundo equipo y Linux son opcionales; cada una tiene una alternativa local para no bloquear el ejercicio.

## 2. Escenario empresarial

Andes Soluciones S.A.C. tiene 80 usuarios, sede Lima en `192.168.10.0/24` y sede secundaria en `192.168.20.0/24`, dominio `andes.local`. La jefatura de TI pidió un inventario mensual confiable y un reporte diario de espacio libre. El técnico de soporte debe entregar un procedimiento que otra persona pueda ejecutar sin conocimiento previo del script.

Restricciones:

- No se puede instalar software de pago.
- No se deben incluir contraseñas en archivos.
- Los cambios en producción requieren ticket y ventana de cambio.
- Los datos de usuarios deben protegerse y no salir del entorno autorizado.
- El equipo de laboratorio puede ser una máquina virtual con snapshot.

## 3. Requisitos

| Recurso | Mínimo | Recomendado |
|---|---|---|
| CPU | 2 vCPU | 4 vCPU |
| RAM | 8 GB | 16 GB |
| Disco | 40 GB libres | 80 GB libres |
| Sistema | Windows 10/11 o Windows Server 2019/2022 | Windows 11 24H2 o Server 2022 |
| PowerShell | 5.1 | 5.1 y 7.4 LTS |
| Editor | Bloc de notas | VS Code con extensión PowerShell |
| Red | Un equipo | Dos equipos en `192.168.10.0/24` |
| Dominio | Opcional | Active Directory con usuario de prueba |
| Linux | Opcional | Ubuntu Server 24.04 en VM o WSL2 |
| Python | Opcional | Python 3.12 |

Herramientas: PowerShell, Programador de tareas, VS Code, PSScriptAnalyzer, Python, Bash, ShellCheck. Todas se pueden usar sin costo; Windows Server y las licencias de Microsoft se rigen por el contrato de la organización.

## 4. Topología

```mermaid
flowchart LR
    TEC[Soporte TI<br/>PC-ADMIN] -->|WinRM 5985/5986| SRV1[SRV-DC01<br/>192.168.10.10]
    TEC -->|WinRM| SRV2[SRV-FS01<br/>192.168.10.20]
    TEC -->|SMB / CSV| REPO[(Carpeta de evidencias)]
    SRV1 --> AD[(Active Directory<br/>andes.local)]
    TEC --> TASK[Programador de tareas]
    TASK --> INV[Inventario CSV]
    INV --> REPO
    TEC --> PY[Python<br/>reporte de disco]
    PY --> REPO
```

Si solo hay un equipo, `SRV-DC01` se simula con `localhost` y la carpeta de evidencias es `C:\AndesTI\Evidencias`.

## 5. Preparación del entorno

Abrir PowerShell como administrador y crear la estructura:

```powershell
$base = 'C:\AndesTI'
New-Item -ItemType Directory -Path "$base\Scripts", "$base\Evidencias", "$base\Reportes", "$base\Inventario" -Force
Set-Location $base
$PSVersionTable | Format-List
Get-ExecutionPolicy -List
```

Resultado esperado: cuatro carpetas creadas, versión de PowerShell visible y políticas de ejecución listadas. Si el equipo es de producción, no cambiar la política global; usar `-Scope Process` para el laboratorio.

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned
Start-Transcript -Path "$base\Evidencias\transcript-lab.txt" -Force
```

`Start-Transcript` registra la sesión. Se detiene al final con `Stop-Transcript`.

## 6. Parte A — Inventario del equipo

Crear `C:\AndesTI\Scripts\Inventario-Lab.ps1`:

```powershell
[CmdletBinding()]
param(
    [string]$Salida = 'C:\AndesTI\Inventario',
    [ValidateSet('Lima', 'Sede secundaria')][string]$Sitio = 'Lima'
)

$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Path $Salida -Force | Out-Null
$sello = Get-Date -Format 'yyyyMMdd-HHmmss'

try {
    $cs   = Get-CimInstance Win32_ComputerSystem -ErrorAction Stop
    $os   = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
    $bios = Get-CimInstance Win32_BIOS -ErrorAction Stop
    $cpu  = Get-CimInstance Win32_Processor -ErrorAction Stop | Select-Object -First 1
    $discos = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" -ErrorAction Stop
    $red = Get-CimInstance Win32_NetworkAdapterConfiguration -Filter "IPEnabled=True" -ErrorAction Stop |
        Select-Object -First 1
    $ipv4 = @($red.IPAddress) | Where-Object { $_ -match '^\d{1,3}(\.\d{1,3}){3}$' }

    $fila = [pscustomobject]@{
        Equipo        = $env:COMPUTERNAME
        Serial        = "$($bios.SerialNumber)".Trim()
        Fabricante    = "$($cs.Manufacturer)".Trim()
        Modelo        = "$($cs.Model)".Trim()
        Sistema       = $os.Caption
        Version       = $os.Version
        CPU           = "$($cpu.Name)".Trim()
        Nucleos       = $cpu.NumberOfCores
        RAM_GB        = [math]::Round($cs.TotalPhysicalMemory / 1GB, 2)
        DiscoTotal_GB = [math]::Round((($discos | Measure-Object Size -Sum).Sum) / 1GB, 2)
        DiscoLibre_GB = [math]::Round((($discos | Measure-Object FreeSpace -Sum).Sum) / 1GB, 2)
        IP            = $ipv4 -join ', '
        MAC           = $red.MACAddress
        Dominio       = $cs.Domain
        Sitio         = $Sitio
        FechaCorte    = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
        Estado        = 'OK'
    }

    $archivo = Join-Path $Salida "inventario-$sello.csv"
    $fila | Export-Csv -Path $archivo -NoTypeInformation -Encoding UTF8 -Delimiter ';'
    $fila | Format-List
    "Archivo generado: $archivo"
}
catch {
    "ERROR: $($_.Exception.Message)"
    throw
}
```

Ejecutar:

```powershell
.\Scripts\Inventario-Lab.ps1 -Sitio 'Lima' -Verbose
Get-ChildItem .\Inventario\*.csv | Select-Object Name, Length, LastWriteTime
```

**Verificación**: el CSV debe existir, tener encabezados y una fila con `Equipo`, `Serial`, `RAM_GB`, `DiscoLibre_GB`, `Sitio` y `Estado = OK`.

```powershell
$csv = Get-ChildItem .\Inventario\*.csv | Sort-Object LastWriteTime -Descending | Select-Object -First 1
$datos = Import-Csv $csv.FullName -Delimiter ';'
$datos | Format-List
$datos.Count
```

**Error frecuente**: el CSV aparece con una sola columna en Excel. Solución: usar `-Delimiter ';'` y abrir con `Datos > Desde texto/CSV`, no con doble clic.

## 7. Parte B — Reporte de cuentas

### Opción con Active Directory

Requisitos: RSAT, equipo unido al dominio, permisos de lectura.

```powershell
Import-Module ActiveDirectory
Get-ADUser -Filter 'Enabled -eq $true' -SearchBase 'OU=Lima,DC=andes,DC=local' `
    -Properties Mail, LastLogonDate, LockedOut |
    Select-Object SamAccountName, Name, Mail, LastLogonDate, LockedOut |
    Export-Csv C:\AndesTI\Reportes\usuarios.csv -NoTypeInformation -Encoding UTF8 -Delimiter ';'
```

### Opción local

```powershell
Get-LocalUser |
    Select-Object Name, Enabled, LastLogon, PasswordLastSet, Description |
    Export-Csv C:\AndesTI\Reportes\usuarios-locales.csv -NoTypeInformation -Encoding UTF8 -Delimiter ';'

$admin = Get-LocalGroup -SID 'S-1-5-32-544'
Get-LocalGroupMember -Group $admin.Name |
    Select-Object Name, ObjectClass, PrincipalSource |
    Export-Csv C:\AndesTI\Reportes\administradores-locales.csv -NoTypeInformation -Encoding UTF8 -Delimiter ';'
```

**Verificación**: los archivos existen y el grupo `S-1-5-32-544` se identificó por SID, no por nombre. Revisar que no se hayan exportado contraseñas ni hashes.

**Advertencia**: no desbloquear ni deshabilitar cuentas durante el laboratorio. El ejercicio es de solo lectura. Cualquier cambio real requiere ticket y verificación de identidad.

## 8. Parte C — Tarea programada

Registrar una tarea diaria a las 07:00:

```powershell
$script = 'C:\AndesTI\Scripts\Inventario-Lab.ps1'
$accion = New-ScheduledTaskAction -Execute 'powershell.exe' `
    -Argument "-NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -File `"$script`""

$disparador = New-ScheduledTaskTrigger -Daily -At '07:00'
$config = New-ScheduledTaskSettingsSet -StartWhenAvailable `
    -ExecutionTimeLimit (New-TimeSpan -Hours 1) -MultipleInstances IgnoreNew
$principal = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest

Register-ScheduledTask -TaskName 'TI-Inventario-Lab' `
    -Description 'Laboratorio de inventario Andes Soluciones' `
    -Action $accion -Trigger $disparador -Settings $config -Principal $principal
```

Ejecutar y verificar:

```powershell
Start-ScheduledTask -TaskName 'TI-Inventario-Lab'
Start-Sleep -Seconds 8
Get-ScheduledTask -TaskName 'TI-Inventario-Lab' | Select-Object TaskName, State
Get-ScheduledTaskInfo -TaskName 'TI-Inventario-Lab' |
    Select-Object LastRunTime, LastTaskResult, NextRunTime
Get-ChildItem C:\AndesTI\Inventario\*.csv | Sort-Object LastWriteTime -Descending | Select-Object -First 3
```

**Resultado esperado**: `LastTaskResult = 0` y un CSV nuevo. Si el resultado es `0x1`, revisar que la ruta exista, que `SYSTEM` tenga permisos y que el script no dependa del perfil del usuario.

**Reversión**:

```powershell
Export-ScheduledTask -TaskName 'TI-Inventario-Lab' |
    Set-Content C:\AndesTI\Evidencias\TI-Inventario-Lab.xml -Encoding UTF8
Unregister-ScheduledTask -TaskName 'TI-Inventario-Lab' -Confirm:$false
```

## 9. Parte D — PowerShell Remoting

Si hay un segundo equipo o servidor:

```powershell
# En el equipo destino, con sesión elevada
Enable-PSRemoting -Force
Test-WSMan -ComputerName localhost

# En el equipo de administración
Test-WSMan -ComputerName SRV-DC01
Invoke-Command -ComputerName SRV-DC01 -ScriptBlock {
    Get-CimInstance Win32_OperatingSystem | Select-Object Caption, LastBootUpTime
}
```

Si solo hay un equipo, usar `localhost`:

```powershell
Enable-PSRemoting -Force
Test-WSMan -ComputerName localhost
Invoke-Command -ComputerName localhost -ScriptBlock {
    Get-Service -Name Spooler | Select-Object Name, Status
}
```

Sesión persistente y copia de archivo:

```powershell
$sesion = New-PSSession -ComputerName localhost
Invoke-Command -Session $sesion -ScriptBlock { hostname; Get-Date }
Copy-Item -Path C:\AndesTI\Scripts\Inventario-Lab.ps1 -Destination C:\Temp\ -ToSession $sesion
Invoke-Command -Session $sesion -ScriptBlock {
    & C:\Temp\Inventario-Lab.ps1 -Salida C:\Temp\Inventario -Sitio 'Lima'
}
Remove-PSSession $sesion
```

**Verificación**: `Test-WSMan` devuelve versión de producto y `Invoke-Command` devuelve `PSComputerName`. Si falla, revisar que el servicio WinRM esté iniciado, el puerto 5985 esté escuchando y el firewall permita el tráfico desde el equipo de administración.

**Advertencia**: `Enable-PSRemoting` modifica el firewall y el servicio WinRM. En una máquina personal, hacerlo solo en una VM con snapshot o revertir con `Disable-PSRemoting -Force` si la política lo permite. No usar `-SkipNetworkProfileCheck` en producción.

## 10. Parte E — Python

Instalar Python si no está disponible:

```powershell
winget install --id Python.Python.3.12 -e
py --version
```

Crear `C:\AndesTI\Scripts\reporte_discos.py` con el script de la lección 04 o con esta versión mínima:

```python
from pathlib import Path
import csv, shutil, socket
from datetime import datetime

salida = Path(r"C:\AndesTI\Reportes")
salida.mkdir(parents=True, exist_ok=True)
uso = shutil.disk_usage(Path.home().anchor)
fila = {
    "equipo": socket.gethostname(),
    "total_gb": round(uso.total / 1024**3, 2),
    "libre_gb": round(uso.free / 1024**3, 2),
    "libre_pct": round(uso.free / uso.total * 100, 2),
    "fecha": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
}
archivo = salida / f"discos-{datetime.now():%Y%m%d-%H%M%S}.csv"
with archivo.open("w", newline="", encoding="utf-8-sig") as f:
    writer = csv.DictWriter(f, fieldnames=list(fila.keys()), delimiter=";")
    writer.writeheader()
    writer.writerow(fila)
print(archivo)
```

Ejecutar:

```powershell
py C:\AndesTI\Scripts\reporte_discos.py
Get-ChildItem C:\AndesTI\Reportes\discos-*.csv | Select-Object Name, Length
```

**Verificación**: el CSV se abre en Excel con columnas separadas y la fila contiene `equipo`, `libre_gb` y `libre_pct`. Si Python no está instalado, documentar la limitación y usar el CSV de PowerShell como evidencia alternativa.

## 11. Parte F — Bash opcional

En una VM Ubuntu o WSL2:

```bash
sudo mkdir -p /opt/andes /var/log/andes
sudo install -m 750 -o root -g root salud.sh /opt/andes/salud.sh
sudo /opt/andes/salud.sh
sudo tail -n 20 /var/log/andes/salud-$(date +%F).log
shellcheck /opt/andes/salud.sh
```

**Verificación**: el log muestra inicio, alertas de disco, estado de `sshd` y `cron`, conteo de errores y fin. Si no hay WSL ni VM, revisar el script de la lección 04 y explicar en el runbook qué haría, sin afirmar que se ejecutó.

## 12. Parte G — Automatización responsable

Completar una tabla como esta en el runbook:

| Control | Evidencia del laboratorio |
|---|---|
| Autorización | Ticket o registro de laboratorio |
| Mínimo privilegio | Cuenta usada y permisos |
| Simulación | Ejecución manual y `-WhatIf` donde aplique |
| Registro | Transcript, CSV y log |
| Idempotencia | Dos ejecuciones sin duplicar filas |
| Reversión | `Unregister-ScheduledTask` y restauración de archivos |
| Monitoreo | Revisión de `LastTaskResult` |
| Datos personales | CSV sin contraseñas ni datos innecesarios |

Prueba de idempotencia:

```powershell
.\Scripts\Inventario-Lab.ps1 -Salida C:\AndesTI\Inventario
.\Scripts\Inventario-Lab.ps1 -Salida C:\AndesTI\Inventario
Get-ChildItem C:\AndesTI\Inventario\*.csv | Measure-Object
```

Cada ejecución crea un archivo nuevo con sello de tiempo; no se sobrescribe la evidencia. Si se opta por un archivo fijo, el script debe usar `-Append` con control de encabezado o reemplazar el archivo de forma atómica.

## 13. Criterios de verificación

| Criterio | Cumple si |
|---|---|
| Inventario | Existe al menos un CSV con una fila y columnas esperadas |
| Cuentas | Existe reporte local o de AD sin contraseñas |
| Tarea | `LastTaskResult` es `0` y hay CSV posterior a la ejecución |
| Remoting | `Test-WSMan` e `Invoke-Command` devuelven datos |
| Python | CSV legible con delimitador `;` y codificación UTF-8 |
| Bash | Log con inicio, chequeos y fin, si se ejecutó |
| Documentación | Runbook con pasos, verificación y reversión |
| Seguridad | No hay credenciales en archivos ni capturas |

## 14. Entregables

1. `Inventario-Lab.ps1` comentado y probado.
2. CSV de inventario y reporte de cuentas.
3. Captura o texto de `Get-ScheduledTaskInfo` con resultado `0`.
4. Evidencia de `Test-WSMan` e `Invoke-Command`.
5. `reporte_discos.py` y su CSV.
6. Log de Bash si se ejecutó la parte opcional.
7. Runbook de dos páginas con propósito, requisitos, ejecución, verificación, errores y reversión.
8. Checklist de seguridad y tabla de idempotencia.
9. Conclusión con limitaciones reales del entorno.

## 15. Errores frecuentes y solución

| Error | Causa | Solución |
|---|---|---|
| `La ejecución de scripts está deshabilitada` | Política de ejecución | `Set-ExecutionPolicy -Scope Process RemoteSigned` |
| `Get-ADUser` no reconocido | RSAT ausente | Instalar RSAT o usar la opción local |
| Tarea `0x1` | Ruta o permisos | Revisar `Get-ScheduledTaskInfo` y probar con la misma cuenta |
| WinRM no responde | Servicio o firewall | `Enable-PSRemoting -Force`, revisar 5985 |
| CSV en una columna | Delimitador | Usar `-Delimiter ';'` |
| Python no encontrado | PATH | `py --version`, reinstalar o usar ruta completa |
| Bash aborta | `set -e` | Ejecutar `bash -x` y revisar el comando que falló |
| Permiso denegado en carpeta | ACL | Ajustar permisos de la cuenta de servicio |

## 16. Limpieza y seguridad

Al terminar:

```powershell
Stop-Transcript
Unregister-ScheduledTask -TaskName 'TI-Inventario-Lab' -Confirm:$false -ErrorAction SilentlyContinue
Remove-Item C:\Temp\Inventario -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item C:\Temp\Inventario-Lab.ps1 -Force -ErrorAction SilentlyContinue
```

Conservar en `C:\AndesTI\Evidencias` los CSV, logs, capturas y el runbook. No eliminar la evidencia antes de que el instructor la revise.

Si se habilitó WinRM solo para el laboratorio en una VM, evaluar `Disable-PSRemoting -Force`. No deshabilitar WinRM en un servidor de producción ni en un equipo administrado por la organización. Si se creó una cuenta local de prueba, deshabilitarla y eliminarla con autorización; no dejar cuentas temporales activas.

El laboratorio no debe ejecutarse contra equipos de producción, cuentas reales de usuarios ni recursos compartidos con datos sensibles. Usar una VM, una instantánea y una cuenta de laboratorio.
