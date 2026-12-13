# Laboratorio 10 — Impresoras de red, colas y digitalización

## 1. Objetivo

Instalar y administrar una impresora de red en un entorno Windows, compartirla desde un servidor de impresión, operar la cola y el servicio Print Spooler, diagnosticar defectos de impresión y configurar el escaneo a carpeta con permisos seguros. El laboratorio se completa con un inventario de periféricos y tres incidencias documentadas.

## 2. Escenario empresarial

Andes Soluciones S.A.C. tiene 80 usuarios en dos sedes. En la sede principal, el área de Recepción necesita una multifuncional de red en `192.168.10.50`, compartida como `\\SRV-PRINT01\Recepcion`. Contabilidad imprime en una láser departamental. Almacén usa una térmica para etiquetas. El área de TI debe dejar evidencia de instalación, permisos, pruebas y diagnóstico.

Datos de referencia:

| Elemento | Valor |
|---|---|
| Empresa | Andes Soluciones S.A.C. |
| Dominio | `andes.local` |
| Red principal | `192.168.10.0/24` |
| Puerta de enlace | `192.168.10.1` |
| Servidor de impresión | `SRV-PRINT01` |
| Impresora de red | `192.168.10.50` |
| Cola compartida | `\\SRV-PRINT01\Recepcion` |
| Servidor de archivos | `SRV-FS01` |
| Carpeta de escaneo | `\\SRV-FS01\Escaneos` |
| Cliente | Windows 11 24H2 |

## 3. Requisitos

### 3.1 Hardware y software

- Dos máquinas virtuales o equipos: Windows Server 2022/2025 y Windows 11.
- Impresora de red física o un dispositivo de laboratorio con IP configurable.
- Si no hay impresora física, usar **Microsoft Print to PDF** para las prácticas de cola y documentar la limitación; no se simulan atascos ni calidad con hardware inexistente.
- Switch o red virtual que permita comunicación entre cliente, servidor e impresora.
- PowerShell 7 o Windows PowerShell 5.1.
- Navegador para la página web de la impresora.

### 3.2 Accesos

- Cuenta de administrador local en el cliente.
- Cuenta con permisos de administración en `SRV-PRINT01`.
- Acceso a la configuración web de la impresora.
- Cuenta de dominio `ANDES\svc-escaneo` para el recurso de escaneo.
- Autorización para cambiar la IP y la contraseña de administración de la impresora.

### 3.3 Seguridad

- No usar la impresora de producción sin autorización.
- No abrir puertos a Internet.
- No usar cuentas de administrador para escaneo.
- Documentar cualquier cambio de IP, contraseña o firmware.
- Al finalizar, restaurar la configuración si el equipo es compartido.

## 4. Topología

```mermaid
flowchart TB
  subgraph LAN["LAN 192.168.10.0/24"]
    SRV["SRV-PRINT01<br/>Servidor de impresión"]
    FS["SRV-FS01<br/>Archivos"]
    PC["Windows 11<br/>Cliente"]
    PRN["Multifuncional<br/>192.168.10.50"]
  end
  PC -->|"SMB / RPC"| SRV
  SRV -->|"TCP 9100"| PRN
  PC -->|"TCP 9100"| PRN
  PRN -->|"SMB 445"| FS
  PC -->|"SMB 445"| FS
```

## 5. Preparación

1. Crear la carpeta de evidencias `C:\Lab-Impresion`.
2. Crear la bitácora `bitacora.md`.
3. Anotar el estado inicial de las impresoras del cliente.
4. Confirmar la dirección, máscara y puerta de enlace del cliente.
5. Verificar que el cliente y el servidor se ven por red.

```powershell
New-Item -Path "C:\Lab-Impresion" -ItemType Directory -Force
Get-Printer | Export-Csv "C:\Lab-Impresion\impresoras-inicial.csv" -NoTypeInformation
Get-PrinterDriver | Export-Csv "C:\Lab-Impresion\drivers-inicial.csv" -NoTypeInformation
Get-NetIPAddress -AddressFamily IPv4 | Select-Object InterfaceAlias, IPAddress, PrefixLength
```

