# Lección 03 — Inventarios, cuentas de Active Directory, CSV e informes

## Introducción y objetivos

Un inventario confiable responde qué equipos existen, quién los usa, dónde están, qué sistema operativo tienen, cuánto almacenamiento libre queda y cuándo fueron vistos por última vez. En Andes Soluciones S.A.C. esa información se necesita para renovaciones, licencias, soporte, auditoría y continuidad. Hacerla a mano en 80 equipos es inviable; un script bien diseñado la produce en minutos y deja evidencia.

Esta lección también cubre las consultas de Active Directory que la mesa de ayuda usa a diario: cuentas bloqueadas, usuarios inactivos, equipos sin uso, grupos y cuentas sin correo. El resultado se exporta a CSV y se convierte en un informe legible.

Al terminar, el estudiante podrá:

1. Diseñar un esquema de inventario con campos útiles y verificables.
2. Recopilar datos de hardware, sistema, disco y red con CIM.
3. Consultar usuarios y equipos de Active Directory con el módulo `ActiveDirectory`.
4. Detectar cuentas bloqueadas, deshabilitadas, inactivas o sin correo.
5. Exportar CSV con delimitador y codificación compatibles con Excel.
6. Consolidar varios CSV y generar un informe HTML.
7. Documentar limitaciones, fecha de corte y fuente de cada dato.

## 1. Diseño de un inventario útil

Antes de escribir código se define el esquema. Un inventario sin identificador único, fecha y fuente no sirve para tomar decisiones.

| Campo | Tipo | Fuente | Obligatorio |
|---|---|---|---|
| `Equipo` | Texto | `$env:COMPUTERNAME` o lista de entrada | Sí |
| `NumeroActivo` | Texto | Etiqueta física o `Win32_SystemEnclosure.SMBIOSAssetTag` | Sí |
| `Serial` | Texto | `Win32_BIOS.SerialNumber` | Sí, si existe |
| `Fabricante` | Texto | `Win32_ComputerSystem.Manufacturer` | Sí |
| `Modelo` | Texto | `Win32_ComputerSystem.Model` | Sí |
| `SistemaOperativo` | Texto | `Win32_OperatingSystem.Caption` | Sí |
| `Version` | Texto | `Win32_OperatingSystem.Version` | Sí |
| `CPU` | Texto | `Win32_Processor.Name` | Sí |
| `Nucleos` | Entero | `Win32_Processor.NumberOfCores` | Sí |
| `RAM_GB` | Decimal | `Win32_ComputerSystem.TotalPhysicalMemory` | Sí |
| `DiscoTotal_GB` | Decimal | Suma de `Win32_LogicalDisk` | Sí |
| `DiscoLibre_GB` | Decimal | Suma de `FreeSpace` | Sí |
| `IP` | Texto | `Win32_NetworkAdapterConfiguration` | Sí |
| `MAC` | Texto | `Win32_NetworkAdapterConfiguration` | Sí |
| `Dominio` | Texto | `Win32_ComputerSystem.Domain` | Sí |
| `Sitio` | Texto | Mapa de subred | Sí |
| `Usuario` | Texto | `Win32_ComputerSystem.UserName` | No |
| `FechaCorte` | Fecha | `Get-Date` | Sí |

Reglas de diseño:

- Un registro por equipo y por ejecución.
- Fecha en formato `yyyy-MM-dd HH:mm:ss` para evitar ambigüedad entre culturas.
- Campos vacíos explícitos, no cadenas como `N/A` mezcladas con datos.
- Serial y hostname normalizados con `Trim()` y mayúsculas.
- El sitio se deduce de la subred: `192.168.10.0/24` es Lima y `192.168.20.0/24` es la sede secundaria.
- El inventario no reemplaza al sistema de activos; es una fuente de verificación.

## 2. Consultas de hardware y sistema

