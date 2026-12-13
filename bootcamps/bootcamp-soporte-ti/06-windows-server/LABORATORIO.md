# Laboratorio 06 — Servidor de archivos SRV-FS01

## 1. Objetivo

Construir y validar un servidor de archivos Windows Server para Andes Soluciones S.A.C. El estudiante instalará el sistema operativo, configurará la red, preparará un disco de datos, creará usuarios y grupos locales, publicará recursos SMB, aplicará permisos NTFS, configurará cuotas y auditoría, verificará el acceso desde un cliente y ejecutará un respaldo con restauración.

El laboratorio se completa en un entorno aislado. No se utilizan datos reales ni contraseñas de producción.

## 2. Escenario empresarial

Andes Soluciones S.A.C. tiene 80 usuarios y dos sedes. La sede principal usa `192.168.10.0/24`; la sede secundaria, `192.168.20.0/24`. La empresa necesita un servidor de archivos departamental porque hoy los documentos se comparten desde equipos de escritorio, sin permisos consistentes, sin cuotas y sin respaldo.

Se ha aprobado la creación de **SRV-FS01**, con IP `192.168.10.11`, para publicar las carpetas de Finanzas, Ventas, TI y Público. El servidor se unirá al dominio `andes.local` en el módulo 07; en este laboratorio se trabaja en grupo de trabajo para no depender de SRV-DC01.

## 3. Requisitos

| Recurso | Requisito |
|---|---|
| Hipervisor | Hyper-V, VirtualBox o VMware con virtualización habilitada |
| RAM del host | 16 GB recomendados; 8 GB mínimos |
| VM servidor | 2 vCPU, 4 GB RAM, disco 60 GB |
| Disco de datos | Segundo disco virtual de 20 GB |
| Disco de respaldo | Tercer disco virtual de 20 GB (fase 10) |
| ISO | Windows Server 2022 o 2025 Evaluation |
| Cliente de prueba | Windows 10/11 en la misma red interna |
| Red | Interna/host-only `192.168.10.0/24`, gateway `192.168.10.1` |
| Software | PowerShell 5.1, navegador, cliente RDP |
| Tiempo estimado | 3 a 4 horas |

**Licenciamiento:** usar la edición de evaluación oficial de 180 días. No utilizar claves ni medios de producción.

## 4. Topología

```mermaid
flowchart TB
  subgraph HOST["Equipo anfitrión - 16 GB RAM"]
    subgraph NET["Red interna 192.168.10.0/24"]
      CL["CL01<br/>Windows 10/11<br/>192.168.10.50"]
      FS["SRV-FS01<br/>Windows Server<br/>192.168.10.11"]
      GW["Gateway / DNS temporal<br/>192.168.10.1"]
    end
    ISO["ISO Windows Server"]
    DISK1[("Disco 1 - 60 GB<br/>C: Sistema")]
    DISK2[("Disco 2 - 20 GB<br/>D: Datos")]
    DISK3[("Disco 3 - 20 GB<br/>E: Respaldo")]
  end
  CL -->|"SMB 445 / WinRM 5985 / RDP 3389"| FS
  FS --> GW
  ISO --> FS
  DISK1 --> FS
  DISK2 --> FS
  DISK3 --> FS
```

En el módulo 07 se agregará SRV-DC01 (`192.168.10.10`) y el DNS de SRV-FS01 apuntará al controlador de dominio.

## 5. Fase 1 — Crear la máquina virtual e instalar Windows Server

1. Crear una VM de generación 2 con 2 vCPU, 4 GB de RAM y disco de 60 GB.
2. Conectar el adaptador a la red interna `192.168.10.0/24`.
3. Montar la ISO de evaluación y arrancar desde ella.
4. Seleccionar idioma, formato de hora y teclado; elegir **Instalar ahora**.
5. Elegir **Windows Server Standard (Desktop Experience)** y aceptar los términos.
6. Elegir **Personalizada: instalar solo el sistema operativo Microsoft Server (avanzado)**.
7. Seleccionar el disco de 60 GB y continuar.
8. Establecer la contraseña del administrador local. Anotarla en el gestor de secretos del laboratorio.
9. Iniciar sesión como administrador y esperar a que abra Server Manager.

**Verificación:** `Get-ComputerInfo | Select-Object CsName, WindowsProductName, WindowsVersion` debe mostrar una edición Standard o Datacenter y la versión instalada.

