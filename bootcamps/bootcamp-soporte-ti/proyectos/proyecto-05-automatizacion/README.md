# Proyecto 05 — Automatización y administración remota

Kit de scripts para el área de soporte de **Andes Soluciones S.A.C.** que automatiza inventario, reportes de salud, administración de cuentas y tareas de mantenimiento en equipos Windows. El objetivo es reducir el trabajo manual repetitivo, dejar evidencia y operar con permisos mínimos.

---

## 1. Contexto

El equipo de soporte administra 80 estaciones y varios servidores en Lima y Arequipa. Cada semana alguien recorre equipos para revisar disco, servicios y versiones; cada alta de usuario se hace a mano; los reportes se copian a una hoja de cálculo que nadie actualiza. El resultado es tiempo perdido, errores de tipeo y poca visibilidad.

Este proyecto construye un kit reproducible con PowerShell 7, RSAT y WinRM. Los scripts se prueban primero en un piloto, registran cada acción y permiten simular cambios con `-WhatIf` antes de ejecutarlos.

```mermaid
flowchart LR
  CSV["equipos.txt / CSV de altas"] --> PS["Scripts PowerShell"]
  PS -->|"Lectura local"| LOCAL["Equipo del técnico"]
  PS -->|"WinRM 5985/5986"| REMOTE["Estaciones y servidores"]
  PS -->|"RSAT"| AD["Active Directory"]
  PS --> LOG[("logs/")]
  PS --> REP[("reportes/ CSV y HTML")]
  REP --> GLPI["Inventario / mesa de ayuda"]
```

---

## 2. Objetivos de aprendizaje

1. Diseñar scripts legibles, parametrizados y reutilizables.
2. Consultar hardware, sistema operativo, discos, red y servicios con CIM.
3. Inventariar una flota de equipos y exportar CSV/HTML.
4. Administrar usuarios de Active Directory desde un CSV.
5. Ejecutar mantenimiento remoto con WinRM y `Invoke-Command`.
6. Programar tareas con el Programador de tareas.
7. Registrar errores y evidencias sin exponer credenciales.
8. Documentar y validar un kit de automatización.

---

## 3. Conocimientos previos

- [Módulo 03 — Windows](../../03-windows/README.md): servicios, eventos, PowerShell básico.
- [Módulo 07 — Active Directory](../../07-active-directory/README.md): usuarios, grupos y OU.
- [Módulo 15 — PowerShell](../../15-powershell-automatizacion/README.md): pipeline, objetos, errores y remoting.
- [Módulo 17 — Inventario](../../17-inventario-activos/README.md): activos y CMDB.
- Acceso a un laboratorio con al menos dos equipos Windows y un DC.

---

## 4. Alcance

**Incluido:**

- Inventario local y remoto de hardware, SO, discos y red.
- Reporte de salud de servidores y estaciones.
- Alta de usuarios desde CSV y desbloqueo de cuentas.
- Mantenimiento remoto controlado (temporales, spooler, servicios).
- Tarea programada de inventario.
- Registro de logs, validación y documentación.

**Excluido:**

- Desarrollo de un agente empresarial o una plataforma web.
- Administración de Microsoft 365 por Graph (se ve en el módulo 08).
- Ejecución de comandos destructivos sin aprobación.
- Almacenamiento de contraseñas en texto plano.
- Automatización de cambios en producción sin ventana ni rollback.

---

## 5. Estructura del kit

```text
kit-soporte/
├── README.md
├── CHANGELOG.md
├── config/
│   ├── equipos.txt
│   └── altas-ejemplo.csv
├── scripts/
│   ├── Get-InventarioEquipo.ps1
│   ├── Get-InventarioFlota.ps1
│   ├── Get-SaludDiscos.ps1
│   ├── New-ADUsuarioDesdeCSV.ps1
│   ├── Unlock-ADCuentas.ps1
│   ├── Invoke-MantenimientoEquipos.ps1
│   └── Register-TareaInventario.ps1
├── logs/
└── reportes/
```

Los documentos de este proyecto explican cada script y su validación. El estudiante debe crear la carpeta `kit-soporte` en su laboratorio y copiar los scripts que construya.

---

## 6. Índice de documentos

1. [Inventario y reportes](01-inventario-reportes.md): consulta local, flota remota, salud de discos, CSV y HTML.
2. [Administración remota y tareas](02-administracion-remota-tareas.md): altas AD, desbloqueo, mantenimiento, tarea programada y WinRM.
3. [Documentación y validación](03-documentacion-validacion.md): estándares, pruebas, seguridad, entregables y cierre.

---

## 7. Herramientas y licenciamiento

| Herramienta | Uso | Licenciamiento |
|---|---|---|
| PowerShell 7 | Ejecución de scripts | MIT |
| Windows PowerShell 5.1 | Compatibilidad con módulos heredados | Incluido en Windows |
| RSAT Active Directory | Altas y consultas AD | Gratuito |
| WinRM | Administración remota | Incluido en Windows |
| VS Code | Edición y depuración | Gratuito |
| Pester | Pruebas de scripts | Open source (BSD) |
| Programador de tareas | Ejecución periódica | Incluido en Windows |
| Git | Versionado del kit | GPLv2 |

