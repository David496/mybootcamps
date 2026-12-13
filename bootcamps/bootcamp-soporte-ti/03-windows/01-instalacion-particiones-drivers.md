# Lección 01 — Instalación de Windows, particiones y controladores

## Introducción

La instalación es el momento en que se define la estabilidad futura del equipo. Un Windows instalado sobre un esquema de particiones incorrecto, con controladores genéricos o sin actualizaciones, genera incidentes que reaparecen durante toda la vida útil del equipo. Esta lección explica la arquitectura interna de Windows, las ediciones disponibles, los requisitos reales de Windows 10 y 11, el proceso de instalación limpia desde USB, la diferencia entre GPT y MBR, los sistemas de archivos NTFS y FAT32, y la gestión de controladores y actualizaciones.

## Objetivos de aprendizaje

Al finalizar la lección, el estudiante podrá:

1. Describir la arquitectura de Windows y ubicar el rol del kernel, la HAL, los servicios y el subsistema Win32.
2. Seleccionar la edición de Windows adecuada según el escenario empresarial.
3. Verificar requisitos de hardware antes de instalar, incluidos TPM 2.0 y Secure Boot.
4. Crear un medio USB de arranque con una ISO oficial.
5. Instalar Windows 11 con esquema UEFI/GPT y particiones correctamente dimensionadas.
6. Comparar GPT/MBR y NTFS/FAT32/exFAT con criterios técnicos.
7. Instalar controladores firmados y revertir un controlador defectuoso.
8. Configurar Windows Update y la configuración regional inicial.
9. Validar la instalación con comandos y documentar el resultado.

## 1. Arquitectura de Windows

Windows se organiza en dos grandes niveles: modo kernel y modo usuario. El modo kernel tiene acceso directo al hardware y al espacio de memoria privilegiado; el modo usuario ejecuta aplicaciones con permisos restringidos.

```mermaid
flowchart TB
  subgraph UM[Modo usuario]
    APP[Aplicaciones Win32 / UWP]
    SVC[Servicios y procesos del sistema]
    SUB[Subsistema Win32 y APIs]
    CSRSS[csrss.exe / winlogon.exe]
  end
  subgraph KM[Modo kernel]
    KRN[kernel ntoskrnl.exe]
    EXEC[Executive: memoria, E/S, objetos, seguridad]
    HAL[HAL: abstracción de hardware]
    DRV[Controladores de dispositivo]
  end
  HW[CPU, RAM, disco, red, GPU]
  APP --> SUB
  SVC --> SUB
  SUB --> KRN
  KRN --> EXEC
  KRN --> HAL
  DRV --> HW
  HAL --> HW
```

Componentes principales:

- **`ntoskrnl.exe`:** núcleo que gestiona hilos, interrupciones, sincronización y planificación.
- **HAL (Hardware Abstraction Layer, capa de abstracción de hardware):** oculta diferencias entre plataformas.
- **Executive:** servicios de administración de memoria, objetos, procesos, E/S y seguridad.
- **Controladores:** módulos en modo kernel que comunican el sistema con dispositivos.
- **Subsistema Win32:** expone las APIs que usan las aplicaciones de escritorio.
- **Servicios:** procesos que se ejecutan sin interacción del usuario, administrados por el Service Control Manager.
- **Registro:** base de datos jerárquica de configuración del sistema y de las aplicaciones.

Entender esta separación explica por qué un controlador defectuoso puede provocar un BSOD (Blue Screen of Death, pantalla azul) mientras que una aplicación defectuosa normalmente solo se cierra.

## 2. Ediciones de Windows 10 y Windows 11

