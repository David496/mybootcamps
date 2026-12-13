# Laboratorio 13 — Servidor de archivos, RAID, cuotas y restauración

## 1. Objetivo del laboratorio

Implementar en una máquina virtual un servidor de archivos con almacenamiento redundante, recursos compartidos, permisos, cuotas y respaldo; luego simular la pérdida de un archivo y restaurarlo, documentando tiempos y evidencias. El laboratorio integra los tres temas del módulo en un flujo reproducible.

## 2. Escenario empresarial

Andes Soluciones S.A.C. necesita reemplazar el servidor de archivos de la sede principal. El nuevo `SRV-FS01` debe ofrecer una carpeta `Datos` para 80 usuarios, una carpeta `Contabilidad` con cuota propia y un respaldo diario. La jefatura aprobó un RPO de 4 horas y un RTO de 8 horas para archivos. El área de TI debe demostrar que puede restaurar un documento borrado y medir cuánto tarda.

## 3. Requisitos

| Recurso | Mínimo | Recomendado |
|---|---|---|
| Equipo anfitrión | 16 GB RAM, 4 núcleos, 120 GB libres | 32 GB RAM, SSD |
| Hipervisor | Hyper-V, VirtualBox 7.x o VMware Workstation | Hyper-V en Windows 11 Pro |
| VM | 2 vCPU, 8 GB RAM, 60 GB disco de sistema | 4 vCPU, 8 GB RAM |
| Discos de datos | 3 discos virtuales de 20 GB | 3 discos de 20 GB + 1 de 30 GB para backup |
| Sistema operativo | Windows Server 2022/2025 Evaluation | Windows Server 2022 Standard |
| Red | Host-only o NAT; sin exposición a Internet | Host-only `192.168.56.0/24` |
| Software | PowerShell 5.1, rol File Server, FSRM, Windows Server Backup | Igual |

> **Costo y licencia:** usar una evaluación de Windows Server o una suscripción de laboratorio. No usar datos reales de clientes. El disco de respaldo se dedicará al laboratorio y puede formatearse.

## 4. Topología

```mermaid
flowchart TB
  H[Equipo anfitrión] --> VM[VM SRV-FS01-LAB]
  subgraph VM
    OS[Disco C: Windows Server 60 GB]
    D1[Disco 1: 20 GB]
    D2[Disco 2: 20 GB]
    D3[Disco 3: 20 GB]
    BK[Disco F: 30 GB]
    D1 --> SP[Storage Pool SP-Datos]
    D2 --> SP
    D3 --> SP
    SP --> VD[Virtual Disk VD-Datos - Paridad]
    VD --> E[Volumen E: 34 GB NTFS]
    E --> SH[Share \\SRV-FS01-LAB\Datos]
    BK --> WB[Windows Server Backup]
    E --> WB
  end
```

## 5. Preparación de la máquina virtual

1. Crear una VM con 2 vCPU, 8 GB de RAM y un disco de sistema de 60 GB.
2. Instalar Windows Server 2022/2025. Elegir “Experiencia de escritorio” si se desea interfaz gráfica; PowerShell es suficiente.
3. Agregar tres discos virtuales de 20 GB y un cuarto de 30 GB, todos en controladora SATA/SCSI distinta del disco de sistema.
4. Configurar la VM en red host-only. Asignar IP estática:

```powershell
New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 192.168.56.11 `
  -PrefixLength 24 -DefaultGateway 192.168.56.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 192.168.56.1
Rename-Computer -NewName "SRV-FS01-LAB" -Restart
```

Si no hay gateway en la red host-only, omitir `-DefaultGateway`; no afecta el laboratorio local.

5. Iniciar sesión como administrador y verificar la versión:

```powershell
Get-ComputerInfo | Select-Object WindowsProductName, WindowsVersion, OsHardwareAbstractionLayer
```

## 6. Instalar roles y características

```powershell
Install-WindowsFeature File-Services, FS-FileServer, FS-Resource-Manager, Windows-Server-Backup -IncludeManagementTools
Get-WindowsFeature File-Services, FS-Resource-Manager, Windows-Server-Backup |
  Select-Object Name, InstallState
