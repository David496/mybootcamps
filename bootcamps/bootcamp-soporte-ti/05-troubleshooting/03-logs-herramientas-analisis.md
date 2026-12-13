# Lección 03 — Registros, herramientas y análisis

## Introducción

Los registros son la memoria del sistema. Cuando el usuario dice “falló ayer a las 10:15”, el evento con esa hora, el módulo que falló y el código de error pueden explicar más que una hora de pruebas manuales. Esta lección enseña a leer registros de Windows y de aplicaciones, a filtrarlos sin perder evidencia, a usar las herramientas de análisis de Microsoft y Sysinternals, y a construir una línea de tiempo que conecte los hechos.

El análisis de logs no consiste en buscar la palabra “error” y copiar la primera línea. Consiste en formular una pregunta, seleccionar la fuente correcta, filtrar el ruido, correlacionar eventos y explicar el resultado en lenguaje técnico.

## Objetivos de aprendizaje

Al finalizar la lección, el estudiante podrá:

1. Identificar las fuentes de registro relevantes para un incidente.
2. Navegar y filtrar el Visor de eventos por registro, nivel, origen, ID y tiempo.
3. Consultar eventos con `Get-WinEvent` y `wevtutil`.
4. Exportar evidencia en `.evtx`, CSV y texto sin alterar el original.
5. Interpretar eventos de aplicación, sistema, seguridad y arranque.
6. Usar Monitor de confiabilidad, Monitor de rendimiento y Monitor de recursos.
7. Analizar procesos, archivos y conexiones con Sysinternals.
8. Diagnosticar conectividad con ping, tracert, pathping, nslookup y pktmon.
9. Analizar un volcado de memoria y un informe de Windows Error Reporting.
10. Construir una línea de tiempo y documentar la evidencia.

## 1. Fuentes de registro

| Fuente | Ubicación | Qué contiene |
|---|---|---|
| Registros de Windows | Visor de eventos | System, Application, Security, Setup |
| Registros de aplicaciones | Visor de eventos o carpeta propia | Errores, transacciones, auditoría |
| Windows Error Reporting | `C:\ProgramData\Microsoft\Windows\WER` | Informes de fallos y volcados |
| Volcados de memoria | `C:\Windows\Minidump`, `C:\Windows\MEMORY.DMP` | Estado del kernel en un BSOD |
| ETW | Proveedores y sesiones de seguimiento | Telemetría detallada de componentes |
| IIS | `C:\inetpub\logs\LogFiles` | Peticiones HTTP, errores, tiempos |
| PowerShell | Visor de eventos, transcripciones si están activas | Ejecución de comandos |
| Sysmon | Visor de eventos, si está instalado | Procesos, red, archivos, registro |
| Firewall y Defender | Visor de eventos | Conexiones bloqueadas, detecciones |

Antes de buscar, preguntar: ¿qué componente falló?, ¿en qué equipo?, ¿a qué hora?, ¿qué usuario?, ¿qué aplicación? La respuesta define la fuente.

## 2. Visor de eventos

`eventvwr.msc` organiza los registros en árbol. Los más usados:

- **Windows Logs → System:** arranque, servicios, controladores, energía, disco.
- **Windows Logs → Application:** aplicaciones, Windows Error Reporting, .NET Runtime.
- **Windows Logs → Security:** inicios de sesión, privilegios, cambios de cuenta.
- **Windows Logs → Setup:** instalación y actualizaciones.
- **Applications and Services Logs:** registros por componente (TaskScheduler, PowerShell, Windows Defender, TerminalServices).

Filtro práctico:

1. Clic derecho en el registro → Filtrar registro actual.
2. Nivel: Error y Crítico para empezar; Advertencia si se busca una degradación.
3. Origen: proveedor específico.
4. Identificador: ID conocido.
5. Intervalo: ventana del incidente, con margen antes y después.
6. Guardar como vista personalizada con un nombre reutilizable.

