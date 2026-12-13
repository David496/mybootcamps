# Lección 1 — Arquitectura de computadoras y componentes

## Introducción y objetivos

Una computadora empresarial es un sistema de componentes que se comunican mediante buses, se alimentan de una fuente y se refrigeran dentro de un gabinete. Comprender esa arquitectura permite diagnosticar con lógica, elegir reemplazos compatibles y explicar al usuario por qué una actualización mejora el rendimiento o por qué no lo hará.

Al terminar la lección, el estudiante podrá:

- Describir la arquitectura básica de una computadora y el flujo de datos entre CPU, memoria y almacenamiento.
- Explicar núcleos, hilos, frecuencia, caché y consumo en procesadores Intel y AMD.
- Identificar sockets, chipsets y factores de forma de placa madre.
- Diferenciar DDR4 y DDR5, canales, frecuencia y compatibilidad.
- Distinguir GPU integrada y dedicada, y reconocer interfaces de expansión.
- Inventariar un equipo con PowerShell y verificar compatibilidad antes de una compra.
- Especificar una estación de trabajo para un caso real de Andes Soluciones.

## Definición y explicación conceptual

### Arquitectura básica

Una computadora personal moderna sigue el modelo de **von Neumann**: instrucciones y datos comparten memoria, y la CPU los procesa secuencialmente con apoyo de jerarquías de caché y controladores.

| Componente | Función | Ejemplo |
|---|---|---|
| CPU | Ejecuta instrucciones y coordina el sistema | Intel Core i7, AMD Ryzen 7 |
| Placa madre | Interconecta y alimenta los componentes | Placa ATX con chipset B760 |
| RAM | Almacena datos y programas en uso | 2 × 16 GB DDR5-5600 |
| Almacenamiento | Conserva datos de forma persistente | SSD NVMe de 1 TB |
| GPU | Procesa gráficos y cálculo paralelo | Integrada Intel Iris Xe o dedicada RTX |
| Fuente | Convierte AC en DC y distribuye energía | 750 W 80 PLUS Gold |
| Refrigeración | Disipa el calor de CPU, GPU y gabinete | Disipador por aire o AIO |
| Gabinete | Aloja, protege y ordena el flujo de aire | Mid tower ATX |
| Periféricos | Entrada, salida y comunicación | Monitor, teclado, impresora, webcam |

El **bus** es el conjunto de canales que transporta datos, direcciones y control. En la práctica, la comunicación se realiza mediante PCI Express (PCIe), DMI, USB, SATA y enlaces de memoria. La CPU tiene lanes PCIe y un controlador de memoria integrado; el chipset expande puertos y funciones.

```mermaid
flowchart LR
  CPU[CPU] -->|DMI / PCIe| CHIP[Chipset]
  CPU -->|Memory bus| RAM[RAM]
  CPU -->|PCIe x16| GPU[GPU]
  CPU -->|PCIe x4| NVME[SSD NVMe]
  CHIP -->|SATA| HDD[HDD / SSD SATA]
  CHIP -->|USB| PER[Periféricos]
  CHIP -->|Ethernet| LAN[Red]
  PSU[Fuente] --> CPU
  PSU --> CHIP
  PSU --> GPU
  PSU --> STO[Almacenamiento]
```

### CPU: núcleos, hilos, frecuencia y caché

La **CPU (Central Processing Unit)** ejecuta instrucciones. Sus partes principales son la unidad de control, la unidad aritmético-lógica, los registros y la memoria caché. Los procesadores modernos integran varios núcleos, controlador de memoria, gráficos y lanes PCIe.

