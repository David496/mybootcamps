# Lección 01 — Fundamentos de PowerShell, pipeline y manejo de errores

## Introducción y objetivos

PowerShell es la interfaz de automatización nativa de Windows y el lenguaje con el que la mesa de ayuda de Andes Soluciones S.A.C. deja de repetir tareas manuales. Esta lección cubre el modelo de objetos, el pipeline, las variables, el control de flujo, las funciones y el manejo de errores necesarios para escribir scripts de soporte confiables.

Al terminar, el estudiante podrá:

1. Distinguir Windows PowerShell 5.1 de PowerShell 7.x y elegir el motor adecuado.
2. Usar consola, ISE y Visual Studio Code con criterio profesional.
3. Descubrir cmdlets, parámetros y propiedades con `Get-Command`, `Get-Help` y `Get-Member`.
4. Declarar variables, tipos, arreglos, tablas hash y objetos personalizados.
5. Escribir condiciones, bucles y funciones con parámetros validados.
6. Filtrar, ordenar, agrupar y medir objetos con el pipeline.
7. Capturar errores con `try/catch/finally` y dejar registro de lo ocurrido.
8. Ejecutar y verificar un script propio.

## 1. Qué es PowerShell y por qué importa

PowerShell es un shell y un lenguaje de scripting basado en .NET. A diferencia de `cmd`, no transporta texto: los cmdlets devuelven objetos con propiedades y métodos. Eso permite filtrar por una propiedad, ordenar por otra y exportar columnas sin analizar texto.

| Componente | Función |
|---|---|
| Cmdlet | Comando compilado con nombre `Verbo-Sustantivo`, como `Get-Service` |
| Proveedor | Expone datos como unidad: `C:\`, `HKLM:\`, `Env:\`, `Cert:\` |
| Módulo | Agrupa cmdlets y funciones: `ActiveDirectory`, `ScheduledTasks` |
| Pipeline | Conecta la salida de un comando con la entrada de otro |
| Motor de errores | Distingue errores terminantes y no terminantes |

Versiones:

| Característica | Windows PowerShell 5.1 | PowerShell 7.x |
|---|---|---|
| Ejecutable | `powershell.exe` | `pwsh.exe` |
| Base | .NET Framework | .NET moderno |
| Incluido en Windows | Sí | No, instalación aparte |
| ISE | Compatible | No compatible |
| Módulos heredados | Alta compatibilidad | Puede requerir `-UseWindowsPowerShell` |
| Recomendación | Compatibilidad | Desarrollo nuevo |

```powershell
$PSVersionTable
```

`PSEdition` vale `Desktop` en 5.1 y `Core` en 7.x. Un script probado en un motor puede fallar en el otro por diferencias de módulos o de sintaxis.

### Ciclo de una automatización responsable

1. Ejecutar la tarea a mano y documentar cada paso.
2. Definir entradas, salidas, condiciones y errores posibles.
3. Parametrizar rutas, equipos y umbrales.
4. Validar rutas, permisos, conectividad y versiones.
5. Registrar inicio, acciones y resultado.
6. Probar en laboratorio, incluidos los caminos de error.
7. Aprobar el cambio si afecta producción.
8. Programar o publicar con documentación y reversión.

Una tarea que no se puede explicar, verificar y revertir no está lista para automatizarse.

## 2. Consola, ISE y Visual Studio Code

La consola sirve para consultas rápidas y scripts ya probados. El ISE (`powershell_ise.exe`) solo ejecuta Windows PowerShell 5.1, no tiene las funciones modernas y Microsoft no lo recomienda para desarrollo nuevo. VS Code con la extensión `ms-vscode.PowerShell` es el editor recomendado: aporta IntelliSense, diagnóstico, terminal integrado y depuración con puntos de interrupción.

```powershell
winget install --id Microsoft.VisualStudioCode -e
code --install-extension ms-vscode.PowerShell
```

En VS Code se puede elegir el motor en la esquina inferior derecha. Un script destinado a servidores con 5.1 debe probarse con `powershell.exe`, no solo con `pwsh`.

### Política de ejecución

```powershell
Get-ExecutionPolicy -List
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

