# 01 — Almacenamiento empresarial: servidores, RAID, NAS y SAN

## Introducción

Todo servicio de TI termina en datos almacenados. Un servidor de archivos mal dimensionado provoca lentitud, pérdida de información y horas de soporte; un RAID mal elegido puede dar falsa sensación de seguridad. Esta lección explica dónde se guardan los datos en una empresa como Andes Soluciones S.A.C., cómo se combinan los discos, qué sistemas de archivos se usan y cómo se controla el espacio y el acceso.

## Objetivos de la lección

Al terminar, el estudiante podrá:

1. Describir los tipos de servidor y el rol de servidor de archivos.
2. Diferenciar DAS, NAS y SAN y elegir el adecuado según el caso.
3. Calcular capacidad útil y tolerancia de RAID 0, 1, 5, 6 y 10.
4. Crear y formatear volúmenes en Windows Server y Linux.
5. Configurar compartición SMB/NFS, permisos y cuotas.
6. Diagnosticar problemas de capacidad, rendimiento y acceso.

## 1. Servidores empresariales: físicos y virtuales

Un **servidor** es un equipo o instancia que presta un servicio a otros equipos llamados clientes. En una PYME es común encontrar:

- **Servidor físico:** hardware dedicado, con discos locales o conectados a una SAN. Se usa cuando se requiere rendimiento predecible, tarjetas específicas o aislamiento.
- **Servidor virtual (VM):** invitado sobre un hipervisor como Hyper-V, VMware ESXi o Proxmox. Facilita consolidar servicios, tomar snapshots y recuperar rápido.
- **Servidor en nube:** instancia de IaaS o servicio PaaS; se administra por API y se paga por consumo (módulo 14).

En Andes Soluciones S.A.C. la infraestructura base es:

| Servidor | Rol | Dirección | Notas |
|---|---|---|---|
| `SRV-DC01` | Controlador de dominio, DNS, DHCP | `192.168.10.10` | Windows Server 2022 |
| `SRV-FS01` | Servidor de archivos e impresión | `192.168.10.11` | 8 bahías, Storage Spaces |
| `SRV-BK01` | Servidor de respaldos | `192.168.10.12` | Destino local y agente offsite |
| `SRV-APP01` | Aplicación contable | `192.168.10.20` | VM sobre Hyper-V |

El rol **File Server** de Windows Server instala los componentes de compartición SMB, administración de recursos y, opcionalmente, FSRM (File Server Resource Manager, administrador de recursos del servidor de archivos). No confundir “tener carpetas compartidas” con “tener un servidor de archivos administrado”: el segundo implica permisos, cuotas, monitoreo, respaldo y documentación.

## 2. Servicios de archivos: SMB y NFS

**SMB (Server Message Block)** es el protocolo nativo de Windows para compartir archivos e impresoras. Usa el puerto TCP 445 y también permite autenticación Kerberos dentro de Active Directory. Es el protocolo que usan los usuarios de Andes para acceder a `\\SRV-FS01\Datos`.

**NFS (Network File System)** es el estándar de Unix/Linux para exportar sistemas de archivos. Usa el puerto TCP/UDP 2049 y se autentica normalmente por IP o Kerberos. Se usa en servidores Linux, appliances y entornos de virtualización.

| Característica | SMB | NFS |
|---|---|---|
| Origen | Microsoft/Windows | Sun/Unix, estandarizado por IETF |
| Puerto | TCP 445 | TCP/UDP 2049 |
| Autenticación | NTLM, Kerberos, cuentas locales | IP, Kerberos (sec-flavor) |
| Caso típico | Carpetas de usuarios Windows | Compartición entre servidores Linux |
| Permisos | Share + NTFS/ReFS | Modo POSIX, ACL, export options |
| Cliente Windows | Nativo | Característica “Client for NFS” |

En un servidor Linux se puede instalar Samba para ofrecer SMB, o `nfs-kernel-server` para NFS. La elección depende de los clientes, no de la preferencia del administrador.

## 3. DAS, NAS y SAN