- **Núcleo:** unidad capaz de ejecutar un flujo de instrucciones. Más núcleos ayudan en cargas paralelas, virtualización y aplicaciones multihilo.
- **Hilo:** secuencia de ejecución. Intel usa Hyper-Threading y AMD usa SMT para exponer dos hilos por núcleo en muchos modelos. No todos los procesadores tienen la misma tecnología.
- **Frecuencia base:** velocidad garantizada en condiciones sostenidas.
- **Frecuencia turbo:** velocidad máxima en ráfagas, limitada por temperatura, consumo y número de núcleos activos.
- **Caché L1:** pequeña y rápida, por núcleo, para datos e instrucciones.
- **Caché L2:** mayor que L1, también por núcleo en diseños modernos.
- **Caché L3:** compartida entre núcleos; reduce la latencia al acceder a memoria principal.
- **TDP / consumo:** referencia térmica y eléctrica. El consumo real depende de la carga y del modo de energía. Intel y AMD publican valores como TDP, PBP o MTP; no son equivalentes exactos entre fabricantes.
- **IPC:** instrucciones por ciclo. Dos CPU con la misma frecuencia pueden rendir distinto por arquitectura, caché y eficiencia.

Un procesador de 8 núcleos y 16 hilos no es "16 núcleos". Los hilos mejoran el aprovechamiento de los núcleos, pero no duplican la capacidad física.

### Intel y AMD

| Característica | Intel | AMD |
|---|---|---|
| Líneas de consumo | Core i3/i5/i7/i9; Core Ultra | Ryzen 3/5/7/9 |
| Líneas profesionales | Xeon | Ryzen Threadripper / EPYC |
| Sockets recientes de consumo | LGA1700 (12.ª a 14.ª gen), LGA1851 (Core Ultra 200S) | AM4 (Ryzen 5000), AM5 (Ryzen 7000/9000) |
| Memoria en plataformas de consumo | DDR4 o DDR5 según placa y generación | DDR4 en AM4, DDR5 en AM5 |
| Gráficos integrados | Presentes en muchas familias, no en todas | Presentes en APU y en muchos Ryzen de escritorio |
| Overclocking | Según CPU y chipset | Según CPU y chipset |
| Enfoque empresarial | Xeon, vPro, gestión remota | EPYC, Ryzen Pro, gestión empresarial |

La compatibilidad no se decide por la marca del procesador, sino por **socket**, **chipset**, **versión de BIOS** y **tipo de memoria**. Un Ryzen 7000 no entra en una placa AM4; un Intel de 14.ª generación no entra en LGA1851.

### Placa madre y chipset

La **placa madre** es la base de interconexión. Incluye el socket, ranuras de memoria, ranuras PCIe, conectores de almacenamiento, puertos USB, Ethernet, audio, conectores de alimentación, VRM y BIOS/UEFI.

El **chipset** determina buena parte de las capacidades:

- Cantidad y velocidad de puertos USB.
- Lanes PCIe disponibles para tarjetas y almacenamiento.
- Soporte de overclocking y configuración de memoria.
- Puertos SATA y RAID.
- Gestión empresarial y funciones de seguridad.

| Plataforma | Chipsets de ejemplo | Uso típico |
|---|---|---|
| Intel LGA1700 | H610, B760, Z790 | Oficina, gaming, estaciones |
| Intel LGA1851 | B860, Z890 | Core Ultra de escritorio |
| AMD AM4 | A520, B550, X570 | Ryzen 5000 y anteriores |
| AMD AM5 | A620, B650, X670, B850, X870 | Ryzen 7000/9000 |

Los nombres y disponibles cambian con el tiempo. Antes de comprar, se consulta la lista de CPU soportadas y la versión mínima de BIOS en el sitio del fabricante de la placa.

### Factores de forma

| Factor | Dimensiones aproximadas | Uso |
|---|---|---|
| ATX | 305 × 244 mm | Estaciones y equipos ampliables |
| Micro-ATX | 244 × 244 mm | Equipos compactos con expansión moderada |
| Mini-ITX | 170 × 170 mm | Equipos pequeños, una ranura PCIe |
| E-ATX | Mayor que ATX | Placas de gama alta y estaciones |

El gabinete debe soportar el factor de forma, la longitud de la GPU, la altura del disipador y la cantidad de bahías. Una placa ATX no entra en un gabinete Mini-ITX.

### Memoria RAM

La **RAM (Random Access Memory)** es volátil: pierde contenido al apagarse. Almacena el sistema operativo, aplicaciones y datos en uso. Su rendimiento depende de generación, frecuencia, latencia y canales.

