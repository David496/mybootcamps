# Laboratorio 05 — Cinco incidentes en Andes Soluciones

## 1. Objetivo

Aplicar la metodología de troubleshooting y las herramientas de diagnóstico en cinco incidentes reproducibles sobre una máquina virtual Windows 11. El estudiante debe documentar cada caso con síntoma, hipótesis, evidencia, causa raíz, solución, verificación y artículo de base de conocimiento.

El laboratorio no evalúa la velocidad, sino la calidad del razonamiento y de la evidencia. Un caso resuelto por casualidad, sin causa documentada, se considera incompleto.

## 2. Escenario empresarial

Andes Soluciones S.A.C. opera con dominio `andes.local`, red `192.168.10.0/24`, controlador `SRV-DC01` en `192.168.10.10` y una sede secundaria en `192.168.20.0/24`. La mesa de ayuda recibe cinco incidentes el mismo día. El estudiante actúa como técnico de L1/L2 y debe resolverlos o escalarlos con un paquete de evidencia.

En el laboratorio, la VM se llama `WS-LAB05`, está en grupo de trabajo y simula el dominio con grupos locales. Cuando un procedimiento requiera dominio, se indica la equivalencia.

## 3. Requisitos

**Hardware:**

- Host con 16 GB de RAM y virtualización habilitada.
- 80 GB libres.
- VM Windows 11 Pro con 4 vCPU y 8 GB de RAM.

**Software:**

- Windows 11 Pro actualizado.
- PowerShell 5.1 o superior.
- Sysinternals opcional: Process Explorer, Autoruns, TCPView.
- Bloc de notas y Microsoft Print to PDF.

**Red:**

- Adaptador NAT con salida a Internet.
- Opcional: segunda VM para pruebas de SMB y RDP.
- Opcional: dominio de pruebas con `SRV-DC01`.

## 4. Topología

```mermaid
flowchart LR
  U[Usuario jperez] --> WS[WS-LAB05<br/>Windows 11 Pro]
  WS -->|SMB 445| SRV[SRV-DC01<br/>192.168.10.10]
  WS -->|DNS 53| DNS[DNS andes.local]
  WS -->|Impresión| PRN[HP Ventas<br/>192.168.10.50]
  WS -->|RDP 3389| SUP[Equipo de soporte]
  WS --> NET[Windows Update / Internet]
```

## 5. Preparación del entorno

1. Crear la VM con UEFI, TPM 2.0 y Windows 11 Pro.
2. Instalar actualizaciones y herramientas de integración.
3. Crear una instantánea llamada `Base-limpia`.
4. Crear usuarios y grupos:

```powershell
New-LocalGroup -Name "Contabilidad" -Description "Área de contabilidad"
New-LocalGroup -Name "Soporte" -Description "Soporte técnico"
New-LocalUser -Name "jperez" -FullName "Jorge Pérez" -Description "Analista contable" -NoPassword
$clave = Read-Host -AsSecureString "Contraseña temporal de jperez"
Set-LocalUser -Name "jperez" -Password $clave
Add-LocalGroupMember -Group "Usuarios" -Member "jperez"
Add-LocalGroupMember -Group "Contabilidad" -Member "jperez"
Add-LocalGroupMember -Group "Soporte" -Member "soporte"
```

5. Crear la carpeta y el recurso compartido:

```powershell
New-Item -ItemType Directory -Path "D:\Contabilidad" -Force
New-Item -ItemType Directory -Path "D:\Contabilidad\2026" -Force
icacls "D:\Contabilidad" /grant "Contabilidad:(OI)(CI)M"
icacls "D:\Contabilidad" /grant "Soporte:(OI)(CI)R"
New-SmbShare -Name "Contabilidad" -Path "D:\Contabilidad" -ChangeAccess "Contabilidad" -ReadAccess "Soporte"
```

6. Compartir Microsoft Print to PDF como `PDF-Lab`:

```powershell
Add-Printer -Name "PDF-Lab" -DriverName "Microsoft Print To PDF" -PortName "PORTPROMPT:"
Set-Printer -Name "PDF-Lab" -Shared $true -ShareName "PDF-Lab"
```

7. Crear una instantánea `Escenario-base` después de la preparación.

## 6. Caso 1 — Acceso denegado a la carpeta de Contabilidad

**Ticket:** `jperez` no puede guardar archivos en `\\WS-LAB05\Contabilidad\2026`. Puede leer, pero recibe “Acceso denegado” al escribir.

**Síntomas:** el acceso por UNC funciona para lectura; la escritura falla solo para `jperez`. Otros usuarios de Contabilidad escriben sin problema.

**Hipótesis:**

