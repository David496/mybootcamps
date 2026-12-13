# Lección 02 — Instalación, red y spooler

## Introducción y objetivos

Instalar una impresora no consiste en ejecutar un instalador y esperar. Hay que decidir si será USB o de red, elegir el driver correcto, definir un puerto, crear una cola, compartirla si corresponde y verificar que el trabajo llega al dispositivo. Cuando algo falla, el servicio Print Spooler y la cola son los primeros lugares donde se pierde el tiempo si no se entiende el flujo.

Al finalizar la lección, el estudiante podrá:

- Explicar el recorrido de un trabajo desde la aplicación hasta la impresora.
- Elegir entre driver PCL, PostScript, universal o específico del fabricante.
- Instalar una impresora USB y una impresora de red en Windows 11.
- Crear puertos TCP/IP y colas con PowerShell.
- Compartir una impresora desde un servidor y desplegarla por GPO.
- Administrar trabajos, pausar, reanudar y limpiar colas.
- Diagnosticar el servicio Print Spooler y sus dependencias.
- Aplicar controles de seguridad frente a drivers no confiables y PrintNightmare.

## 1. Flujo de impresión

```mermaid
flowchart LR
  A["Aplicación<br/>Word, PDF, ERP"] --> B["Driver<br/>PCL / PostScript"]
  B --> C["Spooler<br/>C:\\Windows\\System32\\spool\\PRINTERS"]
  C --> D["Procesador de impresión"]
  D --> E["Monitor de puerto<br/>TCP/IP o USB"]
  E --> F["Impresora"]
```

1. La aplicación genera el documento en un formato de impresión.
2. El driver lo traduce al lenguaje del equipo (PCL, PostScript, ESC/POS u otro).
3. El spooler lo recibe y lo almacena temporalmente.
4. El procesador de impresión aplica formato, paginación y características.
5. El monitor de puerto envía los datos por USB, TCP/IP, WSD o otro canal.
6. La impresora interpreta el trabajo y lo imprime.

Un fallo en cualquier capa produce el mismo síntoma para el usuario: “no imprime”. El diagnóstico debe aislar la capa: ¿el trabajo llega a la cola?, ¿sale de la cola?, ¿la impresora responde?, ¿el documento se genera bien?

## 2. Drivers

El driver es la pieza que más problemas causa. Un driver incorrecto puede imprimir caracteres extraños, bloquear la cola o provocar errores en el spooler.

| Tipo | Ventaja | Cuándo usarlo |
|---|---|---|
| PCL 6 | Rápido, extendido en láser | Impresoras HP y compatibles PCL |
| PostScript | Fiel para gráficos y tipografías | Diseño, PDF, impresoras PostScript |
| Universal (UPD) | Un solo paquete para muchos modelos | Flotas homogéneas, servidores |
| Específico del fabricante | Funciones completas del modelo | Equipos con acabados, bandejas o seguridad |
| Clase (class driver) | Sin instalación adicional | Impresión básica IPP/WSD |

Reglas:

- Usar la arquitectura correcta: x64 para Windows 11; ARM64 solo si el equipo lo requiere.
- Preferir el driver firmado y publicado por el fabricante.
- No instalar un driver de otro modelo “porque se parece”.
- En un servidor de impresión, usar drivers v4 o universales cuando la flota lo permita; probar antes.
- Evitar drivers de sitios no oficiales y paquetes que incluyan software no solicitado.
- Documentar versión y fecha del driver instalado.

Instalación de un driver desde un paquete descargado:

```powershell
# El paquete debe estar extraído y contener el archivo INF
Add-PrinterDriver -Name "HP Universal Printing PCL 6" `
    -InfPath "C:\Drivers\HP_UPD\hpcu260u.inf"
