# Lección 04 — Arranque, recuperación y diagnóstico del sistema

## Introducción

Un equipo que no arranca detiene por completo la actividad del usuario. La diferencia entre una recuperación de veinte minutos y una reinstalación con pérdida de datos está en conocer el proceso de arranque, las herramientas de WinRE (Windows Recovery Environment, entorno de recuperación de Windows) y el orden correcto de diagnóstico. Esta lección explica qué ocurre desde que se pulsa el botón de encendido hasta que aparece el escritorio, cómo entrar al modo seguro, cómo reparar el arranque y cómo analizar un BSOD (Blue Screen of Death, pantalla azul), la lentitud y los problemas de energía.

El principio rector es: primero se protegen los datos, después se diagnostica, y solo al final se repara o se reinstala. Ninguna herramienta de reparación debe ejecutarse sobre un disco con síntomas de fallo físico sin un respaldo previo.

## Objetivos de aprendizaje

Al finalizar la lección, el estudiante podrá:

1. Describir las etapas del arranque UEFI de Windows.
2. Acceder a WinRE y a las opciones avanzadas de arranque.
3. Diferenciar modo seguro, modo seguro con red y modo seguro con símbolo del sistema.
4. Reparar el arranque con `bcdedit`, `bcdboot` y `bootrec` según el firmware.
5. Habilitar y verificar WinRE con `reagentc`.
6. Usar Restaurar sistema y Reset this PC con criterios de riesgo.
7. Ejecutar y interpretar `sfc`, `DISM` y `chkdsk`.
8. Analizar un BSOD con el código de detención y el volcado de memoria.
9. Diagnosticar lentitud con Administrador de tareas, Monitor de recursos y arranque limpio.
10. Aplicar configuraciones de energía y documentar la recuperación.

## 1. Proceso de arranque de Windows

```mermaid
flowchart TD
  A[Encendido / POST] --> B[Firmware UEFI]
  B --> C[Windows Boot Manager bootmgfw.efi]
  C --> D[BCD: entrada de arranque]
  D --> E[winload.efi]
  E --> F[ntoskrnl.exe + HAL + drivers de arranque]
  F --> G[smss.exe]
  G --> H[csrss.exe / wininit.exe]
  H --> I[Service Control Manager]
  I --> J[winlogon.exe]
  J --> K[userinit.exe]
  K --> L[Explorer.exe]
```

Etapas:

1. **POST (Power-On Self-Test):** el firmware verifica CPU, RAM y dispositivos básicos.
2. **UEFI:** localiza la partición EFI y carga `\EFI\Microsoft\Boot\bootmgfw.efi`.
3. **Windows Boot Manager:** lee la BCD (Boot Configuration Data, datos de configuración de arranque) y muestra el menú si hay varias entradas.
4. **Winload:** carga el kernel, la HAL y los controladores de arranque; verifica la firma si Secure Boot está activo.
5. **Kernel:** inicializa memoria, objetos y controladores; arranca `smss.exe`.
6. **Sesión:** `wininit.exe` inicia servicios y `winlogon.exe` presenta el inicio de sesión.
7. **Escritorio:** `userinit.exe` ejecuta el entorno del usuario y `explorer.exe`.

Si el fallo ocurre antes de `winload`, suele ser firmware, disco o BCD. Si ocurre después, suele ser un controlador, una actualización o un archivo del sistema.

## 2. Modo seguro y opciones avanzadas

El modo seguro carga un conjunto mínimo de controladores y servicios. Sirve para aislar software de terceros, malware o controladores defectuosos.

| Modo | Qué carga | Uso |
|---|---|---|
| Seguro | Controladores y servicios esenciales | Diagnosticar un controlador o servicio |
| Seguro con red | Añade red y DHCP | Actualizar, descargar controladores, acceder a recursos |
| Seguro con símbolo del sistema | Sin Explorer | Reparaciones manuales |
| Seguro con video básico | Controlador VGA genérico | Descartar un problema de GPU |

Entrada:

