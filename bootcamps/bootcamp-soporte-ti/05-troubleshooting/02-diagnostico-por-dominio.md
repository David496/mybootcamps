# Lección 02 — Diagnóstico por dominio

## Introducción

Un mismo síntoma puede tener causas en capas distintas. “No funciona” puede significar que el cable está desconectado, que DHCP no responde, que DNS devuelve una dirección incorrecta, que el usuario está bloqueado o que el servidor de archivos está caído. El diagnóstico por dominio organiza la investigación en áreas con herramientas y preguntas propias, y evita saltar a la solución antes de saber dónde está el fallo.

Esta lección cubre hardware, software, red, rendimiento, arranque, aplicaciones, impresoras, conectividad, cuentas y autenticación, permisos, correo y fallas intermitentes. Para cada dominio se presentan síntomas, comprobaciones, causas frecuentes y criterios de escalamiento. Al final se resuelven casos empresariales paso a paso.

## Objetivos de aprendizaje

Al finalizar la lección, el estudiante podrá:

1. Clasificar un incidente en el dominio correcto antes de actuar.
2. Diagnosticar fallas de hardware sin reemplazar componentes al azar.
3. Aislar problemas de software y aplicaciones con eventos y pruebas controladas.
4. Diagnosticar conectividad desde la capa física hasta DNS y puerto.
5. Identificar la causa de lentitud con métricas de CPU, RAM, disco y red.
6. Diferenciar un problema de arranque de uno de inicio de sesión.
7. Resolver impresoras sin conexión, colas atascadas y controladores incompatibles.
8. Diagnosticar cuentas bloqueadas, contraseñas expiradas y fallos de confianza.
9. Distinguir permisos NTFS de permisos SMB y de pertenencia a grupos.
10. Investigar fallas intermitentes con línea de tiempo y correlación.
11. Resolver casos de correo con evidencia de cliente, red y servicio.
12. Escalar al dominio o nivel correcto con información útil.

## 1. Mapa de diagnóstico diferencial

```mermaid
flowchart TD
  A[Usuario reporta un fallo] --> B{¿Afecta a un solo equipo?}
  B -->|Sí| C{¿Ocurre antes del inicio de sesión?}
  C -->|Sí| D[Hardware / arranque / firmware]
  C -->|No| E{¿Falla una aplicación o todo el sistema?}
  E -->|Una aplicación| F[Software / aplicación / permisos]
  E -->|Todo| G[Red / rendimiento / cuentas / políticas]
  B -->|No| H{¿Afecta a un área o a toda la sede?}
  H -->|Área| I[Switch / VLAN / servidor / GPO]
  H -->|Toda la sede| J[Servicio central / DNS / DHCP / enlace]
```

## 2. Hardware

| Síntoma | Comprobación inicial | Causas frecuentes |
|---|---|---|
| No enciende | LED de fuente, botón, cable, batería | Fuente, botón, placa, cargador |
| Enciende pero no da video | Monitor, cable, RAM, GPU | RAM mal asentada, GPU, firmware |
| Se apaga solo | Temperatura, eventos 41/6008, PSU | Sobrecalentamiento, fuente, batería |
| Ruido o lentitud extrema | SMART, ruido del disco, temperatura | Disco degradado, ventilador, polvo |
| Pantalla azul aleatoria | Volcados, memoria, WHEA | RAM, controlador, temperatura |
| Teclado o touchpad falla | BIOS, otro SO, dispositivo externo | Hardware, driver, configuración |

Comandos:

```powershell
Get-CimInstance Win32_ComputerSystem | Select-Object Manufacturer, Model, TotalPhysicalMemory
Get-CimInstance Win32_Processor | Select-Object Name, NumberOfCores, MaxClockSpeed, Status
Get-CimInstance Win32_PhysicalMemory | Select-Object BankLabel, Capacity, Speed, Manufacturer
Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus, OperationalStatus, Size
Get-CimInstance Win32_DiskDrive | Select-Object Model, Status, Size, MediaType
Get-CimInstance Win32_Battery | Select-Object Name, EstimatedChargeRemaining, BatteryStatus
```

Pruebas:

- Memoria: Windows Memory Diagnostic (`mdsched.exe`) o MemTest86 según el taller.
- Disco: SMART del fabricante, `chkdsk /scan` solo después de respaldar.
- Temperatura: herramienta del fabricante; no confiar en un valor aislado.
- Fuente: probador de PSU o sustitución controlada.
- POST: consultar el código de beeps del fabricante, no adivinar.

