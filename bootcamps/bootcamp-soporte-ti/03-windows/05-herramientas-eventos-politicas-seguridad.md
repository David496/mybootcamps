# Lección 05 — Herramientas, eventos, políticas y seguridad

## Introducción

Un técnico de soporte no trabaja “a ciegas”: observa, mide y correlaciona. Windows ofrece un conjunto de herramientas nativas que permiten reconstruir qué ocurrió en un equipo: el Visor de eventos, los servicios, el registro, el Administrador de tareas, las políticas locales y los registros de Defender y Firewall. Esta lección enseña a leer esas fuentes, a aplicar políticas con criterio y a mantener una línea base de seguridad sin romper la operación del usuario.

La seguridad no es un módulo separado del soporte diario. Cada cambio de permisos, cada regla de firewall y cada exclusión de antivirus debe estar justificado, autorizado y documentado. El principio de mínimo privilegio aplica tanto a las cuentas de usuario como a las herramientas que usa el técnico.

## Objetivos de aprendizaje

Al finalizar la lección, el estudiante podrá:

1. Navegar el Visor de eventos y filtrar por registro, nivel, origen e identificador.
2. Consultar eventos con `Get-WinEvent` y `wevtutil`.
3. Interpretar identificadores habituales de los registros System, Application y Security.
4. Administrar servicios, dependencias y tipos de inicio.
5. Consultar y respaldar el registro de Windows con `reg.exe`.
6. Usar el Administrador de tareas para diagnosticar procesos y rendimiento.
7. Configurar políticas locales de contraseña, bloqueo y auditoría.
8. Explicar el orden de aplicación de GPO y validar con `gpupdate` y `gpresult`.
9. Verificar el estado de Defender y del Firewall de Windows.
10. Investigar un intento de acceso fallido y documentar la evidencia.

## 1. Visor de eventos

El Visor de eventos (`eventvwr.msc`) centraliza los registros de Windows y de las aplicaciones. Cada evento tiene un proveedor, un identificador, un nivel, una fecha y datos específicos.

Registros principales:

| Registro | Contenido | Uso típico |
|---|---|---|
| System | Kernel, servicios, controladores, energía | Arranque, fallos de servicio, apagones |
| Application | Aplicaciones y Windows Error Reporting | Cierres inesperados, errores de software |
| Security | Inicios de sesión, auditoría, cambios de cuenta | Investigación de accesos |
| Setup | Instalación y actualizaciones | Fallos de actualización |
| ForwardedEvents | Eventos recolectados de otros equipos | Monitoreo centralizado |

Niveles: crítico, error, advertencia, información y detalle. Un error aislado no es una causa; se debe revisar la frecuencia, la hora y la correlación con otros eventos.

Identificadores frecuentes:

| ID | Registro | Significado |
|---|---|---|
| 41 | System | Kernel-Power: apagado o reinicio inesperado |
| 6008 | System | Apagado inesperado del sistema |
| 6005 / 6006 | System | Inicio / detención del registro de eventos |
| 1074 | System | Proceso que inició un apagado o reinicio |
| 7000 / 7009 / 7011 | System | Servicio que no inicia o agota el tiempo |
| 7031 / 7034 | System | Servicio que termina inesperadamente |
| 7036 | System | Cambio de estado de un servicio |
| 1000 | Application | Error de aplicación |
| 1001 | Application | Informe de Windows Error Reporting |
| 4624 | Security | Inicio de sesión correcto |
| 4625 | Security | Inicio de sesión fallido |
| 4634 | Security | Cierre de sesión |
| 4648 | Security | Inicio de sesión con credenciales explícitas |
| 4672 | Security | Privilegios especiales asignados |
| 4720 / 4726 | Security | Cuenta creada / eliminada |
| 4732 | Security | Miembro agregado a grupo local |
| 4740 | Security | Cuenta bloqueada |
| 4767 | Security | Cuenta desbloqueada |

Filtrar en la interfaz: clic derecho en el registro → Filtrar registro actual → nivel, origen, identificador y rango de fechas. Guardar el filtro como vista personalizada para reutilizarlo.

## 2. Consultas de eventos con línea de comandos

```powershell
Get-WinEvent -LogName System -MaxEvents 50
Get-WinEvent -FilterHashtable @{LogName="System"; Id=41,6008; StartTime=(Get-Date).AddDays(-7)}
Get-WinEvent -FilterHashtable @{LogName="Application"; Level=1,2; StartTime=(Get-Date).AddDays(-2)}
Get-WinEvent -LogName Security -MaxEvents 20
```

Requiere elevación para Security. Para exportar:

```powershell
Get-WinEvent -FilterHashtable @{LogName="System"; StartTime=(Get-Date).AddDays(-1)} |
  Export-Csv "C:\Temp\system-eventos.csv" -NoTypeInformation -Encoding UTF8
```

