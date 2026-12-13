# Lección 3 — Diagnóstico de hardware, POST y pruebas

## Introducción y objetivos

El diagnóstico de hardware es un proceso de eliminación, no una lotería de repuestos. Un equipo que no enciende puede tener un cable desconectado, una fuente agotada, una memoria mal asentada o una placa dañada. Cambiar piezas sin ordenar las hipótesis cuesta dinero, introduce nuevas variables y puede destruir evidencia.

Al terminar la lección, el estudiante podrá:

- Aplicar un método de diagnóstico reproducible y seguro.
- Explicar el POST, los códigos de pitidos, las luces de depuración y su dependencia del fabricante.
- Diagnosticar problemas de encendido, imagen, memoria, almacenamiento, fuente, GPU y temperatura.
- Ejecutar pruebas de RAM con `mdsched.exe` y MemTest86.
- Revisar SMART, eventos de disco y errores del sistema de archivos.
- Verificar una fuente con probador y descartar fallas de alimentación.
- Documentar síntomas, pruebas, conclusiones y recomendaciones.

## Método de diagnóstico

1. **Seguridad:** desconectar energía, evaluar batería, usar ESD y no abrir fuentes.
2. **Entrevista:** qué pasó antes, si hubo olor, ruido, golpe, actualización o corte de energía.
3. **Observación:** luces, ventiladores, pantalla, pitidos, olor, temperatura y cables.
4. **Alcance:** un equipo, varios, una toma eléctrica, una aplicación o toda la sede.
5. **Hipótesis ordenadas:** de la causa más probable y menos invasiva a la más costosa.
6. **Prueba controlada:** una variable a la vez, con registro del resultado.
7. **Conclusión:** causa confirmada o siguiente prueba necesaria.
8. **Verificación:** POST, arranque, prueba de carga y confirmación del usuario.
9. **Documentación:** evidencia, piezas, números de serie y recomendación.

```mermaid
flowchart TD
  A[Reporte de falla] --> B{¿Enciende?}
  B -->|No| C[Revisar toma, cable, botón, fuente y placa]
  C --> D{¿Hay standby o ventiladores?}
  D -->|No| E[Fuente o alimentación]
  D -->|Sí| F[Botón, placa o cortocircuito]
  B -->|Sí| G{¿Hay imagen?}
  G -->|No| H[RAM, GPU, monitor, cable, POST]
  G -->|Sí| I{¿Completa POST y arranca?}
  I -->|No| J[Pitidos, LEDs, RAM, CPU, placa]
  I -->|Sí| K{¿Es estable?}
  K -->|No| L[RAM, fuente, temperatura, disco]
  K -->|Sí| M[Probar aplicación y documentar]
  E --> N[Medir con probador o fuente conocida]
  H --> O[Reseat y prueba mínima]
  J --> O
  L --> P[Pruebas específicas y eventos]
  N --> Q[Conclusión y reemplazo]
  O --> Q
  P --> Q
  M --> Q
```

## POST y códigos de encendido

El **POST (Power-On Self-Test)** es la autoprueba que ejecuta el firmware al encender. Verifica CPU, memoria, video, almacenamiento y periféricos antes de cargar el sistema operativo.

Secuencia simplificada:

1. La fuente entrega voltaje de espera y recibe la señal de encendido.
2. La CPU se inicializa y ejecuta el firmware desde la placa.
3. Se entrena y verifica la memoria.
4. Se inicializa la GPU y se muestra imagen.
5. Se detectan discos y dispositivos de arranque.
6. Se carga el gestor de arranque y el sistema operativo.

### Pitidos

Los códigos de pitidos **no son universales**. Dependen del fabricante de BIOS/UEFI, del modelo de placa y de la configuración. Un mismo patrón puede significar memoria en una placa y video en otra.

| Patrón observado | Interpretación general posible | Acción |
|---|---|---|
| Sin pitido y sin ventiladores | Sin alimentación | Revisar toma, cable y fuente |
| Un pitido corto | POST normal en muchos equipos | Verificar imagen |
| Pitidos cortos repetidos | Memoria | Reseat y probar módulo por módulo |
| Un pitido largo y dos cortos | Video en algunos BIOS clásicos | Revisar GPU, cable y monitor |
| Pitido continuo | Sobrecalentamiento o alimentación | Apagar y revisar |
| Pitidos con imagen | Advertencia de configuración | Revisar mensaje en pantalla |