1. El permiso SMB es insuficiente.
2. El permiso NTFS tiene una denegación explícita.
3. La carpeta tiene herencia bloqueada.
4. El archivo está abierto por otro proceso.

**Evidencia:**

```cmd
whoami /groups | findstr /I "Contabilidad"
net use Z: \\WS-LAB05\Contabilidad
icacls "D:\Contabilidad"
icacls "D:\Contabilidad\2026"
Get-SmbShareAccess -Name "Contabilidad"
```

**Simulación del fallo:**

```powershell
icacls "D:\Contabilidad\2026" /deny "jperez:(OI)(CI)(W)"
```

**Análisis:** el permiso SMB concede Cambiar al grupo Contabilidad y `jperez` pertenece al grupo. La ACL de `2026` muestra una denegación explícita de escritura para `jperez`, que prevalece sobre el permiso permitido.

**Solución:**

```powershell
icacls "D:\Contabilidad\2026" /remove:d "jperez"
icacls "D:\Contabilidad\2026" /inheritance:e
icacls "D:\Contabilidad\2026"
```

**Verificación:** iniciar sesión como `jperez`, crear `prueba.txt`, modificarlo y eliminarlo. Confirmar que `soporte` solo puede leer.

**Documentación:** registrar la denegación, el grupo afectado, la corrección y la prueba. Crear una KB sobre denegaciones explícitas en carpetas heredadas.

## 7. Caso 2 — Cola de impresión atascada

**Ticket:** el área de Ventas envió tres facturas a `PDF-Lab` y ninguna se genera. La cola muestra trabajos en estado “Error” o “En pausa”.

**Síntomas:** la impresora aparece disponible, pero los trabajos no avanzan. El servicio Spooler está activo.

**Hipótesis:**

1. La impresora está en pausa.
2. Un trabajo corrupto bloquea la cola.
3. El servicio Spooler está inestable.
4. El puerto o el controlador es incorrecto.

**Evidencia:**

```powershell
Get-Service -Name Spooler
Get-Printer -Name "PDF-Lab" | Select-Object Name, PrinterStatus, PortName, DriverName
Get-PrintJob -PrinterName "PDF-Lab"
Get-WinEvent -FilterHashtable @{LogName="Microsoft-Windows-PrintService/Admin"; StartTime=(Get-Date).AddHours(-2)} -MaxEvents 20
```

**Simulación:**

1. Abrir la cola de `PDF-Lab` y elegir “Pausar impresión”.
2. Enviar dos documentos desde el Bloc de notas.
3. Confirmar que la cola los retiene.
4. Reanudar la impresión.

**Análisis:** la cola estaba pausada; los trabajos se acumularon sin error de controlador. Si al reanudar un trabajo queda bloqueado, se detiene el spooler, se respalda y limpia `C:\Windows\System32\spool\PRINTERS` y se reinicia.

**Solución:**

```powershell
Restart-Service -Name Spooler -Force
Get-Service -Name Spooler
Get-PrintJob -PrinterName "PDF-Lab"
```

Si hay un trabajo corrupto:

```powershell
Stop-Service -Name Spooler -Force
New-Item -ItemType Directory -Path "C:\Evidencia\spool" -Force | Out-Null
Copy-Item "C:\Windows\System32\spool\PRINTERS\*" "C:\Evidencia\spool" -ErrorAction SilentlyContinue
Remove-Item "C:\Windows\System32\spool\PRINTERS\*" -Force -ErrorAction SilentlyContinue
Start-Service -Name Spooler
```

**Verificación:** imprimir una página de prueba, confirmar que el PDF se genera y que la cola queda vacía.

**Documentación:** causa, trabajos afectados, respaldo de la cola y prueba. KB: “Cola de impresión detenida: diagnóstico y limpieza segura”.

## 8. Caso 3 — Inicio de sesión lento

**Ticket:** `WS-LAB05` tarda más de tres minutos en mostrar el escritorio después de iniciar sesión. Ocurre desde hace una semana.

**Síntomas:** el disco y la CPU tienen actividad alta al inicio; después el equipo funciona con normalidad.

**Hipótesis:**

1. Programas de inicio agregados recientemente.
2. Servicio de terceros con inicio automático.
3. Perfil dañado.
4. Disco lento o con errores.
5. Política de inicio o script de login.

**Evidencia:**

```powershell
Get-CimInstance Win32_StartupCommand | Select-Object Name, Command, Location, User
Get-Service | Where-Object StartType -eq "Automatic" | Select-Object Name, Status, DisplayName
wevtutil sl "Microsoft-Windows-Diagnostics-Performance/Operational" /e:true
Get-WinEvent -LogName "Microsoft-Windows-Diagnostics-Performance/Operational" -MaxEvents 20 |
  Where-Object Id -in 100,101,102,103,109
Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus
```

