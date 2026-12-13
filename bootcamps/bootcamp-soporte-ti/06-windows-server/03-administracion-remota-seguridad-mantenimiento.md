# Lección 03 — Administración remota, seguridad y mantenimiento

## Introducción y objetivos

Un servidor no se administra sentado frente a su consola. En una empresa, el técnico trabaja desde su estación, se conecta por red y ejecuta tareas sin desplazarse a la sala de servidores. Esa comodidad exige controles: una conexión remota mal protegida es una puerta de entrada para un atacante, y un mantenimiento sin respaldo puede convertir una actualización rutinaria en una pérdida de servicio.

Esta lección cubre las herramientas de administración remota de Windows Server, la seguridad básica del servidor, la gestión de usuarios y grupos locales, las actualizaciones, el respaldo y el mantenimiento preventivo. El escenario es **SRV-FS01**, administrado desde una estación de soporte de Andes Soluciones S.A.C.

Al terminar, el estudiante podrá:

- Elegir el método de administración remota adecuado para cada tarea.
- Habilitar y verificar WinRM, PowerShell Remoting y RDP con restricciones de seguridad.
- Instalar y usar RSAT y Windows Admin Center.
- Crear y administrar usuarios y grupos locales con PowerShell.
- Aplicar una línea base de seguridad al servidor.
- Gestionar actualizaciones, respaldos y tareas de mantenimiento.
- Diagnosticar fallos de conectividad remota, rendimiento y actualización.

## 1. Métodos de administración remota

| Método | Protocolo y puerto | Uso principal | Ventaja | Riesgo si se expone |
|---|---|---|---|---|
| Escritorio remoto (RDP) | TCP/UDP 3389 | Sesión gráfica completa | Cómodo para tareas visuales | Alto; no debe publicarse a Internet |
| PowerShell Remoting (WinRM) | TCP 5985 HTTP, 5986 HTTPS | Comandos y scripts remotos | Automatizable y auditable | Medio; requiere autenticación fuerte |
| Server Manager remoto | WinRM | Consola gráfica de roles | Centraliza varios servidores | Depende de WinRM |
| RSAT | WinRM / RPC | MMC de AD, DNS, DHCP, archivos | Herramientas nativas desde el cliente | Requiere estación confiable |
| Windows Admin Center | HTTPS 443 | Administración web moderna | Interfaz unificada y extensions | Alto si se expone sin MFA |
| SMB / CIM | TCP 445 / RPC | Consultas y copia de archivos | Útil para inventario | Debe limitarse a la LAN |
| Consola del hipervisor | Según hipervisor | Recuperación y arranque | Funciona sin red | Acceso físico/lógico crítico |

La regla es usar el método mínimo necesario. Para consultar un servicio, PowerShell Remoting es suficiente. Para una aplicación heredada que solo tiene interfaz gráfica, RDP puede ser la única opción, pero se restringe por red y se registra.

## 2. Requisitos de red y nombres

Antes de configurar administración remota, verificar:

```powershell
Get-NetIPConfiguration
Get-NetConnectionProfile
Resolve-DnsName SRV-FS01
Test-NetConnection SRV-FS01 -Port 5985
Test-NetConnection SRV-FS01 -Port 3389
```

`Get-NetConnectionProfile` indica si la red se clasificó como Dominio, Privada o Pública. El perfil Público aplica reglas de firewall más restrictivas y puede bloquear WinRM o RDP aunque el servicio esté habilitado.

Puertos relevantes:

| Servicio | Puerto | Protocolo |
|---|---|---|
| DNS | 53 | TCP/UDP |
| Kerberos | 88 | TCP/UDP |
| RPC | 135 | TCP |
| SMB | 445 | TCP |
| LDAP | 389 | TCP/UDP |
| LDAPS | 636 | TCP |
| Global Catalog | 3268/3269 | TCP |
| RDP | 3389 | TCP/UDP |
| WinRM HTTP | 5985 | TCP |
| WinRM HTTPS | 5986 | TCP |
| WAC | 443 | TCP |
| NTP | 123 | UDP |

