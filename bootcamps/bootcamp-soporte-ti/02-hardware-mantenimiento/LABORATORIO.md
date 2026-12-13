# Laboratorio 02 — Diagnóstico y mantenimiento de una estación de trabajo

## Objetivo del laboratorio

Diagnosticar y mantener una computadora de laboratorio con síntomas de lentitud, ruido y reinicios aleatorios. El estudiante debe inventariar el equipo, respaldar datos, revisar el estado del almacenamiento, probar la memoria, verificar la fuente, limpiar el sistema de refrigeración, cambiar la pasta térmica, volver a armar y documentar la intervención con evidencia.

Al finalizar, el estudiante habrá demostrado que puede:

- Ejecutar un diagnóstico ordenado sin cambiar piezas al azar.
- Interpretar SMART, eventos del sistema y resultados de pruebas de memoria.
- Medir voltajes de la fuente con un probador y compararlos con tolerancias ATX.
- Realizar limpieza, cambio de pasta térmica y reensamble con control de ESD.
- Verificar el equipo con POST, arranque, temperaturas y prueba de estabilidad.
- Producir un informe de mantenimiento con trazabilidad y recomendaciones.

## Escenario empresarial

Andes Soluciones S.A.C. recibe un equipo de la sede Lima, identificado como `WS-LIM-042`, usado por el área de logística. El usuario reporta que el equipo tarda en iniciar, el ventilador hace ruido y se reinicia de forma intermitente cuando abre el ERP. El equipo tiene cuatro años, no está en garantía y contiene archivos locales que deben respaldarse antes de cualquier intervención.

El técnico debe determinar si la causa es almacenamiento, memoria, temperatura, fuente o una combinación. El equipo se interviene en un banco de trabajo, con ventana autorizada y equipo de respaldo para el usuario.

## Requisitos

### Hardware

- Computadora de escritorio o laptop de laboratorio, no de producción.
- Monitor, teclado y mouse para las pruebas posteriores.
- UPS o toma eléctrica estable.
- Pulsera antiestática y mat de trabajo.
- Destornilladores del tamaño correcto, organizador de tornillos y linterna.
- Aire comprimido, brocha antiestática y paño sin pelusa.
- Alcohol isopropílico de 90 % o superior.
- Pasta térmica de silicona.
- Probador de fuente o fuente conocida compatible.
- Opcional: multímetro y pinza de corriente.
- Opcional: USB con MemTest86.

### Software

- Windows 11 Pro 24H2 instalado y actualizado.
- PowerShell 5.1 o PowerShell 7.
- HWiNFO o herramienta de sensores del fabricante.
- MemTest86 Free, opcional.
- Herramienta de informe de batería de Windows.
- Editor de texto para el informe.

### Red

- Conexión a internet para actualizaciones y documentación.
- Red de laboratorio aislada; no conectar el equipo a la red de producción sin autorización.
- Si el equipo se une al dominio, usar una cuenta de prueba y coordinar con el administrador.

### Tiempo y supervisión

- Duración estimada: 150 a 180 minutos.
- Trabajo en parejas: un técnico y un observador que registra tiempos y evidencias.
- Un instructor debe supervisar el armado, la fuente y el cambio de pasta térmica.

## Topología del banco de trabajo

```mermaid
flowchart LR
  PC[Equipo WS-LIM-042] --> MON[Monitor y periféricos]
  PC --> UPS[UPS / toma estable]
  PC --> ESD[Mat y pulsera antiestática]
  ESD --> TECH[Técnico]
  PC --> TOOLS[Destornilladores y organizador]
  PC --> AIR[Aire comprimido y brocha]
  PC --> PSU[Probador de fuente]
  PC --> PS[Windows y PowerShell]
  PS --> DOC[Informe y evidencias]
  PSU --> DOC
  TOOLS --> DOC
```

## Preparación y seguridad

Antes de abrir el equipo:

1. Confirmar autorización del usuario y de la jefatura.
2. Verificar que el equipo no esté en garantía o que el propietario autorice la intervención.
3. Respaldar los archivos del usuario y confirmar que el respaldo se puede leer.
4. Anotar el activo fijo, marca, modelo y número de serie.
5. Apagar el equipo y desconectar el cable de energía.
6. Presionar el botón de encendido durante unos segundos para descargar la fuente.
7. Colocar la pulsera antiestática y conectarla a una superficie metálica sin pintura.
8. Trabajar en una mesa seca, despejada y bien iluminada.
9. Fotografiar el estado inicial y el cableado.
10. Si se detecta una batería inflada, olor a quemado o líquido, detenerse y avisar al instructor.

