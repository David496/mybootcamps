# Lección 02 — Roles, servicios, almacenamiento y SMB

## Introducción y objetivos

Un servidor de archivos se compone de varias capas que deben funcionar juntas: el rol que expone el servicio, el disco que almacena los datos, el sistema de archivos que aplica permisos, el recurso compartido que publica la carpeta en la red y los controles de cuota y auditoría que limitan y registran el uso. Si una capa falla, el usuario solo ve "acceso denegado" o "no hay espacio", pero el diagnóstico correcto exige revisar cada nivel.

Esta lección construye el servidor **SRV-FS01** como servidor de archivos de Andes Soluciones S.A.C. Se instalan roles, se prepara un disco de datos, se crean carpetas departamentales, se publican por SMB, se aplican permisos NTFS, se configuran cuotas FSRM y se habilita la auditoría de acceso.

Al terminar, el estudiante podrá:

- Explicar la diferencia entre rol, servicio de rol y característica.
- Instalar, verificar y quitar roles con PowerShell.
- Administrar servicios y entender sus dependencias.
- Inicializar discos, crear volúmenes y elegir entre NTFS y ReFS.
- Diseñar una matriz de permisos SMB y NTFS con mínimo privilegio.
- Crear recursos compartidos y verificar sus permisos efectivos.
- Configurar cuotas FSRM y auditoría de objetos.
- Diagnosticar los fallos más comunes de acceso y almacenamiento.

## 1. Roles, servicios de rol y características

Un **rol** es la función principal del servidor. Un **servicio de rol** es una parte opcional dentro de ese rol. Una **característica** es un componente de apoyo que no define por sí solo el propósito del servidor.

| Concepto | Ejemplo | Observación |
|---|---|---|
| Rol | File Services | Convierte al servidor en servidor de archivos |
| Servicio de rol | File Server Resource Manager | Añade cuotas, filtros e informes |
| Característica | Windows Server Backup | Respaldo del sistema, no define el rol |
| Rol | Active Directory Domain Services | Se estudia en el módulo 07 |
| Característica | Telnet Client | Herramienta de diagnóstico; no se instala por defecto |

Los nombres técnicos que usa PowerShell no siempre coinciden con el nombre visible en Server Manager. `File-Services` es el rol; `FS-FileServer` y `FS-Resource-Manager` son servicios de rol; `Windows-Server-Backup` es una característica.

### Consultar roles y características

```powershell
Get-WindowsFeature
```

La salida muestra `Display Name`, `Name`, `Install State` y `Feature Type`. Para filtrar:

```powershell
Get-WindowsFeature -Name FS-*
Get-WindowsFeature | Where-Object InstallState -eq "Installed"
Get-WindowsFeature | Where-Object Name -like "*Backup*"
```

Estados posibles: `Available` (disponible), `Installed` (instalado) y `Removed` (binarios quitados). Una característica `Removed` requiere especificar la fuente de instalación (`-Source`) para volver a instalarla.

### Instalar el servidor de archivos y FSRM

```powershell
Install-WindowsFeature -Name File-Services -IncludeManagementTools
Install-WindowsFeature -Name FS-Resource-Manager -IncludeManagementTools
```

`-IncludeManagementTools` instala las consolas y módulos de administración. En Server Core no hay consola local, pero las herramientas quedan disponibles para administración remota.

Verificar:

```powershell
Get-WindowsFeature -Name File-Services, FS-Resource-Manager |
    Select-Object Name, InstallState
```

Salida esperada:

```text
Name                  InstallState
----                  ------------
File-Services            Installed
FS-Resource-Manager      Installed
```

### Quitar un rol

```powershell
Uninstall-WindowsFeature -Name FS-Resource-Manager -IncludeManagementTools
```

Quitar un rol no elimina los datos de las carpetas, pero sí deja de prestar el servicio. Antes de quitar un rol, revisar dependencias, respaldar la configuración y confirmar que ningún usuario depende de él.

## 2. Servicios de Windows

Un servicio es un proceso que se ejecuta en segundo plano, con una cuenta, un tipo de inicio y dependencias. El servicio `LanmanServer` implementa el servidor SMB; `LanmanWorkstation` implementa el cliente SMB. Detener `LanmanServer` corta todos los accesos a recursos compartidos del equipo.

### Consultar y controlar servicios