## 6. Tarea 1 — Configurar la impresora de red

**Objetivo:** dejar la multifuncional con IP `192.168.10.50`, nombre `PRN-RECEPCION` y servicios mínimos.

1. Conectar la impresora a la red y localizar su IP actual en el panel.
2. Abrir la página web de administración (`https://<IP>` o `http://<IP>`).
3. Iniciar sesión con la contraseña de administración; si es la de fábrica, cambiarla por una robusta.
4. Configurar IP fija `192.168.10.50`, máscara `255.255.255.0`, gateway `192.168.10.1`.
5. Configurar el nombre `PRN-RECEPCION` y la ubicación “Recepción - piso 1”.
6. Configurar NTP si está disponible.
7. Deshabilitar servicios que no se usen: FTP, Telnet, descubrimiento público, Wi-Fi Direct abierto.
8. Guardar y reiniciar la interfaz de red.
9. Verificar desde el cliente:

```powershell
Test-NetConnection -ComputerName 192.168.10.50 -Port 9100
Test-NetConnection -ComputerName 192.168.10.50 -Port 443
Get-NetNeighbor -IPAddress 192.168.10.50
```

**Criterio de aceptación:** el puerto 9100 responde y la página de administración abre por HTTPS. Si no responde, revisar VLAN, cable, IP duplicada y firewall antes de continuar.

## 7. Tarea 2 — Instalar la impresora en el cliente

**Objetivo:** crear el puerto y la cola con PowerShell, y imprimir una página de prueba.

```powershell
$IP = "192.168.10.50"
$Puerto = "IP_$IP"
$Nombre = "PRN-RECEPCION"
$Driver = "HP Universal Printing PCL 6"   # Reemplazar por el driver real instalado

if (-not (Get-PrinterDriver -Name $Driver -ErrorAction SilentlyContinue)) {
    throw "El driver '$Driver' no está instalado. Instalarlo desde el paquete oficial."
}

if (-not (Get-PrinterPort -Name $Puerto -ErrorAction SilentlyContinue)) {
    Add-PrinterPort -Name $Puerto -PrinterHostAddress $IP -PortNumber 9100
}

if (-not (Get-Printer -Name $Nombre -ErrorAction SilentlyContinue)) {
    Add-Printer -Name $Nombre -DriverName $Driver -PortName $Puerto `
        -Location "Recepción - piso 1" -Comment "Multifuncional de recepción"
}

Set-PrintConfiguration -PrinterName $Nombre -PaperSize A4 -DuplexingMode TwoSidedLongEdge -Color $false
```

Verificación:

```powershell
Get-Printer -Name $Nombre |
    Select-Object Name, DriverName, PortName, PrinterStatus, Shared
Get-PrinterPort -Name $Puerto |
    Select-Object Name, PrinterHostAddress, PortNumber
Get-PrintConfiguration -PrinterName $Nombre |
    Select-Object PaperSize, DuplexingMode, Color
```

**Prueba:** imprimir una página desde el Bloc de notas y otra desde el navegador. Confirmar que la cola se vacía y que la impresora entrega las hojas.

## 8. Tarea 3 — Compartir desde el servidor de impresión

**Objetivo:** publicar la cola como `\\SRV-PRINT01\Recepcion` y permitir el acceso al grupo de Recepción.

En `SRV-PRINT01`:

```powershell
# Crear puerto y cola en el servidor
Add-PrinterPort -Name "IP_192.168.10.50" -PrinterHostAddress "192.168.10.50" -PortNumber 9100

Add-Printer -Name "Recepcion" `
    -DriverName "HP Universal Printing PCL 6" `
    -PortName "IP_192.168.10.50" `
    -Location "Recepción - piso 1" `
    -Comment "Multifuncional compartida"