| Edición | Escenario típico | Características clave |
|---|---|---|
| Home | Hogar, estudiantes | Sin ingreso a dominio, sin GPO local completa, sin Escritorio remoto entrante |
| Pro | PyME y corporativo básico | BitLocker, Hyper-V, Escritorio remoto entrante, ingreso a dominio, GPO local |
| Enterprise | Corporativo grande | Credential Guard, AppLocker, BranchCache, ESU y gestión avanzada |
| Education | Instituciones educativas | Base Enterprise adaptada a educación |
| Pro for Workstations | Estaciones de alto rendimiento | Soporte para CPUs y memorias de gran capacidad |
| IoT Enterprise | Dispositivos especializados | Ciclo de vida largo y configuración restringida |

Windows 10 Home y Pro finalizaron su soporte estándar el 14 de octubre de 2025. Las organizaciones deben migrar a Windows 11 o contratar ESU (Extended Security Updates, actualizaciones de seguridad extendidas). Windows 11 no tiene edición LTSC para uso general de escritorio; la rama LTSC se ofrece como Windows 11 Enterprise LTSC para escenarios especializados.

## 3. Requisitos de hardware

| Componente | Windows 10 22H2 | Windows 11 23H2/24H2/25H2 |
|---|---|---|
| CPU | 1 GHz o más, 32/64 bits | 1 GHz o más, 2 núcleos, 64 bits, modelo compatible |
| RAM | 1 GB (32 bits) / 2 GB (64 bits) | 4 GB mínimo |
| Almacenamiento | 16 GB (32 bits) / 32 GB (64 bits) | 64 GB mínimo |
| Firmware | BIOS o UEFI | UEFI con Secure Boot capaz |
| TPM | No requerido | TPM 2.0 |
| Gráficos | DirectX 9 con WDDM 1.0 | DirectX 12 con WDDM 2.0 |
| Pantalla | 800 × 600 | 9 pulgadas, 720p |
| Internet | Recomendado | Requerido para OOBE en Home y para actualizaciones |

Verificar el equipo antes de instalar:

```powershell
Get-ComputerInfo | Select-Object WindowsProductName, WindowsVersion, OsHardwareAbstractionLayer
Get-CimInstance Win32_Processor | Select-Object Name, NumberOfCores, MaxClockSpeed
Get-CimInstance Win32_PhysicalMemory | Measure-Object -Property Capacity -Sum
Get-Disk | Select-Object Number, FriendlyName, PartitionStyle, Size
Get-Tpm | Select-Object TpmPresent, TpmReady, ManufacturerVersion
Confirm-SecureBootUEFI
```

`Confirm-SecureBootUEFI` solo funciona si el equipo arrancó en UEFI. Si devuelve un error de tipo de firmware, el equipo está en Legacy o el cmdlet no está disponible.

## 4. Licenciamiento

- **OEM:** licencia ligada al equipo, activada por el fabricante; no se transfiere a otro equipo.
- **Retail:** licencia transferible según los términos de Microsoft.
- **Volumen:** activación por KMS (Key Management Service) o MAK (Multiple Activation Key) en organizaciones.
- **Licencia digital:** vinculada a la cuenta Microsoft o al hardware; se reactiva automáticamente tras reinstalar la misma edición.

Comprobar el estado de activación:

```powershell
slmgr /dlv
Get-CimInstance SoftwareLicensingProduct | Where-Object PartialProductKey | Select-Object Name, LicenseStatus
```

No se debe reutilizar una clave de volumen fuera de la organización ni documentar claves en el repositorio.

## 5. Medio de instalación

Procedimiento recomendado:

1. Descargar la ISO oficial desde la página de Microsoft o crear el USB con Media Creation Tool.
2. Verificar el hash SHA-256 de la ISO contra el valor publicado por el canal oficial.
3. Crear el USB con Rufus, Ventoy o Media Creation Tool. El USB debe tener al menos 8 GB y se formateará, por lo que se perderán sus datos.
4. Para equipos con Windows 11, habilitar en firmware UEFI, TPM 2.0 y Secure Boot. No se recomienda evadir los requisitos con modificaciones del registro: Microsoft no soporta esas instalaciones y las actualizaciones pueden fallar.
5. Probar el USB en un equipo de laboratorio antes de usarlo en producción.