**Simulación:**

```powershell
$inicio = "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\StartUp\demo-lento.cmd"
"@echo off`nping -n 45 127.0.0.1 > nul" | Out-File $inicio -Encoding ASCII
```

Cerrar sesión y volver a entrar. El script demora el escritorio y aparece una ventana de consola.

**Análisis:** el elemento de inicio `demo-lento.cmd` no está firmado, se ejecuta para todos los usuarios y añade 45 segundos de espera. No hay errores de disco ni servicios fallando.

**Solución:**

```powershell
Remove-Item "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\StartUp\demo-lento.cmd" -Force
Get-CimInstance Win32_StartupCommand | Select-Object Name, Command, Location
```

**Verificación:** cerrar sesión, medir el tiempo hasta el escritorio y confirmar que no aparece la consola. Revisar el evento 100 de Diagnostics-Performance antes y después.

**Documentación:** comparar tiempos, identificar el origen del script y recomendar una revisión de los programas de inicio antes de instalar software.

## 9. Caso 4 — Cuenta bloqueada

**Ticket:** `jperez` no puede iniciar sesión. El mensaje indica que la cuenta está bloqueada. El usuario asegura que escribió bien la contraseña.

**Síntomas:** el bloqueo ocurre después de varios intentos. No hay otros usuarios afectados.

**Hipótesis:**

1. El usuario escribió mal la contraseña varias veces.
2. Una aplicación o dispositivo guarda una contraseña antigua.
3. Una tarea programada o servicio usa la cuenta.
4. La política de bloqueo es demasiado agresiva.

**Preparación de la política local:**

```cmd
net accounts /lockoutthreshold:3 /lockoutduration:15 /lockoutwindow:15
net accounts
```

**Evidencia:**

```powershell
Get-LocalUser -Name "jperez" | Select-Object Name, Enabled, LastLogon, PasswordLastSet
Get-WinEvent -FilterHashtable @{LogName="Security"; Id=4625,4740; StartTime=(Get-Date).AddHours(-2)} -MaxEvents 20
```

**Simulación:**

```cmd
net use \\localhost\IPC$ /user:WS-LAB05\jperez Incorrecta1
net use \\localhost\IPC$ /user:WS-LAB05\jperez Incorrecta2
net use \\localhost\IPC$ /user:WS-LAB05\jperez Incorrecta3
```

Intentar iniciar sesión con `jperez`: Windows muestra que la cuenta está bloqueada. Confirmar en `lusrmgr.msc` (Propiedades de la cuenta) y en el evento 4740.

**Análisis:** los tres intentos fallidos activaron el bloqueo. En un dominio, el evento 4740 del controlador indica el equipo de origen; en local, el evento 4625 muestra el equipo y el proceso.

**Solución:** desbloquear en `lusrmgr.msc` (Usuarios → Propiedades → desmarcar “La cuenta está bloqueada”) o esperar la duración configurada. Si hay una credencial antigua, eliminarla:

```cmd
cmdkey /list
cmdkey /delete:WS-LAB05
net use * /delete
```

**Verificación:** iniciar sesión con la contraseña correcta, confirmar que no hay nuevos 4625/4740 durante 30 minutos y revisar el origen de los intentos.

**Documentación:** causa, política, evidencia, acciones y recomendación de revisar dispositivos con credenciales antiguas. En dominio, usar `Unlock-ADAccount` y revisar el evento 4740 en `SRV-DC01`.

## 10. Caso 5 — Resolución de nombres intermitente

**Ticket:** las aplicaciones tardan en abrir y a veces no encuentran `SRV-DC01.andes.local`. El ping a `192.168.10.10` funciona siempre.

**Síntomas:** fallos intermitentes por nombre, no por IP. Ocurre en un equipo y no en los demás.

**Hipótesis:**

1. DNS primario incorrecto o inaccesible.
2. Sufijo de dominio mal configurado.
3. Caché DNS corrupta.
4. Firewall bloqueando el puerto 53.
5. Problema en el servidor DNS.

**Evidencia:**

```powershell
Get-DnsClientServerAddress -AddressFamily IPv4
Get-DnsClientGlobalSetting
ipconfig /all
Resolve-DnsName SRV-DC01.andes.local
nslookup SRV-DC01.andes.local
Test-NetConnection -ComputerName 192.168.10.10 -Port 53
```

**Simulación:**

```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 192.168.10.99,192.168.10.10
Clear-DnsClientCache
Measure-Command { Resolve-DnsName SRV-DC01.andes.local -ErrorAction SilentlyContinue }
```

**Análisis:** el DNS primario `192.168.10.99` no responde; el cliente espera el tiempo de timeout antes de usar el secundario. Por eso algunas aplicaciones fallan y otras solo tardan.

**Solución:**

```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 192.168.10.10
Clear-DnsClientCache
Resolve-DnsName SRV-DC01.andes.local
```

**Verificación:** la resolución responde en menos de un segundo, las aplicaciones abren con normalidad y `ipconfig /all` muestra solo el DNS corporativo.

**Documentación:** causa, tiempo de espera, corrección y recomendación de revisar la configuración DHCP para no distribuir DNS retirados.

## 11. Flujo de trabajo por caso

```mermaid
flowchart TD
  A[Recibir ticket] --> B[Registrar síntoma y alcance]
  B --> C[Tomar evidencia]
  C --> D[Hipótesis]
  D --> E[Comprobar una variable]
  E -->|No| D
  E -->|Sí| F[Causa raíz]
  F --> G[Aplicar solución y reversión]
  G --> H[Verificar con el usuario]
  H --> I[Documentar y crear KB]