Set-Printer -Name "Recepcion" -Shared $true -ShareName "Recepcion" -Published $true
```

1. Abrir **Print Management → Impresoras → Recepcion → Propiedades → Seguridad**.
2. Quitar `Everyone` si tiene control total.
3. Agregar `ANDES\GG-Recepcion` con **Print**.
4. Agregar `ANDES\GG-Soporte-TI` con **Manage printers** solo si corresponde.
5. Verificar desde el cliente:

```powershell
Get-Printer -ComputerName "SRV-PRINT01" |
    Select-Object Name, Shared, ShareName
```

6. Conectar la cola compartida en el cliente:

```powershell
Add-Printer -ConnectionName "\\SRV-PRINT01\Recepcion"
Get-Printer -Name "Recepcion en SRV-PRINT01"
```

**Criterio de aceptación:** el cliente imprime por la cola compartida y un usuario sin permiso no puede administrarla.

## 9. Tarea 4 — Operar la cola y el spooler

**Objetivo:** observar trabajos, pausar, reanudar, eliminar y reiniciar el servicio.

1. Pausar la impresora:

```powershell
Suspend-Printer -Name "PRN-RECEPCION"
```

2. Enviar tres documentos de prueba.
3. Revisar la cola:

```powershell
Get-PrintJob -PrinterName "PRN-RECEPCION" |
    Select-Object Id, DocumentName, UserName, JobStatus, Size, SubmittedTime
```

4. Eliminar un trabajo concreto:

```powershell
Remove-PrintJob -PrinterName "PRN-RECEPCION" -ID 2
```

5. Reanudar:

```powershell
Resume-Printer -Name "PRN-RECEPCION"
```

6. Reiniciar el spooler en una ventana controlada:

```powershell
Get-Service -Name Spooler | Select-Object Name, Status, StartType
Restart-Service -Name Spooler -Force
Get-Service -Name Spooler
```

7. Revisar eventos:

```powershell
Get-WinEvent -LogName "Microsoft-Windows-PrintService/Admin" -MaxEvents 20 |
    Select-Object TimeCreated, Id, LevelDisplayName, Message
```

**Criterio de aceptación:** los trabajos se identifican por usuario y documento, la cola se reanuda y el servicio queda en `Running`.

## 10. Tarea 5 — Simular una cola bloqueada

**Objetivo:** aplicar el procedimiento de recuperación sin destruir configuración.

1. Detener el spooler.
2. Crear un archivo de prueba en la carpeta de spool (solo en el equipo de laboratorio).
3. Intentar imprimir y observar el estado.
4. Detener el servicio, revisar la carpeta, eliminar el contenido con autorización y reiniciar.
5. Verificar que la configuración de impresoras se conserva.

```powershell
Stop-Service -Name Spooler -Force
Get-ChildItem "C:\Windows\System32\spool\PRINTERS" |
    Select-Object Name, Length, LastWriteTime