```powershell
Get-FileHash .\Win11_24H2_Spanish_x64.iso -Algorithm SHA256
```

## 6. GPT frente a MBR

| Criterio | MBR (Master Boot Record) | GPT (GUID Partition Table) |
|---|---|---|
| Origen | BIOS Legacy | UEFI |
| Particiones primarias | 4 (o más con extendidas) | 128 en Windows |
| Tamaño máximo de disco | 2 TB | 9.4 ZB |
| Redundancia | Sin copia de la tabla | Cabecera y tabla de respaldo con CRC |
| Arranque seguro | Limitado | Compatible con Secure Boot |
| Recomendación | Equipos antiguos sin UEFI | Estándar para Windows 10/11 moderno |

Windows 11 requiere UEFI y GPT para el disco de arranque. Un disco de datos puede ser MBR o GPT según el equipo donde se conecte. Convertir un disco de sistema de MBR a GPT sin perder datos requiere herramientas específicas y respaldo previo; en una instalación limpia simplemente se selecciona el esquema correcto.

## 7. Particiones de una instalación UEFI/GPT

Una instalación estándar de Windows 11 crea cuatro particiones:

| Partición | Tamaño típico | Sistema de archivos | Función |
|---|---|---|---|
| EFI System Partition (ESP) | 100 MB | FAT32 | Carga gestores de arranque y utilidades UEFI |
| Microsoft Reserved (MSR) | 16 MB | Sin formato | Reservada para metadatos de Windows |
| Windows | Resto del disco | NTFS | Sistema operativo, aplicaciones y datos |
| Recovery | 750 MB | NTFS | WinRE (Windows Recovery Environment) |

El tamaño de la partición de Windows debe dejar espacio libre para actualizaciones, archivos temporales, hibernación y puntos de restauración. Para una estación de oficina con 512 GB, una distribución razonable es 200 GB para Windows y el resto para datos, siempre que la política de la empresa lo permita.

## 8. Instalación limpia paso a paso

**Objetivo:** instalar Windows 11 Pro en una laptop de Andes Soluciones con arranque UEFI, disco GPT y configuración regional de Perú.

**Requisitos:** ISO oficial, USB de 8 GB, equipo conectado a corriente, respaldo de datos existentes y licencia disponible.

**Preparación:** confirmar que el disco no contiene datos necesarios; registrar el modelo, número de serie y versión de firmware.

**Pasos:**

1. Ingresar al firmware con la tecla del fabricante (F2, F10, Del o Esc según modelo).
2. Verificar que el modo de arranque sea UEFI, Secure Boot esté habilitado y TPM 2.0 esté activo.
3. Guardar cambios y reiniciar con el menú de arranque (F12, F9 o Esc).
4. Seleccionar el USB en modo UEFI, no en modo Legacy.
5. Elegir idioma, formato de hora y teclado; seleccionar “Instalar ahora”.
6. Introducir la clave o elegir “No tengo clave de producto” si la licencia se activará después.
7. Seleccionar la edición Pro y aceptar los términos.
8. Elegir “Personalizada: instalar solo Windows (avanzado)”.
9. Si el disco es nuevo, seleccionar cada partición y eliminar hasta dejar “Espacio sin asignar”; Windows creará la estructura GPT.
10. Seleccionar el espacio sin asignar y continuar. No crear particiones manuales salvo que exista una razón documentada.
11. Esperar la copia de archivos y el reinicio; retirar el USB cuando corresponda.
12. Completar OOBE (Out-of-Box Experience): región Perú, teclado Español (Latinoamérica), red y cuenta.
13. En Windows 11 Pro, usar “Configurar para trabajo o escuela” y la opción de unirse a un dominio si el equipo se integrará a `andes.local`. Si se requiere cuenta local, elegir la opción de dominio en lugar de cuenta Microsoft cuando esté disponible.
14. Cambiar el nombre del equipo según la convención corporativa, por ejemplo `WS-CONT-01`.
15. Instalar controladores, ejecutar Windows Update y reiniciar hasta que no queden actualizaciones por instalar.