```powershell
$cs   = Get-CimInstance Win32_ComputerSystem
$os   = Get-CimInstance Win32_OperatingSystem
$bios = Get-CimInstance Win32_BIOS
$cpu  = Get-CimInstance Win32_Processor | Select-Object -First 1
$enc  = Get-CimInstance Win32_SystemEnclosure

[pscustomobject]@{
    Equipo       = $env:COMPUTERNAME
    Fabricante   = $cs.Manufacturer.Trim()
    Modelo       = $cs.Model.Trim()
    Serial       = $bios.SerialNumber.Trim()
    Activo       = ($enc.SMBIOSAssetTag -join '').Trim()
    Sistema      = $os.Caption
    Version      = $os.Version
    Build        = $os.BuildNumber
    CPU          = $cpu.Name.Trim()
    Nucleos      = $cpu.NumberOfCores
    RAM_GB       = [math]::Round($cs.TotalPhysicalMemory / 1GB, 2)
    Dominio      = $cs.Domain
    Usuario      = $cs.UserName
}
```

En equipos virtuales el serial puede ser genérico o vacío. En ese caso se usa el hostname como identificador y se registra la limitación. `Win32_SystemEnclosure.SMBIOSAssetTag` puede devolver un arreglo; se une con `-join ''` antes de limpiar.

Discos y red:

```powershell
$discos = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3"
$totalGB = [math]::Round(($discos | Measure-Object -Property Size -Sum).Sum / 1GB, 2)
$libreGB = [math]::Round(($discos | Measure-Object -Property FreeSpace -Sum).Sum / 1GB, 2)

$red = Get-CimInstance Win32_NetworkAdapterConfiguration -Filter "IPEnabled=True" |
    Select-Object -First 1
$ipv4 = @($red.IPAddress) | Where-Object { $_ -match '^\d{1,3}(\.\d{1,3}){3}$' }

[pscustomobject]@{
    DiscoTotal_GB = $totalGB
    DiscoLibre_GB = $libreGB
    IP            = $ipv4 -join ', '
    MAC           = $red.MACAddress
}
```

`IPEnabled=True` puede devolver varias tarjetas, incluidas VPN o virtuales. Para un inventario se elige la tarjeta con gateway o la que corresponde a la subred corporativa; no se debe tomar la primera sin revisar.

## 3. Active Directory: preparación

El módulo `ActiveDirectory` forma parte de RSAT (Remote Server Administration Tools). En Windows 10/11:

```powershell
Get-WindowsCapability -Online -Name 'Rsat.ActiveDirectory*'
Add-WindowsCapability -Online -Name 'Rsat.ActiveDirectory.DS-LDS.Tools~~~~0.0.1.0'
Import-Module ActiveDirectory
Get-Command -Module ActiveDirectory | Measure-Object
```

El nombre exacto de la capacidad puede variar según la versión de Windows. Para consultar el disponible:

```powershell
Get-WindowsCapability -Online | Where-Object Name -like 'Rsat.ActiveDirectory*'
```

En Windows Server:

```powershell
Install-WindowsFeature RSAT-AD-PowerShell
Import-Module ActiveDirectory
```

Se requiere pertenecer a un grupo con permisos de lectura sobre el dominio. Un técnico de mesa de ayuda no necesita derechos de administrador de dominio para consultar; sí para desbloquear cuentas si la política lo permite.

## 4. Consultas de usuarios y equipos

```powershell
Get-ADUser -Identity jperez -Properties DisplayName, Mail, LockedOut,
    LastLogonDate, PasswordLastSet, MemberOf |
    Select-Object SamAccountName, Name, DisplayName, Mail, Enabled,
        LockedOut, LastLogonDate, PasswordLastSet

Get-ADUser -Filter 'Enabled -eq $true' -SearchBase 'OU=Lima,DC=andes,DC=local' `
    -Properties Mail, LastLogonDate |
    Select-Object SamAccountName, Name, Mail, LastLogonDate |
    Sort-Object Name

