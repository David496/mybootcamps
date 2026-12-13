# Módulo 15 — PowerShell y automatización para soporte TI

Este módulo enseña a automatizar tareas repetitivas de soporte con PowerShell, a consultar el estado del sistema, a generar inventarios y reportes, a programar ejecuciones y a operar equipos remotos con criterios de seguridad. Se complementa con una introducción práctica a Bash y Python para entornos Linux y tareas de integración.

## 1. Introducción

En Andes Soluciones S.A.C. la mesa de ayuda atiende a 80 usuarios distribuidos en dos sedes. Cada semana se repiten las mismas actividades: revisar espacio en disco, confirmar servicios detenidos, inventariar equipos, identificar cuentas bloqueadas, preparar reportes para la jefatura y limpiar archivos temporales. Hacerlo a mano consume tiempo, produce resultados inconsistentes y depende de que la persona recuerde cada paso.

La automatización no consiste en escribir scripts largos por escribir. Consiste en convertir un procedimiento conocido, probado y documentado en una ejecución repetible, con validaciones, registro de resultados y posibilidad de reversión. Un script de soporte debe poder ejecutarse dos veces con el mismo resultado, dejar evidencia de lo que hizo y fallar de forma controlada cuando algo no está disponible.

PowerShell es la herramienta principal en Windows porque trabaja con objetos y no solo con texto, está instalada de forma nativa y expone el sistema operativo, Active Directory, servicios, procesos, archivos y praticamente cualquier componente administrable. Bash y Python cubren el lado Linux y las integraciones que PowerShell no resuelve con comodidad.

## 2. Objetivos de aprendizaje

Al finalizar el módulo, el estudiante será capaz de:

1. Explicar el modelo de objetos y pipeline de PowerShell y usarlo para filtrar, ordenar y transformar resultados.
2. Escribir scripts con variables tipadas, condiciones, bucles, funciones y manejo de errores estructurado.
3. Consultar información de hardware, sistema operativo, discos, red, procesos, servicios, archivos y usuarios locales.
4. Obtener información de cuentas y equipos de Active Directory con el módulo `ActiveDirectory` y RSAT.
5. Construir un inventario de equipos y exportarlo a CSV con codificación y delimitador adecuados para Excel.
6. Programar scripts con el Programador de tareas y `Register-ScheduledTask`, con cuenta de servicio y registro de ejecución.
7. Ejecutar comandos remotos con `Invoke-Command`, sesiones persistentes y `New-PSSession` en un dominio.
8. Leer y adaptar scripts básicos de Bash y Python aplicados a soporte, sin asumir que son equivalentes a PowerShell.
9. Aplicar mínimo privilegio, validación previa, registro y control de cambios en toda automatización.
10. Documentar scripts, resultados y limitaciones para que otra persona pueda operarlos.

## 3. Conocimientos previos

- Uso de Windows 10/11 y Windows Server 2019/2022/2025 a nivel de usuario y administrador básico.
- Manejo de `cmd`, rutas, variables de entorno y permisos NTFS.
- Fundamentos de redes: dirección IP, máscara, puerta de enlace, DNS y puertos.
- Estructura de Active Directory: dominio, unidad organizativa, usuario, grupo y equipo.
- Lectura de archivos CSV y uso básico de Excel o LibreOffice Calc.
- Nociones de Linux: terminal, usuarios, permisos y servicios systemd.
- Haber completado los módulos 03, 06, 07 y 09 o tener experiencia equivalente.

## 4. Alcance y límites

El módulo cubre Windows PowerShell 5.1 y PowerShell 7.x en Windows, con ejemplos probados en Windows 11 24H2 y Windows Server 2022. Cuando una instrucción dependa de la versión se indicará de forma explícita.

Incluye:

- Automatización local y remota dentro de un dominio Active Directory.
- Consultas de solo lectura, inventario, reportes y tareas programadas.
- Introducción a Bash y Python con scripts pequeños y explicados.
- Seguridad, registro y buenas prácticas de operación.

No incluye:

- Desired State Configuration, Azure Automation, Microsoft Graph ni Power Automate.
- Desarrollo avanzado de módulos, clases o interfaces gráficas.
- Administración de Kubernetes, contenedores en producción o infraestructura como código.
- Técnicas ofensivas, evasión de controles ni extracción no autorizada de credenciales.
- Automatización de cambios masivos en Active Directory sin ventana de cambio y aprobación.

## 5. Índice de lecciones