Regla: si hay evidencia de fallo físico (WHEA, sectores reasignados, olor, ruido, hinchazón), se respalda y se reemplaza. Ninguna reinstalación arregla un disco moribundo.

## 3. Software y aplicaciones

| Síntoma | Comprobación | Causa probable |
|---|---|---|
| La aplicación no abre | Evento 1000/1001, versión, permisos | Falta dependencia, perfil, corrupción |
| Se cierra al abrir un archivo | Archivo específico, complementos | Documento corrupto, plugin incompatible |
| Error después de actualizar | Historial, versión anterior | Regresión de la aplicación |
| Solo falla con un usuario | Perfil, permisos, configuración | Perfil dañado, política de usuario |
| Solo falla en un equipo | Comparar con equipo sano | Driver, runtime, red, GPO |

Procedimiento:

1. Registrar mensaje exacto y hora.
2. Revisar Application y el log propio de la aplicación.
3. Confirmar versión y actualizaciones.
4. Probar con otro usuario y otro equipo.
5. Iniciar la aplicación sin complementos si es posible.
6. Revisar dependencias: .NET, Visual C++, Java, cliente de base de datos.
7. Reparar la instalación antes de desinstalar.
8. Si se reinstala, respaldar configuración y datos locales.
9. Verificar con el caso original.

```powershell
Get-WinEvent -FilterHashtable @{LogName="Application"; Id=1000,1001,1026; StartTime=(Get-Date).AddDays(-2)} |
  Select-Object TimeCreated, Id, ProviderName, Message
Get-CimInstance Win32_Product | Where-Object Name -like "*Aplicacion*"
```

`Win32_Product` es lento y puede desencadenar una reparación de MSI; para inventario se prefiere el registro `Uninstall` o la herramienta de inventario corporativa.

## 4. Red y conectividad

Orden de diagnóstico:

1. **Física:** cable, LED del puerto, Wi-Fi, switch.
2. **Enlace:** `ipconfig /all`, estado del adaptador, velocidad.
3. **IP:** DHCP o estática, duplicados, APIPA.
4. **Puerta de enlace:** `ping 192.168.10.1`.
5. **DNS:** `nslookup SRV-DC01.andes.local`.
6. **Puerto:** `Test-NetConnection -Port`.
7. **Aplicación:** autenticación, permisos, configuración del cliente.
8. **Servicio:** estado del servidor y de la ruta.

```powershell
Get-NetAdapter | Select-Object Name, Status, LinkSpeed, MacAddress
Get-NetIPConfiguration
ipconfig /all
ping 192.168.10.1
ping 192.168.10.10
nslookup SRV-DC01.andes.local
Resolve-DnsName SRV-DC01.andes.local
Test-NetConnection -ComputerName SRV-DC01 -Port 445
Test-NetConnection -ComputerName SRV-DC01 -Port 3389
tracert 192.168.10.10
pathping 192.168.10.10
arp -a
route print
```

Interpretación rápida:

| Resultado | Interpretación |
|---|---|
| `ping` a gateway falla | Enlace local, VLAN, switch o IP |
| Gateway responde, DNS falla | DNS, firewall o servidor DNS |
| DNS resuelve por IP pero no por nombre | Problema de resolución |
| `Test-NetConnection` al puerto falla | Servicio detenido, firewall o ruta |
| Funciona por IP y no por nombre | DNS o sufijo de dominio |
| Funciona en Ethernet y no en Wi-Fi | Roaming, cobertura, driver, VLAN inalámbrica |

No se debe ejecutar `netsh int ip reset` como primera medida: borra configuraciones y puede dejar el equipo sin red. Se reserva para casos de pila TCP/IP corrupta, con respaldo de configuración.

## 5. Rendimiento

| Recurso | Señal | Herramienta | Causa frecuente |
|---|---|---|---|
| CPU | Uso sostenido > 90% | Task Manager, Perfmon | Proceso, malware, cifrado |
| RAM | Uso > 90%, paginación | Resource Monitor | Fugas, pocos GB, muchas apps |
| Disco | 100% activo, latencia alta | Resource Monitor, SMART | Disco lento, indexación, antivirus |
| Red | Throughput bajo, retransmisiones | Task Manager, Wireshark | Enlace, Wi-Fi, servidor |
| GPU | Uso alto, interfaz lenta | Task Manager | Driver, aceleración, aplicación |
| Arranque | Más de 3 minutos | Task Manager → Inicio | Programas de inicio, servicios |