Get-ADComputer -Filter * -Properties OperatingSystem, OperatingSystemVersion,
    LastLogonDate, Description |
    Select-Object Name, DNSHostName, OperatingSystem, OperatingSystemVersion,
        LastLogonDate, Description |
    Sort-Object Name
```

`LastLogonDate` es una fecha aproximada derivada de `lastLogonTimestamp`, que se replica entre controladores. No sirve para auditoría exacta. `LastLogon` es exacto pero no se replica y debe consultarse en cada controlador. Para inventario y depuración, `LastLogonDate` es suficiente si se documenta la limitación.

Filtros y rendimiento:

- Usar `-SearchBase` para limitar la búsqueda a una unidad organizativa.
- Pedir solo las propiedades necesarias con `-Properties`.
- Evitar `-Filter *` sobre dominios grandes sin `-ResultSetSize`.
- No usar `Get-ADUser -Filter * | Where-Object` cuando el filtro se puede hacer en el servidor.
- Las consultas de escritura requieren autorización y registro.

```powershell
$dias = 90
$limite = (Get-Date).AddDays(-$dias)
Get-ADUser -Filter 'Enabled -eq $true' -Properties LastLogonDate |
    Where-Object { $_.LastLogonDate -lt $limite -or $null -eq $_.LastLogonDate } |
    Select-Object SamAccountName, Name, LastLogonDate, DistinguishedName
```

El filtro `Where-Object` se ejecuta en el cliente después de traer los usuarios. Para 80 cuentas es aceptable; para miles se usa `Search-ADAccount` o un filtro LDAP más específico.

## 5. Cuentas bloqueadas, inactivas y sin correo

```powershell
Search-ADAccount -LockedOut -UsersOnly |
    Select-Object Name, SamAccountName, LastLogonDate, LockedOut

Search-ADAccount -AccountDisabled -UsersOnly |
    Select-Object Name, SamAccountName, LastLogonDate

Search-ADAccount -AccountInactive -TimeSpan ([timespan]::FromDays(90)) -UsersOnly |
    Select-Object Name, SamAccountName, LastLogonDate

Get-ADUser -Filter * -Properties Mail |
    Where-Object { [string]::IsNullOrWhiteSpace($_.Mail) } |
    Select-Object SamAccountName, Name, Enabled, DistinguishedName
```

`Search-ADAccount` devuelve objetos de AD con propiedades específicas. `-UsersOnly` excluye equipos. La inactividad se basa en `LastLogonDate`; una cuenta de servicio o una cuenta usada solo por una aplicación puede parecer inactiva y no serlo.

Antes de deshabilitar una cuenta:

1. Confirmar con el responsable del área y con Recursos Humanos si corresponde.
2. Revisar si es cuenta de servicio, robot o integración.
3. Revisar grupos, buzones, tareas programadas y aplicaciones asociadas.
4. Documentar la decisión y la fecha.
5. Deshabilitar primero, eliminar después de un periodo aprobado.

Desbloqueo de una cuenta:

```powershell
Unlock-ADAccount -Identity jperez
Get-ADUser -Identity jperez -Properties LockedOut | Select-Object SamAccountName, LockedOut
```

El desbloqueo exige verificar la identidad del usuario por un canal confiable, no solo por el correo. Si la cuenta se bloquea repetidamente, hay credenciales antiguas en un dispositivo, una aplicación o un servicio; desbloquear sin investigar solo pospone el problema.

Grupos y pertenencia:

```powershell
Get-ADPrincipalGroupMembership -Identity jperez |
    Select-Object Name, GroupCategory, GroupScope

Get-ADGroupMember -Identity 'Soporte-TI' -Recursive |
    Select-Object Name, SamAccountName, objectClass
```

`Get-ADGroupMember -Recursive` puede fallar si el grupo contiene objetos de otro dominio o cuentas eliminadas. En ese caso se consulta sin `-Recursive` y se resuelve cada objeto.

## 6. Exportación CSV correcta

```powershell
$filas = @(
    [pscustomobject]@{ Equipo = 'PC-01'; RAM_GB = 16; IP = '192.168.10.45' }
    [pscustomobject]@{ Equipo = 'PC-02'; RAM_GB = 8; IP = '192.168.10.46' }
)

