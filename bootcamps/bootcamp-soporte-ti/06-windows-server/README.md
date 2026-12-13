# Módulo 06 — Windows Server: instalación, roles y administración

Este módulo introduce Windows Server desde la perspectiva del soporte técnico y la administración de infraestructura. Cubre la instalación del sistema operativo, la configuración inicial, la administración local y remota, los roles de servidor, el almacenamiento, los recursos compartidos SMB, las cuotas, la auditoría y el mantenimiento. El objetivo no es memorizar asistentes, sino entender cómo se construye y se opera un servidor de archivos corporativo en la empresa ficticia **Andes Soluciones S.A.C.**

## 1. Introducción

En una empresa pequeña o mediana, el soporte de TI termina administrando servidores aunque el puesto se llame "técnico de soporte". Un servidor de archivos mal configurado provoca pérdida de datos, permisos excesivos, bloqueos de usuarios y horas de trabajo perdidas. Un servidor sin actualizaciones ni respaldo se convierte en el incidente más caro de la organización.

Windows Server no es "un Windows grande". Tiene roles, licenciamiento por núcleos, administración remota, ediciones sin interfaz gráfica, servicios de almacenamiento y controles de seguridad que no existen en Windows de escritorio. Este módulo explica esas diferencias y las aplica a un servidor de archivos real: **SRV-FS01**, con dirección `192.168.10.11`, que dará servicio a los departamentos de Andes Soluciones.

El módulo se apoya en PowerShell como herramienta principal. La interfaz gráfica es útil para aprender y para tareas puntuales, pero la administración repetible, documentable y verificable se hace con comandos. Cada procedimiento incluye la forma de comprobar el resultado, porque un comando que termina sin error no siempre hizo lo que se esperaba.

## 2. Objetivos de aprendizaje

Al terminar el módulo, el estudiante podrá:

1. Distinguir Windows Server de Windows de escritorio y elegir la edición e instalación adecuadas para un escenario dado.
2. Instalar Windows Server 2022 o 2025 en una máquina virtual y dejarlo operativo con nombre, red, hora y actualizaciones correctas.
3. Administrar un servidor con Server Manager, SConfig, PowerShell, escritorio remoto y Windows Admin Center.
4. Instalar y verificar roles y características con `Install-WindowsFeature` y `Get-WindowsFeature`.
5. Inicializar discos, crear volúmenes y aplicar permisos NTFS y SMB con criterio de mínimo privilegio.
6. Crear recursos compartidos, asignar permisos, configurar cuotas FSRM y habilitar auditoría de acceso.
7. Administrar usuarios y grupos locales, y explicar qué cambia cuando el servidor se une a un dominio.
8. Diagnosticar fallos de acceso a recursos compartidos, servicios detenidos, discos llenos y problemas de administración remota.
9. Documentar la configuración del servidor y ejecutar un mantenimiento preventivo básico.

## 3. Conocimientos previos

- Uso de Windows 10 u 11: explorador, panel de control, símbolo del sistema y PowerShell.
- Fundamentos de redes: dirección IP, máscara, puerta de enlace, DNS y prueba con `ping`.
- Conceptos básicos de hardware: CPU, RAM, disco, interfaz UEFI y virtualización.
- Manejo de archivos y carpetas, y noción de permisos de lectura y escritura.
- Módulos recomendados: [`03-windows`](../03-windows/README.md) y [`04-redes`](../04-redes/README.md).
- PowerShell básico: rutas, cmdlets, parámetros y salida de objetos. Si se necesita refuerzo, revisar [`15-powershell-automatizacion`](../15-powershell-automatizacion/README.md).

## 4. Alcance y límites

**Incluye:** instalación y configuración inicial de Windows Server 2022/2025, Server Core y Desktop Experience, Server Manager, roles y características, discos y volúmenes, servicios, usuarios y grupos locales, SMB, NTFS, cuotas FSRM, auditoría, administración remota, Windows Admin Center, Windows Server Backup, actualizaciones y mantenimiento.

