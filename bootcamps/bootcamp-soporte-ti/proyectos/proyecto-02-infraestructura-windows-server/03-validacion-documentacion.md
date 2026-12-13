# 03 — Validación y documentación de la infraestructura

La infraestructura queda terminada cuando puede demostrarse que funciona y que otra persona puede operarla. Este documento ejecuta las pruebas de aceptación del dominio, los servicios de red, las políticas y los recursos compartidos; configura el respaldo del estado del sistema; y cierra con el paquete documental y el acta de entrega.

## 1. Objetivo y criterios de aceptación

| Área | Criterio |
|---|---|
| AD DS | Dominio `andes.local` operativo, DC accesible y sin errores críticos en `dcdiag` |
| DNS | Resolución directa e inversa de servidores y clientes; reenviadores funcionales |
| DHCP | Ámbito activo, servidor autorizado y cliente con concesión válida |
| OU y usuarios | Estructura creada, usuarios habilitados y grupos con miembros correctos |
| Cliente | Windows 11 unido al dominio, GPO aplicadas y usuario con sesión |
| GPO | Baseline enlazada a Estaciones y evidencia de aplicación |
| Recursos | Carpetas accesibles según la matriz de permisos |
| Administración | RDP y WinRM operativos desde el equipo de soporte |
| Respaldo | Estado del sistema respaldado y restauración documentada |
| Documentación | Paquete completo, revisado y entregado |

## 2. Matriz de pruebas

| N.º | Prueba | Comando o acción | Resultado esperado |
|---|---|---|---|
| 01 | Dominio operativo | `Get-ADDomain` | `DNSRoot = andes.local` |
| 02 | DC saludable | `dcdiag /v` | Sin errores críticos |
| 03 | Replicación | `repadmin /replsummary` | Sin fallos |
| 04 | Servicios | `Get-Service NTDS, DNS, DHCPServer` | `Running` |
| 05 | Zona directa | `Resolve-DnsName andes.local` | Respuesta válida |
| 06 | Zona inversa | `Resolve-DnsName 192.168.10.10` | `srv-dc01.andes.local` |
| 07 | Reenviadores | `Get-DnsServerForwarder` | Resolvers configurados |
| 08 | Registros SRV | `Get-DnsServerResourceRecord -RRType SRV` | `_ldap`, `_kerberos` presentes |
| 09 | DHCP autorizado | `Get-DhcpServerInDC` | Servidor listado |
| 10 | Ámbito activo | `Get-DhcpServerv4Scope` | `State = Active` |
| 11 | Concesión cliente | `Get-DhcpServerv4Lease` | IP, MAC y hostname correctos |
| 12 | Usuarios | `Get-ADUser -Filter *` | Cuatro usuarios habilitados |
| 13 | Grupos | `Get-ADGroupMember` | Miembros y anidamiento correctos |
| 14 | Unión del cliente | `nltest /dsgetdc` | DC localizado |
| 15 | GPO aplicada | `gpresult /r` | Baseline presente |
| 16 | Seguridad del cliente | `Get-NetFirewallProfile`, `Get-MpComputerStatus` | Activos |
| 17 | Share y NTFS | `Get-SmbShareAccess`, `icacls` | Permisos según matriz |
| 18 | Acceso de usuario | Prueba con `lramirez` | Lectura/escritura permitida |
| 19 | Administración remota | `Test-WSMan`, `Invoke-Command` | Sesión exitosa |
| 20 | Respaldo | `wbadmin get versions` | Copia disponible |
| 21 | Hora | `w32tm /query /status` | Sincronizada |
| 22 | Documentación | Revisión del paquete | Completa y firmada |

## 3. Validación de AD DS y DNS

```powershell
# Información del dominio y del controlador
Get-ADDomain | Select-Object DNSRoot, NetBIOSName, DomainMode, PDCEmulator, DistinguishedName
Get-ADForest | Select-Object Name, ForestMode, GlobalCatalogs
Get-ADDomainController -Filter * |
  Select-Object Name, IPv4Address, Enabled, IsGlobalCatalog, OperatingSystem

# Diagnóstico completo
dcdiag /v | Tee-Object -FilePath "C:\Soporte\dcdiag.txt"

# Pruebas específicas de DNS
dcdiag /test:dns /v /s:SRV-DC01 | Tee-Object -FilePath "C:\Soporte\dcdiag-dns.txt"

# Replicación (con un solo DC no hay socios, pero el estado debe ser sano)
repadmin /replsummary
repadmin /showrepl
```