## 3. PowerShell Remoting con WinRM

WinRM es el servicio de administración remota de Windows. PowerShell Remoting lo utiliza para ejecutar comandos en otro equipo. En un dominio, la autenticación es Kerberos; en grupo de trabajo, NTLM o credenciales explícitas, con las limitaciones de seguridad correspondientes.

### Habilitar en el servidor

```powershell
Enable-PSRemoting -Force
Test-WSMan localhost
Get-Service WinRM
```

`Enable-PSRemoting` inicia el servicio, configura el listener, crea las reglas de firewall y establece la configuración básica. En un servidor de producción se revisa qué reglas se crearon y se restringen por subred.

### Probar desde la estación de soporte

```powershell
Test-WSMan SRV-FS01
```

Si responde con `ProtocolVersion`, `ProductVendor` y `ProductVersion`, el listener es accesible. Si falla, revisar firewall, servicio, perfil de red y resolución de nombres.

### Sesión interactiva

```powershell
$cred = Get-Credential "SRV-FS01\soporte"
Enter-PSSession -ComputerName SRV-FS01 -Credential $cred
```

El prompt cambia al nombre del servidor remoto. Dentro se ejecutan comandos como si fueran locales:

```powershell
Get-Service LanmanServer
Get-SmbShare
Get-Volume
exit
```

### Sesión persistente y ejecución por lotes

```powershell
$session = New-PSSession -ComputerName SRV-FS01 -Credential $cred
Invoke-Command -Session $session -ScriptBlock {
    Get-Service -Name LanmanServer |
        Select-Object Name, Status, StartType
}
Copy-Item -Path ".\inventario.ps1" -Destination "C:\Temp\" -ToSession $session
Invoke-Command -Session $session -FilePath "C:\Temp\inventario.ps1"
Remove-PSSession $session
```

`Invoke-Command` también acepta `-ComputerName` para ejecución puntual:

```powershell
Invoke-Command -ComputerName SRV-FS01 -Credential $cred -ScriptBlock {
    Get-CimInstance Win32_LogicalDisk |
        Select-Object DeviceID, Size, FreeSpace
}
```

### Credenciales y doble salto

En un dominio, Kerberos permite delegar credenciales de forma controlada. El "doble salto" (equipo A → equipo B → recurso C) falla con NTLM porque las credenciales no se delegan. La solución correcta es Kerberos con delegación restringida o CredSSP en un escenario controlado, no habilitar delegación sin analizar el riesgo.

`TrustedHosts` solo se usa en grupo de trabajo y permite enviar credenciales a equipos no confiables por HTTP. Es una medida temporal, no una configuración empresarial:

```powershell
Set-Item WSMan:\localhost\Client\TrustedHosts -Value "SRV-FS01" -Concatenate
```

En producción se prefiere HTTPS con certificado (5986) y reglas de firewall restringidas.

## 4. Escritorio remoto (RDP)

RDP permite una sesión gráfica. Se habilita por configuración del sistema o por PowerShell.

### Habilitar RDP

```powershell
Set-ItemProperty -Path "HKLM:\System\CurrentControlSet\Control\Terminal Server" `
    -Name "fDenyTSConnections" -Value 0

Enable-NetFirewallRule -Name "RemoteDesktop-UserMode-In-TCP"
Get-NetFirewallRule -Name "RemoteDesktop-UserMode-In-TCP" |
    Select-Object DisplayName, Enabled, Profile
```

El nombre de la regla `RemoteDesktop-UserMode-In-TCP` es estable y no depende del idioma, a diferencia del nombre visible del grupo.

### Restringir el origen

```powershell
Set-NetFirewallRule -Name "RemoteDesktop-UserMode-In-TCP" `
    -RemoteAddress "192.168.10.0/24"
```