**No incluye:** diseño completo de Active Directory (módulo 07), virtualización avanzada con Hyper-V (módulo 12), alta disponibilidad con clústeres, System Center, configuración de correo, firewall perimetral ni recuperación ante desastres a gran escala (módulo 13).

**Límite importante:** el laboratorio se ejecuta en máquinas virtuales. No se debe practicar en un servidor de producción. Cambiar nombres, discos, permisos o servicios en producción requiere ventana de cambio, respaldo y autorización.

## 5. Índice de lecciones

1. [Instalación y configuración inicial](01-instalacion-configuracion-inicial.md)
2. [Roles, servicios, almacenamiento y SMB](02-roles-servicios-almacenamiento-smb.md)
3. [Administración remota, seguridad y mantenimiento](03-administracion-remota-seguridad-mantenimiento.md)
4. [Laboratorio del módulo](LABORATORIO.md)

## 6. Mapa de contenidos

| Tema | Archivo | Resultado esperado |
|---|---|---|
| Ediciones, instalación, Server Core, configuración inicial, unión al dominio | [01-instalacion-configuracion-inicial.md](01-instalacion-configuracion-inicial.md) | Servidor instalado, nombrado, direccionado y accesible |
| Roles, características, discos, servicios, NTFS, SMB, cuotas y auditoría | [02-roles-servicios-almacenamiento-smb.md](02-roles-servicios-almacenamiento-smb.md) | Servidor de archivos con permisos y cuotas verificadas |
| RDP, WinRM, PowerShell remoto, WAC, grupos locales, seguridad, backup y updates | [03-administracion-remota-seguridad-mantenimiento.md](03-administracion-remota-seguridad-mantenimiento.md) | Servidor administrable, respaldado y actualizado |
| Práctica integral sobre SRV-FS01 | [LABORATORIO.md](LABORATORIO.md) | Servidor de archivos documentado y probado |

## 7. Herramientas utilizadas y licenciamiento

| Herramienta | Uso | Licenciamiento |
|---|---|---|
| Windows Server 2022/2025 Evaluation | Laboratorio y estudio | Evaluación de 180 días, descarga oficial |
| Hyper-V, VirtualBox o VMware Workstation | Virtualizar el servidor | Hyper-V incluido en Windows Pro/Enterprise; VirtualBox y VMware según su licencia |
| PowerShell 5.1 | Administración del servidor | Incluido en Windows Server |
| Server Manager y MMC | Administración gráfica local y remota | Incluido |
| RSAT | Administración desde Windows 10/11 | Gratuito, descarga oficial de Microsoft |
| Windows Admin Center | Administración web del servidor | Gratuito para uso con Windows Server |
| FSRM | Cuotas, filtros de archivos e informes | Incluido como servicio de rol |
| Windows Server Backup | Respaldo básico del servidor | Incluido como característica |

Windows Server Standard y Datacenter se licencian por núcleos: mínimo 16 licencias por servidor y 8 por procesador físico. Standard permite dos entornos de sistema operativo virtuales; Datacenter, un número ilimitado. Además se requieren CAL (Client Access License, licencia de acceso de cliente) por usuario o dispositivo. La edición Essentials solo se ofrece a través de fabricantes OEM y está limitada a 25 usuarios y 50 dispositivos. Para el laboratorio se usa la edición de evaluación; no se debe usar una licencia de producción en un entorno de pruebas.

## 8. Resumen de conceptos fundamentales

- **Servidor:** equipo o máquina virtual que presta un servicio a otros equipos de la red.
- **Rol:** función principal del servidor, por ejemplo Servidor de archivos, DNS o Active Directory Domain Services.
- **Característica:** componente de apoyo que no define por sí solo el propósito del servidor, por ejemplo Windows Server Backup o Telnet Client.
- **Server Core:** opción de instalación sin escritorio gráfico, administrada por consola, PowerShell, SConfig o herramientas remotas.
- **Desktop Experience:** opción con interfaz gráfica completa. La elección entre Core y Desktop se hace al instalar y no se puede cambiar después sin reinstalar.
- **NTFS:** sistema de archivos con permisos detallados, herencia, auditoría y cuotas de volumen.
- **SMB (Server Message Block):** protocolo de compartición de archivos e impresoras en Windows, puerto 445.
- **Permiso compartido:** control de acceso a la puerta del recurso de red. **Permiso NTFS:** control de acceso al contenido en disco. Se aplica el más restrictivo.
- **FSRM (File Server Resource Manager):** herramienta para cuotas, filtros de archivos e informes de almacenamiento.
- **WinRM (Windows Remote Management):** servicio de administración remota sobre HTTP/HTTPS, puertos 5985/5986.
- **Windows Admin Center:** consola de administración basada en navegador que se instala en una puerta de enlace y administra servidores por WinRM.
- **Cuenta local:** identidad creada en el propio servidor. **Cuenta de dominio:** identidad centralizada en Active Directory, tema del módulo 07.