```powershell
Get-Service -Name LanmanServer
Get-Service | Where-Object { $_.Status -eq "Stopped" -and $_.StartType -eq "Automatic" }
Get-Service -Name LanmanServer | Select-Object Name, DisplayName, Status, StartType
```

Cambiar el tipo de inicio y arrancar:

```powershell
Set-Service -Name LanmanServer -StartupType Automatic
Start-Service -Name LanmanServer
Restart-Service -Name LanmanServer -Force
```

`-Force` reinicia aunque haya dependencias. En un servidor de archivos, reiniciar `LanmanServer` interrumpe las sesiones SMB; debe hacerse en ventana de mantenimiento.

Dependencias:

```powershell
Get-Service -Name LanmanServer -DependentServices
Get-Service -Name LanmanServer -RequiredServices
```

Detalles del servicio y cuenta de ejecución:

```powershell
Get-CimInstance Win32_Service -Filter "Name='LanmanServer'" |
    Select-Object Name, State, StartMode, StartName, PathName
sc.exe qc LanmanServer
sc.exe query LanmanServer
```

`sc.exe qc` muestra el tipo, el inicio, la cuenta y las dependencias. No confundir `sc.exe` (Service Control) con `sc` de PowerShell, que es un alias de `Set-Content`.

### Cuentas de servicio

Los servicios pueden ejecutarse como `LocalSystem`, `LocalService`, `NetworkService` o una cuenta dedicada. Para servicios de aplicación que necesitan acceso a recursos de red se prefieren cuentas de servicio administradas por grupo (gMSA) o cuentas virtuales, no cuentas de usuario con contraseña que caduca y queda escrita en algún script.

No cambiar la cuenta de un servicio sin revisar los permisos del recurso que utiliza. Un servicio que antes funcionaba con `LocalSystem` puede fallar con una cuenta de menor privilegio si no se le conceden los derechos necesarios.

## 3. Almacenamiento: discos, particiones y volúmenes

Antes de crear un volumen hay que entender tres conceptos:

- **Disco:** dispositivo físico o virtual que el sistema ve como una unidad.
- **Partición:** división lógica del disco descrita en la tabla de particiones.
- **Volumen:** partición con un sistema de archivos y, normalmente, una letra de unidad.

### MBR y GPT

| Característica | MBR | GPT |
|---|---|---|
| Tamaño máximo de disco | 2 TB | Muy superior (hasta 9.4 ZB teóricos) |
| Particiones primarias | 4 | 128 en Windows |
| Tabla de respaldo | No | Sí, al final del disco |
| UEFI | No recomendado | Recomendado |
| Uso actual | Legado | Estándar en servidores nuevos |

### Sistemas de archivos

| Sistema | Uso recomendado | Características |
|---|---|---|
| NTFS | Sistema, datos generales, archivos compartidos | Permisos, auditoría, cuotas de volumen, compresión, cifrado |
| ReFS | Grandes volúmenes de datos, virtualización, copias de seguridad | Resiliencia, integridad, escalabilidad; no es de arranque |
| exFAT | Medios extraíbles | Sin permisos NTFS ni auditoría avanzada |

Para el servidor de archivos de Andes se usa NTFS en el volumen de datos. ReFS es una opción válida para repositorios grandes, pero no para el volumen del sistema y no es compatible con todas las características de NTFS.

### RAID y Storage Spaces

| Nivel | Discos mínimos | Tolerancia a fallos | Capacidad útil | Uso |
|---|---|---|---|---|
| RAID 0 | 2 | Ninguna | 100 % | Rendimiento, nunca datos críticos |
| RAID 1 | 2 | 1 disco | 50 % | Sistema operativo o datos pequeños |
| RAID 5 | 3 | 1 disco | N-1 discos | Lectura intensiva, datos generales |
| RAID 6 | 4 | 2 discos | N-2 discos | Mayor protección, escritura moderada |
| RAID 10 | 4 | 1 por espejo | 50 % | Bases de datos y alta exigencia |

Windows Server ofrece Storage Spaces, que agrupa discos en un pool y crea discos virtuales con resiliencia Simple (sin redundancia), Mirror (espejo) o Parity (paridad). No es lo mismo que un RAID de hardware: la controladora y el firmware del servidor pueden ofrecer caché, batería y gestión propia. En un servidor virtual, la redundancia real la proporciona el almacenamiento del hipervisor o del arreglo físico; el RAID dentro de la VM no protege contra la pérdida del host.