El visor muestra la hora local del equipo. El XML del evento contiene la hora UTC. Al correlacionar equipos en zonas horarias distintas, se usa UTC para evitar errores.

## 3. Consultas con PowerShell

```powershell
Get-WinEvent -ListLog * | Where-Object RecordCount -gt 0 | Sort-Object RecordCount -Descending | Select-Object -First 20
Get-WinEvent -LogName System -MaxEvents 50
Get-WinEvent -LogName System -Oldest -MaxEvents 20
Get-WinEvent -FilterHashtable @{LogName="System"; Level=1,2; StartTime=(Get-Date).AddDays(-2)}
Get-WinEvent -FilterHashtable @{LogName="Application"; Id=1000,1001,1026; StartTime=(Get-Date).AddDays(-7)}
Get-WinEvent -FilterHashtable @{LogName="Security"; Id=4625,4740; StartTime=(Get-Date).AddHours(-24)}
Get-WinEvent -FilterXPath "*[System[EventID=41]]" -LogName System -MaxEvents 10
```

`Get-WinEvent -FilterHashtable` es más rápido que filtrar con `Where-Object` sobre todos los eventos. `-Oldest` invierte el orden y es útil para reconstruir una secuencia.

Exportar:

```powershell
Get-WinEvent -FilterHashtable @{LogName="System"; StartTime=(Get-Date).AddDays(-1)} |
  Export-Csv "C:\Evidencia\system.csv" -NoTypeInformation -Encoding UTF8

wevtutil epl System "C:\Evidencia\System.evtx"
wevtutil epl Application "C:\Evidencia\Application.evtx"
```

El `.evtx` conserva el evento original y se puede abrir en otro equipo. El CSV es cómodo para analizar, pero puede perder campos. Guardar ambos y calcular el hash:

```powershell
Get-FileHash "C:\Evidencia\System.evtx" -Algorithm SHA256
```

## 4. wevtutil

```cmd
wevtutil el
wevtutil gl System
wevtutil qe System /c:10 /rd:true /f:text
wevtutil qe System /q:"*[System[(EventID=41)]]" /c:5 /rd:true /f:text
wevtutil qe Security /q:"*[System[(EventID=4625)]]" /c:10 /rd:true /f:text
wevtutil epl System C:\Evidencia\System.evtx
```

- `el` enumera registros.
- `gl` muestra configuración y tamaño máximo.
- `qe` consulta.
- `epl` exporta el registro completo.
- `/rd:true` invierte el orden para mostrar lo más reciente primero.

Si el registro está lleno y configurado para sobrescribir, la evidencia antigua puede haberse perdido. Revisar `gl` y aumentar el tamaño solo con una política de retención definida.

## 5. Identificadores útiles

| ID | Registro | Uso |
|---|---|---|
| 41 | System | Apagado o reinicio inesperado |
| 6008 | System | Apagado no planificado |
| 1074 | System | Apagado iniciado por proceso o usuario |
| 7000 / 7009 | System | Servicio no inicia / timeout |
| 7031 / 7034 | System | Servicio terminó inesperadamente |
| 7036 | System | Cambio de estado de servicio |
| 1000 | Application | Error de aplicación con módulo |
| 1001 | Application | Windows Error Reporting |
| 1026 | Application | Excepción de .NET Framework |
| 4624 | Security | Inicio de sesión correcto |
| 4625 | Security | Inicio de sesión fallido |
| 4648 | Security | Credenciales explícitas |
| 4672 | Security | Privilegios especiales |
| 4720 / 4726 | Security | Cuenta creada / eliminada |
| 4732 | Security | Miembro agregado a grupo |
| 4740 | Security | Cuenta bloqueada |
| 4767 | Security | Cuenta desbloqueada |
| 1500 / 1501 | System | Directiva de grupo aplicada |

Un evento aislado no es una causa. Se busca patrón, recurrencia, hora y relación con otros eventos.

