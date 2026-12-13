# Módulo 03 — Windows cliente: instalación, administración y soporte

## 1. Descripción del módulo

Este módulo cubre la operación diaria de Windows 10 y Windows 11 en una estación de trabajo empresarial: desde la instalación limpia y la elección del esquema de particiones hasta la administración de usuarios, permisos, recursos compartidos, impresoras, arranque, recuperación y políticas de seguridad. El enfoque es práctico: cada procedimiento se explica con comandos verificables y con criterios de aceptación claros.

Windows es el sistema operativo de escritorio predominante en las empresas de la región y el punto de contacto entre el usuario y los servicios de red. Un técnico de soporte pasa gran parte de su jornada resolviendo problemas que ocurren en este nivel: un perfil que no inicia, una impresora que desaparece, una carpeta compartida que niega el acceso, una actualización que impide arrancar o un equipo que se vuelve lento sin causa aparente.

## 2. Introducción: por qué importa en el trabajo real

En Andes Soluciones S.A.C., una empresa de 80 usuarios con sede principal en Lima y una sede secundaria, el área de soporte administra un parque mixto de Windows 10 y Windows 11. La mayoría de los tickets de nivel 1 y 2 se originan en decisiones tomadas durante la instalación y la configuración inicial: particiones mal dimensionadas, controladores genéricos, cuentas locales sin política de contraseñas, permisos NTFS heredados de forma incorrecta o equipos sin Windows Update al día.

Dominar este módulo permite reducir el tiempo medio de resolución, estandarizar la configuración de los equipos y documentar procedimientos reproducibles. También es la base para módulos posteriores de Windows Server, Active Directory, Microsoft 365, ciberseguridad y automatización con PowerShell.

## 3. Objetivos de aprendizaje medibles

Al finalizar el módulo, el estudiante será capaz de:

1. Identificar la edición y versión de Windows adecuada para un escenario empresarial y verificar los requisitos de hardware.
2. Instalar Windows 11 de forma limpia desde un medio USB, con esquema UEFI/GPT y particiones correctamente dimensionadas.
3. Comparar GPT y MBR, NTFS y FAT32, y justificar la elección según el uso del volumen.
4. Instalar, actualizar y revertir controladores desde el Administrador de dispositivos y Windows Update.
5. Crear usuarios locales, grupos y aplicar el principio de mínimo privilegio.
6. Configurar permisos NTFS y de recurso compartido, y verificar el acceso efectivo con `icacls`.
7. Compartir carpetas por SMB, mapear unidades con `net use` y administrar credenciales.
8. Instalar impresoras locales y de red, y diagnosticar el spooler de impresión.
9. Habilitar y validar Escritorio remoto con las reglas de firewall correspondientes.
10. Diagnosticar problemas de arranque con WinRE, `bcdedit`, `reagentc`, SFC y DISM.
11. Analizar eventos, servicios, políticas locales y registros para localizar causas raíz.
12. Aplicar buenas prácticas de seguridad en Defender, Firewall de Windows y políticas de contraseña.

## 4. Conocimientos previos necesarios

- Uso fluido del explorador de archivos, panel de control y configuración de Windows.
- Fundamentos de hardware: CPU, RAM, disco, firmware UEFI/BIOS y puertos USB.
- Modelo TCP/IP básico: dirección IP, máscara, puerta de enlace y DNS.
- Operaciones básicas en PowerShell: ejecutar comandos, interpretar errores y usar `Get-Help`.
- Conceptos de archivo, carpeta, ruta absoluta y permisos de sistema de archivos.
- Lectura de diagramas de flujo y tablas comparativas.

## 5. Alcance y límites del módulo

**Incluye:** Windows 10 22H2 y Windows 11 23H2/24H2/25H2 en ediciones Home, Pro, Enterprise y Education; instalación limpia; configuración local; administración de discos y dispositivos; compartición SMB; impresión; Escritorio remoto; arranque y recuperación; visor de eventos; servicios; registro; políticas locales; introducción a GPO; Defender y Firewall.

**No incluye:** despliegue masivo con Microsoft Deployment Toolkit o Configuration Manager, Windows Server, Active Directory avanzado, Intune, virtualización de aplicaciones, desarrollo de controladores ni recuperación forense. Estos temas se abordan en módulos posteriores.

## 6. Índice de lecciones

