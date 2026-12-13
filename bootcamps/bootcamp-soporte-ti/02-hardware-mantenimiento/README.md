# Módulo 02 — Hardware y mantenimiento de computadoras

Este módulo enseña a reconocer, diagnosticar, mantener y reemplazar los componentes de una computadora personal en un entorno empresarial. El enfoque combina arquitectura, medición, procedimiento y documentación, con prácticas seguras de electricidad y descarga electrostática.

## 1. Introducción

Andes Soluciones S.A.C. opera una flota heterogénea: laptops administrativas, estaciones de trabajo para diseño, equipos de ventas y computadoras de escritorio en las sedes de Lima y Arequipa. Los equipos tienen entre tres y siete años de uso, garantías distintas y componentes que no siempre son compatibles entre sí.

El soporte de hardware no consiste en cambiar piezas hasta que el síntoma desaparezca. Consiste en observar, medir, formular hipótesis, probar y documentar. Un diagnóstico apresurado puede destruir datos, dañar un componente o dejar al usuario sin equipo durante días.

Este módulo entrega el conocimiento para intervenir con criterio: desde identificar un socket y una generación de memoria hasta ejecutar una prueba de RAM, leer el estado SMART de un disco, calcular el consumo de una fuente y reemplazar la pasta térmica sin electrocutarse ni dañar la placa.

## 2. Objetivos de aprendizaje

Al finalizar el módulo, el estudiante será capaz de:

- Describir la arquitectura de una computadora y la función de CPU, placa madre, RAM, almacenamiento, GPU, fuente y refrigeración.
- Diferenciar plataformas Intel y AMD, sockets, chipsets y generaciones de memoria.
- Distinguir HDD, SSD SATA y SSD NVMe por interfaz, rendimiento y uso empresarial.
- Explicar el papel de BIOS/UEFI, Secure Boot, TPM y la actualización de firmware.
- Calcular el consumo aproximado de un equipo y seleccionar una fuente con margen adecuado.
- Diagnosticar fallas de encendido, POST, RAM, almacenamiento, fuente y temperatura con comandos y herramientas reales.
- Ejecutar mantenimiento preventivo, limpieza, cambio de pasta térmica y reemplazo de componentes compatibles.
- Aplicar seguridad eléctrica y control de ESD durante el desarmado y armado.
- Documentar inventario, diagnóstico, mantenimiento y pruebas de verificación.

## 3. Conocimientos previos

- Uso de Windows 11 y del explorador de archivos.
- Manejo básico de PowerShell: ejecutar comandos y leer una tabla.
- Conceptos de electricidad: voltaje, corriente, potencia y conexión a tierra.
- Lectura de especificaciones técnicas y números de modelo.
- Fundamentos de soporte y ciclo de incidencias del [Módulo 01](../01-fundamentos-ti/README.md).

## 4. Alcance y límites

El módulo cubre hardware de computadoras personales y estaciones de trabajo: arquitectura, componentes, diagnóstico, mantenimiento, ensamble y documentación. Incluye procedimientos con herramientas de Windows y prácticas de seguridad.

No cubre:

- Reparación a nivel de componente soldado o microsoldadura.
- Recuperación de datos en sala limpia ni apertura de discos.
- Overclocking avanzado, modificación de voltajes o BIOS no oficiales.
- Administración profunda de servidores, SAN, RAID empresarial o virtualización.
- Certificaciones de electricista industrial.
- Diseño de circuitos impresos.

Toda intervención debe respetar la garantía del fabricante. Abrir un equipo sellado puede anularla. Si el equipo está en garantía, se deriva al proveedor autorizado.

## 5. Índice de lecciones