| Tecnología | Qué es | Protocolo | Ventajas | Limitaciones | Uso recomendado |
|---|---|---|---|---|---|
| **DAS** | Discos conectados directamente al servidor | SAS, SATA, NVMe, USB | Bajo costo, baja latencia, simple | No se comparte entre hosts; escalabilidad limitada | Servidor único, respaldo local, laboratorio |
| **NAS** | Appliance que exporta archivos por red | SMB, NFS, AFP | Fácil de administrar, comparte archivos, snapshots | Latencia de red; rendimiento según modelo | Carpetas departamentales, respaldo, archivo |
| **SAN** | Red dedicada que entrega bloques (LUN) | Fibre Channel, iSCSI, FCoE | Alto rendimiento, alta disponibilidad, multipath | Costo y complejidad altos | Bases de datos, virtualización, misión crítica |

Un NAS no es un “disco de red” doméstico cuando se habla de empresa: debe soportar RAID, snapshots, autenticación integrada, cifrado, monitoreo y respaldo. Una SAN tampoco es obligatoria para toda empresa; una PYME de 80 usuarios puede operar correctamente con DAS redundante y un NAS de respaldo.

## 4. RAID: concepto y funcionamiento

**RAID (Redundant Array of Independent Disks)** combina varios discos físicos en una unidad lógica para mejorar rendimiento, capacidad o tolerancia a fallos. Componentes clave:

- **Stripe (franja):** porción de datos que se escribe en cada disco.
- **Mirror (espejo):** copia idéntica en dos o más discos.
- **Paridad:** información calculada que permite reconstruir un disco perdido.
- **Hot spare:** disco de reserva que el controlador usa automáticamente al fallar otro.
- **Rebuild:** proceso de reconstruir la redundancia; puede tardar horas o días y degrada el rendimiento.

RAID se implementa por **hardware** (controlador con caché y batería) o por **software** (Storage Spaces en Windows, `mdadm` en Linux, ZFS). El RAID por hardware suele ser más robusto para servidores; el software reduce costo y depende del sistema operativo.

### Niveles RAID y capacidad

Sea `N` la cantidad de discos y `C` la capacidad de cada disco:

| Nivel | Discos mínimos | Capacidad útil | Tolerancia | Rendimiento lectura | Rendimiento escritura | Uso típico |
|---|---|---|---|---|---|---|
| RAID 0 | 2 | `N × C` | 0 discos | Excelente | Excelente | Temporales, caché, datos reproducibles |
| RAID 1 | 2 | `C` (por par) | 1 disco por espejo | Muy bueno | Bueno | Sistema operativo, datos pequeños críticos |
| RAID 5 | 3 | `(N − 1) × C` | 1 disco | Muy bueno | Penalización por paridad | Archivos, uso general |
| RAID 6 | 4 | `(N − 2) × C` | 2 discos | Muy bueno | Mayor penalización | Archivos grandes, discos de alta capacidad |
| RAID 10 | 4 (par) | `(N / 2) × C` | 1 por espejo | Excelente | Muy bueno | Bases de datos, virtualización |

**Ejemplo con 6 discos de 8 TB:**

| Nivel | Capacidad útil | Tolerancia | Comentario |
|---|---|---|---|
| RAID 0 | 48 TB | Ninguna | No usar en producción |
| RAID 1 | 24 TB | 1 por espejo | Tres espejos de 8 TB |
| RAID 5 | 40 TB | 1 disco | Rebuild arriesgado con discos grandes |
| RAID 6 | 32 TB | 2 discos | Buena opción para archivo |
| RAID 10 | 24 TB | 1 por espejo | Mejor rendimiento de escritura |

> **Aviso profesional:** RAID no es respaldo. Un borrado, un cifrado por ransomware o una corrupción lógica se replica en todos los discos del arreglo. La copia debe estar en otro medio y, preferiblemente, fuera del sitio.

### Rebuild, URE y discos grandes

Durante un rebuild el arreglo queda sin redundancia o con redundancia reducida. Con discos de 8 TB o más, la reconstrucción puede durar muchas horas y aumentar la probabilidad de encontrar un error de lectura no recuperable (URE). Por eso, en arreglos grandes se prefiere RAID 6 o RAID 10, se monitorea SMART y se mantiene un hot spare. No se debe asumir que “RAID 5 siempre es suficiente”.