Con `wevtutil`:

```cmd
wevtutil el
wevtutil qe System /c:10 /rd:true /f:text
wevtutil qe Security /q:"*[System[(EventID=4625)]]" /c:5 /rd:true /f:text
wevtutil epl System C:\Temp\System.evtx
```

`wevtutil el` lista registros; `qe` consulta; `epl` exporta. Exportar el `.evtx` conserva la evidencia original mejor que una captura de pantalla.

## 3. Servicios

Un servicio es un proceso administrado por el Service Control Manager que se ejecuta sin interfaz. Los servicios se configuran en `services.msc` y se consultan con PowerShell.

Tipos de inicio:

| Tipo | Comportamiento |
|---|---|
| Automático | Inicia con el sistema |
| Automático (inicio retrasado) | Inicia después de los servicios críticos |
| Manual | Inicia cuando lo solicita una aplicación o un usuario |
| Deshabilitado | No puede iniciarse |

```powershell
Get-Service | Where-Object Status -eq "Stopped" | Select-Object Name, DisplayName, StartType
Get-Service -Name Spooler | Format-List *
sc.exe qc Spooler
sc.exe query Spooler
Start-Service -Name Spooler
Set-Service -Name Spooler -StartupType Automatic
```

Antes de detener un servicio, revisar sus dependencias: clic derecho → Propiedades → Dependencias. Detener un servicio del que dependen otros puede afectar la red, la impresión o el inicio de sesión.

No se debe deshabilitar Defender, Firewall, actualizaciones ni servicios de auditoría para “mejorar el rendimiento”. Si un servicio de terceros falla, se reinicia o se actualiza; si es necesario deshabilitarlo, se documenta la autorización y el plan de reversión.

## 4. Registro de Windows

El registro es una base de datos jerárquica organizada en colmenas:

| Colmena | Contenido |
|---|---|
| HKEY_LOCAL_MACHINE (HKLM) | Configuración del equipo, hardware, servicios, políticas |
| HKEY_CURRENT_USER (HKCU) | Configuración del usuario actual |
| HKEY_CLASSES_ROOT (HKCR) | Asociaciones de archivos y objetos COM |
| HKEY_USERS (HKU) | Perfiles de todos los usuarios cargados |
| HKEY_CURRENT_CONFIG (HKCC) | Configuración de hardware actual |

```cmd
reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"
reg query "HKLM\SYSTEM\CurrentControlSet\Services\Spooler"
reg export "HKLM\SOFTWARE\MiAplicacion" C:\Temp\miapp.reg /y
reg import C:\Temp\miapp.reg
reg add "HKCU\Software\MiAplicacion" /v Idioma /t REG_SZ /d "es-PE" /f
```

Advertencia: editar el registro sin respaldo puede impedir el arranque. Antes de un cambio masivo, exportar la clave afectada y crear un punto de restauración. No se deben ejecutar archivos `.reg` de origen desconocido.

Rutas útiles:

- `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run`: programas de inicio del sistema.
- `HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Run`: programas de inicio del usuario.
- `HKLM\SYSTEM\CurrentControlSet\Services`: configuración de servicios y controladores.
- `HKLM\SOFTWARE\Policies\Microsoft`: políticas aplicadas por GPO.
- `HKLM\SOFTWARE\WOW6432Node`: vista de 32 bits en Windows de 64 bits.

## 5. Panel de control y Configuración

Windows mantiene dos interfaces: **Configuración** (moderna, para la mayoría de tareas del usuario) y **Panel de control** (heredado, necesario para applets avanzados). Muchos accesos directos siguen funcionando:

| Comando | Herramienta |
|---|---|
| `control` | Panel de control |
| `appwiz.cpl` | Programas y características |
| `ncpa.cpl` | Conexiones de red |
| `sysdm.cpl` | Sistema, nombre de equipo y hardware |
| `devmgmt.msc` | Administrador de dispositivos |
| `diskmgmt.msc` | Administración de discos |
| `services.msc` | Servicios |
| `eventvwr.msc` | Visor de eventos |
| `secpol.msc` | Directiva de seguridad local |
| `gpedit.msc` | Editor de directivas de grupo local |
| `lusrmgr.msc` | Usuarios y grupos locales |
| `taskschd.msc` | Programador de tareas |
| `regedit` | Editor del registro |
| `resmon` | Monitor de recursos |
| `perfmon` | Monitor de rendimiento |

## 6. Administrador de tareas

El Administrador de tareas (`taskmgr`) es la primera herramienta de diagnóstico de rendimiento. Sus pestañas:

- **Procesos:** uso de CPU, memoria, disco y red por aplicación.
- **Rendimiento:** gráficas de CPU, memoria, disco, red y GPU.
- **Historial de aplicaciones:** uso de recursos por aplicación.
- **Inicio:** impacto de los programas de arranque.
- **Usuarios:** sesiones activas y consumo.
- **Detalles:** PID, nombre de imagen, línea de comandos.
- **Servicios:** estado de los servicios y acceso a `services.msc`.

“Finalizar tarea” debe usarse con criterio: cerrar un proceso del sistema puede provocar pérdida de datos o reinicios. Para investigar un proceso desconocido, se verifica la ruta del ejecutable, la firma digital y el fabricante desde “Abrir ubicación del archivo” y Propiedades.

## 7. Directivas de seguridad local

`secpol.msc` permite configurar políticas en un equipo no gestionado por dominio. En un equipo unido a dominio, las GPO pueden sobrescribirlas.

Secciones clave:

- **Directivas de cuenta:** contraseña, bloqueo de cuenta.
- **Directivas locales:** auditoría, asignación de derechos de usuario, opciones de seguridad.
- **Directiva de auditoría:** qué eventos se registran en Security.
- **Firewall de Windows Defender:** perfiles y reglas.

```cmd
net accounts
auditpol /get /category:*
secedit /export /cfg C:\Temp\secpol.cfg
secedit /configure /db C:\Windows\security\local.sdb /cfg C:\Temp\secpol.cfg /areas SECURITYPOLICY
```

`secedit /export` genera un archivo legible para revisar y versionar la configuración. `secedit /configure` aplica un archivo; probar primero en laboratorio.

Política mínima recomendada para una estación:

- Longitud mínima de contraseña: 12 caracteres.
- Vigencia máxima: 90 días o según política corporativa.
- Historial: 10 contraseñas.
- Umbral de bloqueo: 5 intentos fallidos.
- Duración del bloqueo: 15 minutos.
- Auditoría de inicios de sesión exitosos y fallidos.
- Bloqueo de pantalla por inactividad.

## 8. Introducción a GPO

Una GPO (Group Policy Object, objeto de directiva de grupo) es un conjunto de configuraciones aplicadas a usuarios o equipos de un dominio. En un equipo local se usa `gpedit.msc` (no disponible en Home); en dominio se administra desde Herramientas administrativas de Active Directory o la consola de administración de directivas de grupo.

Orden de aplicación: **Local → Sitio → Dominio → Unidad organizativa (OU)**. La última política aplicada gana, salvo que una anterior esté forzada o que exista un filtro de seguridad. Las políticas de equipo se aplican al arrancar; las de usuario, al iniciar sesión, y ambas se actualizan periódicamente.

```cmd
gpupdate /force
gpresult /r
gpresult /scope computer /r
gpresult /scope user /r
gpresult /h C:\Temp\gpresult.html /f
rsop.msc
```

`gpresult /r` muestra las GPO aplicadas y las denegadas. `gpresult /h` genera un informe HTML con la configuración detallada. `rsop.msc` muestra el conjunto resultante de directivas, útil para comparar lo esperado con lo aplicado.

Buenas prácticas:

- Probar toda GPO en una OU de piloto.
- Documentar el alcance, el filtro y la reversión.
- Evitar políticas contradictorias entre equipo y usuario.
- No usar “Forzar” salvo para políticas de seguridad críticas.
- Revisar el evento 1500/1501 de Group Policy en el visor de eventos.
- Validar con `gpresult` después de cada cambio.

## 9. Microsoft Defender y Firewall

```powershell
Get-MpComputerStatus | Select-Object AMServiceEnabled, AntivirusEnabled, RealTimeProtectionEnabled, AntivirusSignatureLastUpdated
Get-MpThreatDetection | Sort-Object InitialDetectionTime -Descending | Select-Object -First 10
Start-MpScan -ScanType QuickScan
Update-MpSignature
```

Defender debe permanecer activo. Las exclusiones se crean solo con autorización del área de seguridad y se documentan con justificación, ruta exacta y fecha de revisión:

```powershell
Add-MpPreference -ExclusionPath "D:\Aplicacion\Logs"
Get-MpPreference | Select-Object ExclusionPath, ExclusionExtension
```

Firewall:

```powershell
Get-NetFirewallProfile | Select-Object Name, Enabled, DefaultInboundAction, DefaultOutboundAction
New-NetFirewallRule -DisplayName "RDP-Soporte-Andes" -Direction Inbound -Protocol TCP -LocalPort 3389 -RemoteAddress 192.168.10.0/24 -Action Allow
Get-NetFirewallRule -DisplayName "RDP-Soporte-Andes"
Disable-NetFirewallRule -DisplayName "RDP-Soporte-Andes"
```

Con `netsh`:

```cmd
netsh advfirewall show allprofiles
netsh advfirewall firewall add rule name="RDP-Soporte-Andes" dir=in action=allow protocol=TCP localport=3389 remoteip=192.168.10.0/24
netsh advfirewall firewall show rule name="RDP-Soporte-Andes"
```

