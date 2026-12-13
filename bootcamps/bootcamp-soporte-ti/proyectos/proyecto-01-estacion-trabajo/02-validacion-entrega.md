# 02 — Validación y entrega de la estación de trabajo

Una estación "instalada" no es una estación "aceptada". Este documento define cómo demostrar que el equipo de Lucía Ramírez cumple el estándar, cómo registrar las evidencias y cómo formalizar la entrega. La validación se ejecuta con la cuenta real de la usuaria y con el equipo conectado a la red corporativa.

## 1. Objetivo y alcance

**Objetivo:** verificar de extremo a extremo que la estación es productiva, segura y administrable antes de la entrega.

**Alcance:**

- Pruebas funcionales de hardware, sistema, red, dominio, correo, impresión, archivos y aplicaciones.
- Pruebas de seguridad: BitLocker, Defender, firewall, UAC y mínimo privilegio.
- Pruebas de administración: GPO, inventario, soporte remoto y actualizaciones.
- Evidencias, acta y seguimiento posterior a la entrega.

**Fuera de alcance:** pruebas de carga, auditoría de código de aplicaciones de terceros y certificación formal de seguridad.

## 2. Condiciones previas

| Condición | Verificación |
|---|---|
| Ticket de alta aprobado | Número de ticket y aprobador registrados |
| Equipo unido a `andes.local` | `Get-ComputerInfo` muestra el dominio |
| Usuaria con cuenta habilitada | Inicio de sesión exitoso |
| Red corporativa disponible | `Test-NetConnection SRV-DC01 -Port 389` |
| Correo y licencias asignados | Outlook y portal M365 operativos |
| Carpeta de evidencias creada | `C:\Soporte\WS-VENTAS-01\Capturas` |

Si alguna condición falta, la validación se detiene y se registra el bloqueo. No se prueba parcialmente y se firma como si estuviera completo.

## 3. Matriz de pruebas de aceptación

| N.º | Prueba | Procedimiento | Resultado esperado | Evidencia |
|---|---|---|---|---|
| 01 | Arranque UEFI | Firmware y `Confirm-SecureBootUEFI` | `True`, sin errores | Captura |
| 02 | Versión de Windows | `winver` y `Get-ComputerInfo` | Windows 11 Pro 24H2, build vigente | Captura |
| 03 | Hardware reconocido | Administrador de dispositivos y `Get-PnpDevice` | Sin dispositivos con error | Captura |
| 04 | Actualizaciones | Windows Update | Sin actualizaciones críticas pendientes | Captura |
| 05 | Inicio de sesión | Login con `ANDES\lramirez` | Perfil creado, sin errores | Captura |
| 06 | Dominio y confianza | `nltest /dsgetdc:andes.local` | DC localizado, relación segura | Captura |
| 07 | Red y DNS | `Resolve-DnsName andes.local` | Resolución correcta | Captura |
| 08 | Internet | Navegación a portal M365 | Acceso con autenticación | Captura |
| 09 | Correo | Enviar y recibir desde Outlook | Mensaje entregado en ambos sentidos | Captura |
| 10 | Teams | Inicio de sesión y reunión de prueba | Audio y video operativos | Captura |
| 11 | Impresora | Página de prueba en `PRN-Ventas` | Impresión física correcta | Foto o escaneo |
| 12 | Archivos | Abrir, crear y guardar en `\\SRV-FS01\Ventas` | Permisos correctos | Captura |
| 13 | ERP | Inicio de sesión y consulta de prueba | Datos y módulos accesibles | Captura |
| 14 | VPN | Conexión y acceso a recurso interno | Túnel establecido | Captura |
| 15 | BitLocker | `Get-BitLockerVolume` | `VolumeStatus = FullyEncrypted` | Captura + clave en AD |
| 16 | Defender | `Get-MpComputerStatus` | Tiempo real activo, firmas vigentes | Captura |
| 17 | Firewall | `Get-NetFirewallProfile` | Tres perfiles activos | Captura |
| 18 | Mínimo privilegio | `Get-LocalGroupMember -SID S-1-5-32-544` | Usuaria no es administradora | Captura |
| 19 | GPO | `gpresult /r` | GPO de baseline aplicadas | Reporte HTML |
| 20 | Inventario | GLPI y CSV local | Activo con serie y MAC | Captura |
| 21 | Soporte remoto | Quick Assist o herramienta corporativa | Sesión autorizada funciona | Captura |
| 22 | Recuperación | `reagentc /info` | WinRE habilitado | Captura |

## 4. Procedimiento de validación

### 4.1 Preparar la sesión de pruebas