No se debe abrir la fuente de alimentación, medir dentro de ella ni usar el método del clip. La fuente se prueba por fuera con un probador o se sustituye por una conocida.

## Desarrollo paso a paso

### Paso 1. Registrar el estado inicial

Abrir PowerShell como administrador y crear la carpeta de evidencias:

```powershell
New-Item -ItemType Directory -Path C:\SoporteTI\Lab02 -Force
Set-Location C:\SoporteTI\Lab02
Get-ComputerInfo |
  Select-Object CsName, CsManufacturer, CsModel, WindowsProductName, OsVersion,
                CsTotalPhysicalMemory, BiosSMBIOSBIOSVersion |
  Format-List | Tee-Object .\01-contexto.txt
```

**Resultado esperado:** un archivo `01-contexto.txt` con nombre, fabricante, modelo, versión de Windows y memoria total.

### Paso 2. Inventariar componentes

```powershell
Get-CimInstance Win32_Processor |
  Select-Object Name, NumberOfCores, NumberOfLogicalProcessors, MaxClockSpeed |
  Format-List
Get-CimInstance Win32_PhysicalMemory |
  Select-Object BankLabel, DeviceLocator, Capacity, Speed, ConfiguredClockSpeed,
                Manufacturer, PartNumber |
  Format-Table -AutoSize
Get-CimInstance Win32_BIOS |
  Select-Object Manufacturer, SMBIOSBIOSVersion, ReleaseDate, SerialNumber |
  Format-List
Get-CimInstance Win32_BaseBoard |
  Select-Object Manufacturer, Product, SerialNumber, Version |
  Format-List
```

Guardar:

```powershell
Get-CimInstance Win32_Processor |
  Select-Object Name, NumberOfCores, NumberOfLogicalProcessors, MaxClockSpeed |
  Out-File .\02-cpu.txt -Encoding UTF8
Get-CimInstance Win32_PhysicalMemory |
  Select-Object BankLabel, DeviceLocator, Capacity, Speed, ConfiguredClockSpeed,
                Manufacturer, PartNumber |
  Out-File .\03-memoria.txt -Encoding UTF8
Get-CimInstance Win32_BIOS |
  Select-Object Manufacturer, SMBIOSBIOSVersion, ReleaseDate, SerialNumber |
  Out-File .\04-bios.txt -Encoding UTF8
```

**Resultado esperado:** los datos coinciden con las etiquetas del equipo. Si la memoria instalada no coincide con la reportada, anotar la diferencia.

### Paso 3. Revisar almacenamiento y volumen

```powershell
Get-PhysicalDisk |
  Select-Object DeviceId, FriendlyName, MediaType, HealthStatus,
                OperationalStatus, Size |
  Format-Table -AutoSize
Get-PhysicalDisk | Get-StorageReliabilityCounter |
  Select-Object DeviceId, Wear, Temperature, PowerOnHours,
                ReadErrorsUncorrected, WriteErrorsUncorrected |
  Format-Table -AutoSize
Get-Disk |
  Select-Object Number, FriendlyName, PartitionStyle, HealthStatus, OperationalStatus
Get-Volume |
  Select-Object DriveLetter, FileSystemLabel, HealthStatus, SizeRemaining, Size
```

Guardar:

```powershell
Get-PhysicalDisk |
  Select-Object DeviceId, FriendlyName, MediaType, HealthStatus,
                OperationalStatus, Size |
  Out-File .\05-discos.txt -Encoding UTF8
Get-PhysicalDisk | Get-StorageReliabilityCounter |
  Select-Object DeviceId, Wear, Temperature, PowerOnHours,
                ReadErrorsUncorrected, WriteErrorsUncorrected |
  Out-File .\06-smart.txt -Encoding UTF8
Get-Volume | Out-File .\07-volumenes.txt -Encoding UTF8
```

**Resultado esperado:** `HealthStatus` y `OperationalStatus` en estado saludable. Cualquier advertencia se registra y se respalda antes de continuar.

### Paso 4. Revisar eventos del sistema