## 6. Monitor de confiabilidad

`perfmon /rel` abre el Monitor de confiabilidad, que muestra por día:

- Fallos de aplicación.
- Fallos de Windows.
- Advertencias.
- Instalaciones y cambios.
- Errores de hardware.

Es útil para responder “¿qué cambió antes de que empezara el problema?”. Se complementa con `Get-CimInstance Win32_ReliabilityRecords`:

```powershell
Get-CimInstance Win32_ReliabilityRecords |
  Sort-Object TimeGenerated -Descending |
  Select-Object -First 20 TimeGenerated, SourceName, EventIdentifier, ProductName, Message
```

## 7. Monitor de rendimiento y Monitor de recursos

`perfmon.msc` permite crear conjuntos de recopiladores y registrar métricas durante horas. `resmon` muestra en tiempo real CPU, disco, red y memoria, con procesos y archivos abiertos.

Contadores útiles:

| Contador | Qué mide | Umbral de atención |
|---|---|---|
| `\Processor(_Total)\% Processor Time` | Uso de CPU | Sostenido > 85–90% |
| `\Memory\Available MBytes` | RAM disponible | Menos de 500 MB en estación |
| `\PhysicalDisk(_Total)\Avg. Disk sec/Read` | Latencia de lectura | > 25 ms en disco local |
| `\PhysicalDisk(_Total)\Avg. Disk Queue Length` | Cola de disco | > 2 por disco |
| `\Network Interface(*)\Bytes Total/sec` | Throughput | Comparar con línea base |

```powershell
Get-Counter "\Processor(_Total)\% Processor Time" -SampleInterval 2 -MaxSamples 10
Get-Counter "\PhysicalDisk(_Total)\Avg. Disk sec/Transfer" -SampleInterval 2 -MaxSamples 10
logman create counter PerfLab -c "\Processor(_Total)\% Processor Time" -si 00:00:05 -f csv -o C:\Evidencia\perf
logman start PerfLab
logman stop PerfLab
```

No se debe interpretar un pico aislado como problema. Se busca un patrón sostenido durante el síntoma.

## 8. Sysinternals

| Herramienta | Uso | Precaución |
|---|---|---|
| Process Explorer | Árbol de procesos, handles, DLL, firma | Requiere elevación para algunos datos |
| Process Monitor | Archivos, registro, red, procesos en tiempo real | Genera archivos grandes; detener al terminar |
| Autoruns | Programas de inicio, servicios, tareas, drivers | Revisar firma y ruta antes de deshabilitar |
| TCPView | Conexiones TCP/UDP por proceso | No cerrar procesos del sistema sin analizar |
| PsList / PsInfo | Inventario rápido de procesos y sistema | Usar versión oficial |
| PsLogList | Lectura de eventos desde línea de comandos | Requiere permisos |
| WinDbg Preview | Análisis de volcados | Requiere símbolos para precisión |

Flujo con Process Monitor:

1. Ejecutar como administrador.
2. Configurar filtros: `Process Name is mi-app.exe`, `Result is ACCESS DENIED` o `Path contains config`.
3. Reproducir el fallo.
4. Detener la captura y guardar el `.pml`.
5. Analizar la operación, la ruta y el resultado.
6. Cerrar la herramienta y eliminar capturas con datos sensibles.

Process Monitor puede capturar rutas y nombres de usuario; no debe quedar ejecutándose en un equipo de producción ni compartirse sin revisar su contenido.

## 9. Herramientas de red

```powershell
ping -n 10 192.168.10.10
tracert -d 192.168.10.10
pathping 192.168.10.10
nslookup SRV-DC01.andes.local
Resolve-DnsName SRV-DC01.andes.local -Type A
Test-NetConnection -ComputerName SRV-DC01 -Port 445 -InformationLevel Detailed
Get-NetTCPConnection -State Established | Select-Object LocalAddress, LocalPort, RemoteAddress, RemotePort, OwningProcess
netstat -ano
arp -a
```