```

`Add-PrinterDriver` registra el driver en el sistema. Si el INF tiene dependencias, el comando puede fallar; en ese caso se usa el instalador del fabricante o se agrega el driver desde Print Management. Verificar:

```powershell
Get-PrinterDriver | Select-Object Name, PrinterEnvironment, MajorVersion, Manufacturer
```

## 3. USB o red

| Criterio | USB | Red |
|---|---|---|
| Instalación | Directa en un equipo | IP o nombre del equipo |
| Usuarios | Limitado al equipo anfitrión | Varios usuarios |
| Disponibilidad | Depende de que el PC esté encendido | Independiente del PC |
| Rendimiento | Bueno en distancias cortas | Depende de la red |
| Gestión | Manual | Centralizada |
| Seguridad | Física | Requiere segmentación y credenciales |
| Uso recomendado | Puesto individual | Áreas, piso, servidor de impresión |

Una impresora USB compartida desde un PC de usuario es una solución temporal. Si el PC se apaga, se suspende o se actualiza, todos pierden la impresora. Para un área, la solución es red o servidor de impresión.

## 4. Impresora de red: dirección y puertos

### 4.1 Dirección IP

Asignar una IP fija o una reserva DHCP. La reserva es preferible cuando se administra desde DHCP; la IP fija es aceptable si se documenta y se excluye del rango dinámico.

Datos de ejemplo para `192.168.10.50`:

| Campo | Valor |
|---|---|
| Dirección IP | `192.168.10.50` |
| Máscara | `255.255.255.0` |
| Puerta de enlace | `192.168.10.1` |
| DNS | `192.168.10.10` |
| VLAN | Dispositivos o impresión |
| Nombre | `PRN-RECEPCION` |

La impresora no siempre necesita DNS para imprimir por IP, pero sí para correo, hora, directorio o servicios web. Configurar NTP si el equipo lo permite; una hora incorrecta rompe TLS y la autenticación de escaneo.

### 4.2 Puertos y protocolos

| Puerto | Protocolo | Uso |
|---|---|---|
| 9100/TCP | RAW | Impresión directa, habitual |
| 631/TCP | IPP | Impresión con Internet Printing Protocol |
| 515/TCP | LPD | Impresión heredada |
| 161/UDP | SNMP | Estado, consumibles, contadores |
| 5353/UDP | mDNS | Descubrimiento en redes locales |
| 443/TCP | HTTPS | Página de administración |
| 80/TCP | HTTP | Página de administración sin TLS |
| 3702/UDP | WSD | Descubrimiento Web Services |

Para una cola TCP/IP estándar se usa 9100. IPP es preferible cuando se necesita autenticación, cifrado o control de trabajos. LPD solo se mantiene por compatibilidad.

### 4.3 Comprobaciones de red

```powershell
Test-NetConnection -ComputerName 192.168.10.50 -Port 9100
Test-NetConnection -ComputerName 192.168.10.50 -Port 443
Get-NetIPAddress -AddressFamily IPv4 | Select-Object InterfaceAlias, IPAddress, PrefixLength
Get-NetNeighbor -IPAddress 192.168.10.50
```

`TcpTestSucceeded : True` confirma que el puerto responde. Si 9100 falla pero 443 responde, la impresora está viva y el problema es del servicio de impresión o del firewall. Si ambos fallan, revisar VLAN, cable, Wi-Fi, IP duplicada o equipo apagado.

Desde la impresora, la página de configuración de red muestra IP, máscara, gateway, MAC y estado del enlace. Comparar con la reserva DHCP y con el inventario.

## 5. Instalación de una impresora de red

### 5.1 Procedimiento en Windows 11

1. Confirmar IP y conectividad al puerto 9100.
2. Abrir **Configuración → Bluetooth y dispositivos → Impresoras y escáneres**.
3. Seleccionar **Agregar dispositivo**.
4. Si aparece, elegir la impresora; si no, **Agregar manualmente**.
5. Elegir **Agregar una impresora mediante una dirección IP o nombre de host**.
6. Tipo de dispositivo: **TCP/IP**.
7. Escribir `192.168.10.50` y un nombre descriptivo.
8. Elegir el driver del fabricante o **Microsoft IPP Class Driver** si aplica.
9. Guardar, imprimir una página de prueba y revisar la cola.
10. Documentar nombre, IP, driver y usuario.

### 5.2 Procedimiento con PowerShell

```powershell
# Crear el puerto TCP/IP
Add-PrinterPort -Name "IP_192.168.10.50" `
    -PrinterHostAddress "192.168.10.50" `
    -PortNumber 9100

# Crear la cola con el driver ya registrado
Add-Printer -Name "PRN-RECEPCION" `
    -DriverName "HP Universal Printing PCL 6" `
    -PortName "IP_192.168.10.50" `
    -Location "Recepción - piso 1" `
    -Comment "Multifuncional de recepción"

# Compartir y publicar en Active Directory
Set-Printer -Name "PRN-RECEPCION" `
    -Shared $true `
    -ShareName "Recepcion" `
    -Published $true `
    -KeepPrintedJobs $false
```

Verificación:

```powershell
Get-Printer -Name "PRN-RECEPCION" |
    Select-Object Name, DriverName, PortName, Shared, ShareName, Published, PrinterStatus

