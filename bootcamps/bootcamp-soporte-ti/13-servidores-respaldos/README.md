# Módulo 13 — Servidores, almacenamiento y respaldos

**Empresa de referencia:** Andes Soluciones S.A.C. — sede Lima, 80 usuarios, dos sedes, dominio `andes.local`, red `192.168.10.0/24` (principal) y `192.168.20.0/24` (secundaria).

## 1. Descripción del módulo

Este módulo cubre la operación de servidores empresariales y la protección de la información: tipos de servidor, servicios de archivos, almacenamiento local, NAS y SAN, niveles RAID, sistemas de archivos, cuotas, permisos, copias de seguridad, recuperación ante desastres y continuidad del negocio. El enfoque es práctico: un técnico de soporte debe saber dónde viven los datos, cuánto pueden crecer, qué se pierde si falla un disco y cómo devolver un archivo o un servidor a operación en el menor tiempo posible.

## 2. Introducción: por qué importa en el trabajo real

En Andes Soluciones S.A.C. el servidor de archivos `SRV-FS01` (`192.168.10.11`) concentra contratos, planillas, diseños y documentación contable. Si ese servidor se detiene, decenas de personas dejan de trabajar; si sus datos se pierden, la empresa enfrenta pérdidas legales y económicas. La mayoría de incidentes graves de soporte no empiezan con un ataque sofisticado: empiezan con un disco lleno, una cuota mal configurada, un RAID degradado que nadie revisó o un respaldo que nunca se probó restaurar.

Saber distinguir entre alta disponibilidad (el servicio sigue funcionando pese a un fallo) y respaldo (una copia recuperable de los datos) evita errores costosos. Un RAID no es un backup: replica el mismo error, el mismo ransomware y el mismo borrado. Este módulo separa ambos conceptos y los conecta con objetivos medibles de recuperación (RPO y RTO).

## 3. Objetivos de aprendizaje medibles

Al finalizar el módulo, el estudiante será capaz de:

1. Diferenciar servidores físicos, virtuales y sus roles, y describir el rol de servidor de archivos.
2. Comparar DAS, NAS y SAN según protocolo, rendimiento, costo y caso de uso.
3. Calcular capacidad útil y tolerancia a fallos de RAID 0, 1, 5, 6 y 10 para un conjunto de discos dado.
4. Crear volúmenes, particiones y recursos compartidos en Windows Server con PowerShell y `smb`.
5. Configurar permisos NTFS y de recurso compartido aplicando mínimo privilegio, y cuotas de disco con FSRM.
6. Explicar y aplicar la regla 3-2-1 y diseñar una política de retención diaria, semanal, mensual y anual.
7. Distinguir respaldo completo, incremental y diferencial, y saber qué copias se necesitan para restaurar.
8. Ejecutar respaldos y restauraciones con Windows Server Backup (`wbadmin`, cmdlets `WB*`) y con `tar`/`rsync` en Linux.
9. Definir RPO y RTO para servicios de distinta criticidad y proponer una estrategia de recuperación.
10. Elaborar y probar un plan de recuperación ante desastres con criterios de verificación y evidencias.

## 4. Conocimientos previos necesarios

- Administración básica de Windows Server y PowerShell (módulos 06 y 15).
- Fundamentos de Active Directory, usuarios, grupos y permisos (módulo 07).
- Direccionamiento IP, DNS y resolución de nombres (módulo 04).
- Nociones de Linux: navegación, permisos y edición de archivos (módulo 09).
- Conceptos de virtualización: VM, hipervisor, disco virtual y snapshot (módulo 12).

## 5. Alcance y límites del módulo

**Incluye:** almacenamiento conectado directamente, NAS y SAN; RAID por hardware y por software; NTFS, ReFS, ext4 y XFS; cuotas; permisos SMB/NTFS; tipos de respaldo; regla 3-2-1; retención; restauración de archivos y de sistema; RPO/RTO; planes de continuidad y recuperación; pruebas de restauración; seguridad de las copias.

**No incluye:** diseño de centros de datos, configuración de switches Fibre Channel, replicación síncrona de arrays empresariales, recuperación forense, ni implementación completa de un sitio alterno. Estos temas se mencionan como contexto y se derivan a especialistas.

## 6. Índice de lecciones

1. [Almacenamiento empresarial: servidores, RAID, NAS y SAN](01-almacenamiento-raid-nas-san.md)
2. [Respaldos: tipos, regla 3-2-1 y retención](02-respaldos-321-tipos-retencion.md)
3. [Recuperación ante desastres, RPO/RTO y continuidad](03-dr-rpo-rto-continuidad.md)
4. [Laboratorio del módulo](LABORATORIO.md)