```powershell
Get-Counter "\Processor(_Total)\% Processor Time" -SampleInterval 2 -MaxSamples 10
Get-Counter "\Memory\Available MBytes" -SampleInterval 2 -MaxSamples 5
Get-Counter "\PhysicalDisk(_Total)\Avg. Disk sec/Transfer" -SampleInterval 2 -MaxSamples 5
Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 10 Name, Id, WorkingSet64
```

Buenas prácticas:

- Medir durante el síntoma, no después de un reinicio.
- Comparar con una línea base del mismo modelo.
- Revisar el Programador de tareas y el inicio.
- Descartar malware antes de optimizar.
- No deshabilitar servicios de seguridad para “ganar velocidad”.
- Revisar la salud del disco antes de culpar al software.

## 6. Arranque

| Síntoma | Ruta de diagnóstico |
|---|---|
| No enciende | Hardware, fuente, botón |
| Enciende, no hay video | RAM, GPU, monitor, firmware |
| No encuentra el disco | Firmware, cable, disco, modo SATA/RAID |
| “Bootmgr is missing” | BCD, partición EFI, orden de arranque |
| Pantalla azul al iniciar | Última actualización, controlador, volcado |
| Inicia pero tarda | Servicios, inicio, disco, GPO |
| Inicia sesión y queda en negro | Explorer, perfil, política, shell |

Herramientas: WinRE, modo seguro, `bcdedit`, `bcdboot`, `reagentc`, SFC, DISM, chkdsk, Restaurar sistema. El detalle está en el módulo 03, lección 04.

## 7. Impresoras

| Síntoma | Comprobación | Acción |
|---|---|---|
| Sin conexión | `ping` a la IP, estado del equipo | Encender, corregir IP, revisar cola |
| No aparece en la red | `Test-NetConnection -Port 445/9100` | Revisar puerto, firewall, DNS |
| Cola atascada | `Get-PrintJob`, servicio Spooler | Reiniciar spooler, limpiar cola |
| Error de controlador | Visor de eventos, versión | Instalar driver oficial |
| Solo imprime un usuario | Permisos de impresora | Agregar grupo autorizado |
| Impresión borrosa o incompleta | Tóner, alineación, driver | Mantenimiento, driver correcto |

```powershell
Get-Printer | Select-Object Name, DriverName, PortName, PrinterStatus, Shared
Get-PrintJob -PrinterName "HP-Contabilidad"
Restart-Service -Name Spooler -Force
Test-NetConnection -ComputerName 192.168.10.50 -Port 9100
```

## 8. Cuentas y autenticación

| Síntoma | Comprobación | Causa probable |
|---|---|---|
| “Contraseña incorrecta” | ¿Mayúsculas?, ¿teclado?, ¿caps lock? | Error de usuario o contraseña cambiada |
| “Cuenta bloqueada” | Evento 4740 en DC, 4625 en origen | Intentos repetidos, credenciales antiguas |
| “Cuenta deshabilitada” | `Get-ADUser`, consola de AD | Baja, política, acción administrativa |
| “La relación de confianza falló” | Hora, DNS, canal seguro | Desfase horario, equipo fuera del dominio |
| Inicia sesión sin perfil | Perfil temporal, eventos | Perfil dañado, disco, permisos |
| No accede a un recurso | Grupos, permisos, credenciales | Autorización, no autenticación |

```powershell
whoami /user
whoami /groups
klist
nltest /sc_verify:andes.local
w32tm /query /status
Get-WinEvent -FilterHashtable @{LogName="Security"; Id=4625,4740} -MaxEvents 20
```

En un controlador de dominio, el evento 4740 indica qué equipo originó el bloqueo. En el equipo origen, los eventos 4625 muestran la cuenta y el tipo de inicio de sesión. La causa típica es una contraseña antigua guardada en el correo del teléfono, una unidad de red mapeada, una tarea programada o un servicio.

## 9. Permisos y acceso a recursos

Diferenciar:

1. **Autenticación:** ¿la identidad es válida?
2. **Autorización:** ¿la identidad tiene permiso?
3. **Acceso efectivo:** combinación de grupos, SMB y NTFS.