$filas | Export-Csv -Path C:\AndesTI\inventario.csv `
    -NoTypeInformation -Encoding UTF8 -Delimiter ';'
```

Puntos que fallan con frecuencia:

- **Delimitador**: Excel en configuración regional española suele esperar `;`. Sin `-Delimiter ';'`, todo queda en una columna.
- **Codificación**: `UTF8` evita pérdida de tildes y eñes. En Windows PowerShell 5.1 el archivo lleva BOM; Excel lo interpreta bien.
- **`#TYPE`**: `-NoTypeInformation` elimina la primera línea de tipo.
- **Fechas**: exportar como texto `yyyy-MM-dd HH:mm:ss` o como `[datetime]`; no mezclar formatos.
- **Nulos**: una propiedad vacía produce celda vacía; no usar `"NULL"` como texto.
- **Nombres**: evitar espacios y tildes en encabezados si el CSV se procesa con otras herramientas.
- **Filas vacías**: validar `Count` antes de exportar; un CSV con solo encabezados no es un inventario.

Lectura y consolidación:

```powershell
$datos = Import-Csv C:\AndesTI\inventario.csv -Delimiter ';'
$datos.Count
$datos | Group-Object Sitio | Select-Object Name, Count
$datos | Where-Object { [double]$_.DiscoLibre_GB -lt 40 } |
    Select-Object Equipo, DiscoLibre_GB, Sitio
```

`Import-Csv` devuelve cadenas. Para comparar números hay que convertir con `[double]`, `[int]` o `[datetime]`. Si la conversión falla, el valor es inválido y debe corregirse en el origen.

Consolidar varios archivos:

```powershell
$consolidado = Get-ChildItem C:\AndesTI\Inventario -Filter '*.csv' |
    ForEach-Object {
        Import-Csv $_.FullName -Delimiter ';' |
            Select-Object Equipo, Serial, Modelo, RAM_GB, DiscoLibre_GB, Sitio, FechaCorte
    }

$consolidado | Export-Csv C:\AndesTI\inventario-consolidado.csv `
    -NoTypeInformation -Encoding UTF8 -Delimiter ';'
```

## 7. Informes HTML y resúmenes

```powershell
$datos = Import-Csv C:\AndesTI\inventario.csv -Delimiter ';'
$porSitio = $datos | Group-Object Sitio |
    Select-Object Name, Count,
        @{Name = 'RAMPromedioGB'; Expression = {
            [math]::Round((($_.Group | Measure-Object { [double]$_.RAM_GB } -Average).Average), 2)
        }}

$html = $porSitio | ConvertTo-Html -Title 'Inventario Andes Soluciones' `
    -PreContent '<h1>Resumen por sitio</h1>' `
    -PostContent "<p>Generado: $(Get-Date -Format 'yyyy-MM-dd HH:mm')</p>"

