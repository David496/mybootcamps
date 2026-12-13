# Lección 03 — Redes, recursos compartidos, impresoras y Escritorio remoto

## Introducción

Una estación de trabajo aislada sirve de poco. El usuario necesita acceder a carpetas compartidas, imprimir en dispositivos de red, conectarse a servidores y, en algunos casos, trabajar de forma remota. Esta lección conecta la configuración de red de Windows con los recursos que consume el usuario final: SMB (Server Message Block, protocolo de compartición de archivos), permisos de recurso compartido, impresoras locales y de red, credenciales almacenadas y RDP (Remote Desktop Protocol, protocolo de escritorio remoto).

La mayoría de los tickets de “no tengo acceso a la carpeta” o “la impresora no imprime” se resuelven con un diagnóstico ordenado: conectividad, resolución de nombres, autenticación, permisos y servicio involucrado. Cambiar permisos antes de revisar la red es una causa frecuente de pérdida de tiempo.

## Objetivos de aprendizaje

Al finalizar la lección, el estudiante podrá:

1. Interpretar la salida de `ipconfig /all` y detectar configuraciones incorrectas.
2. Distinguir perfiles de red y aplicar reglas de firewall coherentes.
3. Crear un recurso compartido SMB con permisos de recurso y NTFS.
4. Mapear y desconectar unidades de red con `net use`.
5. Administrar credenciales con el Administrador de credenciales y `cmdkey`.
6. Instalar una impresora local, una de red por IP y una compartida desde un servidor.
7. Diagnosticar el spooler de impresión y una cola atascada.
8. Habilitar Escritorio remoto con autenticación a nivel de red.
9. Verificar el acceso remoto y documentar los cambios.
10. Aplicar buenas prácticas de seguridad en SMB, impresión y RDP.

## 1. Configuración de red en Windows

Windows obtiene una dirección IP por DHCP (Dynamic Host Configuration Protocol) o por configuración estática. La pila TCP/IP (Transmission Control Protocol/Internet Protocol) incluye dirección, máscara, puerta de enlace, DNS (Domain Name System) y sufijo de dominio.

```powershell
ipconfig /all
Get-NetIPConfiguration
Get-NetIPAddress -AddressFamily IPv4
Get-DnsClientServerAddress -AddressFamily IPv4
Get-NetRoute -DestinationPrefix "0.0.0.0/0"
```

Qué revisar en `ipconfig /all`:

| Campo | Valor esperado en Andes Soluciones | Señal de problema |
|---|---|---|
| Dirección IPv4 | 192.168.10.x | 169.254.x.x indica APIPA, sin DHCP |
| Máscara | 255.255.255.0 | Distinta a la del segmento |
| Puerta de enlace | 192.168.10.1 | Vacía o fuera de rango |
| DHCP habilitado | Sí para estaciones | No si la política exige estática |
| Servidores DNS | 192.168.10.10 | DNS público o vacío en dominio |
| Sufijo DNS | andes.local | Ausente o incorrecto |

APIPA (Automatic Private IP Addressing) es el rango 169.254.0.0/16 que Windows usa cuando no obtiene respuesta DHCP. No es una configuración válida para producción.

Comandos de renovación:

```cmd
ipconfig /release
ipconfig /renew
ipconfig /flushdns
ipconfig /registerdns
```

`/release` libera la concesión y `/renew` solicita una nueva. `/flushdns` limpia la caché de resolución; `/registerdns` vuelve a registrar el equipo en DNS si está unido al dominio.

## 2. Perfiles de red y firewall

Windows clasifica cada conexión como Dominio, Privada o Pública. El Firewall de Windows aplica reglas distintas a cada perfil. Una red mal clasificada como Pública bloquea recursos que deberían funcionar en la red corporativa.

```powershell
Get-NetConnectionProfile
Set-NetConnectionProfile -InterfaceAlias "Ethernet" -NetworkCategory Private
Get-NetFirewallProfile | Select-Object Name, Enabled, DefaultInboundAction, DefaultOutboundAction
```

En una estación unida a dominio, la red corporativa debe clasificarse como Dominio cuando el controlador de dominio es accesible. La clasificación Privada se usa en redes de confianza sin dominio. Pública es la opción para redes desconocidas.

No se debe desactivar el firewall para probar un recurso. Se debe crear la regla específica, limitada a la red y al puerto necesarios, y documentarla.

## 3. Compartición SMB

SMB es el protocolo de compartición de archivos e impresoras de Windows. El servidor expone una carpeta como recurso y el cliente la monta como unidad de red o la abre por UNC (Universal Naming Convention, ruta `\\servidor\recurso`).

Permisos de recurso compartido:

| Permiso SMB | Permite |
|---|---|
| Leer | Ver y abrir archivos, ejecutar programas |
| Cambiar | Leer, crear, modificar y eliminar |
| Control total | Cambiar permisos de recurso y tomar control |

El permiso efectivo por red es la intersección del permiso SMB y el permiso NTFS. Si el recurso concede Control total pero NTFS solo permite Lectura, el usuario tendrá Lectura. Si NTFS permite Modificar pero el recurso solo permite Lectura, el usuario tendrá Lectura.

```powershell
New-SmbShare -Name "Contabilidad" -Path "D:\Contabilidad" -ChangeAccess "ANDES\Contabilidad" -ReadAccess "ANDES\Auditoria"
Get-SmbShare | Select-Object Name, Path, Description
Get-SmbShareAccess -Name "Contabilidad"
Grant-SmbShareAccess -Name "Contabilidad" -AccountName "ANDES\jperez" -AccessRight Change -Force
Revoke-SmbShareAccess -Name "Contabilidad" -AccountName "ANDES\jperez" -Force
```

Para compartir desde la interfaz: Propiedades de la carpeta → Compartir → Uso compartido avanzado. Marcar “Compartir esta carpeta”, definir el nombre del recurso y usar Permisos para ajustar los tres niveles.

Recomendaciones:

- Usar grupos de Active Directory, no cuentas individuales.
- Nombre de recurso descriptivo y sin espacios innecesarios.
- Ocultar recursos administrativos solo cuando la política lo exija; no usar `$` como mecanismo de seguridad.
- Deshabilitar el acceso invitado y exigir autenticación.
- Mantener la firma SMB habilitada cuando la política lo requiera.
- Revisar los permisos de recurso y NTFS en conjunto.
- Documentar la ruta UNC, el grupo autorizado y el propietario del dato.

## 4. Acceso a recursos compartidos

```cmd
net use Z: \\SRV-DC01\Contabilidad /user:ANDES\jperez *
net use
net use Z: /delete
net use * /delete
```

El asterisco en `/user` solicita la contraseña sin mostrarla en el historial. Evitar escribir contraseñas en la línea de comandos porque quedan en el historial de PowerShell y en los registros de auditoría.

Mapeo persistente:

```cmd
net use Z: \\SRV-DC01\Contabilidad /persistent:yes
```

Si el recurso no responde:

```powershell
Test-NetConnection -ComputerName SRV-DC01 -Port 445
Resolve-DnsName SRV-DC01.andes.local
net view \\SRV-DC01
nslookup SRV-DC01.andes.local
```

El puerto 445/TCP es el usado por SMB moderno. Los puertos 137–139 corresponden a NetBIOS y no deberían ser necesarios en una red actual. Si `Test-NetConnection` falla por nombre pero funciona por IP, el problema es DNS. Si falla por IP y por nombre, el problema es conectividad, firewall o servicio.

## 5. Credenciales almacenadas

El Administrador de credenciales guarda credenciales de Windows y genéricas. Es útil cuando un usuario accede a un recurso con una cuenta distinta a la de su sesión, pero también es una fuente de accesos denegados por credenciales antiguas.

```powershell
cmdkey /list
cmdkey /add:SRV-DC01 /user:ANDES\jperez /pass
cmdkey /delete:SRV-DC01
control /name Microsoft.CredentialManager
```

El comando `cmdkey /add` sin `/pass` solicita la contraseña de forma interactiva en algunas versiones; si se usa `/pass:<contraseña>`, la clave queda expuesta en el historial. En producción se debe preferir la interfaz o un gestor de secretos.

Síntomas de credenciales obsoletas:

- El usuario accede a una carpeta con una cuenta antigua.
- Aparece “Se ha denegado el acceso” solo en un equipo.
- Se abre una sesión con una cuenta de servicio sin explicación.
- El recurso funciona tras cerrar sesión y volver a entrar.

Diagnóstico: revisar `cmdkey /list`, cerrar las sesiones SMB con `net use * /delete`, eliminar la credencial específica y volver a autenticarse.

## 6. Impresoras locales y de red

Una impresora puede conectarse por USB, por red Ethernet/Wi-Fi o a través de un servidor de impresión. En Windows, el spooler (`spoolsv.exe`) administra la cola y entrega los trabajos al controlador.

| Conexión | Puerto | Ventaja | Consideración |
|---|---|---|---|
| USB local | USB | Sencilla, sin red | Solo disponible en ese equipo |
| Red por IP | 9100/TCP (RAW) o 631/IPP | Independiente del servidor | Requiere IP fija o reserva DHCP |
| Compartida desde servidor | 445/TCP (SMB) | Administración central | Depende del servidor y de permisos |
| WSD | Descubrimiento automático | Configuración rápida | Menos determinista en redes grandes |