## 4. Preparar el disco de datos

### Advertencia

`Initialize-Disk`, `Clear-Disk`, `Format-Volume` y `Remove-Partition` destruyen datos. Antes de ejecutar cualquier comando de disco:

1. Confirmar el número de disco con `Get-Disk` y compararlo con la consola del hipervisor.
2. Verificar que el disco no contiene datos ni volúmenes activos.
3. Tener respaldo y autorización del responsable del servidor.
4. Documentar el estado anterior.

### Procedimiento

```powershell
Get-Disk
```

Salida de ejemplo:

```text
Number FriendlyName            OperationalStatus PartitionStyle    Size
------ ------------            ----------------- ------------    ----
0      Virtual Disk            Online            GPT           60 GB
1      Virtual Disk            Offline           RAW           20 GB
```

Inicializar el disco 1, crear una partición que use todo el espacio y formatear:

```powershell
Initialize-Disk -Number 1 -PartitionStyle GPT
New-Partition -DiskNumber 1 -UseMaximumSize -DriveLetter D
Format-Volume -DriveLetter D `
    -FileSystem NTFS `
    -NewFileSystemLabel "Datos" `
    -AllocationUnitSize 65536 `
    -Confirm:$false
```

Verificar:

```powershell
Get-Disk -Number 1
Get-Partition -DiskNumber 1
Get-Volume -DriveLetter D
```

Salida esperada de `Get-Volume`:

```text
DriveLetter FriendlyName FileSystemType DriveType HealthStatus OperationalStatus SizeRemaining Size
----------- ------------ -------------- --------- ------------ ----------------- ------------- ----
D           Datos        NTFS           Fixed     Healthy      OK                     19.8 GB 20 GB
```

### Cambiar letra o punto de montaje

```powershell
Set-Partition -DriveLetter D -NewDriveLetter E
```

Para montar un volumen en una carpeta vacía, en lugar de una letra:

```powershell
New-Item -Path "C:\Datos" -ItemType Directory
Add-PartitionAccessPath -DiskNumber 1 -PartitionNumber 2 -AccessPath "C:\Datos"
```

En servidores con muchos volúmenes, los puntos de montaje evitan quedarse sin letras y facilitan la organización. La ruta sigue siendo local; los usuarios acceden por SMB.

### Discos offline o de solo lectura

```powershell
Get-Disk | Select-Object Number, OperationalStatus, IsOffline, IsReadOnly
Set-Disk -Number 1 -IsOffline $false
Set-Disk -Number 1 -IsReadOnly $false
```

Un disco puede aparecer offline después de moverlo desde otro servidor o por una política de almacenamiento. Ponerlo online no corrige un problema de hardware; solo cambia el estado lógico.

## 5. Permisos NTFS

NTFS aplica una ACL (Access Control List, lista de control de acceso) a cada archivo y carpeta. Cada entrada (ACE) indica un principal, un tipo (permitir o denegar), los permisos y la herencia.

| Permiso NTFS | Incluye |
|---|---|
| Lectura | Ver archivos, leer datos, atributos y permisos |
| Escritura | Crear archivos y carpetas, escribir datos |
| Modificar | Lectura + escritura + eliminación |
| Control total | Todo, incluido cambiar permisos y tomar posesión |
| Lectura y ejecución | Ver y ejecutar programas |

### Herencia

Por defecto, una carpeta hija hereda los permisos de la carpeta padre. Romper la herencia permite permisos distintos, pero puede dejar accesos inconsistentes. La regla profesional es: diseñar la estructura de carpetas antes de asignar permisos, aplicar permisos en la raíz de cada departamento y dejar que la herencia haga el resto.

### `icacls`

`icacls` es la herramienta de línea de comandos para ver y modificar ACL. Es más portable que la interfaz gráfica y queda registrada en la documentación.

```powershell
New-Item -Path "D:\Datos\Finanzas" -ItemType Directory -Force

# Quitar la herencia y conservar solo los permisos explícitos actuales
icacls "D:\Datos\Finanzas" /inheritance:r

# Conceder control total a administradores y modificar al grupo de Finanzas
icacls "D:\Datos\Finanzas" /grant "ANDES\Domain Admins:(OI)(CI)F"
icacls "D:\Datos\Finanzas" /grant "ANDES\GG-Finanzas:(OI)(CI)M"
icacls "D:\Datos\Finanzas" /grant "ANDES\GG-Direccion:(OI)(CI)RX"

# Verificar
icacls "D:\Datos\Finanzas"
```