| Característica | DDR4 | DDR5 |
|---|---|---|
| Voltaje típico | 1,2 V | 1,1 V |
| Frecuencias comunes | 2133 a 3200 MT/s JEDEC; módulos XMP más altos | 4800 a 6400 MT/s y superiores |
| Canales por módulo | Un canal de 64 bits | Dos subcanales de 32 bits |
| PMIC | En la placa madre | Integrado en el módulo |
| ECC | Disponible en plataformas de servidor | ECC de extremo a extremo en servidores; DDR5 incluye ECC interno en el módulo |
| Compatibilidad | No entra en ranura DDR5 | No entra en ranura DDR4 |

**Canal dual** requiere dos módulos compatibles en las ranuras correctas, normalmente A2 y B2. La frecuencia efectiva se expresa en MT/s (megatransferencias por segundo), aunque muchas herramientas la llaman MHz. Un módulo DDR5-5600 transfiere 5600 MT/s.

**XMP (Extreme Memory Profile)** y **EXPO (Extended Profiles for Overclocking)** son perfiles de memoria que la placa puede habilitar. No son obligatorios y pueden afectar la estabilidad. En equipos empresariales se prioriza estabilidad y compatibilidad validada.

**ECC (Error Correcting Code)** detecta y corrige errores de un bit. Es habitual en servidores y estaciones de trabajo críticas. Una placa de consumo normalmente no admite módulos ECC registrados.

### Almacenamiento: vista general

| Tipo | Interfaz | Velocidad secuencial típica | Uso |
|---|---|---|---|
| HDD 7200 rpm | SATA | 100 a 200 MB/s | Respaldo, archivo, bajo costo por TB |
| SSD SATA | SATA 6 Gb/s | Hasta ~550 MB/s | Actualización de equipos antiguos |
| SSD NVMe PCIe 3.0 | M.2 PCIe | Hasta ~3500 MB/s | Equipos de oficina modernos |
| SSD NVMe PCIe 4.0 | M.2 PCIe | Hasta ~7000 MB/s | Estaciones y cargas exigentes |
| SSD NVMe PCIe 5.0 | M.2 PCIe | Hasta ~14000 MB/s teóricos | Gama alta, requiere disipación |

La velocidad secuencial no lo es todo: la latencia y las operaciones aleatorias afectan la sensación de rapidez. La lección 2 profundiza en interfaces, SMART y RAID.

### GPU integrada y dedicada

- **GPU integrada:** comparte memoria con el sistema, consume menos y basta para ofimática, navegación y video. Ejemplos: Intel UHD/Iris Xe, AMD Radeon integrada.
- **GPU dedicada:** tiene memoria propia (VRAM), mayor capacidad de cálculo y conectores de alimentación. Se usa para diseño, renderizado, video, IA y juegos.
- **PCIe x16:** ranura principal para GPU. La generación de PCIe afecta el ancho de banda, aunque una GPU de gama media puede no saturarla.
- **VRAM:** memoria de la GPU. Para diseños grandes, modelos 3D o video 4K se requieren más gigabytes y un ancho de banda adecuado.

Una GPU dedicada de alto consumo exige una fuente con conectores PCIe suficientes y un gabinete con ventilación. No se debe alimentar una GPU con adaptadores de dudosa calidad.

### Interfaces y puertos

| Interfaz | Velocidad teórica | Uso típico |
|---|---|---|
| USB 2.0 | 480 Mb/s | Teclado, mouse, impresora |
| USB 3.2 Gen 1 | 5 Gb/s | Discos externos, periféricos |
| USB 3.2 Gen 2 | 10 Gb/s | SSD externos, capturadoras |
| USB 3.2 Gen 2x2 | 20 Gb/s | Almacenamiento de alto rendimiento |
| USB4 | Hasta 40 Gb/s | Docks, pantallas, datos y energía |
| HDMI 2.1 | Hasta 48 Gb/s | Monitores y televisores |
| DisplayPort 1.4 | Hasta 32,4 Gb/s | Monitores de alta resolución |
| DisplayPort 2.1 | Hasta 80 Gb/s | Monitores de muy alta resolución |
| Ethernet 1 GbE | 1 Gb/s | Red de oficina |
| Ethernet 2.5 GbE | 2,5 Gb/s | Redes de alto rendimiento |
| Jack 3,5 mm | Analógico | Audio, micrófono, auriculares |

