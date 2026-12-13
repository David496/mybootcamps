# Lección 03 — Incidentes, ransomware y respuesta

## Introducción

Un incidente de seguridad no se gestiona con improvisación. Se gestiona con un proceso, roles, evidencia y decisiones documentadas. Esta lección enseña a reconocer señales de compromiso en Windows, preservar evidencia volátil, contener un equipo sin destruir información y ejecutar la respuesta inicial a un ransomware.

En Andes Soluciones S.A.C. el turno de soporte recibe la primera llamada: "mis archivos cambiaron de nombre" o "no puedo entrar, dice que mi cuenta está bloqueada". Los primeros 30 minutos definen si el incidente afecta un equipo o toda la red. El técnico no necesita ser forense para actuar bien; necesita seguir el runbook, contener y escalar.

## Objetivos de aprendizaje

- Diferenciar evento, alerta e incidente.
- Leer eventos de Windows relevantes para seguridad con `Get-WinEvent`.
- Verificar la política de auditoría con `auditpol`.
- Reconocer señales de ransomware, phishing y compromiso de cuenta.
- Preservar evidencia volátil sin alterar el sistema.
- Ejecutar contención, erradicación y recuperación inicial.
- Documentar un incidente con timeline, alcance e impacto.
- Explicar por qué no se paga un rescate y cómo se usan los respaldos.

## 1. Vocabulario y ciclo de vida

| Término | Definición | Ejemplo |
|---|---|---|
| Evento | Ocurrencia registrada | Inicio de sesión fallido |
| Alerta | Evento que cumple una regla | 20 fallos en 5 minutos |
| Incidente | Evento confirmado con impacto | Ransomware en un servidor |
| IOC | Indicador de compromiso | Hash, IP, dominio, nombre de archivo |
| TTP | Táctica, técnica y procedimiento | Phishing con macro y PowerShell |
| Alcance | Sistemas y datos afectados | Tres equipos y una cuenta |
| Contención | Detener la propagación | Aislar red del equipo |
| Erradicación | Eliminar la causa | Reinstalar y rotar credenciales |
| Recuperación | Volver a operar | Restaurar respaldo verificado |

NIST SP 800-61r3 organiza la respuesta en preparación; detección y análisis; contención, erradicación y recuperación; y actividades posteriores al incidente. Se alinea con las funciones del NIST CSF 2.0: Gobernar, Identificar, Proteger, Detectar, Responder y Recuperar.

```mermaid
flowchart LR
  P[Preparación] --> D[Detección y análisis]
  D --> C[Contención]
  C --> E[Erradicación]
  E --> R[Recuperación]
  R --> L[Lecciones aprendidas]
  L --> P
```

## 2. Detección: señales y eventos

### Señales en el usuario

- Archivos renombrados con extensión desconocida o íconos cambiados.
- Nota de rescate en el escritorio o en cada carpeta.
- Aplicaciones que no abren o documentos corruptos.
- Correo de extorsión con plazo y amenaza de publicar datos.
- Lentitud repentina, disco al 100 %, ventilador a máxima velocidad.
- Ventanas de PowerShell que aparecen y desaparecen.
- Cambios de contraseña o MFA que el usuario no solicitó.
- Reglas de correo, reenvíos o firmas que el usuario no creó.

### Señales en el sistema

| Señal | Evento o comando | Interpretación |
|---|---|---|
| Inicios fallidos masivos | 4625 | Fuerza bruta o contraseña mal escrita |
| Cuenta bloqueada | 4740 | Ataque o política de bloqueo |
| Inicio exitoso anómalo | 4624 tipo 3 o 10 | Acceso remoto o red |
| Proceso sospechoso | 4688, Sysmon 1 | Ejecución de binario o script |
| PowerShell ofuscado | 4104 | Script block logging |
| Servicio nuevo | 7045 | Persistencia |
| Tarea programada nueva | 4698 | Persistencia |
| Registro modificado | Sysmon 13 | Persistencia o configuración |
| Firewall desactivado | 5001, 5007 | Manipulación de defensas |
| Registro borrado | 1102, 104 | Anti-forense |

### Comandos de verificación