### RAID por software en Windows: Storage Spaces

Storage Spaces permite agrupar discos y crear discos virtuales con resiliencia. Nombres comerciales: *Simple* (sin redundancia, equivalente a RAID 0), *Mirror* (RAID 1/10) y *Parity* (RAID 5/6 según redundancia).

```powershell
# Ver discos disponibles para agrupar
Get-PhysicalDisk | Select-Object FriendlyName, MediaType, Size, CanPool

# Crear un pool con discos sin particiones
New-StoragePool -FriendlyName "SP-Datos" `
  -StorageSubsystemFriendlyName "Windows Storage*" `
  -PhysicalDisks (Get-PhysicalDisk -CanPool $true)

# Disco virtual con paridad simple (equivalente a RAID 5)
New-VirtualDisk -StoragePoolFriendlyName "SP-Datos" `
  -FriendlyName "VD-Datos" -ResiliencySettingName Parity `
  -NumberOfColumns 5 -PhysicalDiskRedundancy 1 -Size 20TB
```

`PhysicalDiskRedundancy 1` tolera un disco; `2` tolera dos (equivalente a RAID 6). `NumberOfColumns` define en cuántos discos se distribuyen los datos y afecta el rendimiento. Para paridad se necesitan al menos 3 columnas; para doble paridad, al menos 4.

## 5. Sistemas de archivos

| Sistema | Plataforma | Tamaño práctico | Journaling | Cuotas | Compresión | Caso de uso |
|---|---|---|---|---|---|---|
| **NTFS** | Windows | Hasta 256 TB por volumen (clúster 64 KB) | Sí | Sí | Sí | Sistema y datos Windows |
| **ReFS** | Windows Server | Escala a petabytes | Sí (integridad) | No nativas | No | Datos masivos, Hyper-V, archivo |
| **ext4** | Linux | Hasta 1 EiB (teórico) | Sí | Sí | No nativa | Servidores Linux generales |
| **XFS** | Linux | Hasta 8 EiB (teórico) | Sí | Sí | No nativa | Archivos grandes, alto rendimiento |

ReFS prioriza integridad y reparación en línea, pero no es un reemplazo universal de NTFS: no permite arrancar el sistema, no soporta todas las características de NTFS y su compatibilidad depende de la versión de Windows Server. En `SRV-FS01` se usa NTFS para las carpetas de usuarios y ReFS solo si el diseño lo justifica y está validado con las aplicaciones.

### Crear un volumen en Windows Server

```powershell
# 1. Inventario
Get-Disk | Format-Table Number, FriendlyName, PartitionStyle, Size, OperationalStatus
Get-Volume | Format-Table DriveLetter, FileSystemLabel, FileSystem, SizeRemaining, Size

# 2. Inicializar el disco nuevo (destruye su contenido)
Initialize-Disk -Number 1 -PartitionStyle GPT

# 3. Crear partición y formatear
New-Partition -DiskNumber 1 -UseMaximumSize -DriveLetter E
Format-Volume -DriveLetter E -FileSystem NTFS -NewFileSystemLabel "Datos" `
  -AllocationUnitSize 65536 -Confirm:$false

# 4. Verificar
Get-Volume -DriveLetter E
```

`Initialize-Disk` borra la tabla de particiones del disco. Antes de ejecutarlo, confirmar el número con `Get-Disk` y validar que no contiene datos. En un servidor con Storage Spaces, el volumen se crea con `New-Volume` sobre el pool, no con `New-Partition` sobre el disco físico.

## 6. Compartición, permisos y mínimo privilegio

En SMB existen dos capas:

1. **Permisos de recurso compartido (share):** Read, Change o Full Control; solo aplican al acceso por red.
2. **Permisos NTFS/ReFS:** se aplican siempre y son los que permiten granularidad.

El acceso efectivo por red es la combinación más restrictiva. Si el share da Full Control pero NTFS niega, el usuario no accede. La buena práctica es dejar el share en Full Control para administradores y usar NTFS para la seguridad fina, o usar grupos en ambas capas de forma explícita.

```powershell
# Crear carpeta y recurso compartido
New-Item -Path "E:\Datos" -ItemType Directory
New-SmbShare -Name "Datos" -Path "E:\Datos" `
  -FullAccess "ANDES\SG-FS-Admins" `
  -ChangeAccess "ANDES\SG-Datos-Modificar" `
  -ReadAccess "ANDES\SG-Datos-Lectura"

# Ver y ajustar permisos del share
Get-SmbShare -Name "Datos"
Get-SmbShareAccess -Name "Datos"
Grant-SmbShareAccess -Name "Datos" -AccountName "ANDES\usuario1" -AccessRight Read
Revoke-SmbShareAccess -Name "Datos" -AccountName "ANDES\usuario1" -Force
```