Códigos útiles de `icacls`:

| Código | Significado |
|---|---|
| `F` | Control total |
| `M` | Modificar |
| `RX` | Lectura y ejecución |
| `R` | Lectura |
| `W` | Escritura |
| `D` | Eliminar |
| `(OI)` | Heredar a objetos (archivos) |
| `(CI)` | Heredar a contenedores (carpetas) |
| `(IO)` | Solo herencia, no se aplica al objeto actual |

Para quitar un permiso:

```powershell
icacls "D:\Datos\Finanzas" /remove "ANDES\GG-Ventas"
```

Para reemplazar permisos de forma masiva (con cuidado):

```powershell
icacls "D:\Datos\Finanzas" /reset /T /C
```

`/reset` restaura la herencia y elimina permisos explícitos. Es una operación destructiva para la configuración de seguridad; no se ejecuta sin respaldo de la ACL.

### `Get-Acl` y `Set-Acl`

```powershell
$acl = Get-Acl "D:\Datos\Finanzas"
$acl.Access |
    Format-Table IdentityReference, FileSystemRights,
                 AccessControlType, IsInherited, InheritanceFlags
```

`Get-Acl` muestra las entradas, pero no calcula el acceso efectivo. Para saber si un usuario concreto puede escribir, hay que considerar todos sus grupos, los permisos heredados, las entradas de denegación y el token de acceso vigente.

### Permisos efectivos

El permiso efectivo es la suma de los permisos concedidos a la cuenta y a todos sus grupos, menos las denegaciones. Una denegación explícita siempre gana. Por eso las denegaciones se usan solo cuando no existe otra alternativa y se documentan.

En Windows, el token de acceso se construye al iniciar sesión. Si se agrega un usuario a un grupo, debe cerrar sesión y volver a entrar para que el nuevo grupo aparezca en el token. `whoami /groups` permite verificarlo.

## 6. Recursos compartidos SMB

Un recurso compartido publica una carpeta local en la red mediante SMB. El acceso final depende de dos capas:

1. **Permiso compartido (share):** controla la conexión al recurso.
2. **Permiso NTFS:** controla el acceso al contenido en disco.

El resultado es el más restrictivo de ambos. Si el share concede Control total pero NTFS solo Lectura, el usuario no podrá escribir. Si el share concede Lectura y NTFS Modificar, el usuario tampoco podrá escribir.

### Crear un recurso compartido

```powershell
New-SmbShare -Name "Finanzas" `
    -Path "D:\Datos\Finanzas" `
    -Description "Documentos del área de Finanzas" `
    -FullAccess "ANDES\Domain Admins"
```

El comando crea el share y una ACL SMB inicial. Para conceder acceso a los grupos:

```powershell
Grant-SmbShareAccess -Name "Finanzas" `
    -AccountName "ANDES\GG-Finanzas" `
    -AccessRight Change -Force

Grant-SmbShareAccess -Name "Finanzas" `
    -AccountName "ANDES\GG-Direccion" `
    -AccessRight Read -Force
```

Valores de `-AccessRight`: `Read`, `Change`, `Full`.

### Consultar y modificar

```powershell
Get-SmbShare
Get-SmbShare -Name "Finanzas" | Format-List
Get-SmbShareAccess -Name "Finanzas"
```

Salida de ejemplo:

```text
Name        ScopeName AccountName           AccessControlType AccessRight
----        --------- ---------           ----------------- -----------
Finanzas    *         ANDES\Domain Admins   Allow             Full
Finanzas    *         ANDES\GG-Finanzas     Allow             Change
Finanzas    *         ANDES\GG-Direccion    Allow             Read
```

Cambiar descripción, límite de usuarios, enumeración y cifrado:

```powershell
Set-SmbShare -Name "Finanzas" `
    -Description "Finanzas - documentos confidenciales" `
    -ConcurrentUserLimit 50 `
    -FolderEnumerationMode AccessBased `
    -EncryptData $true `
    -Force
```