```powershell
# Estado de auditoría
auditpol /get /category:*

# Inicios de sesión fallidos de las últimas 24 horas
Get-WinEvent -FilterHashtable @{
  LogName='Security'; Id=4625; StartTime=(Get-Date).AddDays(-1)
} -MaxEvents 50 | Select-Object TimeCreated, Id, MachineName, Message

# Cuentas bloqueadas
Get-WinEvent -FilterHashtable @{
  LogName='Security'; Id=4740; StartTime=(Get-Date).AddDays(-2)
} -MaxEvents 20 | Select-Object TimeCreated, Id, Message

# Servicios instalados recientemente
Get-WinEvent -FilterHashtable @{
  LogName='System'; Id=7045; StartTime=(Get-Date).AddDays(-3)
} -MaxEvents 30 | Select-Object TimeCreated, Id, Message

# Alertas de Defender
Get-WinEvent -FilterHashtable @{
  LogName='Microsoft-Windows-Windows Defender/Operational'; Id=1116,1117,5001,5007
} -MaxEvents 50 | Select-Object TimeCreated, Id, Message
```

`auditpol /get /category:*` muestra qué categorías auditan éxito y fracaso. Si "Inicio de sesión" no audita fracaso, el 4625 no existe. Los nombres de categorías y subcategorías están localizados; en un Windows en español se ven como "Inicio de sesión/cierre de sesión". La configuración se aplica por GPO para que sea consistente.

### Auditoría recomendada

| Categoría | Éxito | Fracaso | Motivo |
|---|---|---|---|
| Inicio de sesión | Sí | Sí | Detectar accesos y fuerza bruta |
| Cierre de sesión | Sí | No | Correlación de sesiones |
| Bloqueo de cuenta | Sí | No | Detectar ataques |
| Creación de procesos | Sí | No | Visibilidad de ejecución |
| Cambios de cuenta | Sí | No | Cuentas y grupos no autorizados |
| Cambios de directiva | Sí | No | Manipulación de controles |
| Uso de privilegios | Sí | Sí | Escalada y abuso |
| Sistema | Sí | Sí | Servicios y controladores |

La auditoría sin centralización se pierde cuando el equipo se reinstala o el atacante borra logs. Se reenvían eventos a un SIEM o a un colector y se protege el acceso a los logs.

## 3. Preservación de evidencia

El orden de volatilidad indica qué se pierde primero: memoria y conexiones, procesos, sesiones, archivos temporales, disco, logs remotos. Ante una sospecha:

1. No apagar el equipo de inmediato; la memoria y las claves de cifrado pueden ser evidencia.
2. Aislar la red: desconectar cable, deshabilitar Wi-Fi o usar aislamiento del EDR.
3. No ejecutar herramientas que modifiquen el disco ni borrar archivos.
4. Registrar hora, técnico, acciones y testigos.
5. Capturar estado volátil con comandos de solo lectura.
6. Exportar logs a un medio controlado y calcular hash.
7. Mantener el equipo en custodia hasta que seguridad indique.

```powershell
$ev = "C:\Evidencias\INC-2026-0412"
New-Item -ItemType Directory -Path $ev -Force | Out-Null

Get-Process | Sort-Object StartTime -Descending |
  Select-Object -First 50 Id, ProcessName, StartTime, Path |
  Export-Csv "$ev\procesos.csv" -NoTypeInformation -Encoding UTF8

Get-NetTCPConnection -State Established |
  Select-Object LocalAddress, LocalPort, RemoteAddress, RemotePort, OwningProcess |
  Export-Csv "$ev\conexiones.csv" -NoTypeInformation -Encoding UTF8

Get-CimInstance Win32_Process |
  Select-Object ProcessId, ParentProcessId, Name, CommandLine |
  Export-Csv "$ev\wmi-procesos.csv" -NoTypeInformation -Encoding UTF8

Get-Service | Where-Object Status -eq 'Running' |
  Select-Object Name, DisplayName, StartType |
  Export-Csv "$ev\servicios.csv" -NoTypeInformation -Encoding UTF8

wevtutil epl Security "$ev\Security.evtx"
wevtutil epl System "$ev\System.evtx"
wevtutil epl Application "$ev\Application.evtx"

Get-ChildItem $ev -File | Get-FileHash -Algorithm SHA256 |
  Export-Csv "$ev\hashes.csv" -NoTypeInformation -Encoding UTF8
```