## 6. Fase 2 — Configuración inicial

Ejecutar en PowerShell como administrador. Reemplazar `"Ethernet"` si el adaptador tiene otro nombre (`Get-NetAdapter`).

```powershell
# Nombre definitivo; el equipo se reinicia
Rename-Computer -NewName "SRV-FS01" -Restart
```

Después del reinicio:

```powershell
$if = "Ethernet"
Set-NetIPInterface -InterfaceAlias $if -Dhcp Disabled
New-NetIPAddress -InterfaceAlias $if `
    -IPAddress 192.168.10.11 `
    -PrefixLength 24 `
    -DefaultGateway 192.168.10.1
Set-DnsClientServerAddress -InterfaceAlias $if `
    -ServerAddresses 192.168.10.1
Set-TimeZone -Id "SA Pacific Standard Time"
Enable-PSRemoting -Force
```

Verificar:

```powershell
Get-NetIPConfiguration -InterfaceAlias $if
Get-TimeZone
Test-WSMan localhost
Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 5
```

**Resultado esperado:** IP `192.168.10.11/24`, gateway `192.168.10.1`, DNS `192.168.10.1`, zona UTC-5 y WinRM operativo.

**Nota:** en el módulo 07 el DNS se cambiará a `192.168.10.10`. No configurar DNS públicos en un futuro servidor miembro.

## 7. Fase 3 — Preparar el disco de datos

Agregar a la VM un segundo disco de 20 GB y arrancar el servidor.

```powershell
Get-Disk
```

Confirmar que el disco nuevo es el número 1 y que está `RAW` u `Offline`. Después:

```powershell
Initialize-Disk -Number 1 -PartitionStyle GPT
New-Partition -DiskNumber 1 -UseMaximumSize -DriveLetter D
Format-Volume -DriveLetter D `
    -FileSystem NTFS `
    -NewFileSystemLabel "Datos" `
    -AllocationUnitSize 65536 `
    -Confirm:$false
Get-Volume -DriveLetter D
```

**Advertencia:** si el número de disco no coincide, detenerse. `Initialize-Disk` y `Format-Volume` destruyen la información del disco seleccionado. En un servidor real, verificar el número con la consola del hipervisor o del arreglo de discos y tener respaldo.

**Resultado esperado:** volumen `D:` NTFS, etiqueta `Datos`, aproximadamente 20 GB.

## 8. Fase 4 — Instalar roles y características

```powershell
Install-WindowsFeature -Name File-Services -IncludeManagementTools
Install-WindowsFeature -Name FS-Resource-Manager -IncludeManagementTools
Install-WindowsFeature -Name Windows-Server-Backup -IncludeManagementTools

Get-WindowsFeature -Name File-Services, FS-Resource-Manager, Windows-Server-Backup |
    Select-Object Name, InstallState
```

**Resultado esperado:** los tres componentes en estado `Installed`.

Si `Install-WindowsFeature` indica que hace falta reiniciar, hacerlo antes de continuar y volver a verificar.

## 9. Fase 5 — Usuarios y grupos locales

En grupo de trabajo se usan grupos locales. En el módulo 07 se reemplazarán por grupos de dominio.

```powershell
$groups = @(
    @{ Name = "Finanzas-Local";  Description = "Usuarios de Finanzas" },
    @{ Name = "Ventas-Local";    Description = "Usuarios de Ventas" },
    @{ Name = "TI-Local";        Description = "Usuarios de TI" },
    @{ Name = "Direccion-Local"; Description = "Dirección y gerencia" },
    @{ Name = "FS-Admins";       Description = "Administradores del servidor de archivos" }
)

foreach ($g in $groups) {
    if (-not (Get-LocalGroup -Name $g.Name -ErrorAction SilentlyContinue)) {
        New-LocalGroup -Name $g.Name -Description $g.Description
    }
}
```

Crear el grupo de administración y agregar la cuenta administradora local:

```powershell
$adminUser = Get-LocalUser | Where-Object { $_.SID.Value -like "*-500" }
Add-LocalGroupMember -Group "FS-Admins" -Member $adminUser
```

Crear usuarios de prueba. Se solicita una contraseña por usuario; debe ser temporal y distinta de cualquier contraseña real. En un laboratorio aislado se puede usar una misma contraseña temporal, pero en producción cada cuenta debe tener una contraseña única y se debe forzar el cambio.