## 7. Mapa de contenidos

| Tema | Archivo | Resultado esperado |
|---|---|---|
| Servidores y servicios de archivos | `01-almacenamiento-raid-nas-san.md` | Identificar roles y protocolos SMB/NFS |
| DAS, NAS y SAN | `01-almacenamiento-raid-nas-san.md` | Elegir la tecnología de almacenamiento adecuada |
| RAID 0/1/5/6/10 | `01-almacenamiento-raid-nas-san.md` | Calcular capacidad y tolerancia |
| Sistemas de archivos y cuotas | `01-almacenamiento-raid-nas-san.md` | Crear volumen, share y cuota |
| Tipos de respaldo y 3-2-1 | `02-respaldos-321-tipos-retencion.md` | Diseñar política de copias |
| Windows Server Backup y wbadmin | `02-respaldos-321-tipos-retencion.md` | Ejecutar y restaurar copias |
| tar, rsync y cron | `02-respaldos-321-tipos-retencion.md` | Automatizar respaldos Linux |
| RPO, RTO y DR | `03-dr-rpo-rto-continuidad.md` | Definir objetivos y plan de recuperación |
| Pruebas de restauración | `03-dr-rpo-rto-continuidad.md` | Verificar que el respaldo sirve |
| Caso integral Andes | `LABORATORIO.md` | Implementar y documentar el ciclo completo |

## 8. Herramientas utilizadas y licenciamiento

| Herramienta | Uso | Licenciamiento |
|---|---|---|
| Windows Server 2022/2025 | Servidor de archivos, Storage Spaces, Backup | Licencia comercial Microsoft |
| PowerShell 5.1 / 7.x | Administración de discos, volúmenes, shares y backup | Incluido en Windows / MIT (PowerShell 7) |
| Windows Server Backup | Copias de volumen y estado del sistema | Característica incluida en Windows Server |
| FSRM | Cuotas y filtros de archivos | Característica incluida en Windows Server |
| Ubuntu Server 24.04 LTS | Servidor Linux de práctica | Software libre (GPL y otras) |
| `tar`, `rsync`, `cron` | Respaldo y automatización Linux | Software libre |
| `smartmontools` | Estado SMART de discos | GPL |
| Hipervisor VirtualBox/Hyper-V/VMware | Laboratorio con discos virtuales | Freeware/comercial según producto |
| Almacenamiento externo USB o NAS de laboratorio | Destino de copias | Según hardware disponible |

## 9. Resumen de conceptos fundamentales

- **Servidor de archivos:** rol que comparte carpetas mediante SMB (Windows) o NFS (Linux). La seguridad se compone de permisos de recurso compartido y permisos del sistema de archivos; prevalece la restricción más fuerte.
- **DAS:** discos conectados directamente al servidor (SAS, SATA, USB). Simple y económico; no comparte almacenamiento entre hosts.
- **NAS:** dispositivo dedicado que exporta archivos por SMB/NFS. Fácil de operar; rendimiento limitado por red y carga de archivos.
- **SAN:** red dedicada de bloques (Fibre Channel o iSCSI) que presenta LUNs a los servidores. Alto rendimiento y disponibilidad; mayor costo y complejidad.
- **RAID:** combinación de discos para ganar rendimiento, capacidad o tolerancia. No sustituye un respaldo.
- **Capacidad útil:** espacio aprovechable después de la redundancia. Se calcula según el nivel y el número de discos.
- **Cuota:** límite de espacio por usuario o carpeta; puede ser de advertencia (soft) o de bloqueo (hard).
- **Respaldo completo:** copia de todos los datos seleccionados. **Incremental:** cambios desde la última copia de cualquier tipo. **Diferencial:** cambios desde el último completo.
- **3-2-1:** tres copias, en dos medios distintos, una fuera del sitio. La variante 3-2-1-1-0 agrega una copia inmutable/desconectada y cero errores de verificación.
- **RPO:** cantidad máxima de datos que la empresa acepta perder, medida en tiempo. **RTO:** tiempo máximo aceptable para restablecer el servicio.
- **DRP/BCP:** plan de recuperación ante desastres y plan de continuidad del negocio; el primero restaura tecnología, el segundo mantiene la operación.

## 10. Arquitectura y mapa conceptual

```mermaid
flowchart TB
  subgraph Sede principal 192.168.10.0/24
    U[Usuarios] --> SW[Switch de acceso]
    SW --> FS[SRV-FS01 192.168.10.11]
    FS --> DAS[(DAS / Storage Spaces)]
    FS --> NAS[(NAS de respaldo local)]
    BK[Servidor de respaldo] --> NAS
    FS --> BK
  end
  NAS -->|Replicación o copia| OFF[(Copia offsite / nube)]
  BK -->|Copia inmutable| OFF
  subgraph Sede secundaria 192.168.20.0/24
    R[Servidor de recuperación]
  end
  OFF --> R
```