| Síntoma | Comprobación |
|---|---|
| Acceso denegado solo a una carpeta | `icacls`, grupos, herencia |
| Acceso denegado a todo el servidor | Cuenta, confianza, firewall, SMB |
| Puede leer pero no escribir | Permiso Modificar o NTFS de escritura |
| Puede acceder por ruta local pero no UNC | Permiso de recurso compartido |
| Acceso intermitente | Credenciales en caché, sesiones SMB |

```cmd
whoami /groups
net use
icacls "\\SRV-DC01\Contabilidad"
net view \\SRV-DC01
```

## 10. Correo

| Síntoma | Comprobación | Causa probable |
|---|---|---|
| No recibe correos | Enviar prueba, bandeja de correo no deseado, cuota | Regla, cuota, filtro, servicio |
| No envía | Estado de conexión, bandeja de salida | Autenticación, SMTP, tamaño |
| Outlook pide contraseña | Credenciales, MFA, cuenta bloqueada | Token, contraseña, política |
| Solo falla fuera de la oficina | VPN, DNS, autodiscover | Red, proxy, configuración |
| Correo duplicado | Reglas, cliente, servidor | Regla duplicada, sincronización |
| Error de certificado | Fecha, cadena, proxy | Reloj, certificado, inspección TLS |

```powershell
Resolve-DnsName autodiscover.andes.local
Test-NetConnection -ComputerName outlook.office365.com -Port 443
Get-Date
```

En Microsoft 365, verificar el estado del servicio y la conectividad antes de recrear el perfil de Outlook. Un perfil nuevo no arregla una cuenta bloqueada ni un DNS incorrecto.

## 11. Fallas intermitentes

Las fallas intermitentes son las más costosas porque no se reproducen a voluntad. Se necesita instrumentación y tiempo.

Estrategia:

1. Registrar hora exacta, usuario, equipo, aplicación y acción.
2. Medir durante un período representativo (horas o días).
3. Correlacionar con tareas programadas, respaldos, actualizaciones y picos.
4. Revisar duplicados de IP, roaming Wi-Fi, ahorro de energía del adaptador.
5. Usar `ping -t`, `Test-Connection -Count`, `pktmon` o Wireshark.
6. Revisar eventos de red y energía.
7. Comparar con un equipo sano en la misma ubicación.
8. Documentar la línea de tiempo.

```powershell
Test-Connection -ComputerName SRV-DC01 -Count 100 -Delay 1 |
  Select-Object Timestamp, Address, ResponseTime, StatusCode
Get-NetAdapter | Select-Object Name, Status, LinkSpeed
Get-NetAdapterPowerManagement | Select-Object Name, AllowComputerToTurnOffDevice
```

Si el adaptador se apaga para ahorrar energía, se puede deshabilitar esa opción en Administrador de dispositivos → Adaptador de red → Administración de energía. Es un cambio de bajo riesgo, pero debe probarse y documentarse.

## 12. Caso A — Outlook no recibe correos

**Síntomas:** `jperez` recibe correos en el teléfono, pero Outlook en `WS-CONT-03` no recibe desde las 10:00. El envío funciona.

**Diagnóstico:**

1. Confirmar que el correo llega al buzón (teléfono y webmail).
2. Revisar la bandeja de entrada y las reglas del cliente.
3. Revisar la cuota del buzón.
4. Revisar la conectividad y el estado de la cuenta.
5. Revisar el archivo OST y el modo caché.
6. Revisar eventos de Outlook y Application.
7. Probar un perfil nuevo solo después de descartar cuenta y red.

**Hallazgo:** una regla del cliente mueve los mensajes a una carpeta local que no se sincroniza; además, el OST alcanzó el límite configurado.

**Solución:** deshabilitar la regla, archivar la carpeta local, reconstruir el OST si está dañado y verificar la recepción.

**Verificación:** enviar un correo desde otra cuenta, confirmar recepción en Outlook y en el webmail, revisar que no haya reglas activas y que la cuota esté por debajo del umbral.

## 13. Caso B — Impresora de red sin conexión

**Síntomas:** el área de Ventas no imprime en la HP `192.168.10.50`; la cola muestra “Sin conexión”.

**Diagnóstico:**

1. `ping 192.168.10.50`.
2. Revisar el panel de la impresora: IP, estado, errores.
3. `Test-NetConnection -Port 9100`.
4. Revisar la cola y el servicio Spooler.
5. Revisar si la IP cambió por DHCP.
6. Revisar el puerto configurado en Windows.