Interpretación:

- `dcdiag` puede mostrar advertencias por no tener un segundo DC o por servicios opcionales ausentes. Se revisan una por una; no se ignoran errores de DNS, LDAP o Kerberos.
- `repadmin /replsummary` debe reportar cero errores. Con un solo DC, la tabla de socios estará vacía; es normal.
- Si `dcdiag` falla en la prueba de registro de recursos, reiniciar el servicio Netlogon y volver a ejecutar.

```powershell
Restart-Service Netlogon
Start-Sleep -Seconds 30
Resolve-DnsName _ldap._tcp.dc._msdcs.andes.local -Type SRV
Resolve-DnsName _kerberos._tcp.andes.local -Type SRV
```

## 4. Validación de DHCP

```powershell
Get-DhcpServerInDC
Get-DhcpServerv4Scope | Select-Object ScopeId, Name, State, StartRange, EndRange, LeaseDuration
Get-DhcpServerv4OptionValue -ScopeId "192.168.10.0" | Select-Object OptionId, Name, Value
Get-DhcpServerv4Lease -ScopeId "192.168.10.0" |
  Select-Object IPAddress, ClientId, HostName, AddressState, LeaseExpiryTime

# Estadísticas de uso
Get-DhcpServerv4ScopeStatistics -ScopeId "192.168.10.0" |
  Select-Object ScopeId, Free, InUse, Reserved, PercentageInUse
```

En el cliente:

```powershell
ipconfig /all
Get-NetIPConfiguration | Select-Object InterfaceAlias, IPv4Address, IPv4DefaultGateway, DNSServer
Get-NetConnectionProfile | Select-Object Name, NetworkCategory, IPv4Connectivity
```

Criterio: el cliente recibe una dirección del rango `.100–.200`, gateway `.1`, DNS `.10` y sufijo `andes.local`. Si recibe una dirección `169.254.x.x`, no hay comunicación con el DHCP.

## 5. Validación de OU, usuarios y grupos

```powershell
# Inventario de OU
Get-ADOrganizationalUnit -Filter * |
  Select-Object Name, DistinguishedName

# Usuarios y estado
Get-ADUser -Filter * -SearchBase "OU=Usuarios,OU=Andes,DC=andes,DC=local" `
  -Properties Department, Title, LastLogonDate |
  Select-Object Name, SamAccountName, Department, Title, Enabled, LastLogonDate

# Miembros de grupos
foreach ($g in "GG-Ventas","GG-Administracion","GG-Soporte","GG-Gerencia",
               "DL-Ventas-Modificar","DL-Ventas-Leer") {
  Write-Host "`n$g" -ForegroundColor Cyan
  Get-ADGroupMember -Identity $g | Select-Object Name, objectClass
}
```

Comprobar que:

1. No hay usuarios en el contenedor `CN=Users` que deberían estar en una OU.
2. Los grupos globales contienen personas y los grupos locales de dominio contienen grupos globales.
3. Las cuentas están habilitadas y con `ChangePasswordAtLogon` según el alta.
4. No existen cuentas duplicadas ni nombres fuera de la convención.

## 6. Validación de GPO

En el cliente Windows 11:

```powershell
gpupdate /force
gpresult /r
gpresult /h "C:\Soporte\gpresult.html"
Get-GPO -All -ComputerName SRV-DC01 | Select-Object DisplayName, GpoStatus
```

En el servidor:

```powershell
$gpo = "WS11-Baseline-Seguridad"
Get-GPOReport -Name $gpo -ReportType Html -Path "C:\Soporte\GPO-$gpo.html"

# RSOP del equipo y del usuario
Get-GPResultantSetOfPolicy -Computer "WS-VENTAS-01" `
  -User "ANDES\lramirez" -ReportType Html -Path "C:\Soporte\rsop.html"
```

Verificar en el reporte:

- La GPO `WS11-Baseline-Seguridad` aparece en `Computer Configuration`.
- El bloqueo de pantalla está en `User Configuration`.
- El equipo está en `OU=Estaciones,OU=Equipos,OU=Andes,DC=andes,DC=local`.
- No hay errores de acceso denegado ni de filtrado.

Si una GPO de usuario no se aplica, confirmar que el usuario está en la OU enlazada y que la GPO no tiene filtrado de seguridad que excluya al grupo.