```powershell
$users = @(
    @{ Name = "atorres";  FullName = "Ana Torres";   Group = "Finanzas-Local" },
    @{ Name = "jlopez";   FullName = "Jorge López";  Group = "Ventas-Local" },
    @{ Name = "msalas";   FullName = "María Salas";  Group = "TI-Local" },
    @{ Name = "rquispe";  FullName = "Rosa Quispe";  Group = "Direccion-Local" },
    @{ Name = "soporte-admin"; FullName = "Soporte Administrativo"; Group = "FS-Admins" }
)

foreach ($u in $users) {
    if (-not (Get-LocalUser -Name $u.Name -ErrorAction SilentlyContinue)) {
        $pw = Read-Host -AsSecureString "Contraseña temporal para $($u.Name)"
        New-LocalUser -Name $u.Name `
            -FullName $u.FullName `
            -Description "Cuenta de laboratorio" `
            -Password $pw `
            -AccountNeverExpires
    }
    Add-LocalGroupMember -Group $u.Group -Member $u.Name
}
```

Verificar:

```powershell
Get-LocalUser | Select-Object Name, Enabled, LastLogon
Get-LocalGroup
Get-LocalGroupMember -Group "FS-Admins"
```

## 10. Fase 6 — Crear carpetas y aplicar permisos NTFS

```powershell
$folders = @("Finanzas", "Ventas", "TI", "Publico")
foreach ($f in $folders) {
    New-Item -Path "D:\Datos\$f" -ItemType Directory -Force | Out-Null
}

# Finanzas: administradores full, Finanzas modifica, Dirección lee
icacls "D:\Datos\Finanzas" /inheritance:r
icacls "D:\Datos\Finanzas" /grant "*S-1-5-32-544:(OI)(CI)F"
icacls "D:\Datos\Finanzas" /grant "SRV-FS01\Finanzas-Local:(OI)(CI)M"
icacls "D:\Datos\Finanzas" /grant "SRV-FS01\Direccion-Local:(OI)(CI)RX"

# Ventas
icacls "D:\Datos\Ventas" /inheritance:r
icacls "D:\Datos\Ventas" /grant "*S-1-5-32-544:(OI)(CI)F"
icacls "D:\Datos\Ventas" /grant "SRV-FS01\Ventas-Local:(OI)(CI)M"
icacls "D:\Datos\Ventas" /grant "SRV-FS01\Direccion-Local:(OI)(CI)RX"

# TI: solo TI y administradores
icacls "D:\Datos\TI" /inheritance:r
icacls "D:\Datos\TI" /grant "*S-1-5-32-544:(OI)(CI)F"
icacls "D:\Datos\TI" /grant "SRV-FS01\TI-Local:(OI)(CI)M"

# Público: todos leen, TI modifica
icacls "D:\Datos\Publico" /inheritance:r
icacls "D:\Datos\Publico" /grant "*S-1-5-32-544:(OI)(CI)F"
icacls "D:\Datos\Publico" /grant "*S-1-5-32-545:(OI)(CI)RX"
icacls "D:\Datos\Publico" /grant "SRV-FS01\TI-Local:(OI)(CI)M"
```

`*S-1-5-32-544` es el grupo Administradores y `*S-1-5-32-545` es Usuarios, sin depender del idioma del sistema operativo.

Verificar:

```powershell
icacls "D:\Datos\Finanzas"
(Get-Acl "D:\Datos\Finanzas").Access |
    Format-Table IdentityReference, FileSystemRights, IsInherited
```

**Resultado esperado:** Finanzas y Dirección aparecen con permisos explícitos; la herencia está deshabilitada; Administradores conserva control total.

## 11. Fase 7 — Publicar recursos SMB

```powershell
New-SmbShare -Name "Finanzas" -Path "D:\Datos\Finanzas" `
    -Description "Documentos de Finanzas" `
    -FullAccess "SRV-FS01\FS-Admins"

New-SmbShare -Name "Ventas" -Path "D:\Datos\Ventas" `
    -Description "Documentos de Ventas" `
    -FullAccess "SRV-FS01\FS-Admins"

New-SmbShare -Name "TI" -Path "D:\Datos\TI" `
    -Description "Documentos de TI" `
    -FullAccess "SRV-FS01\FS-Admins"

New-SmbShare -Name "Publico" -Path "D:\Datos\Publico" `
    -Description "Documentos públicos" `
    -FullAccess "SRV-FS01\FS-Admins"
```