$html | Set-Content C:\AndesTI\informe.html -Encoding UTF8
```

`ConvertTo-Html` genera una tabla HTML. Para un informe presentable se agrega CSS con `-Head` o se envuelve el resultado. No se debe usar Excel COM (`New-Object -ComObject Excel.Application`) en un servidor: requiere Excel instalado, deja procesos colgados y no es apto para tareas desatendidas.

Indicadores útiles:

| Indicador | Cálculo | Uso |
|---|---|---|
| Equipos inventariados | `Count` de filas | Cobertura |
| Equipos con disco bajo | `DiscoLibre_GB < 40` | Riesgo operativo |
| RAM promedio | `Measure-Object RAM_GB -Average` | Renovación |
| Equipos por sitio | `Group-Object Sitio` | Distribución |
| Seriales duplicados | `Group-Object Serial` con `Count > 1` | Error de datos o clonación |
| Equipos sin dominio | `Dominio` vacío | Equipos fuera de gestión |

## 8. Procedimiento paso a paso: inventario de 80 equipos

**Objetivo**: recopilar información de los equipos de la sede Lima y generar un CSV consolidado.

**Requisitos**: lista de equipos, conectividad WMI/DCOM o PowerShell Remoting, cuenta con permisos de lectura y carpeta de salida.

**Preparación**:

```powershell
New-Item -ItemType Directory -Path C:\AndesTI\Inventario -Force
@'
PC-SOPORTE-01
PC-CONTABILIDAD-02
PC-VENTAS-03
'@ | Set-Content C:\AndesTI\equipos.txt -Encoding UTF8
```

En producción, la lista se obtiene de Active Directory:

```powershell
Get-ADComputer -Filter 'Enabled -eq $true' -Properties LastLogonDate |
    Where-Object { $_.LastLogonDate -gt (Get-Date).AddDays(-30) } |
    Select-Object -ExpandProperty Name |
    Set-Content C:\AndesTI\equipos.txt -Encoding UTF8
```

**Pasos**:

1. Probar conectividad y permisos con un solo equipo.
2. Ejecutar el script de inventario con la lista.
3. Revisar filas con error y corregir conectividad o credenciales.
4. Consolidar los CSV.
5. Validar duplicados y campos vacíos.
6. Entregar el informe y archivar la evidencia.

**Verificación**:

```powershell
$datos = Import-Csv C:\AndesTI\Inventario\inventario-consolidado.csv -Delimiter ';'
$datos.Count
$datos | Where-Object { [string]::IsNullOrWhiteSpace($_.Serial) } | Select-Object Equipo
$datos | Group-Object Serial | Where-Object Count -gt 1
```

**Errores esperados**: equipo apagado, firewall que bloquea WMI, credenciales sin permiso, serial vacío en máquina virtual, IP de VPN en lugar de la LAN y CSV bloqueado por Excel.

## 9. Script completo de inventario

```powershell
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string[]]$Equipo,
    [string]$Salida = 'C:\AndesTI\Inventario',
    [ValidateSet('Lima', 'Sede secundaria')][string]$Sitio = 'Lima'
)

$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Path $Salida -Force | Out-Null
$sello = Get-Date -Format 'yyyyMMdd-HHmmss'
$filas = foreach ($nombre in $Equipo) {
    try {
        $cs   = Get-CimInstance Win32_ComputerSystem -ComputerName $nombre -ErrorAction Stop
        $os   = Get-CimInstance Win32_OperatingSystem -ComputerName $nombre -ErrorAction Stop
        $bios = Get-CimInstance Win32_BIOS -ComputerName $nombre -ErrorAction Stop
        $cpu  = Get-CimInstance Win32_Processor -ComputerName $nombre -ErrorAction Stop |
            Select-Object -First 1
        $discos = Get-CimInstance Win32_LogicalDisk -ComputerName $nombre `
            -Filter "DriveType=3" -ErrorAction Stop
        $red = Get-CimInstance Win32_NetworkAdapterConfiguration -ComputerName $nombre `
            -Filter "IPEnabled=True" -ErrorAction Stop | Select-Object -First 1
        $ipv4 = @($red.IPAddress) | Where-Object { $_ -match '^\d{1,3}(\.\d{1,3}){3}$' }

        [pscustomobject]@{
            Equipo        = $nombre
            Serial        = "$($bios.SerialNumber)".Trim()
            Fabricante    = "$($cs.Manufacturer)".Trim()
            Modelo        = "$($cs.Model)".Trim()
            Sistema       = $os.Caption
            Version       = $os.Version
            CPU           = "$($cpu.Name)".Trim()
            Nucleos       = $cpu.NumberOfCores
            RAM_GB        = [math]::Round($cs.TotalPhysicalMemory / 1GB, 2)
            DiscoTotal_GB = [math]::Round((($discos | Measure-Object Size -Sum).Sum) / 1GB, 2)
            DiscoLibre_GB = [math]::Round((($discos | Measure-Object FreeSpace -Sum).Sum) / 1GB, 2)
            IP            = $ipv4 -join ', '
            MAC           = $red.MACAddress
            Dominio       = $cs.Domain
            Sitio         = $Sitio
            FechaCorte    = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
            Estado        = 'OK'
        }
    }
    catch {
        [pscustomobject]@{
            Equipo     = $nombre
            Sitio      = $Sitio
            FechaCorte = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
            Estado     = "Error: $($_.Exception.Message)"
        }
    }
}