```powershell
# Crear carpeta de evidencias
$evidencias = "C:\Soporte\WS-VENTAS-01\Evidencias"
New-Item -ItemType Directory -Path $evidencias -Force | Out-Null

# Registrar contexto de la prueba
$contexto = [pscustomobject]@{
  Equipo      = $env:COMPUTERNAME
  Usuario     = $env:USERNAME
  Dominio     = (Get-CimInstance Win32_ComputerSystem).Domain
  Fecha       = (Get-Date).ToString("yyyy-MM-dd HH:mm")
  Ticket      = "INC-2026-0142"
  Tecnico     = "Soporte N1"
}
$contexto | Format-List
$contexto | Export-Csv "$evidencias\contexto.csv" -NoTypeInformation -Encoding UTF8
```

### 4.2 Pruebas de sistema y hardware

```powershell
Get-ComputerInfo | Select-Object CsName, CsDomain, OsName, OsVersion, OsBuildNumber, BiosFirmwareType
Get-Tpm | Select-Object TpmPresent, TpmReady, TpmEnabled, TpmActivated
Confirm-SecureBootUEFI
Get-PnpDevice -Status Error | Select-Object FriendlyName, Status, Class
Get-PhysicalDisk | Select-Object FriendlyName, MediaType, Size, HealthStatus
```

Criterio: firmware UEFI, TPM listo, Secure Boot `True`, cero dispositivos en error y disco `Healthy`.

### 4.3 Pruebas de red y dominio

```powershell
Get-NetIPConfiguration | Select-Object InterfaceAlias, IPv4Address, IPv4DefaultGateway, DNSServer
Resolve-DnsName andes.local -Type A
Resolve-DnsName srv-fs01.andes.local -Type A
Test-NetConnection -ComputerName 192.168.10.10 -Port 389
Test-NetConnection -ComputerName 192.168.10.11 -Port 445
nltest /dsgetdc:andes.local
gpupdate /force
gpresult /h "$evidencias\gpresult.html"
```

Criterio: dirección en `192.168.10.0/24`, DNS `192.168.10.10`, resolución de nombres correcta, puertos LDAP y SMB accesibles, DC localizado y GPO aplicadas.

### 4.4 Pruebas de correo y colaboración

1. Abrir Outlook y confirmar que no solicita credenciales de forma repetida.
2. Enviar un correo a la cuenta de soporte con asunto `Prueba de alta WS-VENTAS-01`.
3. Responder desde soporte y confirmar recepción en la bandeja de la usuaria.
4. Abrir el calendario y crear una reunión de prueba de 15 minutos.
5. Iniciar Teams, unirse a una reunión de prueba y verificar audio, video y uso compartido.
6. Abrir OneDrive y confirmar que la sincronización está activa.

```powershell
Resolve-DnsName autodiscover.andes.local -ErrorAction SilentlyContinue
Test-NetConnection autodiscover.andes.local -Port 443
Get-Process outlook, teams, OneDrive -ErrorAction SilentlyContinue |
  Select-Object ProcessName, Id, StartTime
```

### 4.5 Pruebas de impresión y archivos

```powershell
Get-Printer | Where-Object Name -like "*PRN-Ventas*" |
  Select-Object Name, DriverName, PortName, PrinterStatus
rundll32 printui.dll,PrintUIEntry /k /n "\\SRV-FS01\PRN-Ventas"

Test-Path "\\SRV-FS01\Ventas"
New-Item -Path "\\SRV-FS01\Ventas\_prueba_alta.txt" -ItemType File -Force
Set-Content -Path "\\SRV-FS01\Ventas\_prueba_alta.txt" -Value "Prueba de escritura - WS-VENTAS-01"
Get-Content "\\SRV-FS01\Ventas\_prueba_alta.txt"
Remove-Item "\\SRV-FS01\Ventas\_prueba_alta.txt" -Force
```

Criterio: la página de prueba se imprime, la carpeta es accesible y la usuaria puede crear y borrar su archivo de prueba. Si no puede escribir, revisar permisos de share y NTFS antes de firmar.

### 4.6 Pruebas de seguridad

```powershell
Get-BitLockerVolume -MountPoint "C:" |
  Select-Object MountPoint, VolumeStatus, ProtectionStatus, EncryptionPercentage
Get-MpComputerStatus |
  Select-Object RealTimeProtectionEnabled, AntivirusSignatureLastUpdated, QuickScanEndTime
Get-NetFirewallProfile | Select-Object Name, Enabled
Get-LocalGroupMember -SID S-1-5-32-544 | Select-Object Name, PrincipalSource
```

Criterio: BitLocker completamente cifrado, clave de recuperación visible en AD, Defender activo con firmas del día, firewall activo en los tres perfiles y usuaria fuera del grupo de administradores.

Comprobar la clave en Active Directory:

```powershell
Get-ADComputer -Identity "WS-VENTAS-01" -Properties msFVE-RecoveryInformation |
  Select-Object Name, DistinguishedName, msFVE-RecoveryInformation
```

