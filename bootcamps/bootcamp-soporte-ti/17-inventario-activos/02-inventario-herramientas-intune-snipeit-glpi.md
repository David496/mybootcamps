# Lección 02 — Inventario y herramientas: Intune, Snipe-IT y GLPI

**Módulo:** 17 — Inventario de activos  
**Duración estimada:** 4 horas  
**Empresa de referencia:** Andes Soluciones S.A.C. (`andes.local`, `192.168.10.0/24`)

## Introducción y objetivos

Registrar equipos a mano funciona con diez unidades; con ochenta usuarios y dos sedes se vuelve insostenible. Esta lección compara los métodos de descubrimiento y enseña a capturar inventario con PowerShell, consolidarlo en CSV y operarlo con tres herramientas complementarias: Microsoft Intune para endpoints administrados en la nube, Snipe-IT para el inventario de activos y licencias, y GLPI para la gestión de servicios con inventario y descubrimiento de red.

Al terminar, el estudiante podrá:

1. Elegir entre inventario con agente, sin agente, por descubrimiento de red, en la nube o manual.
2. Capturar hardware, sistema operativo, discos, red y software con cmdlets de PowerShell y CIM.
3. Generar un CSV consistente y validarlo antes de importarlo.
4. Consultar y exportar el inventario de dispositivos y aplicaciones en Intune.
5. Cargar activos, modelos y licencias en Snipe-IT mediante CSV o API.
6. Desplegar el agente GLPI y revisar el inventario y el descubrimiento de red.
7. Diagnosticar agentes que no reportan, duplicados y datos inconsistentes.
8. Aplicar controles de seguridad sobre credenciales, exportaciones y API.

## 1. Métodos de descubrimiento

| Método | Cómo funciona | Ventajas | Limitaciones |
|---|---|---|---|
| Agente | Se instala un servicio en el endpoint y reporta a un servidor | Datos profundos, inventario de software y hardware | Requiere despliegue, permisos y mantenimiento |
| Sin agente (WMI/CIM) | Se consulta remotamente con credenciales | No instala software | Requiere firewall, credenciales y equipo encendido |
| Descubrimiento de red | Escanea rangos IP, SNMP, puertos y banners | Encuentra equipos de red e impresoras | No ve software; puede generar falsos positivos |
| Nube (MDM) | El dispositivo se enrola y reporta a Intune | Funciona fuera de la red corporativa | Depende de licencia y enrolamiento |
| Manual | Carga desde factura, acta o formulario | Sirve para activos sin agente | Propenso a errores y desactualización |

En la práctica se combinan: Intune o GLPI Agent para endpoints, SNMP para switches e impresoras, y registro manual para activos que no admiten agente. La calidad depende de una clave única (Asset ID o serie) y de un proceso de conciliación.

## 2. Inventario de hardware con PowerShell y CIM

**CIM (Common Information Model)** es el modelo estándar que expone información del sistema en Windows. El cmdlet `Get-CimInstance` consulta clases como `Win32_ComputerSystem` o `Win32_BIOS`. A diferencia de `Get-WmiObject`, CIM funciona con WSMan y es la vía recomendada en PowerShell moderno.

### 2.1 Identidad del equipo

```powershell
Get-CimInstance -ClassName Win32_ComputerSystem |
  Select-Object Name, Manufacturer, Model, TotalPhysicalMemory,
                Domain, UserName, NumberOfProcessors
```

Salida esperada (valores de ejemplo):

```text
Name                : LIMA-LT-042
Manufacturer        : LENOVO
Model               : 21MLS0AB00
TotalPhysicalMemory : 17179869184
Domain              : andes.local
UserName            : ANDES\mgarcia
NumberOfProcessors  : 1
```

`TotalPhysicalMemory` está en bytes. Para convertirlo a GB: `[math]::Round($cs.TotalPhysicalMemory / 1GB, 0)`.

```powershell
Get-CimInstance -ClassName Win32_BIOS |
  Select-Object SerialNumber, SMBIOSBIOSVersion, ReleaseDate
```

