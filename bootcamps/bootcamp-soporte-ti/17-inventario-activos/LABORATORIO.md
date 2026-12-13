# Laboratorio 17 — Inventario, CMDB, auditoría y baja de activos

**Módulo:** 17 — Inventario de activos  
**Duración estimada:** 4 horas  
**Empresa de referencia:** Andes Soluciones S.A.C.  
**Dominio:** `andes.local` · **Red:** `192.168.10.0/24`

## 1. Objetivo del laboratorio

Construir un inventario de activos reproducible para Andes Soluciones S.A.C., capturar datos reales de dos equipos con PowerShell, consolidar una CMDB mínima de diez activos, ejecutar una auditoría con diferencias controladas y completar el expediente de baja de un equipo con evidencia de sanitización.

Al finalizar, el estudiante tendrá:

- Un script de inventario funcionando en Windows.
- Un CSV consolidado con diez activos y campos normalizados.
- Una CMDB con asignaciones y licencias relacionadas.
- Un informe de auditoría con faltantes y sobrantes.
- Un expediente de baja con checklist y evidencia de borrado.

## 2. Escenario empresarial

Andes Soluciones S.A.C. renovó parte de su parque informático. Soporte debe demostrar a la jefatura y a auditoría que:

1. Los equipos entregados están registrados y asignados.
2. Las garantías y licencias están vigentes o identificadas.
3. El conteo físico coincide con la CMDB.
4. Un equipo retirado ya no contiene datos del usuario.

La sede principal usa `192.168.10.0/24`. `SRV-DC01` es `192.168.10.10` y `SRV-FS01` es `192.168.10.11`. El laboratorio se puede ejecutar con dos máquinas virtuales y un host de 16 GB de RAM.

## 3. Requisitos de hardware, software y red

| Recurso | Mínimo | Recomendado |
|---|---|---|
| Host | 16 GB RAM, 4 vCPU, 80 GB libres | 32 GB RAM, SSD |
| VM Windows 11 | 4 GB RAM, 2 vCPU, 60 GB | Windows 11 24H2 |
| VM Windows Server | 4 GB RAM, 2 vCPU, 40 GB | Windows Server 2022/2025 evaluación |
| PowerShell | 5.1 | 7.4 o superior |
| Editor | Bloc de notas | VS Code |
| Hoja de cálculo | LibreOffice Calc | Excel |
| Red | Host-only o NAT | `192.168.10.0/24` con DC opcional |
| Opcional | Docker Desktop | Snipe-IT o GLPI en contenedor |

**Nota:** si no dispone de dominio, ejecute los pasos de Active Directory como opcionales y use cuentas locales. El resto del laboratorio no depende de `andes.local`. No conecte las VM a redes de producción sin autorización.

Si usa Hyper-V, cree un conmutador virtual interno y asigne a las VM direcciones del rango `192.168.10.0/24` sin conflicto con la red real. Si usa VirtualBox o VMware, use red host-only.

## 4. Topología

```mermaid
flowchart LR
  H[Host de laboratorio 16 GB] --> V1[VM LIMA-LT-042 Windows 11]
  H --> V2[VM SRV-FS01 Windows Server]
  V1 --- S[Red virtual 192.168.10.0/24]
  V2 --- S
  S -. opcional .-> DC[SRV-DC01 192.168.10.10]
  H --> F[C:\Lab17: scripts, CSV, evidencias]
```

## 5. Preparación del entorno

### 5.1 Crear la estructura de carpetas

En el host o en la VM principal:

```powershell
$base = 'C:\Lab17'
New-Item -ItemType Directory -Path "$base\inventarios",
  "$base\cmdb", "$base\auditoria", "$base\evidencias" -Force
Get-ChildItem $base
```

### 5.2 Verificar PowerShell y permisos

```powershell
$PSVersionTable.PSVersion
whoami
Get-ExecutionPolicy -List
```

Si la política bloquea el script, use solo para la sesión:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

### 5.3 Crear el script de inventario

Guarde el siguiente contenido como `C:\Lab17\Get-AndesInventory.ps1`:

```powershell
[CmdletBinding()]
param(
  [Parameter(Mandatory)][string]$AssetID,
  [string]$OutputPath = "C:\Lab17\inventarios\$AssetID.csv"
)

$cs    = Get-CimInstance Win32_ComputerSystem
$bios  = Get-CimInstance Win32_BIOS
$os    = Get-CimInstance Win32_OperatingSystem
$cpu   = Get-CimInstance Win32_Processor | Select-Object -First 1
$ram   = (Get-CimInstance Win32_PhysicalMemory | Measure-Object Capacity -Sum).Sum
$disco = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
$nic   = Get-CimInstance Win32_NetworkAdapterConfiguration -Filter "IPEnabled=TRUE" |
         Select-Object -First 1
$ip    = ($nic.IPAddress | Where-Object { $_ -match '^\d{1,3}(\.\d{1,3}){3}$' }) -join ';'

[PSCustomObject]@{
  AssetID        = $AssetID
  Hostname       = $cs.Name
  Fabricante     = $cs.Manufacturer
  Modelo         = $cs.Model
  Serie          = $bios.SerialNumber
  SO             = $os.Caption
  VersionSO      = $os.Version
  Arquitectura   = $os.OSArchitecture
  CPU            = $cpu.Name
  Nucleos        = $cpu.NumberOfCores
  RAM_GB         = [math]::Round($ram / 1GB, 0)
  DiscoTotal_GB  = [math]::Round($disco.Size / 1GB, 0)
  DiscoLibre_GB  = [math]::Round($disco.FreeSpace / 1GB, 0)
  IP             = $ip
  MAC            = $nic.MACAddress
  Dominio        = $cs.Domain
  Usuario        = $cs.UserName
  UltimoArranque = $os.LastBootUpTime
  Capturado      = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
} | Export-Csv -Path $OutputPath -NoTypeInformation -Encoding UTF8
```

**Verificación:** el archivo debe existir y contener una cabecera y una fila.

## 6. Paso 1: capturar los equipos reales

### 6.1 En la VM Windows 11

```powershell
cd C:\Lab17
.\Get-AndesInventory.ps1 -AssetID 'AS-LT-0042'
Import-Csv .\inventarios\AS-LT-0042.csv | Format-List
```

### 6.2 En la VM Windows Server

Copie el script a la VM y ejecute:

```powershell
cd C:\Lab17
.\Get-AndesInventory.ps1 -AssetID 'AS-SRV-0003'
Get-Content .\inventarios\AS-SRV-0003.csv | Select-Object -First 1
```

Si el script se ejecuta en otra ruta, use `-OutputPath` con una ruta válida.

### 6.3 Capturar datos complementarios

En cada VM, ejecute y guarde la salida en un archivo de texto:

```powershell
Get-ComputerInfo |
  Select-Object CsName, CsManufacturer, CsModel, BiosSerialNumber,
                OsName, OsVersion, WindowsVersion, OsArchitecture,
                CsTotalPhysicalMemory, OsLastBootUpTime |
  Format-List | Out-File "C:\Lab17\evidencias\$env:COMPUTERNAME-info.txt"

Get-Volume |
  Select-Object DriveLetter, FileSystemLabel, FileSystem, HealthStatus,
                Size, SizeRemaining |
  Format-Table -AutoSize | Out-File "C:\Lab17\evidencias\$env:COMPUTERNAME-volumenes.txt"

Get-NetAdapter |
  Select-Object Name, InterfaceDescription, Status, MacAddress, LinkSpeed |
  Format-Table -AutoSize | Out-File "C:\Lab17\evidencias\$env:COMPUTERNAME-red.txt"
```

**Verificación:** los tres archivos deben existir y contener datos del equipo, no mensajes de error.

## 7. Paso 2: construir la CMDB de diez activos

### 7.1 Crear `activos.csv`

Cree el archivo `C:\Lab17\cmdb\activos.csv` con el siguiente contenido. Los dos primeros registros deben coincidir con los equipos capturados; si los valores reales difieren, reemplácelos por los del CSV generado.