| Lección | Contenido | Archivo |
|---|---|---|
| 01 | Fundamentos, consola, cmdlets, variables, operadores, control de flujo, funciones, errores, pipeline y objetos | [01-fundamentos-powershell-pipeline-errores.md](01-fundamentos-powershell-pipeline-errores.md) |
| 02 | Consultas al sistema, procesos, servicios, discos, red, archivos, usuarios locales y diagnóstico | [02-administracion-sistema-procesos-servicios.md](02-administracion-sistema-procesos-servicios.md) |
| 03 | Inventarios, cuentas de Active Directory, exportación CSV, informes y tareas repetitivas | [03-inventarios-ad-csv-informes.md](03-inventarios-ad-csv-informes.md) |
| 04 | Programación de tareas, PowerShell Remoting, introducción a Bash y Python, automatización responsable | [04-remoting-bash-python-seguridad.md](04-remoting-bash-python-seguridad.md) |
| Lab | Laboratorio integrador con inventario, reporte, tarea programada y remoting | [LABORATORIO.md](LABORATORIO.md) |

## 6. Mapa de contenidos

| Tema | Qué se aprende | Dónde se aplica |
|---|---|---|
| Cmdlets y parámetros | Sintaxis `Verbo-Sustantivo`, parámetros comunes, ayuda y descubrimiento | Cualquier tarea administrativa |
| Pipeline y objetos | Pasar objetos entre comandos, filtrar y proyectar propiedades | Consultas y reportes |
| Variables y tipos | Asignación, tipos, conversión, alcance y constantes | Todos los scripts |
| Operadores y control de flujo | Comparación, lógicos, `if`, `switch`, `foreach`, `while` | Validaciones y procesos |
| Funciones | Parámetros, retorno, alcance, reutilización y pruebas | Scripts mantenibles |
| Errores | Errores terminantes y no terminantes, `try/catch/finally`, `-ErrorAction` | Robustez operativa |
| Sistema y hardware | CIM, discos, memoria, red, BIOS, sistema operativo | Inventario y diagnóstico |
| Procesos y servicios | `Get-Process`, `Get-Service`, inicio, detención y dependencias | Mesa de ayuda y servidores |
| Archivos y usuarios | `Get-ChildItem`, permisos, `Get-LocalUser`, grupos locales | Soporte de puesto de trabajo |
| Active Directory | `Get-ADUser`, `Get-ADComputer`, cuentas bloqueadas e inactivas | Administración de identidades |
| CSV e informes | `Export-Csv`, delimitadores, codificación, tablas y HTML | Reportes a jefatura |
| Programación | Programador de tareas, `Register-ScheduledTask`, cuenta de servicio | Operación desatendida |
| Remoting | WinRM, `Invoke-Command`, sesiones, puertos y requisitos | Administración de servidores |
| Bash y Python | Scripts de apoyo, CSV, logs y ejecución de comandos | Linux e integraciones |

## 7. Herramientas y licenciamiento

| Herramienta | Versión recomendada | Licenciamiento | Uso en el módulo |
|---|---|---|---|
| Windows PowerShell | 5.1 incluida en Windows | Componente de Windows | Compatibilidad con Windows Server y módulos heredados |
| PowerShell | 7.4 LTS o superior | MIT | Scripts modernos, `pwsh`, mejor compatibilidad multiplataforma |
| Visual Studio Code | Versión estable actual | Gratuito, licencia de Microsoft para el binario | Editor principal con extensión de PowerShell |
| Extensión PowerShell para VS Code | Última estable | MIT | IntelliSense, depuración, terminal integrado |
| Windows PowerShell ISE | 5.1 | Componente de Windows | Solo consulta y compatibilidad; no se recomienda para desarrollo nuevo |
| PSScriptAnalyzer | Última estable | MIT | Análisis estático de scripts |
| Pester | 5.x | Apache 2.0 | Pruebas automatizadas de scripts |
| RSAT Active Directory | Según versión de Windows | Gratuito | Módulo `ActiveDirectory` en estaciones de administración |
| Programador de tareas | Incluido en Windows | Componente de Windows | Ejecución desatendida |
| Python | 3.12 o superior | PSF-2.0 | Scripts de integración y procesamiento de datos |
| Bash | 5.x en Linux | GPLv3 | Administración básica de servidores Linux |
| ShellCheck | Última estable | GPLv3 | Análisis estático de scripts Bash |

Las licencias de Windows, Windows Server y las herramientas de Microsoft se rigen por los contratos de la organización. PowerShell 7, VS Code, PSScriptAnalyzer, Pester y Python se pueden instalar sin costo, pero su uso en producción debe pasar por el proceso de cambio y la revisión de seguridad de Andes Soluciones S.A.C.