Asignar permisos de share:

```powershell
Grant-SmbShareAccess -Name "Finanzas" -AccountName "SRV-FS01\Finanzas-Local" -AccessRight Change -Force
Grant-SmbShareAccess -Name "Finanzas" -AccountName "SRV-FS01\Direccion-Local" -AccessRight Read -Force
Grant-SmbShareAccess -Name "Ventas" -AccountName "SRV-FS01\Ventas-Local" -AccessRight Change -Force
Grant-SmbShareAccess -Name "Ventas" -AccountName "SRV-FS01\Direccion-Local" -AccessRight Read -Force
Grant-SmbShareAccess -Name "TI" -AccountName "SRV-FS01\TI-Local" -AccessRight Change -Force
Grant-SmbShareAccess -Name "Publico" -AccountName "*S-1-5-32-545" -AccessRight Read -Force
Grant-SmbShareAccess -Name "Publico" -AccountName "SRV-FS01\TI-Local" -AccessRight Change -Force
```

Si `Grant-SmbShareAccess` rechaza el SID, usar el nombre `SRV-FS01\Usuarios` o el nombre localizado del grupo Usuarios.

Activar enumeración basada en acceso en las carpetas departamentales:

```powershell
Set-SmbShare -Name "Finanzas" -FolderEnumerationMode AccessBased -Force
Set-SmbShare -Name "Ventas" -FolderEnumerationMode AccessBased -Force
Set-SmbShare -Name "TI" -FolderEnumerationMode AccessBased -Force
Set-SmbShare -Name "Publico" -FolderEnumerationMode Unrestricted -Force
```

Verificar:

```powershell
Get-SmbShare | Format-Table Name, Path, Description
Get-SmbShareAccess -Name "Finanzas"
Get-SmbShareAccess -Name "Publico"
```

**Resultado esperado:** cuatro shares; Finanzas con Change para Finanzas y Read para Dirección; Público con Read para Usuarios y Change para TI.

## 12. Fase 8 — Configurar cuotas FSRM

Se usa una cuota de 500 MB para poder probar el bloqueo sin llenar el disco. En producción, Finanzas tendría 20 GB.

```powershell
New-FsrmQuota -Path "D:\Datos\Finanzas" `
    -Size 500MB `
    -Description "Cuota de laboratorio - Finanzas"

New-FsrmQuota -Path "D:\Datos\Ventas" `
    -Size 750MB `
    -SoftLimit `
    -Description "Cuota de laboratorio - Ventas"
```

Verificar:

```powershell
Get-FsrmQuota | Format-Table Path, Size, Usage, SoftLimit
```

Probar la cuota dura creando un archivo mayor al límite:

```powershell
fsutil file createnew "D:\Datos\Finanzas\prueba-grande.bin" 600000000
```

**Resultado esperado:** el comando falla por espacio insuficiente o el archivo no alcanza los 600 MB. La cuota de Finanzas es dura y bloquea la escritura al llegar a 500 MB. La de Ventas es blanda y solo advierte.

Eliminar el archivo de prueba si se creó parcialmente:

```powershell
Remove-Item "D:\Datos\Finanzas\prueba-grande.bin" -Force -ErrorAction SilentlyContinue
```

## 13. Fase 9 — Habilitar auditoría

Habilitar la política de auditoría. El nombre de la subcategoría depende del idioma; consultar con `auditpol /list /subcategory:*`.

```powershell
auditpol /get /category:*
auditpol /set /subcategory:"File System" /success:enable /failure:enable
```

Aplicar una SACL a Finanzas para registrar escrituras exitosas:

```powershell
$path = "D:\Datos\Finanzas"
$acl = Get-Acl $path
$rule = New-Object System.Security.AccessControl.FileSystemAuditRule(
    "SRV-FS01\Finanzas-Local",
    [System.Security.AccessControl.FileSystemRights]::Write,
    [System.Security.AccessControl.InheritanceFlags]"ContainerInherit, ObjectInherit",
    [System.Security.AccessControl.PropagationFlags]::None,
    [System.Security.AccessControl.AuditFlags]::Success)
$acl.AddAuditRule($rule)
Set-Acl -Path $path -AclObject $acl
```

Generar actividad como `atorres` (desde el cliente o con `runas`) y revisar:

```powershell
Get-WinEvent -FilterHashtable @{
    LogName = "Security"; Id = 4663
} -MaxEvents 10 |
    Format-Table TimeCreated, Id, Message -Wrap
