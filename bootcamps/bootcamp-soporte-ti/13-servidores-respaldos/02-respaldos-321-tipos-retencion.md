# 02 — Respaldos: tipos, regla 3-2-1 y retención

## Introducción

Un respaldo existe para recuperar, no para acumular archivos. En Andes Soluciones S.A.C. la diferencia entre un incidente menor y una pérdida grave está en haber definido qué se copia, cada cuánto, dónde se guarda, cuánto se conserva y cómo se restaura. Esta lección construye ese ciclo completo con herramientas reales de Windows Server y Linux.

## Objetivos de la lección

Al terminar, el estudiante podrá:

1. Explicar la diferencia entre respaldo, snapshot, réplica y archivo.
2. Diseñar una política de respaldo con alcance, frecuencia y retención.
3. Distinguir respaldo completo, incremental y diferencial y su cadena de restauración.
4. Aplicar la regla 3-2-1 y su variante 3-2-1-1-0.
5. Configurar Windows Server Backup con PowerShell y `wbadmin`.
6. Automatizar copias con `tar`, `rsync` y `cron` en Linux.
7. Restaurar archivos y estado del sistema verificando integridad.
8. Proteger las copias contra ransomware y accesos no autorizados.

## 1. Qué es un respaldo y qué no lo es

Un **respaldo (backup)** es una copia de datos creada para recuperarlos ante pérdida, corrupción, borrado o desastre. Debe ser:

- **Completa:** incluye todo lo necesario para recuperar el servicio.
- **Consistente:** los datos reflejan un estado válido, no una escritura a medias.
- **Recuperable:** existe un procedimiento probado para restaurarla.
- **Segura:** protegida contra modificación, borrado y acceso no autorizado.
- **Documentada:** se conoce su ubicación, fecha, alcance y responsable.

No son respaldos:

| Elemento | Por qué no basta |
|---|---|
| **Snapshot de volumen** | Vive en el mismo almacenamiento; se pierde con el array o el ransomware. |
| **RAID** | Replica el estado actual, incluido el error o el cifrado malicioso. |
| **Réplica síncrona** | Copia en tiempo real; un borrado se replica de inmediato. |
| **Carpeta “Copias” en el mismo servidor** | Comparte disco, credenciales y destino del incidente. |
| **Papelera de reciclaje** | Se vacía, expira y no cubre fallos de disco. |
| **Exportación manual de una base** | Puede estar incompleta y no tiene retención ni verificación. |

## 2. Alcance del respaldo

Antes de elegir la herramienta se define qué se protege:

| Objeto | Ejemplo en Andes | Método típico | Frecuencia |
|---|---|---|---|
| Archivos de usuarios | `E:\Datos\Usuarios` | File-level o volume-level | Diaria + incremental |
| Datos de aplicación | Base contable | Dump nativo o agente | Según RPO |
| Estado del sistema | Registro, AD, configuración | System State | Diaria/semanal |
| Sistema operativo completo | `SRV-FS01` | Bare metal recovery | Semanal/mensual |
| Configuración de red | Firewall, switches | Exportación de configuración | Antes de cambios |
| Correo y nube | Microsoft 365 | Retención/backup de terceros | Según política |
| Máquinas virtuales | VM de Hyper-V | Backup a nivel de host | Diaria |

El alcance debe acordarse con el dueño del servicio. Copiar “todo el servidor” sin criterio consume espacio y alarga la ventana; copiar solo una carpeta puede dejar fuera la configuración necesaria para recuperar.

## 3. Tipos de respaldo

### Completo (full)

Copia todos los datos seleccionados. Es la base de la recuperación y no depende de otras copias. Consume más tiempo y espacio, pero restaura en un solo paso.

### Incremental

Copia solo los cambios desde la **última copia de cualquier tipo**. Es rápido y pequeño, pero restaurar requiere la cadena: último completo + todos los incrementales posteriores. Si un incremental se corrompe, la cadena se corta.

### Diferencial

Copia solo los cambios desde el **último completo**. Crece con los días, pero restaurar requiere solo el último completo + el último diferencial. Es un punto medio entre espacio y simplicidad de recuperación.

