# Lección 2 — Almacenamiento, BIOS/UEFI, energía y refrigeración

## Introducción y objetivos

El almacenamiento conserva la información, el firmware inicia el equipo, la fuente entrega energía y la refrigeración mantiene la estabilidad. Estos cuatro sistemas explican una gran parte de las fallas que llegan a soporte: equipos que no arrancan, discos lentos, apagones inesperados, reinicios por temperatura y configuraciones que se pierden.

Al terminar la lección, el estudiante podrá:

- Comparar HDD, SSD SATA y SSD NVMe por interfaz, rendimiento y uso.
- Interpretar el estado SMART y los contadores de confiabilidad de un disco.
- Explicar el papel de BIOS/UEFI, Secure Boot, TPM y la batería CMOS.
- Ejecutar una actualización de firmware con respaldo, energía estable y reversión.
- Calcular el consumo aproximado de un equipo y elegir una fuente adecuada.
- Distinguir refrigeración por aire y líquida, y evaluar temperaturas y flujo de aire.
- Diagnosticar un disco con advertencia, una fuente insuficiente y un problema de temperatura.

## Almacenamiento

### HDD

Un **HDD (Hard Disk Drive)** usa platos magnéticos y cabezales móviles. Tiene buena capacidad por costo, pero es sensible a golpes y tiene latencia mecánica. Velocidades de rotación comunes: 5400 rpm y 7200 rpm. Se usa para archivo, respaldo y equipos de bajo presupuesto; no es recomendable como disco de sistema en 2026 si existe alternativa SSD.

### SSD SATA

Un **SSD (Solid State Drive)** usa memoria NAND y no tiene partes móviles. La versión SATA se conecta por el mismo cable y conector que un HDD y alcanza aproximadamente 550 MB/s, limitada por la interfaz SATA 6 Gb/s. Es una buena actualización para equipos antiguos.

### SSD NVMe

**NVMe (Non-Volatile Memory Express)** es un protocolo diseñado para memoria no volátil sobre PCI Express. Un SSD NVMe se instala normalmente en una ranura **M.2** con clave M y usa lanes PCIe. Las generaciones PCIe 3.0, 4.0 y 5.0 ofrecen mayor ancho de banda, pero el rendimiento real depende del controlador, la NAND, la caché y la refrigeración.

| Tipo | Conector | Protocolo | Velocidad secuencial orientativa | Latencia | Uso recomendado |
|---|---|---|---|---|---|
| HDD 7200 rpm | SATA | AHCI | 100 a 200 MB/s | Alta | Archivo y respaldo |
| SSD SATA | SATA | AHCI | Hasta ~550 MB/s | Media | Equipos antiguos |
| SSD NVMe 3.0 | M.2 Key M | NVMe | Hasta ~3500 MB/s | Baja | Oficina y desarrollo |
| SSD NVMe 4.0 | M.2 Key M | NVMe | Hasta ~7000 MB/s | Muy baja | Diseño y cargas exigentes |
| SSD NVMe 5.0 | M.2 Key M | NVMe | Hasta ~14000 MB/s teóricos | Muy baja | Gama alta con disipación |

La ranura M.2 puede ser SATA o NVMe. Una placa con M.2 Key M no garantiza compatibilidad con todos los SSD; se debe consultar el manual y la lista de compatibilidad. Un SSD NVMe que no aparece en la BIOS puede requerir habilitar el modo NVMe, actualizar firmware o revisar que la ranura esté activa.

### Desgaste, TRIM y SMART

Los SSD tienen una cantidad limitada de ciclos de escritura por celda. El **wear leveling** distribuye las escrituras y el **TRIM** informa al disco qué bloques ya no se usan. Windows habilita TRIM automáticamente para SSD compatibles. No se debe desfragmentar un SSD; la optimización programada de Windows se encarga de enviar TRIM.

**SMART (Self-Monitoring, Analysis and Reporting Technology)** reporta salud, temperatura, horas de encendido, errores y desgaste. Un valor `Warning` o `Unhealthy` no siempre significa falla inmediata, pero exige respaldo y plan de reemplazo. Un SMART "OK" tampoco garantiza que el disco no falle.

### RAID básico

| Nivel | Mínimo de discos | Tolerancia | Capacidad útil | Uso |
|---|---|---|---|---|
| RAID 0 | 2 | Ninguna | 100 % | Rendimiento, sin protección |
| RAID 1 | 2 | Un disco | 50 % | Sistema o datos pequeños |
| RAID 5 | 3 | Un disco | n-1 | Lectura y redundancia con paridad |
| RAID 10 | 4 | Un disco por espejo | 50 % | Rendimiento y redundancia |