## 7. Validación de recursos compartidos

```powershell
Get-SmbShare | Select-Object Name, Path, Description, FolderEnumerationMode
Get-SmbShareAccess -Name "Ventas"
icacls "D:\Datos\Ventas"

Get-SmbSession | Select-Object ClientComputerName, ClientUserName, NumOpens
Get-SmbOpenFile | Select-Object ClientUserName, Path, FileId
```

Prueba con la cuenta de Ventas:

```powershell
# Sesión como ANDES\lramirez
whoami
Test-Path "\\SRV-FS01\Ventas"
New-Item "\\SRV-FS01\Ventas\validacion-lramirez.txt" -ItemType File -Force
Set-Content "\\SRV-FS01\Ventas\validacion-lramirez.txt" "OK"
Remove-Item "\\SRV-FS01\Ventas\validacion-lramirez.txt" -Force

# Prueba negativa: no debe acceder a Administración
Test-Path "\\SRV-FS01\Administracion"
```

Criterio: `Ventas` permite crear y borrar; `Administracion` devuelve `False` o acceso denegado. Si el usuario accede a una carpeta que no le corresponde, la validación falla y se corrige antes de la entrega.

## 8. Validación de administración remota

```powershell
# Desde el equipo de soporte
Test-WSMan -ComputerName SRV-FS01
Test-NetConnection -ComputerName SRV-FS01 -Port 3389
Test-NetConnection -ComputerName SRV-FS01 -Port 5985

Invoke-Command -ComputerName SRV-FS01 -ScriptBlock {
  Get-Volume | Select-Object DriveLetter, FileSystemLabel, Size, SizeRemaining
}

Enter-PSSession -ComputerName SRV-FS01 -Credential (Get-Credential)
# ...
Exit-PSSession
```

Criterio: WinRM responde, RDP está disponible y el comando remoto devuelve información del servidor. Si `Test-WSMan` falla, revisar el servicio WinRM, el firewall y la confianza Kerberos.

## 9. Validación de hora y firewall

```powershell
# Hora
w32tm /query /status
w32tm /query /configuration
w32tm /resync

# Firewall
Get-NetFirewallProfile | Select-Object Name, Enabled, DefaultInboundAction, DefaultOutboundAction

# Servicios críticos
Get-Service NTDS, DNS, DHCPServer, LanmanServer, WinRM |
  Select-Object Name, Status, StartType
```

Una diferencia mayor a cinco minutos entre el cliente y el DC provoca fallos de Kerberos. En el laboratorio, la integración de hora de Hyper-V mantiene la sincronización; en producción se configura una fuente NTP autorizada.

## 10. Respaldo del estado del sistema

### 10.1 Preparar el destino

Añadir un disco virtual de respaldo a `SRV-DC01` desde el host:

```powershell
$backupVhd = "D:\Hyper-V\Andes\SRV-DC01\SRV-DC01-Backup.vhdx"
New-VHD -Path $backupVhd -SizeBytes 100GB -Dynamic
Add-VMHardDiskDrive -VMName "SRV-DC01" -Path $backupVhd
```

En la VM, inicializar y formatear el disco:

```powershell
Get-Disk | Select-Object Number, FriendlyName, Size, PartitionStyle
Initialize-Disk -Number 1 -PartitionStyle GPT
New-Partition -DiskNumber 1 -UseMaximumSize -AssignDriveLetter |
  Format-Volume -FileSystem NTFS -NewFileSystemLabel "Backup" -Confirm:$false
Get-Volume | Where-Object FileSystemLabel -eq "Backup"
```

### 10.2 Instalar y ejecutar Windows Server Backup

```powershell
Install-WindowsFeature Windows-Server-Backup -IncludeManagementTools

# Respaldo del estado del sistema (incluye AD DS, SYSVOL y registro)
wbadmin start systemstatebackup -backupTarget:"E:\" -quiet

# Verificar versiones disponibles
wbadmin get versions -backupTarget:"E:\"
```

El respaldo del estado del sistema en un DC incluye la base de datos de AD DS, SYSVOL, el registro, los servicios de certificados y la configuración del sistema. No incluye los archivos de `D:\Datos` del servidor de archivos; esos requieren un respaldo de datos independiente.

### 10.3 Programar el respaldo