```csv
AssetID,Tipo,Fabricante,Modelo,Serie,Hostname,Estado,Ubicacion,Custodio,Area,CentroCosto,FechaCompra,GarantiaHasta,SO,RAM_GB,Disco_GB,IP,MAC,LicenciaRef
AS-LT-0042,Laptop,Lenovo,ThinkPad T14 Gen 5,PF3X1A2B,LIMA-LT-042,Asignado,Lima/Piso3/SN,jperez,Soporte,CC-SOP-01,2026-01-15,2029-01-14,Windows 11 24H2,16,512,192.168.10.142,00-1A-2B-3C-4D-5E,LIC-M365-E3-001
AS-SRV-0003,Servidor,Dell,PowerEdge R650,7XK2M3,SRV-FS01,Produccion,Lima/Rack-A2,,Infraestructura,CC-TI-01,2024-06-10,2029-06-09,Windows Server 2022,64,2048,192.168.10.11,00-1A-2B-3C-4D-6F,LIC-WS2022-001
AS-LT-0043,Laptop,Dell,Latitude 5450,5CD4X2C,LIMA-LT-043,Disponible,Lima/Piso2/Almacen,,,CC-TI-01,2025-11-02,2028-11-01,Windows 11 24H2,16,512,,,LIC-M365-E3-001
AS-LT-0044,Laptop,HP,EliteBook 840 G11,5CG4Y1Z,LIMA-LT-044,Asignado,Lima/Piso1/Ventas,mgarcia,Ventas,CC-VEN-01,2025-08-20,2028-08-19,Windows 11 24H2,16,512,192.168.10.144,00-1A-2B-3C-4D-70,LIC-M365-E3-001
AS-DT-0017,Desktop,HP,ProDesk 400 G9,4CE3K2P,LIMA-DT-017,Asignado,Lima/Piso2/Contabilidad,acarlos,Contabilidad,CC-CON-01,2024-03-11,2027-03-10,Windows 11 24H2,16,512,192.168.10.117,00-1A-2B-3C-4D-71,LIC-M365-E3-001
AS-LT-0045,Laptop,Lenovo,ThinkPad E14 Gen 5,PF4M7Q1,LIMA-LT-045,En reparacion,Lima/Piso3/SN,,,CC-SOP-01,2023-05-30,2026-05-29,Windows 11 23H2,8,256,,,LIC-M365-E3-001
AS-LT-0046,Laptop,Dell,Latitude 5440,9F2T4R8,LIMA-LT-046,Asignado,Lima/Piso1/Ventas,lrojas,Ventas,CC-VEN-01,2025-02-14,2028-02-13,Windows 11 24H2,16,512,192.168.10.146,00-1A-2B-3C-4D-72,LIC-M365-E3-001
AS-DT-0018,Desktop,Dell,OptiPlex 7010,8J5L2W3,LIMA-DT-018,Disponible,Lima/Piso2/Almacen,,,CC-TI-01,2022-09-01,2025-08-31,Windows 11 23H2,8,256,,,LIC-M365-E3-001
AS-LT-0047,Laptop,HP,EliteBook 640 G10,5CG5N8T,LIMA-LT-047,Asignado,Lima/Piso3/SN,rsilva,Soporte,CC-SOP-01,2024-07-07,2027-07-06,Windows 11 24H2,16,512,192.168.10.147,00-1A-2B-3C-4D-73,LIC-M365-E3-001
AS-SRV-0004,Servidor,HP,ProLiant DL380 Gen11,2M4X7B9,SRV-DC01,Produccion,Lima/Rack-A1,,Infraestructura,CC-TI-01,2025-04-22,2030-04-21,Windows Server 2022,32,1024,192.168.10.10,00-1A-2B-3C-4D-74,LIC-WS2022-001
```

### 7.2 Crear `asignaciones.csv`

```csv
IDAsignacion,AssetID,Usuario,Area,FechaInicio,FechaFin,Acta,Estado
A-2026-001,AS-LT-0042,jperez,Soporte,2026-01-20,,ACTA-2026-012,Vigente
A-2026-002,AS-LT-0044,mgarcia,Ventas,2026-02-03,,ACTA-2026-018,Vigente
A-2026-003,AS-LT-0046,lrojas,Ventas,2026-03-10,,ACTA-2026-023,Vigente
```

### 7.3 Crear `licencias.csv`

```csv
LicenciaRef,Producto,Tipo,Cantidad,AsientosUsados,VigenciaHasta,Proveedor
LIC-M365-E3-001,Microsoft 365 E3,Suscripcion,80,74,2027-03-31,Microsoft
LIC-WS2022-001,Windows Server 2022 Standard,Volumen,4,4,Perpetua,Microsoft
LIC-ADOBE-001,Adobe Acrobat Pro,Suscripcion,10,9,2027-01-31,Proveedor Andes
```