# ADVERTENCIA: elimina todos los trabajos pendientes
Remove-Item "C:\Windows\System32\spool\PRINTERS\*" -Force -Recurse
Start-Service -Name Spooler
Get-Printer | Select-Object Name, PrinterStatus
```

**Criterio de aceptación:** el servicio inicia, las colas siguen existiendo y una impresión nueva funciona. Documentar que se perdieron los trabajos pendientes.

## 11. Tarea 6 — Diagnóstico de calidad

**Objetivo:** relacionar un defecto con su causa probable.

1. Imprimir la página de estado interno de la impresora.
2. Imprimir una página de prueba desde Windows.
3. Comparar ambas salidas.
4. Elegir un defecto de la tabla de la lección 03 (líneas, manchas, tóner que se borra).
5. Documentar: síntoma, muestra, causa probable, comprobación y acción.
6. Si el defecto aparece en la página interna, revisar consumibles y mecánica.
7. Si solo aparece en Windows, revisar driver, color y tipo de papel.
8. Tomar una captura de la muestra y adjuntarla al ticket.

**Criterio de aceptación:** la conclusión distingue claramente entre un problema del motor de impresión y uno del flujo de Windows.

## 12. Tarea 7 — Escaneo a carpeta

**Objetivo:** digitalizar a `\\SRV-FS01\Escaneos` con una cuenta de servicio de mínimo privilegio.

En `SRV-FS01`:

```powershell
New-Item -Path "D:\Escaneos" -ItemType Directory -Force
New-SmbShare -Name "Escaneos" -Path "D:\Escaneos" -FullAccess "ANDES\svc-escaneo"
icacls "D:\Escaneos" /grant "ANDES\svc-escaneo:(OI)(CI)M"
Get-SmbShareAccess -Name "Escaneos"
```

En el cliente:

```powershell
Test-Path "\\SRV-FS01\Escaneos"
Test-NetConnection -ComputerName "SRV-FS01" -Port 445
```

En la impresora:

1. Abrir la configuración de escaneo a carpeta.
2. Crear un destino SMB:
   - Nombre: `Escaneos Recepcion`.
   - Servidor: `SRV-FS01`.
   - Ruta: `Escaneos`.
   - Usuario: `ANDES\svc-escaneo`.
   - Contraseña: la de la cuenta de servicio.
3. Probar la conexión desde el panel.
4. Escanear una hoja a PDF y confirmar que aparece en la carpeta.
5. Revisar que el archivo tenga nombre, fecha y permisos correctos.
6. Probar un escaneo dúplex desde el ADF.

**Criterio de aceptación:** el archivo llega a la carpeta, la cuenta no es administradora y un usuario sin permiso no puede escribir en el recurso.

## 13. Tarea 8 — Escaneo a correo (opcional y controlado)

**Objetivo:** configurar el envío a correo solo si el tenant y el equipo lo permiten.

1. Confirmar con el instructor si existe una cuenta dedicada y una política que permita SMTP AUTH.
2. Verificar conectividad al puerto 587.
3. Configurar servidor, puerto, STARTTLS, remitente y autenticación.
4. Enviar un escaneo a una cuenta de prueba.
5. Revisar el mensaje recibido y los encabezados.
6. Si falla, revisar autenticación, TLS, tamaño y reglas del tenant.

```powershell
Connect-ExchangeOnline -UserPrincipalName admin@andes.com.pe
Get-CASMailbox -Identity "escaneo@andes.com.pe" |
    Select-Object DisplayName, SmtpClientAuthenticationDisabled
Test-NetConnection -ComputerName smtp.office365.com -Port 587
```

**Regla de seguridad:** no se habilita SMTP AUTH para toda la organización ni se desactiva MFA de una cuenta para que el escáner funcione. Si el equipo no soporta el método exigido, se documenta la limitación y se usa un relay interno o un servicio aprobado. Si no hay cuenta ni autorización, la tarea se entrega como procedimiento documentado, sin marcar una prueba que no se realizó.

## 14. Tarea 9 — Inventario de periféricos

**Objetivo:** identificar dispositivos conectados y detectar errores.

```powershell
Get-PnpDevice -Status Error |
    Select-Object Class, FriendlyName, Status, InstanceId
Get-PnpDevice -Class Monitor |
    Select-Object FriendlyName, Status, InstanceId
Get-CimInstance Win32_PnPEntity |
    Where-Object { $_.ConfigManagerErrorCode -ne 0 } |
    Select-Object Name, DeviceID, ConfigManagerErrorCode