Esto limita RDP a la LAN de Andes. Para administración desde la sede secundaria se usa VPN, no una regla abierta a Internet.

### Autenticación a nivel de red

```powershell
Set-ItemProperty -Path "HKLM:\System\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" `
    -Name "UserAuthentication" -Value 1
```

NLA (Network Level Authentication, autenticación a nivel de red) valida al usuario antes de crear la sesión gráfica, reduce el consumo de recursos y mitiga ataques de agotamiento. Es el valor recomendado.

### Autorizar usuarios

Por defecto, los administradores pueden conectarse. Para permitir a un usuario no administrador, agregarlo al grupo **Usuarios de escritorio remoto**:

```powershell
$rdpUsers = Get-LocalGroup -SID "S-1-5-32-555"
Add-LocalGroupMember -Group $rdpUsers -Member "SRV-FS01\soporte-n1"
```

El SID `S-1-5-32-555` identifica al grupo integrado sin depender del idioma. Conceder RDP no concede privilegios de administrador; el usuario inicia una sesión con su propio token.

### Buenas prácticas de RDP

- No publicar 3389 directamente a Internet. Usar VPN, RD Gateway o un servicio de acceso cero confianza.
- Exigir MFA para el acceso remoto.
- Restringir por firewall a subredes de administración.
- Limitar el grupo de usuarios remotos y revisar su membresía.
- Habilitar NLA y certificados válidos.
- Registrar y monitorear inicios de sesión (eventos 4624, 4625, 4778, 4779).
- Cambiar el puerto no es una medida de seguridad; solo reduce ruido de escaneo.

## 5. RSAT

RSAT (Remote Server Administration Tools, herramientas de administración de servidor remoto) instala las consolas y módulos de administración en Windows 10/11. Permite administrar DNS, AD DS, DHCP, File Services, GPO y Hyper-V desde la estación de soporte.

```powershell
Get-WindowsCapability -Name RSAT* -Online |
    Where-Object State -eq "NotPresent" |
    Select-Object Name, State
```

Instalar un conjunto concreto:

```powershell
Add-WindowsCapability -Online -Name "Rsat.ActiveDirectory.DS-LDS.Tools~~~~0.0.1.0"
Add-WindowsCapability -Online -Name "Rsat.Dns.Tools~~~~0.0.1.0"
Add-WindowsCapability -Online -Name "Rsat.FileServices.Tools~~~~0.0.1.0"
Add-WindowsCapability -Online -Name "Rsat.ServerManager.Tools~~~~0.0.1.0"
```

Los nombres exactos pueden variar con la versión de Windows. `Get-WindowsCapability` es la fuente de verdad en cada equipo.

## 6. Windows Admin Center

Windows Admin Center (WAC) es una consola de administración basada en navegador. Se instala en una puerta de enlace (gateway) con Windows Server o Windows 10/11, y desde el navegador se administran servidores por WinRM, sin abrir una sesión RDP.

Características principales:

- Panel de rendimiento, discos, red, servicios, procesos y eventos.
- Administración de roles: archivos, AD DS, DNS, DHCP, Hyper-V.
- PowerShell integrado y extensions.
- Administración de actualizaciones y certificados.
- Acceso centralizado a varios servidores.

### Instalación básica

```cmd
msiexec /i WindowsAdminCenter.msi /qn /L*v wac-install.log SME_PORT=443 SSL_CERTIFICATE_OPTION=generate
```

El instalador crea el servicio de puerta de enlace y un certificado autofirmado. En producción se reemplaza por un certificado emitido por la CA interna y se publica con un nombre DNS estable, por ejemplo `wac.andes.local`.

Requisitos y consideraciones:

- La puerta de enlace debe estar en un servidor dedicado o en una estación de administración, no en el servidor administrado.
- El navegador debe confiar en el certificado.
- El servidor administrado debe tener WinRM habilitado y ser accesible.
- El puerto 443 de WAC no debe exponerse directamente a Internet; se protege con VPN, proxy inverso y MFA.
- Las credenciales usadas deben tener solo los permisos necesarios.

WAC es una excelente herramienta para administración diaria, pero no reemplaza la automatización. Las tareas repetibles se implementan con PowerShell y se versionan en el repositorio de scripts.

## 7. Usuarios y grupos locales

Mientras el servidor está en grupo de trabajo, las cuentas son locales. Al unirse a un dominio, la administración cotidiana pasa a Active Directory, pero las cuentas locales siguen existiendo y deben controlarse.

### Consultar

```powershell
Get-LocalUser
Get-LocalGroup
Get-LocalGroupMember -Group (Get-LocalGroup -SID "S-1-5-32-544")
```

El SID `S-1-5-32-544` corresponde al grupo Administradores. Usar el SID evita depender del nombre localizado.

### Crear una cuenta de soporte

```powershell
$password = Read-Host -AsSecureString "Contraseña para la cuenta soporte-n1"
New-LocalUser -Name "soporte-n1" `
    -FullName "Soporte Nivel 1" `
    -Description "Cuenta técnica de soporte" `
    -Password $password `
    -AccountNeverExpires