`wevtutil epl` exporta el log completo sin borrarlo. El hash demuestra que el archivo no cambió después de la recolección. La cadena de custodia registra quién recolectó, cuándo, dónde se guardó y quién accedió.

Advertencia: no se ejecuta `Clear-EventLog`, no se vacía la papelera, no se desinstalan programas y no se "limpia" el equipo antes de analizar. Esas acciones destruyen evidencia y pueden constituir una falta grave.

## 4. Contención

La contención busca detener la propagación con el menor daño operativo. Opciones, de menor a mayor impacto:

| Medida | Alcance | Cuándo |
|---|---|---|
| Aislar equipo en EDR | Un endpoint | Sospecha confirmada |
| Deshabilitar puerto de switch | Un endpoint | Ransomware o tráfico malicioso |
| Desconectar Wi-Fi | Un endpoint | Equipo fuera de oficina |
| Bloquear IP/dominio | Red | C2 o exfiltración identificada |
| Deshabilitar cuenta | Identidad | Credencial comprometida |
| Revocar sesiones y tokens | Identidad | Correo o M365 comprometido |
| Segmentar VLAN | Red | Propagación entre áreas |
| Detener servicio comprometido | Servidor | Solo con aprobación |

```powershell
# Aislamiento local de emergencia; requiere consola o EDR, no hacerlo por RDP
Disable-NetAdapter -Name "Wi-Fi" -Confirm:$false

# Ver cuentas y sesiones antes de deshabilitar
Get-LocalUser | Select-Object Name, Enabled, LastLogon
query user

# Deshabilitar una cuenta local comprometida
Disable-LocalUser -Name "usuario"
```

En un equipo remoto, deshabilitar el adaptador de red corta la sesión de soporte. Se prefiere el aislamiento desde la consola EDR, que mantiene un canal de gestión. Para una cuenta de dominio, se deshabilita en AD y se revocan sesiones; para Microsoft 365, se cierran sesiones y se restablece la contraseña.

La contención no es erradicación. Aislar un equipo infectado no elimina el malware ni las cuentas creadas. Se debe identificar el alcance antes de restaurar.

## 5. Ransomware: detección y respuesta

El ransomware puede cifrar en minutos. La respuesta inicial se ejecuta en paralelo, no en secuencia:

1. **Confirmar**: archivos renombrados, nota de rescate, procesos anómalos, alertas de Defender.
2. **Contener**: aislar los equipos afectados y segmentar la red; no apagar sin coordinar.
3. **Preservar**: capturar procesos, conexiones, logs y muestras; no borrar nada.
4. **Evaluar alcance**: unidades de red, servidores, respaldos, cuentas, copias en la nube.
5. **Erradicar**: reinstalar desde imagen confiable, rotar credenciales, cerrar accesos.
6. **Recuperar**: restaurar desde respaldo verificado, en orden de criticidad.
7. **Verificar**: antivirus, EDR, logs, integridad de datos y ausencia de persistencia.
8. **Notificar**: dirección, seguridad, legal, clientes y autoridades según corresponda.

### Qué no hacer

- No pagar el rescate sin evaluación de dirección, legal y seguridad.
- No confiar en el atacante ni en herramientas enviadas por él.
- No restaurar sobre el mismo equipo comprometido sin erradicar.
- No reconectar el equipo a la red antes de validar.
- No borrar la nota de rescate ni los archivos cifrados: son evidencia.
- No usar respaldos conectados permanentemente si el atacante pudo cifrarlos.
- No prometer plazos ni dar detalles a la prensa sin autorización.

### Respaldos

La estrategia 3-2-1 indica tres copias, dos medios distintos y una fuera de sitio. Para ransomware se agrega una copia inmutable o desconectada y pruebas de restauración. RTO es el tiempo objetivo de recuperación; RPO es la cantidad máxima de datos que se acepta perder.

| Control | Pregunta de verificación |
|---|---|
| Copia inmutable | ¿El atacante puede borrarla con credenciales de dominio? |
| Copia offline | ¿Está desconectada de la red? |
| Prueba de restauración | ¿Se restauró y validó en los últimos 90 días? |
| Credenciales separadas | ¿El respaldo usa una cuenta distinta a la de producción? |
| Retención | ¿Cubre el periodo necesario para detectar el incidente? |
| Integridad | ¿Se verifica hash o consistencia después de restaurar? |