`FolderEnumerationMode AccessBased` activa la enumeración basada en acceso (ABE): el usuario solo ve las carpetas para las que tiene permiso. `EncryptData $true` cifra el tráfico SMB; requiere que el cliente soporte SMB 3.0 o superior.

Revocar y eliminar:

```powershell
Revoke-SmbShareAccess -Name "Finanzas" -AccountName "ANDES\GG-Direccion" -Force
Remove-SmbShare -Name "Finanzas" -Force
```

`Remove-SmbShare` elimina la publicación, no los archivos. Los datos siguen en `D:\Datos\Finanzas`.

### Sesiones y archivos abiertos

```powershell
Get-SmbSession
Get-SmbOpenFile
```

`Get-SmbSession` muestra usuarios conectados, equipo cliente y tiempo de conexión. `Get-SmbOpenFile` muestra archivos abiertos. Cerrar una sesión o un archivo puede provocar pérdida de datos; se hace solo con autorización y después de avisar al usuario.

```powershell
Close-SmbOpenFile -FileId 123456789 -Force
Close-SmbSession -ClientComputerName 192.168.10.50 -Force
```

### Seguridad SMB

```powershell
Get-SmbServerConfiguration |
    Select-Object EnableSMB1Protocol, EnableSMB2Protocol,
                  RequireSecuritySignature, EnableSecuritySignature,
                  EncryptData
```

Buenas prácticas:

- Deshabilitar SMBv1 salvo dependencia heredada documentada: `Set-SmbServerConfiguration -EnableSMB1Protocol $false -Force`.
- Habilitar firma SMB: `Set-SmbServerConfiguration -RequireSecuritySignature $true -Force`.
- Usar cifrado SMB para datos sensibles.
- Restringir el puerto 445 a la red de usuarios y administración; nunca a Internet.
- Revisar periódicamente shares, permisos y sesiones.

Deshabilitar SMBv1 puede romper equipos antiguos, impresoras o aplicaciones que solo soportan ese protocolo. El cambio se planifica, se prueba y se documenta.

## 7. Diseño de carpetas y permisos para Andes

| Carpeta | Share | Grupo con Modificar | Grupo con Lectura | Observaciones |
|---|---|---|---|---|
| `D:\Datos\Finanzas` | Finanzas | GG-Finanzas | GG-Direccion | ABE activo, cuota 20 GB |
| `D:\Datos\Ventas` | Ventas | GG-Ventas | GG-Direccion | ABE activo, cuota 30 GB |
| `D:\Datos\TI` | TI | GG-TI | Ninguno | Solo TI y administradores |
| `D:\Datos\Publico` | Publico | GG-TI | Domain Users | Lectura para toda la empresa |
| `D:\Datos\Bajas` | No se publica | Domain Admins | Ninguno | Retención de datos de exempleados |

Reglas del diseño:

1. Un share por departamento, con nombre estable y descripción clara.
2. Permisos asignados a grupos, nunca a usuarios individuales.
3. Grupo global para usuarios, grupo local de dominio para permisos de recurso (modelo AGDLP, explicado en el módulo 07).
4. Administradores con control total solo donde se justifique.
5. ABE en carpetas departamentales; desactivado en carpetas públicas.
6. Cuota por carpeta departamental.
7. Auditoría en las carpetas con información sensible.

En un servidor en grupo de trabajo, los grupos son locales (`SRV-FS01\Finanzas-Local`). En un servidor unido a dominio, se usan grupos de dominio (`ANDES\GG-Finanzas`). La lógica es la misma; cambia el origen de la identidad.

## 8. Cuotas con FSRM

Una cuota limita el espacio que puede ocupar una carpeta o un volumen. FSRM permite cuotas duras (bloquean la escritura al alcanzar el límite), cuotas blandas (solo advierten) y umbrales con notificaciones o acciones.

### Instalar FSRM

```powershell
Install-WindowsFeature -Name FS-Resource-Manager -IncludeManagementTools
Get-WindowsFeature -Name FS-Resource-Manager
```

### Crear una cuota dura

```powershell
New-FsrmQuota -Path "D:\Datos\Finanzas" `
    -Size 20GB `
    -Description "Cuota de Finanzas - 20 GB"
```

Sin `-SoftLimit`, la cuota es dura. Al alcanzar el tamaño, los usuarios no pueden guardar más datos en esa ruta.

### Crear una cuota blanda con umbral