```powershell
Get-WinEvent -FilterHashtable @{
  LogName = 'System'
  Id = 41, 6008, 1001, 18
  StartTime = (Get-Date).AddDays(-30)
} -ErrorAction SilentlyContinue |
  Select-Object TimeCreated, Id, ProviderName, LevelDisplayName, Message |
  Format-List | Out-File .\08-eventos-energia.txt -Encoding UTF8
```

```powershell
Get-WinEvent -FilterHashtable @{
  LogName = 'System'
  Id = 7, 11, 51, 55, 98, 130, 153
  StartTime = (Get-Date).AddDays(-30)
} -ErrorAction SilentlyContinue |
  Select-Object TimeCreated, Id, ProviderName, Message |
  Format-List | Out-File .\09-eventos-disco.txt -Encoding UTF8
```

**Resultado esperado:** puede haber eventos antiguos; se correlacionan con los síntomas. Un evento 41 reciente indica apagado o reinicio inesperado. Los eventos de disco con errores no corregidos son una señal de alerta.

### Paso 5. Medir el rendimiento de referencia

```powershell
Get-Counter '\Processor(_Total)\% Processor Time' -SampleInterval 1 -MaxSamples 10 |
  Select-Object -ExpandProperty CounterSamples |
  Select-Object CookedValue |
  Out-File .\10-cpu-baseline.txt -Encoding UTF8
Get-CimInstance Win32_OperatingSystem |
  Select-Object LastBootUpTime, TotalVisibleMemorySize, FreePhysicalMemory |
  Format-List
```

Si Windows está en español, los nombres de los contadores están localizados. Ejecutar `Get-Counter -ListSet *` para identificar el conjunto `Procesador` y ajustar la ruta de la medición. La ruta en inglés funciona en instalaciones en inglés.

**Resultado esperado:** una línea base de uso de CPU en reposo. No se debe comparar con cargas de otros equipos sin contexto.

### Paso 6. Abrir el equipo y limpiar

Con el equipo apagado y desconectado:

1. Retirar la tapa lateral o inferior según el manual.
2. Fotografiar el interior antes de tocar nada.
3. Sujetar los ventiladores y retirar el polvo con aire en ráfagas cortas.
4. Limpiar filtros, rejillas y aletas con brocha.
5. Revisar que no haya cables pelados, capacitores inflados ni líquidos.
6. Revisar que los módulos de memoria estén bien asentados.
7. Revisar los conectores de alimentación y datos.
8. No retirar el disipador todavía si no se va a cambiar la pasta.

**Resultado esperado:** menos polvo, ventiladores que giran libremente y ningún daño visible. Si se detecta un daño, detenerse y documentar.

### Paso 7. Probar la memoria

Ejecutar la herramienta de Windows:

```powershell
mdsched.exe
```

Seleccionar "Reiniciar ahora y buscar problemas". El equipo se reiniciará y ejecutará la prueba. Al volver a Windows, consultar el resultado:

```powershell
Get-WinEvent -LogName System -ProviderName 'Microsoft-Windows-MemoryDiagnostics-Results' -MaxEvents 5 |
  Select-Object TimeCreated, Id, LevelDisplayName, Message |
  Format-List | Out-File .\11-ram-windows.txt -Encoding UTF8
```

**Resultado esperado:** ausencia de errores. Si hay errores, probar un módulo a la vez, cambiar de ranura y repetir. Si se dispone de MemTest86, ejecutar al menos cuatro pasadas y guardar una captura.

### Paso 8. Probar el almacenamiento

```powershell
chkdsk C: /scan
sfc /scannow
```

`chkdsk /scan` revisa el sistema de archivos en línea. `sfc /scannow` verifica archivos protegidos de Windows. Ambos requieren PowerShell como administrador. Guardar la salida:

```powershell
chkdsk C: /scan | Tee-Object .\12-chkdsk.txt
sfc /scannow | Tee-Object .\13-sfc.txt
```

**Resultado esperado:** sin errores graves. Si `chkdsk` solicita programar una reparación, no ejecutarla sin respaldo y sin autorización.

### Paso 9. Verificar la fuente

Con el equipo apagado y desconectado:

1. Conectar el probador de fuente al conector de 24 pines.
2. Conectar el equipo a la corriente y encender la fuente con el probador, si el modelo lo permite.
3. Registrar +12 V, +5 V, +3,3 V y +5VSB.
4. Repetir con los conectores EPS y PCIe si el probador lo permite.
5. Comparar con las tolerancias ATX.
6. No abrir la fuente ni tocar componentes internos.