```

Resultado esperado: `InstallState` = `Installed` en las tres características.

## 7. Crear almacenamiento redundante con Storage Spaces

```powershell
# Inventario
Get-Disk | Format-Table Number, FriendlyName, Size, PartitionStyle, OperationalStatus
Get-PhysicalDisk | Format-Table DeviceId, FriendlyName, MediaType, Size, CanPool, HealthStatus

# Seleccionar solo los tres discos de 20 GB; excluir el disco de backup de 30 GB
$discosDatos = Get-PhysicalDisk -CanPool $true |
  Where-Object { $_.Size -lt 25GB } |
  Sort-Object DeviceId |
  Select-Object -First 3

$discosDatos | Format-Table FriendlyName, Size, DeviceId, CanPool
if (($discosDatos | Measure-Object).Count -ne 3) {
  throw "Se esperaban 3 discos de 20 GB disponibles para el pool"
}
```

Si los discos de 20 GB tienen particiones y no aparecen como poolables, limpiarlos. El comando pide confirmación por cada disco y **borra su contenido**:

```powershell
# ADVERTENCIA: solo para los discos de 20 GB del laboratorio
Get-Disk | Where-Object { $_.Size -lt 25GB -and $_.PartitionStyle -ne "RAW" } |
  ForEach-Object { Clear-Disk -Number $_.Number -RemoveData -RemoveOEM -Confirm:$true }

# Volver a seleccionar después de limpiar
$discosDatos = Get-PhysicalDisk -CanPool $true |
  Where-Object { $_.Size -lt 25GB } |
  Sort-Object DeviceId |
  Select-Object -First 3

if (($discosDatos | Measure-Object).Count -ne 3) {
  throw "Los discos de datos no están disponibles para Storage Spaces"
}
```

```powershell
# Crear pool solo con los tres discos de datos
New-StoragePool -FriendlyName "SP-Datos" `
  -StorageSubsystemFriendlyName "Windows Storage*" `
  -PhysicalDisks $discosDatos

New-VirtualDisk -StoragePoolFriendlyName "SP-Datos" -FriendlyName "VD-Datos" `
  -ResiliencySettingName Parity -NumberOfColumns 3 `
  -PhysicalDiskRedundancy 1 -Size 35GB

# Crear volumen NTFS
New-Volume -StoragePoolFriendlyName "SP-Datos" -FriendlyName "Datos" `
  -FileSystem NTFS -DriveLetter E -Size 34GB

Get-Volume -DriveLetter E
Get-VirtualDisk -FriendlyName "VD-Datos" |
  Select-Object FriendlyName, ResiliencySettingName, NumberOfColumns,
  PhysicalDiskRedundancy, Size, HealthStatus
```

**Cálculo esperado:** 3 discos × 20 GB = 60 GB brutos. Con paridad simple se pierde el equivalente a un disco: ~40 GB útiles antes de formateo. El volumen de 34 GB deja margen para metadatos y reconstrucción.

## 8. Crear estructura, grupos y recurso compartido