El número de serie de la BIOS debe coincidir con la etiqueta del fabricante. Algunos equipos devuelven `To be filled by O.E.M.` o un valor genérico; en ese caso se usa el serial del chasis (`Win32_SystemEnclosure`) y se documenta la excepción.

### 2.2 Procesador y memoria

```powershell
Get-CimInstance Win32_Processor |
  Select-Object Name, NumberOfCores, NumberOfLogicalProcessors, MaxClockSpeed

Get-CimInstance Win32_PhysicalMemory |
  Select-Object Manufacturer, PartNumber, Capacity, Speed, DeviceLocator
```

Para sumar la memoria instalada:

```powershell
$ramBytes = (Get-CimInstance Win32_PhysicalMemory |
  Measure-Object -Property Capacity -Sum).Sum
[math]::Round($ramBytes / 1GB, 0)
```

### 2.3 Discos y volúmenes

```powershell
Get-CimInstance Win32_DiskDrive |
  Select-Object Model, SerialNumber, InterfaceType, MediaType, Size

Get-Volume |
  Select-Object DriveLetter, FileSystemLabel, FileSystem, DriveType,
                HealthStatus, Size, SizeRemaining
```

`Get-Volume` muestra el estado de salud y el espacio libre. `SizeRemaining` está en bytes. Para un reporte legible:

```powershell
Get-Volume | Where-Object DriveLetter |
  Select-Object DriveLetter, FileSystemLabel, HealthStatus,
    @{N='LibreGB';E={[math]::Round($_.SizeRemaining/1GB,1)}},
    @{N='TotalGB';E={[math]::Round($_.Size/1GB,1)}}
```

### 2.4 Red

```powershell
Get-NetAdapter |
  Select-Object Name, InterfaceDescription, Status, MacAddress, LinkSpeed, ifIndex

Get-NetIPAddress -AddressFamily IPv4 |
  Where-Object { $_.IPAddress -notlike '127.*' } |
  Select-Object InterfaceAlias, IPAddress, PrefixLength, PrefixOrigin
```

Para obtener MAC, IP, DHCP y DNS en una sola consulta:

```powershell
Get-CimInstance Win32_NetworkAdapterConfiguration -Filter "IPEnabled=TRUE" |
  Select-Object Description, MACAddress, IPAddress, DHCPEnabled,
                DNSServerSearchOrder, DefaultIPGateway
```

**Nota:** la IP y la MAC son datos volátiles. Úselos para diagnóstico y descubrimiento, no como clave del activo.

### 2.5 Sistema operativo, actualizaciones y seguridad

```powershell
Get-ComputerInfo |
  Select-Object CsName, CsManufacturer, CsModel, BiosSerialNumber,
                OsName, OsVersion, WindowsVersion, OsArchitecture,
                CsTotalPhysicalMemory, OsInstallDate, OsLastBootUpTime
```

`Get-ComputerInfo` reúne información de varias clases, pero tarda más que una consulta CIM puntual. Úselo para una ficha completa, no dentro de un bucle de cientos de equipos.

```powershell
Get-HotFix | Sort-Object InstalledOn -Descending |
  Select-Object -First 10 HotFixID, Description, InstalledOn

Get-Tpm | Select-Object TpmPresent, TpmReady, ManufacturerIdTxt
Get-BitLockerVolume -MountPoint 'C:' |
  Select-Object MountPoint, VolumeStatus, ProtectionStatus, EncryptionPercentage
```

`Get-Tpm` y `Get-BitLockerVolume` requieren una sesión elevada. Si BitLocker no está habilitado, el campo de protección aparecerá como `Off`; no lo interprete como fallo del comando.

### 2.6 Periféricos

```powershell
Get-Printer | Select-Object Name, DriverName, PortName, Shared, Published

Get-CimInstance -Namespace root\wmi -ClassName WmiMonitorID |
  ForEach-Object {
    [PSCustomObject]@{
      Fabricante = (-join [char[]]($_.ManufacturerName | Where-Object { $_ -ne 0 })).Trim()
      Modelo     = (-join [char[]]($_.UserFriendlyName | Where-Object { $_ -ne 0 })).Trim()
      Serie      = (-join [char[]]($_.SerialNumberID | Where-Object { $_ -ne 0 })).Trim()
      Anio       = $_.YearOfManufacture
    }
  }
```