| Riel | Mínimo | Esperado | Máximo | Lectura obtenida |
|---|---|---|---|---|
| +12 V | 11,40 V | 12,00 V | 12,60 V | |
| +5 V | 4,75 V | 5,00 V | 5,25 V | |
| +3,3 V | 3,14 V | 3,30 V | 3,47 V | |
| +5VSB | 4,75 V | 5,00 V | 5,25 V | |

Guardar la tabla en `14-fuente.csv`. Si algún valor está fuera de rango o es inestable, reemplazar la fuente por una compatible y certificada.

**Resultado esperado:** todos los rieles dentro de tolerancia. Un probador básico no simula carga alta; si el equipo se reinicia bajo carga, probar con una fuente conocida.

### Paso 10. Cambiar la pasta térmica

1. Retirar el disipador según el manual, aflojando en cruz.
2. Limpiar la CPU y la base del disipador con alcohol isopropílico y paño sin pelusa.
3. Revisar que no queden restos en los pines ni en los contactos.
4. Aplicar una cantidad pequeña de pasta en el centro de la CPU o el patrón recomendado.
5. Asentar el disipador y apretar en cruz hasta que quede firme.
6. Conectar el ventilador al header correcto.
7. Encender y verificar que el ventilador gire.

**Resultado esperado:** temperatura en reposo estable y temperatura bajo carga menor que antes. Si la temperatura no mejora, revisar el montaje, la cantidad de pasta y el flujo de aire.

### Paso 11. Armar y verificar POST

1. Revisar que no haya tornillos sueltos ni cables atrapados.
2. Conectar 24 pines, EPS, PCIe, SATA y front panel.
3. Ordenar los cables para no bloquear el flujo de aire.
4. Encender sin cerrar la tapa y verificar POST, imagen y detección de discos.
5. Entrar a la BIOS/UEFI y revisar versión, orden de arranque, Secure Boot y TPM.
6. Guardar cambios solo si son necesarios.
7. Apagar, cerrar el gabinete y encender de nuevo.

```powershell
Get-CimInstance Win32_BIOS | Select-Object SMBIOSBIOSVersion, ReleaseDate
Confirm-SecureBootUEFI
Get-Tpm | Select-Object TpmPresent, TpmReady, TpmEnabled
Get-PnpDevice | Where-Object Status -ne 'OK' |
  Select-Object Class, FriendlyName, Status, Problem
```

**Resultado esperado:** POST sin errores, Windows inicia, Secure Boot y TPM en estado esperado, y ningún dispositivo con problema.

### Paso 12. Prueba de estabilidad y temperaturas

Ejecutar una carga moderada durante 15 a 30 minutos. Se puede usar una herramienta de diagnóstico del fabricante o una prueba de CPU estable. Monitorear temperatura con HWiNFO o la utilidad del fabricante y registrar los valores.

```powershell
Get-Counter '\Processor(_Total)\% Processor Time' -SampleInterval 2 -MaxSamples 15 |
  Select-Object -ExpandProperty CounterSamples |
  Select-Object CookedValue |
  Out-File .\15-carga-cpu.txt -Encoding UTF8
Get-WinEvent -FilterHashtable @{
  LogName = 'System'
  Id = 41, 6008, 1001, 18
  StartTime = (Get-Date).AddMinutes(-45)
} -ErrorAction SilentlyContinue |
  Select-Object TimeCreated, Id, ProviderName, Message |
  Out-File .\16-eventos-post-prueba.txt -Encoding UTF8
```

**Resultado esperado:** sin reinicios, sin eventos nuevos de energía y temperaturas dentro del rango del fabricante. Si el equipo se apaga, detener la prueba y volver al diagnóstico.

### Paso 13. Documentar y entregar

Crear `informe-lab02.md` con:

1. Datos del equipo y del usuario.
2. Síntomas reportados.
3. Inventario inicial.
4. Hallazgos de SMART y eventos.
5. Resultado de la prueba de RAM.
6. Voltajes de la fuente.
7. Temperaturas antes y después.
8. Limpieza y pasta térmica realizada.
9. Piezas reemplazadas, si hubo.
10. Pruebas finales y conclusión.
11. Recomendaciones y próxima fecha de mantenimiento.
12. Firma del técnico y conformidad del usuario.