- Configuración → Sistema → Recuperación → Reiniciar ahora en “Inicio avanzado”.
- Mantener Shift mientras se elige Reiniciar.
- `msconfig` → Arranque → “Arranque seguro”.
- `bcdedit /set {default} safeboot minimal` y reiniciar.
- `shutdown /r /o /t 0` para reiniciar directamente en opciones avanzadas.

Salida:

```cmd
bcdedit /deletevalue {default} safeboot
```

Si se olvida quitar `safeboot`, el equipo seguirá arrancando en modo seguro. Es una causa común de tickets “no carga el escritorio normal”.

## 3. WinRE y sus herramientas

WinRE es un entorno mínimo basado en Windows PE que se inicia desde la partición de recuperación o desde un medio externo. Se accede desde “Solucionar problemas” en las opciones avanzadas.

Herramientas principales:

| Herramienta | Función | Riesgo |
|---|---|---|
| Reparación de inicio | Corrige BCD y archivos de arranque | Bajo |
| Restaurar sistema | Revierte a un punto anterior | Medio: pierde cambios posteriores |
| Desinstalar actualizaciones | Quita la última actualización de calidad o característica | Medio |
| Restaurar desde una imagen | Restaura una imagen completa | Alto: sobrescribe el disco |
| Símbolo del sistema | Reparaciones manuales | Alto según comando |
| Configuración de UEFI | Reinicia en firmware | Bajo |
| Reset this PC | Reinstala Windows conservando o quitando archivos | Alto |

```cmd
reagentc /info
reagentc /enable
reagentc /disable
```

`reagentc /info` muestra si WinRE está habilitado y en qué partición. Si está deshabilitado, `reagentc /enable` lo registra. Si la partición de recuperación se eliminó o se redimensionó, puede ser necesario recrearla con `reagentc /setreimage` y las herramientas de despliegue.

Un medio de recuperación USB es una precaución básica: se crea con “Crear una unidad de recuperación” y permite acceder a WinRE cuando el equipo no puede iniciar su propia partición.

## 4. Reparación del arranque

Antes de modificar la BCD, hacer una copia:

```cmd
bcdedit /export C:\Temp\bcd-backup
bcdedit /enum
```

Salida típica de `bcdedit /enum`:

```text
Administrador de arranque de Windows
identifier              {bootmgr}
device                  partition=\Device\HarddiskVolume1
path                    \EFI\Microsoft\Boot\bootmgfw.efi
description             Windows Boot Manager

Entrada de arranque de Windows
identifier              {default}
device                  partition=C:
path                    \Windows\system32\winload.efi
description             Windows 11
locale                  es-ES
```

Reparaciones habituales:

```cmd
bootrec /scanos
bootrec /fixmbr
bootrec /fixboot
bootrec /rebuildbcd
```

En UEFI/GPT, `bootrec /fixmbr` no aplica porque no hay MBR; `bootrec /fixboot` puede devolver “Acceso denegado” si la partición EFI no está montada correctamente. La alternativa recomendada es reconstruir la partición EFI y registrar el arranque:

```cmd
diskpart
list volume
select volume S
assign letter=S
exit
bcdboot C:\Windows /s S: /f UEFI
```

Advertencia: asignar letras a la partición EFI y escribir en ella puede dejar el equipo sin arranque si se selecciona el volumen equivocado. Verificar el sistema de archivos FAT32 y el tamaño de 100 MB antes de continuar.

Si el arranque muestra “Bootmgr is missing” o “No se encuentra el dispositivo de arranque”, revisar en firmware el orden de arranque, el modo UEFI/Legacy y la detección del disco. Si el disco no aparece, el problema es hardware o firmware, no BCD.

## 5. Restaurar sistema y Reset this PC

**Restaurar sistema** revierte archivos del sistema, controladores y registro a un punto de restauración. No elimina documentos personales, pero sí puede desinstalar aplicaciones y cambios posteriores.

```powershell
Enable-ComputerRestore -Drive "C:\"
Checkpoint-Computer -Description "Antes de actualizar driver de video" -RestorePointType "MODIFY_SETTINGS"
Get-ComputerRestorePoint
```