Get-PrinterPort -Name "IP_192.168.10.50" |
    Select-Object Name, PrinterHostAddress, PortNumber, Description

Get-PrintConfiguration -PrinterName "PRN-RECEPCION" |
    Select-Object PaperSize, DuplexingMode, Color, Collate
```

`PrinterStatus` puede ser `Normal`, `Offline`, `Error` o `Unknown`. Un estado `Offline` con el puerto respondiendo sugiere que el spooler no puede consultar el estado SNMP o que la cola quedó marcada como offline.

### 5.3 Configuración de la cola

```powershell
Set-PrintConfiguration -PrinterName "PRN-RECEPCION" `
    -PaperSize A4 `
    -DuplexingMode TwoSidedLongEdge `
    -Color $false

Set-Printer -Name "PRN-RECEPCION" -KeepPrintedJobs $false
```

`TwoSidedLongEdge` encuaderna por el lado largo; `TwoSidedShortEdge` es para el lado corto. `Color $false` fuerza monocromo y ahorra consumible, pero puede afectar documentos que necesitan color. La configuración se aplica a la cola, no al documento ya enviado.

## 6. Servidor de impresión

Un servidor de impresión centraliza colas, drivers y permisos. En Windows Server se instala el rol **Print and Document Services** y se administra con **Print Management**.

Ventajas:

- Un solo driver por modelo para toda la red.
- Colas visibles y administrables desde un punto.
- Despliegue por GPO.
- Registro central de trabajos y errores.
- Permisos por grupo de Active Directory.

Riesgos:

- Es un punto único de falla para muchas áreas.
- Un driver defectuoso afecta a todos los clientes.
- El servidor debe tener espacio y recursos para la cola.
- La seguridad del servidor y de los drivers es crítica.

Procedimiento resumido:

1. Instalar el rol Print and Document Services.
2. Agregar el driver del modelo.
3. Crear el puerto TCP/IP de la impresora.
4. Crear la cola y compartirla.
5. Asignar permisos por grupo.
6. Publicar en Active Directory.
7. Desplegar por GPO o script.
8. Probar desde un equipo cliente.
9. Documentar la ruta UNC `\\SRV-PRINT01\Contabilidad`.

Permisos típicos:

```powershell
# Ver la configuración de la cola compartida
Get-Printer -Name "Contabilidad" -ComputerName "SRV-PRINT01" |
    Select-Object Name, Shared, ShareName, PermissionSDDL

# Ver los trabajos del servidor
Get-PrintJob -PrinterName "Contabilidad" -ComputerName "SRV-PRINT01"
```

La seguridad de la cola se administra desde **Print Management → Propiedades → Security**. Se asignan grupos, no usuarios individuales, y se revisa quién puede administrar la impresora.

## 7. Despliegue por GPO

Rutas habituales:

- **Configuración del equipo → Directivas → Configuración de Windows → Impresoras implementadas:** instala la impresora compartida a todos los equipos del alcance.
- **Configuración de usuario → Preferencias → Panel de control → Impresoras:** crea o actualiza la conexión para usuarios.
- **Print Management → Deployed Printers:** publica una cola en una GPO desde la consola.

Buenas prácticas:

1. Probar la GPO en una unidad organizativa piloto.
2. Usar un nombre de cola estable, no la IP.
3. Asignar por grupo de seguridad.
4. Documentar la GPO y su alcance.
5. Verificar con `gpresult /h` y con la cola en el cliente.
6. Tener un plan de reversión: desvincular la GPO o deshabilitar la aplicación.

## 8. Print Spooler

El servicio **Print Spooler** (`Spooler`) recibe los trabajos, los almacena en `C:\Windows\System32\spool\PRINTERS` y los envía al puerto. Depende de RPC y de otros servicios del sistema.

```powershell
Get-Service -Name Spooler | Select-Object Name, Status, StartType
Get-Service -Name Spooler | Select-Object -ExpandProperty ServicesDependedOn
Get-Service -Name Spooler | Select-Object -ExpandProperty DependentServices
```

Comandos de administración:

```powershell
# Detener y reiniciar el servicio
Restart-Service -Name Spooler -Force

# Verificar el estado
Get-Service -Name Spooler

# Iniciar automáticamente si está deshabilitado
Set-Service -Name Spooler -StartupType Automatic
Start-Service -Name Spooler
```

`Restart-Service -Force` detiene los servicios dependientes. En un servidor de impresión, hacerlo en ventana de mantenimiento. Si el servicio no inicia, revisar el visor de eventos y las dependencias; no se debe reinstalar Windows como primera medida.

