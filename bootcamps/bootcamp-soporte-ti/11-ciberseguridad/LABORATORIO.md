# Laboratorio 11 — Línea base, detección y respuesta a incidentes

## 1. Objetivo

Verificar la línea base de seguridad de un endpoint Windows 11 Pro, recolectar evidencia de un incidente simulado y ejecutar una respuesta inicial documentada. El laboratorio es defensivo: no se ejecuta malware real, no se atacan sistemas de terceros y no se manipulan credenciales corporativas. Los artefactos de ransomware son archivos de texto inofensivos creados para practicar el triage.

## 2. Escenario empresarial

Andes Soluciones S.A.C. detecta un correo de phishing enviado al área de finanzas y, horas después, un equipo de laboratorio muestra archivos renombrados. El equipo `WS-LAB-01` se usa para practicar la investigación sin afectar la red productiva. El técnico debe verificar controles, preservar evidencia, proponer contención y documentar el incidente `SIM-2026-001`.

| Dato | Valor |
|---|---|
| Empresa | Andes Soluciones S.A.C. |
| Dominio | `andes.local` |
| Red de referencia | `192.168.10.0/24` |
| Equipo del laboratorio | `WS-LAB-01` |
| Red aislada del laboratorio | `192.168.56.0/24` |
| Ticket | `SIM-2026-001` |
| Sistema | Windows 11 Pro 24H2 o posterior |
| Usuario de prueba | `soporte.lab` |

## 3. Requisitos

Hardware: equipo anfitrión con 16 GB de RAM, 4 núcleos y 60 GB libres. La VM se configura con 2 vCPU, 4 GB de RAM, 60 GB de disco y TPM virtual si el hipervisor lo permite.

Software: VirtualBox 7.x o Hyper-V, ISO de Windows 11 Pro, PowerShell 5.1 o 7.x, un editor de texto y un navegador. No se requiere Microsoft 365 ni licencia de Defender for Endpoint.

Red: adaptador host-only o NAT aislado, sin acceso a la red corporativa y sin carpetas compartidas con el anfitrión. Se puede habilitar Internet temporalmente para actualizar Defender, y luego desconectarlo.

Advertencia: no se copian archivos ejecutables sospechosos reales a la VM ni se prueba malware. Todo el incidente es una simulación con archivos `.txt` y `.locked` sin código.

## 4. Topología

```mermaid
flowchart LR
  HOST[Anfitrión de laboratorio] -->|host-only 192.168.56.1| VM[WS-LAB-01<br/>Windows 11 Pro<br/>192.168.56.10]
  VM --> DEF[Defender Antivirus]
  VM --> FW[Windows Firewall]
  VM --> EV[Visor de eventos]
  VM -.->|sin acceso| CORP[Red corporativa<br/>192.168.10.0/24]
  VM --> EVAL[Evidencia local<br/>C:\Incidentes\SIM-2026-001]
```

## 5. Preparación

1. Crear la VM, instalar Windows 11 Pro y crear la cuenta local `soporte.lab` como usuario estándar.
2. Crear una instantánea `base-limpia` antes de modificar configuraciones.
3. Conectar la VM a la red host-only o NAT aislado.
4. Iniciar sesión con una cuenta administrativa local para las tareas de verificación.
5. Abrir PowerShell como administrador.
6. Crear la carpeta de trabajo del laboratorio.

```powershell
New-Item -ItemType Directory -Path C:\Incidentes\SIM-2026-001 -Force
New-Item -ItemType Directory -Path C:\Incidentes\SIM-2026-001\Evidencia -Force
Get-ComputerInfo | Select-Object CsName, WindowsProductName, OsVersion, OsBuildNumber
```

## 6. Paso 1 — Línea base del endpoint

Objetivo: registrar el estado de los controles antes de cualquier cambio.