No todos los monitores exponen serie por WMI. Si el dato no aparece, registre el modelo y el Asset ID físico.

## 3. Inventario de software

### 3.1 Get-Package

```powershell
Get-Package |
  Select-Object Name, Version, ProviderName, Source |
  Sort-Object Name
```

`Get-Package` consulta los proveedores de PackageManagement (MSI, programas, MSU). Es rápido, pero no siempre muestra aplicaciones por usuario, portables, MSIX de la Store ni todos los instaladores de 32 bits. Para un inventario más completo, combine tres fuentes:

```powershell
$rutas = @(
  'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
  'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
  'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
)

Get-ItemProperty -Path $rutas -ErrorAction SilentlyContinue |
  Where-Object DisplayName |
  Select-Object DisplayName, DisplayVersion, Publisher, InstallDate |
  Sort-Object DisplayName -Unique
```

### 3.2 Conteo y exportación

```powershell
$software = Get-ItemProperty -Path $rutas -ErrorAction SilentlyContinue |
  Where-Object DisplayName |
  Select-Object DisplayName, DisplayVersion, Publisher, InstallDate

$software.Count
$software | Export-Csv .\software_LIMA-LT-042.csv -NoTypeInformation -Encoding UTF8
```

### 3.3 Limitaciones que debe documentar

- El inventario de software es una fotografía; no demuestra uso ni licenciamiento.
- Las aplicaciones portables pueden no registrarse.
- Las apps de Microsoft Store/MSIX requieren `Get-AppxPackage` para el usuario actual.
- Los instaladores por usuario en `HKCU` solo se ven en la sesión de ese usuario.
- Una aplicación puede aparecer con nombre comercial distinto al del contrato.
- La ausencia de un programa no prueba que no esté instalado en otro perfil.

## 4. Script completo de captura

El siguiente script genera una ficha CSV por equipo. Guárdelo como `Get-AndesInventory.ps1` y ejecútelo en una sesión elevada.

```powershell
[CmdletBinding()]
param(
  [Parameter(Mandatory)][string]$AssetID,
  [string]$OutputPath = ".\inventario_$env:COMPUTERNAME.csv"
)

$cs    = Get-CimInstance Win32_ComputerSystem
$bios  = Get-CimInstance Win32_BIOS
$os    = Get-CimInstance Win32_OperatingSystem
$cpu   = Get-CimInstance Win32_Processor | Select-Object -First 1
$ram   = (Get-CimInstance Win32_PhysicalMemory | Measure-Object Capacity -Sum).Sum
$disco = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
$nic   = Get-CimInstance Win32_NetworkAdapterConfiguration -Filter "IPEnabled=TRUE" |
         Select-Object -First 1

$ip = ($nic.IPAddress | Where-Object { $_ -match '^\d{1,3}(\.\d{1,3}){3}$' }) -join ';'

$registro = [PSCustomObject]@{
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
}

$registro | Export-Csv -Path $OutputPath -NoTypeInformation -Encoding UTF8
Write-Host "Inventario guardado en $OutputPath" -ForegroundColor Green
```