## 6. Caso de uso empresarial

**Situación**: a las 08:15, tres usuarios de facturación reportan que sus archivos tienen extensión `.locked` y una nota `LEEME.txt`. El servidor de archivos `SRV-DC01` responde lento.

**Timeline inicial**:

| Hora | Acción | Responsable |
|---|---|---|
| 08:17 | Se recibe la llamada y se abre INC-2026-0412 | Soporte L1 |
| 08:19 | Se aísla el primer equipo por EDR | Soporte L1 |
| 08:22 | Se confirma nota de rescate y se escala a seguridad | Soporte L2 |
| 08:25 | Se desconectan los otros dos equipos de la red | Soporte L1 |
| 08:30 | Se revisan sesiones y cuentas administrativas | Seguridad |
| 08:40 | Se verifica el estado de los respaldos | Infraestructura |
| 09:00 | Se comunica a dirección con estado y próximos pasos | Seguridad |

**Diagnóstico**: el punto de entrada fue un correo de phishing con un archivo comprimido; una cuenta administrativa compartida permitió el movimiento lateral. Los respaldos de archivos estaban en línea con la misma cuenta de dominio.

**Acciones**: aislamiento, preservación de evidencia, revocación de credenciales, reconstrucción de equipos, restauración desde copia inmutable, rotación de la cuenta administrativa, bloqueo del remitente y comunicación a clientes afectados según evaluación legal.

**Verificación**: los equipos restaurados no muestran procesos ni servicios desconocidos; Defender y EDR están activos; las credenciales antiguas fallan; los datos restaurados coinciden con el último respaldo íntegro; el timeline está completo.

## 7. Diagnóstico de problemas

| Síntoma | Hipótesis | Comprobación | Acción |
|---|---|---|---|
| Archivos renombrados | Ransomware | Nota, procesos, EDR | Aislar y escalar |
| Cuenta bloqueada | Fuerza bruta | 4625, 4740 | Desbloquear, MFA, bloquear origen |
| PowerShell extraño | Ejecución maliciosa | 4104, 4688, padre | Aislar y analizar |
| Servicio nuevo | Persistencia | 7045, ruta y firma | Detener, preservar, investigar |
| Firewall apagado | Manipulación | 5001, GPO | Reactivar y revisar |
| Log borrado | Anti-forense | 1102, 104 | Escalar, preservar copias |
| Correo con regla nueva | BEC | Reglas de buzón, audit log | Eliminar regla, revocar sesiones |
| USB desconocido | Baiting | Eventos de dispositivo | Bloquear y analizar |

## 8. Buenas prácticas

- Runbook impreso y accesible sin depender de la red.
- Roles definidos: coordinador, contención, evidencia, comunicación.
- Canal de comunicación alternativo (teléfono) si el correo está comprometido.
- Aislamiento de red probado y documentado.
- Respaldos inmutables y restauración probada.
- Registro centralizado de eventos y retención suficiente.
- Credenciales administrativas separadas y rotadas tras un incidente.
- Contactos de dirección, legal, proveedor de nube y autoridades actualizados.
- Simulacros anuales con lecciones aprendidas.
- Prohibición de pagar sin decisión formal y asesoría.

## 9. Errores que debe evitar un profesional

- Apagar el equipo sin preservar memoria ni coordinar.
- Borrar archivos cifrados o la nota de rescate.
- Restaurar un respaldo en línea que también fue cifrado.
- Reutilizar contraseñas después de un compromiso.
- Reinstalar sin identificar el punto de entrada.
- Comunicar detalles a toda la empresa sin control.
- Prometer que "no pasó nada" antes de confirmar el alcance.
- Ignorar obligaciones de notificación de datos personales.
- Cerrar el ticket sin lecciones aprendidas ni acciones.

## 10. Ejemplo práctico guiado

**Objetivo**: ejecutar un triage de solo lectura en un equipo sospechoso y generar evidencia ordenada.