Los puertos USB comparten controladores y ancho de banda. Un dock con varias pantallas y discos puede saturar un puerto si no se distribuye la carga.

### Periféricos

Los periféricos se clasifican en entrada (teclado, mouse, escáner), salida (monitor, impresora) y entrada/salida (webcam con micrófono, auriculares USB). En una empresa se estandarizan modelos para facilitar controladores, repuestos y soporte. Un periférico sin controlador firmado puede provocar fallos difíciles de diagnosticar.

## Casos de uso empresariales

| Perfil | Requisitos | Configuración de ejemplo |
|---|---|---|
| Oficina y ventas | Ofimática, navegador, Teams, ERP | 4 a 6 núcleos, 16 GB DDR4/DDR5, SSD 512 GB, GPU integrada |
| Diseño gráfico | Photoshop, Illustrator, archivos grandes | 8 núcleos, 32 GB, SSD 1 TB, GPU dedicada de gama media |
| CAD 2D/3D | AutoCAD, Revit, modelos medianos | 8 a 12 núcleos, 32 GB, SSD 1 TB, GPU certificada |
| Desarrollo | Varias máquinas virtuales y contenedores | 8 a 12 núcleos, 32 a 64 GB, SSD 1 TB, GPU integrada |
| Análisis de datos | Grandes volúmenes, cálculo | 12 a 16 núcleos, 64 GB, NVMe rápido, GPU según herramienta |

La configuración debe validarse con el fabricante del software. Una GPU "potente" no sirve si la aplicación exige un modelo certificado o una versión específica de controlador.

## Procedimiento: inventariar un equipo

**Objetivo:** obtener un inventario verificable antes de diagnosticar o actualizar.

**Requisitos:** sesión de Windows, PowerShell y permisos de lectura.

**Pasos:**

1. Abrir PowerShell y confirmar el equipo.
2. Consultar CPU, placa, BIOS y memoria.
3. Consultar discos, GPU y adaptadores de red.
4. Guardar la salida en un archivo.
5. Contrastar con la etiqueta física y la orden de compra.

```powershell
Get-CimInstance Win32_Processor |
  Select-Object Name, Manufacturer, Architecture, NumberOfCores,
                NumberOfLogicalProcessors, MaxClockSpeed, L2CacheSize,
                L3CacheSize, SocketDesignation
```

`NumberOfCores` es la cantidad física; `NumberOfLogicalProcessors` incluye los hilos. `SocketDesignation` indica el socket lógico, no siempre el nombre comercial. `MaxClockSpeed` está en MHz.

```powershell
Get-CimInstance Win32_BaseBoard |
  Select-Object Manufacturer, Product, SerialNumber, Version
Get-CimInstance Win32_BIOS |
  Select-Object Manufacturer, Name, Version, ReleaseDate, SMBIOSBIOSVersion
```

La placa y la BIOS permiten verificar compatibilidad y actualizaciones. `SerialNumber` se usa para inventario y garantía; no debe publicarse en documentación abierta.

```powershell
Get-CimInstance Win32_PhysicalMemory |
  Select-Object BankLabel, DeviceLocator, Capacity, Speed,
                ConfiguredClockSpeed, Manufacturer, PartNumber, FormFactor
Get-CimInstance Win32_PhysicalMemoryArray |
  Select-Object MemoryDevices, MaxCapacityEx
```

`Capacity` está en bytes. `Speed` es la velocidad nominal del módulo; `ConfiguredClockSpeed` es la velocidad configurada. Si `ConfiguredClockSpeed` es menor que `Speed`, la placa puede estar limitando el perfil o el módulo no está en el canal óptimo.

```powershell
Get-CimInstance Win32_VideoController |
  Select-Object Name, AdapterRAM, DriverVersion, VideoProcessor,
                CurrentHorizontalResolution, CurrentVerticalResolution
Get-CimInstance Win32_DiskDrive |
  Select-Object Model, InterfaceType, MediaType, Size, SerialNumber
Get-NetAdapter |
  Select-Object Name, InterfaceDescription, Status, LinkSpeed, MacAddress
```