Ejecución:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\Get-AndesInventory.ps1 -AssetID 'AS-LT-0042'
Import-Csv .\inventario_LIMA-LT-042.csv | Format-List
```

**Verificación:** el CSV debe contener una fila, el Asset ID correcto, la serie de la BIOS y un valor de RAM coherente. Si `Serie` está vacío, revise la clase `Win32_BIOS` y documente el uso del serial del chasis.

## 5. Estructura CSV y consolidación

### 5.1 Columnas recomendadas

| Columna | Origen | Observación |
|---|---|---|
| `AssetID` | Etiqueta / CMDB | Clave principal; se asigna antes de importar |
| `Hostname` | `Win32_ComputerSystem.Name` | Puede cambiar; no es clave |
| `Fabricante` | `Win32_ComputerSystem.Manufacturer` | Normalizar mayúsculas |
| `Modelo` | `Win32_ComputerSystem.Model` | Puede ser código comercial |
| `Serie` | `Win32_BIOS.SerialNumber` | Validar unicidad |
| `SO`, `VersionSO` | `Win32_OperatingSystem` | Incluir edición y build |
| `RAM_GB`, `DiscoTotal_GB` | CIM / `Get-Volume` | Redondear para reportes |
| `IP`, `MAC` | CIM / `Get-NetAdapter` | Volátil |
| `Usuario` | `Win32_ComputerSystem.UserName` | Puede estar vacío si nadie inició sesión |
| `Capturado` | Fecha local | Sirve para medir actualidad |

### 5.2 Consolidar varios CSV

```powershell
$archivos = Get-ChildItem .\inventarios\*.csv
$consolidado = foreach ($archivo in $archivos) {
  Import-Csv $archivo.FullName
}
$consolidado | Export-Csv .\inventario_consolidado.csv -NoTypeInformation -Encoding UTF8
$consolidado.Count
```

Antes de cargar, valide:

```powershell
$datos = Import-Csv .\inventario_consolidado.csv
$datos | Group-Object Serie | Where-Object Count -gt 1 |
  Select-Object Name, Count
$datos | Where-Object { -not $_.AssetID -or -not $_.Serie } |
  Select-Object AssetID, Hostname, Serie
```

**Advertencia:** Excel puede convertir `000123` en `123` o una fecha en un formato distinto. Importe desde PowerShell o abra el CSV como texto; no guarde cambios de formato sin revisar.

## 6. Microsoft Intune

### 6.1 Qué aporta

Intune es la plataforma de administración de endpoints de Microsoft. Para inventario permite:

- Ver dispositivos enrolados, propietario, cumplimiento, cifrado y versión de SO.
- Consultar hardware (modelo, serie, RAM, almacenamiento) y aplicaciones detectadas.
- Exportar reportes y consultar datos vía Microsoft Graph.
- Aplicar perfiles de cumplimiento y acciones remotas (sincronizar, retirar, borrar).

No reemplaza una CMDB: no gestiona actas, custodia, garantías ni contratos. Se integra con el inventario corporativo mediante el número de serie o el nombre del dispositivo.

### 6.2 Requisitos y enrolamiento

- Licencia de Intune incluida en planes como Microsoft 365 E3/E5 o Business Premium, o adquirida por separado.
- Identidad en Microsoft Entra ID.
- Dispositivo Windows 10/11 compatible; para Autopilot, hash de hardware registrado.
- Usuario o dispositivo asignado al perfil de enrolamiento.

Vías habituales: Autopilot para equipos nuevos, inscripción automática por GPO o Entra para equipos unidos a Entra, y enrolamiento manual con cuenta corporativa. Confirme siempre qué método está habilitado en el tenant.

### 6.3 Consultar el inventario

1. Abra el portal de Microsoft Intune.
2. Vaya a **Dispositivos > Todos los dispositivos**.
3. Filtre por sistema operativo, cumplimiento, propietario o grupo.
4. Seleccione un equipo y revise **Resumen**, **Hardware**, **Aplicaciones detectadas** y **Estado de cumplimiento**.
5. Use **Exportar** para descargar el listado en CSV.
6. Para software, vaya a **Aplicaciones > Monitor > Aplicaciones detectadas**.

Los datos se actualizan según el check-in del dispositivo y la programación del servicio; no son en tiempo real. Un equipo apagado o sin internet puede mostrar información antigua.

### 6.4 Límites que debe conocer

- Las aplicaciones portables y parte del software por usuario no se detectan.
- Un dispositivo personal (BYOD) puede tener menos datos disponibles.
- El inventario de hardware depende del modelo y del fabricante.
- La exportación puede contener datos personales; aplicación mínimo privilegio.
- Intune no reemplaza el conteo físico ni la conciliación de licencias.

## 7. Snipe-IT

Snipe-IT es una aplicación web de código abierto (AGPLv3) para inventario de activos, licencias, accesorios y consumibles. Se despliega en un servidor LAMP/LEMP o con contenedores y se administra por navegador o API.

### 7.1 Entidades principales

| Entidad | Uso |
|---|---|
| Assets | Equipos y activos individuales con etiqueta y estado |
| Models | Modelo comercial, fabricante y categoría |
| Categories | Clasificación (laptop, monitor, impresora) |
| Status Labels | Disponible, asignado, en reparación, retirado |
| Locations | Sede, piso, oficina o almacén |
| Users | Custodios y responsables |
| Licenses | Productos, asientos y vencimientos |
| Accessories | Cargadores, docks, audífonos |
| Consumables | Tóner, cintas, repuestos de consumo |
| Components | Piezas reutilizables (RAM, disco) |
| Reports | Inventario, licencias, mantenimiento, auditoría |

### 7.2 Preparar la importación CSV

1. Descargue la plantilla de importación de la versión instalada.
2. Cree primero fabricantes, categorías, modelos, ubicaciones y estados.
3. Use el `asset_tag` como Asset ID y no lo modifique después.
4. Deje las columnas que no apliquen vacías; no invente IDs.
5. Valide que las fechas usen el formato aceptado por la instancia.
6. Importe una muestra de cinco filas y revise el resultado.
7. Cargue el resto y concilie contra el CSV fuente.

### 7.3 API con PowerShell

Genere un token de API en el perfil del usuario y guárdelo en una variable de entorno, nunca en el script.

```powershell
$headers = @{
  Authorization = "Bearer $env:SNIPE_TOKEN"
  Accept        = 'application/json'
}