La fuente de verdad es el manual de la placa o del equipo. Se debe anotar el patrón exacto, la marca y el modelo antes de concluir.

### Luces de depuración y códigos Q

Muchas placas modernas incluyen LEDs etiquetados **CPU**, **DRAM**, **VGA** y **BOOT**. El LED encendido indica el componente donde se detuvo la inicialización, no necesariamente el componente dañado. Un LED DRAM puede indicar memoria incompatible, mal asentada o un problema del controlador de memoria en la CPU.

Las placas de gama alta pueden mostrar un código hexadecimal de dos dígitos. El significado está en el manual de la placa. No se debe interpretar un código sin consultar la tabla del fabricante.

## Diagnóstico de encendido

### No enciende

1. Verificar que la toma tenga energía con un probador o un dispositivo conocido.
2. Revisar el cable de alimentación y el interruptor trasero de la fuente.
3. Confirmar que el botón del gabinete esté conectado al header correcto.
4. Revisar el conector de 24 pines y el EPS de CPU.
5. Observar si hay LED de standby en la placa.
6. Medir la fuente con un probador o sustituirla por una compatible y conocida.
7. Si hay standby pero no enciende, revisar el botón, la placa y posibles cortocircuitos.
8. Probar una configuración mínima fuera del gabinete, con precaución.

No se debe hacer puente en los pines de la fuente con un clip para "probarla" si no se tiene formación y protección. Un probador de fuente o una fuente conocida es más seguro.

### Enciende pero no da imagen

1. Confirmar que el monitor esté encendido y en la entrada correcta.
2. Probar otro cable y otro monitor.
3. Revisar el LED VGA de la placa.
4. Reseat la GPU y sus conectores de alimentación.
5. Si la CPU tiene gráficos integrados, retirar la GPU y conectar el monitor a la placa.
6. Probar la GPU en otro equipo compatible.
7. Revisar la memoria y el POST.

### Se reinicia o apaga solo

- **Temperatura:** revisar ventiladores, polvo, pasta térmica y sensores.
- **Fuente:** calcular consumo, probar con fuente conocida, revisar conectores.
- **RAM:** ejecutar prueba de memoria.
- **Disco:** revisar SMART y eventos.
- **Software:** controladores, actualizaciones y errores de BugCheck.
- **Eléctrico:** cortes, UPS, toma o cableado.

Los eventos 41 (Kernel-Power), 6008 (apagado inesperado), 1001 (BugCheck) y 18 (WHEA) ayudan a orientar. No prueban la causa por sí solos.

```powershell
Get-WinEvent -FilterHashtable @{
  LogName = 'System'
  Id = 41, 6008, 1001, 18
  StartTime = (Get-Date).AddDays(-14)
} -ErrorAction SilentlyContinue |
  Select-Object TimeCreated, Id, ProviderName, LevelDisplayName, Message |
  Format-List
```

## Pruebas de memoria

### Windows Memory Diagnostic

Ejecutar `mdsched.exe` desde una ventana Ejecutar o PowerShell:

```powershell
mdsched.exe
```

La herramienta ofrece reiniciar ahora y buscar problemas o programar la prueba para el próximo arranque. Al finalizar, el resultado se consulta en el Visor de eventos, en el registro Sistema, con el proveedor `Microsoft-Windows-MemoryDiagnostics-Results`.

```powershell
Get-WinEvent -LogName System -ProviderName 'Microsoft-Windows-MemoryDiagnostics-Results' -MaxEvents 5 |
  Select-Object TimeCreated, Id, LevelDisplayName, Message |
  Format-List
```

Un resultado sin errores es una evidencia, no una garantía absoluta. La prueba puede no detectar fallas intermitentes o incompatibilidades de frecuencia.

### MemTest86

MemTest86 es una herramienta de arranque que prueba la memoria fuera de Windows. Se descarga del sitio oficial, se crea un medio USB de arranque y se ejecutan al menos cuatro pasadas completas. Cualquier error es motivo para probar módulo por módulo, ranura por ranura y desactivar perfiles XMP/EXPO.

Buenas prácticas:

- Probar un módulo a la vez.
- Probar cada ranura.
- Limpiar contactos con cuidado y reseat.
- Verificar la lista de compatibilidad de la placa.
- No mezclar módulos de distintas velocidades si se busca estabilidad.
- Reemplazar el módulo defectuoso, no solo bajar la frecuencia.