| Característica | Completo | Incremental | Diferencial |
|---|---|---|---|
| Datos copiados | Todos | Cambios desde última copia | Cambios desde último completo |
| Tamaño | Grande | Pequeño | Crece cada día |
| Tiempo de copia | Alto | Bajo | Medio |
| Restauración | 1 conjunto | Completo + N incrementales | Completo + 1 diferencial |
| Riesgo de cadena | Bajo | Alto si falta un eslabón | Medio |
| Uso típico | Semanal/mensual | Diario | Diario en PYME |

**Ejemplo de cadena:** completo el domingo, incrementales de lunes a viernes. Para restaurar el estado del viernes se necesitan los seis conjuntos en orden. Con diferenciales, bastan el completo del domingo y el diferencial del viernes.

### Otros tipos que debe conocer

- **Sintético completo:** el software construye un “completo” usando el completo anterior y los incrementales, sin releer todo el origen.
- **Forever incremental:** un completo inicial y luego solo incrementales, con consolidación periódica.
- **Backup de imagen:** copia bloques del volumen o disco; permite recuperar el sistema completo.
- **Backup a nivel de aplicación:** usa la API del producto (por ejemplo, un dump de base de datos) para garantizar consistencia.
- **Archivo (archive):** copia de largo plazo por cumplimiento, no para operación diaria.

## 4. Regla 3-2-1 y 3-2-1-1-0

La regla **3-2-1** establece:

- **3 copias** de los datos: la producción y dos respaldos.
- **2 medios diferentes**: por ejemplo, disco local y almacenamiento en nube o cinta.
- **1 copia fuera del sitio**: otra sede, bóveda o región cloud.

Su variante **3-2-1-1-0** agrega:

- **1 copia inmutable o desconectada** (offline/air-gapped) que no pueda modificarse durante la retención.
- **0 errores** en la verificación de restauración.

```mermaid
flowchart LR
  P[Datos productivos SRV-FS01] --> B1[Copia 1: disco local SRV-BK01]
  P --> B2[Copia 2: NAS sede Lima]
  B1 --> B3[Copia 3: nube / sede secundaria]
  B2 --> B3
  B3 --> I[Copia inmutable 30 días]
  B1 --> V[Prueba de restauración mensual]
  B3 --> V
```

Para Andes: producción en `SRV-FS01`, copia 1 en `SRV-BK01`, copia 2 en el NAS de la sede, copia 3 replicada a la sede de `192.168.20.0/24` o a almacenamiento cloud con object lock. La copia 1 permite restaurar rápido; la copia 3 protege ante incendio, robo o ransomware que cifre la red completa.

## 5. Retención y ciclo de vida

Retención es cuánto tiempo se conserva una copia. Se define por requisitos legales, operativos y de costo. Un esquema **GFS (Grandfather-Father-Son)** combina capas:

| Capa | Frecuencia | Retención sugerida | Propósito |
|---|---|---|---|
| Diaria | Cada día | 14 días | Errores y borrados recientes |
| Semanal | Cada viernes | 8 semanas | Recuperación de incidentes |
| Mensual | Último día del mes | 12 meses | Cierres contables y auditoría |
| Anual | 31 de diciembre | 3–7 años | Obligaciones legales |

La retención real depende de la normativa aplicable y de la política de la empresa; no se debe inventar un plazo legal. En Perú, por ejemplo, existen plazos tributarios y laborales que el área legal debe confirmar. El soporte técnico documenta la política aprobada, no la decide por su cuenta.

### Cálculo de capacidad del repositorio

```text
Espacio ≈ (tamaño del completo × número de completos retenidos)
        + (cambio diario × días de incrementales)
        + margen de 20–30 %
```

Ejemplo: datos de 2 TB, cambio diario 2 % (40 GB), 4 completos mensuales, 14 diarios y 8 semanales. El cálculo debe incluir la copia de producción, la copia local y la offsite; no se asume deduplicación sin medirla.

## 6. Windows Server Backup