### 4.7 Pruebas de aplicaciones

| Aplicación | Prueba | Criterio |
|---|---|---|
| Microsoft Word | Crear y guardar un documento | Guarda sin errores |
| Excel | Abrir plantilla corporativa | Fórmulas y macros permitidas |
| Outlook | Enviar y recibir | Mensajes entregados |
| Teams | Reunión y chat | Audio, video y chat |
| ERP | Iniciar sesión y consultar | Datos correctos y sin errores |
| VPN | Conectar y acceder a recurso | Túnel activo y recurso accesible |
| Lector PDF | Abrir contrato de prueba | Renderiza y permite buscar |
| 7-Zip | Comprimir y extraer | Integridad correcta |

Registrar versión y resultado de cada aplicación. Si una aplicación falla, no se marca la prueba como aprobada con una nota genérica: se documenta el error, el mensaje y el ticket de escalamiento.

### 4.8 Pruebas de administración

```powershell
# Estado de GPO y política aplicada
gpresult /r
Get-ComputerInfo | Select-Object CsDomain, CsDomainRole

# Inventario local
Get-CimInstance Win32_BIOS | Select-Object SerialNumber
Get-NetAdapter | Where-Object Status -eq "Up" | Select-Object Name, MacAddress

# Agente de inventario
Get-Service -Name "glpi-agent" -ErrorAction SilentlyContinue | Select-Object Status, StartType
```

Criterio: el equipo aparece en la OU correcta, las GPO de baseline están aplicadas, el inventario lo reporta y el agente está en ejecución.

## 5. Evidencias

Cada prueba debe tener evidencia verificable. No se aceptan capturas genéricas sin contexto.

| Evidencia | Formato | Nombre sugerido |
|---|---|---|
| Versión de Windows | PNG | `01-winver.png` |
| Estado de BitLocker | PNG | `02-bitlocker.png` |
| Defender y firewall | PNG | `03-seguridad.png` |
| Dominio y GPO | HTML | `04-gpresult.html` |
| Impresión | PDF o foto | `05-impresion.pdf` |
| Correo enviado y recibido | PNG | `06-correo.png` |
| Carpeta compartida | PNG | `07-archivos.png` |
| Inventario | CSV | `08-inventario.csv` |
| Acta firmada | PDF | `09-acta-entrega.pdf` |

```powershell
# Comprimir evidencias para adjuntar al ticket
Compress-Archive -Path "$evidencias\*" -DestinationPath "C:\Soporte\WS-VENTAS-01\evidencias-WS-VENTAS-01.zip" -Force
Get-FileHash "C:\Soporte\WS-VENTAS-01\evidencias-WS-VENTAS-01.zip" -Algorithm SHA256
```

El hash permite demostrar que el paquete no cambió después de la entrega. Se registra en el ticket.

## 6. Acta de entrega

### 6.1 Datos del acta

| Campo | Valor |
|---|---|
| Empresa | Andes Soluciones S.A.C. |
| Sede | Lima |
| Fecha de entrega | 2026-12-14 |
| Ticket | INC-2026-0142 |
| Usuaria | Lucía Ramírez |
| Área | Ventas |
| Usuario de red | `ANDES\lramirez` |
| Equipo | HP ProBook 450 G10 |
| Código de activo | WS-LIM-0142 |
| Número de serie | Completar con la lectura de BIOS |
| Sistema operativo | Windows 11 Pro 24H2 |
| Memoria y disco | 16 GB RAM, SSD 512 GB |
| Accesorios | Cargador USB-C, maletín, mouse inalámbrico |
| Software | Microsoft 365, Edge, 7-Zip, lector PDF, ERP, VPN, GLPI Agent |
| Seguridad | BitLocker activo, Defender activo, firewall activo |
| Correo | `lramirez@andes.local` |
| Impresora | `\\SRV-FS01\PRN-Ventas` |
| Carpeta de área | `\\SRV-FS01\Ventas` |

### 6.2 Declaraciones

La usuaria declara haber recibido el equipo y los accesorios en buen estado, haber verificado el inicio de sesión, el correo, la impresora y el acceso a la carpeta del área, y haber recibido la inducción de uso seguro.

La usuaria se compromete a:

1. No instalar software no autorizado.
2. No compartir su contraseña ni su clave de BitLocker.
3. Bloquear la sesión al ausentarse del puesto.
4. Reportar pérdida, robo o comportamiento extraño de inmediato.
5. Usar el correo y los servicios corporativos conforme a la política de la empresa.
6. Devolver el equipo y los accesorios al finalizar la relación laboral.

### 6.3 Firmas