Los ámbitos son `MachinePolicy`, `UserPolicy`, `Process`, `CurrentUser` y `LocalMachine`. La directiva de grupo tiene prioridad. `RemoteSigned` permite scripts locales sin firma y exige firma a los descargados. En producción se prefiere `AllSigned` con scripts firmados y controles como AppLocker o WDAC. La política de ejecución no es una barrera de seguridad completa: solo evita ejecuciones accidentales.

## 3. Cmdlets, parámetros y ayuda

```powershell
Get-Command -Verb Get -Noun *Service*
Get-Command -Module ActiveDirectory
Get-Help Get-Service -Examples
Get-Help about_Pipelines
Get-Service -Name Spooler | Get-Member
```

`Get-Command` muestra nombre, módulo y tipo. `Get-Help -Examples` es la vía más rápida para recordar la sintaxis. `Get-Member` revela el tipo y las propiedades disponibles, por ejemplo `Status`, `Name` y `StartType` en un servicio.

Parámetros comunes:

| Parámetro | Efecto |
|---|---|
| `-Verbose` | Mensajes detallados de la operación |
| `-ErrorAction` | `Stop`, `Continue`, `SilentlyContinue` |
| `-ErrorVariable` | Guarda errores en una variable |
| `-OutVariable` | Guarda la salida en una variable |
| `-WhatIf` | Simula la acción si el cmdlet admite `ShouldProcess` |
| `-Confirm` | Pide confirmación antes de actuar |

No todos los cmdlets admiten `-WhatIf`. Se comprueba con `(Get-Command Remove-Item).Parameters.Keys -contains 'WhatIf'`. En scripts se usan parámetros con nombre (`-Name Spooler`), no posicionales.

## 4. Variables, tipos y operadores

```powershell
$equipo = 'PC-SOPORTE-01'
[int]$puerto = 5985
[datetime]$inicio = '2026-12-11 08:00'
[bool]$activo = $true
$equipos = @('PC-01', 'PC-02', 'PC-03')
$prioridades = @{ P1 = 15; P2 = 30; P3 = 240 }
$equipo | Format-List
```

Las comillas simples son literales; las dobles expanden variables y subexpresiones: `"Equipo: $equipo"`, `"Hoy es $((Get-Date).ToString('yyyy-MM-dd'))"`. Para rutas con espacios o corchetes se usa `-LiteralPath`.

Conversiones:

```powershell
[int]'42'
[datetime]'2026-12-11'
'123' -as [int]
'abc' -as [int]
```

`[tipo]` falla si el valor no es convertible; `-as` devuelve `$null`. Validar el resultado antes de usarlo.

### Operadores

| Operador | Uso |
|---|---|
| `-eq`, `-ne` | Igualdad y desigualdad |
| `-gt`, `-ge`, `-lt`, `-le` | Comparación numérica y de fechas |
| `-like` | Comodines: `'PC-*'` |
| `-match` | Expresión regular: `'^192\.168\.10\.'` |
| `-contains`, `-in` | Pertenencia a una colección |
| `-and`, `-or`, `-not` | Lógica booleana |
| `-split`, `-join`, `-replace` | Procesamiento de cadenas |
| `-f` | Formato: `'{0} — {1}' -f 'Servidor', 'SRV-DC01'` |

PowerShell usa `-eq`, no `==`. Las comparaciones de texto no distinguen mayúsculas por defecto; `-ceq` y `-cne` sí lo hacen. En PowerShell, `0`, `''`, `$null`, un arreglo vacío y `$false` se evalúan como falsos. Para comprobar existencia, comparar explícitamente: `if ($null -eq $valor)`.

## 5. Condicionales y bucles

```powershell
$libre = 12
if ($libre -lt 10) { 'Crítico' }
elseif ($libre -lt 20) { 'Advertencia' }
else { 'Suficiente' }

switch ('P2') {
    'P1' { 'Respuesta en 15 minutos' }
    'P2' { 'Respuesta en 30 minutos' }
    default { 'Prioridad no reconocida' }
}
```