RAID no es respaldo. Protege contra la falla de un disco, pero no contra borrados, ransomware, corrupción ni desastres. La estrategia de respaldo se define aparte.

## BIOS y UEFI

La **BIOS (Basic Input/Output System)** es el firmware histórico que inicializa el hardware. La **UEFI (Unified Extensible Firmware Interface)** es su sucesora, con interfaz gráfica, arranque desde discos grandes, Secure Boot y módulos más flexibles. En lenguaje cotidiano se sigue diciendo "entrar a la BIOS" aunque el equipo use UEFI.

Funciones principales:

- Inicializar CPU, memoria, almacenamiento y periféricos.
- Ejecutar el POST y reportar fallas.
- Seleccionar el orden de arranque.
- Configurar virtualización, TPM, Secure Boot y perfiles de energía.
- Guardar configuración en memoria no volátil.
- Permitir actualizaciones de firmware.

### Secure Boot y TPM

**Secure Boot** verifica la firma del cargador de arranque y ayuda a bloquear código no autorizado. Puede impedir el arranque de sistemas operativos o medios de instalación no firmados. No se debe desactivar sin una razón documentada.

**TPM (Trusted Platform Module)** es un chip o firmware que almacena claves y mediciones de integridad. Windows 11 lo utiliza para BitLocker, Windows Hello y credenciales. `Get-Tpm` muestra su estado; `tpm.msc` abre la consola.

### Batería CMOS

La batería CMOS, normalmente CR2032, mantiene el reloj y la configuración básica cuando el equipo está desconectado. Síntomas de batería agotada:

- La fecha y hora se reinician.
- La BIOS pierde el orden de arranque.
- Aparece un mensaje de configuración al iniciar.
- El equipo arranca con configuración predeterminada.

El reemplazo se hace con el equipo desconectado, observando la polaridad y sin tocar otros componentes. Después se configura fecha, hora, orden de arranque y perfil de energía.

### Actualización de firmware

Una actualización de BIOS/UEFI corrige errores, mejora compatibilidad o añade seguridad. También puede dejar el equipo inutilizable si se interrumpe. Procedimiento seguro:

1. Identificar marca, modelo exacto y versión actual.
2. Descargar el firmware del sitio oficial del fabricante.
3. Verificar el hash o la firma cuando se publique.
4. Leer las notas de la versión y los requisitos.
5. Respaldar datos y guardar la clave de recuperación de BitLocker.
6. Suspender BitLocker si el equipo lo usa.
7. Conectar el equipo a la corriente o a una UPS; en laptop, batería suficiente.
8. Cerrar aplicaciones y evitar suspensión.
9. Ejecutar el actualizador y no interrumpir.
10. Verificar la versión nueva y probar arranque, red, audio y puertos.
11. Reactivar BitLocker y comprobar el estado.
12. Documentar versión anterior, versión nueva y resultado.

```powershell
Get-CimInstance Win32_BIOS |
  Select-Object Manufacturer, Name, Version, SMBIOSBIOSVersion, ReleaseDate
Confirm-SecureBootUEFI
Get-Tpm | Select-Object TpmPresent, TpmReady, TpmEnabled
```

`Confirm-SecureBootUEFI` devuelve `True` o `False`; en un sistema con arranque heredado puede devolver un error. `Get-Tpm` requiere permisos elevados y muestra si el TPM está presente y listo.

Suspender BitLocker antes de una actualización de firmware:

```powershell
Suspend-BitLocker -MountPoint "C:" -RebootCount 1
```

La suspensión permite que el equipo arranque sin solicitar la clave durante el reinicio. Debe reactivarse automáticamente o con `Resume-BitLocker -MountPoint "C:"`. Nunca se debe suspender sin tener la clave de recuperación respaldada y sin autorización.

## Fuente de alimentación

La **fuente** convierte corriente alterna (AC) en corriente continua (DC) y distribuye voltajes a los componentes. Los rieles principales son +12 V, +5 V y +3.3 V. La mayor parte del consumo moderno recae en +12 V, que alimenta CPU y GPU.

### Potencia y eficiencia

La potencia se expresa en vatios (W). La potencia nominal no siempre equivale a potencia útil: una fuente de mala calidad puede no entregar lo que declara. La certificación **80 PLUS** indica eficiencia en distintos niveles de carga.

| Certificación | Eficiencia aproximada a 50 % de carga | Nota |
|---|---|---|
| 80 PLUS White | 80 % | Básica |
| 80 PLUS Bronze | 82 % | Económica |
| 80 PLUS Gold | 87 % | Recomendada para equipos exigentes |
| 80 PLUS Platinum | 90 % | Alta eficiencia |
| 80 PLUS Titanium | 92 % | Muy alta eficiencia |

