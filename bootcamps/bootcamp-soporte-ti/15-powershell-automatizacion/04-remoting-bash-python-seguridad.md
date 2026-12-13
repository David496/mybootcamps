# Lección 04 — Tareas programadas, PowerShell Remoting, Bash, Python y automatización responsable

## Introducción y objetivos

Un script que solo funciona cuando alguien lo ejecuta a mano no resuelve la operación. La automatización completa necesita un disparador, un contexto de seguridad, un destino, un registro y un procedimiento de recuperación. Esta lección conecta las piezas: el Programador de tareas ejecuta el script, PowerShell Remoting permite operar servidores sin desplazarse y Bash y Python cubren el entorno Linux y las integraciones.

Al terminar, el estudiante podrá:

1. Diseñar una tarea programada con acción, disparador, cuenta, condiciones y límite de ejecución.
2. Registrar y verificar tareas con `Register-ScheduledTask` y `Get-ScheduledTaskInfo`.
3. Configurar y probar PowerShell Remoting en un dominio.
4. Ejecutar comandos y scripts en equipos remotos con `Invoke-Command` y `New-PSSession`.
5. Leer y adaptar scripts Bash con validación, registro y cron.
6. Leer y adaptar scripts Python con bibliotecas estándar, CSV y logging.
7. Aplicar control de cambios, mínimo privilegio, simulación y reversión.
8. Documentar la operación y detectar fallos comunes de ejecución desatendida.

## 1. Ejecución programada: componentes

El Programador de tareas de Windows ejecuta un programa cuando se cumple un disparador. Una tarea tiene:

| Componente | Pregunta que responde |
|---|---|
| Acción | ¿Qué programa o script se ejecuta? |
| Argumentos | ¿Con qué parámetros y rutas? |
| Disparador | ¿Cuándo se ejecuta? |
| Principal | ¿Con qué cuenta y nivel de privilegio? |
| Condiciones | ¿Solo con corriente, solo con red, solo si el equipo está inactivo? |
| Configuración | ¿Qué pasa si falla, si se solapa o si dura demasiado? |
| Historial | ¿Cuál fue el resultado de la última ejecución? |

El Programador se abre con `taskschd.msc`. La línea de comandos heredada es `schtasks`, pero los cmdlets del módulo `ScheduledTasks` permiten crear la tarea de forma reproducible y versionable.

Requisitos para una tarea confiable:

- Ruta absoluta del ejecutable y del script.
- Cuenta con permisos mínimos y contraseña gestionada, nunca escrita en el script.
- Carpeta de salida con permisos para la cuenta.
- Log con fecha, equipo, resultado y error.
- Código de salida distinto de cero cuando falla.
- Límite de ejecución para evitar procesos colgados.
- Documentación de cómo deshabilitar o eliminar la tarea.

## 2. Registrar una tarea con PowerShell

```powershell
$script = 'C:\AndesTI\Scripts\Inventario-Andes.ps1'
$accion = New-ScheduledTaskAction -Execute 'powershell.exe' `
    -Argument "-NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -File `"$script`""

$disparador = New-ScheduledTaskTrigger -Daily -At '07:00'

$config = New-ScheduledTaskSettingsSet `
    -StartWhenAvailable `
    -DontStopIfGoingOnBatteries `
    -ExecutionTimeLimit (New-TimeSpan -Hours 1) `
    -MultipleInstances IgnoreNew

$principal = New-ScheduledTaskPrincipal `
    -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest

Register-ScheduledTask `
    -TaskName 'TI-Inventario-Diario' `
    -Description 'Inventario diario de equipos de Andes Soluciones' `
    -Action $accion -Trigger $disparador -Settings $config -Principal $principal
```

`-ExecutionPolicy RemoteSigned` permite scripts locales y exige firma a los descargados. No se usa `Bypass` en producción. Si la política de la organización es `AllSigned`, el script debe estar firmado.

`SYSTEM` sirve para tareas locales, pero no para acceder a un recurso de red con permisos de usuario. Para una carpeta compartida se usa una cuenta de servicio administrada de grupo (gMSA) o una cuenta dedicada con los permisos mínimos. Una gMSA se registra con `-LogonType ServiceAccount` y el nombre terminado en `$`; no requiere contraseña almacenada.

Verificación:

```powershell
Get-ScheduledTask -TaskName 'TI-Inventario-Diario' |
    Select-Object TaskName, State, Author

Get-ScheduledTaskInfo -TaskName 'TI-Inventario-Diario' |
    Select-Object LastRunTime, LastTaskResult, NextRunTime, NumberOfMissedRuns

Start-ScheduledTask -TaskName 'TI-Inventario-Diario'
Start-Sleep -Seconds 5
Get-ScheduledTaskInfo -TaskName 'TI-Inventario-Diario' | Select-Object LastTaskResult
```

`LastTaskResult` igual a `0` indica éxito. Un valor `0x1` suele significar error de ejecución o ruta; `0x41301` indica que la tarea está en ejecución. El historial detallado se habilita en la pestaña **Historial** del Programador o se consulta en el visor de eventos.

Eliminar una tarea:

```powershell
Unregister-ScheduledTask -TaskName 'TI-Inventario-Diario' -Confirm:$false
```

Antes de eliminar se exporta su definición:

```powershell
Export-ScheduledTask -TaskName 'TI-Inventario-Diario' |
    Set-Content C:\AndesTI\TI-Inventario-Diario.xml -Encoding UTF8
```

## 3. PowerShell Remoting

PowerShell Remoting usa WinRM (Windows Remote Management). Permite ejecutar comandos en un equipo remoto y recibir objetos, no solo texto.

### Habilitar en el equipo destino

```powershell
Enable-PSRemoting -Force
Test-WSMan -ComputerName localhost
Get-NetFirewallRule -DisplayGroup 'Windows Remote Management' |
    Select-Object DisplayName, Enabled, Direction, Action
```

`Enable-PSRemoting` requiere una sesión elevada. Configura el servicio WinRM, crea un listener y habilita las reglas de firewall. En un dominio, la configuración se puede distribuir por directiva de grupo; en ese caso no se ejecuta manualmente en cada servidor.

Puertos predeterminados:

| Puerto | Protocolo | Uso |
|---|---|---|
| 5985 | HTTP | WinRM sin TLS; habitual dentro de una red de dominio |
| 5986 | HTTPS | WinRM con TLS; recomendado en redes no confiables |

El tráfico HTTP de WinRM no está protegido por TLS. En una red segmentada y con autenticación Kerberos el riesgo disminuye, pero la recomendación profesional es HTTPS para tráfico fuera del segmento de administración.

`-SkipNetworkProfileCheck` permite configurar WinRM en perfiles de red públicos. No se usa en producción sin una razón justificada y sin restringir el firewall.

### Probar y ejecutar

```powershell
Test-WSMan -ComputerName SRV-DC01

Invoke-Command -ComputerName SRV-DC01 -ScriptBlock {
    Get-CimInstance Win32_OperatingSystem |
        Select-Object PSComputerName, Caption, LastBootUpTime
}

$cred = Get-Credential 'ANDES\soporte'
Invoke-Command -ComputerName SRV-DC01 -Credential $cred -ScriptBlock {
    Get-Service -Name DNS, Netlogon | Select-Object Name, Status, StartType
}
```

`Invoke-Command` devuelve objetos con la propiedad `PSComputerName`, lo que permite consolidar resultados de varios equipos:

```powershell
$servidores = @('SRV-DC01', 'SRV-FS01', 'SRV-APP01')
Invoke-Command -ComputerName $servidores -ThrottleLimit 4 -ScriptBlock {
    Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" |
        Select-Object DeviceID, FreeSpace, Size
} | Select-Object PSComputerName, DeviceID, FreeSpace, Size
```

### Sesiones persistentes

```powershell
$sesion = New-PSSession -ComputerName SRV-DC01 -Credential $cred
Invoke-Command -Session $sesion -ScriptBlock { Get-Date; hostname }
Copy-Item -Path C:\AndesTI\Scripts\Inventario-Andes.ps1 `
    -Destination C:\Temp\ -ToSession $sesion