## 8. Resumen de los conceptos fundamentales

- **Cmdlet**: comando compilado con nombre `Verbo-Sustantivo` que recibe parámetros y devuelve objetos.
- **Pipeline**: encadenamiento de comandos donde la salida de uno es la entrada del siguiente.
- **Objeto**: estructura con propiedades y métodos; `Get-Member` muestra su forma.
- **Proveedor**: abstracción que expone datos como si fueran una unidad, por ejemplo `C:\`, `HKLM:\` o `Cert:\`.
- **Variable**: referencia con nombre a un valor; puede tener tipo y alcance.
- **Función**: bloque reutilizable con parámetros y salida controlada.
- **Error terminante**: detiene la instrucción actual y puede capturarse con `catch`.
- **Error no terminante**: se registra en `$Error` y el script continúa, salvo que se convierta con `-ErrorAction Stop`.
- **Idempotencia**: ejecutar dos veces no debe duplicar ni romper el resultado.
- **Validación previa**: comprobar rutas, permisos, conectividad y versiones antes de actuar.
- **Registro**: dejar evidencia de inicio, acciones, resultado y errores.
- **Mínimo privilegio**: la cuenta que ejecuta el script solo debe tener los permisos necesarios.
- **Automatización responsable**: cambio aprobado, pruebas, reversión, monitoreo y documentación.

## 9. Arquitectura y mapa conceptual

```mermaid
flowchart LR
    A[Operador de soporte] --> B[Consola pwsh o VS Code]
    B --> C[Script .ps1]
    C --> D[Validaciones y parámetros]
    D --> E[Consulta local CIM, registro, archivos]
    D --> F[Active Directory y RSAT]
    D --> G[WinRM Remoting]
    E --> H[Objetos en pipeline]
    F --> H
    G --> H
    H --> I[CSV, HTML, log]
    I --> J[Programador de tareas]
    I --> K[Reporte a jefatura]
    C --> L[Registro y manejo de errores]
    L --> I
```

El script es la unidad de automatización. Recibe parámetros, valida el entorno, consulta fuentes de datos, transforma objetos y entrega un resultado verificable. El Programador de tareas o una sesión remota son los mecanismos de ejecución; el CSV, el HTML y el log son la evidencia.

## 10. Procedimientos clave

| Procedimiento | Resultado esperado | Lección |
|---|---|---|
| Descubrir comandos y ayuda | `Get-Command`, `Get-Help`, `Get-Member` dominados | 01 |
| Escribir una función con validación | Función reutilizable con parámetros obligatorios | 01 |
| Manejar errores de red o permisos | Script que registra y continúa o aborta según el caso | 01 |
| Diagnosticar lentitud | Procesos por CPU y memoria, inicio del sistema, disco | 02 |
| Revisar servicios críticos | Lista de servicios detenidos y acciones controladas | 02 |
| Inventariar un equipo | CSV con hardware, sistema, disco y red | 03 |
| Reportar cuentas de AD | Usuarios bloqueados, inactivos o sin correo | 03 |
| Programar un script | Tarea diaria con resultado `0` y log | 04 |
| Ejecutar en un servidor remoto | `Invoke-Command` o sesión `New-PSSession` | 04 |
| Revisar un script Bash o Python | Script entendido, probado y con salida verificable | 04 |

## 11. Escenarios empresariales que cubre

1. **Inventario mensual de 80 equipos**: se ejecuta un script en cada equipo o de forma remota, se consolida un CSV y se entrega a la jefatura.
2. **Servicio crítico detenido**: el script detecta el servicio, registra el estado, intenta iniciarlo solo si está autorizado y deja evidencia.
3. **Disco casi lleno**: se identifican las unidades con menos de 15 % libre y se listan los archivos temporales más pesados sin borrarlos automáticamente.
4. **Cuenta bloqueada**: se consulta el estado en Active Directory, se valida la identidad del usuario y se desbloquea con autorización.
5. **Preparación de un equipo nuevo**: se ejecuta un script que recopila datos del equipo, valida dominio y deja un reporte inicial.
6. **Reporte diario de salud**: una tarea programada recoge eventos, espacio y servicios, y escribe un CSV en una carpeta compartida.
7. **Atención de una sede remota**: se usa PowerShell Remoting para consultar un servidor sin desplazarse físicamente.
8. **Servidor Linux sin espacio**: se usa un script Bash para listar discos y logs antiguos; Python consolida el resultado.

## 12. Diagnóstico y solución de problemas

| Síntoma | Causa probable | Acción recomendada |
|---|---|---|
| `No se puede cargar el archivo ... porque la ejecución de scripts está deshabilitada` | Política de ejecución restrictiva | Consultar `Get-ExecutionPolicy -List` y aplicar `RemoteSigned` en el ámbito de usuario o equipo según política |
| `The term 'Get-ADUser' is not recognized` | RSAT no instalado o sesión sin módulo | Instalar RSAT, importar `ActiveDirectory` o ejecutar en un equipo de administración |
| `Access is denied` al consultar otro equipo | Permisos insuficientes o firewall | Validar cuenta, grupo, WinRM y reglas de firewall |
| `WinRM cannot complete the operation` | Servicio detenido, puerto bloqueado o DNS incorrecto | `Test-WSMan`, `winrm quickconfig`, revisar 5985/5986 y resolución de nombres |
| CSV con columnas desalineadas en Excel | Delimitador o codificación incorrectos | Usar `-Delimiter ';'` y `-Encoding UTF8`; importar desde Excel si es necesario |
| Tarea programada con resultado `0x1` | Ruta, permisos o contexto de usuario incorrectos | Revisar `Get-ScheduledTaskInfo`, historial y log del script |
| Script funciona a mano pero no en la tarea | Perfil, unidad de red o variable de entorno no disponible | Usar rutas absolutas, no depender del perfil y probar con la misma cuenta |
| `Get-LocalUser` no existe | Edición de Windows o módulo no disponible | Usar Windows PowerShell 5.1 o administrar usuarios por otro método autorizado |

## 13. Errores frecuentes

- Encadenar comandos de texto con `|` esperando que funcionen como en Bash; PowerShell pasa objetos, no líneas.
- Usar `Write-Host` para construir resultados que luego se necesitan procesar.
- No validar que una ruta exista antes de `Remove-Item`.
- Ejecutar `Remove-Item -Recurse -Force` sobre una variable vacía.
- Asumir que `$ErrorActionPreference = 'Stop'` afecta a todos los comandos, incluidos los que no generan errores terminantes.
- Mezclar Windows PowerShell 5.1 y PowerShell 7 sin revisar compatibilidad de módulos.
- Exportar CSV sin `-NoTypeInformation`, dejando la línea `#TYPE` en el archivo.
- Programar tareas con la cuenta personal de un técnico y sin documentar la contraseña.
- Abrir puertos de WinRM a toda la red sin restricción.
- Guardar contraseñas en texto plano dentro del script.

