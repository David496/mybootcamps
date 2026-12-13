# 03 — Documentación y validación del kit

Un script sin documentación es una dependencia oculta. Este documento define cómo se documenta, prueba y entrega el kit de automatización para que otra persona pueda ejecutarlo, mantenerlo y auditarlo sin depender de quien lo escribió.

---

## 1. Objetivo

- Estandarizar la documentación de cada script.
- Definir pruebas funcionales, de seguridad y de integración.
- Registrar evidencia verificable.
- Establecer criterios de aceptación y limitaciones.
- Facilitar la transferencia de conocimiento.

---

## 2. Estándar de documentación

Cada script debe incluir:

1. **Ayuda comentada** (`<# .SYNOPSIS ... #>`) con propósito, parámetros y ejemplos.
2. **Cabecera de versión:** autor, fecha, versión y cambios.
3. **Parámetros validados** con `[Parameter(Mandatory)]`, `[ValidateRange]` o `[ValidatePattern]`.
4. **Manejo de errores** con `try/catch` y logs.
5. **Soporte de `-WhatIf`** si modifica el sistema.
6. **Salida estructurada** (objetos, no texto suelto) para poder exportar.
7. **README del script** con ejemplos y limitaciones.
8. **Registro en `CHANGELOG.md`**.

### Ejemplo de cabecera

```powershell
<#
.SYNOPSIS
    Genera un reporte de discos con umbral configurable.
.DESCRIPTION
    Consulta Win32_LogicalDisk en uno o varios equipos y marca los discos que
    están por debajo del porcentaje libre indicado. No modifica el sistema.
.PARAMETER ComputerName
    Equipos a consultar. Por defecto, el equipo local.
.PARAMETER Umbral
    Porcentaje mínimo de espacio libre. Rango: 1-99.
.EXAMPLE
    .\Get-SaludDiscos.ps1 -ComputerName CL01,CL02 -Umbral 20
.NOTES
    Autor: [nombre]
    Versión: 1.0.0
    Fecha: 2026-12-11
#>
```

---

## 3. README del kit

El archivo `kit-soporte/README.md` debe contener:

```markdown
# Kit de soporte — Andes Soluciones S.A.C.

## Requisitos
- PowerShell 7.x
- RSAT Active Directory
- WinRM habilitado en los equipos destino
- Cuenta de soporte delegada

## Instalación
1. Copiar la carpeta en C:\Soporte\kit-soporte.
2. Ajustar config\equipos.txt.
3. Ejecutar `.\scripts\Get-InventarioEquipo.ps1` como prueba.

## Scripts
| Script | Propósito | Cambia el sistema |
|---|---|---|
| Get-InventarioEquipo.ps1 | Inventario local | No |
| Get-InventarioFlota.ps1 | Inventario remoto | No |
| Get-SaludDiscos.ps1 | Reporte de discos | No |
| New-ADUsuarioDesdeCSV.ps1 | Alta de usuarios | Sí |
| Unlock-ADCuentas.ps1 | Desbloqueo | Sí |
| Invoke-MantenimientoEquipos.ps1 | Limpieza remota | Sí |
| Register-TareaInventario.ps1 | Tarea programada | Sí |

## Seguridad
- No incluir contraseñas en el repositorio.
- Usar -WhatIf antes de cambios masivos.
- Revisar los logs después de cada ejecución.

## Limitaciones
- No reemplaza una herramienta de CMDB enterprise.
- No administra Microsoft 365.
- Requiere conectividad WinRM.
```

---

## 4. Versionado y cambios

Usar versionado semántico:

- **MAJOR:** cambio incompatible (por ejemplo, renombrar un parámetro obligatorio).
- **MINOR:** nueva funcionalidad compatible.
- **PATCH:** corrección de errores o mejora de documentación.

`CHANGELOG.md`:

```markdown
# Changelog

## [1.1.0] - 2026-12-11
### Agregado
- Script Get-SaludDiscos.ps1 con umbral configurable.
### Corregido
- Manejo de equipos inaccesibles en el inventario de flota.

## [1.0.0] - 2026-12-05
### Agregado
- Inventario local y remoto.
- Alta de usuarios desde CSV.
```

---

## 5. Plan de pruebas