## Diagnóstico de almacenamiento

```powershell
Get-PhysicalDisk |
  Select-Object DeviceId, FriendlyName, MediaType, HealthStatus,
                OperationalStatus, Size
Get-PhysicalDisk | Get-StorageReliabilityCounter |
  Select-Object DeviceId, Wear, Temperature, PowerOnHours,
                ReadErrorsUncorrected, WriteErrorsUncorrected
Get-Disk | Select-Object Number, FriendlyName, PartitionStyle, HealthStatus, OperationalStatus
Get-Volume | Select-Object DriveLetter, FileSystemLabel, HealthStatus, SizeRemaining, Size
```

- `HealthStatus` distinto de `Healthy` exige respaldo.
- `OperationalStatus` distinto de `OK` puede indicar degradación.
- `ReadErrorsUncorrected` mayor que cero es una señal de alerta.
- `PowerOnHours` ayuda a evaluar antigüedad, no a predecir la falla.

Eventos útiles del registro Sistema:

| ID | Origen típico | Significado general |
|---|---|---|
| 7 | Disk | Bloque defectuoso |
| 11 | Disk | Error del controlador |
| 51 | Disk | Error de paginación |
| 153 | Disk | Operación de E/S reintentada |
| 55 | Ntfs | Metadatos corruptos |
| 98 | Ntfs | Error de E/S |
| 130 | Ntfs | Error de escritura |

```powershell
Get-WinEvent -FilterHashtable @{
  LogName = 'System'
  Id = 7, 11, 51, 55, 98, 130, 153
  StartTime = (Get-Date).AddDays(-30)
} -ErrorAction SilentlyContinue |
  Select-Object TimeCreated, Id, ProviderName, Message |
  Format-List
```

### chkdsk, sfc y DISM

```powershell
chkdsk C: /scan
```

`/scan` ejecuta una exploración en línea sin desmontar el volumen. Para reparar, `chkdsk C: /f` puede requerir reinicio y acceso exclusivo. `/r` busca sectores defectuosos y puede tardar horas. No se ejecuta en producción sin ventana y respaldo.

```powershell
sfc /scannow
DISM /Online /Cleanup-Image /RestoreHealth
```

`sfc` verifica archivos protegidos del sistema; `DISM` repara la imagen de Windows. Se ejecutan como administrador. No reparan un disco con falla física; si el disco está dañado, primero se respalda y se reemplaza.

## Diagnóstico de fuente

La fuente no se abre. Se prueba de forma externa:

1. Verificar que la toma entregue voltaje.
2. Revisar el cable y el interruptor.
3. Usar un probador de fuente en el conector de 24 pines y en los conectores EPS/PCIe.
4. Comparar voltajes con tolerancias ATX.
5. Revisar el voltaje de standby +5VSB.
6. Sustituir por una fuente compatible y conocida para confirmar.
7. Medir consumo y verificar que la potencia sea suficiente.

| Riel | Tolerancia ATX orientativa | Lectura esperada |
|---|---|---|
| +12 V | ±5 % | 11,40 a 12,60 V |
| +5 V | ±5 % | 4,75 a 5,25 V |
| +3,3 V | ±5 % | 3,14 a 3,47 V |
| +5VSB | ±5 % | 4,75 a 5,25 V |
| -12 V | ±10 % | -10,8 a -13,2 V |

Las lecturas deben hacerse con el equipo en carga y con instrumentos adecuados. Un valor fuera de tolerancia o inestable es motivo de reemplazo. Un probador básico no simula la carga real; una fuente puede fallar solo bajo demanda alta.

### Batería de laptop

```powershell
powercfg /batteryreport /output C:\SoporteTI\reporte-bateria.html
Get-CimInstance Win32_Battery |
  Select-Object Name, BatteryStatus, EstimatedChargeRemaining, DesignVoltage
```

El reporte compara capacidad de diseño con capacidad completa y muestra ciclos. Una batería con desgaste alto, inflada o que se apaga sin aviso debe reemplazarse. Una batería inflada se manipula con guantes, se aísla y se entrega a un punto de reciclaje autorizado; no se perfora ni se carga.

## Diagnóstico de GPU, CPU y placa

### GPU