## 14. Seguridad y consideraciones profesionales

Toda automatización debe cumplir estos mínimos:

- **Autorización**: la tarea debe estar aprobada por el responsable del servicio y, si modifica producción, por el proceso de cambio.
- **Mínimo privilegio**: ejecutar con una cuenta de servicio dedicada, no con una cuenta de administrador de dominio.
- **Validación**: comprobar parámetros, rutas, existencia de objetos y estado previo antes de modificar.
- **Simulación**: usar `-WhatIf` cuando el cmdlet lo admita y ejecutar primero en un equipo de prueba.
- **Registro**: dejar fecha, usuario, equipo, acción, resultado y error en un archivo o en el visor de eventos.
- **Reversión**: documentar cómo deshacer el cambio y probarlo.
- **Credenciales**: usar `Get-Credential`, el Administrador de credenciales de Windows, cuentas de servicio administradas o un almacén autorizado. Nunca escribir contraseñas en el código.
- **Firma**: firmar los scripts con `Set-AuthenticodeSignature` y aplicar `AllSigned` en entornos controlados.
- **Datos personales**: no incluir nombres completos, correos ni identificadores en reportes sin necesidad y sin protección.
- **Revisión**: analizar con PSScriptAnalyzer y probar con Pester antes de publicar.

La política de ejecución de PowerShell no es un mecanismo de seguridad completo. Microsoft indica que solo limita la ejecución accidental de scripts; un atacante puede evadirla. El control real se apoya en AppLocker, WDAC, permisos, firma de código y monitoreo.

## 15. Documentación que debe producir el estudiante

- Encabezado de cada script con propósito, autor, fecha, versión, parámetros, requisitos y ejemplos de uso.
- `README.md` del script con instalación, ejecución, salida y limitaciones.
- Bitácora de pruebas con casos exitosos y fallidos.
- Esquema del CSV de inventario con nombre, tipo y descripción de cada columna.
- Runbook de la tarea programada: nombre, cuenta, horario, ruta, contacto y procedimiento de reversión.
- Evidencia de ejecución: captura, log o archivo de salida.
- Checklist de seguridad y autorización.
- Registro de cambios del script con versión y motivo.