$archivo = Join-Path $Salida "inventario-$sello.csv"
$filas | Export-Csv -Path $archivo -NoTypeInformation -Encoding UTF8 -Delimiter ';'
"Archivo: $archivo"
"Equipos: $($filas.Count); errores: $(($filas | Where-Object Estado -ne 'OK').Count)"
```

El script devuelve una fila por equipo, incluso cuando falla, para que el error quede auditado. `Estado` distingue `OK` de `Error`. La salida es un CSV con encabezados y delimitador `;`.

## 10. Comandos y salida

| Comando | Salida | Uso |
|---|---|---|
| `Get-ADUser -Identity` | Usuario con propiedades | Consulta individual |
| `Get-ADComputer -Filter` | Equipos del dominio | Base del inventario |
| `Search-ADAccount -LockedOut` | Cuentas bloqueadas | Mesa de ayuda |
| `Search-ADAccount -AccountInactive` | Cuentas sin inicio reciente | Depuración |
| `Get-ADGroupMember` | Integrantes de un grupo | Validar permisos |
| `Export-Csv` | Archivo con encabezados | Entregable |
| `Import-Csv` | Objetos desde CSV | Consolidar y validar |
| `ConvertTo-Html` | Documento HTML | Informe a jefatura |

## 11. Diagnóstico de problemas

| Síntoma | Causa probable | Solución |
|---|---|---|
| `Get-ADUser` no reconocido | RSAT ausente | Instalar la capacidad o el rol RSAT |
| `Insufficient access rights` | Permisos de AD | Solicitar lectura o delegación mínima |
| CSV en una sola columna | Delimitador incorrecto | `-Delimiter ';'` |
| Tildes dañadas | Codificación incorrecta | `-Encoding UTF8` y abrir con UTF-8 |
| Seriales duplicados | Clonación o dato genérico | Revisar activo físico y BIOS |
| Equipos remotos fallan | WMI/DCOM bloqueado | Habilitar reglas o usar remoting |
| `LastLogonDate` vacío | Cuenta nunca inició sesión | Validar con `LastLogon` o revisar uso |
| Excel bloquea el CSV | Archivo abierto | Cerrar Excel o escribir en otra ruta |

## 12. Buenas prácticas y seguridad

- Consultar solo los datos necesarios y limitar la búsqueda a la OU correcta.
- No exportar contraseñas, hashes, tokens ni datos personales innecesarios.
- Proteger los CSV con permisos NTFS; un inventario revela equipos y usuarios.
- Documentar la fecha de corte y la fuente de cada campo.
- Validar duplicados y campos vacíos antes de entregar.
- Separar lectura de escritura: el inventario no debe modificar AD.
- Desbloquear cuentas solo tras verificar identidad y con ticket.
- No deshabilitar cuentas masivamente sin aprobación de Recursos Humanos y del responsable del servicio.
- Probar con una OU de laboratorio antes de ejecutar sobre todo el dominio.

## 13. Errores que debe evitar un profesional

1. Usar `Get-ADUser -Filter *` y filtrar en el cliente en dominios grandes.
2. Confundir `LastLogonDate` con una auditoría exacta.
3. Exportar sin `-NoTypeInformation`.
4. Abrir el CSV con doble clic y concluir que está dañado por el delimitador.
5. Eliminar cuentas inactivas sin revisar si son de servicio.
6. Desbloquear una cuenta sin verificar la identidad del solicitante.
7. Incluir el nombre completo del usuario en un reporte que no lo necesita.
8. Medir el éxito por cantidad de filas y no por cobertura real.
9. Ejecutar el inventario con una cuenta de administrador de dominio.
10. Dejar los CSV en el escritorio de un usuario sin control de acceso.

## 14. Ejemplo práctico guiado: reporte de cuentas de Active Directory

```powershell
Import-Module ActiveDirectory
$salida = 'C:\AndesTI\Reportes'
New-Item -ItemType Directory -Path $salida -Force | Out-Null
$sello = Get-Date -Format 'yyyyMMdd-HHmmss'