La eficiencia no es lo único: importan la calidad de los componentes, la protección contra sobrecarga, la regulación de voltaje y el ruido. Una fuente Gold de marca reconocida suele ser mejor que una fuente "1000 W" sin certificación.

### Cálculo de consumo

Método práctico:

```text
Consumo estimado = CPU (potencia sostenida) + GPU (TBP) + 60 W base + margen del 30 %
```

La base de 60 W cubre placa madre, RAM, SSD, ventiladores y periféricos internos. Es una aproximación; el fabricante de la GPU suele publicar una fuente recomendada.

Ejemplo:

- CPU con consumo sostenido de 125 W.
- GPU con TBP de 250 W.
- Base de 60 W.
- Total: 435 W.
- Margen del 30 %: 435 × 1,30 = 565,5 W.
- Fuente recomendada: 650 W, con conectores PCIe suficientes.

Los picos transitorios de CPU y GPU pueden superar el consumo sostenido. Por eso no se elige una fuente exactamente igual al cálculo. Si el fabricante de la GPU recomienda 750 W, se sigue esa recomendación.

### Conectores

| Conector | Uso | Advertencia |
|---|---|---|
| 24 pines ATX | Placa madre | Conector principal; no forzar |
| 8 pines EPS | CPU | Puede dividirse en 4+4 |
| PCIe 6+2 | GPU | Usar cables dedicados, no adaptadores dudosos |
| 12VHPWR / 12V-2x6 | GPU de alto consumo | Verificar inserción completa y cable del fabricante |
| SATA | Discos y unidades | No confundir con PCIe |
| Molex | Periféricos antiguos | Evitar adaptadores innecesarios |

Una fuente modular permite retirar cables no usados, pero no cambia la potencia ni la calidad. Los cables de una fuente modular no son universales: usar un cable de otra fuente puede dañar componentes.

### UPS

Una **UPS (Uninterruptible Power Supply)** entrega energía temporal durante un corte y protege contra picos. Se elige por potencia (VA y W), tipo de onda, autonomía y cantidad de equipos. Para equipos críticos se prefiere onda senoidal pura y comunicación USB para apagado automático.

## Refrigeración

### Tipos

- **Disipador por aire:** torre o bloque con aletas y ventilador. Requiere altura compatible con el gabinete y TDP adecuado.
- **Refrigeración líquida AIO:** bomba, mangueras y radiador. Puede mejorar temperaturas en cargas altas, pero añade puntos de falla y mantenimiento.
- **Ventiladores de gabinete:** crean flujo de aire. Se recomienda entrada filtrada y salida trasera o superior.
- **Refrigeración pasiva:** sin ventilador, para equipos de bajo consumo.

### Flujo de aire y presión

- **Presión positiva:** más aire entra que sale; reduce polvo si las entradas tienen filtro.
- **Presión negativa:** más aire sale que entra; puede enfriar mejor en algunos gabinetes, pero atrae polvo por rendijas.
- **Cable management:** los cables mal ubicados bloquean el flujo y elevan temperaturas.

### Temperaturas de referencia

| Componente | Reposo orientativo | Carga orientativa | Riesgo |
|---|---|---|---|
| CPU | 30 a 50 °C | 60 a 85 °C | Throttling cerca de 95 a 100 °C |
| GPU | 30 a 50 °C | 60 a 85 °C | Throttling según modelo |
| SSD NVMe | 30 a 50 °C | 40 a 70 °C | Throttling por temperatura |
| HDD | 25 a 40 °C | 30 a 45 °C | Mayor desgaste fuera de rango |
| Ambiente | 18 a 25 °C | — | Afecta todas las temperaturas |

Los rangos son orientativos y dependen del modelo, la carga y la ventilación. El fabricante define los límites reales. Un equipo que alcanza 95 °C de forma sostenida debe revisarse, no ignorarse.

### Pasta térmica

La pasta térmica mejora el contacto entre la CPU y el disipador. Con el tiempo se seca y pierde eficacia. Una aplicación excesiva puede derramarse; una insuficiente deja aire. Se aplica una cantidad pequeña en el centro o el método indicado por el fabricante, se asienta el disipador con presión uniforme y se verifica la temperatura.

## Procedimientos

### Procedimiento 1: revisar salud de almacenamiento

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

**Interpretación:** `HealthStatus` distinto de `Healthy`, `OperationalStatus` distinto de `OK` o errores no corregidos requieren respaldo inmediato y evaluación. Algunos discos no exponen todos los contadores; un valor en blanco no significa que el disco esté mal.