Instalación por IP:

1. Reservar la IP de la impresora en DHCP o configurarla estática.
2. En Windows: Configuración → Bluetooth y dispositivos → Impresoras y escáneres → Agregar dispositivo → “Agregar manualmente”.
3. Elegir “Agregar una impresora mediante una dirección IP”.
4. Tipo de dispositivo: TCP/IP; dirección `192.168.10.50`; puerto nuevo.
5. Seleccionar el controlador oficial del fabricante o el controlador universal.
6. Imprimir una página de prueba.

```powershell
Add-PrinterPort -Name "IP_192.168.10.50" -PrinterHostAddress "192.168.10.50"
Add-Printer -Name "Contabilidad-HP" -DriverName "HP Universal Printing PCL 6" -PortName "IP_192.168.10.50"
Get-Printer | Select-Object Name, DriverName, PortName, PrinterStatus
Get-PrintJob -PrinterName "Contabilidad-HP"
```

Instalación desde servidor:

```powershell
Add-Printer -ConnectionName "\\SRV-DC01\HP-Contabilidad"
```

El nombre del controlador debe existir en el equipo o descargarse desde el servidor. En entornos con Point and Print restringido, la instalación puede requerir elevación o una GPO que autorice servidores específicos.

## 7. Diagnóstico de impresión

| Síntoma | Causa probable | Comprobación | Solución |
|---|---|---|---|
| Estado “Sin conexión” | Impresora apagada o IP cambiada | `ping 192.168.10.50` | Encender, corregir IP o reserva DHCP |
| Trabajos en cola que no salen | Spooler bloqueado | `Get-Service Spooler` | Reiniciar spooler y limpiar cola |
| Error de controlador | Driver incompatible | Visor de eventos, cola | Reinstalar driver oficial |
| Solo imprime un usuario | Permisos de la cola | Propiedades → Seguridad | Agregar grupo autorizado |
| Impresión lenta | Driver genérico o red saturada | Monitor de rendimiento | Driver específico, revisar red |
| No aparece la impresora de red | Puerto 445 bloqueado | `Test-NetConnection SRV-DC01 -Port 445` | Regla de firewall o VPN |

Reiniciar el spooler:

```powershell
Restart-Service -Name Spooler -Force
Get-Service -Name Spooler
```

La cola de impresión se almacena en `C:\Windows\System32\spool\PRINTERS`. Si un trabajo corrupto impide imprimir, se detiene el spooler, se respaldan y eliminan los archivos de esa carpeta y se reinicia el servicio. Esta operación requiere autorización y debe hacerse con la cola detenida.

## 8. Escritorio remoto

RDP permite controlar la sesión de un equipo Windows de forma remota. La edición Pro o superior puede actuar como servidor RDP; Home solo permite iniciar conexiones salientes, no recibirlas.

Habilitar:

1. Configuración → Sistema → Escritorio remoto → Activar.
2. Confirmar que el usuario está en el grupo “Usuarios de escritorio remoto”.
3. Verificar que la regla de firewall esté habilitada.
4. Probar desde otro equipo con `mstsc`.

```powershell
Set-ItemProperty -Path "HKLM:\System\CurrentControlSet\Control\Terminal Server" -Name "fDenyTSConnections" -Value 0
Enable-NetFirewallRule -Name "RemoteDesktop-UserMode-In-TCP"
Add-LocalGroupMember -Group "Usuarios de escritorio remoto" -Member "ANDES\soporte01"
Get-NetFirewallRule -Name "RemoteDesktop-UserMode-In-TCP" | Select-Object DisplayName, Enabled, Direction, Action
```

El puerto predeterminado es 3389/TCP. Cambiarlo no es una medida de seguridad suficiente y puede complicar el soporte; la protección real consiste en no exponer RDP a Internet, usar VPN, NLA (Network Level Authentication, autenticación a nivel de red), MFA y reglas de firewall restringidas por origen.

Buenas prácticas:

- RDP solo dentro de la red corporativa o por VPN.
- NLA habilitada.
- Cuentas nominativas, nunca cuentas compartidas.
- Registrar quién se conecta y cuándo.
- Cerrar la sesión al terminar, no solo desconectar.
- Revisar eventos 4624 y 4625 en el equipo destino.
- Bloquear la pantalla al desconectar.

## 9. Caso práctico guiado

**Caso:** Andes Soluciones incorpora a `jperez` en Contabilidad. Necesita acceso a `\\SRV-DC01\Contabilidad`, imprimir en la HP del área y conectarse por RDP a su equipo `WS-CONT-03` cuando trabaje desde casa por VPN.