```powershell
# NTFS: quitar herencia y asignar grupos
icacls "E:\Datos" /inheritance:r
icacls "E:\Datos" /grant "ANDES\SG-FS-Admins:(OI)(CI)F" /T
icacls "E:\Datos" /grant "ANDES\SG-Datos-Modificar:(OI)(CI)M" /T
icacls "E:\Datos" /grant "ANDES\SG-Datos-Lectura:(OI)(CI)RX" /T
icacls "E:\Datos" /grant "SYSTEM:(OI)(CI)F" /T

# Ver ACL efectiva
icacls "E:\Datos"
```

`(OI)` significa herencia de objeto, `(CI)` herencia de contenedor, `F` control total, `M` modificar, `RX` lectura y ejecución. Nunca se debe asignar `Todos` con control total; si un usuario necesita acceso temporal, se documenta y se retira al finalizar.

## 7. Cuotas y administración del espacio

Las cuotas evitan que un usuario consuma todo el volumen. En Windows Server se implementan con FSRM:

```powershell
Install-WindowsFeature FS-Resource-Manager -IncludeManagementTools

# Cuota fija con advertencia al 85 % (soft limit)
New-FsrmQuota -Path "E:\Datos\Contabilidad" -Size 20GB -SoftLimit `
  -Description "Cuota del área contable"

# Cuota automática: se aplica a cada subcarpeta de usuarios
New-FsrmAutoQuota -Path "E:\Datos\Usuarios" -Size 5GB `
  -Description "5 GB por usuario"

Get-FsrmQuota | Format-Table Path, Size, Usage, SoftLimit
```

Sin `-SoftLimit`, la cuota es dura y bloquea la escritura al alcanzar el límite. Una cuota blanda solo registra eventos; sirve para avisar antes de bloquear. La cuota no reemplaza el monitoreo: si el volumen llega al 95 %, todos los usuarios se ven afectados aunque cada uno respete su límite.

### Cuotas y permisos en Linux

```bash
# Preparar cuotas en /srv/datos (requiere usrquota,grpquota en /etc/fstab)
sudo apt install quota
sudo quotacheck -cum /srv/datos
sudo quotaon -v /srv/datos

# Límite blando 5 GB, duro 6 GB para usuario1
sudo setquota -u usuario1 5G 6G 0 0 /srv/datos

# Reporte
sudo repquota -s /srv/datos
```

```bash
# Propietario, grupo y permisos con setgid
sudo groupadd datosequipo
sudo chown root:datosequipo /srv/datos
sudo chmod 2770 /srv/datos

# ACL para un grupo específico
sudo setfacl -m g:contabilidad:r-x /srv/datos/contabilidad
sudo setfacl -d -m g:contabilidad:rwx /srv/datos/contabilidad
sudo getfacl /srv/datos/contabilidad
```

El bit setgid (`2` en `2770`) hace que los archivos nuevos hereden el grupo del directorio, lo que simplifica la colaboración. Las ACL permiten permisos finos sin cambiar el propietario.

## 8. Capacidad y rendimiento

Planificar capacidad no es solo sumar discos. Se debe considerar:

- **Crecimiento anual:** medir el consumo de los últimos 12 meses y proyectar 24–36 meses.
- **Margen libre:** mantener al menos 20 % libre para snapshots, temporales, antivirus y reconstrucciones.
- **Overhead:** RAID, sistema de archivos, snapshots, deduplicación y réplicas consumen espacio.
- **IOPS y latencia:** un servidor de archivos con HDD puede saturarse en horarios de copia; separar la ventana de backup de la jornada laboral.
- **Throughput de red:** un enlace de 1 GbE entrega como máximo ~125 MB/s teóricos; diez usuarios copiando archivos grandes pueden saturarlo.