```powershell
New-Item "E:\Datos\Usuarios" -ItemType Directory
New-Item "E:\Datos\Contabilidad" -ItemType Directory
New-Item "E:\Datos\Proyectos" -ItemType Directory

# Grupos locales para el laboratorio (en producción se usan grupos de AD)
New-LocalGroup -Name "SG-FS-Admins" -Description "Administradores del servidor de archivos"
New-LocalGroup -Name "SG-Datos-Lectura" -Description "Lectura de Datos"
New-LocalGroup -Name "SG-Datos-Modificar" -Description "Modificación de Datos"

# Usuario de prueba (la contraseña se ingresa de forma interactiva, no se documenta)
$clave = Read-Host -AsSecureString "Contraseña del usuario de prueba"
New-LocalUser -Name "usuario.prueba" -Password $clave -PasswordNeverExpires
Add-LocalGroupMember -Group "SG-Datos-Lectura" -Member "usuario.prueba"
Add-LocalGroupMember -Group "SG-FS-Admins" -Member "Administrator"

New-SmbShare -Name "Datos" -Path "E:\Datos" `
  -FullAccess "$env:COMPUTERNAME\SG-FS-Admins" `
  -ChangeAccess "$env:COMPUTERNAME\SG-Datos-Modificar" `
  -ReadAccess "$env:COMPUTERNAME\SG-Datos-Lectura"

Get-SmbShare -Name "Datos"
Get-SmbShareAccess -Name "Datos"
```

```powershell
# NTFS: herencia desactivada y permisos por grupo
icacls "E:\Datos" /inheritance:r
icacls "E:\Datos" /grant "$env:COMPUTERNAME\SG-FS-Admins:(OI)(CI)F" /T
icacls "E:\Datos" /grant "$env:COMPUTERNAME\SG-Datos-Modificar:(OI)(CI)M" /T
icacls "E:\Datos" /grant "$env:COMPUTERNAME\SG-Datos-Lectura:(OI)(CI)RX" /T
icacls "E:\Datos" /grant "SYSTEM:(OI)(CI)F" /T
icacls "E:\Datos"
```

**Verificación:** iniciar sesión con `usuario.prueba` y comprobar que puede leer `\\SRV-FS01-LAB\Datos` pero no escribir. Agregarlo a `SG-Datos-Modificar`, cerrar y abrir sesión, y confirmar que ahora puede crear un archivo.

## 9. Configurar cuotas con FSRM

```powershell
# Cuota dura de 100 MB para la carpeta del usuario de prueba
New-FsrmQuota -Path "E:\Datos\Usuarios\usuario.prueba" -Size 100MB `
  -Description "Cuota de laboratorio"

# Cuota blanda de 2 GB para Contabilidad
New-FsrmQuota -Path "E:\Datos\Contabilidad" -Size 2GB -SoftLimit `
  -Description "Cuota contable de laboratorio"

Get-FsrmQuota | Format-Table Path, Size, Usage, SoftLimit
```

Probar el límite:

```powershell
# Crear 50 MB y luego 60 MB: el segundo debe fallar por cuota dura
fsutil file createnew "E:\Datos\Usuarios\usuario.prueba\archivo1.bin" 52428800
fsutil file createnew "E:\Datos\Usuarios\usuario.prueba\archivo2.bin" 62914560
```

El primer archivo ocupa 50 MB; el segundo intenta 60 MB y supera los 100 MB. Registrar el error observado en el informe. Borrar `archivo2.bin` si quedó parcial.

## 10. Preparar el disco de respaldo

```powershell
# Identificar el disco de 30 GB (los de 20 GB ya están en el pool)
Get-Disk | Format-Table Number, FriendlyName, Size, PartitionStyle

$discoBackup = Get-Disk | Where-Object {
  $_.Size -gt 25GB -and $_.Size -lt 35GB -and $_.PartitionStyle -eq "RAW"
}
if (($discoBackup | Measure-Object).Count -ne 1) {
  throw "Se esperaba un disco RAW de 30 GB para backup"
}

# ADVERTENCIA: dedicar el disco al backup; se borra su contenido
Initialize-Disk -Number $discoBackup.Number -PartitionStyle GPT
New-Partition -DiskNumber $discoBackup.Number -UseMaximumSize -DriveLetter F
Format-Volume -DriveLetter F -FileSystem NTFS -NewFileSystemLabel "Backup" -Confirm:$false
Get-Volume -DriveLetter F
```

Si la VM ya tenía el disco de backup inicializado, ejecutar solo `Format-Volume` sobre la letra `F:` después de confirmar que es el disco correcto. No formatear el disco de sistema ni los discos del pool.

## 11. Crear y ejecutar la política de respaldo

```powershell
# Limpiar política previa solo si existe en este laboratorio
$actual = Get-WBPolicy
if ($actual) { Remove-WBPolicy -Policy $actual -Force }