```powershell
$threshold = New-FsrmQuotaThreshold -Percentage 90 -Action @(
    New-FsrmAction -Type Event -EventType Warning `
        -Body "La carpeta Finanzas superó el 90 % de su cuota."
)
New-FsrmQuota -Path "D:\Datos\Ventas" `
    -Size 30GB `
    -SoftLimit `
    -Threshold $threshold `
    -Description "Cuota de Ventas - 30 GB con aviso al 90 %"
```

### Consultar y modificar

```powershell
Get-FsrmQuota
Get-FsrmQuota -Path "D:\Datos\Finanzas" |
    Format-List Path, Size, Usage, SoftLimit, Description
Set-FsrmQuota -Path "D:\Datos\Finanzas" -Size 25GB
```

`Set-FsrmQuota` cambia el tamaño de una cuota existente. `Remove-FsrmQuota` elimina la cuota, no los archivos.

### Plantillas

```powershell
New-FsrmQuotaTemplate -Name "20 GB Departamento" -Size 20GB
New-FsrmQuota -Path "D:\Datos\Finanzas" -Template "20 GB Departamento"
```

Las plantillas facilitan aplicar la misma política a varias carpetas. Si se modifica una plantilla, se puede propagar el cambio a las cuotas derivadas con `Set-FsrmQuotaTemplate -UpdateDerived`.

### Sobre `Set-SmbQuota`

No existe un cmdlet nativo `Set-SmbQuota` en el módulo `SmbShare`. Las cuotas de carpetas compartidas se administran con FSRM (`New-FsrmQuota`, `Set-FsrmQuota`, `Get-FsrmQuota`). Si aparece documentación que menciona `Set-SmbQuota`, conviene verificar el módulo de origen: puede ser un módulo de terceros o una confusión con las cuotas de volumen de NTFS.

Las cuotas de volumen de NTFS se configuran con `fsutil quota` y son distintas de FSRM:

```powershell
fsutil quota query D:
fsutil quota modify D: 10737418240 12000000000
```

La primera cifra es el límite de advertencia y la segunda el límite duro, en bytes. FSRM es más flexible para cuotas por carpeta; las cuotas NTFS aplican por usuario en un volumen.

## 9. Auditoría de acceso a archivos

La auditoría registra quién intentó acceder a un objeto y con qué resultado. Requiere dos componentes:

1. Una **política de auditoría** habilitada en el sistema operativo.
2. Una **SACL** (System Access Control List) en la carpeta o archivo que se quiere auditar.

### Habilitar la política

```powershell
auditpol /get /category:*
auditpol /set /subcategory:"File System" /success:enable /failure:enable
```

En un sistema operativo en español, el nombre de la subcategoría puede ser "Sistema de archivos". Para conocer el nombre exacto:

```powershell
auditpol /list /subcategory:*
```

### Configurar la SACL

Por interfaz gráfica: clic derecho en la carpeta > **Propiedades** > **Seguridad** > **Avanzado** > **Auditoría** > **Agregar** > seleccionar el grupo > tipo **Éxito** > **Este equipo, subcarpetas y archivos** > permisos avanzados > marcar **Escritura** y **Eliminar** según la necesidad.

Por PowerShell:

```powershell
$path = "D:\Datos\Finanzas"
$acl = Get-Acl $path
$rule = New-Object System.Security.AccessControl.FileSystemAuditRule(
    "ANDES\GG-Finanzas",
    [System.Security.AccessControl.FileSystemRights]::Write,
    [System.Security.AccessControl.InheritanceFlags]"ContainerInherit, ObjectInherit",
    [System.Security.AccessControl.PropagationFlags]::None,
    [System.Security.AccessControl.AuditFlags]::Success)
$acl.AddAuditRule($rule)
Set-Acl -Path $path -AclObject $acl
```

### Revisar eventos

Los eventos relevantes se encuentran en el registro **Security**:

| Evento | Significado |
|---|---|
| 4663 | Se intentó acceder a un objeto |
| 4656 | Se solicitó un identificador de objeto |
| 5140 | Se accedió a un recurso compartido de red |
| 5145 | Se verificó el acceso detallado a un recurso compartido |

```powershell
Get-WinEvent -FilterHashtable @{
    LogName = "Security"; Id = 4663
} -MaxEvents 20 |
    Format-Table TimeCreated, Id, Message -Wrap