## 9. Arquitectura del escenario

```mermaid
flowchart TB
  subgraph LAN["LAN Andes Soluciones - 192.168.10.0/24"]
    USR["Estaciones de trabajo<br/>Usuarios de Finanzas, Ventas y TI"]
    ADM["Estación de soporte<br/>RSAT + Windows Admin Center"]
    DC["SRV-DC01<br/>AD DS + DNS<br/>192.168.10.10"]
    FS["SRV-FS01<br/>Servidor de archivos<br/>192.168.10.11"]
  end
  USR -->|"SMB 445"| FS
  ADM -->|"WinRM 5985/5986<br/>RDP 3389<br/>WAC 443"| FS
  FS -->|"DNS 53"| DC
  FS -->|"Autenticación"| DC
  FS -->|"Datos D:"| DISK[("Disco de datos<br/>NTFS + cuotas + auditoría")]
```

En el laboratorio de este módulo, SRV-FS01 se configura primero en grupo de trabajo. La incorporación a `andes.local` se practica en el módulo 07, cuando SRV-DC01 ya existe. Esta separación permite construir y probar el servidor de archivos sin depender de un dominio.

## 10. Procedimientos clave

| Procedimiento | Comando o herramienta | Lección |
|---|---|---|
| Ver roles disponibles e instalados | `Get-WindowsFeature` | [02](02-roles-servicios-almacenamiento-smb.md) |
| Instalar el rol de archivos y FSRM | `Install-WindowsFeature -Name File-Services, FS-Resource-Manager -IncludeManagementTools` | [02](02-roles-servicios-almacenamiento-smb.md) |
| Inicializar y formatear un disco | `Initialize-Disk`, `New-Partition`, `Format-Volume` | [02](02-roles-servicios-almacenamiento-smb.md) |
| Crear un recurso compartido | `New-SmbShare` | [02](02-roles-servicios-almacenamiento-smb.md) |
| Asignar permisos SMB | `Grant-SmbShareAccess` | [02](02-roles-servicios-almacenamiento-smb.md) |
| Aplicar permisos NTFS | `icacls` | [02](02-roles-servicios-almacenamiento-smb.md) |
| Crear una cuota | `New-FsrmQuota` | [02](02-roles-servicios-almacenamiento-smb.md) |
| Renombrar y direccionar el servidor | `Rename-Computer`, `New-NetIPAddress` | [01](01-instalacion-configuracion-inicial.md) |
| Habilitar PowerShell remoto | `Enable-PSRemoting` | [03](03-administracion-remota-seguridad-mantenimiento.md) |
| Unir el servidor a un dominio | `Add-Computer -DomainName andes.local` | [01](01-instalacion-configuracion-inicial.md) |
| Respaldar datos | `wbadmin start backup` | [03](03-administracion-remota-seguridad-mantenimiento.md) |
| Revisar actualizaciones instaladas | `Get-HotFix` | [03](03-administracion-remota-seguridad-mantenimiento.md) |

## 11. Escenarios empresariales que cubre