$policy = New-WBPolicy
$origen = New-WBFileSpec -FileSpec "E:\Datos"
Add-WBFileSpec -Policy $policy -FileSpec $origen
Add-WBBackupTarget -Policy $policy -Target (New-WBBackupTarget -VolumePath "F:")
Set-WBPolicy -Policy $policy -Force

# Ejecución manual (el laboratorio no espera la programación nocturna)
Start-WBBackup -Policy (Get-WBPolicy)
Get-WBSummary | Format-List LastSuccessfulBackupTime, LastBackupResult,
  NumberOfVersions, OldestVersion, LatestVersion
```

Opcional para producción, no necesario para aprobar el laboratorio:

```powershell
Set-WBSchedule -Policy (Get-WBPolicy) -Schedule 22:30
Set-WBPolicy -Policy (Get-WBPolicy) -Force
```

## 12. Simular pérdida y restaurar

```powershell
# 1. Crear un documento de prueba y calcular su hash
$archivo = "E:\Datos\Usuarios\usuario.prueba\informe.txt"
"Contrato de prueba Andes Soluciones - $(Get-Date -Format o)" | Set-Content $archivo
Get-FileHash $archivo -Algorithm SHA256 | Format-List

# 2. Ejecutar un nuevo respaldo para incluirlo
Start-WBBackup -Policy (Get-WBPolicy)
Get-WBJob -Previous 1 | Format-List JobId, Status, StartTime, EndTime

# 3. Simular borrado accidental
Remove-Item $archivo -Force
Test-Path $archivo   # Debe devolver False
```

```powershell
# 4. Listar versiones y copiar la fecha exacta que muestre la consola
wbadmin get versions -backupTarget:F:
```

```powershell
# 5. Restaurar a una carpeta alterna, sin sobrescribir producción
$version = "12/11/2026-15:00"   # Reemplazar por la versión real
wbadmin start recovery -version:$version -itemType:File `
  -items:"E:\Datos\Usuarios\usuario.prueba\informe.txt" `
  -recoveryTarget:"E:\Restauracion" -quiet

# 6. Verificar contenido y hash
Get-Content "E:\Restauracion\E\Datos\Usuarios\usuario.prueba\informe.txt"
Get-FileHash "E:\Restauracion\E\Datos\Usuarios\usuario.prueba\informe.txt" -Algorithm SHA256
```

La ruta de restauración puede variar según cómo `wbadmin` reconstruya el árbol. Si el archivo aparece en otra subcarpeta, localizarlo con:

```powershell
Get-ChildItem "E:\Restauracion" -Recurse -Filter "informe.txt" |
  Select-Object FullName, Length, LastWriteTime
```

**Criterio de éxito:** el hash restaurado coincide con el original y el tiempo total de restauración queda registrado. Luego se copia el archivo validado a su ubicación productiva y se confirma con el usuario.

## 13. Verificación de tolerancia y capacidad

```powershell
Get-VirtualDisk -FriendlyName "VD-Datos" |
  Format-List FriendlyName, ResiliencySettingName, NumberOfColumns,
  PhysicalDiskRedundancy, HealthStatus, OperationalStatus, Size