```

La auditoría genera volumen. Si se auditan todas las escrituras de una carpeta con miles de archivos, el registro de seguridad crece rápido. Se seleccionan rutas y permisos concretos, se dimensiona el registro y se revisan los eventos con una herramienta de monitoreo.

## 10. Procedimiento completo: publicar Finanzas

**Objetivo:** crear la carpeta `D:\Datos\Finanzas`, aplicarle permisos, publicarla como `\\SRV-FS01\Finanzas`, asignar cuota y auditoría.

**Requisitos:** disco `D:` formateado, rol File Services y FSRM instalados, grupos `GG-Finanzas` y `GG-Direccion` creados en el dominio o grupos locales equivalentes.

```powershell
# 1. Estructura
New-Item -Path "D:\Datos\Finanzas" -ItemType Directory -Force

# 2. NTFS: romper herencia y asignar grupos
icacls "D:\Datos\Finanzas" /inheritance:r
icacls "D:\Datos\Finanzas" /grant "ANDES\Domain Admins:(OI)(CI)F"
icacls "D:\Datos\Finanzas" /grant "ANDES\GG-Finanzas:(OI)(CI)M"
icacls "D:\Datos\Finanzas" /grant "ANDES\GG-Direccion:(OI)(CI)RX"

# 3. Share
New-SmbShare -Name "Finanzas" -Path "D:\Datos\Finanzas" `
    -Description "Documentos de Finanzas" `
    -FullAccess "ANDES\Domain Admins"
Grant-SmbShareAccess -Name "Finanzas" `
    -AccountName "ANDES\GG-Finanzas" -AccessRight Change -Force
Grant-SmbShareAccess -Name "Finanzas" `
    -AccountName "ANDES\GG-Direccion" -AccessRight Read -Force
Set-SmbShare -Name "Finanzas" -FolderEnumerationMode AccessBased -Force

# 4. Cuota
New-FsrmQuota -Path "D:\Datos\Finanzas" -Size 20GB `
    -Description "Cuota de Finanzas"

# 5. Auditoría
auditpol /set /subcategory:"File System" /success:enable /failure:enable

# 6. Verificación
Get-SmbShare -Name "Finanzas"
Get-SmbShareAccess -Name "Finanzas"
Get-FsrmQuota -Path "D:\Datos\Finanzas"
icacls "D:\Datos\Finanzas"
```

**Verificación desde un cliente:** iniciar sesión con un usuario de Finanzas y ejecutar:

```powershell
Test-NetConnection SRV-FS01 -Port 445
New-SmbMapping -LocalPath "F:" -RemotePath "\\SRV-FS01\Finanzas"
Set-Content -Path "F:\prueba-finanzas.txt" -Value "Prueba de escritura"
Get-Content "F:\prueba-finanzas.txt"
```

Si el usuario no pertenece a Finanzas, el acceso debe fallar. Si pertenece, debe poder crear y leer el archivo. Un usuario de Dirección debe poder leer pero no escribir.

## 11. Diagnóstico de problemas

| Síntoma | Comprobación | Causa probable | Solución |
|---|---|---|---|
| "Acceso denegado" al abrir el share | `Get-SmbShareAccess`, `icacls` | Falta permiso SMB o NTFS | Agregar grupo correcto y refrescar sesión |
| El share no aparece en la red | `Get-SmbShare`, `Test-NetConnection -Port 445` | Share no creado, firewall o ABE | Crear share, abrir firewall, revisar ABE |
| Puede leer pero no escribir | Permisos efectivos, `whoami /groups` | Token sin el grupo o NTFS solo lectura | Cerrar sesión, corregir ACL |
| El disco no aparece | `Get-Disk`, consola del hipervisor | Disco offline, no inicializado | Poner online e inicializar |
| `Format-Volume` falla | `Get-Partition`, espacio libre | Partición inexistente o disco en uso | Revisar partición y letra |
| La cuota no bloquea | `Get-FsrmQuota`, servicio FSRM | Cuota blanda, ruta incorrecta o servicio detenido | Ajustar cuota y servicio |
| No hay eventos 4663 | `auditpol /get`, SACL | Auditoría o SACL no configurada | Habilitar política y SACL |
| `New-SmbShare` falla | Ruta, permisos, nombre duplicado | Carpeta inexistente o share existente | Crear carpeta, elegir otro nombre |
| Los permisos no cambian | `icacls`, `Get-Acl` | Herencia o denegación explícita | Revisar ACL completa y token |
| El servidor no responde por SMB | Servicio `LanmanServer`, firewall | Servicio detenido o puerto bloqueado | Iniciar servicio, revisar regla |