```powershell
# 1. Crear carpeta de evidencia con fecha y ticket
$ticket = "INC-2026-0412"
$ev = "C:\Evidencias\$ticket"
New-Item -ItemType Directory -Path $ev -Force | Out-Null

# 2. Contexto del equipo
Get-ComputerInfo | Select-Object CsName, WindowsProductName, OsVersion, OsBuildNumber |
  Format-List | Out-File "$ev\contexto.txt"
Get-Date -Format o | Out-File "$ev\fecha.txt"

# 3. Procesos y conexiones
Get-Process | Sort-Object StartTime -Descending |
  Select-Object -First 50 Id, ProcessName, StartTime, Path |
  Export-Csv "$ev\procesos.csv" -NoTypeInformation -Encoding UTF8
Get-NetTCPConnection -State Established |
  Select-Object LocalAddress, LocalPort, RemoteAddress, RemotePort, OwningProcess |
  Export-Csv "$ev\conexiones.csv" -NoTypeInformation -Encoding UTF8

# 4. Persistencia
Get-ScheduledTask | Where-Object { $_.TaskPath -notlike '\Microsoft\*' } |
  Select-Object TaskPath, TaskName, State |
  Export-Csv "$ev\tareas.csv" -NoTypeInformation -Encoding UTF8
Get-Service | Where-Object Status -eq 'Running' |
  Select-Object Name, DisplayName, StartType |
  Export-Csv "$ev\servicios.csv" -NoTypeInformation -Encoding UTF8

# 5. Eventos clave
$desde = (Get-Date).AddDays(-2)
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4625,4740; StartTime=$desde} -MaxEvents 200 |
  Export-Csv "$ev\cuentas.csv" -NoTypeInformation -Encoding UTF8
Get-WinEvent -FilterHashtable @{LogName='System'; Id=7045; StartTime=$desde} -MaxEvents 50 |
  Export-Csv "$ev\servicios-nuevos.csv" -NoTypeInformation -Encoding UTF8

# 6. Hash de la evidencia
Get-ChildItem $ev -File | Get-FileHash -Algorithm SHA256 |
  Export-Csv "$ev\hashes.csv" -NoTypeInformation -Encoding UTF8
```

**Resultado esperado**: una carpeta con contexto, procesos, conexiones, tareas, servicios, eventos y hashes. No se modifica el sistema. El técnico entrega la carpeta a seguridad con hora y nombre.

**Verificación**: `Get-ChildItem $ev` muestra los archivos; `hashes.csv` permite comprobar integridad; el timeline coincide con la llamada del usuario.

## 11. Preguntas de repaso

1. ¿Qué diferencia hay entre evento, alerta e incidente?
2. ¿Qué eventos indican fuerza bruta y bloqueo de cuenta?
3. ¿Por qué no se debe apagar un equipo sospechoso de inmediato?
4. ¿Qué es la contención y en qué se diferencia de la erradicación?
5. ¿Por qué no se restauran respaldos en línea sin evaluar su integridad?
6. ¿Qué es la estrategia 3-2-1 y qué añade para ransomware?
7. ¿Qué información debe contener un timeline de incidente?
8. ¿Cuándo se notifica a autoridades o a titulares de datos?
9. ¿Por qué se calcula el hash de la evidencia?
10. ¿Qué acciones se ejecutan después de recuperar el servicio?

## Referencias

- [NIST SP 800-61r3: Incident Response Recommendations](https://csrc.nist.gov/pubs/sp/800/61/r3/final) — Documentación oficial. Consultado: 2026-12-11.
- [NIST Cybersecurity Framework 2.0](https://www.nist.gov/cyberframework) — Documentación oficial. Consultado: 2026-12-11.
- [CISA StopRansomware](https://www.cisa.gov/stopransomware) — Documentación oficial. Consultado: 2026-12-11.
- [CISA: Cyber Incident Response](https://www.cisa.gov/resources-tools/resources/incident-response-plan-irp-basics) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft: Windows security auditing](https://learn.microsoft.com/en-us/windows/security/threat-protection/auditing/advanced-security-audit-policy-settings) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft: Get-WinEvent](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.diagnostics/get-winevent) — Documentación oficial. Consultado: 2026-12-11.
- [No More Ransom Project](https://www.nomoreransom.org/) — Iniciativa oficial de Europol y socios. Consultado: 2026-12-11.
- [MITRE ATT&CK](https://attack.mitre.org/) — Base de conocimiento oficial. Consultado: 2026-12-11.