```

La cuenta se crea sin privilegios de administrador. Para tareas que los requieran se usa una cuenta administrativa separada, no la cuenta de uso diario.

```powershell
$admins = Get-LocalGroup -SID "S-1-5-32-544"
Add-LocalGroupMember -Group $admins -Member "soporte-n1"
```

Agregar a Administradores es una decisión de alto impacto. En producción se documenta la justificación, se aprueba y se revisa periódicamente. Para el laboratorio se usa una cuenta `soporte-admin` separada.

### Cambiar contraseña y eliminar

```powershell
$newPassword = Read-Host -AsSecureString "Nueva contraseña"
Set-LocalUser -Name "soporte-n1" -Password $newPassword
Remove-LocalUser -Name "soporte-n1"
```

Antes de eliminar una cuenta, revisar si algún servicio, tarea programada o recurso compartido depende de ella. Una cuenta eliminada puede romper un servicio silenciosamente.

### Cuentas integradas

| Cuenta | Uso | Recomendación |
|---|---|---|
| Administrador | Administración de emergencia | Renombrar, contraseña larga, uso excepcional |
| Invitado | Acceso limitado | Deshabilitada |
| DefaultAccount | Cuenta de sistema | No usar para administración |
| WDAGUtilityAccount | Windows Defender Application Guard | No modificar sin motivo |

La cuenta `Administrador` local no se deshabilita en todos los escenarios porque es la vía de recuperación. Se protege con contraseña robusta, se monitorea y se usa solo cuando no hay otra cuenta administrativa disponible.

## 8. Línea base de seguridad

### Firewall

```powershell
Get-NetFirewallProfile | Select-Object Name, Enabled, DefaultInboundAction
Set-NetFirewallProfile -Profile Domain,Private,Public -Enabled True
```

No se deshabilita el firewall para probar. Se crea una regla específica, se prueba y se documenta:

```powershell
New-NetFirewallRule -DisplayName "SMB Finanzas - LAN Andes" `
    -Direction Inbound `
    -Protocol TCP `
    -LocalPort 445 `
    -RemoteAddress "192.168.10.0/24" `
    -Action Allow `
    -Profile Domain,Private
```

### SMB y protocolos heredados

```powershell
Get-SmbServerConfiguration |
    Select-Object EnableSMB1Protocol, RequireSecuritySignature, EncryptData