## Resultados esperados y criterios de verificación

| Criterio | Evidencia | Peso |
|---|---|---|
| Inventario completo | Archivos `01` a `04` | 15 % |
| Diagnóstico de almacenamiento | `05`, `06`, `07`, `12` | 15 % |
| Prueba de memoria | `11` o captura de MemTest86 | 15 % |
| Verificación de fuente | `14-fuente.csv` con lecturas | 15 % |
| Limpieza y pasta documentadas | Fotos y registro | 15 % |
| Prueba final estable | `15` y `16` sin eventos críticos | 15 % |
| Informe claro y firmado | `informe-lab02.md` | 10 % |

Un entregable sin evidencia no se considera completo. Si el equipo no permite una prueba por falta de herramientas, se documenta la limitación y se realiza una prueba alternativa autorizada.

## Errores frecuentes y solución

| Error | Causa | Solución |
|---|---|---|
| El equipo no enciende tras el armado | Cable, RAM o front panel | Revisar 24 pines, EPS, RAM y botón |
| `mdsched.exe` no muestra resultados | No se reinició o no se buscó el registro correcto | Repetir y consultar el proveedor de eventos |
| `chkdsk` no termina | Disco dañado o volumen en uso | Programar y respaldar; no forzar |
| Fuente con lectura baja | Fuente agotada o probador sin carga | Probar con fuente conocida |
| Temperatura alta después de repastar | Montaje flojo o pasta insuficiente | Revisar montaje y cantidad |
| Ventilador ruidoso | Cable tocando aspas o rodamiento | Reubicar cable o reemplazar ventilador |
| `Confirm-SecureBootUEFI` falla | Arranque heredado o equipo no compatible | Revisar modo de BIOS y documentar |
| `Get-Tpm` deniega acceso | Falta ejecutar como administrador | Abrir PowerShell elevado |
| Se pierde un tornillo | Desorganización | Usar organizador y registrar faltantes |
| Batería inflada | Falla de celda | Detener, aislar y derivar |

## Entregables

- `01-contexto.txt`.
- `02-cpu.txt`.
- `03-memoria.txt`.
- `04-bios.txt`.
- `05-discos.txt`.
- `06-smart.txt`.
- `07-volumenes.txt`.
- `08-eventos-energia.txt`.
- `09-eventos-disco.txt`.
- `10-cpu-baseline.txt`.
- `11-ram-windows.txt` o captura de MemTest86.
- `12-chkdsk.txt`.
- `13-sfc.txt`.
- `14-fuente.csv`.
- `15-carga-cpu.txt`.
- `16-eventos-post-prueba.txt`.
- `informe-lab02.md`.
- Fotos antes y después, sin datos sensibles.
- Acta de mantenimiento firmada.

Los archivos deben estar en `C:\SoporteTI\Lab02` y adjuntarse al portafolio. No incluir contraseñas, claves de BitLocker ni datos personales.

## Limpieza del entorno y consideraciones de seguridad

1. Apagar el equipo y desconectar la energía.
2. Retirar la pulsera y el mat, y guardarlos en su funda.
3. Guardar herramientas y tornillos sobrantes.
4. Limpiar el banco de trabajo y ventilar el área.
5. Recolectar residuos de pasta, paños y aire comprimido según el protocolo local.
6. Si se reemplazó un disco, sanitizarlo antes de reciclarlo o conservarlo como respaldo temporal.
7. Restaurar la configuración de BIOS modificada, si corresponde.
8. Verificar que el equipo queda operativo y conectado a la red correcta.
9. Actualizar el inventario y la ficha de mantenimiento.
10. Entregar el equipo al usuario con acta y explicación de hallazgos.

No se debe dejar el equipo abierto, encendido y sin supervisión. Tampoco se deben probar componentes con el equipo conectado a la corriente, salvo las mediciones externas autorizadas.

## Preguntas de cierre

1. ¿Qué evidencia confirmó o descartó la falla de memoria?
2. ¿Qué habrías hecho si la fuente mostraba +12 V bajo carga?
3. ¿Qué diferencia hay entre limpiar y cambiar pasta térmica?
4. ¿Qué riesgo tiene no respaldar antes de una prueba de disco?
5. ¿Qué dato del informe permite decidir el reemplazo del equipo?