```powershell
$base = "C:\Incidentes\SIM-2026-001\Evidencia"
Get-ComputerInfo | Select-Object CsName, WindowsProductName, OsVersion, OsBuildNumber |
  Format-List | Out-File "$base\00-equipo.txt"

Get-MpComputerStatus |
  Select-Object AMServiceEnabled, AntivirusEnabled, RealTimeProtectionEnabled,
    BehaviorMonitorEnabled, IsTamperProtected, AntivirusSignatureVersion,
    AntivirusSignatureLastUpdated |
  Format-List | Out-File "$base\01-defender.txt"

Get-NetFirewallProfile |
  Select-Object Name, Enabled, DefaultInboundAction, DefaultOutboundAction |
  Format-Table -AutoSize | Out-File "$base\02-firewall.txt"

Get-BitLockerVolume |
  Select-Object MountPoint, VolumeStatus, ProtectionStatus, EncryptionMethod |
  Format-Table -AutoSize | Out-File "$base\03-bitlocker.txt"

Get-Tpm | Select-Object TpmPresent, TpmReady, TpmEnabled |
  Format-List | Out-File "$base\04-tpm.txt"

auditpol /get /category:* | Out-File "$base\05-auditoria.txt"

Get-HotFix | Sort-Object InstalledOn -Descending |
  Select-Object -First 15 HotFixID, InstalledOn |
  Format-Table -AutoSize | Out-File "$base\06-parches.txt"
```

Verificación: los archivos existen y contienen datos. Si `Get-BitLockerVolume` falla porque la edición no soporta BitLocker, se documenta la limitación; Windows 11 Pro sí lo soporta. Si la VM no tiene TPM, se registra `TpmPresent: False` y no se intenta cifrar.

## 7. Paso 2 — Auditoría y privilegios

Objetivo: habilitar eventos útiles y revisar quién es administrador local.

```powershell
# Habilitar auditoría por GUID, independiente del idioma de Windows
auditpol /set /subcategory:"{0CCE9215-69AE-11D9-BED3-505054503030}" /success:enable /failure:enable
auditpol /set /subcategory:"{0CCE9217-69AE-11D9-BED3-505054503030}" /success:enable /failure:enable
auditpol /set /subcategory:"{0CCE922B-69AE-11D9-BED3-505054503030}" /success:enable /failure:enable

# Incluir línea de comandos en el evento 4688 (requiere GPO o registro)
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Audit" `
  /v ProcessCreationIncludeCmdLine_Enabled /t REG_DWORD /d 1 /f

auditpol /get /category:*

$adminSID = 'S-1-5-32-544'
$grupoAdmin = Get-LocalGroup | Where-Object { $_.SID.Value -eq $adminSID }
Get-LocalGroupMember -Group $grupoAdmin.Name | Format-Table -AutoSize

Get-LocalUser | Select-Object Name, Enabled, LastLogon, PasswordRequired |
  Format-Table -AutoSize
```

Verificación: `auditpol` muestra éxito y fracaso habilitados en inicio de sesión y bloqueo de cuenta; el grupo administrador contiene solo las cuentas esperadas. Si aparece una cuenta desconocida, se documenta como hallazgo crítico y se investiga antes de eliminarla.

## 8. Paso 3 — Usuario estándar y mínimo privilegio

Objetivo: crear una cuenta de laboratorio sin privilegios y comprobar la separación.

```powershell
$clave = Read-Host -AsSecureString "Ingrese una contraseña de laboratorio"
New-LocalUser -Name "soporte.lab" -Password $clave `
  -FullName "Soporte Laboratorio" -Description "Cuenta estándar de laboratorio"

Add-LocalGroupMember -Group "Usuarios" -Member "soporte.lab"
Get-LocalGroupMember -Group "Usuarios" | Select-Object Name, ObjectClass
```

Nota: el nombre del grupo "Usuarios" está localizado. Si el sistema está en inglés, usar "Users". La cuenta no se agrega a administradores. Verificación: `Get-LocalGroupMember` del grupo administrador no incluye a `soporte.lab`; al iniciar sesión con esa cuenta, una operación que requiera elevación debe mostrar UAC y no ejecutarse sin credenciales administrativas.

## 9. Paso 4 — Verificación de BitLocker y respaldo de clave

Objetivo: determinar si el disco está cifrado y si existe una clave recuperable.

```powershell
Get-BitLockerVolume | Format-List MountPoint, VolumeStatus, ProtectionStatus,
  EncryptionPercentage, EncryptionMethod, KeyProtector

manage-bde -status C:
Get-Tpm
```

Si el equipo ya está cifrado, verificar que `ProtectionStatus` sea `On` y que exista un protector de recuperación. En un entorno corporativo, la clave debe estar en Entra ID o Active Directory. En el laboratorio, si se decide habilitar BitLocker con vTPM:

```powershell
Add-BitLockerKeyProtector -MountPoint "C:" -RecoveryPasswordProtector
Get-BitLockerVolume -MountPoint "C:" | Select-Object -ExpandProperty KeyProtector
```

Advertencia: no habilitar BitLocker sin guardar la clave de recuperación fuera del equipo. Si la VM no tiene TPM, no forzar el cifrado; documentar la limitación y explicar el control en producción.

## 10. Paso 5 — Simulación de phishing

Objetivo: analizar un correo ficticio y registrar indicadores sin hacer clic en enlaces.

```powershell
$phish = @"
From: "Proveedor Andes" <pagos@andes-proveedores.example>
Reply-To: cobros@mail-relay.example.net
To: finanzas@andes.local
Subject: URGENTE: cambio de cuenta bancaria
Date: Fri, 11 Dec 2026 08:05:00 -0500
Content-Type: text/plain; charset="utf-8"

Estimado equipo de finanzas:

Por auditoria interna, nuestra cuenta bancaria cambio. Adjuntamos la
factura adjunta y la nueva cuenta. Es urgente confirmar el pago antes
de las 12:00 para no bloquear el suministro.

Descargue el detalle en: http://192.0.2.10/portal/factura
Adjunto: factura-diciembre.zip

Atentamente,
Departamento de Cobranzas
"@
$phish | Out-File "C:\Incidentes\SIM-2026-001\phishing-simulado.eml" -Encoding UTF8
Get-Content "C:\Incidentes\SIM-2026-001\phishing-simulado.eml"
```

Indicadores que se deben registrar: dominio del remitente distinto del legítimo, `Reply-To` en otro dominio, urgencia, solicitud de cambio de cuenta, URL con IP de documentación (`192.0.2.0/24`), adjunto `.zip` y saludo genérico.

```powershell
Select-String -Path "C:\Incidentes\SIM-2026-001\phishing-simulado.eml" `
  -Pattern 'From:|Reply-To:|http|\.zip|URGENTE'

Resolve-DnsName microsoft.com -Type MX
Resolve-DnsName microsoft.com -Type TXT |
  Where-Object { $_.Strings -match 'v=spf1' }
Resolve-DnsName _dmarc.microsoft.com -Type TXT
```

Verificación: el informe identifica al menos cinco indicadores y explica por qué el mensaje no debe responderse ni abrirse. Los comandos DNS son de solo lectura y se usan para comparar un dominio legítimo con el ficticio.

## 11. Paso 6 — Simulación de artefactos de ransomware

Objetivo: practicar la recolección de evidencia con archivos inofensivos.

```powershell
$sim = "C:\Incidentes\SIM-2026-001"
New-Item -ItemType Directory -Path "$sim\Afectados" -Force

1..5 | ForEach-Object {
  "Documento de prueba $_ para el laboratorio." |
    Out-File "$sim\Afectados\factura-$_.docx.locked" -Encoding UTF8
}

@"
SIMULACION DE LABORATORIO - NO ES UN INCIDENTE REAL
Este archivo representa una nota de rescate con fines educativos.
No ejecute ningun archivo ni pague ningun rescate.
"@ | Out-File "$sim\Afectados\LEEME.txt" -Encoding UTF8

Get-ChildItem "$sim\Afectados" | Format-Table Name, Length, LastWriteTime
```

Los archivos son texto plano. No se crean ejecutables, scripts de cifrado ni tareas maliciosas. La simulación sirve para practicar el reconocimiento de extensión, nota de rescate, alcance y evidencia.

## 12. Paso 7 — Recolección de evidencia

Objetivo: capturar estado volátil y logs sin modificar el sistema.

```powershell
$ev = "C:\Incidentes\SIM-2026-001\Evidencia"

Get-Process | Sort-Object StartTime -Descending |
  Select-Object -First 50 Id, ProcessName, StartTime, Path |
  Export-Csv "$ev\10-procesos.csv" -NoTypeInformation -Encoding UTF8

Get-NetTCPConnection -State Established |
  Select-Object LocalAddress, LocalPort, RemoteAddress, RemotePort, OwningProcess |
  Export-Csv "$ev\11-conexiones.csv" -NoTypeInformation -Encoding UTF8