**Windows Server Backup** es la característica incluida en Windows Server para copias de volumen, archivos, estado del sistema y recuperación bare metal. Usa VSS (Volume Shadow Copy Service) para obtener imágenes consistentes. Es adecuada para servidores pequeños y medianos; para entornos grandes se evalúan productos empresariales con catálogo central, agentes y replicación.

### Instalación y estado

```powershell
Install-WindowsFeature Windows-Server-Backup -IncludeManagementTools

# Ver política actual (si no hay, no devuelve objeto)
Get-WBPolicy

# Resumen del último respaldo
Get-WBSummary | Format-List LastSuccessfulBackupTime, LastBackupResult,
  NextBackupTime, NumberOfVersions, OldestVersion, LatestVersion

# Trabajos recientes
Get-WBJob -Previous 5
```

`Get-WBSummary` es la primera comprobación ante “el respaldo no corrió”: muestra la última ejecución, el resultado y la próxima programación. `Get-WBJob` permite ver el detalle de trabajos anteriores y el error asociado.

### Crear una política con PowerShell

```powershell
# 1. Destino: volumen dedicado F: (se formatea si se usa un disco completo)
$target = New-WBBackupTarget -VolumePath "F:"

# 2. Política nueva
$policy = New-WBPolicy

# 3. Incluir archivos y carpetas
$spec = New-WBFileSpec -FileSpec "E:\Datos"
Add-WBFileSpec -Policy $policy -FileSpec $spec

# 4. Incluir estado del sistema
Add-WBSystemState -Policy $policy

# 5. Programar todos los días a las 22:30
Set-WBSchedule -Policy $policy -Schedule 22:30

# 6. Asociar destino y guardar
Add-WBBackupTarget -Policy $policy -Target $target
Set-WBPolicy -Policy $policy -Force

# 7. Verificar
Get-WBPolicy | Format-List
```

El volumen destino debe ser distinto del volumen de origen y tener capacidad suficiente. Si se usa un disco completo como destino, Windows Server Backup lo dedica y puede formatearlo: **confirmar que no contiene datos**. Para respaldo del sistema operativo se agrega `Add-WBBareMetalRecovery` y se arranca desde medios de instalación para la recuperación.

### Ejecutar y monitorear

```powershell
# Ejecución manual
Start-WBBackup -Policy (Get-WBPolicy)

# Ejecución con espera y salida del job
$job = Start-WBBackup -Policy (Get-WBPolicy)
$job | Format-List JobId, JobType, Status, StartTime, EndTime

# Alternativa por línea de comandos
wbadmin start backup -backupTarget:F: -include:E:\Datos -allCritical -quiet
```

`Start-WBBackup` devuelve un objeto de trabajo; no confundir “comando aceptado” con “copia exitosa”. Se debe consultar `Get-WBSummary` o `Get-WBJob` y revisar el visor de eventos (origen `Backup`) si el resultado es fallido.

### `wbadmin`: referencia rápida

| Comando | Uso |
|---|---|
| `wbadmin get versions -backupTarget:F:` | Listar versiones disponibles |
| `wbadmin get items -version:MM/DD/YYYY-HH:MM -backupTarget:F:` | Ver elementos de una versión |
| `wbadmin start backup -backupTarget:F: -include:E:\Datos -quiet` | Copia manual |
| `wbadmin start systemstatebackup -backupTarget:F: -quiet` | Estado del sistema |
| `wbadmin start recovery -version:... -itemType:File -items:E:\Datos -recoveryTarget:E:\Restauracion -quiet` | Restaurar archivos |
| `wbadmin start systemstaterecovery -version:... -backupTarget:F: -quiet` | Restaurar estado |
| `wbadmin delete backup -keepVersions:10 -backupTarget:F: -quiet` | Aplicar retención |
| `wbadmin enable backup -addtarget:F: -schedule:22:30 -include:E:\Datos -quiet` | Programar por CLI |

Antes de usar `delete backup`, listar las versiones y confirmar la política. Borrar la única copia válida convierte un incidente recuperable en una pérdida definitiva.

### Restauración de archivos