## 16. Glosario del módulo

| Término | Definición |
|---|---|
| Cmdlet | Comando de PowerShell con nombre `Verbo-Sustantivo` que devuelve objetos |
| Pipeline | Encadenamiento de comandos donde la salida de uno alimenta al siguiente |
| Objeto | Estructura con propiedades y métodos; es la unidad de datos de PowerShell |
| Propiedad | Dato de un objeto, por ejemplo `Name` o `Status` |
| Método | Acción asociada a un objeto, por ejemplo `ToString()` |
| Parámetro | Valor con nombre que modifica el comportamiento de un cmdlet |
| Proveedor | Adaptador que expone un almacén de datos como unidad |
| Variable | Nombre que referencia un valor en memoria |
| Alcance | Ámbito donde una variable o función es visible |
| Error terminante | Error que detiene la ejecución actual y puede ser capturado |
| Error no terminante | Error que se registra pero no detiene el script por sí solo |
| Idempotencia | Propiedad de una operación que produce el mismo resultado al repetirse |
| CIM | Common Information Model, modelo estándar para consultar el sistema |
| WinRM | Windows Remote Management, servicio de administración remota |
| PSSession | Sesión persistente de PowerShell contra un equipo remoto |
| CSV | Archivo de valores separados por caracteres, habitual para inventarios |
| Log | Registro cronológico de eventos y resultados |
| Mínimo privilegio | Principio de otorgar solo los permisos necesarios |
| Runbook | Procedimiento operativo documentado para ejecutar y recuperar una tarea |
| Idempotencia | Repetir la ejecución no debe duplicar ni degradar el resultado |

## 17. Referencias oficiales

- [PowerShell documentation](https://learn.microsoft.com/es-es/powershell/) — Documentación oficial de Microsoft. Consultado: 2026-12-11.
- [PowerShell 101](https://learn.microsoft.com/es-es/powershell/scripting/learn/ps101/00-introduction) — Fundamentos guiados de Microsoft. Consultado: 2026-12-11.
- [about_Pipelines](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.core/about/about_pipelines) — Documentación oficial del pipeline. Consultado: 2026-12-11.
- [about_Try_Catch_Finally](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.core/about/about_try_catch_finally) — Manejo de errores. Consultado: 2026-12-11.
- [about_Execution_Policies](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.core/about/about_execution_policies) — Políticas de ejecución. Consultado: 2026-12-11.
- [Register-ScheduledTask](https://learn.microsoft.com/es-es/powershell/module/scheduledtasks/register-scheduledtask) — Programación de tareas. Consultado: 2026-12-11.
- [Enable-PSRemoting](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.core/enable-psremoting) — Configuración de remoting. Consultado: 2026-12-11.
- [Get-ADUser](https://learn.microsoft.com/es-es/powershell/module/activedirectory/get-aduser) — Consulta de usuarios de Active Directory. Consultado: 2026-12-11.
- [Get-LocalUser](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.localaccounts/get-localuser) — Usuarios locales. Consultado: 2026-12-11.
- [Python documentation](https://docs.python.org/es/3/) — Documentación oficial de Python. Consultado: 2026-12-11.
- [GNU Bash manual](https://www.gnu.org/software/bash/manual/bash.html) — Documentación oficial de Bash. Consultado: 2026-12-11.
- [ShellCheck](https://www.shellcheck.net/) — Análisis estático de scripts Bash. Consultado: 2026-12-11.

## 18. Enlaces a módulos relacionados

- [Módulo 03 — Windows](../03-windows/) — Administración del sistema operativo y herramientas nativas.
- [Módulo 06 — Windows Server](../06-windows-server/) — Roles, servicios y administración de servidores.
- [Módulo 07 — Active Directory](../07-active-directory/) — Usuarios, grupos, equipos y directivas.
- [Módulo 09 — Linux](../09-linux/) — Terminal, permisos, systemd y automatización con Bash.
- [Módulo 11 — Ciberseguridad](../11-ciberseguridad/) — Controles, mínimo privilegio y respuesta a incidentes.
- [Módulo 13 — Servidores y respaldos](../13-servidores-respaldos/) — Operación de servidores y verificación de respaldos.
- [Módulo 16 — ITIL y mesa de ayuda](../16-itil-mesa-ayuda/) — Procesos, SLA y documentación de tickets.
- [Módulo 17 — Inventario de activos](../17-inventario-activos/) — Ciclo de vida y control de activos.