```powershell
foreach ($equipo in $equipos) { "Revisando $equipo" }

for ($i = 1; $i -le 3; $i++) { "Intento $i" }

$intento = 1
while ($intento -le 3) { "While $intento"; $intento++ }

do { 'Al menos una vez' } while ($false)
```

`foreach` recorre una colección en memoria y permite `break` y `continue`. `ForEach-Object` procesa el pipeline elemento a elemento. `break` sale del bucle; `continue` salta a la siguiente iteración.

## 6. Funciones

```powershell
function Get-EspacioDisco {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string[]]$Equipo = $env:COMPUTERNAME,

        [ValidateRange(1, 100)]
        [int]$Umbral = 15
    )

    foreach ($nombre in $Equipo) {
        try {
            $discos = Get-CimInstance -ClassName Win32_LogicalDisk `
                -ComputerName $nombre -Filter "DriveType=3" -ErrorAction Stop
            foreach ($disco in $discos) {
                $pct = [math]::Round(($disco.FreeSpace / $disco.Size) * 100, 2)
                [pscustomobject]@{
                    Equipo   = $nombre
                    Unidad   = $disco.DeviceID
                    LibreGB  = [math]::Round($disco.FreeSpace / 1GB, 2)
                    LibrePct = $pct
                    Alerta   = $pct -lt $Umbral
                }
            }
        }
        catch {
            Write-Error "No se pudo consultar $nombre : $($_.Exception.Message)"
        }
    }
}

Get-EspacioDisco -Equipo 'PC-SOPORTE-01' -Umbral 20
```

`[CmdletBinding()]` habilita parámetros comunes. `[Parameter(Mandatory)]` obliga a informar el valor. `[ValidateRange]` rechaza datos fuera del rango. La función devuelve objetos, no texto. Todo lo que se escribe en la salida forma parte del resultado; para mensajes al operador se usa `Write-Verbose` o `Write-Information`. Las variables creadas dentro de una función son locales; evitar variables globales y pasar parámetros.

## 7. Pipeline y objetos

```powershell
Get-Process |
    Where-Object { $_.WorkingSet64 -gt 200MB } |
    Sort-Object WorkingSet64 -Descending |
    Select-Object -First 5 Name, Id,
        @{Name = 'RAM_MB'; Expression = { [math]::Round($_.WorkingSet64 / 1MB, 1) } }
```

`$_` es el objeto actual. `Where-Object` filtra, `Select-Object` proyecta, `Sort-Object` ordena y `ForEach-Object` transforma. Otras herramientas útiles:

```powershell
Get-Service | Group-Object Status | Select-Object Name, Count
Get-ChildItem C:\AndesTI -File -Recurse | Measure-Object Length -Sum -Average
Get-ChildItem C:\AndesTI -File |
    Select-Object Name, @{Name = 'MB'; Expression = { [math]::Round($_.Length / 1MB, 2) } }
```

`Format-Table` y `Format-List` convierten objetos en texto. Si se usan antes de `Export-Csv`, el archivo contiene texto formateado. Regla: formatear solo al final, para pantalla.

## 8. Manejo de errores

Un error terminante detiene la instrucción; uno no terminante se registra en `$Error` y el script continúa. `Get-Item C:\NoExiste` genera un error no terminante. Para capturarlo:

```powershell
try {
    Get-Item C:\NoExiste -ErrorAction Stop
}
catch {
    "Mensaje: $($_.Exception.Message)"
    "Categoría: $($_.CategoryInfo.Category)"
    "ID: $($_.FullyQualifiedErrorId)"
}
finally {
    'Se ejecuta siempre'
}
```

`-ErrorAction Stop` convierte el error no terminante en terminante. `$ErrorActionPreference = 'Stop'` establece el comportamiento por defecto, pero no afecta a comandos nativos ni a errores de .NET. Para programas nativos:

```powershell
& ping.exe -n 1 192.168.10.10 | Out-Null
if ($LASTEXITCODE -ne 0) {
    "Sin respuesta. Código: $LASTEXITCODE"
}
```

`throw` genera un error terminante con mensaje propio. `-ErrorVariable errores` guarda los errores sin detener el flujo. `finally` cierra sesiones, libera recursos y escribe el fin del log.

## 9. Procedimiento paso a paso: script con validación y log

**Objetivo**: contar archivos y calcular el tamaño de una carpeta, registrando el resultado.

**Requisitos**: PowerShell 5.1 o 7.x, permisos de lectura y una carpeta de trabajo.

```powershell
New-Item -ItemType Directory -Path C:\AndesTI\Scripts -Force
code C:\AndesTI\Scripts\Diagnostico-Carpeta.ps1
```

Contenido del script:

```powershell
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Ruta,
    [string]$Log = (Join-Path $PSScriptRoot 'diagnostico-carpeta.log')
)