Una regla debe tener nombre descriptivo, dirección, puerto y origen limitado. No se debe crear “Permitir todo” para resolver un problema.

## 10. Caso práctico guiado

**Caso:** El equipo `WS-CONT-05` de Andes Soluciones muestra alertas de Defender y varios inicios de sesión fallidos con la cuenta `jperez` fuera del horario laboral.

**Preguntas:** ¿La cuenta está bloqueada? ¿Los intentos vienen del propio equipo o de la red? ¿Defender detectó una amenaza? ¿Hay procesos desconocidos en inicio?

**Procedimiento:**

1. Aislar el equipo de la red si hay indicios de compromiso, con autorización del responsable de seguridad.
2. Revisar `Get-MpComputerStatus` y `Get-MpThreatDetection`.
3. Ejecutar un análisis completo si no hay uno reciente.
4. Consultar eventos 4625, 4740 y 4648 en Security.
5. Revisar los programas de inicio con `Get-CimInstance Win32_StartupCommand` y Autoruns.
6. Revisar servicios y tareas programadas desconocidas.
7. Revisar el registro `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run`.
8. Cambiar la contraseña de la cuenta si hay sospecha de compromiso.
9. Escalar a seguridad con la evidencia exportada.
10. Documentar el aislamiento, las acciones y la verificación.

**Verificación:** Defender sin detecciones activas, sin procesos desconocidos en inicio, cuenta desbloqueada y eventos de acceso revisados. Si se confirma compromiso, se aplica el procedimiento de respuesta a incidentes del módulo 11.

## 11. Buenas prácticas y seguridad

- Revisar eventos antes de reiniciar: el reinicio borra evidencia en memoria.
- Exportar los `.evtx` relevantes antes de limpiar registros.
- No deshabilitar la auditoría para “reducir ruido”; ajustar el alcance.
- Aplicar políticas con piloto y reversión documentada.
- No otorgar “Depurar programas” ni “Tomar posesión de archivos” sin justificación.
- Mantener Defender, Firewall y actualizaciones activos.
- Revisar membresías de administradores y tareas programadas mensualmente.
- Usar contraseñas únicas y un gestor de secretos corporativo.
- No ejecutar scripts descargados de Internet sin revisar su contenido.
- Documentar cada excepción de seguridad con fecha de expiración.

## 12. Preguntas de repaso

1. ¿Qué diferencia hay entre el registro System y el Security?
2. ¿Qué indica el evento 41 y por qué no siempre es un fallo de hardware?
3. ¿Cómo se exporta un registro de eventos sin perder información?
4. ¿Qué tipo de inicio usa un servicio que solo se necesita bajo demanda?
5. ¿Qué precaución se toma antes de editar el registro?
6. ¿Qué pestaña del Administrador de tareas muestra el impacto de inicio?
7. ¿Cuál es el orden de aplicación de las GPO?
8. ¿Qué comando genera un informe HTML de políticas aplicadas?
9. ¿Por qué no se deben crear exclusiones de Defender sin autorización?
10. ¿Qué evidencia se recopila ante intentos de inicio de sesión fallidos?

## Referencias

- [Visor de eventos](https://learn.microsoft.com/es-es/shows/inside/event-viewer) — Microsoft Learn. Consultado: 2026-12-11.
- [wevtutil](https://learn.microsoft.com/es-es/windows-server/administration/windows-commands/wevtutil) — Microsoft Learn. Consultado: 2026-12-11.
- [Servicios de Windows](https://learn.microsoft.com/es-es/windows-server/administration/windows-commands/sc-query) — Microsoft Learn. Consultado: 2026-12-11.
- [Registro de Windows](https://learn.microsoft.com/es-es/windows-server/administration/windows-commands/reg) — Microsoft Learn. Consultado: 2026-12-11.
- [Directiva de grupo](https://learn.microsoft.com/es-es/windows-server/identity/ad-ds/manage/group-policy/group-policy-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [gpresult](https://learn.microsoft.com/es-es/windows-server/administration/windows-commands/gpresult) — Microsoft Learn. Consultado: 2026-12-11.
- [Microsoft Defender Antivirus](https://learn.microsoft.com/es-es/defender-endpoint/microsoft-defender-antivirus-windows) — Microsoft Learn. Consultado: 2026-12-11.
- [Firewall de Windows Defender](https://learn.microsoft.com/es-es/windows/security/operating-system-security/network-security/windows-firewall/) — Microsoft Learn. Consultado: 2026-12-11.
- [Auditoría de seguridad](https://learn.microsoft.com/es-es/windows/security/threat-protection/auditing/advanced-security-audit-policy-settings) — Microsoft Learn. Consultado: 2026-12-11.