### 7.4 Validar la CMDB

```powershell
$activos = Import-Csv C:\Lab17\cmdb\activos.csv
$activos.Count

$activos | Group-Object AssetID | Where-Object Count -gt 1
$activos | Group-Object Serie | Where-Object Count -gt 1

$activos | Where-Object {
  (-not $_.Serie) -or
  ($_.Estado -eq 'Asignado' -and -not $_.Custodio)
} | Select-Object AssetID, Estado, Custodio, Serie
```

**Resultado esperado:** 10 registros; ningún `AssetID` ni `Serie` duplicada; ningún asignado sin custodio. Si aparece una fila, corríjala antes de continuar.

## 8. Paso 3: auditoría con diferencias controladas

### 8.1 Crear `conteo.csv`

El conteo representa lo encontrado físicamente. Incluye nueve activos de la CMDB, agrega un equipo no registrado (`AS-LT-0099`) y omite `AS-DT-0018`.

```csv
AssetID,Serie,Ubicacion,Custodio,EstadoFisico
AS-LT-0042,PF3X1A2B,Lima/Piso3/SN,jperez,Bueno
AS-SRV-0003,7XK2M3,Lima/Rack-A2,,Bueno
AS-LT-0043,5CD4X2C,Lima/Piso2/Almacen,,Bueno
AS-LT-0044,5CG4Y1Z,Lima/Piso1/Ventas,mgarcia,Bueno
AS-DT-0017,4CE3K2P,Lima/Piso2/Contabilidad,acarlos,Bueno
AS-LT-0045,PF4M7Q1,Lima/Piso3/SN,,En revision
AS-LT-0046,9F2T4R8,Lima/Piso1/Ventas,lrojas,Bueno
AS-LT-0047,5CG5N8T,Lima/Piso3/SN,rsilva,Bueno
AS-SRV-0004,2M4X7B9,Lima/Rack-A1,,Bueno
AS-LT-0099,PF9Z9Z9,Lima/Piso3/SN,externo,Bueno
```

### 8.2 Comparar

```powershell
$cmdb   = Import-Csv C:\Lab17\cmdb\activos.csv
$conteo = Import-Csv C:\Lab17\auditoria\conteo.csv

Compare-Object -ReferenceObject $cmdb.AssetID `
               -DifferenceObject $conteo.AssetID `
               -IncludeEqual |
  Group-Object SideIndicator |
  Select-Object Name, Count
```

**Resultado esperado:** 8 coincidencias (`==`), 1 solo en CMDB (`<=`, `AS-DT-0018`) y 1 solo en conteo (`=>`, `AS-LT-0099`).

### 8.3 Generar el listado de hallazgos

```powershell
$faltantes = Compare-Object $cmdb.AssetID $conteo.AssetID |
  Where-Object SideIndicator -eq '<=' |
  Select-Object -ExpandProperty InputObject

$sobrantes = Compare-Object $cmdb.AssetID $conteo.AssetID |
  Where-Object SideIndicator -eq '=>' |
  Select-Object -ExpandProperty InputObject

$hallazgos = @()
$hallazgos += $cmdb | Where-Object AssetID -in $faltantes | ForEach-Object {
  [PSCustomObject]@{ Tipo='Faltante'; AssetID=$_.AssetID; Detalle='Registrado en CMDB, no encontrado'; Accion='Investigar ubicación' }
}
$hallazgos += $conteo | Where-Object AssetID -in $sobrantes | ForEach-Object {
  [PSCustomObject]@{ Tipo='Sobrante'; AssetID=$_.AssetID; Detalle='No registrado en CMDB'; Accion='Registrar y regularizar' }
}

$hallazgos | Export-Csv C:\Lab17\auditoria\hallazgos.csv -NoTypeInformation -Encoding UTF8
$hallazgos | Format-Table -AutoSize
```

### 8.4 Reporte de garantías próximas

```powershell
$limite = (Get-Date).AddDays(180)
$activos | Where-Object {
  $_.GarantiaHasta -and [datetime]$_.GarantiaHasta -lt $limite
} | Select-Object AssetID, Hostname, GarantiaHasta, Estado |
  Sort-Object GarantiaHasta |
  Export-Csv C:\Lab17\auditoria\garantias_por_vencer.csv -NoTypeInformation -Encoding UTF8
```