$ErrorActionPreference = 'Stop'

function Write-Log {
    param([string]$Mensaje, [ValidateSet('INFO','WARN','ERROR')][string]$Nivel = 'INFO')
    $linea = '{0} [{1}] {2}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Nivel, $Mensaje
    Add-Content -Path $Log -Value $linea -Encoding UTF8
}

try {
    if (-not (Test-Path -LiteralPath $Ruta -PathType Container)) {
        throw "La ruta no existe o no es una carpeta: $Ruta"
    }
    Write-Log "Inicio en $env:COMPUTERNAME por $env:USERNAME"
    $archivos = Get-ChildItem -LiteralPath $Ruta -File -Recurse -ErrorAction Stop
    $resumen = $archivos | Measure-Object -Property Length -Sum
    [pscustomobject]@{
        Equipo   = $env:COMPUTERNAME
        Ruta     = $Ruta
        Archivos = $resumen.Count
        TotalMB  = [math]::Round($resumen.Sum / 1MB, 2)
        Fecha    = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    }
}
catch {
    Write-Log "ERROR: $($_.Exception.Message)" 'ERROR'
    throw
}
finally {
    Write-Log 'Fin del script'
}
```

Ejecución y verificación:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\Diagnostico-Carpeta.ps1 -Ruta 'C:\AndesTI' -Verbose
Get-Content C:\AndesTI\Scripts\diagnostico-carpeta.log -Tail 5
.\Diagnostico-Carpeta.ps1 -Ruta 'C:\NoExiste'
```

La última ejecución debe registrar `ERROR` y terminar con error. Si continúa como si nada, el manejo de errores no está funcionando. `Set-ExecutionPolicy -Scope Process` afecta solo a la sesión actual y se revierte al cerrarla.

## 10. Comandos y salida

| Comando | Salida | Uso |
|---|---|---|
| `$PSVersionTable` | Versión, edición y sistema | Confirmar motor |
| `Get-Command` | Comandos con módulo y tipo | Descubrir cmdlets |
| `Get-Member` | Tipo, propiedades y métodos | Saber qué filtrar |
| `Get-Service` | Objetos con estado e inicio | Revisar servicios |
| `Get-Process` | Procesos con CPU y memoria | Diagnosticar consumo |
| `Measure-Object` | Conteo, suma y promedio | Resumir datos |
| `Export-Csv` | CSV con encabezados | Entregar inventarios |

## 11. Diagnóstico de problemas

| Síntoma | Causa probable | Solución |
|---|---|---|
| El script no se ejecuta | Política de ejecución | Revisar `Get-ExecutionPolicy -List` y firmar o ajustar el ámbito |
| `Get-ADUser` no existe | RSAT ausente | Instalar RSAT o usar estación de administración |
| El filtro no devuelve nada | Formato aplicado antes del filtro | Quitar `Format-*` y volver a probar |
| `Cannot bind argument` | Tipo o parámetro incorrecto | Revisar `Get-Help` y el tipo declarado |
| Funciona a mano pero no en tarea | Contexto o ruta distinta | Usar rutas absolutas y probar con la misma cuenta |
| `Access denied` | Permisos insuficientes | Solicitar el permiso mínimo necesario |
| CSV con una sola columna | Delimitador incorrecto | Usar `-Delimiter ';'` y `-Encoding UTF8` |