Flujo de protección: los datos productivos viven en `SRV-FS01`; un respaldo local permite restauraciones rápidas; una copia fuera del sitio protege contra incendio, robo o ransomware; el sitio secundario permite recuperar el servicio si la sede principal no está disponible.

## 11. Procedimientos clave

| Procedimiento | Comando o herramienta | Lección |
|---|---|---|
| Inventariar discos y volúmenes | `Get-Disk`, `Get-Volume`, `lsblk`, `df -h` | 01 |
| Inicializar y formatear un disco | `Initialize-Disk`, `New-Partition`, `Format-Volume` | 01 |
| Crear un recurso compartido | `New-SmbShare`, `Grant-SmbShareAccess` | 01 |
| Configurar cuotas | `New-FsrmQuota`, `New-FsrmAutoQuota` | 01 |
| Crear política de respaldo | `New-WBPolicy`, `Add-WBFileSpec`, `Set-WBPolicy` | 02 |
| Ejecutar respaldo | `Start-WBBackup`, `wbadmin start backup` | 02 |
| Restaurar archivos | `wbadmin get versions`, consola de recuperación | 02 |
| Respaldo Linux | `tar`, `rsync`, `cron` | 02 |
| Definir RPO/RTO | Entrevista con negocio y matriz de criticidad | 03 |
| Probar restauración | Restauración en entorno aislado y acta | 03 |

## 12. Escenarios empresariales que cubre

- **Disco lleno en `SRV-FS01`:** usuarios no pueden guardar; se identifica el volumen, se revisan cuotas, archivos temporales y crecimiento.
- **RAID degradado:** el proveedor de hardware alerta por un disco; se reemplaza sin detener el servicio y se monitorea el rebuild.
- **Usuario perdió acceso a una carpeta:** se revisan grupos, herencia, permisos SMB y NTFS, y se corrige con mínimo privilegio.
- **Archivo borrado por error:** se restaura desde la copia más reciente sin sobrescribir datos actuales.
- **Ransomware en una carpeta compartida:** se aísla el equipo, se identifica la copia inmutable y se restaura verificando integridad.
- **Servidor no responde:** se aplica el runbook de recuperación y se mide el RTO real.
- **Crecimiento de capacidad no planificado:** se proyecta consumo y se propone ampliación o archivado.

## 13. Diagnóstico y solución de problemas (resumen)

| Síntoma | Comprobación inicial | Causa probable | Acción |
|---|---|---|---|
| No se puede guardar en el share | `Get-Volume`, `Get-FsrmQuota` | Volumen o cuota llena | Liberar espacio, ampliar volumen o cuota |
| Acceso denegado a carpeta | `Get-SmbShareAccess`, `icacls` | Grupo o permiso incorrecto | Corregir con mínimo privilegio y probar con otro usuario |
| Copia falla por falta de espacio | `Get-WBSummary`, `Get-WBJob` | Destino insuficiente o retención | Ampliar destino, ajustar retención |
| Restauración incompleta | Catálogo de versiones | Cadena incremental rota | Restaurar desde otro punto o copia completa |
| RAID en estado degradado | Consola del controlador, `Get-PhysicalDisk` | Disco defectuoso | Reemplazar y verificar rebuild |
| Lentitud en servidor de archivos | Cola de discos, red, antivirus | Cuello de botella o saturación | Medir IOPS, latencia y throughput; escalar |

## 14. Errores frecuentes

1. Creer que RAID reemplaza al respaldo.
2. Mantener todas las copias en el mismo servidor o en la misma sala.
3. No probar nunca una restauración.
4. Programar copias completas diarias sin capacidad ni ventana de tiempo.
5. Mezclar permisos SMB y NTFS sin documentar cuál controla el acceso.
6. Dar `Full Control` a `Todos` para “resolver” un problema de acceso.
7. No monitorear el espacio libre ni el estado de los discos.
8. Ejecutar `wbadmin delete backup` sin confirmar qué copias se conservan.
9. Restaurar sobre datos productivos sin respaldo previo del estado actual.
10. Guardar credenciales o claves de cifrado junto a la copia.

## 15. Seguridad y consideraciones profesionales