```

Para cada caso, el estudiante debe registrar:

- Hora de inicio y fin.
- Usuario y equipo.
- Síntoma exacto.
- Hipótesis y pruebas.
- Comandos y salidas relevantes.
- Causa raíz.
- Solución y reversión.
- Verificación.
- KB propuesta.

## 12. Criterios de verificación

| Caso | Evidencia mínima | Resultado esperado |
|---|---|---|
| 1. Permisos | `icacls`, `whoami /groups`, archivo creado | `jperez` escribe; `soporte` solo lee |
| 2. Impresión | `Get-PrintJob`, PDF generado | Cola vacía y documento correcto |
| 3. Inicio | Evento 100, tiempo medido | Inicio normal sin script |
| 4. Cuenta | 4625/4740, inicio correcto | Cuenta desbloqueada y sin nuevos fallos |
| 5. DNS | `Resolve-DnsName`, `ipconfig /all` | Resolución rápida y correcta |

## 13. Errores frecuentes

| Error | Causa | Solución |
|---|---|---|
| `icacls` no reconoce el grupo | Nombre mal escrito o grupo inexistente | Usar `Get-LocalGroup` y el nombre exacto |
| El recurso no se mapea | SMB no accesible o credenciales | Probar `Test-NetConnection -Port 445` |
| La impresora sigue en pausa | No se reanudó la cola | Revisar estado y reanudar |
| El script de inicio no se ejecuta | Ruta o política | Verificar `Shell:Startup` y `Win32_StartupCommand` |
| La cuenta no se desbloquea | Duración de bloqueo | Esperar o desbloquear en `lusrmgr.msc` |
| DNS sigue fallando | Caché o configuración de DHCP | `Clear-DnsClientCache`, revisar adaptador |
| El evento no aparece | Registro o auditoría deshabilitada | Habilitar auditoría y repetir |

## 14. Entregables

1. Bitácora de los cinco casos con hora y responsable.
2. Capturas de evidencia antes y después.
3. Salidas de los comandos principales.
4. Informe técnico de cada caso con causa raíz y verificación.
5. Dos artículos de KB completos (permisos y DNS, o impresión y cuenta).
6. Reflexión final: qué caso fue más difícil, qué evidencia faltó y qué cambiaría en el proceso.

## 15. Limpieza

- Restaurar la instantánea `Base-limpia` o eliminar la VM.
- Eliminar usuarios, grupos y recursos de prueba si se conserva.
- Borrar las capturas y archivos de evidencia con datos del laboratorio.
- Restaurar la política de bloqueo si se modificó.
- Documentar cualquier cambio que quede en el equipo.

## Referencias

- [Microsoft Troubleshooting](https://learn.microsoft.com/es-es/troubleshoot/) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-WinEvent](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.diagnostics/get-winevent) — Microsoft Learn. Consultado: 2026-12-11.
- [icacls](https://learn.microsoft.com/es-es/windows-server/administration/windows-commands/icacls) — Microsoft Learn. Consultado: 2026-12-11.
- [Solución de problemas de impresión](https://learn.microsoft.com/en-us/troubleshoot/windows-server/printing/troubleshoot-printing-and-best-practices) — Microsoft Learn. Consultado: 2026-12-11.
- [Sysinternals](https://learn.microsoft.com/es-es/sysinternals/) — Microsoft Learn. Consultado: 2026-12-11.
- [ITIL 4](https://www.axelos.com/best-practice-solutions/itil) — AXELOS/PeopleCert. Consultado: 2026-12-11.