- Revisar que el monitor esté conectado a la salida correcta (GPU dedicada o placa).
- Probar otro cable y otro monitor.
- Reseat la GPU y verificar los conectores PCIe.
- Probar la GPU en otro equipo compatible.
- Revisar el LED VGA y el código POST.
- Actualizar el controlador desde el fabricante, no desde un repositorio genérico.
- Revisar artefactos, pantalla negra, ventiladores al máximo y temperatura.

```powershell
Get-CimInstance Win32_VideoController |
  Select-Object Name, DriverVersion, DriverDate, Status,
                CurrentHorizontalResolution, CurrentVerticalResolution
Get-PnpDevice -Class Display |
  Select-Object FriendlyName, Status, Problem, InstanceId
```

### CPU

- Revisar el LED CPU y la temperatura.
- Confirmar que el disipador esté montado y que el ventilador gire.
- No tocar los pines del socket; un pin doblado puede inutilizar la placa.
- Revisar errores WHEA y BugCheck.
- Probar con una configuración mínima.
- Una CPU es raramente la primera sospecha; antes se descartan fuente, memoria y placa.

### Placa madre

- Inspeccionar capacitores inflados, quemaduras, olor y conectores flojos.
- Revisar la batería CMOS y la configuración.
- Limpiar CMOS solo con el procedimiento del fabricante.
- Probar la placa fuera del gabinete con un mínimo de componentes.
- Revisar el manual para los LEDs y el código de error.
- Actualizar BIOS solo si el fabricante lo indica y con energía estable.

## Diagnóstico de periféricos y controladores

```powershell
Get-PnpDevice | Where-Object Status -ne 'OK' |
  Select-Object Class, FriendlyName, Status, Problem
pnputil /enum-devices /problem
```

`Get-PnpDevice` muestra dispositivos y su estado. `pnputil /enum-devices /problem` lista los dispositivos con problemas en Windows 11. Un código de error en el Administrador de dispositivos orienta la búsqueda, pero no reemplaza la prueba física del puerto y del cable.

Para un periférico:

1. Probar otro puerto.
2. Probar otro cable.
3. Probar el dispositivo en otro equipo.
4. Revisar el controlador y la versión.
5. Desinstalar y volver a detectar si es seguro.
6. Revisar la configuración de energía USB.
7. Documentar el resultado.

## Casos de uso empresariales

**Caso A: equipo no enciende.** `WS-LIM-041` no muestra luces ni ventiladores. Se verifica la toma, el cable y el interruptor. El LED de standby de la placa no enciende. El probador de fuente no muestra +5VSB. Se sustituye la fuente por una certificada y el equipo enciende. Se revisa el consumo y se confirma que la fuente anterior estaba subdimensionada.

**Caso B: enciende sin imagen.** `WS-AQP-008` enciende, ventiladores giran, LED VGA encendido. Se prueba otro cable HDMI, otro monitor y se reseat la GPU. No hay imagen. Se retira la GPU y se conecta el monitor a la salida integrada; hay imagen. Se confirma falla de la GPU y se tramita garantía.

**Caso C: reinicios aleatorios.** Una estación de diseño se reinicia al renderizar. Los eventos muestran 41 y 18. Las temperaturas son normales. La prueba de RAM pasa. Con una fuente conocida de mayor capacidad, el problema desaparece. Se reemplaza la fuente y se documenta.

**Caso D: laptop con batería inflada.** El usuario reporta que la carcasa se separa y el touchpad se levanta. Se apaga, se desconecta y se aísla la batería. No se intenta cargar. Se deriva al servicio autorizado y se informa el riesgo.

## Buenas prácticas y seguridad

- Desconectar energía y descargar antes de manipular componentes.
- Usar pulsera antiestática y superficie adecuada.
- No abrir fuentes ni monitores.
- No probar con líquidos, herramientas conductoras ni manos húmedas.
- Usar un probador de fuente; evitar el puente con clip.
- Respaldar antes de cualquier prueba que escriba datos.
- Cambiar una variable a la vez.
- Documentar cada prueba y su resultado.
- No dejar un equipo abierto ni encendido sin supervisión.
- Gestionar baterías infladas según el protocolo de residuos peligrosos.
- Verificar la garantía antes de abrir un equipo sellado.
- Informar al usuario del riesgo y del tiempo estimado.

## Errores que debe evitar un profesional