- Se debe preparar un servidor de archivos nuevo para reemplazar un equipo de escritorio que hace las veces de repositorio.
- El disco `D:` se llena y los usuarios no pueden guardar documentos.
- Un usuario perdió acceso a la carpeta de Finanzas después de un cambio de área.
- Un recurso compartido permite escribir a todo el mundo y hay que corregirlo sin interrumpir la operación.
- El servidor responde a `ping` pero no acepta escritorio remoto ni PowerShell.
- Un servicio de servidor de archivos está detenido después de un reinicio.
- Se necesita saber quién eliminó un archivo de una carpeta compartida.
- Se debe aplicar una cuota de 20 GB a una carpeta departamental.
- Se requiere administrar el servidor desde la estación de soporte sin iniciar sesión local.
- Se debe respaldar el volumen de datos antes de una actualización.

## 12. Diagnóstico y solución de problemas

| Síntoma | Comprobación inicial | Causa probable | Lección |
|---|---|---|---|
| No se puede acceder al recurso compartido | `Test-NetConnection SRV-FS01 -Port 445` | Servicio SMB detenido, firewall o permisos | [02](02-roles-servicios-almacenamiento-smb.md) |
| Acceso denegado a una carpeta | `Get-SmbShareAccess`, `icacls` | Permiso SMB o NTFS insuficiente | [02](02-roles-servicios-almacenamiento-smb.md) |
| El disco está lleno | `Get-Volume`, `Get-FsrmQuota` | Datos, sombras, registros o cuota | [02](02-roles-servicios-almacenamiento-smb.md) |
| RDP no conecta | `Test-NetConnection -Port 3389`, firewall | RDP deshabilitado o regla bloqueada | [03](03-administracion-remota-seguridad-mantenimiento.md) |
| WinRM falla | `Test-WSMan SRV-FS01` | Servicio, listener, firewall o credenciales | [03](03-administracion-remota-seguridad-mantenimiento.md) |
| El servidor no resuelve nombres | `Resolve-DnsName`, `ipconfig /all` | DNS mal configurado | [01](01-instalacion-configuracion-inicial.md) |
| El servidor tiene hora incorrecta | `w32tm /query /status` | Zona horaria o sincronización | [01](01-instalacion-configuracion-inicial.md) |
| La actualización falla | `Get-WindowsUpdateLog`, espacio libre | Componentes dañados o poco espacio | [03](03-administracion-remota-seguridad-mantenimiento.md) |

## 13. Errores frecuentes

1. Instalar Desktop Experience "por comodidad" en un servidor que solo necesita SMB y después no poder cambiar a Core sin reinstalar.
2. Asignar permisos SMB a `Todos` y creer que los permisos NTFS protegen la carpeta.
3. Dar permisos NTFS directamente a usuarios en lugar de a grupos.
4. Deshabilitar la herencia sin documentar los permisos resultantes.
5. Crear el volumen de datos en el disco del sistema y quedarse sin espacio para actualizaciones.
6. Configurar la dirección IP con `Set-NetIPAddress` sin eliminar la configuración DHCP previa.
7. Abrir RDP a toda la red sin VPN, sin MFA y sin restricción de origen.
8. Deshabilitar el firewall para "probar" y olvidar volver a habilitarlo.
9. No probar el respaldo con una restauración real.
10. Aplicar cuotas sin avisar a los usuarios ni definir qué ocurre al alcanzar el límite.

## 14. Seguridad y consideraciones profesionales

- Aplicar mínimo privilegio: los usuarios acceden solo a lo necesario y los administradores usan cuentas distintas de las de uso diario.
- No compartir credenciales ni incluir contraseñas en documentación, scripts o tickets.
- Restringir RDP y WinRM por firewall, VLAN de administración o VPN. RDP en el puerto 3389 expuesto a Internet es un riesgo crítico.
- Habilitar firma SMB y deshabilitar SMBv1 salvo dependencia heredada documentada.
- Mantener el servidor actualizado y con respaldo probado.
- Auditar accesos a carpetas sensibles y revisar los eventos periódicamente.
- Proteger el servidor con antivirus/EDR, BitLocker cuando aplique y contraseñas robustas para cuentas locales.
- Documentar todo cambio y su plan de reversión. Un cambio de permisos o de disco sin respaldo es un incidente esperando ocurrir.

## 15. Documentación que debe producir el estudiante