```

**Resultado esperado:** eventos 4663 con la cuenta `atorres` o el grupo Finanzas y la ruta del archivo creado.

## 14. Fase 10 — Probar desde el cliente

En CL01 (`192.168.10.50`), con la misma red interna:

```powershell
Test-NetConnection 192.168.10.11 -Port 445
net use F: \\SRV-FS01\Finanzas /user:SRV-FS01\atorres *
Set-Content -Path "F:\prueba-atorres.txt" -Value "Acceso correcto de Finanzas"
Get-Content "F:\prueba-atorres.txt"
```

Cerrar la sesión y probar con Dirección:

```powershell
net use F: /delete
net use F: \\SRV-FS01\Finanzas /user:SRV-FS01\rquispe *
Get-Content "F:\prueba-atorres.txt"
Set-Content -Path "F:\prueba-direccion.txt" -Value "No debería poder escribir"
```

**Resultado esperado:** `atorres` lee y escribe; `rquispe` lee pero recibe "Acceso denegado" al intentar escribir. Si `rquispe` puede escribir, revisar permisos NTFS y SMB, y confirmar que no pertenece a Finanzas.

Probar que un usuario de Ventas no ve la carpeta Finanzas si ABE está activo:

```powershell
net use F: /delete
net use F: \\SRV-FS01\Finanzas /user:SRV-FS01\jlopez *
```

**Resultado esperado:** acceso denegado, porque Ventas no tiene permiso sobre Finanzas.

## 15. Fase 11 — Respaldo y restauración

Agregar un tercer disco de 20 GB, inicializarlo como `E:` y formatearlo NTFS:

```powershell
Get-Disk
Initialize-Disk -Number 2 -PartitionStyle GPT
New-Partition -DiskNumber 2 -UseMaximumSize -DriveLetter E
Format-Volume -DriveLetter E -FileSystem NTFS -NewFileSystemLabel "Respaldo" -Confirm:$false
```

Crear un archivo de prueba y respaldar el volumen de datos:

```powershell
Set-Content -Path "D:\Datos\Finanzas\respaldo-prueba.txt" `
    -Value "Contenido para probar restauración"
wbadmin start backup -backupTarget:E: -include:D: -quiet
wbadmin get versions
```

Anotar la versión devuelta. Simular pérdida:

```powershell
Remove-Item "D:\Datos\Finanzas\respaldo-prueba.txt" -Force
```

Restaurar a una carpeta temporal:

```powershell
New-Item -Path "C:\Restore" -ItemType Directory -Force
wbadmin start recovery -version:<VERSION_ANOTADA> `
    -itemType:File `
    -items:D:\Datos\Finanzas\respaldo-prueba.txt `
    -recoveryTarget:C:\Restore `
    -quiet
Get-Content "C:\Restore\D:\Datos\Finanzas\respaldo-prueba.txt"
```

La ruta exacta de restauración puede variar; usar `wbadmin get items -version:<VERSION>` para confirmar la estructura. **Resultado esperado:** el archivo restaurado existe y su contenido coincide.

**Advertencia:** no restaurar directamente sobre la carpeta original durante la práctica. La restauración se valida en `C:\Restore` y luego se documenta.

## 16. Fase 12 — Administración remota (opcional)

Desde CL01, con RSAT o PowerShell:

```powershell
$cred = Get-Credential "SRV-FS01\soporte-admin"
Test-WSMan 192.168.10.11
Invoke-Command -ComputerName 192.168.10.11 -Credential $cred -ScriptBlock {
    Get-SmbShare
    Get-FsrmQuota
    Get-Volume
}
```

Probar RDP desde CL01: `mstsc /v:192.168.10.11`. La conexión debe funcionar solo desde la red interna y con NLA.

**WAC opcional:** instalar Windows Admin Center en una estación de administración (no en SRV-FS01), agregar el servidor por nombre o IP y verificar el panel de rendimiento y los shares. No exponer WAC a Internet.

## 17. Verificación final