```powershell
# 1. Identificar la versión
wbadmin get versions -backupTarget:F:

# 2. Ver qué contiene
wbadmin get items -version:12/10/2026-22:30 -backupTarget:F:

# 3. Restaurar a una carpeta alterna (no sobrescribir producción)
wbadmin start recovery -version:12/10/2026-22:30 `
  -itemType:File -items:E:\Datos\Contabilidad\Contrato-2026.pdf `
  -recoveryTarget:E:\Restauracion -quiet

# 4. Verificar y comparar
Get-Item "E:\Restauracion\Contrato-2026.pdf" | Format-List Length, LastWriteTime
Get-FileHash "E:\Restauracion\Contrato-2026.pdf" -Algorithm SHA256
```

Restaurar a una ubicación alterna es obligatorio en la primera prueba: permite comparar sin riesgo. Solo después de validar se reemplaza el archivo productivo, idealmente con una copia previa del estado actual.

## 7. Respaldo en Linux: tar, rsync y cron

### `tar`: archivo comprimido

```bash
# Respaldo de /srv/datos en un archivo con fecha
sudo tar -czf "/backup/datos-$(date +%F).tar.gz" -C /srv datos

# Ver contenido sin extraer
tar -tzf /backup/datos-2026-12-11.tar.gz | head

# Restaurar en una carpeta temporal
sudo mkdir -p /restauracion
sudo tar -xzf /backup/datos-2026-12-11.tar.gz -C /restauracion

# Verificar integridad
sha256sum /backup/datos-2026-12-11.tar.gz
```

`-c` crea, `-x` extrae, `-z` comprime con gzip, `-f` indica archivo, `-C` cambia de directorio. Para datos grandes, comprimir consume CPU; medir el impacto antes de programarlo en horario productivo.

### `rsync`: sincronización incremental

```bash
# Copia local con borrado de archivos que ya no existen en origen
sudo rsync -av --delete /srv/datos/ /backup/datos/

# Copia remota por SSH
sudo rsync -avz -e ssh /srv/datos/ backup@192.168.10.12:/srv/backup/datos/

# Snapshots por hardlinks: cada carpeta conserva el estado del día
sudo rsync -a --delete --link-dest=/backup/diario/2026-12-10 \
  /srv/datos/ /backup/diario/2026-12-11/
```

`--delete` hace que el destino sea espejo del origen: si se borra un archivo por error, la próxima copia lo borra también. Por eso se usan snapshots con `--link-dest` o varias generaciones. `rsync` no reemplaza la verificación de restauración.

### Automatización con cron

```bash
# /usr/local/bin/backup-datos.sh
#!/usr/bin/env bash
set -euo pipefail
FECHA="$(date +%F)"
DESTINO="/backup/diario/${FECHA}"
ORIGEN="/srv/datos/"

mkdir -p "$DESTINO"
rsync -a --delete --link-dest="/backup/diario/$(date -d yesterday +%F)" \
  "$ORIGEN" "$DESTINO/"
find /backup/diario -mindepth 1 -maxdepth 1 -type d -mtime +14 -exec rm -rf {} +
```

```cron
# crontab -e
0 2 * * * /usr/local/bin/backup-datos.sh >> /var/log/backup-datos.log 2>&1
30 3 * * 0 /usr/local/bin/backup-semanal.sh >> /var/log/backup-semanal.log 2>&1
```

El script debe fallar si `rsync` falla (`set -e`), registrar la salida y alertar. Un cron que “corre” pero cuyo disco está lleno no protege nada.

### Cifrado de copias

```bash
# Cifrar el archivo con la clave pública del equipo de respaldo
sudo tar -czf - -C /srv datos | \
  gpg --encrypt --recipient backup@andes.local \
  -o "/backup/datos-$(date +%F).tar.gz.gpg"

# Descifrar en la restauración
gpg --decrypt /backup/datos-2026-12-11.tar.gz.gpg | tar -xzf - -C /restauracion
```

La clave privada debe custodarse separada de la copia. Si se pierde, la copia es irrecuperable. Nunca se guarda la clave junto al archivo cifrado en el mismo repositorio.