Set-SmbServerConfiguration -EnableSMB1Protocol $false -Force
Set-SmbServerConfiguration -RequireSecuritySignature $true -Force
```

Probar antes de deshabilitar SMBv1. Impresoras, NAS antiguos y aplicaciones de contabilidad pueden depender de él. La excepción se documenta con fecha de retiro.

### Microsoft Defender

```powershell
Get-MpComputerStatus |
    Select-Object AMServiceEnabled, AntivirusEnabled, RealTimeProtectionEnabled,
                  AntivirusSignatureLastUpdated
Update-MpSignature
Start-MpScan -ScanType QuickScan
```

En servidores de archivos, configurar exclusiones solo cuando el fabricante de la aplicación las documente. Excluir una carpeta completa "porque va lento" puede dejar sin protección los datos más valiosos.

### LAPS

Windows LAPS (Local Administrator Password Solution) administra contraseñas de administrador local únicas por equipo y las rota automáticamente. En un dominio, las almacena en Active Directory o en Microsoft Entra ID y permite recuperarlas con permisos auditados. En el módulo 07 se configura con GPO; en este módulo basta con saber que una misma contraseña de administrador local en todos los equipos es un riesgo inaceptable.

### Otros controles

- UAC habilitado y sin excepciones permanentes.
- BitLocker en servidores físicos con riesgo de robo, coordinado con la recuperación de claves.
- TLS 1.2 o superior para servicios web; deshabilitar protocolos obsoletos según guía del fabricante.
- Antivirus/EDR con exclusiones documentadas.
- Registro de auditoría de inicios de sesión y cambios administrativos.
- Cuentas nominales; prohibido compartir credenciales.

## 9. Actualizaciones

Windows Server recibe actualizaciones de seguridad, calidad y controladores. En una empresa se gestionan con Windows Update, WSUS (Windows Server Update Services), Microsoft Intune para clientes o soluciones de terceros. WSUS permite aprobar actualizaciones por grupo y programar instalaciones, pero requiere planificación y mantenimiento de la base de datos.

### Diagnóstico de actualizaciones

```powershell
Get-HotFix | Sort-Object InstalledOn -Descending |
    Select-Object -First 10 HotFixID, Description, InstalledOn
Get-CimInstance Win32_QuickFixEngineering |
    Sort-Object InstalledOn -Descending | Select-Object -First 10
```

Revisar el estado del servicio:

```powershell
Get-Service wuauserv, bits, cryptsvc |
    Select-Object Name, Status, StartType
```

Si Windows Update falla, revisar espacio libre, conectividad con el servidor de actualizaciones y los registros:

```powershell
Get-WindowsUpdateLog -LogPath "C:\Temp\WindowsUpdate.log"
```

`Get-WindowsUpdateLog` convierte los archivos ETL en un log legible. En Windows Server 2022/2025 el comando sigue disponible, aunque el formato y la ubicación pueden variar.

### Reparación de componentes

```powershell
DISM /Online /Cleanup-Image /ScanHealth
DISM /Online /Cleanup-Image /RestoreHealth
sfc /scannow
```

`DISM` repara la imagen de componentes; `sfc` verifica archivos protegidos del sistema. No son comandos para ejecutar a ciegas: se usan cuando hay errores de actualización, corrupción o fallos de servicio, y se documenta el resultado.

### Ventana de mantenimiento

1. Avisar a los usuarios y registrar la ventana.
2. Verificar respaldo reciente y restauración probada.
3. Revisar espacio en `C:` y en el volumen de datos.
4. Instalar actualizaciones y reiniciar.
5. Verificar servicios, shares, eventos y acceso de usuarios.
6. Documentar parches, incidencias y duración.

## 10. Respaldo con Windows Server Backup

Windows Server Backup es una solución básica incluida en Windows Server. Permite respaldar volúmenes completos, carpetas seleccionadas y el estado del sistema. No reemplaza una solución empresarial con copias incrementales, deduplicación, cinta o nube, pero es útil para laboratorios y servidores pequeños.

### Instalar

```powershell
Install-WindowsFeature -Name Windows-Server-Backup -IncludeManagementTools
Get-WindowsFeature -Name Windows-Server-Backup
```

### Crear un respaldo

El destino debe ser un volumen distinto del que se respalda. Para el laboratorio, un disco `E:` de 20 GB:

```powershell
wbadmin start backup -backupTarget:E: -include:D: -quiet
```

Para incluir el estado del sistema y los volúmenes críticos:

```powershell
wbadmin start backup -backupTarget:E: -allCritical -include:D: -quiet
```

`-allCritical` incluye los componentes necesarios para recuperar el sistema operativo. El respaldo de solo datos (`-include:D:`) es más pequeño y rápido.

### Consultar y restaurar

```powershell
wbadmin get versions
wbadmin get items -version:12/11/2026-10:00
wbadmin start recovery -version:12/11/2026-10:00 `
    -itemType:File `
    -items:D:\Datos\Finanzas\prueba.txt `
    -recoveryTarget:C:\Restore `
    -quiet