`AdapterRAM` puede mostrar un valor incorrecto en GPU con más de 4 GB por limitaciones del proveedor; se contrasta con la utilidad del fabricante. `MediaType` y `InterfaceType` ayudan a distinguir disco mecánico, SSD SATA y NVMe.

Guardar evidencia:

```powershell
$inventario = [pscustomobject]@{
  Equipo = $env:COMPUTERNAME
  Usuario = $env:USERNAME
  Fecha = (Get-Date).ToString('yyyy-MM-dd HH:mm')
  CPU = (Get-CimInstance Win32_Processor).Name
  Nucleos = (Get-CimInstance Win32_Processor).NumberOfCores
  Hilos = (Get-CimInstance Win32_Processor).NumberOfLogicalProcessors
  RAM_GB = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 1)
  Placa = (Get-CimInstance Win32_BaseBoard).Product
  BIOS = (Get-CimInstance Win32_BIOS).SMBIOSBIOSVersion
}
$inventario | Format-List
$inventario | Export-Csv .\inventario.csv -NoTypeInformation -Encoding UTF8
```

**Verificación:** el archivo contiene los datos del equipo y coincide con las etiquetas físicas.

## Procedimiento: verificar compatibilidad antes de actualizar

1. Identificar el socket y el chipset de la placa.
2. Consultar la lista de CPU soportadas y la versión mínima de BIOS.
3. Verificar el tipo de memoria (DDR4 o DDR5), cantidad de ranuras y capacidad máxima.
4. Revisar la longitud de la GPU y los conectores de alimentación.
5. Verificar el factor de forma del gabinete y la altura del disipador.
6. Confirmar que la fuente tiene potencia y conectores suficientes.
7. Revisar el soporte del sistema operativo y los controladores.
8. Documentar la decisión y la fuente de la información.

## Diagnóstico de problemas

| Síntoma | Hipótesis | Comprobación | Acción |
|---|---|---|---|
| No enciende | Fuente, botón, cable o placa | Medir fuente, probar otro cable | Sustituir solo tras confirmar |
| Enciende sin imagen | RAM, GPU, monitor o POST | Revisar luces, reseat, otro monitor | Probar componente por componente |
| Memoria no reconocida | Tipo, ranura o BIOS | Inventario y configuración | Corregir tipo o actualizar BIOS |
| Rendimiento bajo | Disco, RAM insuficiente o temperatura | Administrador de tareas, SMART, sensores | Actualizar según cuello de botella |
| Puerto USB no funciona | Controlador, cable o puerto | Probar otro puerto y dispositivo | Actualizar controlador o reemplazar |
| GPU sin señal | Alimentación, PCIe o driver | Revisar conectores y BIOS | Probar GPU en otro equipo |
| Reinicios aleatorios | Fuente, temperatura o RAM | Sensores, prueba de RAM, eventos | Aislar causa antes de cambiar |

## Buenas prácticas y seguridad

- Consultar la documentación del fabricante antes de actualizar BIOS o firmware.
- No mezclar módulos de memoria de distintas frecuencias si se busca estabilidad.
- Usar canal dual y respetar las ranuras indicadas por el manual.
- Elegir fuentes de marca reconocida y certificación de eficiencia.
- Mantener espacio libre alrededor del gabinete y limpiar filtros.
- No conectar una GPU de alto consumo a una fuente insuficiente.
- Usar controladores firmados y del sitio oficial.
- Documentar los números de serie y las piezas instaladas.
- No tocar contactos ni pines con las manos.
- Actualizar el inventario después de cada cambio.

## Errores que debe evitar un profesional