| Lección | Tema central | Archivo |
|---|---|---|
| 1 | Arquitectura, CPU, placa madre, RAM, GPU y puertos | [01-arquitectura-componentes.md](01-arquitectura-componentes.md) |
| 2 | Almacenamiento, BIOS/UEFI, energía y refrigeración | [02-almacenamiento-bios-energia-refrigeracion.md](02-almacenamiento-bios-energia-refrigeracion.md) |
| 3 | Diagnóstico de hardware, POST y pruebas | [03-diagnostico-hardware-post.md](03-diagnostico-hardware-post.md) |
| 4 | Mantenimiento, ensamble, ESD y documentación | [04-mantenimiento-ensamble-esd.md](04-mantenimiento-ensamble-esd.md) |
| Laboratorio | Diagnóstico y mantenimiento de una estación de trabajo | [LABORATORIO.md](LABORATORIO.md) |

## 6. Mapa de contenidos

| Tema | Qué se aprende | Lección |
|---|---|---|
| Arquitectura | CPU, memoria, buses, almacenamiento y periféricos | 1 |
| Plataformas | Intel, AMD, sockets y chipsets | 1 |
| Memoria | DDR4, DDR5, canales, frecuencia y compatibilidad | 1 |
| Almacenamiento | HDD, SSD SATA, NVMe, SMART y RAID básico | 2 |
| Firmware | BIOS/UEFI, Secure Boot, TPM y actualización | 2 |
| Energía | Fuente, rieles, eficiencia, cálculo y UPS | 2 |
| Refrigeración | Flujo de aire, disipadores, pasta y temperaturas | 2 |
| Diagnóstico | POST, pitidos, luces, RAM, disco, fuente y GPU | 3 |
| Mantenimiento | Limpieza, pasta térmica, reemplazo y compatibilidad | 4 |
| Ensamble | Desarmado, armado, orden de cables y prueba | 4 |
| Seguridad | ESD, seguridad eléctrica y manejo de baterías | 4 |
| Documentación | Inventario, reporte y trazabilidad | 4 |

## 7. Herramientas utilizadas y licenciamiento

| Herramienta | Uso | Licenciamiento |
|---|---|---|
| Windows 11 Pro 24H2 | Sistema operativo y comandos | Licencia comercial |
| PowerShell 7 / Windows PowerShell 5.1 | Inventario y diagnóstico | MIT / componente de Windows |
| MemTest86 Free | Prueba de memoria fuera del sistema operativo | Versión gratuita con limitaciones |
| HWiNFO | Sensores, temperaturas y voltajes | Versión gratuita para uso personal |
| CrystalDiskInfo | Lectura de estado SMART | Software gratuito del fabricante |
| Herramientas del fabricante | Firmware, BIOS y diagnóstico | Según fabricante |
| Multímetro digital | Medición de voltajes | Uso seguro y calibrado |
| Probador de fuente | Verificación de rieles | Uso con precaución |
| Pulsera antiestática y mat | Control de ESD | Equipo de seguridad |
| Mermaid | Diagramas de arquitectura y flujo | MIT |

Las herramientas de terceros deben descargarse del sitio oficial del fabricante. Un ejecutable de origen desconocido puede contener malware o modificar firmware sin autorización.

## 8. Resumen de conceptos fundamentales

- La **CPU** ejecuta instrucciones; su rendimiento depende de arquitectura, núcleos, hilos, frecuencia, caché y consumo.
- La **placa madre** conecta y alimenta los componentes; el **chipset** determina puertos, lanes y funciones.
- La **RAM** es memoria volátil de trabajo; DDR4 y DDR5 no son intercambiables.
- El **almacenamiento** puede ser HDD, SSD SATA o SSD NVMe; la interfaz y el protocolo determinan el rendimiento.
- La **BIOS/UEFI** inicializa el hardware y arranca el sistema; el firmware debe actualizarse con método y reversión.
- La **fuente** convierte corriente alterna en continua; su capacidad debe cubrir el consumo con margen y calidad.
- La **GPU** puede ser integrada o dedicada; su consumo y conectores afectan la selección de fuente.
- La **refrigeración** mantiene temperaturas seguras; el polvo y la pasta seca degradan el rendimiento.
- El **POST** es la autoprueba de encendido; sus pitidos y luces son códigos del fabricante, no un estándar universal.
- El **SMART** reporta salud del almacenamiento; un valor de advertencia exige respaldo y reemplazo planificado.
- La **ESD** es la descarga electrostática que puede dañar componentes sin síntomas inmediatos.
- El **mantenimiento preventivo** reduce fallas, pero no reemplaza el respaldo ni la garantía.