- Ficha del servidor: nombre, rol, IP, edición, versión, núcleos, RAM, discos y responsable.
- Registro de instalación con capturas de la selección de edición y opción de instalación.
- Diagrama de discos y volúmenes con letras, tamaños y sistema de archivos.
- Matriz de accesos: recurso, grupo, permiso SMB, permiso NTFS y justificación.
- Configuración de cuotas y auditoría con evidencia de prueba.
- Procedimiento de respaldo y restauración de un archivo de prueba.
- Bitácora de comandos ejecutados y resultados obtenidos.
- Lista de verificación de seguridad del servidor.

## 16. Glosario del módulo

| Término | Definición |
|---|---|
| AD DS | Active Directory Domain Services, servicio de directorio de Microsoft. |
| CAL | Client Access License, licencia de acceso de cliente. |
| Core | Opción de instalación de Windows Server sin interfaz gráfica. |
| Desktop Experience | Opción de instalación con escritorio y herramientas gráficas. |
| DHCP | Protocolo que asigna direcciones IP automáticamente. |
| DNS | Sistema de nombres de dominio; traduce nombres a direcciones IP. |
| FSRM | File Server Resource Manager; cuotas, filtros e informes. |
| GPT | Tabla de particiones GUID para discos modernos. |
| MBR | Tabla de particiones heredada, limitada a 2 TB por disco. |
| NTFS | Sistema de archivos de Windows con permisos y auditoría. |
| ReFS | Sistema de archivos resiliente orientado a datos y virtualización. |
| Rol | Función principal que presta un servidor. |
| SMB | Protocolo de compartición de archivos e impresoras. |
| SConfig | Herramienta de configuración por consola en Server Core. |
| Volumen | Unidad lógica con sistema de archivos y letra asignada. |
| WinRM | Servicio de administración remota de Windows. |

## 17. Referencias oficiales

- [Windows Server release information](https://learn.microsoft.com/es-es/windows-server/get-started/windows-server-release-info) — Documentación oficial. Consultado: 2026-12-11.
- [Editions of Windows Server](https://learn.microsoft.com/en-us/windows-server/get-started/editions-comparison) — Documentación oficial. Consultado: 2026-12-11.
- [Install Windows Server](https://learn.microsoft.com/es-es/windows-server/get-started/install-windows-server) — Documentación oficial. Consultado: 2026-12-11.
- [Server Core vs. Server with Desktop Experience](https://learn.microsoft.com/es-es/windows-server/get-started/install-options-server-core-desktop-experience) — Documentación oficial. Consultado: 2026-12-11.
- [SConfig](https://learn.microsoft.com/es-es/windows-server/administration/server-core/server-core-sconfig) — Documentación oficial. Consultado: 2026-12-11.
- [Install-WindowsFeature](https://learn.microsoft.com/es-es/powershell/module/servermanager/install-windowsfeature) — Documentación oficial. Consultado: 2026-12-11.
- [New-SmbShare](https://learn.microsoft.com/es-es/powershell/module/smbshare/new-smbshare) — Documentación oficial. Consultado: 2026-12-11.
- [New-FsrmQuota](https://learn.microsoft.com/es-es/powershell/module/fileserverresourcemanager/new-fsrmquota) — Documentación oficial. Consultado: 2026-12-11.
- [Windows Admin Center overview](https://learn.microsoft.com/en-us/windows-server/manage/windows-admin-center/overview) — Documentación oficial. Consultado: 2026-12-11.
- [Windows Server Backup](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/windows-server-backup-command-reference) — Documentación oficial. Consultado: 2026-12-11.

## 18. Enlaces a módulos relacionados

- [Módulo 03 — Windows de escritorio](../03-windows/README.md)
- [Módulo 04 — Redes](../04-redes/README.md)
- [Módulo 07 — Active Directory](../07-active-directory/README.md)
- [Módulo 11 — Ciberseguridad](../11-ciberseguridad/README.md)
- [Módulo 12 — Virtualización](../12-virtualizacion/README.md)
- [Módulo 13 — Servidores y respaldos](../13-servidores-respaldos/README.md)
- [Módulo 15 — PowerShell y automatización](../15-powershell-automatizacion/README.md)