```

1. Conectar un monitor al dock y verificar la señal.
2. Probar un teclado, un ratón y unos auriculares.
3. Revisar la cámara en Teams o en la aplicación de cámara.
4. Documentar modelo, puerto, driver y estado.
5. Si hay un dispositivo con error, anotar el código y la acción.

**Criterio de aceptación:** el inventario incluye al menos cinco periféricos y un dispositivo con estado verificado.

## 15. Tarea 10 — Tres incidencias documentadas

Resolver y documentar:

1. **Atasco simulado o real:** identificar zona, retirar papel, verificar sensor y probar.
2. **Cola bloqueada:** identificar el trabajo, eliminarlo, reiniciar el spooler y validar.
3. **Escaneo denegado:** reproducir un error de permisos, corregir la cuenta o el recurso y verificar.

Cada ticket debe incluir: título, severidad, usuario, equipo, síntomas, alcance, hipótesis, comandos, salida, solución, verificación y evidencia.

## 16. Resultados esperados

| Tarea | Evidencia | Criterio |
|---|---|---|
| Red | `Test-NetConnection` 9100 | Puerto abierto |
| Instalación | `Get-Printer`, `Get-PrinterPort` | Cola y puerto correctos |
| Servidor | `Get-Printer -ComputerName` | Cola compartida |
| Cola | `Get-PrintJob`, `Remove-PrintJob` | Trabajos gestionados |
| Spooler | `Get-Service Spooler` | Servicio en ejecución |
| Calidad | Muestra y ticket | Causa identificada |
| Escaneo a carpeta | Archivo en `\\SRV-FS01\Escaneos` | Permisos mínimos |
| Escaneo a correo | Correo recibido o limitación documentada | Sin cambios inseguros |
| Periféricos | Inventario PnP | Cinco dispositivos |
| Incidentes | Tres tickets | Evidencia completa |

## 17. Entregables

- `bitacora.md` con fecha, tarea, comandos y resultados.
- `impresoras-inicial.csv`, `drivers-inicial.csv` y el inventario final.
- Capturas de la configuración de red, cola, permisos y escaneo.
- Página de prueba y muestras de calidad.
- Tres tickets de incidencia.
- Script `lab-impresion.ps1` parametrizado para crear puerto y cola.
- Informe final con recomendaciones de mantenimiento y seguridad.

## 18. Limpieza del entorno

1. Guardar todas las evidencias.
2. Eliminar las colas y puertos creados solo para la práctica.
3. Restaurar la IP de la impresora si era compartida y se cambió.
4. Revocar permisos temporales y deshabilitar la cuenta de escaneo si se creó para el laboratorio.
5. Detener y eliminar recursos compartidos de prueba.
6. Restaurar la configuración de red del cliente.
7. Documentar la limpieza y las limitaciones encontradas.

## 19. Seguridad y consideraciones finales

- No conectar impresoras desconocidas a la red corporativa.
- Cambiar contraseñas por defecto y deshabilitar servicios innecesarios.
- Segmentar impresoras y escáneres en una VLAN de dispositivos.
- No habilitar SMBv1 ni acceso invitado para “hacer funcionar” el escaneo.
- Usar cuentas de servicio con permisos mínimos y contraseñas gestionadas.
- No desactivar MFA ni controles de acceso para el escáner.
- Proteger las muestras de impresión y los documentos escaneados.
- Borrar datos de la impresora antes de devolverla o desecharla.

## 20. Referencias

- [Administración de impresión en Windows](https://learn.microsoft.com/en-us/troubleshoot/windows-server/printing/printing-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Print Management PowerShell](https://learn.microsoft.com/powershell/module/printmanagement/) — Documentación oficial. Consultado: 2026-12-11.
- [Add-PrinterPort](https://learn.microsoft.com/powershell/module/printmanagement/add-printerport) — Documentación oficial. Consultado: 2026-12-11.
- [Add-Printer](https://learn.microsoft.com/powershell/module/printmanagement/add-printer) — Documentación oficial. Consultado: 2026-12-11.
- [Set-PrintConfiguration](https://learn.microsoft.com/powershell/module/printmanagement/set-printconfiguration) — Documentación oficial. Consultado: 2026-12-11.
- [Get-PrintJob](https://learn.microsoft.com/powershell/module/printmanagement/get-printjob) — Documentación oficial. Consultado: 2026-12-11.
- [SMB y uso compartido de archivos](https://learn.microsoft.com/windows-server/storage/file-server/file-server-smb-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Autenticación SMTP en Exchange Online](https://learn.microsoft.com/exchange/clients-and-mobile-in-exchange-online/authenticated-client-smtp-submission) — Documentación oficial. Consultado: 2026-12-11.
- [Get-PnpDevice](https://learn.microsoft.com/powershell/module/pnpdevice/get-pnpdevice) — Documentación oficial. Consultado: 2026-12-11.
- [PrintNightmare (CVE-2021-34527)](https://msrc.microsoft.com/update-guide/vulnerability/CVE-2021-34527) — Documentación oficial. Consultado: 2026-12-11.