## 9. Arquitectura o mapa conceptual

```mermaid
flowchart TD
  CPU[CPU: núcleos, hilos, caché] <--> RAM[Memoria RAM DDR4/DDR5]
  CPU <--> MB[Placa madre y chipset]
  MB <--> GPU[GPU integrada o dedicada]
  MB <--> STO[Almacenamiento HDD / SSD SATA / NVMe]
  MB <--> USB[USB, audio, Ethernet]
  PSU[Fuente de alimentación] --> MB
  PSU --> CPU
  PSU --> GPU
  PSU --> STO
  COOL[Refrigeración] --> CPU
  COOL --> GPU
  CASE[Gabinete y flujo de aire] --> COOL
  BIOS[BIOS/UEFI] --> MB
  OS[Sistema operativo] --> STO
  OS --> RAM
  OS --> CPU
```

El diagrama muestra las dependencias principales. La fuente alimenta a todos los componentes; la refrigeración protege a CPU y GPU; la placa madre interconecta y coordina. Un fallo en cualquiera de estas capas puede parecer un problema de otra.

## 10. Procedimientos clave

| Procedimiento | Resultado esperado | Lección |
|---|---|---|
| Inventariar un equipo | Modelo, CPU, RAM, discos, BIOS y red documentados | 1 |
| Verificar compatibilidad | Socket, memoria, fuente y almacenamiento compatibles | 1 y 4 |
| Leer estado SMART | Disco saludable o con advertencia identificada | 2 y 3 |
| Actualizar BIOS/UEFI | Versión verificada, equipo estable y plan de reversión | 2 |
| Calcular consumo | Fuente con margen y conectores correctos | 2 |
| Diagnosticar encendido | Hipótesis y prueba ordenada sin cambiar piezas al azar | 3 |
| Probar RAM | Resultado de `mdsched.exe` o MemTest86 documentado | 3 y LABORATORIO |
| Mantenimiento preventivo | Equipo limpio, temperaturas estables y registro firmado | 4 |
| Cambiar pasta térmica | Temperaturas verificadas y montaje correcto | 4 |
| Armar y probar | POST correcto, sistema operativo estable y cables ordenados | 4 |

## 11. Escenarios empresariales que cubre

- Un equipo no enciende y no muestra imagen.
- Un equipo enciende, pero se reinicia aleatoriamente.
- Una laptop se apaga por temperatura elevada.
- Un usuario reporta lentitud y el disco muestra errores SMART.
- Un equipo nuevo no reconoce la memoria instalada.
- Una fuente no tiene los conectores necesarios para una GPU.
- Un SSD NVMe no aparece en la BIOS.
- Una actualización de BIOS se interrumpe y el equipo queda inestable.
- Se prepara una estación de trabajo para diseño.
- Se reemplaza un disco sin perder datos.
- Se detecta una batería inflada en una laptop.
- Se planifica el mantenimiento de 20 equipos sin detener la operación.

Cada escenario se aborda con síntomas, preguntas, hipótesis, comprobaciones, solución, verificación y documentación.

## 12. Diagnóstico y solución de problemas

El método del módulo es:

1. **Seguridad primero:** desconectar energía, evaluar baterías y usar ESD.
2. **Observar sin tocar:** olor, ruido, luces, ventiladores, pantalla y cables.
3. **Definir el síntoma:** ¿no enciende, no da imagen, enciende y se apaga, es lento?
4. **Aislar el alcance:** ¿un equipo, un lote, una toma eléctrica, una aplicación?
5. **Formular hipótesis:** fuente, RAM, disco, GPU, temperatura, BIOS o software.
6. **Probar de menor a mayor riesgo:** cables, reseat, configuración, prueba de componentes.
7. **Verificar:** POST, sistema operativo, prueba de carga y confirmación del usuario.
8. **Documentar:** hallazgos, piezas, números de serie, medidas y recomendaciones.