`Checkpoint-Computer` tiene una limitación de frecuencia en Windows cliente: no crea más de un punto por período configurado. Para programarlo se usa el Programador de tareas.

**Reset this PC** reinstala Windows desde la imagen local o desde la nube. Opciones:

- **Conservar mis archivos:** mantiene documentos y algunos ajustes; elimina aplicaciones instaladas.
- **Quitar todo:** borra datos y requiere respaldo previo.
- **Restauración en la nube:** descarga una imagen limpia; requiere Internet y más tiempo.

Antes de un reset se debe verificar el respaldo, la licencia, las aplicaciones necesarias y la configuración de red. En un equipo corporativo, el reset puede eliminar la unión al dominio y las políticas; se debe coordinar con el área de soporte.

## 6. SFC, DISM y chkdsk

### SFC (System File Checker)

Verifica archivos protegidos de Windows y reemplaza versiones dañadas desde la caché local.

```cmd
sfc /scannow
sfc /verifyonly
sfc /scanfile=C:\Windows\System32\kernel32.dll
```

`sfc /scannow` requiere elevación. Si no puede reparar, revisar `C:\Windows\Logs\CBS\CBS.log` y ejecutar DISM.

### DISM (Deployment Image Servicing and Management)

Repara la imagen de Windows desde Windows Update o desde una fuente local.

```cmd
DISM /Online /Cleanup-Image /CheckHealth
DISM /Online /Cleanup-Image /ScanHealth
DISM /Online /Cleanup-Image /RestoreHealth
DISM /Online /Cleanup-Image /RestoreHealth /Source:C:\RepairSource\Windows /LimitAccess
```

Orden recomendado: DISM `/RestoreHealth`, reiniciar si lo solicita, y luego `sfc /scannow`. La comprobación `/ScanHealth` puede tardar varios minutos. El parámetro `/Source` se usa cuando la imagen local está dañada o el equipo no tiene acceso a Windows Update.

### chkdsk

Comprueba el sistema de archivos y los sectores del disco.

```cmd
chkdsk C:
chkdsk C: /scan
chkdsk C: /f
chkdsk C: /f /r /x
```

- `chkdsk C:` solo informa; no corrige.
- `/scan` ejecuta una comprobación en línea en NTFS.
- `/f` corrige errores y requiere desmontar el volumen o reiniciar.
- `/r` localiza sectores defectuosos y recupera información legible; implica `/f`.
- `/x` fuerza el desmontaje si es posible.

Advertencia: `chkdsk /f /r` puede tardar horas y no repara un disco con fallo físico. Si el disco emite ruidos, desaparece del firmware o muestra errores SMART, se debe respaldar y reemplazar. En unidades SSD NVMe, `/r` no es la primera opción; se prioriza revisar salud SMART y respaldo.

## 7. BSOD y volcados de memoria

Un BSOD es una parada del kernel ante una condición que no puede recuperar. El código de detención orienta el diagnóstico, pero no identifica por sí solo la causa.

| Código | Nombre | Causas frecuentes |
|---|---|---|
| 0x0000007B | INACCESSIBLE_BOOT_DEVICE | Controlador de almacenamiento, cambio de modo SATA/RAID |
| 0x0000007E | SYSTEM_THREAD_EXCEPTION_NOT_HANDLED | Controlador o software incompatible |
| 0x000000EF | CRITICAL_PROCESS_DIED | Archivo del sistema corrupto, malware, disco |
| 0x0000000A | IRQL_NOT_LESS_OR_EQUAL | Controlador defectuoso, memoria |
| 0x00000050 | PAGE_FAULT_IN_NONPAGED_AREA | Memoria RAM, controlador, archivo corrupto |
| 0x000000D1 | DRIVER_IRQL_NOT_LESS_OR_EQUAL | Controlador de red, almacenamiento o video |
| 0x00000124 | WHEA_UNCORRECTABLE_ERROR | Hardware: CPU, memoria, placa, temperatura |
| 0x0000009F | DRIVER_POWER_STATE_FAILURE | Controlador y transiciones de energía |
| 0xC000021A | STATUS_SYSTEM_PROCESS_TERMINATED | `csrss` o `winlogon` fallan |