No se requiere comprar software. Los scripts se ejecutan en el laboratorio con cuentas de prueba.

---

## 8. Principios de diseño

| Principio | Aplicación |
|---|---|
| Leer antes de escribir | Inventario y diagnóstico no modifican el sistema |
| Simular antes de ejecutar | `-WhatIf` en scripts con cambios |
| Idempotencia | Volver a ejecutar no duplica usuarios ni tareas |
| Mínimo privilegio | Cuenta de soporte, no Domain Admin |
| Trazabilidad | Log con fecha, equipo, acción y resultado |
| Parámetros | Rutas, listas y credenciales no se escriben en el código |
| Errores controlados | `try/catch`, `-ErrorAction`, código de salida |
| Documentación | Comentarios de ayuda y README por script |

---

## 9. Requisitos del laboratorio

- Un DC `SRV-DC01` con dominio `andes.local`.
- Dos equipos Windows unidos al dominio: `CL01` y `CL02`.
- PowerShell 7 en el equipo del técnico.
- RSAT instalado en el equipo del técnico.
- Conectividad WinRM entre el técnico y los equipos.
- Una cuenta de soporte con permisos delegados (no administrador de dominio).
- Carpeta `C:\Soporte\` o `D:\Soporte\` para scripts, logs y reportes.

Verificar:

```powershell
$PSVersionTable.PSVersion
Get-Module -ListAvailable ActiveDirectory
Test-WSMan -ComputerName CL01
```

---

## 10. Seguridad

- No hardcodear contraseñas, tokens ni cadenas de conexión.
- Usar `Read-Host -AsSecureString` o un gestor de secretos.
- Ejecutar con una cuenta de servicio de mínimo privilegio.
- Firmar los scripts cuando la política lo exija.
- Restringir la ejecución remota a la red de administración.
- No habilitar `TrustedHosts = *` en producción.
- Revisar el script antes de ejecutarlo en un equipo de usuario.
- Documentar qué hace cada script y cómo revertirlo.
- No recolectar datos personales innecesarios.

---

## 11. Criterios de aceptación

| # | Criterio | Evidencia |
|---|---|---|
| 1 | El inventario local genera un CSV válido | Archivo con encabezados y una fila |
| 2 | El inventario remoto consulta al menos dos equipos | CSV consolidado |
| 3 | El reporte de discos detecta un umbral | Alerta con equipo y porcentaje |
| 4 | El alta desde CSV crea el usuario y lo agrega al grupo | `Get-ADUser`, `Get-ADGroupMember` |
| 5 | El desbloqueo funciona con `-WhatIf` y sin él | Log y estado de la cuenta |
| 6 | El mantenimiento remoto no elimina archivos recientes | Prueba en equipo piloto |
| 7 | La tarea programada se ejecuta y genera reporte | Historial de la tarea |
| 8 | Los logs permiten reconstruir lo ocurrido | Archivo con fecha y resultado |
| 9 | La documentación permite repetir el proceso | README y guía de validación |

---

## 12. Entregables

- Carpeta `kit-soporte` con scripts, configuración y README.
- CSV de inventario y reporte HTML.
- Logs de ejecución.
- Evidencia de alta de usuario y desbloqueo.
- Tarea programada registrada.
- Matriz de pruebas y revisión de seguridad.
- Presentación breve de 5 minutos explicando el kit.

---

## 13. Referencias

- [PowerShell Documentation](https://learn.microsoft.com/powershell/) — Microsoft Learn. Consultado: 2026-12-11.
- [PowerShell Remoting](https://learn.microsoft.com/en-us/powershell/scripting/security/remoting/running-remote-commands) — Microsoft Learn. Consultado: 2026-12-11.
- [CIM cmdlets](https://learn.microsoft.com/powershell/module/cimcmdlets/) — Microsoft Learn. Consultado: 2026-12-11.
- [Active Directory PowerShell](https://learn.microsoft.com/powershell/module/activedirectory/) — Microsoft Learn. Consultado: 2026-12-11.
- [Scheduled Tasks](https://learn.microsoft.com/windows/win32/taskschd/task-scheduler-start-page) — Microsoft Learn. Consultado: 2026-12-11.
- [Pester](https://pester.dev/docs/quick-start) — Documentación oficial. Consultado: 2026-12-11.

---

## 14. Módulos relacionados

- [03 — Windows](../../03-windows/)
- [07 — Active Directory](../../07-active-directory/)
- [15 — PowerShell y automatización](../../15-powershell-automatizacion/)
- [17 — Inventario de activos](../../17-inventario-activos/)
- [18 — Monitoreo de infraestructura](../../18-monitoreo-infraestructura/)