Invoke-Command -Session $sesion -ScriptBlock {
    & C:\Temp\Inventario-Andes.ps1 -Salida C:\Temp\Inventario
}
Copy-Item -Path C:\Temp\Inventario\*.csv -Destination C:\AndesTI\Remoto\ -FromSession $sesion
Remove-PSSession $sesion
```

Una sesión persiste variables, módulos y ubicación entre comandos. Sirve para lotes de operaciones relacionadas. `Remove-PSSession` libera recursos; dejar sesiones abiertas consume memoria en el servidor.

### Seguridad de Remoting

- Usar cuentas de administración delegadas, no el Administrador de dominio.
- Restringir el firewall a los equipos de administración, no a toda la red.
- Preferir HTTPS en segmentos no confiables.
- No agregar equipos a `TrustedHosts` salvo en un laboratorio controlado.
- Evitar CredSSP; si se necesita doble salto, usar delegación Kerberos restringida.
- Registrar qué servidores se administran y quién tiene permiso.
- Cerrar sesiones al terminar.

El doble salto ocurre cuando el servidor remoto intenta autenticarse contra un tercer recurso con las credenciales del usuario. Kerberos no reenvía credenciales por defecto. La solución correcta es delegación restringida o un recurso que se consulte directamente desde el equipo de administración.

## 4. Bash para soporte

Bash es el shell habitual en servidores Linux. Un script de soporte debe ser legible, validar variables y registrar resultados. Convenciones:

```bash
#!/usr/bin/env bash
set -euo pipefail
```

- `-e`: aborta si un comando falla.
- `-u`: aborta si se usa una variable no definida.
- `-o pipefail`: una tubería falla si cualquiera de sus comandos falla.

Variables y condiciones:

```bash
HOST="$(hostname -s)"
UMBRAL=80
if [[ ! -d /var/log/andes ]]; then
    mkdir -p /var/log/andes