## 8. Respaldos de máquinas virtuales

Un snapshot de hipervisor no es un respaldo: suele vivir en el mismo datastore y no protege ante corrupción del almacenamiento. Un respaldo de VM debe ser una copia completa e independiente, con catálogo y restauración probada. En Hyper-V se puede usar Windows Server Backup con la característica de rol Hyper-V, o productos específicos con integración VSS. Para VM críticas se recomienda copia a nivel de host con retención y una copia offsite.

## 9. Verificación y pruebas

| Nivel | Qué se comprueba | Frecuencia |
|---|---|---|
| Ejecución | El job terminó sin error | Diaria (alerta automática) |
| Catálogo | La copia aparece y es legible | Diaria/semanal |
| Integridad | Hash o verificación del repositorio | Semanal |
| Restauración de archivo | Se recupera un archivo y se compara | Mensual |
| Restauración de sistema | Se recupera una VM/servidor en aislado | Trimestral |
| Simulacro DR | Se ejecuta el runbook completo | Anual |

Una copia no verificada es una hipótesis. El acta de prueba debe indicar fecha, responsable, origen, destino, versión restaurada, tiempo empleado, resultado y acciones correctivas.

## 10. Diagnóstico de problemas

| Síntoma | Causa probable | Comprobación | Solución |
|---|---|---|---|
| El job falla por espacio | Destino lleno o retención mal calculada | `Get-WBSummary`, `Get-Volume`, `df -h` | Ampliar destino, borrar versiones según política |
| Falla VSS | Shadow Storage insuficiente o aplicación incompatible | `vssadmin list shadowstorage`, eventos VSS | Ajustar espacio, revisar escritor VSS |
| El share de destino no responde | Red, DNS, credenciales o firewall | `Test-NetConnection`, `net use` | Corregir conectividad o usar destino local |
| Restauración incompleta | Cadena incremental rota o copia corrupta | `wbadmin get versions`, logs | Restaurar otra versión o completo |
| Copia muy lenta | Ventana solapada, disco lento, antivirus | Monitor de rendimiento, IOPS | Reprogramar, excluir temporal, mejorar destino |
| No aparecen versiones | Destino desconectado o letra cambiada | `wbadmin get versions -backupTarget` | Reconectar y verificar la ruta |
| `Access denied` al restaurar | Permisos insuficientes | `whoami /groups`, ACL del destino | Usar cuenta autorizada y mínimo privilegio |

## 11. Seguridad de las copias

- Cifrar en tránsito (SSH, SMB signing, TLS) y en reposo (BitLocker, LUKS, cifrado del repositorio).
- Mantener una copia **inmutable** con object lock o retención WORM; el ransomware no debe poder borrarla.
- Usar cuentas distintas para backup y administración diaria; el compromiso de una cuenta no debe comprometer ambas.
- Restringir el acceso físico al NAS, cintas y discos externos.
- Registrar auditoría de restauraciones y borrados.
- Probar la restauración en un entorno aislado, sin conectarla a la red productiva.
- No almacenar credenciales en scripts sin protección; usar cuentas de servicio y almacenes de secretos.
- Revisar que los respaldos no incluyan datos que no deben conservarse (minimización de datos).

## 12. Errores que debe evitar un profesional

1. Copiar solo los datos y olvidar el estado del sistema o la configuración.
2. Programar copias durante la jornada y saturar el servidor de archivos.
3. No calcular el espacio del repositorio ni la retención.
4. Mantener el destino conectado con las mismas credenciales que producción.
5. No verificar nunca la restauración.
6. Usar `--delete` sin snapshots y perder archivos borrados por error.
7. Borrar versiones antiguas sin revisar la política legal.
8. Confundir snapshot de VM con backup independiente.
9. Guardar la clave de cifrado junto a la copia.
10. Documentar el respaldo como “exitoso” solo porque el job terminó.

## 13. Ejemplo práctico guiado en Andes