**Verificación:**

```powershell
winver
Get-ComputerInfo | Select-Object CsName, WindowsProductName, WindowsVersion, OsArchitecture
Get-Disk | Select-Object Number, PartitionStyle, Size
Get-Partition | Select-Object DiskNumber, PartitionNumber, DriveLetter, Size, Type
Get-Volume | Select-Object DriveLetter, FileSystemLabel, FileSystem, Size, SizeRemaining
```

**Errores frecuentes:** el USB no aparece porque fue creado en modo Legacy; el instalador indica que el disco está en MBR; TPM no detectado por firmware desactualizado; el equipo reinicia en bucle porque Secure Boot está deshabilitado.

## 9. Particionado manual con Diskpart

En escenarios controlados se puede preparar el disco antes de instalar. El siguiente ejemplo **borra todo el disco 0**; debe ejecutarse solo en un equipo de laboratorio o con respaldo verificado.

```cmd
diskpart
list disk
select disk 0
clean
convert gpt
create partition efi size=100
format quick fs=fat32 label="System"
assign letter=S
create partition msr size=16
create partition primary
format quick fs=ntfs label="Windows"
assign letter=C
create partition primary size=750
format quick fs=ntfs label="Recovery"
set id="de94bba4-06d1-4d40-a16a-bfd50179d6ac"
gpt attributes=0x8000000000000001
exit
```

Después de aplicar la imagen con DISM, se registra el arranque:

```cmd
bcdboot C:\Windows /s S: /f UEFI
reagentc /enable
```

Advertencia: `clean` destruye la tabla de particiones y todos los datos del disco seleccionado. Verificar dos veces el número de disco con `list disk` antes de continuar.

## 10. Sistemas de archivos: NTFS, FAT32 y exFAT

| Característica | NTFS | FAT32 | exFAT |
|---|---|---|---|
| Tamaño máximo de archivo | 16 EB teórico | 4 GB | 16 EB teórico |
| Tamaño máximo de volumen | 8 PB con GPT | 2 TB | 128 PB teórico |
| Journaling | Sí | No | No |
| Permisos ACL | Sí | No | No |
| Cifrado EFS | Sí | No | No |
| Compresión | Sí | No | No |
| Compatibilidad | Windows, Linux, macOS (lectura) | Amplia | Amplia en cámaras y TVs |
| Uso recomendado | Sistema y datos internos | USB pequeño, firmware | USB grande, cámaras |

Un disco interno de Windows debe usar NTFS. FAT32 se reserva para la partición EFI y medios removibles pequeños. exFAT es útil para unidades externas que deben intercambiarse entre sistemas, pero no ofrece permisos ni journaling.

## 11. Controladores

Un controlador es un componente de software que permite al sistema operativo comunicarse con un dispositivo. Los controladores de Windows son, en su mayoría, módulos en modo kernel firmados digitalmente.

Tipos habituales:

- **Chipset:** comunicación con el conjunto de chips de la placa.
- **Gráficos:** GPU integrada o dedicada.
- **Red:** Ethernet y Wi-Fi.
- **Almacenamiento:** controladora NVMe, RAID o SATA.
- **Audio y periféricos:** tarjeta de sonido, impresoras, lectores de huellas.
- **Firmware:** actualizaciones de UEFI, TPM o discos, aplicadas con el software del fabricante.

Buenas prácticas:

1. Instalar primero el controlador de chipset y luego los demás.
2. Descargar solo del sitio oficial del fabricante del equipo o del componente.
3. Preferir controladores firmados y certificados WHQL (Windows Hardware Quality Labs).
4. Evitar “packs” de controladores de origen desconocido.
5. Registrar la versión instalada antes de actualizar.
6. Crear un punto de restauración antes de cambios masivos.
7. Si un controlador nuevo falla, usar “Revertir al controlador anterior” en Administrador de dispositivos.