| Herramienta | Responde | Limitación |
|---|---|---|
| `ping` | Alcance ICMP y latencia | Algunos equipos bloquean ICMP |
| `tracert` | Ruta por saltos | No muestra la causa de pérdida |
| `pathping` | Pérdida por salto | Tarda varios minutos |
| `nslookup` | Resolución DNS | No prueba el puerto de la aplicación |
| `Test-NetConnection` | Ruta y puerto TCP | Requiere PowerShell |
| `netstat` | Conexiones y PID | No muestra contenido |
| Wireshark | Tráfico completo | Requiere captura y privacidad |

Captura nativa:

```powershell
pktmon filter remove
pktmon filter add -i 192.168.10.10 -t TCP
pktmon start --capture --pkt-size 128 --file-name C:\Evidencia\captura.etl
# Reproducir el fallo
pktmon stop
pktmon etl2pcap C:\Evidencia\captura.etl -o C:\Evidencia\captura.pcap
```

El `.pcap` se abre en Wireshark. Una captura puede contener datos personales y credenciales; se almacena en una carpeta autorizada y se elimina al cerrar el caso.

## 10. Volcados y Windows Error Reporting

```powershell
Get-CimInstance Win32_OSRecoveryConfiguration | Select-Object DebugInfoType, DumpFile, MiniDumpDirectory
Get-ChildItem "C:\Windows\Minidump" -ErrorAction SilentlyContinue
Get-ChildItem "C:\ProgramData\Microsoft\Windows\WER\ReportArchive" -ErrorAction SilentlyContinue |
  Sort-Object LastWriteTime -Descending | Select-Object -First 10
```

Abrir el `.dmp` en WinDbg Preview y ejecutar:

```text
!analyze -v
```

Buscar:

- `BugCheck` y código.
- `MODULE_NAME` e `IMAGE_NAME`.
- `FAILURE_BUCKET_ID`.
- Pila de llamadas (`STACK_TEXT`).
- Controlador o módulo sospechoso.

Un volcado pequeño puede no tener toda la información. Para análisis profundo se configura un volcado completo o kernel, se reproducen al menos dos fallos y se correlacionan con cambios recientes.

## 11. Método de análisis de logs

```mermaid
flowchart TD
  A[Definir pregunta] --> B[Elegir fuente y ventana de tiempo]
  B --> C[Exportar evidencia]
  C --> D[Filtrar ruido]
  D --> E[Ordenar por tiempo]
  E --> F[Correlacionar equipos y componentes]
  F --> G[Formular explicación]
  G --> H[Validar con prueba]
  H --> I[Documentar]
```

Pasos:

1. **Pregunta:** “¿Por qué la aplicación se cerró a las 10:14?”.
2. **Fuente:** Application, WER, log de la aplicación, System.
3. **Ventana:** 10:10–10:20, no todo el día.
4. **Filtro:** ID 1000, 1001, 1026, nombre de la aplicación.
5. **Orden:** del más antiguo al más reciente.
6. **Correlación:** ¿hubo una actualización, un reinicio o un cambio de red a esa hora?
7. **Explicación:** módulo, código, causa probable.
8. **Validación:** reproducir, aplicar corrección y confirmar.

## 12. Caso práctico — aplicación que se cierra al guardar

**Síntoma:** la aplicación contable se cierra al guardar un archivo en `D:\Contabilidad`. Ocurre con un usuario y no con otro.

**Evidencia inicial:**

```powershell
Get-WinEvent -FilterHashtable @{LogName="Application"; Id=1000; StartTime=(Get-Date).AddHours(-2)} |
  Select-Object TimeCreated, Message
```

Evento 1000: módulo `contabilidad.exe`, código de excepción `0xc0000005`, módulo fallido `msvcrt.dll`.

**Hipótesis:** corrupción de la instalación, permisos de la carpeta, complemento incompatible o archivo de datos dañado.