| Elemento | Comando | Criterio |
|---|---|---|
| Nombre | `hostname` | `SRV-FS01` |
| IP | `Get-NetIPAddress -AddressFamily IPv4` | `192.168.10.11/24` |
| Disco de datos | `Get-Volume -DriveLetter D` | NTFS, Healthy |
| Roles | `Get-WindowsFeature File-Services, FS-Resource-Manager` | Installed |
| Shares | `Get-SmbShare` | Finanzas, Ventas, TI, Publico |
| Permisos | `Get-SmbShareAccess` | Grupos correctos, sin Everyone Full |
| NTFS | `icacls D:\Datos\Finanzas` | Finanzas M, Dirección RX |
| Cuota | `Get-FsrmQuota` | 500 MB dura, 750 MB blanda |
| Auditoría | `auditpol /get` + evento 4663 | Auditoría activa y evento registrado |
| Acceso | `net use` desde CL01 | atorres escribe, rquispe solo lee |
| Respaldo | `wbadmin get versions` | Versión creada |
| Restauración | archivo en `C:\Restore` | Contenido correcto |
| Remoto | `Test-WSMan` / `mstsc` | WinRM y RDP operativos |

## 18. Errores frecuentes y solución

| Error | Causa | Solución |
|---|---|---|
| `New-NetIPAddress` falla porque ya existe IP | DHCP todavía activo | `Set-NetIPInterface -Dhcp Disabled` y repetir |
| El disco no aparece | Disco offline o no conectado | Revisar hipervisor y `Set-Disk -IsOffline $false` |
| `Initialize-Disk` falla | Disco ya inicializado | Verificar `PartitionStyle`; no borrar sin respaldo |
| `New-SmbShare` indica ruta inexistente | Carpeta no creada | Crear con `New-Item` |
| Acceso denegado a pesar del share | NTFS o grupo incorrecto | Revisar `icacls`, `whoami /groups`, cerrar sesión |
| ABE no oculta carpetas | Modo mal aplicado o permisos heredados | `Get-SmbShare`, corregir `FolderEnumerationMode` |
| La cuota no bloquea | Cuota blanda o ruta distinta | Revisar `SoftLimit` y `Path` |
| No hay eventos de auditoría | Política o SACL ausente | `auditpol`, revisar auditoría de la carpeta |
| `wbadmin` falla | Destino en el mismo disco o sin espacio | Usar disco separado y verificar espacio |
| No se puede restaurar | Versión mal escrita | Copiar exactamente la salida de `wbadmin get versions` |

## 19. Entregables

1. Ficha del servidor con edición, versión, IP, discos y responsable.
2. Captura de la selección de edición e instalación.
3. Salida de `Get-Disk`, `Get-Volume` y `Get-NetIPConfiguration`.
4. Matriz de accesos con share, grupo, permiso SMB, permiso NTFS y justificación.
5. Evidencia de la cuota dura y de la cuota blanda.
6. Captura del evento 4663 generado por la auditoría.
7. Prueba de acceso desde CL01 con dos usuarios distintos.
8. Evidencia del respaldo y de la restauración.
9. Bitácora de comandos con fecha, resultado y errores encontrados.
10. Lista de verificación de seguridad del servidor.

## 20. Limpieza y consideraciones de seguridad

- Tomar una instantánea de la VM al finalizar y conservarla para el módulo 07.
- Eliminar los archivos de prueba de `D:\Datos` y `C:\Restore`.
- Si no se conserva el laboratorio, eliminar usuarios, grupos y shares creados.
- No reutilizar las contraseñas temporales en ningún sistema real.
- Mantener la red interna aislada; no conectar la VM directamente a Internet con RDP abierto.
- Desactivar o apagar las VM al terminar para liberar recursos.
- Documentar las direcciones IP para evitar conflictos con el laboratorio de Active Directory.
- Revisar que SMBv1 permanezca deshabilitado y que el firewall esté activo.

## 21. Criterios de evaluación

| Criterio | Peso | Evidencia |
|---|---|---|
| Instalación y configuración inicial | 20 % | Ficha, IP, nombre, hora |
| Disco y volumen de datos | 15 % | `Get-Disk`, `Get-Volume` |
| Permisos SMB y NTFS | 25 % | Matriz y pruebas de acceso |
| Cuotas y auditoría | 15 % | `Get-FsrmQuota`, evento 4663 |
| Respaldo y restauración | 15 % | `wbadmin`, archivo restaurado |
| Documentación y seguridad | 10 % | Bitácora y checklist |

La aprobación requiere que las pruebas de acceso se comporten como se describe: Finanzas escribe, Dirección solo lee, Ventas no accede a Finanzas y Público es legible por Usuarios.