```powershell
# Estado de discos y salud
Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus, OperationalStatus
Get-Volume | Select-Object DriveLetter, FileSystemLabel, Size, SizeRemaining
Get-StorageReliabilityCounter -PhysicalDisk (Get-PhysicalDisk) |
  Select-Object DeviceId, Wear, ReadErrorsTotal, WriteErrorsTotal, Temperature
```

```bash
# Linux: uso y salud
df -hT
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT
sudo smartctl -a /dev/sdb
```

## 9. Diagnóstico de problemas

| Síntoma | Preguntas de diagnóstico | Comprobación | Solución |
|---|---|---|---|
| “No hay espacio en disco” | ¿Qué volumen? ¿Cuándo empezó? ¿Hay copias o snapshots? | `Get-Volume`, `Get-FsrmQuota`, `du -sh` | Liberar, archivar, ampliar volumen o cuota |
| Acceso denegado | ¿Usuario, grupo, ruta y equipo? ¿Funcionaba antes? | `whoami /groups`, `Get-SmbShareAccess`, `icacls` | Corregir grupo o ACL; probar con sesión nueva |
| Share visible pero no accesible | ¿DNS resuelve? ¿Puerto 445 abierto? | `Test-NetConnection SRV-FS01 -Port 445` | Corregir firewall, DNS o servicio SMB |
| Lentitud al abrir archivos | ¿Muchos usuarios? ¿Antivirus? ¿Disco al 100 %? | Monitor de rendimiento, cola de disco | Mover datos, ampliar disco, excluir antivirus |
| RAID degradado | ¿Qué disco? ¿Hay hot spare? | Consola del controlador, `Get-PhysicalDisk` | Reemplazar disco y verificar rebuild |
| Cuota alcanzada | ¿Soft o hard? ¿Usuario o carpeta? | `Get-FsrmQuota`, evento 3019 | Ampliar cuota autorizada o limpiar datos |

## 10. Buenas prácticas y seguridad

1. Documentar la ruta física de cada volumen, el número de disco y el share.
2. Separar sistema operativo, datos y respaldos en volúmenes distintos.
3. Usar grupos de Active Directory, nunca cuentas individuales para permisos permanentes.
4. Revisar trimestralmente permisos, cuotas y crecimiento.
5. Monitorear SMART, espacio libre y estado del RAID con alertas.
6. Etiquetar discos y mantener un inventario actualizado.
7. Cifrar discos y copias cuando salgan de la sede (BitLocker, LUKS).
8. Probar la restauración antes de necesitarla.
9. No virtualizar el servidor de archivos sin validar IOPS y backup.
10. Aplicar cambios de almacenamiento en ventana de mantenimiento con reversión documentada.

## 11. Errores que debe evitar un profesional

- Inicializar el disco equivocado por no verificar `Get-Disk`.
- Crear un RAID 0 en producción “para tener más espacio”.
- Usar RAID 5 con discos de 10 TB o más sin evaluar rebuild y URE.
- Dar permisos a `Everyone` para resolver un acceso denegado.
- Dejar el share en Full Control y confiar solo en NTFS sin documentarlo.
- Ignorar cuotas hasta que el volumen se llena.
- Comprar almacenamiento sin calcular IOPS ni crecimiento.
- Confundir snapshot con respaldo: el snapshot vive en el mismo array y se pierde con él.
- No probar la restauración de una carpeta completa.
- No registrar los cambios de capacidad ni las ampliaciones.

## 12. Ejemplo práctico guiado: `SRV-FS01`

**Situación:** Andes Soluciones S.A.C. compra un servidor con 8 bahías. Se instalan 8 discos de 8 TB: 2 para el sistema en espejo y 6 para datos en RAID 6. Se requiere una carpeta `Datos` para 80 usuarios, con cuota de 5 GB por usuario y 20 GB para Contabilidad.

**Cálculos:**

- Sistema: RAID 1 con 2 × 8 TB = 8 TB útiles.
- Datos: RAID 6 con 6 × 8 TB = 32 TB brutos útiles; después de formateo y margen, ~29 TB utilizables.
- Usuarios: 80 × 5 GB = 400 GB; Contabilidad 20 GB; el resto queda para proyectos y crecimiento.