$cuerpo = @{
  asset_tag = 'AS-LT-0042'
  name      = 'LIMA-LT-042'
  model_id  = 12
  status_id = 2
  location_id = 3
  serial    = 'PF3X1A2B'
  notes     = 'Equipo asignado a Soporte'
} | ConvertTo-Json

Invoke-RestMethod -Method Post `
  -Uri 'https://snipe.andes.local/api/v1/hardware' `
  -Headers $headers -ContentType 'application/json' -Body $cuerpo
```

**Verificación:** consulte el activo por `asset_tag` y confirme que el modelo, estado y ubicación existen. Un error `422` suele indicar un ID inválido o un campo obligatorio vacío.

## 8. GLPI y GLPI Inventory

GLPI es una plataforma de ITSM y gestión de activos (GPLv3). Combina mesa de ayuda, inventario, contratos, licencias, reservas y descubrimiento de red. El inventario se realiza con el **GLPI Agent** y el plugin **GLPI Inventory**.

### 8.1 Arquitectura

```mermaid
flowchart LR
  A[Endpoint Windows/Linux] -->|HTTPS 443| B[GLPI]
  C[Switch / impresora] -->|SNMP 161| D[GLPI Inventory]
  B --> D
  D --> E[(Base de datos)]
  B --> F[Mesa de ayuda / tickets]
  E --> G[Reportes y CMDB]