```powershell
# Crear una tarea diaria a las 23:00
$action = New-ScheduledTaskAction -Execute "wbadmin.exe" `
  -Argument 'start systemstatebackup -backupTarget:E:\ -quiet'
$trigger = New-ScheduledTaskTrigger -Daily -At "23:00"
$principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
Register-ScheduledTask -TaskName "Backup-Estado-Sistema-DC01" `
  -Action $action -Trigger $trigger -Principal $principal `
  -Description "Respaldo diario del estado del sistema de SRV-DC01"

Get-ScheduledTask -TaskName "Backup-Estado-Sistema-DC01" |
  Select-Object TaskName, State
```

### 10.4 Probar la restauración

La restauración se prueba en un entorno aislado, nunca sobre el único DC en producción. El procedimiento general es:

1. Crear una VM de prueba a partir de una copia del disco del DC o restaurar en una red aislada.
2. Arrancar en **DSRM** (Directory Services Restore Mode) con la contraseña definida en la promoción.
3. Ejecutar `wbadmin start systemstaterecovery -version:<versión> -backupTarget:E: -authsysvol`.
4. Reiniciar y validar el dominio.
5. Documentar tiempo de restauración, versión utilizada y resultado.

**Advertencia:** restaurar un estado del sistema en un DC activo puede sobrescribir cambios y provocar inconsistencias. En producción se sigue el procedimiento oficial de recuperación de AD DS y se coordina con el equipo de infraestructura.

## 11. Paquete de documentación

| Documento | Contenido | Archivo sugerido |
|---|---|---|
| Diagrama de arquitectura | Host, switch, VM, servicios y direcciones | `arquitectura.md` |
| Plan de direccionamiento | IP, gateway, DNS, DHCP, reservas | `plan-ip.md` |
| Inventario de servidores | Nombre, rol, IP, disco, versión, licencia | `servidores.csv` |
| Inventario de AD | OU, usuarios, grupos y miembros | `ad-inventario.csv` |
| Inventario de GPO | Nombre, enlace, configuración, responsable | `gpo-inventario.md` |
| Matriz de permisos | Carpeta, grupo, share, NTFS | `permisos.md` |
| Runbook operativo | Altas, bajas, cambios, respaldo, incidentes | `runbook.md` |
| Informe de validación | Pruebas, resultados y evidencias | `validacion.md` |
| Registro de incidentes | Fecha, síntoma, causa, solución | `incidentes.md` |
| Acta de entrega | Responsables y aceptación | `acta-entrega.pdf` |

### 11.1 Runbook mínimo

| Tarea | Procedimiento | Responsable | Frecuencia |
|---|---|---|---|
| Alta de usuario | Crear en OU, agregar a GG, asignar licencia | Soporte N2 | Según demanda |
| Baja de usuario | Deshabilitar, quitar grupos, respaldar buzón | Soporte N2 | Según demanda |
| Cambio de área | Mover OU y ajustar grupos | Soporte N2 | Según demanda |
| Respaldo del DC | Verificar tarea y evento | Infraestructura | Diaria |
| Revisión de DHCP | Consumo y concesiones | Redes | Semanal |
| Revisión de GPO | Cambios y errores | Infraestructura | Mensual |
| Prueba de restauración | Restaurar en laboratorio | Infraestructura | Trimestral |
| Actualización de servidores | Ventana de mantenimiento | Infraestructura | Mensual |

## 12. Indicadores de la infraestructura

| Indicador | Fórmula | Meta del laboratorio |
|---|---|---|
| Disponibilidad del DC | Horas activas / horas del periodo | ≥ 99 % |
| Autenticaciones exitosas | Inicios correctos / intentos | ≥ 98 % |
| Uso del ámbito DHCP | Concesiones / direcciones disponibles | ≤ 80 % |
| Cumplimiento de GPO | Equipos con baseline / equipos del dominio | 100 % |
| Respaldo exitoso | Respaldos completados / programados | 100 % |
| Restauración probada | Pruebas exitosas / programadas | 100 % |
| Incidentes de dominio | Tickets de autenticación / mes | Tendencia a la baja |

## 13. Limitaciones conocidas y ruta de crecimiento

| Limitación | Riesgo | Mejora propuesta |
|---|---|---|
| Un solo controlador de dominio | Punto único de falla | Segundo DC en otro host o sede |
| Un solo servidor de archivos | Indisponibilidad de datos | Réplica DFS o clúster |
| Sin PKI interna | Certificados autofirmados | AD CS y plantillas |
| Sin Microsoft 365 híbrido | Identidad separada | Entra Connect y SSO |
| Sin monitoreo central | Detección tardía | Zabbix o Azure Monitor |
| Sin gestión de parches | Vulnerabilidades | WSUS, Intune o herramienta corporativa |
| Licencia de evaluación | Vencimiento a 180 días | Licencia por volumen y CAL |

Estas limitaciones se documentan en el acta. No se ocultan: son parte del diseño y de la planificación de la siguiente fase.

## 14. Acta de entrega de la infraestructura

| Campo | Valor |
|---|---|
| Empresa | Andes Soluciones S.A.C. |
| Sede | Lima |
| Fecha | 2026-12-14 |
| Dominio | `andes.local` |
| DC | `SRV-DC01` / 192.168.10.10 |
| Servidor de archivos | `SRV-FS01` / 192.168.10.11 |
| Cliente validado | `WS-VENTAS-01` |
| Usuarios de prueba | `lramirez`, `jrios`, `atorres`, `cmendoza` |
| Respaldo | Estado del sistema en `E:\`, tarea diaria |
| Documentación | Paquete completo en el repositorio |
| Limitaciones | DC único, sin PKI, licencia de evaluación |

Firmas: administrador de infraestructura, responsable de soporte y jefatura de TI. Se adjunta el informe de pruebas y el hash del paquete de evidencias.

## 15. Resultados esperados

Al cerrar el proyecto, el estudiante debe demostrar:

1. Un dominio funcional con DNS y DHCP operativos.
2. Una estructura de OU y grupos comprensible y auditable.
3. Un cliente Windows 11 unido, con GPO aplicadas y usuario estándar.
4. Carpetas compartidas con permisos verificados por rol.
5. Administración remota segura desde el equipo de soporte.
6. Respaldo del estado del sistema y procedimiento de restauración documentado.
7. Un paquete documental que permita a otra persona operar el entorno.

## 16. Diagnóstico durante la validación

| Síntoma | Comprobación | Solución |
|---|---|---|
| `dcdiag` falla en DNS | `dcdiag /test:dns /v` | Revisar zona, reenviadores y registros |
| El cliente no resuelve el dominio | `Resolve-DnsName` | Corregir DNS del cliente |
| El cliente no aplica GPO | `gpresult /r` | Revisar OU, enlace y filtrado |
| El share no permite escribir | `Get-SmbShareAccess`, `icacls` | Ajustar grupo o NTFS |
| WinRM falla | `Test-WSMan`, `Get-Service WinRM` | Habilitar PSRemoting y firewall |
| Respaldo falla | Evento de Windows Server Backup | Revisar destino, espacio y permisos |
| Hora desincronizada | `w32tm /query /status` | Resincronizar y revisar NTP |
| DHCP sin concesiones | `Get-DhcpServerv4ScopeStatistics` | Revisar autorización, ámbito y relay |

## 17. Referencias

- [Active Directory Domain Services](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/active-directory-domain-servicesactive-directory-domain-services) — Microsoft Learn. Consultado: 2026-12-11.
- [DCDIAG](https://learn.microsoft.com/windows-server/administration/windows-commands/dcdiag) — Microsoft Learn. Consultado: 2026-12-11.
- [Repadmin](https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-server-2012-r2-and-2012/cc770963(v=ws.11)) — Microsoft Learn. Consultado: 2026-12-11.
- [Windows Server Backup](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/windows-server-backup-command-reference) — Microsoft Learn. Consultado: 2026-12-11.
- [Recuperación de AD DS](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/active-directory-domain-servicesmanage/ad-forest-recovery-guide) — Microsoft Learn. Consultado: 2026-12-11.
- [Group Policy](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/active-directory-domain-servicesmanage/group-policy/group-policy-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [DHCP Server](https://learn.microsoft.com/windows-server/networking/technologies/dhcp/dhcp-top) — Microsoft Learn. Consultado: 2026-12-11.
- [DNS Server](https://learn.microsoft.com/windows-server/networking/dns/dns-top) — Microsoft Learn. Consultado: 2026-12-11.

## 18. Documentos anteriores

- [README del proyecto](README.md)
- [Arquitectura e instalación](01-arquitectura-instalacion.md)
- [Active Directory, DNS, DHCP y GPO](02-active-directory-dns-dhcp-gpo.md)