```

La restauración se prueba en una carpeta temporal, nunca directamente sobre el archivo original. Un respaldo que nunca se restauró es una hipótesis, no una garantía.

Regla 3-2-1: tres copias de los datos, en dos medios distintos, con una copia fuera del sitio. Para Andes, el servidor de archivos puede respaldar a un NAS local y replicar a la sede secundaria o a la nube.

## 11. Monitoreo y eventos

```powershell
Get-WinEvent -LogName System -MaxEvents 20 |
    Format-Table TimeCreated, Id, LevelDisplayName, ProviderName
```

Filtrar errores y advertencias recientes:

```powershell
Get-WinEvent -FilterHashtable @{
    LogName = "System"
    Level = 1, 2, 3
    StartTime = (Get-Date).AddDays(-1)
} -ErrorAction SilentlyContinue |
    Select-Object TimeCreated, Id, LevelDisplayName, Message
```

Rendimiento puntual:

```powershell
Get-Counter '\Processor(_Total)\% Processor Time',
            '\Memory\Available MBytes',
            '\PhysicalDisk(_Total)\Avg. Disk sec/Transfer' `
    -SampleInterval 2 -MaxSamples 5
```

Indicadores de alerta:

| Indicador | Umbral orientativo | Acción |
|---|---|---|
| Uso de CPU sostenido | > 85 % por 15 minutos | Revisar procesos y capacidad |
| Memoria disponible | < 10 % | Revisar consumo, fugas y memoria de página |
| Latencia de disco | > 25 ms promedio | Revisar colas, discos y antivirus |
| Espacio libre | < 15 % | Limpiar, ampliar o mover datos |
| Errores de sistema | Cualquier error crítico | Investigar evento y proveedor |
| Respaldo fallido | Cualquier fallo | Resolver antes de la próxima ventana |

## 12. Mantenimiento preventivo

| Frecuencia | Tarea | Evidencia |
|---|---|---|
| Diaria | Revisar respaldo, espacio y errores críticos | Captura o informe |
| Diaria | Verificar servicios de archivos y SMB | `Get-Service LanmanServer`, `Get-SmbShare` |
| Semanal | Revisar actualizaciones pendientes y eventos | Lista de parches y eventos |
| Mensual | Revisar cuentas, grupos y permisos | Matriz de accesos actualizada |
| Mensual | Probar restauración de un archivo | Registro de restauración |
| Trimestral | Revisar capacidad y proyección | Informe de almacenamiento |
| Trimestral | Revisar documentación y responsables | Ficha del servidor |
| Anual | Prueba de recuperación completa | Acta de ejercicio |

Un mantenimiento sin evidencia no se puede auditar. Cada tarea debe dejar un registro con fecha, responsable, resultado y acción tomada.

## 13. Diagnóstico de problemas