**Comprobaciones:**

1. El usuario puede guardar en `D:\Temp` pero no en `D:\Contabilidad`.
2. `icacls` muestra que el usuario tiene Modificar, pero una denegación explícita en una subcarpeta bloquea la escritura.
3. La aplicación no registra el error de permiso y se cierra.

**Causa raíz:** denegación explícita heredada de una configuración anterior en la subcarpeta.

**Solución:** eliminar la denegación, restablecer la herencia correcta y validar con el usuario.

**Verificación:** guardar el mismo archivo, revisar que no haya nuevos eventos 1000 y confirmar que otro usuario del área sigue accediendo.

## 13. Manejo de evidencia

- Guardar el original y trabajar sobre una copia.
- Registrar fecha, hora, equipo, usuario y acción.
- Calcular hash SHA-256 de los archivos exportados.
- No editar el `.evtx` ni el `.dmp`.
- Documentar la cadena de custodia si el caso es disciplinario o legal.
- Proteger la evidencia con permisos restringidos.
- Eliminar capturas y volcados al cerrar el caso, salvo retención formal.

```powershell
Get-FileHash "C:\Evidencia\System.evtx" -Algorithm SHA256 |
  Out-File "C:\Evidencia\hash.txt"
```

## 14. Buenas prácticas

- Filtrar por tiempo antes que por texto.
- Revisar el evento completo y sus propiedades, no solo el mensaje.
- Comparar con un equipo sano.
- No asumir que el primer error es la causa.
- Exportar antes de limpiar un registro.
- No dejar Procmon, Wireshark o pktmon capturando sin control.
- Revisar la zona horaria y la sincronización NTP.
- Documentar la herramienta, la versión y los filtros usados.
- Respetar la privacidad de los datos capturados.

## 15. Preguntas de repaso

1. ¿Qué diferencia hay entre `.evtx` y un CSV exportado?
2. ¿Cómo se consulta un evento por ID y fecha con PowerShell?
3. ¿Qué muestra el Monitor de confiabilidad?
4. ¿Cuándo se usa Procmon y qué precauciones se toman?
5. ¿Qué diferencia hay entre `nslookup` y `Test-NetConnection`?
6. ¿Qué información aporta `!analyze -v`?
7. ¿Por qué se calcula el hash de una evidencia?
8. ¿Qué evento indica un apagado inesperado?
9. ¿Cómo se correlacionan eventos de dos equipos?
10. ¿Qué haría si el registro de eventos ya se sobrescribió?

## Referencias

- [Visor de eventos](https://learn.microsoft.com/es-es/shows/inside/event-viewer) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-WinEvent](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.diagnostics/get-winevent) — Microsoft Learn. Consultado: 2026-12-11.
- [wevtutil](https://learn.microsoft.com/es-es/windows-server/administration/windows-commands/wevtutil) — Microsoft Learn. Consultado: 2026-12-11.
- [Sysinternals](https://learn.microsoft.com/es-es/sysinternals/) — Microsoft Learn. Consultado: 2026-12-11.
- [Process Monitor](https://learn.microsoft.com/es-es/sysinternals/downloads/procmon) — Microsoft Learn. Consultado: 2026-12-11.
- [Windows Performance Toolkit](https://learn.microsoft.com/es-es/windows-hardware/test/wpt/) — Microsoft Learn. Consultado: 2026-12-11.
- [pktmon](https://learn.microsoft.com/es-es/windows-server/networking/technologies/pktmon/pktmon) — Microsoft Learn. Consultado: 2026-12-11.
- [Wireshark User's Guide](https://www.wireshark.org/docs/) — Documentación oficial. Consultado: 2026-12-11.
- [Análisis de volcados](https://learn.microsoft.com/es-es/windows-hardware/drivers/debugger/crash-dump-analysis) — Microsoft Learn. Consultado: 2026-12-11.