Configuración del volcado:

```powershell
Get-CimInstance Win32_OSRecoveryConfiguration | Select-Object DebugInfoType, DumpFile, MiniDumpDirectory
```

Rutas habituales:

- `C:\Windows\Minidump\*.dmp` para volcados pequeños.
- `C:\Windows\MEMORY.DMP` para volcado completo.
- `C:\ProgramData\Microsoft\Windows\WER\ReportArchive` para informes de error.

Análisis con WinDbg Preview:

```text
!analyze -v
```

El resultado indica el módulo que falló, el código y una pista de causa. Un solo volcado no prueba que un controlador sea culpable; se deben correlacionar varios eventos, cambios recientes y pruebas de estrés. Para memoria se usa Windows Memory Diagnostic (`mdsched.exe`) o MemTest86 según la política del taller.

## 8. Lentitud del equipo

La lentitud es un síntoma, no una causa. Clasificar primero:

| Recurso | Síntoma | Herramienta |
|---|---|---|
| CPU | Uso alto sostenido | Administrador de tareas, Monitor de recursos |
| RAM | Paginación constante, disco al 100% | Monitor de recursos, Performance Monitor |
| Disco | Arranque lento, aplicaciones bloqueadas | `Get-PhysicalDisk`, SMART, Monitor de recursos |
| Red | Aplicaciones de red lentas | `ping`, `tracert`, Monitor de recursos |
| GPU | Interfaz lenta, video entrecortado | Administrador de tareas |
| Software | Arranque con muchos programas | `msconfig`, Autoruns, Configuración → Inicio |

Comandos:

```powershell
Get-CimInstance Win32_Processor | Select-Object LoadPercentage
Get-CimInstance Win32_OperatingSystem | Select-Object TotalVisibleMemorySize, FreePhysicalMemory
Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus, OperationalStatus
Get-Counter "\Processor(_Total)\% Processor Time" -SampleInterval 2 -MaxSamples 5
```

Arranque limpio:

1. `msconfig` → Servicios → ocultar servicios de Microsoft → deshabilitar todos.
2. Reiniciar y comprobar si el problema desaparece.
3. Habilitar servicios por mitades hasta identificar el culpable.
4. Registrar el resultado y restaurar la configuración normal.

No se debe dejar el equipo en arranque limpio de forma permanente: desactiva servicios de seguridad y actualizaciones.

## 9. Energía y batería

```powershell
powercfg /a
powercfg /batteryreport /output "C:\Temp\battery.html"
powercfg /energy /output "C:\Temp\energy.html" /duration 60
powercfg /sleepstudy /output "C:\Temp\sleepstudy.html"
powercfg /hibernate on
powercfg /hibernate off
```

- `/a` lista los estados de suspensión disponibles.
- `/batteryreport` genera un informe de capacidad y ciclos.
- `/energy` analiza problemas de energía y rendimiento durante 60 segundos.
- `/sleepstudy` analiza la calidad del sueño moderno en equipos compatibles.
- `/hibernate off` deshabilita hibernación e Inicio rápido, útil para descartar problemas de arranque híbrido.

El Inicio rápido combina apagado y hibernación. Un equipo que “no apaga bien” o que tarda en iniciar puede mejorar al deshabilitarlo, pero se pierde el beneficio de arranque rápido. Documentar la decisión.

## 10. Caso práctico guiado

**Caso:** Una laptop de Andes Soluciones, `WS-VENTAS-07`, no arranca después de una actualización acumulativa. Muestra “Recuperación” y no completa el inicio.

**Preguntas:** ¿Qué actualización se instaló? ¿Hay datos locales sin respaldo? ¿El disco es detectado en firmware? ¿Se puede acceder a WinRE?

**Hipótesis iniciales:** actualización defectuosa, controlador de almacenamiento incompatible, BCD dañado o disco con errores.

**Procedimiento:**