Get-CimInstance Win32_Process |
  Select-Object ProcessId, ParentProcessId, Name, CommandLine |
  Export-Csv "$ev\12-wmi-procesos.csv" -NoTypeInformation -Encoding UTF8

Get-ScheduledTask | Where-Object { $_.TaskPath -notlike '\Microsoft\*' } |
  Select-Object TaskPath, TaskName, State |
  Export-Csv "$ev\13-tareas.csv" -NoTypeInformation -Encoding UTF8

Get-Service | Where-Object Status -eq 'Running' |
  Select-Object Name, DisplayName, StartType |
  Export-Csv "$ev\14-servicios.csv" -NoTypeInformation -Encoding UTF8

wevtutil epl Security "$ev\20-Security.evtx"
wevtutil epl System "$ev\21-System.evtx"
wevtutil epl Application "$ev\22-Application.evtx"

Get-ChildItem $ev -File |
  Get-FileHash -Algorithm SHA256 |
  Export-Csv "C:\Incidentes\SIM-2026-001\hashes-evidencia.csv" -NoTypeInformation -Encoding UTF8
```

Verificación: la carpeta contiene procesos, conexiones, tareas, servicios, tres logs `.evtx` y un archivo de hashes. El hash se calcula después de exportar y se guarda fuera de la carpeta de evidencia para no incluirse a sí mismo.

## 13. Paso 8 — Análisis de eventos

Objetivo: buscar señales en los logs exportados y en los eventos locales.

```powershell
$desde = (Get-Date).AddDays(-2)

Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4625; StartTime=$desde} -MaxEvents 30 |
  Select-Object TimeCreated, Id, MachineName, Message |
  Format-List

Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4740; StartTime=$desde} -MaxEvents 20 |
  Select-Object TimeCreated, Id, Message

Get-WinEvent -FilterHashtable @{LogName='System'; Id=7045; StartTime=$desde} -MaxEvents 20 |
  Select-Object TimeCreated, Id, Message

Get-WinEvent -FilterHashtable @{
  LogName='Microsoft-Windows-Windows Defender/Operational'; Id=1116,1117,5001,5007
} -MaxEvents 30 | Select-Object TimeCreated, Id, Message

Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4688; StartTime=$desde} -MaxEvents 20 |
  Select-Object TimeCreated, Id, Message
```

En el laboratorio pueden no existir eventos 4625, 4740 o 7045. En ese caso se documenta "sin evidencia en el periodo" y se explica qué significaría cada evento. La ausencia de evidencia no equivale a ausencia de incidente: depende de la auditoría habilitada y de la retención.

## 14. Paso 9 — Contención y decisiones

Objetivo: decidir y documentar la contención sin ejecutar acciones destructivas.

| Decisión | ¿Se aplica en el laboratorio? | Justificación |
|---|---|---|
| Aislar el equipo por EDR | No disponible | Se simula con desconexión de red |
| Desconectar cable/Wi-Fi | Opcional, con consola | Corta la sesión remota |
| Deshabilitar cuenta comprometida | No hay cuenta comprometida | Se documenta el procedimiento |
| Bloquear dominio/IP | En firewall perimetral | Requiere autorización |
| Revocar sesiones M365 | No aplica al laboratorio | Se documenta el runbook |
| Preservar evidencia | Sí | Carpeta y hashes |
| Notificar a seguridad | Sí, en el informe | Escalamiento simulado |

```powershell
# Solo en la consola de la VM y si se desea practicar la desconexión
Get-NetAdapter | Select-Object Name, Status, LinkSpeed
# Disable-NetAdapter -Name "Ethernet" -Confirm:$false
# Enable-NetAdapter -Name "Ethernet"
```

No se ejecutan los comandos comentados sin necesidad. En producción, el aislamiento se hace desde EDR o el switch, no deshabilitando la red de un equipo administrado por RDP.

## 15. Paso 10 — Recuperación y verificación

Objetivo: restaurar los archivos simulados desde una copia y comprobar integridad.

```powershell
$sim = "C:\Incidentes\SIM-2026-001"
New-Item -ItemType Directory -Path "$sim\Respaldo" -Force
Copy-Item "$sim\Afectados\*.txt" "$sim\Respaldo\" -Force

# Restaurar los documentos simulados con su nombre original
1..5 | ForEach-Object {
  "Documento de prueba $_ restaurado." |
    Out-File "$sim\Afectados\factura-$_.docx" -Encoding UTF8
}