```

### 8.2 Despliegue del agente en Windows

Descargue el MSI oficial y ejecute una instalación silenciosa apuntando a la URL base de GLPI:

```powershell
msiexec /i .\GLPI-Agent-1.7-x64.msi /qn SERVER=http://glpi.andes.local/ RUNNOW=1
Get-Service GLPI-Agent
```

Si la versión instalada usa otra ruta o propiedad, consulte `glpi-agent --help` y la documentación del plugin. Verifique la conectividad:

```powershell
Test-NetConnection glpi.andes.local -Port 443
Invoke-WebRequest http://glpi.andes.local/ -UseBasicParsing | Select-Object StatusCode
```

### 8.3 Despliegue en Linux

```bash
sudo apt update
sudo apt install -y glpi-agent
sudo systemctl status glpi-agent
```

Edite `/etc/glpi-agent/conf.d/agent.cfg` o el archivo de configuración correspondiente y defina:

```ini
server = http://glpi.andes.local/
```

Luego reinicie y revise el log:

```bash
sudo systemctl restart glpi-agent
sudo journalctl -u glpi-agent -n 50 --no-pager
```

### 8.4 Descubrimiento de red

El plugin GLPI Inventory permite programar tareas de descubrimiento sobre rangos autorizados, con credenciales SNMP y SSH de solo lectura. Antes de ejecutar:

1. Documente el rango y la ventana aprobada.
2. Use una cuenta de descubrimiento con mínimo privilegio.
3. Excluya equipos críticos o segmentos que no correspondan.
4. Programe fuera del horario productivo.
5. Revise los equipos no gestionados y decida si se incorporan.

**Advertencia:** un escaneo sin autorización puede saturar la red, activar alertas de seguridad o incumplir políticas internas. El descubrimiento se planifica con el área de redes y seguridad.

## 9. Comparación de herramientas

| Criterio | Intune | Snipe-IT | GLPI |
|---|---|---|---|
| Modelo | SaaS de Microsoft | Autoalojado | Autoalojado |
| Licencia | Suscripción | AGPLv3 | GPLv3 |
| Inventario automático | Sí, por enrolamiento | Limitado; API/CSV | Sí, agente y red |
| Software detectado | Sí, aplicaciones detectadas | No nativo | Sí, agente |
| ITSM / tickets | No | No | Sí |
| Licencias y contratos | Parcial | Sí | Sí |
| Acciones remotas | Sí | No | Limitadas |
| Ideal para | Endpoints modernos | Activos y licencias | Mesa de ayuda + CMDB |

No es necesario elegir una sola. Un escenario común en Andes es Intune para cumplimiento y acciones remotas, GLPI para tickets e inventario de red, y Snipe-IT para el inventario financiero y las licencias si no se usa el módulo de GLPI.

## 10. Administración centralizada

El inventario debe integrarse con la administración diaria:

- **Active Directory:** validar que el equipo está unido, la cuenta de equipo existe y la última sesión es reciente.
- **GPO:** aplicar políticas de seguridad y restricciones; registrar qué GPO afecta al equipo.
- **Intune:** perfiles de cumplimiento, cifrado, actualizaciones y detección de aplicaciones.
- **GLPI:** tickets, cambios, contratos y historial del activo.
- **Monitoreo:** disponibilidad y alertas se conectan con el módulo 18.

Un equipo puede estar en el inventario y no estar administrado. La meta es que todo activo asignado tenga agente, política y responsable.

## 11. Procedimientos paso a paso

### 11.1 Capturar y exportar el inventario de un equipo

**Objetivo:** generar un CSV confiable para la CMDB.

**Requisitos:** PowerShell 5.1 o 7.x, permisos de administrador para TPM/BitLocker, etiqueta del activo.

1. Abra PowerShell como administrador.
2. Ejecute `Get-AndesInventory.ps1 -AssetID 'AS-LT-0042'`.
3. Verifique que el archivo exista y tenga una fila.
4. Revise serie, RAM, disco e IP.
5. Adjunte el CSV al registro del activo o cárguelo en la herramienta.
6. Registre la fecha de captura.

**Verificación:**

```powershell
$fila = Import-Csv .\inventario_LIMA-LT-042.csv
$fila | Format-List
if (-not $fila.Serie) { Write-Warning 'Serie vacía: revisar BIOS' }
```

### 11.2 Exportar el inventario de Intune

1. Inicie sesión con un rol de solo lectura o administrador de dispositivos.
2. Vaya a **Dispositivos > Todos los dispositivos**.
3. Aplique filtros y seleccione **Exportar**.
4. Descargue el CSV y ábralo con UTF-8.
5. Compare la cantidad de dispositivos con la CMDB.
6. Documente la fecha de exportación y el filtro usado.

### 11.3 Importar activos en Snipe-IT

1. Cree las entidades relacionadas (modelo, estado, ubicación).
2. Descargue la plantilla y complete una muestra.
3. Importe la muestra y revise errores.
4. Corrija y cargue el lote completo.
5. Verifique cinco activos al azar contra el CSV.
6. Registre el resultado y los duplicados.

### 11.4 Verificar el agente GLPI

1. Confirme el servicio `GLPI-Agent` en ejecución.
2. Revise el log del agente.
3. Espere el primer inventario o fuerza una ejecución.
4. Busque el equipo en GLPI por nombre o serie.
5. Confirme que los datos de hardware y software coinciden.
6. Si no aparece, revise URL, firewall, certificado y versión.

## 12. Diagnóstico de problemas

| Síntoma | Causa probable | Comprobación | Solución |
|---|---|---|---|
| `Get-CimInstance` devuelve acceso denegado | Falta de permisos o DCOM/WMI bloqueado | Ejecutar como administrador; probar localmente | Ajustar permisos y firewall |
| `Get-Package` no lista un programa | Instalación por usuario, portable o MSIX | Revisar registro y `Get-AppxPackage` | Complementar fuente de inventario |
| CSV con caracteres extraños | Codificación incorrecta | Abrir con UTF-8 | Exportar con `-Encoding UTF8` |
| Serie vacía o genérica | BIOS no expone el dato | Comparar con etiqueta y chasis | Usar `Win32_SystemEnclosure` y documentar |
| Intune no muestra el equipo | No está enrolado o no sincronizó | Revisar Acceso al trabajo y estado de administración | Enrolar y forzar sincronización |
| Duplicados en Snipe-IT | Importación repetida o Asset ID distinto | Buscar por serie y etiqueta | Fusionar y validar unicidad |
| GLPI Agent no reporta | URL incorrecta, TLS o firewall | Revisar log y `Test-NetConnection` | Corregir configuración y reiniciar |
| Descubrimiento no ve un switch | SNMP deshabilitado o comunidad incorrecta | Probar `snmpwalk` desde el servidor | Habilitar SNMP y ajustar ACL |

## 13. Buenas prácticas y seguridad

- Use una cuenta de descubrimiento de solo lectura; nunca credenciales de dominio administrador.
- Guarde tokens de API en un gestor de secretos, no en el repositorio ni en el CSV.
- Firme y cifre las exportaciones; limpie los archivos temporales al terminar.
- Documente el rango de descubrimiento y obtenga autorización antes de escanear.
- Mantenga actualizados agente, plugin y servidor; verifique compatibilidad.
- No importe datos sin validar serie, modelo y propietario.
- Separe el inventario de producción del de laboratorio.
- Registre quién consulta o modifica datos sensibles.
- Programe la captura periódica, pero conserve la fecha de cada fotografía.
- Pruebe la restauración del servidor de inventario; un inventario sin respaldo también se pierde.

## 14. Errores que debe evitar un profesional

- Confiar en una sola fuente de inventario y asumir que está completa.
- Usar el hostname como clave de importación.
- Ejecutar `Get-Package` y creer que ese es todo el software instalado.
- Importar un CSV sin revisar codificación, fechas y ceros iniciales.
- Compartir el token de API en capturas o correos.
- Instalar el agente GLPI con credenciales de administrador de dominio.
- Escanear toda la red sin ventana ni autorización.
- Ignorar los equipos no gestionados que aparecen en el descubrimiento.
- No documentar la versión de la herramienta ni la fecha de exportación.
- Borrar registros duplicados sin conservar el historial de tickets.

## 15. Ejemplo práctico guiado

**Escenario:** Andes Soluciones recibe cinco laptops para el área comercial. Se necesita un inventario consolidado y una muestra cargada en Snipe-IT.

1. Etiquete las laptops como `AS-LT-0050` a `AS-LT-0054`.
2. En cada equipo, ejecute:

```powershell
.\Get-AndesInventory.ps1 -AssetID 'AS-LT-0050' -OutputPath .\inventarios\AS-LT-0050.csv
```

3. Copie los CSV a una carpeta común y consolide:

```powershell
$datos = Get-ChildItem .\inventarios\*.csv | ForEach-Object {
  Import-Csv $_.FullName
}
$datos | Export-Csv .\comercial_2026-12.csv -NoTypeInformation -Encoding UTF8
```

4. Valide duplicados y campos vacíos:

```powershell
$datos | Group-Object Serie | Where-Object Count -gt 1
$datos | Where-Object { -not $_.Serie -or -not $_.Hostname }
```

5. Cree en Snipe-IT el modelo, la ubicación y el estado.
6. Importe una fila de prueba y confirme el `asset_tag`.
7. Importe el resto y verifique que los cinco equipos aparezcan como "Disponible" o "Asignado" según corresponda.
8. Adjunte el CSV consolidado al acta de recepción y actualice la CMDB.

**Resultado esperado:** cinco activos únicos, con serie, modelo, RAM, disco y fecha de captura; sin duplicados; con ubicación y estado consistentes.

## 16. Preguntas de repaso

1. ¿Qué diferencia hay entre un agente y el descubrimiento de red?
2. ¿Por qué `Get-ComputerInfo` no debe usarse en un bucle masivo?
3. ¿Qué fuentes debe combinar para inventariar software en Windows?
4. ¿Qué datos de red son volátiles y por qué no deben ser la clave del activo?
5. ¿Qué limitaciones tiene el inventario de Intune?
6. ¿Para qué sirve el `asset_tag` en Snipe-IT?
7. ¿Qué entidades deben existir antes de importar activos en Snipe-IT?
8. ¿Cómo se verifica que el agente GLPI está reportando?
9. ¿Qué precauciones se toman antes de un descubrimiento de red?
10. ¿Cómo se protege un token de API?

## 17. Referencias

- [Get-CimInstance](https://learn.microsoft.com/es-es/powershell/module/cimcmdlets/get-ciminstance) — Documentación oficial. Consultado: 2026-12-11.
- [Get-ComputerInfo](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.management/get-computerinfo) — Documentación oficial. Consultado: 2026-12-11.
- [Get-Package](https://learn.microsoft.com/es-es/powershell/module/packagemanagement/get-package) — Documentación oficial. Consultado: 2026-12-11.
- [Get-Volume](https://learn.microsoft.com/es-es/powershell/module/storage/get-volume) — Documentación oficial. Consultado: 2026-12-11.
- [Get-NetAdapter](https://learn.microsoft.com/es-es/powershell/module/netadapter/get-netadapter) — Documentación oficial. Consultado: 2026-12-11.
- [Inventario de dispositivos en Intune](https://learn.microsoft.com/es-es/mem/intune/remote-actions/device-inventory) — Documentación oficial. Consultado: 2026-12-11.
- [Aplicaciones detectadas en Intune](https://learn.microsoft.com/es-es/mem/intune/apps/apps-discovered-apps) — Documentación oficial. Consultado: 2026-12-11.
- [Snipe-IT: documentación](https://snipe-it.readme.io/docs) — Documentación oficial. Consultado: 2026-12-11.
- [Snipe-IT: API](https://snipe-it.readme.io/reference/api-overview) — Documentación oficial. Consultado: 2026-12-11.
- [GLPI: documentación](https://glpi-project.org/documentation/) — Documentación oficial. Consultado: 2026-12-11.
- [GLPI Inventory plugin](https://github.com/glpi-project/glpi-inventory-plugin) — Repositorio oficial. Consultado: 2026-12-11.
- [GLPI Agent](https://github.com/glpi-project/glpi-agent) — Repositorio oficial. Consultado: 2026-12-11.

## 18. Enlaces relacionados

- [README del módulo 17](./README.md)
- [Lección 01 — Gestión de activos y ciclo de vida](./01-gestion-activos-cmdb-ciclo-vida.md)
- [Lección 03 — Auditoría, baja y protección de datos](./03-auditoria-baja-datos.md)
- [Laboratorio del módulo](./LABORATORIO.md)
- [Módulo 15 — PowerShell y automatización](../15-powershell-automatizacion/README.md)