$bloqueadas = Search-ADAccount -LockedOut -UsersOnly |
    Select-Object Name, SamAccountName, LastLogonDate
$inactivas = Search-ADAccount -AccountInactive -TimeSpan ([timespan]::FromDays(90)) -UsersOnly |
    Select-Object Name, SamAccountName, LastLogonDate
$sinCorreo = Get-ADUser -Filter * -Properties Mail |
    Where-Object { [string]::IsNullOrWhiteSpace($_.Mail) } |
    Select-Object Name, SamAccountName, Enabled

$bloqueadas | Export-Csv "$salida\bloqueadas-$sello.csv" -NoTypeInformation -Encoding UTF8 -Delimiter ';'
$inactivas | Export-Csv "$salida\inactivas-$sello.csv" -NoTypeInformation -Encoding UTF8 -Delimiter ';'
$sinCorreo | Export-Csv "$salida\sin-correo-$sello.csv" -NoTypeInformation -Encoding UTF8 -Delimiter ';'

"Bloqueadas: $($bloqueadas.Count)"
"Inactivas: $($inactivas.Count)"
"Sin correo: $($sinCorreo.Count)"
```

El reporte es de solo lectura. Las acciones posteriores —desbloquear, deshabilitar o completar correo— se ejecutan por separado, con ticket y validación. Separar el diagnóstico de la acción reduce el riesgo de un cambio masivo no autorizado.

## 15. Preguntas de repaso

1. ¿Qué campos mínimos debe tener un inventario confiable?
2. ¿Por qué `LastLogonDate` no es una fuente de auditoría exacta?
3. ¿Cómo se limita una consulta de AD a una unidad organizativa?
4. ¿Qué diferencia hay entre `Export-Csv` y `ConvertTo-Csv`?
5. ¿Por qué Excel en español puede mostrar un CSV en una sola columna?
6. ¿Cómo se detectan seriales duplicados en un inventario?
7. ¿Qué precauciones se toman antes de deshabilitar una cuenta inactiva?
8. ¿Por qué no se debe usar Excel COM en una tarea desatendida?

## 16. Referencias

- [Active Directory PowerShell](https://learn.microsoft.com/es-es/powershell/module/activedirectory/) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-ADUser](https://learn.microsoft.com/es-es/powershell/module/activedirectory/get-aduser) — Microsoft Learn. Consultado: 2026-12-11.
- [Search-ADAccount](https://learn.microsoft.com/es-es/powershell/module/activedirectory/search-adaccount) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-ADComputer](https://learn.microsoft.com/es-es/powershell/module/activedirectory/get-adcomputer) — Microsoft Learn. Consultado: 2026-12-11.
- [Export-Csv](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.utility/export-csv) — Microsoft Learn. Consultado: 2026-12-11.
- [Import-Csv](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.utility/import-csv) — Microsoft Learn. Consultado: 2026-12-11.
- [ConvertTo-Html](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.utility/convertto-html) — Microsoft Learn. Consultado: 2026-12-11.
- [RSAT](https://learn.microsoft.com/es-es/windows-server/remote/remote-server-administration-tools) — Microsoft Learn. Consultado: 2026-12-11.