1. [Instalación, particiones y controladores](01-instalacion-particiones-drivers.md)
2. [Usuarios, permisos y administración de discos](02-usuarios-permisos-discos.md)
3. [Redes, recursos compartidos, impresoras y Escritorio remoto](03-redes-recursos-impresoras-remoto.md)
4. [Arranque, recuperación y diagnóstico](04-arranque-recuperacion-diagnostico.md)
5. [Herramientas, eventos, políticas y seguridad](05-herramientas-eventos-politicas-seguridad.md)
6. [Laboratorio integrador del módulo](LABORATORIO.md)

## 7. Mapa de contenidos

| Tema | Archivo | Resultado esperado |
|---|---|---|
| Arquitectura, ediciones, requisitos, instalación USB, GPT/MBR, NTFS/FAT32, drivers, Windows Update | `01-instalacion-particiones-drivers.md` | Equipo instalado, actualizado y con controladores validados |
| Usuarios locales, cuentas Microsoft, grupos, NTFS, Administrador de discos, Device Manager | `02-usuarios-permisos-discos.md` | Cuentas y volúmenes configurados con mínimo privilegio |
| `ipconfig`, SMB, permisos de recurso, impresoras, RDP, Credential Manager | `03-redes-recursos-impresoras-remoto.md` | Recursos de red y remotos operativos |
| Proceso de arranque, modo seguro, WinRE, restauración, SFC, DISM, chkdsk, BSOD, energía y lentitud | `04-arranque-recuperacion-diagnostico.md` | Equipo recuperado y causa documentada |
| Visor de eventos, servicios, registro, políticas locales, GPO, Defender, Firewall | `05-herramientas-eventos-politicas-seguridad.md` | Diagnóstico y endurecimiento del equipo |
| Caso integrador | `LABORATORIO.md` | Estación de trabajo lista para un nuevo empleado |

## 8. Herramientas utilizadas y licenciamiento

| Herramienta | Uso | Licenciamiento |
|---|---|---|
| Windows 10/11 Pro o Enterprise | Sistema operativo de la estación | Licencia OEM, retail o por volumen |
| Windows ADK y usuarios de evaluación | Creación de medios y pruebas | Gratuito para pruebas |
| Media Creation Tool | Descarga de ISO y USB de arranque | Gratuito |
| PowerShell 5.1 y 7.x | Administración y automatización | Incluido / código abierto |
| Administrador de dispositivos, discos, tareas, servicios | Administración gráfica | Incluido en Windows |
| Visor de eventos y Monitor de confiabilidad | Diagnóstico | Incluido en Windows |
| Sysinternals Suite | Process Explorer, Procmon, Autoruns | Gratuito para uso interno |
| WinDbg Preview | Análisis de volcados de memoria | Gratuito |
| Rufus o Ventoy | Creación de USB de arranque | Código abierto |

## 9. Resumen de conceptos fundamentales

- **Arquitectura:** Windows separa el modo kernel (núcleo, controladores, HAL) del modo usuario (aplicaciones, servicios, subsistema Win32).
- **Firmware y arranque:** UEFI con GPT es el estándar moderno; Legacy BIOS con MBR queda para equipos antiguos.
- **Sistema de archivos:** NTFS aporta journaling, ACL, cifrado y cuotas; FAT32 es compatible pero limita archivos a 4 GB.
- **Identidad local:** la cuenta local se valida contra la base SAM del equipo; la cuenta Microsoft se valida en línea y sincroniza configuración.
- **Autorización:** los permisos NTFS se acumulan, la denegación explícita prevalece y la herencia se puede bloquear.
- **Recursos de red:** SMB comparte carpetas; el permiso efectivo combina el permiso de recurso con el permiso NTFS.
- **Arranque:** BCD almacena las entradas de inicio; WinRE permite reparar, restaurar o reinstalar.
- **Diagnóstico:** los eventos, servicios y registros explican la mayoría de fallas; cambiar sin medir genera nuevas fallas.
- **Seguridad:** mínimo privilegio, Defender activo, firewall por perfil y auditoría habilitada son la línea base.

## 10. Mapa conceptual del módulo