| Rol | Nombre | Firma | Fecha |
|---|---|---|---|
| Usuaria | Lucía Ramírez | | |
| Técnico de soporte | | | |
| Jefatura de Ventas | | | |
| TI / Seguridad | | | |

El acta se archiva en el expediente del activo y se adjunta al ticket. Si la firma es digital, se conserva el PDF firmado y el hash.

## 7. Inducción a la usuaria

La entrega incluye una explicación breve y práctica:

1. Cómo iniciar sesión con su cuenta de dominio y qué hacer si se bloquea.
2. Cómo bloquear la sesión con `Win + L`.
3. Cómo usar OneDrive y dónde guardar los documentos de trabajo.
4. Cómo conectarse a la VPN fuera de la oficina.
5. Cómo imprimir en la impresora del área.
6. Cómo abrir un ticket en la mesa de ayuda y qué datos incluir.
7. Cómo reportar un correo sospechoso.
8. A quién contactar ante pérdida o robo del equipo.

Se registra la inducción en el acta y se entrega una tarjeta con el contacto de soporte y el procedimiento para abrir tickets.

## 8. Seguimiento posterior

| Momento | Acción | Responsable |
|---|---|---|
| Día 1 | Confirmar que la usuaria trabaja sin bloqueos | Soporte N1 |
| Día 3 | Revisar eventos de seguridad y estado de BitLocker | Soporte N2 |
| Día 7 | Encuesta breve de satisfacción y cierre del ticket | Mesa de ayuda |
| Día 30 | Revisar parches, inventario y uso de licencias | Administración de endpoints |
| Trimestral | Auditar BitLocker, Defender y software instalado | Seguridad |

Si la usuaria reporta lentitud, revisar el consumo de recursos, el estado del disco, los perfiles móviles y el análisis inicial de Defender. No se aplica una "optimización" no documentada.

## 9. Problemas encontrados y tratamiento

| Situación | Tratamiento | Registro |
|---|---|---|
| La impresora no se instala por GPO | Instalación manual con `Add-Printer` y ticket a infraestructura | Ticket de impresión |
| Outlook pide credenciales | Revisar hora, DNS y perfil; recrear perfil si persiste | Ticket de correo |
| BitLocker no respalda la clave | Verificar GPO y esquema de AD; respaldar manualmente | Ticket de seguridad |
| Una aplicación requiere privilegios | Evaluar excepción, documentar y aprobar | Registro de excepciones |
| El equipo no aplica GPO | Revisar OU, DNS y `gpresult`; mover si corresponde | Ticket de directorio |
| Falla el USB o el medio | Recrear el medio y repetir la instalación | Registro de instalación |

Ningún problema se oculta para "cerrar rápido". Una desviación documentada es aceptable; una desviación oculta es un incidente futuro.

## 10. Criterios de cierre

La entrega se considera cerrada cuando:

1. Las 22 pruebas de la matriz están aprobadas o tienen una excepción aprobada.
2. Las evidencias están completas y adjuntas al ticket.
3. El acta está firmada por las partes.
4. El activo está inventariado y asociado a la usuaria.
5. La clave de BitLocker está respaldada y verificada.
6. La usuaria completó la inducción.
7. El ticket queda cerrado con resumen, evidencias y fecha.

## 11. Resultados esperados

Al finalizar el proyecto, el estudiante debe poder demostrar:

- Una estación productiva con Windows 11 Pro, dominio, correo, impresora, archivos y aplicaciones.
- Un endpoint cifrado, protegido y con mínimo privilegio.
- Un paquete de evidencias reproducible y un acta de entrega profesional.
- Capacidad de diagnosticar y resolver las fallas más comunes del alta de equipos.
- Trazabilidad completa entre ticket, activo, usuario y documentación.

## 12. Referencias

- [Windows 11: requisitos](https://learn.microsoft.com/windows/whats-new/windows-11-requirements) — Microsoft Learn. Consultado: 2026-12-11.
- [BitLocker](https://learn.microsoft.com/windows/security/operating-system-security/data-protection/bitlocker/) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-MpComputerStatus](https://learn.microsoft.com/powershell/module/defender/get-mpcomputerstatus) — Microsoft Learn. Consultado: 2026-12-11.
- [gpresult](https://learn.microsoft.com/windows-server/administration/windows-commands/gpresult) — Microsoft Learn. Consultado: 2026-12-11.
- [Add-Printer](https://learn.microsoft.com/powershell/module/printmanagement/add-printer) — Microsoft Learn. Consultado: 2026-12-11.
- [Windows LAPS](https://learn.microsoft.com/windows-server/identity/laps/laps-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [GLPI](https://glpi-project.org/documentation/) — Documentación oficial. Consultado: 2026-12-11.

## 13. Documento anterior

Volver a la [implementación](01-implementacion.md) o al [README del proyecto](README.md).