### Procedimiento 2: elegir y reemplazar una fuente

1. Calcular consumo con datos de CPU y GPU.
2. Verificar conectores necesarios.
3. Elegir certificación y marca reconocida.
4. Comprar potencia con margen, no exacta.
5. Desconectar el equipo y descargar la fuente.
6. Etiquetar cables antes de retirarlos.
7. Instalar la fuente y conectar 24 pines, EPS, PCIe y SATA.
8. Verificar que no queden cables sueltos ni adaptadores inseguros.
9. Encender y comprobar POST, voltajes y estabilidad.
10. Documentar modelo, potencia y número de serie.

### Procedimiento 3: mantenimiento de refrigeración

1. Apagar, desconectar y descargar.
2. Abrir el gabinete en un espacio limpio.
3. Sujetar los ventiladores y retirar polvo con aire comprimido a distancia.
4. Limpiar filtros y aletas con cuidado.
5. Revisar que los ventiladores giren libremente.
6. Si se cambia pasta, retirar el disipador, limpiar la superficie y aplicar pasta nueva.
7. Reconectar ventiladores en los headers correctos.
8. Encender y verificar temperaturas en reposo y carga.
9. Documentar el antes y después.

## Casos de uso empresariales

**Caso A: estación de diseño con HDD lento.** Un diseñador reporta que AutoCAD tarda varios minutos en abrir archivos. El inventario muestra HDD y 8 GB de RAM. SMART no reporta errores, pero el disco está al 100 % de actividad. Se propone SSD NVMe y 32 GB de RAM; se clona el sistema o se reinstala con respaldo previo.

**Caso B: laptop con actualización de BIOS.** El fabricante publica una actualización por un problema de carga. El técnico verifica el modelo exacto, respalda, suspende BitLocker, conecta corriente, actualiza y comprueba la versión. Si el equipo no arranca, aplica el procedimiento de recuperación del fabricante.

**Caso C: fuente insuficiente.** Un usuario instala una GPU de alto consumo con una fuente de 500 W genérica. El equipo se reinicia bajo carga. El cálculo y las pruebas confirman que la fuente no cubre los picos. Se reemplaza por una fuente de 750 W Gold con conectores dedicados.

**Caso D: temperatura elevada.** Un equipo se apaga después de 20 minutos de uso. La limpieza del disipador y el cambio de pasta reducen la temperatura de 98 °C a 78 °C bajo carga. Se documenta la medición y se recomienda limpieza semestral.

## Diagnóstico de problemas

| Síntoma | Hipótesis | Comprobación | Acción |
|---|---|---|---|
| Disco no detectado | Conexión, BIOS o disco | Revisar cables, BIOS, otro puerto | Sustituir o actualizar firmware |
| SMART con advertencia | Desgaste o sectores defectuosos | `Get-StorageReliabilityCounter` | Respaldar y reemplazar |
| Sistema lento al arrancar | HDD, malware o servicios | Administrador de tareas, eventos | Migrar a SSD o corregir software |
| Reinicio bajo carga | Fuente, temperatura o RAM | Sensores, prueba de RAM, cálculo | Corregir causa específica |
| No enciende | Fuente o botón | Medir con probador, revisar cable | Reemplazar fuente con seguridad |
| Se apaga a los minutos | Sobrecalentamiento | Temperaturas y ventiladores | Limpiar, repastar, revisar flujo |
| Configuración perdida | Batería CMOS | Fecha y hora, voltaje de batería | Reemplazar CR2032 |
| NVMe no aparece | Ranura, BIOS o compatibilidad | Manual, firmware, otra ranura | Ajustar configuración o cambiar SSD |

## Buenas prácticas y seguridad

- Respaldar antes de actualizar firmware, cambiar discos o modificar RAID.
- Usar UPS en equipos críticos y durante actualizaciones de BIOS.
- No interrumpir una actualización de firmware.
- Suspender BitLocker solo con la clave de recuperación disponible.
- Descargar firmware únicamente del fabricante.
- No abrir fuentes ni monitores.
- Usar cables de fuente originales y conectores correctos.
- Mantener el gabinete limpio y con filtros.
- Verificar temperaturas después de cada mantenimiento.
- No desfragmentar SSD.
- Sanitizar discos antes de darlos de baja.
- Documentar versiones, números de serie y fechas.

## Errores que debe evitar un profesional