**Requisitos:** cuenta de dominio activa, pertenencia al grupo `ANDES\Contabilidad`, equipo unido al dominio, VPN aprobada y autorización de la jefatura.

**Procedimiento:**

1. Verificar que la cuenta esté activa y en el grupo correcto.
2. En el equipo, comprobar IP, DNS y perfil de red.
3. Mapear la unidad con `net use Z: \\SRV-DC01\Contabilidad`.
4. Instalar la impresora compartida `\\SRV-DC01\HP-Contabilidad`.
5. Imprimir una página de prueba.
6. Agregar la cuenta a “Usuarios de escritorio remoto” del equipo.
7. Habilitar RDP y la regla de firewall.
8. Probar desde una laptop conectada a la VPN.
9. Documentar rutas, impresora, grupo y responsable de la autorización.

**Verificación:**

```cmd
net use
whoami /groups | findstr /I "Contabilidad"
Get-Printer | Where-Object Name -like "*Contabilidad*"
Test-NetConnection -ComputerName WS-CONT-03 -Port 3389
```

**Resultado esperado:** unidad Z: disponible, impresora en línea, puerto 3389 accesible solo desde la VPN y sesión RDP iniciada con la cuenta nominativa.

## 10. Diagnóstico de conectividad y recursos

Orden recomendado:

1. `ipconfig /all`: IP, máscara, gateway y DNS.
2. `ping` a la puerta de enlace y a `192.168.10.10`.
3. `nslookup SRV-DC01.andes.local`.
4. `Test-NetConnection -Port 445` para SMB y `-Port 3389` para RDP.
5. `net use` para revisar sesiones y credenciales.
6. Visor de eventos del cliente y del servidor.
7. Revisar firewall y perfil de red.
8. Revisar permisos SMB y NTFS.
9. Documentar la capa que falló.

## 11. Buenas prácticas y seguridad

- No exponer SMB ni RDP directamente a Internet.
- Deshabilitar SMBv1; usar SMBv2/v3 con firma y cifrado cuando la política lo requiera.
- No habilitar el acceso invitado a recursos compartidos.
- Revisar permisos de recurso y NTFS en conjunto, con grupos.
- Usar IP reservada o DNS para impresoras, no direcciones dinámicas.
- Mantener controladores de impresora actualizados y restringir su instalación.
- No guardar contraseñas en scripts ni en el historial de comandos.
- Cerrar sesiones RDP y unidades de red al terminar.
- Auditar inicios de sesión fallidos y accesos a recursos sensibles.
- Documentar cada regla de firewall con justificación y fecha de revisión.

## 12. Preguntas de repaso

1. ¿Qué indica una dirección 169.254.x.x?
2. ¿Qué diferencia hay entre permiso de recurso compartido y permiso NTFS?
3. ¿Cuál es el permiso efectivo si SMB permite Cambiar y NTFS permite Leer?
4. ¿Qué comando solicita la contraseña sin escribirla en el historial?
5. ¿Qué puerto usa SMB moderno y qué servicio lo atiende?
6. ¿Cómo se limpia una cola de impresión bloqueada?
7. ¿Qué requisito de edición tiene RDP entrante?
8. ¿Qué es NLA y por qué se recomienda?
9. ¿Dónde se revisan las credenciales guardadas?
10. ¿Qué verificaría primero si un recurso funciona por IP pero no por nombre?

## Referencias

- [SMB overview](https://learn.microsoft.com/es-es/windows-server/storage/file-server/file-server-smb-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [net use](https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-server-2012-r2-and-2012/gg651155(v=ws.11)) — Microsoft Learn. Consultado: 2026-12-11.
- [Compartir archivos y carpetas](https://learn.microsoft.com/en-us/windows-server/storage/file-server/ntfs-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [Impresión en Windows](https://learn.microsoft.com/en-us/troubleshoot/windows-server/printing/troubleshoot-printing-and-best-practices) — Microsoft Learn. Consultado: 2026-12-11.
- [Escritorio remoto de Windows](https://learn.microsoft.com/es-es/windows-server/remote/remote-desktop-services/welcome-to-rds) — Microsoft Learn. Consultado: 2026-12-11.
- [Firewall de Windows](https://learn.microsoft.com/es-es/windows/security/operating-system-security/network-security/windows-firewall/) — Microsoft Learn. Consultado: 2026-12-11.
- [Credential Manager](https://learn.microsoft.com/es-es/windows-server/security/windows-authentication/credentials-processes-in-windows-authentication) — Microsoft Learn. Consultado: 2026-12-11.