fi
if (( $(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}') >= UMBRAL )); then
    echo "Alerta de disco en $HOST"
fi
```

Bucles y funciones:

```bash
for svc in sshd cron; do
    if systemctl is-active --quiet "$svc"; then
        echo "OK $svc"
    else
        echo "ALERTA $svc inactivo"
    fi
done

revisar_disco() {
    local ruta="$1"
    df -h "$ruta" | tail -n 1
}
revisar_disco /
```

Comandos de diagnóstico frecuentes:

```bash
df -h
df -i
free -h
uptime
systemctl status ssh --no-pager
journalctl -u ssh --since "24 hours ago" --no-pager
ss -tulpn
find /var/log -type f -name '*.log' -mtime +30 -printf '%s %p\n' | sort -nr | head
```

`ss` reemplaza a `netstat` en distribuciones modernas. `journalctl` consulta systemd. `find -printf` es específico de GNU find, habitual en Ubuntu y Debian; en otros sistemas se usa `-exec stat`.

Script completo:

```bash
#!/usr/bin/env bash
set -euo pipefail

LOG_DIR="/var/log/andes"
mkdir -p "$LOG_DIR"
LOG="$LOG_DIR/salud-$(date +%F).log"
exec >>"$LOG" 2>&1

UMBRAL=80
echo "[$(date -Is)] Inicio de chequeo en $(hostname -s)"

df -P -x tmpfs -x devtmpfs |
    awk -v u="$UMBRAL" 'NR>1 {gsub(/%/,"",$5); if ($5+0 >= u) printf "ALERTA disco %s uso %s%%\n", $6, $5}'

for svc in sshd cron; do
    if systemctl is-active --quiet "$svc"; then
        echo "OK servicio $svc"
    else
        echo "ALERTA servicio $svc inactivo"
    fi
done

ERRORES=$(journalctl -p err --since "24 hours ago" --no-pager 2>/dev/null | wc -l || true)
echo "Eventos de error en 24 h: $ERRORES"

find /var/log -type f -name '*.log' -mtime +30 -printf '%s %p\n' 2>/dev/null |
    sort -nr | head -10

echo "[$(date -Is)] Fin"
```

Instalación y programación:

```bash
sudo install -m 750 -o root -g root salud.sh /opt/andes/salud.sh
shellcheck /opt/andes/salud.sh
sudo crontab -e
```

Línea de cron para ejecutar a las 07:00:

```text
0 7 * * * /opt/andes/salud.sh
```

El script ya redirige su salida al log. Si se ejecuta desde cron, verificar que las rutas sean absolutas, que el usuario tenga permisos y que el entorno no dependa de variables del perfil interactivo. Una alternativa moderna es un timer de systemd, que ofrece registro en journal y control de ejecuciones.

## 5. Python aplicado a soporte

Python es útil para procesar CSV, consultar APIs, ordenar archivos, generar reportes y ejecutar tareas multiplataforma. No reemplaza a PowerShell para administrar Windows, pero cubre integraciones que PowerShell no resuelve con comodidad.

Instalación:

```powershell
winget install --id Python.Python.3.12 -e
py --version
```

```bash
sudo apt install python3 python3-venv
python3 --version
```

Entorno virtual:

```powershell
py -m venv C:\AndesTI\venv
C:\AndesTI\venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
```

```bash
python3 -m venv /opt/andes/venv
source /opt/andes/venv/bin/activate
python -m pip install --upgrade pip
```

Script con biblioteca estándar:

```python
#!/usr/bin/env python3
"""Reporte de espacio libre y estado básico del equipo."""
from __future__ import annotations

import csv
import logging
import shutil
import socket
from datetime import datetime
from pathlib import Path

BASE = Path(__file__).resolve().parent
SALIDA = BASE / "salida"
SALIDA.mkdir(parents=True, exist_ok=True)
LOG = BASE / "salud.log"

logging.basicConfig(
    filename=LOG,
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s",
    encoding="utf-8",
)


def disco(ruta: str) -> dict[str, object]:
    uso = shutil.disk_usage(ruta)
    libre_pct = round(uso.free / uso.total * 100, 2)
    return {
        "ruta": ruta,
        "total_gb": round(uso.total / 1024**3, 2),
        "libre_gb": round(uso.free / 1024**3, 2),
        "libre_pct": libre_pct,
        "alerta": libre_pct < 15,
    }


def main() -> int:
    logging.info("Inicio en %s", socket.gethostname())
    filas = [disco(Path.home().anchor)]
    archivo = SALIDA / f"discos-{datetime.now():%Y%m%d-%H%M%S}.csv"
    with archivo.open("w", newline="", encoding="utf-8-sig") as f:
        writer = csv.DictWriter(f, fieldnames=list(filas[0].keys()), delimiter=";")
        writer.writeheader()
        writer.writerows(filas)
    logging.info("Archivo generado: %s", archivo)
    print(archivo)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
```

`Path.home().anchor` devuelve `C:\` en Windows y `/` en Linux. `shutil.disk_usage` funciona en ambos. `csv.DictWriter` escribe encabezados y filas. `utf-8-sig` agrega BOM para que Excel abra el archivo con tildes correctas. `logging` deja evidencia sin mezclar mensajes con el resultado.

Ejecutar comandos del sistema:

```python
import subprocess

resultado = subprocess.run(
    ["systemctl", "is-active", "--quiet", "ssh"],
    check=False,
    capture_output=True,
    text=True,
)
if resultado.returncode != 0:
    print("El servicio ssh no está activo")
```

`subprocess.run` con una lista evita interpretar la cadena como shell. `check=False` permite evaluar el código de retorno. No usar `shell=True` con datos del usuario.

Para instalar dependencias de terceros, crear un `requirements.txt` y fijar versiones. En producción, usar un entorno virtual y revisar las dependencias antes de instalarlas.

## 6. Automatización responsable

| Control | Aplicación |
|---|---|
| Autorización | Ticket, cambio aprobado y responsable del servicio |
| Mínimo privilegio | Cuenta de servicio o gMSA con solo los permisos necesarios |
| Simulación | `-WhatIf`, entorno de prueba y datos de muestra |
| Registro | Log con inicio, parámetros, acciones, resultado y error |
| Idempotencia | Ejecutar dos veces no duplica ni degrada el resultado |
| Reversión | Procedimiento probado para deshacer el cambio |
| Monitoreo | Alerta si la tarea no se ejecuta o falla |
| Revisión | PSScriptAnalyzer, ShellCheck, revisión por pares |
| Credenciales | Credential Manager, SecretManagement o gMSA; nunca texto plano |
| Datos personales | Minimizar y proteger los reportes |

Buenas prácticas específicas:

- No usar `Invoke-Expression` con contenido de red o de usuario.
- No ejecutar scripts descargados sin verificar hash o firma.
- Firmar scripts de PowerShell y aplicar `AllSigned` cuando la política lo requiera.
- Usar `Start-Transcript` para sesiones interactivas y un log propio para tareas desatendidas.
- Devolver un código de salida distinto de cero cuando la tarea falle.
- Probar la tarea con la misma cuenta y el mismo contexto que usará en producción.
- Evitar dependencias de unidades mapeadas y del perfil del usuario.
- Documentar la ubicación del log y el procedimiento de recuperación.
- Revisar el crecimiento del log y aplicar rotación.

`-WhatIf` solo funciona en cmdlets que implementan `ShouldProcess`. No reemplaza una prueba en laboratorio. La política de ejecución de PowerShell no impide que un usuario malintencionado ejecute código; los controles reales son AppLocker, WDAC, permisos, firma y monitoreo.

## 7. Procedimiento paso a paso: inventario programado y consulta remota

**Objetivo**: programar el inventario diario y consultar el estado de dos servidores sin desplazarse.

**Requisitos**: script probado, carpeta `C:\AndesTI`, permisos de administrador local para registrar la tarea, WinRM habilitado en los servidores y cuenta con permisos de consulta.

**Pasos**:

1. Ejecutar el script manualmente y revisar el CSV.
2. Registrar la tarea con `Register-ScheduledTask`.
3. Ejecutarla con `Start-ScheduledTask` y verificar `LastTaskResult`.
4. Confirmar que el CSV nuevo existe y tiene filas.
5. Probar `Test-WSMan` contra `SRV-DC01` y `SRV-FS01`.
6. Ejecutar una consulta remota de discos y servicios.
7. Registrar la evidencia y actualizar el runbook.

**Verificación**:

```powershell
$tarea = Get-ScheduledTask -TaskName 'TI-Inventario-Diario'
$info = Get-ScheduledTaskInfo -TaskName 'TI-Inventario-Diario'
[pscustomobject]@{
    Estado = $tarea.State
    UltimaEjecucion = $info.LastRunTime
    Resultado = $info.LastTaskResult
    Proxima = $info.NextRunTime
}

Invoke-Command -ComputerName 'SRV-DC01', 'SRV-FS01' -ScriptBlock {
    Get-Service -Name DNS, Netlogon -ErrorAction SilentlyContinue |
        Select-Object Name, Status
} | Select-Object PSComputerName, Name, Status
```

**Errores esperados**: ruta del script incorrecta, cuenta sin permisos sobre la carpeta, WinRM bloqueado, firewall restrictivo, política de ejecución y tarea que se solapa con la anterior.

## 8. Comandos y salida

| Comando | Salida | Uso |
|---|---|---|
| `Register-ScheduledTask` | Definición registrada | Crear tarea |
| `Get-ScheduledTaskInfo` | Última ejecución y resultado | Verificar |
| `Enable-PSRemoting` | Configuración de WinRM | Habilitar remoting |
| `Test-WSMan` | Versión y estado de WinRM | Probar conectividad |
| `Invoke-Command` | Objetos remotos con `PSComputerName` | Ejecutar en lote |
| `New-PSSession` | Sesión persistente | Operaciones relacionadas |
| `shellcheck` | Advertencias de estilo y errores | Revisar Bash |
| `python -m venv` | Entorno aislado | Dependencias controladas |

## 9. Diagnóstico de problemas

| Síntoma | Causa probable | Solución |
|---|---|---|
| Tarea con resultado `0x1` | Ruta, permisos o script | Revisar historial y ejecutar con la misma cuenta |
| Tarea no se ejecuta | Disparador deshabilitado o condición | Revisar `Get-ScheduledTask` y pestaña Condiciones |
| WinRM no responde | Servicio detenido, firewall o DNS | `Test-WSMan`, `winrm quickconfig`, revisar 5985/5986 |
| `Access denied` remoto | Cuenta sin permisos | Usar cuenta delegada y revisar grupo de administración |
| Error de doble salto | Kerberos sin delegación | Consultar desde el origen o configurar delegación restringida |
| Bash aborta sin mensaje | `set -e` y comando fallido | Ejecutar con `bash -x` y revisar el último comando |
| Python no encuentra un módulo | Entorno virtual no activado | Activar venv e instalar dependencias |
| CSV con tildes dañadas | Codificación | Usar UTF-8 y `utf-8-sig` en Python |

## 10. Buenas prácticas y seguridad

- Registrar la tarea con una cuenta de servicio, no con la cuenta personal.
- Probar con la misma ruta, cuenta y contexto de producción.
- Usar rutas absolutas y evitar unidades mapeadas.
- Limitar el firewall de WinRM a los equipos de administración.
- Preferir HTTPS para Remoting fuera del segmento de confianza.
- No habilitar `TrustedHosts` de forma amplia.
- Cerrar sesiones y eliminar tareas temporales al terminar.
- Revisar logs y alertar si la tarea deja de ejecutarse.
- Documentar la reversión y el propietario del script.
- Revisar scripts Bash con ShellCheck y scripts PowerShell con PSScriptAnalyzer.

## 11. Errores que debe evitar un profesional

1. Programar una tarea con `-ExecutionPolicy Bypass` sin justificación.
2. Usar la cuenta personal de un técnico y su contraseña en texto plano.
3. Depender de `C:\Users\...` o de una unidad `Z:` que no existe en la sesión desatendida.
4. No registrar el resultado de la tarea.
5. Habilitar WinRM en toda la red sin restricción.
6. Usar `TrustedHosts=*`.
7. Ejecutar scripts Bash descargados sin revisar ni validar.
8. Usar `shell=True` en Python con datos no confiables.
9. Instalar dependencias globales sin entorno virtual.
10. Automatizar un cambio sin plan de reversión.

## 12. Ejemplo práctico guiado: chequeo remoto de servidores

```powershell
$servidores = @('SRV-DC01', 'SRV-FS01')
$resultado = Invoke-Command -ComputerName $servidores -ThrottleLimit 2 -ScriptBlock {
    $os = Get-CimInstance Win32_OperatingSystem
    $discos = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3"
    [pscustomobject]@{
        Equipo      = $env:COMPUTERNAME
        Windows     = $os.Caption
        UptimeDias  = [math]::Round(((Get-Date) - $os.LastBootUpTime).TotalDays, 2)
        DiscoLibre  = [math]::Round((($discos | Measure-Object FreeSpace -Sum).Sum) / 1GB, 2)
        ServiciosDetenidos = (Get-Service | Where-Object Status -eq 'Stopped').Count
    }
}

$resultado | Select-Object PSComputerName, Equipo, Windows, UptimeDias, DiscoLibre, ServiciosDetenidos
$resultado | Export-Csv C:\AndesTI\Reportes\servidores.csv -NoTypeInformation -Encoding UTF8 -Delimiter ';'
```

El resultado conserva `PSComputerName`, lo que permite saber de qué servidor proviene cada fila. Si un servidor falla, `Invoke-Command` genera un error no terminante por equipo; para un lote crítico se usa `-ErrorAction Stop` y se captura el fallo, o se consulta cada servidor con `try/catch`.

## 13. Preguntas de repaso

1. ¿Qué diferencia hay entre una acción, un disparador y un principal en una tarea?
2. ¿Por qué no se debe usar `SYSTEM` para escribir en una carpeta de red?
3. ¿Qué indica `LastTaskResult = 0`?
4. ¿Qué puertos usa WinRM y cuándo se prefiere HTTPS?
5. ¿Qué es el doble salto y cómo se evita?
6. ¿Qué hacen `set -e`, `set -u` y `set -o pipefail`?
7. ¿Por qué Python necesita un entorno virtual?
8. ¿Qué controles aplican antes de programar una automatización en producción?

## 14. Referencias

- [Register-ScheduledTask](https://learn.microsoft.com/es-es/powershell/module/scheduledtasks/register-scheduledtask) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-ScheduledTaskInfo](https://learn.microsoft.com/es-es/powershell/module/scheduledtasks/get-scheduledtaskinfo) — Microsoft Learn. Consultado: 2026-12-11.
- [Enable-PSRemoting](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.core/enable-psremoting) — Microsoft Learn. Consultado: 2026-12-11.
- [Invoke-Command](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.core/invoke-command) — Microsoft Learn. Consultado: 2026-12-11.
- [PowerShell Remoting security](https://learn.microsoft.com/es-es/powershell/scripting/security/remoting/ps-remoting-second-hop) — Microsoft Learn. Consultado: 2026-12-11.
- [GNU Bash manual](https://www.gnu.org/software/bash/manual/bash.html) — Documentación oficial. Consultado: 2026-12-11.
- [ShellCheck](https://www.shellcheck.net/) — Análisis estático de Bash. Consultado: 2026-12-11.
- [Python venv](https://docs.python.org/es/3/library/venv.html) — Documentación oficial. Consultado: 2026-12-11.
- [Python csv](https://docs.python.org/es/3/library/csv.html) — Documentación oficial. Consultado: 2026-12-11.
- [subprocess](https://docs.python.org/es/3/library/subprocess.html) — Documentación oficial. Consultado: 2026-12-11.