Nunca se deben cambiar varias piezas a la vez: si el equipo funciona, no se sabrá cuál era la causa. Tampoco se debe abrir una fuente de alimentación: contiene capacitores que retienen carga peligrosa incluso desconectada.

## 13. Errores frecuentes

- Creer que todos los pitidos del POST significan lo mismo en todas las marcas.
- Instalar memoria DDR5 en una placa DDR4 o viceversa.
- Forzar un procesador en un socket incorrecto.
- Cambiar la fuente por una de mayor vatios sin revisar conectores y calidad.
- Actualizar BIOS sin respaldo, sin UPS y sin verificar la versión.
- Limpiar con aire comprimido sin sujetar los ventiladores.
- Aplicar pasta térmica en exceso o dejar el disipador mal ajustado.
- Manipular componentes sin descargar electricidad estática.
- Probar un disco con herramientas que escriben datos antes de respaldar.
- Descartar un disco sin sanitizar la información.
- Documentar solo "se cambió la pieza" sin diagnóstico ni verificación.

## 14. Seguridad y consideraciones profesionales

- Desconectar el cable de energía antes de abrir el gabinete, salvo pruebas específicas autorizadas.
- Presionar el botón de encendido durante unos segundos después de desconectar, para descargar la fuente.
- No abrir fuentes de alimentación ni monitores: almacenan alta tensión.
- Usar pulsera antiestática conectada a una superficie metálica sin pintura y un mat adecuado.
- Manipular las tarjetas por los bordes; no tocar contactos, pines ni circuitos.
- No usar pulseras de metal, relojes o collares que puedan hacer contacto.
- Trabajar en una superficie seca, libre de líquidos y con buena iluminación.
- Retirar la batería de una laptop antes de intervenir, si el diseño lo permite.
- Si una batería está inflada, no perforarla, doblarla ni cargarla: aislarla y seguir el protocolo del fabricante.
- Proteger los datos: respaldar antes de cualquier cambio y verificar el respaldo.
- Respetar la garantía y las instrucciones del fabricante.
- Documentar toda intervención y obtener autorización del usuario o de la empresa.

## 15. Documentación que debe producir el estudiante

- Ficha de inventario del equipo con marca, modelo, serie, CPU, RAM, discos, BIOS y sistema operativo.
- Informe de diagnóstico con síntoma, hipótesis, pruebas, resultados y conclusión.
- Registro de mantenimiento con fecha, técnico, limpieza, pasta térmica y piezas.
- Evidencia fotográfica del antes y después, sin datos sensibles.
- Resultado de pruebas de RAM, disco y temperatura.
- Recomendación de reemplazo o reparación con justificación.
- Lista de verificación de seguridad y ESD.
- Acta de entrega al usuario con conformidad.

## 16. Glosario del módulo

| Término | Definición |
|---|---|
| **CPU** | Unidad central de procesamiento; ejecuta instrucciones. |
| **Núcleo** | Unidad de procesamiento independiente dentro de la CPU. |
| **Hilo** | Secuencia de ejecución; puede haber varios por núcleo. |
| **Caché** | Memoria rápida y pequeña integrada en la CPU. |
| **Chipset** | Circuito que gestiona buses, puertos y funciones de la placa madre. |
| **Socket** | Zócalo donde se instala el procesador. |
| **DDR4 / DDR5** | Generaciones de memoria RAM dinámica, no compatibles entre sí. |
| **Canal dual** | Uso de dos canales de memoria en paralelo para mayor ancho de banda. |
| **NVMe** | Protocolo para almacenamiento sobre PCI Express. |
| **SATA** | Interfaz serial para discos y unidades ópticas. |
| **SMART** | Tecnología de autodiagnóstico de discos. |
| **BIOS/UEFI** | Firmware de inicialización y configuración de la placa madre. |
| **Secure Boot** | Función UEFI que valida la firma de los cargadores de arranque. |
| **TPM** | Chip o firmware que almacena claves y mediciones de seguridad. |
| **POST** | Power-On Self-Test; autoprueba de encendido. |
| **TDP** | Thermal Design Power; referencia de disipación térmica requerida. |
| **80 PLUS** | Certificación de eficiencia de fuentes de alimentación. |
| **ESD** | Descarga electrostática que puede dañar componentes. |
| **M.2** | Factor de forma para SSD y otros módulos; admite SATA o NVMe. |
| **RAID** | Combinación de discos para redundancia o rendimiento. |