| Tipo | Qué se prueba | Herramienta |
|---|---|---|
| Estática | Sintaxis, estilo, parámetros | PSScriptAnalyzer |
| Unitaria | Funciones aisladas | Pester |
| Integración | WinRM, AD, archivos | Laboratorio |
| Seguridad | Credenciales, permisos, logs | Revisión manual |
| Rendimiento | Tiempo con 20–50 equipos | Medición |
| Usabilidad | Otro técnico puede ejecutarlo | Prueba con un compañero |
| Regresión | Cambios no rompen lo anterior | Repetición de casos |

### Matriz de pruebas

| # | Caso | Entrada | Resultado esperado | Evidencia |
|---|---|---|---|---|
| 1 | Inventario local | Ejecutar sin parámetros | CSV con una fila y campos completos | Archivo + captura |
| 2 | Inventario remoto | Lista con 2 equipos | CSV con 2 filas | Archivo |
| 3 | Equipo inexistente | Lista con `NOEXISTE` | Fila `ERROR`, sin abortar | CSV + log |
| 4 | Disco bajo | `-Umbral 99` | Todos en `CRITICO` | CSV |
| 5 | Alta válida | CSV de ejemplo | Usuario y grupo creados | `Get-ADUser` |
| 6 | Alta duplicada | Repetir CSV | Omitido, sin error fatal | Log |
| 7 | Área inválida | `Area=Legal` | Error controlado, no crea | Log |
| 8 | Desbloqueo | Cuenta bloqueada | Cuenta desbloqueada | `Search-ADAccount` |
| 9 | `-WhatIf` | Alta o limpieza | No cambia nada | Captura |
| 10 | Mantenimiento | Equipo piloto | Limpia solo archivos antiguos | Reporte |
| 11 | Tarea programada | Ejecutar tarea | `LastTaskResult = 0` | Programador |
| 12 | Log | Revisar carpeta | Eventos con fecha y nivel | Archivo |

---

## 6. Pruebas con Pester

Ejemplo mínimo para validar que el script existe y exporta ayuda:

```powershell
Describe "Get-InventarioEquipo" {
    It "El script existe" {
        Test-Path ".\scripts\Get-InventarioEquipo.ps1" | Should -BeTrue
    }

    It "Tiene ayuda comentada" {
        $ayuda = Get-Help ".\scripts\Get-InventarioEquipo.ps1"
        $ayuda.Synopsis | Should -Not -BeNullOrEmpty
    }

    It "Genera un CSV con encabezados" {
        & ".\scripts\Get-InventarioEquipo.ps1" -OutputPath ".\reportes\test.csv"
        (Import-Csv ".\reportes\test.csv").PSObject.Properties.Name | Should -Contain "Equipo"
    }
}
```

Ejecutar:

```powershell
Invoke-Pester .\tests -Output Detailed
```

Para pruebas que modifican AD, usar un dominio de laboratorio y limpiar los objetos creados al final.

---

## 7. Análisis estático

```powershell
Install-Module PSScriptAnalyzer -Scope CurrentUser -Force
Invoke-ScriptAnalyzer -Path .\scripts -Recurse -Severity Warning, Error
```

Revisar especialmente:

- Credenciales en texto plano.
- Uso de `Invoke-Expression`.
- Falta de `-ErrorAction`.
- Variables no utilizadas.
- Funciones sin ayuda.
- Rutas absolutas codificadas.

---

## 8. Revisión de seguridad

| Control | Pregunta | Evidencia |
|---|---|---|
| Credenciales | ¿Hay contraseñas en el código o CSV? | Búsqueda `password`, `secret`, `token` |
| Permisos | ¿Se ejecuta con la cuenta mínima? | Captura de grupos |
| Remoting | ¿WinRM está limitado a la VLAN de administración? | Regla de firewall |
| `-WhatIf` | ¿Los cambios se pueden simular? | Prueba |
| Logs | ¿Se registra quién hizo qué? | Archivo de log |
| Datos | ¿Se recolectan datos innecesarios? | Revisión del CSV |
| Rollback | ¿Se puede revertir? | Procedimiento |
| Firmas | ¿La política exige firma? | `Get-AuthenticodeSignature` |

**Búsqueda rápida de secretos:**

```powershell
Select-String -Path .\scripts\*.ps1, .\config\* -Pattern "password|passwd|secret|token|apikey" -CaseSensitive:$false
```

Si aparece una coincidencia, revisar si es una variable de ejemplo o una credencial real. Nunca subir credenciales al repositorio.