## 12. Buenas prácticas y seguridad

- Probar en laboratorio y con datos de prueba antes de producción.
- Validar rutas, equipos, usuarios y fechas; no confiar en la entrada.
- Usar `-LiteralPath` cuando el nombre pueda contener comodines.
- No usar `Invoke-Expression` con contenido externo.
- No descargar y ejecutar scripts sin verificar origen, hash o firma.
- Firmar scripts y ejecutar con una cuenta de servicio de mínimo privilegio.
- Registrar inicio, parámetros, acciones y resultado sin contraseñas ni tokens.
- Probar el camino feliz y al menos dos caminos de error.
- Mantener control de versiones y documentar la reversión.

## 13. Errores que debe evitar un profesional

1. Usar `Write-Host` para devolver datos que luego se exportan.
2. Filtrar después de `Format-Table`, cuando el objeto ya es texto.
3. Ocultar errores con `-ErrorAction SilentlyContinue` de forma permanente.
4. Suponer que `$ErrorActionPreference = 'Stop'` cubre comandos nativos.
5. Usar `Remove-Item -Recurse -Force` con una ruta sin validar.
6. Guardar credenciales en el script o en un archivo de texto.
7. Programar tareas con la cuenta personal de un técnico.
8. Entregar un CSV sin revisar codificación, delimitador y columnas.

## 14. Ejemplo práctico guiado

El siguiente fragmento revisa servicios críticos y devuelve un objeto por servicio, incluidos los que no existen:

```powershell
$servicios = @('Spooler', 'W32Time', 'Winmgmt', 'LanmanServer')
foreach ($nombre in $servicios) {
    try {
        $s = Get-Service -Name $nombre -ErrorAction Stop
        [pscustomobject]@{
            Servicio = $s.Name
            Estado   = $s.Status
            Inicio   = $s.StartType
            Resultado = if ($s.Status -eq 'Running') { 'OK' } else { 'Revisar' }
        }
    }
    catch {
        [pscustomobject]@{
            Servicio = $nombre
            Estado   = 'NoEncontrado'
            Inicio   = 'Desconocido'
            Resultado = 'Error'
        }
    }
}
```

Salida esperada: una fila por servicio con `Estado`, `Inicio` y `Resultado`. El script solo diagnostica; no inicia ni detiene servicios. Una acción de cambio requiere autorización, validación y reversión.

## 15. Preguntas de repaso

1. ¿Qué diferencia hay entre un error terminante y uno no terminante?
2. ¿Por qué `-ErrorAction Stop` es necesario dentro de un `try` para algunos cmdlets?
3. ¿Qué hace `finally` y cuándo se ejecuta?
4. ¿Por qué `Format-Table` no debe usarse antes de `Export-Csv`?
5. ¿Cuál es la diferencia entre `foreach` y `ForEach-Object`?
6. ¿Qué riesgo tiene `Invoke-Expression`?
7. ¿Cómo se declara un parámetro obligatorio y validado?
8. ¿Por qué la política de ejecución no es una barrera de seguridad completa?

## 16. Referencias

- [PowerShell 101](https://learn.microsoft.com/es-es/powershell/scripting/learn/ps101/00-introduction) — Microsoft Learn. Consultado: 2026-12-11.
- [about_Pipelines](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.core/about/about_pipelines) — Microsoft Learn. Consultado: 2026-12-11.
- [about_Try_Catch_Finally](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.core/about/about_try_catch_finally) — Microsoft Learn. Consultado: 2026-12-11.
- [about_Execution_Policies](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.core/about/about_execution_policies) — Microsoft Learn. Consultado: 2026-12-11.
- [about_Functions_Advanced](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.core/about/about_functions_advanced) — Microsoft Learn. Consultado: 2026-12-11.
- [Using Visual Studio Code for PowerShell](https://learn.microsoft.com/es-es/powershell/scripting/dev-cross-plat/vscode/using-vscode) — Microsoft Learn. Consultado: 2026-12-11.