### 8.1 Limpiar una cola bloqueada

**Advertencia:** se pierden los trabajos pendientes. Confirmar con los usuarios antes de ejecutar.

```powershell
Stop-Service -Name Spooler -Force
Remove-Item "C:\Windows\System32\spool\PRINTERS\*" -Force -Recurse
Start-Service -Name Spooler
```

Si no se pueden borrar los archivos, revisar permisos y procesos que los bloquean. No se elimina la carpeta `PRINTERS`; solo su contenido.

### 8.2 Administrar trabajos

```powershell
Get-PrintJob -PrinterName "PRN-RECEPCION" |
    Select-Object Id, DocumentName, UserName, JobStatus, Size, SubmittedTime

Remove-PrintJob -PrinterName "PRN-RECEPCION" -ID 12
Suspend-Printer -Name "PRN-RECEPCION"
Resume-Printer -Name "PRN-RECEPCION"
```

`JobStatus` puede ser `Printing`, `Spooling`, `Paused`, `Error` o `Deleting`. Un trabajo en `Error` puede bloquear los siguientes. Identificar el documento y el usuario antes de eliminarlo.

### 8.3 Registros

```powershell
Get-WinEvent -LogName "Microsoft-Windows-PrintService/Admin" -MaxEvents 20 |
    Select-Object TimeCreated, Id, LevelDisplayName, Message

Get-WinEvent -LogName "Microsoft-Windows-PrintService/Operational" -MaxEvents 20 |
    Select-Object TimeCreated, Id, Message
```

El canal Operational puede estar deshabilitado; se habilita desde el visor de eventos o con la directiva correspondiente. Los eventos muestran drivers, puertos y errores de trabajos.

## 9. Seguridad de impresión

- Mantener Windows y los drivers actualizados; PrintNightmare (CVE-2021-34527) afectó la instalación de drivers y obligó a revisar políticas.
- Restringir la instalación de drivers a administradores cuando la operación lo permita.
- Revisar las políticas de Point and Print y no permitir servidores no confiables.
- Firmar y validar los drivers; evitar paquetes de origen desconocido.
- Segmentar impresoras en VLAN y limitar el acceso a los puertos necesarios.
- Cambiar contraseñas por defecto y deshabilitar servicios web expuestos.
- Usar impresión segura (liberación con PIN o tarjeta) en documentos confidenciales.
- Auditar quién administra colas y quién puede cambiar drivers.
- Antes de desechar el equipo, borrar discos y configuración.

No se debe deshabilitar el spooler en todos los equipos como “mitigación” sin analizar el impacto: many aplicaciones y el propio Windows dependen de él para imprimir y previsualizar.

## 10. Diagnóstico de problemas de instalación y cola

| Síntoma | Causa probable | Comprobación | Solución |
|---|---|---|---|
| No aparece la impresora en la red | VLAN, firewall, IP | `Test-NetConnection` puerto 9100 | Corregir red o usar IP |
| “Driver no disponible” | Driver no instalado o arquitectura | `Get-PrinterDriver` | Instalar driver correcto |
| La cola queda en “Error” | Trabajo corrupto o spooler | `Get-PrintJob`, eventos | Eliminar trabajo, reiniciar spooler |
| Imprime caracteres extraños | Driver incorrecto | Comparar modelo y driver | Reemplazar driver |
| No imprime desde una app | Configuración de la app | Probar bloc de notas | Corregir selección de impresora |
| La impresora está “Offline” | SNMP, puerto o equipo apagado | `Test-NetConnection`, panel | Encender, revisar IP o desmarcar offline |
| Varios usuarios no imprimen | Servidor o cola compartida | `Get-Printer -ComputerName` | Reiniciar servicio, revisar permisos |
| La instalación pide admin | Política de drivers | GPO/Intune | Usar despliegue autorizado |
| El puerto 9100 no responde | Servicio RAW deshabilitado | Página web del equipo | Habilitar RAW o usar IPP |
| Error al compartir | Firewall o permisos | `Get-SmbShare`/firewall | Abrir RPC/SMB y permisos |

## 11. Buenas prácticas

- Documentar IP, MAC, modelo, driver y cola de cada impresora.
- Usar nombres de cola descriptivos y estables.
- Centralizar drivers y probarlos en piloto.
- No compartir impresoras desde PCs de usuario para áreas completas.
- Mantener el servidor de impresión con espacio libre y respaldo de configuración.
- Supervisar el servicio Spooler y el espacio en disco.
- Separar la VLAN de impresión del tráfico de usuarios cuando sea posible.
- Revisar trabajos retenidos y políticas de retención.
- Probar la impresión después de cada cambio de driver o firmware.