Get-PhysicalDisk | Format-Table FriendlyName, Size, HealthStatus, OperationalStatus
Get-Volume | Format-Table DriveLetter, FileSystemLabel, FileSystem, Size, SizeRemaining
```

Completar la tabla:

| Dato | Valor observado |
|---|---|
| Discos del pool | 3 |
| Capacidad bruta | 60 GB |
| Nivel de resiliencia | Paridad, 1 disco de redundancia |
| Capacidad útil teórica | ~40 GB |
| Volumen creado | 34 GB |
| Tolerancia | 1 disco |
| Estado del disco virtual | Healthy |

**Pregunta de análisis:** si se agrega un cuarto disco de 20 GB al pool, ¿cómo cambiaría la capacidad útil y el número de columnas? Justificar sin ejecutar el cambio.

## 14. Diagnóstico de errores frecuentes

| Error | Causa | Solución |
|---|---|---|
| `New-StoragePool` no encuentra discos | Discos con particiones o ya en otro pool | Verificar `CanPool`; limpiar solo discos de laboratorio |
| `Virtual disk size is too large` | Tamaño mayor al disponible tras paridad | Reducir a 34–35 GB o agregar discos |
| `New-Volume` falla | Falta espacio o letra ocupada | Revisar `Get-Volume` y elegir otra letra |
| FSRM no disponible | Característica no instalada | `Install-WindowsFeature FS-Resource-Manager` |
| La cuota no bloquea | Se creó con `-SoftLimit` o la ruta no existe | Revisar `Get-FsrmQuota`, usar cuota dura |
| Backup falla por destino | `F:` es el mismo volumen de origen o está lleno | Usar disco distinto y verificar espacio |
| `wbadmin` no reconoce la versión | Formato de fecha local distinto | Copiar literalmente la versión listada |
| No se puede acceder al share | Grupo local, firewall o sesión antigua | Revisar `Get-SmbShareAccess`, `icacls`, cerrar sesión |
| El archivo restaurado no aparece | Ruta de recuperación distinta | Buscar con `Get-ChildItem -Recurse` |

## 15. Entregables

1. Captura o salida de `Get-Disk`, `Get-Volume` y `Get-VirtualDisk` antes y después de crear el pool.
2. Tabla de capacidad bruta, útil y tolerancia del arreglo.
3. Salida de `Get-SmbShare`, `Get-SmbShareAccess` e `icacls`.
4. Evidencia de la cuota aplicada (intento fallido de escritura).
5. `Get-WBSummary` con el respaldo exitoso y la versión creada.
6. Acta de restauración con: versión usada, hora de inicio y fin, RTO real, hash original y hash restaurado.
7. Respuesta al análisis de capacidad con un cuarto disco.
8. Conclusiones: qué funcionó, qué falló y qué cambiaría en producción.

## 16. Limpieza del entorno

```powershell
# Exportar evidencias antes de limpiar
Get-Volume | Out-File "C:\Evidencias\volumenes.txt"
Get-SmbShare | Out-File "C:\Evidencias\shares.txt"
Get-FsrmQuota | Out-File "C:\Evidencias\cuotas.txt"
Get-WBSummary | Out-File "C:\Evidencias\backup.txt"

# Eliminar el share y la política de laboratorio
Remove-SmbShare -Name "Datos" -Force
$p = Get-WBPolicy
if ($p) { Remove-WBPolicy -Policy $p -Force }
```

Apagar la VM y eliminarla junto con los discos virtuales cuando el instructor lo autorice. No borrar el equipo anfitrión ni discos que no pertenezcan al laboratorio.

## 17. Seguridad y consideraciones profesionales

- El laboratorio usa datos ficticios; nunca copiar información real de Andes ni de clientes.
- La contraseña del usuario de prueba no se escribe en el informe ni en scripts.
- `Clear-Disk` e `Initialize-Disk` destruyen datos: confirmar número y tamaño antes de ejecutar.
- El share se limita a la red host-only; no publicarlo en Internet.
- Aplicar mínimo privilegio: el usuario de prueba solo debe tener los grupos necesarios.
- Documentar los cambios y mantener una copia de las evidencias fuera de la VM.
- En producción, el disco de backup debe estar cifrado y la copia offsite debe ser inmutable.