Get-ChildItem "$sim\Afectados" | Format-Table Name, Length
Get-FileHash "$sim\Afectados\factura-1.docx" -Algorithm SHA256
```

Verificación: los archivos restaurados existen, tienen contenido y hash calculable; la nota de rescate se conserva como evidencia; el informe indica qué se restauró, desde dónde y con qué resultado. En un incidente real, la restauración se hace desde un respaldo verificado y en un equipo erradicado, no sobre el mismo disco comprometido.

## 16. Criterios de verificación

| N.º | Criterio | Comando | Resultado esperado |
|---|---|---|---|
| 1 | Línea base completa | `Get-ChildItem $base` | Archivos 00 a 06 |
| 2 | Defender activo | `Get-MpComputerStatus` | `AntivirusEnabled: True` |
| 3 | Firewall activo | `Get-NetFirewallProfile` | Tres perfiles `True` |
| 4 | Auditoría habilitada | `auditpol /get /category:*` | Éxito/fracaso en logon |
| 5 | Administradores auditados | Consulta por SID | Solo cuentas esperadas |
| 6 | BitLocker verificado | `Get-BitLockerVolume` | Estado documentado |
| 7 | Phishing analizado | Informe | Cinco indicadores |
| 8 | Evidencia recolectada | `Get-ChildItem $ev` | CSV, EVTX y hashes |
| 9 | Eventos revisados | `Get-WinEvent` | Búsquedas documentadas |
| 10 | Contención decidida | Informe | Tabla de decisiones |
| 11 | Recuperación probada | Archivos restaurados | Integridad verificada |
| 12 | Timeline completo | Informe | Horas y responsables |

## 17. Errores frecuentes y solución

| Error | Causa | Solución |
|---|---|---|
| `Get-BitLockerVolume` no reconocido | Edición o módulo no disponible | Verificar Windows Pro y ejecutar como admin |
| `Get-Tpm` indica ausente | VM sin TPM virtual | Habilitar vTPM o documentar limitación |
| `auditpol` rechaza subcategoría | GUID mal escrito o comando sin admin | Usar GUID correcto y elevar PowerShell |
| No aparecen eventos 4688 | Auditoría no aplicada aún | Repetir auditoría y generar actividad |
| `wevtutil` falla | Ruta inexistente o sin permisos | Crear carpeta y ejecutar como admin |
| CSV vacío | Consulta sin resultados | Documentar ausencia y revisar filtros |
| Hash distinto | Archivo modificado después | Recolectar de nuevo y registrar hora |
| Se pierde la VM por red | Se deshabilitó el adaptador | Restaurar desde consola o snapshot |

## 18. Entregables

- Informe `LAB11-Informe-ApellidoNombre.md` o PDF con portada y fecha.
- Tabla de línea base: Defender, firewall, BitLocker, TPM, parches y auditoría.
- Lista de administradores locales y justificación.
- Análisis del correo de phishing con al menos cinco indicadores.
- Carpeta de evidencia con CSV, EVTX y hashes, o captura de su estructura.
- Timeline `SIM-2026-001` con al menos ocho eventos y responsables.
- Tabla de decisiones de contención y justificación.
- Resultado de la recuperación simulada y verificación de integridad.
- Tres lecciones aprendidas y tres acciones de mejora con dueño y fecha.
- Conclusión sobre el nivel de madurez del endpoint.

## 19. Limpieza y consideraciones de seguridad

Al finalizar, restaurar la instantánea `base-limpia` o eliminar la VM. Si se reutiliza el entorno:

```powershell
Remove-LocalUser -Name "soporte.lab"
Remove-Item -Path "C:\Incidentes\SIM-2026-001" -Recurse -Force
```

Advertencia: `Remove-Item -Recurse -Force` y `Remove-LocalUser` son destructivos. Se ejecutan solo en la VM de laboratorio, después de confirmar la ruta con `Get-Location` y `Get-ChildItem`.

Consideraciones: no se usan credenciales corporativas reales, no se conecta la VM a la red de producción y no se copian archivos sospechosos reales. La evidencia del laboratorio contiene datos ficticios; aun así se protege y se elimina al terminar. Todo incidente real se reporta por el canal definido y se maneja con autorización de seguridad y jefatura.