## 12. Errores que debe evitar un profesional

- Instalar el driver antes de confirmar el modelo exacto.
- Crear una IP fija sin reserva y provocar un conflicto.
- Compartir una impresora USB desde un equipo que se apaga.
- Reiniciar el spooler sin avisar que se perderán los trabajos.
- Borrar `PRINTERS` completo en lugar de su contenido.
- Dejar la cola con `KeepPrintedJobs` activo sin necesidad.
- Abrir todos los puertos a la VLAN de usuarios.
- Usar un driver universal cuando el equipo necesita funciones específicas.
- Ignorar los eventos de PrintService y reinstalar el sistema.

## 13. Ejemplo práctico guiado

**Caso:** la impresora de red `192.168.10.50` no imprime para el área de recepción. El equipo responde a ping, pero la cola queda en error.

1. Confirmar que la impresora enciende y muestra “Ready”.
2. Probar `Test-NetConnection 192.168.10.50 -Port 9100`.
3. Revisar `Get-Printer -Name "PRN-RECEPCION"` y el estado del puerto.
4. Revisar `Get-PrintJob` y eliminar el trabajo bloqueado.
5. Reiniciar el spooler si la cola no avanza.
6. Imprimir una página de prueba desde el panel de la impresora.
7. Imprimir desde el bloc de notas y desde Word.
8. Revisar el evento de PrintService si persiste.
9. Documentar la causa y la acción.

**Resultado esperado:** identificar si el problema es de red, cola, driver o aplicación; no reinstalar todo sin evidencia.

## 14. Preguntas de repaso

1. ¿Cuál es el recorrido de un trabajo de impresión?
2. ¿Qué diferencia hay entre PCL, PostScript y un driver universal?
3. ¿Qué puerto se usa habitualmente para impresión RAW?
4. ¿Cómo se comprueba que una impresora de red responde?
5. ¿Qué hace `Add-PrinterPort` y qué hace `Add-Printer`?
6. ¿Dónde se almacenan los trabajos del spooler?
7. ¿Qué precaución se toma antes de limpiar la cola?
8. ¿Qué es PrintNightmare y cómo se mitiga?
9. ¿Cuándo conviene un servidor de impresión?
10. ¿Cómo se despliega una impresora por GPO?

## 15. Referencias

- [Administración de impresión en Windows](https://learn.microsoft.com/en-us/troubleshoot/windows-server/printing/printing-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Print Management PowerShell](https://learn.microsoft.com/powershell/module/printmanagement/) — Documentación oficial. Consultado: 2026-12-11.
- [Get-Printer](https://learn.microsoft.com/powershell/module/printmanagement/get-printer) — Documentación oficial. Consultado: 2026-12-11.
- [Add-Printer](https://learn.microsoft.com/powershell/module/printmanagement/add-printer) — Documentación oficial. Consultado: 2026-12-11.
- [Add-PrinterPort](https://learn.microsoft.com/powershell/module/printmanagement/add-printerport) — Documentación oficial. Consultado: 2026-12-11.
- [Set-Printer](https://learn.microsoft.com/powershell/module/printmanagement/set-printer) — Documentación oficial. Consultado: 2026-12-11.
- [Get-PrinterDriver](https://learn.microsoft.com/powershell/module/printmanagement/get-printerdriver) — Documentación oficial. Consultado: 2026-12-11.
- [Get-PrintJob](https://learn.microsoft.com/powershell/module/printmanagement/get-printjob) — Documentación oficial. Consultado: 2026-12-11.
- [Remove-PrintJob](https://learn.microsoft.com/powershell/module/printmanagement/remove-printjob) — Documentación oficial. Consultado: 2026-12-11.
- [Print Spooler](https://learn.microsoft.com/windows/win32/printdocs/print-spooler) — Documentación oficial. Consultado: 2026-12-11.
- [PrintNightmare (CVE-2021-34527)](https://msrc.microsoft.com/update-guide/vulnerability/CVE-2021-34527) — Documentación oficial. Consultado: 2026-12-11.
- [Solución de problemas de impresión en Windows Server](https://learn.microsoft.com/en-us/troubleshoot/windows-server/printing/troubleshoot-printing-and-best-practices) — Documentación oficial. Consultado: 2026-12-11.