- Cambiar la fuente, la RAM y el disco al mismo tiempo.
- Interpretar un pitido sin consultar el manual.
- Suponer que un LED DRAM significa que la RAM está dañada.
- Probar una fuente abriéndola.
- Usar una fuente de menor potencia que la recomendada.
- Ignorar una advertencia SMART.
- Ejecutar `chkdsk /r` en producción sin ventana.
- Actualizar BIOS sin UPS ni respaldo.
- Tocar los pines del socket.
- Descartar una batería inflada en la basura común.
- Cerrar el caso sin prueba de estabilidad.

## Ejemplo práctico guiado

**Situación:** `WS-LIM-052` enciende, pero se apaga a los pocos minutos y a veces muestra pantalla azul. El usuario trabaja con planillas grandes.

**Paso 1. Entrevista.** Ocurre desde hace una semana, después de mover el equipo a un nuevo escritorio. No hay olor ni ruido. El equipo está conectado a una regleta compartida con una impresora y un calentador.

**Paso 2. Seguridad y observación.** Se apaga, se desconecta y se inspecciona. Hay polvo en el disipador y el ventilador gira con dificultad. La regleta está sobrecargada.

**Paso 3. Temperatura.** Se limpia el polvo, se conecta el equipo a una toma directa con UPS y se mide la temperatura. En reposo está en 55 °C; bajo carga llega a 96 °C y se apaga.

**Paso 4. Pruebas.** Se ejecuta `mdsched.exe`: sin errores. SMART del disco: saludable. La fuente se prueba con un probador y luego con una fuente conocida; no hay reinicios con la fuente nueva. La temperatura sigue alta, así que se cambia la pasta térmica y se revisa el montaje del disipador.

**Paso 5. Resultado.** La temperatura bajo carga baja a 78 °C. El equipo funciona 30 minutos con prueba de carga sin apagarse. Se documenta la limpieza, la pasta, la fuente y la prueba de RAM.

**Paso 6. Prevención.** Se recomienda limpieza semestral, UPS, no compartir la regleta con equipos de alto consumo y monitoreo de temperatura.

## Preguntas de repaso conceptual

1. ¿Qué es el POST y qué componentes verifica?
2. ¿Por qué los códigos de pitidos no son universales?
3. ¿Qué indica un LED DRAM encendido y qué no indica?
4. ¿Cómo se ejecuta una prueba de memoria en Windows y dónde se ve el resultado?
5. ¿Qué diferencia hay entre `chkdsk /scan` y `chkdsk /f`?
6. ¿Qué eventos de disco justifican un respaldo inmediato?
7. ¿Cómo se prueba una fuente sin abrirla?
8. ¿Por qué no se debe cambiar varias piezas a la vez?
9. ¿Qué señales indican una batería de laptop inflada?
10. ¿Qué evidencia demuestra que el equipo quedó estable?

## Referencias

- [Windows Memory Diagnostic tool guide](https://learn.microsoft.com/en-us/training/modules/troubleshoot-physical-failures-windows-clients/5-diagnose-memory-problems) — Microsoft Learn. Consultado: 2026-12-11.
- [MemTest86](https://www.memtest86.com/) — PassMark Software. Consultado: 2026-12-11.
- [chkdsk](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/chkdsk) — Microsoft Learn. Consultado: 2026-12-11.
- [DISM Operating System Package Servicing Command-Line Options](https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/dism-operating-system-package-servicing-command-line-options) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-PhysicalDisk](https://learn.microsoft.com/en-us/powershell/module/storage/get-physicaldisk) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-StorageReliabilityCounter](https://learn.microsoft.com/en-us/powershell/module/storage/get-storagereliabilitycounter) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-PnpDevice](https://learn.microsoft.com/en-us/powershell/module/pnpdevice/get-pnpdevice) — Microsoft Learn. Consultado: 2026-12-11.
- [pnputil](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/pnputil) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-WinEvent](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.diagnostics/get-winevent) — Microsoft Learn. Consultado: 2026-12-11.
- [powercfg battery report](https://learn.microsoft.com/en-us/windows-hardware/design/device-experiences/powercfg-command-line-options) — Microsoft Learn. Consultado: 2026-12-11.
- [HWiNFO](https://www.hwinfo.com/) — HWiNFO. Consultado: 2026-12-11.
- [CrystalDiskInfo](https://crystalmark.info/en/software/crystaldiskinfo/) — CrystalMark. Consultado: 2026-12-11.