1. Confirmar que el disco aparece en UEFI y que el modo es UEFI/GPT.
2. Entrar a WinRE con Shift+Reiniciar o con un USB de recuperación.
3. Ejecutar “Desinstalar actualizaciones” → última actualización de calidad.
4. Reiniciar y probar el arranque normal.
5. Si falla, abrir símbolo del sistema en WinRE y ejecutar `chkdsk C: /scan`.
6. Ejecutar `sfc /scannow /offbootdir=C:\ /offwindir=C:\Windows`.
7. Ejecutar `DISM /Image:C:\ /Cleanup-Image /RestoreHealth`.
8. Revisar `bcdedit /enum` y reconstruir con `bcdboot C:\Windows /s S: /f UEFI` si es necesario.
9. Si el equipo arranca, respaldar datos y revisar eventos.
10. Documentar la actualización retirada y la causa.

**Verificación:** el equipo inicia en menos de dos minutos, el usuario accede a su perfil, las aplicaciones funcionan y el visor de eventos no muestra errores críticos nuevos.

## 11. Buenas prácticas y seguridad

- Respaldar antes de reparar, especialmente antes de `chkdsk /f /r` o un reset.
- Probar las reparaciones en orden de menor a mayor impacto.
- No usar herramientas de “reparación milagrosa” de origen desconocido.
- No borrar la partición de recuperación sin verificar `reagentc /info`.
- Documentar los cambios de BCD y mantener una copia.
- Analizar al menos dos volcados antes de culpar a un controlador.
- Revisar salud SMART y temperatura antes de atribuir lentitud al software.
- Mantener WinRE habilitado y un USB de recuperación actualizado.
- No deshabilitar BitLocker sin custodiar la clave de recuperación.
- Escalar a hardware si hay errores WHEA, sectores reasignados o ruidos anómalos.

## 12. Preguntas de repaso

1. ¿Qué componente carga el kernel después de leer la BCD?
2. ¿Qué diferencia hay entre modo seguro y modo seguro con red?
3. ¿Cómo se sale del modo seguro si se configuró con `bcdedit`?
4. ¿Qué herramienta de WinRE revierte una actualización?
5. ¿Cuándo se usa `bcdboot` en lugar de `bootrec /fixboot`?
6. ¿Qué hace `reagentc /info`?
7. ¿Qué diferencia hay entre `chkdsk /scan` y `chkdsk /f`?
8. ¿Qué información aporta `!analyze -v`?
9. ¿Qué indica el código 0x00000124?
10. ¿Por qué el Inicio rápido puede complicar el diagnóstico de arranque?

## Referencias

- [Windows Recovery Environment](https://learn.microsoft.com/es-es/windows-hardware/manufacture/desktop/windows-recovery-environment--windows-re--technical-reference) — Microsoft Learn. Consultado: 2026-12-11.
- [Reagentc](https://learn.microsoft.com/es-es/windows-hardware/manufacture/desktop/reagentc-command-line-options) — Microsoft Learn. Consultado: 2026-12-11.
- [BCDEdit](https://learn.microsoft.com/es-es/windows-server/administration/windows-commands/bcdedit) — Microsoft Learn. Consultado: 2026-12-11.
- [Reparar una imagen de Windows](https://learn.microsoft.com/es-es/windows-hardware/manufacture/desktop/repair-a-windows-image) — Microsoft Learn. Consultado: 2026-12-11.
- [chkdsk](https://learn.microsoft.com/es-es/windows-server/administration/windows-commands/chkdsk) — Microsoft Learn. Consultado: 2026-12-11.
- [Análisis de volcados de memoria](https://learn.microsoft.com/es-es/windows-hardware/drivers/debugger/crash-dump-analysis) — Microsoft Learn. Consultado: 2026-12-11.
- [Powercfg](https://learn.microsoft.com/es-es/windows-hardware/design/device-experiences/powercfg-command-line-options) — Microsoft Learn. Consultado: 2026-12-11.
- [Monitor de confiabilidad](https://learn.microsoft.com/en-us/training/modules/explore-support-diagnostic-tools/6-explain-reliability-monitor) — Microsoft Learn. Consultado: 2026-12-11.