## 12. Buenas prácticas y seguridad

- Separar sistema operativo y datos en volúmenes distintos.
- Usar grupos para permisos; evitar usuarios individuales y `Everyone`.
- Documentar la matriz de accesos y revisarla cada trimestre.
- Activar ABE en carpetas departamentales y auditar las sensibles.
- Aplicar cuotas por carpeta y alertas antes del límite.
- Deshabilitar SMBv1 y habilitar firma SMB.
- Cifrar el tráfico SMB cuando los datos sean confidenciales.
- Restringir el acceso físico y lógico al servidor.
- Probar la restauración de archivos, no solo la copia.
- No usar el servidor de archivos como estación de trabajo ni instalar software no autorizado.

## 13. Errores que debe evitar un profesional

1. Dar `Everyone: Full` al share "para que funcione" y confiar solo en NTFS.
2. Creer que el permiso de share es suficiente sin revisar NTFS.
3. Usar denegaciones explícitas sin entender que siempre ganan.
4. Romper la herencia en cada subcarpeta y perder la consistencia.
5. Inicializar el disco equivocado por no revisar el número.
6. Crear el volumen de datos en el mismo disco del sistema.
7. Configurar una cuota blanda y presentarla como bloqueo duro.
8. Auditar carpetas enteras sin dimensionar el registro de eventos.
9. Deshabilitar SMBv1 sin probar aplicaciones heredadas.
10. Cerrar sesiones SMB de usuarios sin avisar y provocar pérdida de archivos.

## 14. Preguntas de repaso

1. ¿Qué diferencia hay entre rol, servicio de rol y característica?
2. ¿Qué comando instala File Services con sus herramientas de administración?
3. ¿Qué servicio implementa el servidor SMB y qué ocurre si se detiene?
4. ¿Cuándo se usa GPT y cuándo MBR?
5. ¿Qué diferencia hay entre NTFS y ReFS para un volumen de datos?
6. ¿Cómo se calcula el permiso efectivo de un usuario?
7. ¿Por qué se deben asignar permisos a grupos y no a usuarios?
8. ¿Qué es ABE y en qué carpeta no conviene activarlo?
9. ¿Qué diferencia hay entre una cuota dura y una cuota blanda?
10. ¿Qué dos componentes se necesitan para auditar el acceso a una carpeta?

## 15. Referencias

- [File and Storage Services overview](https://learn.microsoft.com/en-us/windows-server/storage/file-server/file-server-smb-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Install-WindowsFeature](https://learn.microsoft.com/es-es/powershell/module/servermanager/install-windowsfeature) — Documentación oficial. Consultado: 2026-12-11.
- [Disk management overview](https://learn.microsoft.com/es-es/windows-server/storage/disk-management/overview-of-disk-management) — Documentación oficial. Consultado: 2026-12-11.
- [Storage Spaces overview](https://learn.microsoft.com/es-es/windows-server/storage/storage-spaces/overview) — Documentación oficial. Consultado: 2026-12-11.
- [New-SmbShare](https://learn.microsoft.com/es-es/powershell/module/smbshare/new-smbshare) — Documentación oficial. Consultado: 2026-12-11.
- [Grant-SmbShareAccess](https://learn.microsoft.com/es-es/powershell/module/smbshare/grant-smbshareaccess) — Documentación oficial. Consultado: 2026-12-11.
- [SMB security best practices](https://learn.microsoft.com/es-es/windows-server/storage/file-server/smb-security) — Documentación oficial. Consultado: 2026-12-11.
- [FSRM quota management](https://learn.microsoft.com/es-es/windows-server/storage/fsrm/quota-management) — Documentación oficial. Consultado: 2026-12-11.
- [New-FsrmQuota](https://learn.microsoft.com/es-es/powershell/module/fileserverresourcemanager/new-fsrmquota) — Documentación oficial. Consultado: 2026-12-11.
- [Advanced security audit policy](https://learn.microsoft.com/es-es/windows/security/threat-protection/auditing/advanced-security-audit-policy-options) — Documentación oficial. Consultado: 2026-12-11.