```mermaid
flowchart TD
  A[Hardware y firmware UEFI] --> B[Instalación de Windows]
  B --> C[Particiones GPT y NTFS]
  B --> D[Drivers y Windows Update]
  C --> E[Usuarios y grupos]
  E --> F[Permisos NTFS]
  F --> G[Recursos compartidos SMB]
  G --> H[Impresoras y RDP]
  D --> I[Arranque y recuperación]
  I --> J[WinRE, SFC, DISM, chkdsk]
  E --> K[Políticas locales y GPO]
  K --> L[Defender y Firewall]
  J --> M[Diagnóstico y documentación]
  L --> M
```

## 11. Procedimientos clave

| Procedimiento | Resumen | Lección |
|---|---|---|
| Instalación limpia | Crear USB, arrancar en UEFI, particionar y completar OOBE | [01](01-instalacion-particiones-drivers.md) |
| Verificación de salud del sistema | `sfc /scannow` y `DISM /Online /Cleanup-Image /RestoreHealth` | [04](04-arranque-recuperacion-diagnostico.md) |
| Auditoría de permisos | `icacls` y acceso efectivo | [02](02-usuarios-permisos-discos.md) |
| Compartir carpeta | Permisos SMB + NTFS + prueba con `net use` | [03](03-redes-recursos-impresoras-remoto.md) |
| Reparar arranque | WinRE, `bcdedit`, `bootrec`, `bcdboot` | [04](04-arranque-recuperacion-diagnostico.md) |
| Aplicar políticas | `gpupdate /force` y `gpresult /r` | [05](05-herramientas-eventos-politicas-seguridad.md) |
| Diagnóstico de red | `ipconfig /all`, `ping`, `nslookup`, `Test-NetConnection` | [03](03-redes-recursos-impresoras-remoto.md) |

## 12. Escenarios empresariales que cubre

1. Preparación de una laptop para una nueva analista de contabilidad en Andes Soluciones.
2. Usuario que no puede acceder a la carpeta compartida de Contabilidad.
3. Impresora de red que aparece sin conexión en el área de ventas.
4. Equipo que no arranca después de una actualización acumulativa.
5. Usuario que olvidó su contraseña local y no tiene cuenta Microsoft.
6. Estación que presenta lentitud al iniciar sesión.
7. Solicitud de acceso remoto para soporte fuera del horario laboral.
8. Detección de intentos de inicio de sesión fallidos en un equipo compartido.
9. Configuración de una política local de bloqueo de pantalla.
10. Equipo con un controlador de video que provoca pantallazos azules.

## 13. Diagnóstico y solución de problemas

El módulo enseña un orden de diagnóstico: confirmar el síntoma, delimitar el alcance, revisar eventos y estado del sistema, formular una hipótesis, aplicar la comprobación menos invasiva, verificar el resultado y documentar. Las lecciones incluyen comandos de lectura antes que comandos de cambio. Ningún procedimiento destructivo debe ejecutarse sin respaldo y autorización.

## 14. Errores frecuentes

- Instalar Windows en modo Legacy cuando el equipo soporta UEFI y el disco está en GPT.
- Crear una sola partición y dejar Windows sin espacio para actualizaciones o WinRE.
- Usar FAT32 para un disco interno o para archivos mayores de 4 GB.
- Entregar cuentas de administrador local a todos los usuarios.
- Denegar permisos a “Todos” y romper la herencia sin documentar.
- Compartir una carpeta con permiso “Todos: control total” y confiar solo en NTFS.
- Actualizar controladores descargados de sitios no oficiales.
- Desactivar Defender o el firewall para “probar” y dejarlo así.
- Ejecutar `chkdsk /f` en un disco con síntomas de fallo físico sin respaldar.
- Reiniciar un servidor de impresión en horario productivo sin aviso.

## 15. Seguridad y consideraciones profesionales

Todo acceso debe respetar el mínimo privilegio y la autorización del usuario o de su jefatura. Las contraseñas nunca se documentan en texto plano. Los cambios en políticas, firewall o registro se prueban primero en un equipo de laboratorio y se registran con fecha, responsable y reversión. La información de los discos de usuarios es confidencial: antes de reimagenar, se debe validar si existen datos locales que requieran respaldo.

## 16. Documentación que debe producir el estudiante

- Ficha de instalación con edición, versión, idioma, tipo de licencia y esquema de particiones.
- Inventario de hardware y controladores con versiones.
- Matriz de usuarios, grupos y permisos.
- Diagrama de compartición de carpetas y permisos efectivos.
- Registro de pruebas de impresión y acceso remoto.
- Informe de diagnóstico con eventos relevantes y acciones aplicadas.
- Checklist de seguridad del equipo antes de entregarlo al usuario.