- Actualizar BIOS sin respaldo ni energía estable.
- Ignorar una advertencia SMART porque "el equipo todavía funciona".
- Usar una fuente de 1000 W de mala calidad en lugar de una de 650 W confiable.
- Conectar una GPU con un solo cable PCIe dividido cuando requiere dos.
- Mezclar cables modulares de distintas fuentes.
- Aplicar pasta térmica en exceso.
- Limpiar ventiladores sin sujetarlos, dañando los rodamientos.
- Desfragmentar un SSD.
- Cambiar la batería CMOS sin registrar la configuración.
- Dar de baja un disco sin borrar los datos.

## Ejemplo práctico guiado

**Situación:** `WS-LIM-033`, equipo de contabilidad, tarda 8 minutos en iniciar y se reinicia al abrir el ERP. El usuario tiene archivos locales importantes.

**Paso 1. Inventario.** CPU de 6 núcleos, 8 GB DDR4, HDD de 1 TB, fuente de 450 W, Windows 11 Pro. El equipo tiene cinco años.

**Paso 2. Salud del disco.**

```powershell
Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus, OperationalStatus
Get-PhysicalDisk | Get-StorageReliabilityCounter |
  Select-Object Wear, Temperature, PowerOnHours, ReadErrorsUncorrected
Get-WinEvent -FilterHashtable @{LogName='System'; Id=7,11,51,153} -MaxEvents 20 |
  Select-Object TimeCreated, Id, ProviderName, Message
```

El disco muestra `HealthStatus Warning`, errores de lectura y más de 40.000 horas. Se respalda de inmediato.

**Paso 3. Temperatura y energía.** Se revisan sensores y se descarta sobrecalentamiento. El reinicio ocurre al abrir el ERP, cuando sube el consumo. Se prueba con otra fuente de 550 W certificada y el equipo deja de reiniciarse.

**Paso 4. Decisión.** Se reemplaza el HDD por SSD SATA o NVMe según la placa, se instala el sistema o se migra con herramienta del fabricante, y se mantiene la fuente nueva. Se conserva el HDD como archivo temporal, sin datos sensibles.

**Paso 5. Verificación.** El equipo inicia en menos de 30 segundos, el ERP abre sin reinicios, SMART del SSD está saludable y las temperaturas son normales. Se documenta y se entrega al usuario.

**Paso 6. Prevención.** Se programa mantenimiento semestral y se recomienda reemplazar equipos con más de cinco años o con discos en advertencia.

## Preguntas de repaso conceptual

1. ¿Qué diferencia hay entre SATA y NVMe?
2. ¿Por qué un SSD NVMe puede no aparecer en la BIOS?
3. ¿Qué significa un `HealthStatus Warning` en un disco?
4. ¿Por qué RAID no es un respaldo?
5. ¿Qué funciones cumple UEFI además de arrancar el sistema?
6. ¿Qué precauciones se toman antes de actualizar BIOS en un equipo con BitLocker?
7. ¿Cómo se calcula la potencia de una fuente y por qué se agrega margen?
8. ¿Qué diferencia hay entre presión positiva y negativa en un gabinete?
9. ¿Qué temperaturas indican riesgo de throttling?
10. ¿Qué se debe hacer antes de dar de baja un disco?

## Referencias

- [NVMe Specifications](https://nvmexpress.org/specifications/) — NVM Express. Consultado: 2026-12-11.
- [SATA-IO](https://sata-io.org/) — Serial ATA International Organization. Consultado: 2026-12-11.
- [UEFI Specifications](https://uefi.org/specifications) — UEFI Forum. Consultado: 2026-12-11.
- [Get-PhysicalDisk](https://learn.microsoft.com/en-us/powershell/module/storage/get-physicaldisk) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-StorageReliabilityCounter](https://learn.microsoft.com/en-us/powershell/module/storage/get-storagereliabilitycounter) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-Disk](https://learn.microsoft.com/en-us/powershell/module/storage/get-disk) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-Volume](https://learn.microsoft.com/en-us/powershell/module/storage/get-volume) — Microsoft Learn. Consultado: 2026-12-11.
- [Confirm-SecureBootUEFI](https://learn.microsoft.com/en-us/powershell/module/secureboot/confirm-securebootuefi) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-Tpm](https://learn.microsoft.com/en-us/powershell/module/trustedplatformmodule/get-tpm) — Microsoft Learn. Consultado: 2026-12-11.
- [Suspend-BitLocker](https://learn.microsoft.com/en-us/powershell/module/bitlocker/suspend-bitlocker) — Microsoft Learn. Consultado: 2026-12-11.
- [80 PLUS Certification](https://www.clearesult.com/80plus) — CLEAResult. Consultado: 2026-12-11.
- [NIST SP 800-88 Rev. 1](https://csrc.nist.gov/pubs/sp/800/88/r1/final) — NIST. Consultado: 2026-12-11.