| Problema | Comprobación | Causa probable | Solución |
|---|---|---|---|
| RDP no conecta | `Test-NetConnection -Port 3389`, regla de firewall | RDP deshabilitado, firewall o red pública | Habilitar RDP, abrir regla, corregir perfil |
| RDP rechaza credenciales | Hora, DNS, NLA, grupo remoto | Desfase, nombre incorrecto o usuario sin permiso | Sincronizar hora, usar `EQUIPO\usuario`, agregar al grupo |
| WinRM no responde | `Test-WSMan`, `Get-Service WinRM` | Servicio detenido, listener o firewall | `Enable-PSRemoting`, revisar regla 5985 |
| WinRM responde pero falla autenticación | `winrm get winrm/config/client` | TrustedHosts, NTLM o credenciales | Usar dominio/Kerberos o HTTPS |
| WAC no carga | Servicio de puerta de enlace, certificado, 443 | Certificado no confiable o firewall | Revisar certificado y puerto |
| La actualización falla | Espacio, `Get-WindowsUpdateLog`, servicios | Componentes dañados o sin conectividad | DISM/SFC, corregir red |
| El servidor va lento | `Get-Counter`, Task Manager, eventos | CPU, RAM, disco o antivirus | Identificar proceso y capacidad |
| El respaldo falla | `wbadmin get versions`, espacio del destino | Destino lleno o desconectado | Liberar espacio, reconectar |
| La cuenta local no accede | `Get-LocalGroupMember`, `whoami /groups` | Grupo incorrecto o sesión antigua | Corregir grupo, cerrar sesión |
| El firewall bloquea un servicio | `Get-NetFirewallRule`, `Test-NetConnection` | Regla deshabilitada o perfil | Crear/habilitar regla específica |

## 14. Buenas prácticas y seguridad

- Aplicar mínimo privilegio y separar cuentas de usuario, soporte y administración.
- Usar RDP solo por VPN o red de administración, con NLA y MFA.
- Preferir PowerShell Remoting para tareas repetibles y auditables.
- Restringir WinRM por firewall y usar HTTPS en redes no confiables.
- No habilitar `TrustedHosts` de forma permanente.
- Revisar membresías de administradores locales cada mes.
- Mantener actualizaciones y firmas de antivirus al día.
- Probar respaldos y restauraciones.
- Documentar cambios, ventanas y resultados.
- No instalar herramientas de dudas, navegadores ni software de consumo en el servidor.

## 15. Errores que debe evitar un profesional

1. Publicar RDP a Internet "solo por unos días".
2. Usar la misma contraseña de administrador local en todos los servidores.
3. Compartir la cuenta `Administrador` entre varios técnicos.
4. Deshabilitar el firewall para que funcione una prueba.
5. Habilitar `TrustedHosts=*` y olvidarlo.
6. Instalar WAC en el mismo servidor que se administra y exponerlo sin MFA.
7. Reiniciar un servidor de archivos en horario laboral sin aviso.
8. Suponer que un respaldo es válido sin restaurar.
9. Ignorar errores críticos del registro de eventos.
10. Actualizar sin revisar compatibilidad ni tener plan de reversión.

## 16. Ejemplo práctico guiado

**Situación:** la estación de soporte de Andes debe administrar SRV-FS01 sin usar la consola del hipervisor. El servidor está en `192.168.10.11`, en grupo de trabajo, con la cuenta local `soporte-admin`.

**Objetivo:** habilitar WinRM y RDP restringido, crear una cuenta de soporte, verificar acceso remoto, ejecutar un respaldo y documentar.

```powershell
# En SRV-FS01, como administrador local
Enable-PSRemoting -Force

$pw = Read-Host -AsSecureString "Contraseña de soporte-admin"
New-LocalUser -Name "soporte-admin" `
    -FullName "Soporte Administrativo" `
    -Description "Cuenta de administración remota" `
    -Password $pw `
    -AccountNeverExpires
Add-LocalGroupMember -Group (Get-LocalGroup -SID "S-1-5-32-544") `
    -Member "soporte-admin"