## 17. Referencias oficiales

- [Intel ARK](https://www.intel.com/content/www/us/en/ark.html) — Intel, especificaciones de procesadores. Consultado: 2026-12-11.
- [AMD Processors](https://www.amd.com/en/products/processors.html) — AMD, especificaciones de procesadores. Consultado: 2026-12-11.
- [Get-CimInstance](https://learn.microsoft.com/en-us/powershell/module/cimcmdlets/get-ciminstance) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-PhysicalDisk](https://learn.microsoft.com/en-us/powershell/module/storage/get-physicaldisk) — Microsoft Learn. Consultado: 2026-12-11.
- [Windows Memory Diagnostic tool guide](https://learn.microsoft.com/en-us/training/modules/troubleshoot-physical-failures-windows-clients/5-diagnose-memory-problems) — Microsoft Learn. Consultado: 2026-12-11.
- [UEFI Specifications](https://uefi.org/specifications) — UEFI Forum. Consultado: 2026-12-11.
- [JEDEC DDR5 Standard](https://www.jedec.org/standards-documents/docs/jesd79-5) — JEDEC. Consultado: 2026-12-11.
- [NVMe Specifications](https://nvmexpress.org/specifications/) — NVM Express. Consultado: 2026-12-11.
- [USB-IF Specifications](https://www.usb.org/documents) — USB Implementers Forum. Consultado: 2026-12-11.
- [HDMI Specifications](https://www.hdmi.org/spec/index) — HDMI Licensing. Consultado: 2026-12-11.
- [DisplayPort Specification](https://www.displayport.org/) — VESA. Consultado: 2026-12-11.
- [80 PLUS Certification](https://www.clearesult.com/80plus) — CLEAResult. Consultado: 2026-12-11.
- [ESD Association](https://www.esda.org/) — ESD Association. Consultado: 2026-12-11.
- [Electrical Safety](https://www.osha.gov/electrical) — OSHA. Consultado: 2026-12-11.
- [NIST SP 800-88 Rev. 1](https://csrc.nist.gov/pubs/sp/800/88/r1/final) — NIST, sanitización de medios. Consultado: 2026-12-11.

## 18. Enlaces a módulos relacionados

- [Módulo 01 — Fundamentos de TI y soporte técnico](../01-fundamentos-ti/README.md): roles, incidencias, servicios críticos y ética.
- Módulo 03 — Sistemas operativos: instalación, controladores, actualizaciones y recuperación.
- Módulo 04 — Redes: conectividad, direccionamiento y diagnóstico de red.
- Módulo 05 — Servidores y directorio activo: administración de plataformas.
- Módulo 06 — Seguridad: protección de datos y respuesta a incidentes.
- Módulo 07 — Mesa de ayuda e ITIL: operación de tickets y mejora continua.

Los módulos posteriores se incorporan al repositorio a medida que se publican; este README actualizará sus enlaces cuando estén disponibles.

## 19. Criterio de avance

El estudiante puede continuar cuando:

- Explica la función de cada componente y reconoce un socket y una generación de memoria.
- Distingue HDD, SSD SATA y NVMe por conector, protocolo y uso.
- Sabe qué datos debe respaldar antes de una intervención.
- Interpreta el estado SMART y una advertencia de temperatura.
- Calcula un consumo aproximado y elige una fuente con margen.
- Ejecuta un diagnóstico de POST sin cambiar piezas al azar.
- Aplica ESD y seguridad eléctrica en cada paso.
- Documenta la intervención con evidencia y verificación.