- Suponer que más núcleos siempre es mejor para toda carga.
- Confundir hilos con núcleos físicos.
- Comprar memoria por frecuencia sin verificar generación y compatibilidad.
- Instalar una CPU sin revisar el socket y la versión de BIOS.
- Usar una fuente genérica solo por el número de vatios.
- Ignorar el consumo de la GPU al dimensionar la fuente.
- Medir temperatura con herramientas que no corresponden al sensor.
- Cambiar la placa sin respaldar datos ni licencias.
- Publicar números de serie o direcciones MAC en documentación abierta.
- Documentar una actualización sin prueba de estabilidad.

## Ejemplo práctico guiado

**Solicitud:** Andes Soluciones necesita una estación de trabajo para un diseñador que usa AutoCAD y renderizado ocasional. El equipo actual tiene 8 GB de RAM, HDD y una GPU integrada; el usuario reporta lentitud.

**Paso 1. Levantar requisitos.** El software recomienda 16 GB de RAM como mínimo y 32 GB para modelos grandes; se consulta la lista de GPU certificadas. El usuario trabaja con archivos de hasta 800 MB y dos monitores.

**Paso 2. Inventariar el equipo actual.** Se ejecutan los comandos de CPU, memoria, disco y GPU. Se confirma que el HDD es el principal cuello de botella y que la placa no admite más de 32 GB.

**Paso 3. Definir la configuración.** CPU de 8 a 12 núcleos, 32 GB DDR5 en dos módulos, SSD NVMe de 1 TB, GPU dedicada de gama media certificada, fuente de 750 W 80 PLUS Gold, gabinete con buen flujo de aire y Windows 11 Pro.

**Paso 4. Verificar compatibilidad.** Socket de la CPU coincide con la placa; memoria DDR5 en ranuras A2/B2; GPU cabe en el gabinete; fuente tiene dos conectores PCIe de 8 pines; placa tiene ranura M.2 Key M.

**Paso 5. Justificar.** El SSD reduce tiempos de carga; la RAM evita swap; la GPU acelera la vista 3D; la fuente cubre picos. No se promete una mejora porcentual sin medir.

**Paso 6. Documentar.** Se registra la configuración, los requisitos del software, la fuente de compatibilidad y el costo cotizado. Se aclara que el rendimiento depende del modelo y del tamaño del proyecto.

## Preguntas de repaso conceptual

1. ¿Qué diferencia hay entre núcleo físico e hilo lógico?
2. ¿Por qué la frecuencia no basta para comparar dos CPU?
3. ¿Qué determina el chipset de una placa madre?
4. ¿Por qué DDR4 y DDR5 no son intercambiables?
5. ¿Qué es el canal dual y cómo se configura?
6. ¿Cuándo conviene una GPU dedicada y cuándo basta la integrada?
7. ¿Qué datos se necesitan para verificar la compatibilidad de una CPU?
8. ¿Cómo se calcula la memoria total instalada a partir de `Win32_PhysicalMemory`?
9. ¿Qué riesgos tiene una fuente de baja calidad?
10. ¿Por qué se debe documentar el número de serie de un equipo?

## Referencias

- [Intel ARK](https://www.intel.com/content/www/us/en/ark.html) — Intel. Consultado: 2026-12-11.
- [AMD Processors](https://www.amd.com/en/products/processors.html) — AMD. Consultado: 2026-12-11.
- [Get-CimInstance](https://learn.microsoft.com/en-us/powershell/module/cimcmdlets/get-ciminstance) — Microsoft Learn. Consultado: 2026-12-11.
- [Win32_Processor class](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-processor) — Microsoft Learn. Consultado: 2026-12-11.
- [Win32_PhysicalMemory class](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-physicalmemory) — Microsoft Learn. Consultado: 2026-12-11.
- [JEDEC DDR5 Standard](https://www.jedec.org/standards-documents/docs/jesd79-5) — JEDEC. Consultado: 2026-12-11.
- [PCI Express Specifications](https://pcisig.com/specifications) — PCI-SIG. Consultado: 2026-12-11.
- [USB-IF Documents](https://www.usb.org/documents) — USB Implementers Forum. Consultado: 2026-12-11.
- [DisplayPort Specification](https://www.displayport.org/) — VESA. Consultado: 2026-12-11.
- [HDMI Specifications](https://www.hdmi.org/spec/index) — HDMI Licensing. Consultado: 2026-12-11.