**Hallazgo:** la impresora recibió una IP nueva por DHCP y el puerto TCP/IP seguía apuntando a la anterior.

**Solución:** crear una reserva DHCP para la MAC de la impresora, actualizar el puerto o el registro DNS, reiniciar la cola y probar.

**Verificación:** `ping` responde, `Test-NetConnection` al puerto 9100 funciona, la página de prueba sale y la cola queda vacía.

## 14. Caso C — Cuenta bloqueada repetidamente

**Síntomas:** `jperez` se bloquea cada 30 minutos aunque cambie la contraseña en el equipo.

**Diagnóstico:**

1. Revisar el evento 4740 en el DC para identificar el equipo origen.
2. Revisar 4625 en ese equipo.
3. Revisar el teléfono, la aplicación de correo y las credenciales guardadas.
4. Revisar unidades de red, tareas programadas y servicios con la cuenta.
5. Revisar si hay una sesión RDP antigua.

**Hallazgo:** el teléfono conserva la contraseña anterior y reintenta cada 30 minutos; el bloqueo se origina en el equipo del usuario.

**Solución:** actualizar la contraseña en el teléfono, eliminar credenciales antiguas, desbloquear la cuenta y verificar.

**Verificación:** no aparecen nuevos 4740 durante al menos una hora, el usuario accede y el correo del teléfono sincroniza.

## 15. Matriz de escalamiento por dominio

| Dominio | Resuelve L1 | Escala a L2/L3 cuando |
|---|---|---|
| Hardware | Teclado, monitor, cable, batería | Fallo de placa, disco, RAM, soldadura |
| Software | Reinstalar, reparar, perfil | Error de código, base de datos, integración |
| Red | IP, DNS, cable, Wi-Fi | Switch, VLAN, firewall, enrutamiento |
| Rendimiento | Inicio, procesos, disco | Capacidad, virtualización, almacenamiento |
| Arranque | WinRE, modo seguro, SFC | BCD corrupto, disco, firmware |
| Impresoras | Cola, puerto, driver | Servidor de impresión, red, hardware |
| Cuentas | Contraseña, bloqueo, grupos | Bosque, confianza, replicación |
| Permisos | NTFS, SMB, grupos | Diseño de ACL, auditoría, seguridad |
| Correo | Perfil, reglas, cuota | Servicio, transporte, seguridad |
| Intermitente | Captura y correlación | Análisis de red, aplicación, capacidad |

## 16. Preguntas de repaso

1. ¿Cómo se distingue un fallo de hardware de uno de software?
2. ¿Qué significa una IP 169.254.x.x?
3. ¿Qué se comprueba antes de reinstalar una aplicación?
4. ¿Qué métrica indica un cuello de botella de disco?
5. ¿Cuándo se usa el modo seguro?
6. ¿Qué diferencia hay entre autenticación y autorización?
7. ¿Dónde se identifica el origen de un bloqueo de cuenta?
8. ¿Qué se revisa antes de recrear un perfil de Outlook?
9. ¿Cómo se investiga una falla intermitente?
10. ¿Qué evidencia se lleva al escalar un caso de red?

## Referencias

- [Microsoft Troubleshooting](https://learn.microsoft.com/es-es/troubleshoot/) — Microsoft Learn. Consultado: 2026-12-11.
- [Diagnóstico de red en Windows](https://learn.microsoft.com/es-es/windows-server/networking/technologies/netsh/netsh) — Microsoft Learn. Consultado: 2026-12-11.
- [Solución de problemas de impresión](https://learn.microsoft.com/en-us/troubleshoot/windows-server/printing/troubleshoot-printing-and-best-practices) — Microsoft Learn. Consultado: 2026-12-11.
- [Solución de problemas de Outlook](https://learn.microsoft.com/es-es/microsoft-365/troubleshoot/) — Microsoft Learn. Consultado: 2026-12-11.
- [Sysinternals](https://learn.microsoft.com/es-es/sysinternals/) — Microsoft Learn. Consultado: 2026-12-11.
- [Windows Performance Toolkit](https://learn.microsoft.com/es-es/windows-hardware/test/wpt/) — Microsoft Learn. Consultado: 2026-12-11.
- [Wireshark User's Guide](https://www.wireshark.org/docs/) — Documentación oficial. Consultado: 2026-12-11.