- Aplicar mínimo privilegio en shares, NTFS, cuentas de servicio y consolas de backup.
- Cifrar copias en tránsito y en reposo; proteger las claves en un almacén separado.
- Mantener al menos una copia inmutable o desconectada para resistir ransomware.
- Registrar quién ejecuta restauraciones y sobre qué datos; los datos de clientes y planillas son sensibles.
- Validar autorización del usuario o jefatura antes de restaurar o eliminar copias.
- No usar datos reales en laboratorios; anonimizar o usar archivos de práctica.
- Documentar ventanas de mantenimiento y plan de reversión antes de cambiar RAID, volúmenes o políticas de backup.

## 16. Documentación que debe producir el estudiante

- Inventario de discos, volúmenes, shares y cuotas de `SRV-FS01`.
- Diagrama de flujo de respaldo con ubicación de cada copia.
- Política de respaldo y retención aprobada por el responsable.
- Matriz RPO/RTO por servicio.
- Acta de prueba de restauración con fecha, responsable, resultado y evidencias.
- Runbook de recuperación de archivos y de servidor.
- Registro de incidentes y lecciones aprendidas.

## 17. Glosario del módulo

| Término | Definición |
|---|---|
| **DAS** | Direct Attached Storage: almacenamiento conectado directamente al servidor. |
| **NAS** | Network Attached Storage: dispositivo que comparte archivos por red. |
| **SAN** | Storage Area Network: red dedicada que entrega almacenamiento por bloques. |
| **LUN** | Unidad lógica presentada por un array a un servidor. |
| **RAID** | Redundant Array of Independent Disks: combinación redundante de discos. |
| **Paridad** | Dato calculado que permite reconstruir información de un disco fallido. |
| **Stripe** | Distribución de datos en franjas entre varios discos. |
| **Hot spare** | Disco de reserva que reemplaza automáticamente a uno fallido. |
| **Rebuild** | Reconstrucción de la redundancia tras reemplazar un disco. |
| **SMB** | Server Message Block: protocolo de compartición de archivos de Windows. |
| **NFS** | Network File System: protocolo de archivos en red de Unix/Linux. |
| **NTFS** | Sistema de archivos de Windows con permisos, journaling y cuotas. |
| **ReFS** | Resilient File System: sistema de archivos de Microsoft orientado a integridad. |
| **Cuota** | Límite de espacio asignado a un usuario o carpeta. |
| **Backup completo** | Copia de todos los datos seleccionados. |
| **Backup incremental** | Copia de los cambios desde la última copia de cualquier tipo. |
| **Backup diferencial** | Copia de los cambios desde el último backup completo. |
| **3-2-1** | Regla de tres copias, dos medios y una fuera del sitio. |
| **RPO** | Recovery Point Objective: pérdida máxima de datos aceptable. |
| **RTO** | Recovery Time Objective: tiempo máximo aceptable de recuperación. |
| **DRP** | Disaster Recovery Plan: plan para recuperar la infraestructura. |
| **BCP** | Business Continuity Plan: plan para mantener la operación del negocio. |
| **Retención** | Tiempo durante el cual una copia debe conservarse. |
| **Inmutabilidad** | Propiedad que impide modificar o borrar una copia durante su retención. |

## 18. Referencias oficiales

- [Microsoft Learn — Storage Spaces overview](https://learn.microsoft.com/en-us/windows-server/storage/storage-spaces/overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Windows Server Backup](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/windows-server-backup-command-reference) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — wbadmin reference](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/wbadmin) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — FSRM overview](https://learn.microsoft.com/en-us/windows-server/storage/fsrm/fsrm-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — ReFS overview](https://learn.microsoft.com/en-us/windows-server/storage/refs/refs-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Ubuntu Server documentation](https://documentation.ubuntu.com/server/) — Documentación oficial. Consultado: 2026-12-11.
- [rsync project documentation](https://rsync.samba.org/) — Documentación oficial. Consultado: 2026-12-11.
- [GNU tar manual](https://www.gnu.org/software/tar/manual/) — Documentación oficial. Consultado: 2026-12-11.
- [NIST SP 800-34 Rev. 1 — Contingency Planning Guide](https://csrc.nist.gov/pubs/sp/800/34/r1/upd1/final) — Documentación oficial. Consultado: 2026-12-11.
- [CISA — Data backups](https://www.cisa.gov/stopransomware/ransomware-guide) — Documentación oficial. Consultado: 2026-12-11.

## 19. Enlaces a módulos relacionados

- [Módulo 06 — Windows Server](../06-windows-server/)
- [Módulo 07 — Active Directory](../07-active-directory/)
- [Módulo 09 — Linux](../09-linux/)
- [Módulo 12 — Virtualización](../12-virtualizacion/)
- [Módulo 15 — PowerShell y automatización](../15-powershell-automatizacion/)
- [Módulo 18 — Monitoreo de infraestructura](../18-monitoreo-infraestructura/)