## 17. Glosario del módulo

| Término | Definición |
|---|---|
| ACL | Access Control List: lista de entradas que define quién puede hacer qué sobre un objeto. |
| BCD | Boot Configuration Data: base de datos de configuración de arranque de Windows. |
| BSOD | Blue Screen of Death: pantalla de error fatal del kernel. |
| DISM | Deployment Image Servicing and Management: herramienta de mantenimiento de imágenes. |
| GPT | GUID Partition Table: esquema de particiones moderno con copias redundantes. |
| HAL | Hardware Abstraction Layer: capa que aísla el kernel del hardware. |
| MBR | Master Boot Record: esquema de particiones clásico limitado a 2 TB. |
| NTFS | New Technology File System: sistema de archivos con journaling y ACL. |
| OOBE | Out-of-Box Experience: asistente de configuración inicial de Windows. |
| RDP | Remote Desktop Protocol: protocolo de escritorio remoto de Microsoft. |
| SAM | Security Account Manager: base de datos local de cuentas y hashes. |
| SFC | System File Checker: verificador de archivos protegidos del sistema. |
| SMB | Server Message Block: protocolo de compartición de archivos e impresoras. |
| TPM | Trusted Platform Module: chip que almacena claves y mide la integridad del arranque. |
| UAC | User Account Control: mecanismo que limita privilegios y solicita elevación. |
| UEFI | Unified Extensible Firmware Interface: firmware moderno de arranque. |
| WIM | Windows Imaging Format: formato de imagen de Windows. |
| WinRE | Windows Recovery Environment: entorno de recuperación de Windows. |

## 18. Referencias oficiales

- [Windows 11: requisitos del sistema](https://learn.microsoft.com/es-es/windows/whats-new/windows-11-requirements) — Microsoft Learn. Consultado: 2026-12-11.
- [Windows 10: fin del soporte](https://learn.microsoft.com/es-es/lifecycle/products/windows-10-home-and-pro) — Ciclo de vida de Microsoft. Consultado: 2026-12-11.
- [Windows Setup: referencia técnica](https://learn.microsoft.com/es-es/windows-hardware/manufacture/desktop/windows-setup-technical-reference) — Microsoft Learn. Consultado: 2026-12-11.
- [Particiones UEFI/GPT](https://learn.microsoft.com/es-es/windows-hardware/manufacture/desktop/configure-uefigpt-based-hard-drive-partitions) — Microsoft Learn. Consultado: 2026-12-11.
- [Introducción a NTFS](https://learn.microsoft.com/es-es/windows-server/storage/file-server/ntfs-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [Administración de controladores](https://learn.microsoft.com/es-es/windows-hardware/drivers/) — Microsoft Learn. Consultado: 2026-12-11.
- [Windows Update](https://learn.microsoft.com/es-es/windows/deployment/update/) — Microsoft Learn. Consultado: 2026-12-11.
- [Windows Recovery Environment](https://learn.microsoft.com/es-es/windows-hardware/manufacture/desktop/windows-recovery-environment--windows-re--technical-reference) — Microsoft Learn. Consultado: 2026-12-11.
- [Seguridad de Windows](https://learn.microsoft.com/es-es/windows/security/) — Microsoft Learn. Consultado: 2026-12-11.

## 19. Enlaces a módulos relacionados

- [Módulo 02 — Hardware y mantenimiento](../02-hardware-mantenimiento/README.md)
- [Módulo 04 — Redes](../04-redes/README.md)
- [Módulo 05 — Troubleshooting](../05-troubleshooting/README.md)
- [Módulo 06 — Windows Server](../06-windows-server/README.md)
- [Módulo 07 — Active Directory](../07-active-directory/README.md)
- [Módulo 11 — Ciberseguridad](../11-ciberseguridad/README.md)
- [Módulo 15 — PowerShell y automatización](../15-powershell-automatizacion/README.md)
- [Módulo 20 — Documentación técnica](../20-documentacion-tecnica/README.md)

---

**Tiempo estimado del módulo:** 32 horas (20 teóricas, 12 de laboratorio).
**Requisito de laboratorio:** equipo con 16 GB de RAM, virtualización habilitada y 80 GB libres, o una máquina física de pruebas sin datos de producción.