---

## 9. Validación de rendimiento

| Escenario | Medición | Umbral sugerido |
|---|---|---|
| Inventario local | `Measure-Command` | < 10 s |
| 10 equipos remotos | `Measure-Command` | < 3 min |
| 50 equipos remotos | `Measure-Command` | < 15 min |
| Alta de 20 usuarios | `Measure-Command` | < 2 min |
| Reporte HTML de 80 filas | Tiempo y tamaño | < 5 s, < 5 MB |

```powershell
Measure-Command {
    .\Get-InventarioFlota.ps1 -ComputerListPath "..\config\equipos.txt"
} | Select-Object TotalSeconds
```

Si el inventario tarda demasiado, usar `Invoke-Command` en paralelo con `-ThrottleLimit` o dividir la lista. No aumentar el paralelismo sin medir el impacto en la red.

---

## 10. Criterios de aceptación

| # | Criterio | Estado |
|---|---|---|
| 1 | Los scripts tienen ayuda comentada | ☐ |
| 2 | PSScriptAnalyzer no reporta errores críticos | ☐ |
| 3 | El inventario local y remoto genera CSV válidos | ☐ |
| 4 | El alta de usuarios funciona con `-WhatIf` y real | ☐ |
| 5 | El desbloqueo registra evidencia | ☐ |
| 6 | El mantenimiento remoto se probó en piloto | ☐ |
| 7 | La tarea programada ejecuta y deja log | ☐ |
| 8 | No hay credenciales en el repositorio | ☐ |
| 9 | El README permite repetir el proceso | ☐ |
| 10 | Otro técnico ejecutó el kit sin ayuda | ☐ |

---

## 11. Limitaciones y riesgos

- El kit usa WinRM; si la organización lo bloquea, se debe usar otro canal aprobado.
- El inventario no reemplaza una CMDB con relaciones y ciclo de vida.
- El alta desde CSV usa una contraseña temporal común; en producción se debe generar una por usuario o usar un gestor de identidades.
- La limpieza de temporales puede afectar aplicaciones abiertas; requiere ventana y piloto.
- La tarea programada depende de que la cuenta tenga acceso a la red y a la lista de equipos.
- No se incluye firma de scripts; si la política lo exige, se debe implementar antes de desplegar.
- Los scripts se probaron en un laboratorio, no en producción.

Declarar estas limitaciones es parte de la entrega profesional: evita prometer más de lo que el kit hace.

---

## 12. Presentación del proyecto

Preparar una demostración de 5 minutos:

1. **Problema:** inventario manual y altas repetitivas.
2. **Solución:** kit con cuatro scripts y una tarea programada.
3. **Demo:** inventario local, flota y alerta de disco.
4. **Control:** `-WhatIf`, logs y permisos.
5. **Resultado:** tiempo ahorrado, evidencia y próximos pasos.
6. **Limitaciones:** lo que no cubre y por qué.

No mostrar contraseñas, datos de usuarios reales ni rutas internas sensibles.

---

## 13. Entregables finales

- Carpeta `kit-soporte` completa.
- Scripts con ayuda y README.
- `CHANGELOG.md`.
- CSV y HTML de ejemplo.
- Logs de ejecución.
- Matriz de pruebas completada.
- Revisión de seguridad.
- Presentación de 5 minutos.
- Acta de entrega con limitaciones.

---

## 14. Referencias

- [PSScriptAnalyzer](https://learn.microsoft.com/powershell/utility-modules/psscriptanalyzer/overview) — Microsoft Learn. Consultado: 2026-12-11.
- [Pester](https://pester.dev/docs/quick-start) — Documentación oficial. Consultado: 2026-12-11.
- [about_Comment_Based_Help](https://learn.microsoft.com/powershell/module/microsoft.powershell.core/about/about_comment_based_help) — Microsoft Learn. Consultado: 2026-12-11.
- [about_ShouldProcess](https://learn.microsoft.com/en-us/powershell/scripting/learn/deep-dives/everything-about-shouldprocess) — Microsoft Learn. Consultado: 2026-12-11.
- [Semantic Versioning](https://semver.org/lang/es/) — Especificación. Consultado: 2026-12-11.
- [Módulo 15 — PowerShell](../../15-powershell-automatizacion/README.md)
- [Módulo 20 — Documentación técnica](../../20-documentacion-tecnica/README.md)