**Pasos:**

```powershell
# Confirmar discos y crear pool de datos (6 discos)
Get-PhysicalDisk | Format-Table FriendlyName, Size, CanPool
New-StoragePool -FriendlyName "SP-Datos" `
  -StorageSubsystemFriendlyName "Windows Storage*" `
  -PhysicalDisks (Get-PhysicalDisk -CanPool $true | Where-Object Size -eq 8TB)

New-VirtualDisk -StoragePoolFriendlyName "SP-Datos" -FriendlyName "VD-Datos" `
  -ResiliencySettingName Parity -NumberOfColumns 6 -PhysicalDiskRedundancy 2 -Size 29TB

New-Volume -StoragePoolFriendlyName "SP-Datos" -FriendlyName "Datos" `
  -FileSystem NTFS -DriveLetter E -Size 28TB
```

```powershell
# Carpetas, share y cuotas
New-Item "E:\Datos\Usuarios" -ItemType Directory
New-Item "E:\Datos\Contabilidad" -ItemType Directory
New-SmbShare -Name "Datos" -Path "E:\Datos" `
  -FullAccess "ANDES\SG-FS-Admins" `
  -ChangeAccess "ANDES\SG-Datos-Modificar" `
  -ReadAccess "ANDES\SG-Datos-Lectura"

Install-WindowsFeature FS-Resource-Manager -IncludeManagementTools
New-FsrmAutoQuota -Path "E:\Datos\Usuarios" -Size 5GB
New-FsrmQuota -Path "E:\Datos\Contabilidad" -Size 20GB -SoftLimit

# Verificación
Get-Volume -DriveLetter E
Get-SmbShare -Name "Datos"
Get-FsrmQuota | Format-Table Path, Size, Usage
```

**Verificación esperada:** el volumen `E:` aparece con 28 TB, el share `Datos` existe con tres grupos, y las cuotas se muestran activas. Se debe probar el acceso con un usuario de cada grupo y confirmar que un usuario sin grupo recibe “Acceso denegado”.

## 13. Preguntas de repaso

1. ¿Por qué RAID 5 con seis discos de 8 TB ofrece 40 TB y RAID 6 solo 32 TB?
2. ¿Qué diferencia hay entre un share SMB y un volumen NTFS?
3. ¿Cuándo conviene un NAS y cuándo una SAN?
4. ¿Qué ocurre con los datos si fallan dos discos en RAID 5? ¿Y en RAID 6?
5. ¿Por qué un snapshot no reemplaza un respaldo?
6. ¿Qué permisos efectivos tiene un usuario si el share lo autoriza pero NTFS lo deniega?
7. ¿Cómo se calcula el espacio necesario para 80 usuarios con cuota de 5 GB?
8. ¿Qué señales indican que un RAID está degradado?
9. ¿Qué diferencia hay entre cuota soft y hard?
10. ¿Por qué se recomienda separar el volumen de datos del de sistema?

## Referencias

- [Microsoft Learn — Storage Spaces overview](https://learn.microsoft.com/en-us/windows-server/storage/storage-spaces/overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — File Server role](https://learn.microsoft.com/en-us/windows-server/storage/file-server/file-server-smb-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — FSRM quotas](https://learn.microsoft.com/en-us/windows-server/storage/fsrm/quota-management) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — ReFS overview](https://learn.microsoft.com/en-us/windows-server/storage/refs/refs-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — SMB shares PowerShell](https://learn.microsoft.com/en-us/powershell/module/smbshare/) — Documentación oficial. Consultado: 2026-12-11.
- [Ubuntu Server — storage](https://documentation.ubuntu.com/server/explanation/storage/) — Documentación oficial. Consultado: 2026-12-11.
- [Red Hat — XFS file system](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/9/html/managing_file_systems/) — Documentación oficial. Consultado: 2026-12-11.
- [NIST SP 800-34 Rev. 1 — Contingency Planning Guide](https://csrc.nist.gov/pubs/sp/800/34/r1/upd1/final) — Documentación oficial. Consultado: 2026-12-11.