Comandos útiles:

```powershell
Get-PnpDevice | Where-Object Status -ne "OK" | Select-Object Status, Class, FriendlyName, InstanceId
Get-PnpDevice -Class Display | Select-Object FriendlyName, Status, InstanceId
pnputil /enum-drivers
pnputil /enum-devices /problem
```

`pnputil /enum-drivers` lista los paquetes de controladores del almacén. `pnputil /enum-devices /problem` muestra dispositivos con problemas y su código.

## 12. Windows Update

Windows Update distribuye actualizaciones de seguridad, calidad, controladores y características. En una estación corporativa se debe configurar según la política de la organización; en un equipo sin gestión central se recomienda:

- Mantener actualizaciones automáticas activas.
- Definir horas de actividad para evitar reinicios en horario laboral.
- Revisar actualizaciones opcionales de controladores antes de aprobarlas.
- Verificar el historial después de cada ciclo.
- Programar reinicios y comunicar a los usuarios.

```powershell
Get-WindowsUpdateLog
Get-CimInstance Win32_QuickFixEngineering | Sort-Object InstalledOn -Descending | Select-Object -First 10
Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 10
```

El módulo `PSWindowsUpdate` permite buscar e instalar actualizaciones desde PowerShell, pero no viene incluido en Windows y debe instalarse desde la Galería de PowerShell con autorización.

## 13. Configuración inicial y regional

Después de instalar:

1. Configurar zona horaria `(UTC-05:00) Lima` y formato regional `es-PE`.
2. Verificar teclado `Español (Latinoamérica)` y agregar `Inglés (Estados Unidos)` si se requiere.
3. Configurar nombre del equipo y grupo de trabajo o dominio.
4. Activar la licencia.
5. Instalar controladores y actualizaciones.
6. Configurar Defender, firewall y energía según la política.
7. Crear los usuarios locales o unir el equipo al dominio.
8. Instalar aplicaciones corporativas desde el catálogo aprobado.
9. Unir la impresora y las unidades de red.
10. Documentar la entrega.

```powershell
Set-TimeZone -Id "SA Pacific Standard Time"
Get-WinSystemLocale
Set-WinSystemLocale -SystemLocale es-PE
Get-TimeZone
```

## 14. Diagnóstico de la instalación

| Síntoma | Causa probable | Comprobación | Solución |
|---|---|---|---|
| “No se encontraron controladores de medios” | Falta controlador NVMe/RAID | Ver modelo de disco en firmware | Cargar controlador oficial desde USB |
| “Windows no se puede instalar en este disco” | Disco MBR con arranque UEFI | `Get-Disk` muestra MBR | Convertir a GPT o reinstalar en limpio |
| Reinicio en bucle | Secure Boot o firmware incompatible | Revisar configuración UEFI | Actualizar firmware y habilitar Secure Boot |
| TPM no encontrado | TPM deshabilitado o firmware antiguo | `Get-Tpm` | Habilitar TPM 2.0 en firmware |
| Sin red después de instalar | Falta controlador Wi-Fi/Ethernet | Administrador de dispositivos | Instalar controlador desde otro equipo |
| Activación falla | Edición o clave incorrecta | `slmgr /dlv` | Corregir clave o licencia digital |

## 15. Buenas prácticas y seguridad

- Documentar el esquema de particiones y el tamaño libre antes de entregar.
- No deshabilitar Secure Boot ni TPM para “hacer que funcione”.
- No usar imágenes de origen desconocido; verificar hash y procedencia.
- Mantener el firmware actualizado, pero probar primero en un equipo piloto.
- No instalar controladores de páginas no oficiales.
- Crear una cuenta de usuario estándar para el trabajo diario y reservar el administrador para soporte.
- Activar BitLocker cuando la política lo requiera y guardar la clave en el repositorio corporativo, nunca en el equipo.
- Registrar la fecha de instalación, versión, licencia y técnico responsable.