**Escenario:** `SRV-FS01` tiene 2 TB de datos en `E:\Datos`. Se adquiere un disco USB de 4 TB para copias locales y se contrata almacenamiento cloud con inmutabilidad de 30 días. La empresa acepta perder como máximo 4 horas de datos y recuperar el servicio en 8 horas.

**Diseño:**

| Elemento | Implementación |
|---|---|
| Copia 1 | Windows Server Backup diario a `F:` a las 22:30, retención 14 versiones |
| Copia 2 | NAS de la sede, replicación del repositorio a las 23:30 |
| Copia 3 | Cloud con object lock 30 días, cifrado y credenciales separadas |
| RPO | 4 horas: incrementales cada 4 horas en horario laboral |
| RTO | 8 horas: servidor de recuperación documentado |
| Prueba | Restauración mensual de una carpeta y trimestral de system state |

```powershell
# Copia local diaria
$policy = Get-WBPolicy
if (-not $policy) {
  $policy = New-WBPolicy
  Add-WBFileSpec -Policy $policy -FileSpec (New-WBFileSpec -FileSpec "E:\Datos")
  Add-WBSystemState -Policy $policy
  Add-WBBackupTarget -Policy $policy -Target (New-WBBackupTarget -VolumePath "F:")
  Set-WBSchedule -Policy $policy -Schedule 22:30
  Set-WBPolicy -Policy $policy -Force
}
Start-WBBackup -Policy (Get-WBPolicy)
Get-WBSummary
```

```powershell
# Restauración controlada de una carpeta
wbadmin get versions -backupTarget:F:
wbadmin get items -version:12/10/2026-22:30 -backupTarget:F:
wbadmin start recovery -version:12/10/2026-22:30 `
  -itemType:File -items:E:\Datos\Contabilidad `
  -recoveryTarget:E:\Restauracion\2026-12-11 -quiet
Get-ChildItem "E:\Restauracion\2026-12-11\Contabilidad" | Measure-Object
```

**Verificación:** comparar cantidad de archivos y hashes de una muestra; registrar el tiempo de restauración; confirmar que el usuario puede abrir los documentos restaurados; documentar el resultado y las diferencias.

## 14. Preguntas de repaso

1. ¿Qué diferencia hay entre un respaldo completo y un snapshot?
2. ¿Por qué un RAID 6 no protege ante ransomware?
3. ¿Qué copias se necesitan para restaurar desde un esquema incremental?
4. ¿Qué ventaja tiene un diferencial frente a un incremental?
5. ¿Qué significa 3-2-1-1-0?
6. ¿Cómo se calcula la retención diaria, semanal y mensual?
7. ¿Qué comando lista las versiones disponibles en `wbadmin`?
8. ¿Por qué se restaura primero a una carpeta alterna?
9. ¿Qué riesgo tiene `rsync --delete` sin snapshots?
10. ¿Qué debe contener un acta de prueba de restauración?

## Referencias

- [Microsoft Learn — Windows Server Backup](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/windows-server-backup-command-reference) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — WindowsServerBackup cmdlets](https://learn.microsoft.com/en-us/powershell/module/windowsserverbackup/) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — wbadmin](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/wbadmin) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Volume Shadow Copy Service](https://learn.microsoft.com/en-us/windows-server/storage/file-server/volume-shadow-copy-service) — Documentación oficial. Consultado: 2026-12-11.
- [rsync — How rsync works](https://rsync.samba.org/how-rsync-works.html) — Documentación oficial. Consultado: 2026-12-11.
- [GNU tar manual](https://www.gnu.org/software/tar/manual/) — Documentación oficial. Consultado: 2026-12-11.
- [crontab(5) manual](https://man7.org/linux/man-pages/man5/crontab.5.html) — Documentación oficial. Consultado: 2026-12-11.
- [CISA — Data backups](https://www.cisa.gov/stopransomware/ransomware-guide) — Documentación oficial. Consultado: 2026-12-11.
- [NIST SP 800-34 Rev. 1 — Contingency Planning Guide](https://csrc.nist.gov/pubs/sp/800/34/r1/upd1/final) — Documentación oficial. Consultado: 2026-12-11.