Set-ItemProperty -Path "HKLM:\System\CurrentControlSet\Control\Terminal Server" `
    -Name "fDenyTSConnections" -Value 0
Set-ItemProperty -Path "HKLM:\System\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" `
    -Name "UserAuthentication" -Value 1
Enable-NetFirewallRule -Name "RemoteDesktop-UserMode-In-TCP"
Set-NetFirewallRule -Name "RemoteDesktop-UserMode-In-TCP" `
    -RemoteAddress "192.168.10.0/24"

Install-WindowsFeature -Name Windows-Server-Backup -IncludeManagementTools
```

Desde la estación de soporte:

```powershell
Test-WSMan 192.168.10.11
$cred = Get-Credential "SRV-FS01\soporte-admin"
Invoke-Command -ComputerName 192.168.10.11 -Credential $cred -ScriptBlock {
    Get-Service LanmanServer
    Get-SmbShare
    Get-Volume
}
```

**Resultado esperado:** `Test-WSMan` responde; `Invoke-Command` devuelve el estado del servicio SMB, los shares y los volúmenes. RDP conecta solo desde `192.168.10.0/24` y exige NLA.

**Verificación de seguridad:** `Get-NetFirewallRule -Name "RemoteDesktop-UserMode-In-TCP"` debe mostrar `Enabled: True` y `RemoteAddress: 192.168.10.0/24`. `Get-LocalGroupMember -SID S-1-5-32-544` debe mostrar solo las cuentas aprobadas.

## 17. Preguntas de repaso

1. ¿Qué diferencia hay entre RDP, WinRM y Windows Admin Center?
2. ¿Qué comando habilita PowerShell Remoting y qué configura?
3. ¿Por qué falla el doble salto con NTLM y cómo se resuelve correctamente?
4. ¿Qué es NLA y por qué se recomienda?
5. ¿Por qué cambiar el puerto de RDP no es una medida de seguridad suficiente?
6. ¿Qué SID identifica al grupo Administradores y por qué es útil?
7. ¿Qué diferencia hay entre una cuenta de soporte y una cuenta administrativa?
8. ¿Qué controles mínimos debe tener un respaldo para considerarse útil?
9. ¿Qué comando revisa la salud de la imagen de componentes de Windows?
10. ¿Qué evidencia debe dejar una ventana de mantenimiento?

## 18. Referencias

- [Windows Admin Center overview](https://learn.microsoft.com/en-us/windows-server/manage/windows-admin-center/overview) — Documentación oficial. Consultado: 2026-12-11.
- [PowerShell Remoting overview](https://learn.microsoft.com/en-us/powershell/scripting/security/remoting/running-remote-commands) — Documentación oficial. Consultado: 2026-12-11.
- [Enable-PSRemoting](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.core/enable-psremoting) — Documentación oficial. Consultado: 2026-12-11.
- [Remote Desktop Services overview](https://learn.microsoft.com/es-es/windows-server/remote/remote-desktop-services/welcome-to-rds) — Documentación oficial. Consultado: 2026-12-11.
- [Windows LAPS overview](https://learn.microsoft.com/es-es/windows-server/identity/laps/laps-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Windows Server Update Services](https://learn.microsoft.com/en-us/windows-server/administration/windows-server-update-services/get-started/windows-server-update-services-wsus) — Documentación oficial. Consultado: 2026-12-11.
- [Windows Server Backup](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/windows-server-backup-command-reference) — Documentación oficial. Consultado: 2026-12-11.
- [DISM image management](https://learn.microsoft.com/es-es/windows-hardware/manufacture/desktop/dism-image-management-command-line-options-s14) — Documentación oficial. Consultado: 2026-12-11.
- [Windows security baselines](https://learn.microsoft.com/es-es/windows/security/operating-system-security/device-management/windows-security-configuration-framework/windows-security-baselines) — Documentación oficial. Consultado: 2026-12-11.