## 16. Ejemplo práctico guiado

**Caso:** Andes Soluciones recibe una laptop HP EliteBook 840 G10 para una nueva analista de contabilidad. La empresa exige Windows 11 Pro, disco de 512 GB, partición de datos separada, BitLocker y unión al dominio `andes.local`.

**Síntomas o necesidad:** el equipo llega con Windows 11 Home preinstalado y una sola partición.

**Análisis:** Home no permite unirse al dominio; además, la política exige separar sistema y datos.

**Procedimiento:**

1. Respaldar cualquier dato existente y registrar la licencia OEM.
2. Crear USB con la ISO de Windows 11 Pro.
3. Instalar en modo UEFI, eliminando todas las particiones.
4. Verificar la estructura GPT creada por el instalador.
5. Completar OOBE con región Perú y teclado latinoamericano.
6. Instalar controladores del fabricante y ejecutar Windows Update.
7. Crear la partición D: de 250 GB con Disk Management.
8. Renombrar el equipo como `WS-CONT-03`.
9. Unir al dominio `andes.local` con una cuenta autorizada.
10. Activar BitLocker y guardar la clave en el sistema corporativo.
11. Instalar aplicaciones y configurar la impresora del área.
12. Documentar y entregar.

**Verificación:** `Get-Disk` muestra GPT; `Get-Partition` muestra ESP, MSR, Windows, Recovery y D:; `winver` indica Windows 11 Pro; `Get-BitLockerVolume` muestra protección activada; `gpresult /r` confirma las políticas aplicadas.

## 17. Preguntas de repaso

1. ¿Qué diferencia hay entre modo kernel y modo usuario, y por qué un controlador defectuoso puede tumbar el sistema?
2. ¿Qué edición de Windows permite unirse a un dominio y por qué Home no es suficiente?
3. ¿Qué requisitos de Windows 11 no existen en Windows 10?
4. ¿Cuándo conviene GPT y cuándo MBR?
5. ¿Por qué FAT32 no sirve para un archivo de 8 GB?
6. ¿Qué función cumple la partición MSR?
7. ¿Qué diferencia hay entre una actualización de calidad y una de características?
8. ¿Cómo se revierte un controlador defectuoso?
9. ¿Qué comandos verifican la edición, el esquema de particiones y los volúmenes?
10. ¿Por qué no se debe deshabilitar Secure Boot para instalar Windows 11?

## Referencias

- [Requisitos de Windows 11](https://learn.microsoft.com/es-es/windows/whats-new/windows-11-requirements) — Microsoft Learn. Consultado: 2026-12-11.
- [Windows Setup Technical Reference](https://learn.microsoft.com/es-es/windows-hardware/manufacture/desktop/windows-setup-technical-reference) — Microsoft Learn. Consultado: 2026-12-11.
- [Configure UEFI/GPT-based hard drive partitions](https://learn.microsoft.com/es-es/windows-hardware/manufacture/desktop/configure-uefigpt-based-hard-drive-partitions) — Microsoft Learn. Consultado: 2026-12-11.
- [NTFS overview](https://learn.microsoft.com/es-es/windows-server/storage/file-server/ntfs-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [Driver deployment](https://learn.microsoft.com/es-es/windows-hardware/drivers/develop/) — Microsoft Learn. Consultado: 2026-12-11.
- [Windows Update](https://learn.microsoft.com/es-es/windows/deployment/update/) — Microsoft Learn. Consultado: 2026-12-11.
- [Diskpart](https://learn.microsoft.com/es-es/windows-server/administration/windows-commands/diskpart) — Microsoft Learn. Consultado: 2026-12-11.