Si la fecha es `Perpetua` o un texto no convertible, excluya ese registro o corríjalo antes de ejecutar la comparación.

## 9. Paso 4: conciliación de licencias

```powershell
$licencias = Import-Csv C:\Lab17\cmdb\licencias.csv
$licencias | Select-Object Producto, Cantidad, AsientosUsados,
  @{N='Disponibles';E={[int]$_.Cantidad - [int]$_.AsientosUsados}},
  VigenciaHasta | Format-Table -AutoSize
```

**Resultado esperado:** Microsoft 365 E3 muestra 6 asientos disponibles; Windows Server 2022 muestra 0; Adobe Acrobat Pro muestra 1. Verifique que la suma de licencias asignadas no supere la cantidad comprada.

Agregue una validación:

```powershell
$licencias | ForEach-Object {
  if ([int]$_.AsientosUsados -gt [int]$_.Cantidad) {
    Write-Warning "Déficit en $($_.Producto)"
  }
}
```

## 10. Paso 5: expediente de baja y sanitización simulada

**Advertencia:** este paso destruye datos. Use únicamente un disco virtual adicional de laboratorio o una unidad USB sin información. Nunca ejecute `Clear-Disk` sobre el disco del sistema. Verifique el número de disco con `Get-Disk` antes de continuar. No hay rollback.

### 10.1 Crear el checklist

Cree `C:\Lab17\evidencias\checklist_baja_AS-LT-0043.txt` con:

```text
Activo: AS-LT-0043
Serie: 5CD4X2C
Custodio: disponible en almacén
Motivo: equipo fuera de garantía y sin uso
Respaldo verificado: si / no
Autorizacion jefatura: si / no
Retiro de AD/Intune: si / no
Sanitizacion: pendiente de ejecutar
Certificado: pendiente de archivar
```

### 10.2 Preparar un disco desechable

Conecte un disco virtual de 1 GB a la VM. Luego:

```powershell
Get-Disk | Select-Object Number, FriendlyName, Size, IsSystem, IsBoot, PartitionStyle
```

Confirme que el disco elegido **no** es el de sistema. En este ejemplo se usa el número 1:

```powershell
$numero = 1
$disco = Get-Disk -Number $numero
if ($disco.IsSystem -or $disco.IsBoot) { throw 'Disco de sistema: abortar' }
$disco | Format-List Number, FriendlyName, Size, IsSystem, IsBoot
```

### 10.3 Crear datos de prueba y borrar

```powershell
Initialize-Disk -Number $numero -PartitionStyle MBR
New-Partition -DiskNumber $numero -UseMaximumSize -AssignDriveLetter |
  Format-Volume -FileSystem NTFS -NewFileSystemLabel 'LAB17' -Confirm:$false

$letra = (Get-Partition -DiskNumber $numero | Where-Object DriveLetter).DriveLetter
Set-Content -Path "${letra}:\dato_confidencial.txt" -Value 'Informacion de prueba AS-LT-0043'
Get-Content "${letra}:\dato_confidencial.txt"
```

Ahora sanitice el disco de laboratorio:

```powershell
Clear-Disk -Number $numero -RemoveData -RemoveOEM -Confirm:$false
Get-Disk -Number $numero | Select-Object Number, PartitionStyle, OperationalStatus
Get-Partition -DiskNumber $numero -ErrorAction SilentlyContinue
```

**Resultado esperado:** el disco queda sin particiones (`RAW` o sin tabla de particiones). `Get-Partition` no debe devolver la partición con la letra anterior. Esto demuestra el efecto de `Clear-Disk`, pero **no** sustituye una purga certificada en un disco real que saldrá de la empresa.

### 10.4 Actualizar la CMDB sin borrar el historial

```powershell
$ruta = 'C:\Lab17\cmdb\activos.csv'
$activos = Import-Csv $ruta
$activos | Where-Object AssetID -eq 'AS-LT-0043' |
  ForEach-Object {
    $_.Estado = 'Retirado'
    $_.Custodio = ''
    $_.Ubicacion = 'Lima/Almacen/Baja'
  }
$activos | Export-Csv $ruta -NoTypeInformation -Encoding UTF8
Import-Csv $ruta | Where-Object AssetID -eq 'AS-LT-0043'
```

**Verificación:** el activo sigue existiendo, ahora con estado "Retirado" y sin custodio. No se eliminó la fila.

## 11. Resultados esperados y criterios de verificación

| Criterio | Evidencia | Puntaje |
|---|---|---|
| Script ejecutado en dos equipos | Dos CSV con una fila y campos completos | 15 % |
| CMDB con diez activos | `activos.csv` con 10 filas y sin duplicados | 20 % |
| Asignaciones y licencias relacionadas | `asignaciones.csv` y `licencias.csv` coherentes | 15 % |
| Auditoría | `hallazgos.csv` con 1 faltante y 1 sobrante | 20 % |
| Reporte de garantías | CSV ordenado por vencimiento | 10 % |
| Expediente de baja | Checklist, disco sin particiones, estado "Retirado" | 15 % |
| Documentación | Informe breve con metodología y conclusiones | 5 % |

**Verificación final:**

```powershell
(Import-Csv C:\Lab17\cmdb\activos.csv).Count
(Import-Csv C:\Lab17\auditoria\hallazgos.csv).Count
Test-Path C:\Lab17\evidencias\checklist_baja_AS-LT-0043.txt
```

Debe obtener 10 activos, 2 hallazgos y `True`.

## 12. Errores frecuentes y solución

| Error | Causa | Solución |
|---|---|---|
| `Get-CimInstance` acceso denegado | Sesión sin privilegios | Abrir PowerShell como administrador |
| `Clear-Disk` falla | Disco en uso o protegido | Verificar número y desconectar la unidad |
| CSV con una sola columna | Separador regional `;` | Usar `-Delimiter ';'` o exportar con coma |
| Fechas no convertibles | Formato local o texto | Estandarizar a `AAAA-MM-DD` |
| Duplicados al importar | Asset ID o serie repetidos | Corregir y volver a validar |
| `Compare-Object` sin resultados | Rutas o columnas incorrectas | Revisar encabezados y contar filas |
| El disco de laboratorio no aparece | No conectado a la VM | Agregar disco virtual y volver a escanear |
| El script no encuentra la ruta | Directorio inexistente | Crear `C:\Lab17\inventarios` |

## 13. Entregables

1. `Get-AndesInventory.ps1`.
2. `inventarios\*.csv` con al menos dos equipos capturados.
3. `cmdb\activos.csv` con diez activos.
4. `cmdb\asignaciones.csv` y `cmdb\licencias.csv`.
5. `auditoria\hallazgos.csv` y `auditoria\garantias_por_vencer.csv`.
6. `evidencias\checklist_baja_AS-LT-0043.txt`.
7. Informe de una página con: alcance, método, hallazgos, acciones y conclusión.
8. Captura de `Get-Disk` después de `Clear-Disk` y del estado "Retirado" en la CMDB.

## 14. Limpieza del entorno y seguridad

- Apague y elimine las VM de laboratorio o restaure una instantánea.
- Elimine el disco virtual desechable después de la práctica.
- Borre los CSV de prueba si contienen datos reales; archive solo lo necesario.
- No reutilice contraseñas ni tokens de producción en el laboratorio.
- Revise que no queden discos conectados por error al host.
- Documente la limpieza y cierre la sesión administrativa.

## 15. Preguntas de cierre

1. ¿Qué diferencia hay entre un faltante y un sobrante en la auditoría?
2. ¿Por qué se conserva el registro del activo retirado?
3. ¿Qué evidencia demuestra que el disco de laboratorio quedó sin datos?
4. ¿Qué pasos faltarían para convertir esta práctica en un proceso de baja real?
5. ¿Qué datos del CSV no deberían compartirse sin restricciones?

## 16. Enlaces relacionados

- [README del módulo 17](./README.md)
- [Lección 01 — Gestión de activos, CMDB y ciclo de vida](./01-gestion-activos-cmdb-ciclo-vida.md)
- [Lección 02 — Inventario y herramientas](./02-inventario-herramientas-intune-snipeit-glpi.md)
- [Lección 03 — Auditoría, baja y protección de datos](./03-auditoria-baja-datos.md)
- [Módulo 15 — PowerShell y automatización](../15-powershell-automatizacion/README.md)
