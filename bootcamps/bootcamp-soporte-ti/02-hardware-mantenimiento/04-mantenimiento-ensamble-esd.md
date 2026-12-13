# Lección 4 — Mantenimiento preventivo, ensamble, ESD y documentación

## Introducción y objetivos

El mantenimiento preventivo reduce fallas, prolonga la vida útil y evita interrupciones costosas. El ensamble correcto y el control de descarga electrostática (ESD) determinan si un componente funciona hoy y si seguirá funcionando dentro de seis meses. La documentación convierte una intervención aislada en historial útil para garantía, auditoría y decisiones de reemplazo.

Al terminar la lección, el estudiante podrá:

- Diseñar un plan de mantenimiento preventivo para una flota de equipos.
- Limpiar componentes, ventiladores, filtros y disipadores sin dañarlos.
- Reemplazar pasta térmica y verificar la mejora de temperatura.
- Aplicar controles de ESD y seguridad eléctrica en cada intervención.
- Desarmar y armar una computadora con orden, trazabilidad y prueba posterior.
- Verificar compatibilidad antes de reemplazar CPU, RAM, fuente, GPU o almacenamiento.
- Documentar inventario, mantenimiento, piezas y pruebas de aceptación.

## Mantenimiento preventivo

El **mantenimiento preventivo** es un conjunto planificado de tareas para reducir la probabilidad de falla. No es solo "limpiar el polvo": incluye actualizaciones, revisión de discos, baterías, temperaturas, cables, respaldos y inventario.

| Tarea | Frecuencia sugerida | Evidencia |
|---|---|---|
| Limpieza externa y de filtros | Cada 3 a 6 meses según ambiente | Registro con fecha y técnico |
| Limpieza interna de polvo | Cada 6 a 12 meses | Fotos antes y después |
| Revisión de temperaturas | Cada mantenimiento | Lectura en reposo y carga |
| Estado SMART de discos | Mensual o monitoreo continuo | Captura o reporte |
| Actualizaciones del sistema | Mensual o según política | Historial de parches |
| Revisión de batería de laptop | Cada 6 meses | Reporte de batería |
| Revisión de cables y conectores | Cada mantenimiento | Lista de verificación |
| Respaldo y prueba de restauración | Según plan de continuidad | Acta de prueba |
| Inventario y números de serie | En cada cambio | Ficha actualizada |

La frecuencia depende del ambiente. Una oficina con alfombra, ventanas abiertas o mascotas acumula más polvo que un área limpia. Un equipo industrial puede requerir limpieza mensual.

### Planificación de una flota

Para mantener 20 equipos de Andes Soluciones sin detener la operación:

1. Inventariar equipos, usuarios, ubicación y criticidad.
2. Agrupar por sede, área y ventana horaria.
3. Definir lotes de 4 o 5 equipos por jornada.
4. Comunicar el calendario con una semana de anticipación.
5. Confirmar respaldo y autorización del usuario.
6. Preparar repuestos: pasta, ventiladores, discos, fuentes y tornillos.
7. Ejecutar con lista de verificación y fotos.
8. Registrar temperaturas, hallazgos y piezas.
9. Devolver el equipo con prueba funcional y acta.
10. Actualizar inventario y programar el siguiente ciclo.

Indicadores útiles: equipos atendidos, tiempo medio por equipo, hallazgos críticos, reemplazos, reincidencias y satisfacción del usuario.

```mermaid
flowchart LR
  A[Inventario y autorización] --> B[Respaldo verificado]
  B --> C[Diagnóstico inicial]
  C --> D[Limpieza y revisión física]
  D --> E[Pruebas y reemplazos]
  E --> F[Armado y POST]
  F --> G[Prueba de estabilidad]
  G --> H[Documentación y entrega]
  H --> I[Programar próximo mantenimiento]
```

## Limpieza segura

### Herramientas

- Aire comprimido en lata o compresor con regulador y filtro de humedad.
- Brocha antiestática de cerdas suaves.
- Paño de microfibra o toallitas sin pelusa.
- Alcohol isopropílico de 90 % o superior.
- Hisopos para rincones.
- Aspiradora ESD o aspiradora de mano con boquilla de plástico, nunca una aspiradora doméstica cerca de la placa.
- Organizador de tornillos.
- Pulsera antiestática y mat.

### Procedimiento de limpieza

1. Apagar, desconectar y descargar la energía.
2. Abrir el gabinete según el manual.
3. Fotografiar el estado inicial.
4. Retirar polvo de filtros y rejillas.
5. Sujetar cada ventilador con un dedo o una brocha y aplicar aire en ráfagas cortas.
6. Limpiar aspas y aletas con brocha; no doblar aletas.
7. Limpiar contactos solo si es necesario, con alcohol isopropílico y paño sin pelusa.
8. Limpiar la pantalla con paño de microfibra ligeramente humedecido; nunca rociar directamente.
9. Revisar que no queden restos de aire, líquido ni pelusa.
10. Encender y verificar temperaturas y ruido.

No se debe usar agua, acetona, limpiadores con amoníaco ni aire a presión sin sujetar los ventiladores. El aire comprimido puede dañar rodamientos y lanzar polvo hacia zonas sensibles.

## Pasta térmica y refrigeración

La pasta térmica llena las microimperfecciones entre la CPU y el disipador. Con el tiempo se seca, se contrae o se contamina. Los síntomas de pasta degradada son temperaturas altas, ventiladores ruidosos y throttling.

### Cambio de pasta

1. Apagar, desconectar y descargar.
2. Retirar el disipador según el manual; aflojar en cruz si tiene varios tornillos.
3. Limpiar la pasta vieja de la CPU y del disipador con alcohol isopropílico y paño sin pelusa.
4. Revisar que no haya pasta en los pines ni en los contactos.
5. Aplicar una cantidad pequeña en el centro de la CPU o el patrón del fabricante.
6. Asentar el disipador con presión uniforme.
7. Apretar en cruz hasta que quede firme, sin forzar.
8. Conectar el ventilador al header correcto.
9. Encender y medir temperatura en reposo y carga.
10. Documentar pasta, método, temperaturas y resultado.

Una pasta de metal líquido es conductora y puede dañar componentes si se derrama; no se usa en equipos de soporte general sin formación. Una pasta de silicona es más segura. La cantidad excesiva no mejora la transferencia y puede desbordarse.

## Seguridad eléctrica y ESD

### Riesgos eléctricos

- La fuente y el monitor almacenan carga incluso desconectados.
- Los capacitores pueden descargar energía peligrosa.
- Un equipo conectado a la corriente puede dañar componentes si se manipula.
- Las manos húmedas, joyas y herramientas conductoras aumentan el riesgo.
- Una batería de litio dañada puede incendiarse.

Reglas:

- Desconectar el cable de energía antes de abrir el gabinete.
- Presionar el botón de encendido durante unos segundos para descargar la fuente.
- No abrir fuentes ni monitores.
- No usar herramientas metálicas dentro de la fuente.
- Trabajar con una sola mano cuando sea posible y evitar contacto con dos puntos de tensión.
- Usar herramientas aisladas y en buen estado.
- Retirar relojes, anillos y collares.
- No trabajar sobre pisos mojados.
- Verificar ausencia de tensión antes de tocar.
- En servidores, seguir el procedimiento de bloqueo y etiquetado del sitio.

### ESD

La **ESD (Electrostatic Discharge)** es una transferencia repentina de carga eléctrica. Una descarga imperceptible para una persona puede dañar un circuito integrado. El daño puede ser inmediato o latente: el equipo funciona y falla semanas después.

| Control | Cómo se aplica |
|---|---|
| Pulsera antiestática | Conectada a tierra o a una superficie metálica sin pintura |
| Mat antiestático | Sobre la mesa de trabajo, conectado a tierra |
| Bolsas ESD | Para transportar tarjetas y discos |
| Punto de conexión | Tocar el chasis metálico antes de manipular componentes |
| Humedad | Mantener el ambiente entre 40 % y 60 % de humedad relativa |
| Ropa | Evitar lana, seda y prendas que generen carga |
| Superficie | Mesa seca, limpia, sin alfombras ni plásticos |
| Manejo | Sujetar tarjetas por bordes, no tocar contactos ni pines |

La pulsera debe tener una resistencia de seguridad, normalmente alrededor de 1 MΩ, para limitar la corriente. No se usa pulsera mientras se trabaja con voltaje peligroso. En ese caso, primero se asegura la ausencia de tensión.

## Desarmado y armado

### Preparación

- Confirmar autorización, garantía y respaldo.
- Fotografiar el equipo y los cables.
- Etiquetar cables y tornillos.
- Usar un organizador de tornillos por etapa.
- Descargar ESD y conectar la pulsera.
- Trabajar en una superficie amplia y bien iluminada.
- Tener el manual de servicio del modelo.

### Orden de desarmado típico

1. Apagar, desconectar y descargar.
2. Retirar la tapa lateral o la tapa inferior.
3. Desconectar batería en laptop, si es accesible.
4. Retirar tarjetas de expansión.
5. Retirar unidades de almacenamiento.
6. Desconectar cables de alimentación y datos.
7. Retirar el disipador si se requiere.
8. Retirar la placa solo si es necesario.

### Orden de armado

1. Instalar la placa con separadores y tornillos.
2. Instalar CPU, memoria y disipador.
3. Instalar almacenamiento y tarjetas.
4. Conectar 24 pines, EPS, PCIe, SATA y front panel.
5. Ordenar cables para no bloquear el flujo de aire.
6. Revisar que no haya cables atrapados.
7. Encender sin cerrar para verificar POST.
8. Configurar BIOS/UEFI y arranque.
9. Cerrar y ejecutar prueba de estabilidad.
10. Documentar y entregar.

Los conectores tienen orientación y muescas. No se deben forzar. Un conector forzado puede dañar la placa o la fuente. Los tornillos se aprietan en cruz y solo hasta que la pieza quede firme; el torque excesivo rompe roscas y raja placas.

## Compatibilidad y reemplazo

| Componente | Verificación obligatoria |
|---|---|
| CPU | Socket, chipset, BIOS mínimo, disipador y TDP |
| RAM | DDR4/DDR5, ranura, capacidad máxima, canal y ECC |
| Fuente | Potencia, conectores, formato y certificación |
| GPU | Ranura PCIe, longitud, consumo, conectores y VRAM |
| SSD NVMe | Clave M.2, lanes PCIe, longitud y disipador |
| SSD SATA | Puerto SATA, cable de datos y alimentación |
| Placa madre | Factor de forma, socket, memoria y puertos |
| Batería de laptop | Modelo exacto, voltaje y número de parte |

Antes de comprar se consulta el manual y la lista de compatibilidad. Una actualización de BIOS puede agregar soporte de CPU, pero también puede retirar funciones o cambiar la configuración. Se documenta la versión y se prueba después.

## Documentación

Una ficha de mantenimiento debe incluir:

- Identificador del equipo y activo fijo.
- Marca, modelo y número de serie.
- Usuario, área, sede y ubicación.
- Fecha, técnico y tipo de mantenimiento.
- Estado inicial y hallazgos.
- Limpieza realizada, pasta y piezas reemplazadas.
- Temperaturas antes y después.
- Resultado de pruebas de RAM, disco y estabilidad.
- Fotos antes y después, sin datos sensibles.
- Observaciones, recomendaciones y conformidad del usuario.

```powershell
$equipo = [pscustomobject]@{
  Activo = 'AF-2026-0142'
  Equipo = $env:COMPUTERNAME
  Usuario = $env:USERNAME
  Fecha = (Get-Date).ToString('yyyy-MM-dd HH:mm')
  CPU = (Get-CimInstance Win32_Processor).Name
  RAM_GB = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 1)
  BIOS = (Get-CimInstance Win32_BIOS).SMBIOSBIOSVersion
  Disco = (Get-PhysicalDisk | Select-Object -First 1).FriendlyName
  SaludDisco = (Get-PhysicalDisk | Select-Object -First 1).HealthStatus
  UltimoArranque = (Get-CimInstance Win32_OperatingSystem).LastBootUpTime
}
$equipo | Format-List
$equipo | Export-Csv .\mantenimiento.csv -NoTypeInformation -Encoding UTF8
```

Antes de una intervención se puede crear un punto de restauración si System Protection está habilitado:

```powershell
Checkpoint-Computer -Description "Antes de mantenimiento" -RestorePointType 'MODIFY_SETTINGS'
Get-ComputerRestorePoint | Select-Object -Last 3
```

`Checkpoint-Computer` puede fallar si la protección del sistema está desactivada o si se creó un punto en las últimas 24 horas. No es un respaldo de datos.

Prueba de estabilidad y temperatura:

```powershell
Get-Counter '\Processor(_Total)\% Processor Time' -SampleInterval 1 -MaxSamples 10 |
  Select-Object -ExpandProperty CounterSamples |
  Select-Object CookedValue
Get-CimInstance Win32_Processor | Select-Object LoadPercentage
Get-PhysicalDisk | Select-Object FriendlyName, HealthStatus, OperationalStatus
```

En Windows en español, los nombres de los contadores están localizados. `Get-Counter -ListSet *` lista los conjuntos disponibles y permite ajustar la ruta antes de medir.

Las lecturas deben interpretarse con una carga controlada. Un equipo en reposo no demuestra estabilidad; se ejecuta una prueba de carga moderada y se observa temperatura, ruido y eventos.

## Casos de uso empresariales

**Caso A: laptop que se apaga por temperatura.** `WS-AQP-011` se apaga al videollamada. El reporte de batería es aceptable. Se limpia el ventilador, se cambia pasta térmica y se verifica que el disipador esté bien montado. La temperatura bajo carga baja de 97 °C a 79 °C. Se documenta y se recomienda limpieza cada seis meses.

**Caso B: mantenimiento de 20 equipos.** Andes programa cuatro equipos por viernes. Cada intervención dura 60 a 90 minutos. Se detectan tres discos con advertencia SMART y un ventilador ruidoso. Se reemplazan los discos después de respaldar y se actualiza el inventario. La operación no se detiene porque se trabaja por lotes y con equipos de respaldo.

**Caso C: ensamble de una estación de diseño.** Se verifica socket, memoria, GPU y fuente antes de comprar. Durante el armado se descubre que la GPU no cabe por la longitud. Se cambia el gabinete antes de continuar. La prueba de POST confirma que todos los componentes son detectados.

**Caso D: reemplazo de disco sin pérdida.** Un SSD SATA presenta errores. Se respalda la información, se clona el sistema con una herramienta del fabricante o se reinstala, se verifica el arranque y se conserva el disco anterior durante una semana. Luego se sanitiza y se recicla.

## Diagnóstico de problemas durante el mantenimiento

| Síntoma | Causa probable | Solución |
|---|---|---|
| No enciende después del armado | Cable, RAM o botón | Revisar 24 pines, EPS, RAM y front panel |
| Pantalla negra | GPU mal asentada o cable | Reseat y probar otra salida |
| Ventilador ruidoso | Aspa dañada, cable o rodamiento | Revisar y reemplazar |
| Temperatura alta | Pasta, montaje o flujo de aire | Repastar y ordenar cables |
| RAM no detectada | Ranura o tipo incorrecto | Revisar manual y probar módulo |
| Disco no aparece | Cable, BIOS o NVMe | Revisar conexión y configuración |
| Sistema inestable | Memoria, fuente o controlador | Pruebas específicas y eventos |
| Tornillo barrido | Torque excesivo | Usar extractor y reemplazar |

## Buenas prácticas y seguridad

- Planificar el mantenimiento con el usuario y el área.
- Respaldar antes de abrir o cambiar componentes.
- Usar pulsera y mat antiestático.
- Desconectar y descargar la energía.
- No abrir fuentes, monitores ni baterías.
- Seguir el manual de servicio del modelo.
- Fotografiar antes de desconectar.
- No forzar conectores ni tornillos.
- Mantener los tornillos organizados.
- Verificar POST antes de cerrar el gabinete.
- Probar estabilidad y temperaturas al finalizar.
- Documentar y firmar la conformidad.

## Errores que debe evitar un profesional

- Limpiar con aspiradora doméstica cerca de la placa.
- Rociar limpiador directamente sobre la pantalla.
- Usar pasta térmica en exceso o dejar el disipador flojo.
- Trabajar sin ESD en una alfombra.
- Abrir una fuente para "revisar" los capacitores.
- Forzar la CPU en el socket.
- Apretar tornillos hasta deformar la placa.
- Olvidar conectar el EPS de CPU o el PCIe de la GPU.
- Cerrar el gabinete sin probar POST.
- Entregar el equipo sin actualizar el inventario.
- Dar de baja un disco sin sanitizar.

## Ejemplo práctico guiado

**Situación:** mantenimiento semestral de `WS-LIM-020`, una laptop de gerencia con 18 meses de uso. El usuario reporta calor y ruido.

**Paso 1. Preparación.** Se confirma la garantía, se respalda el perfil y se agenda una ventana de dos horas. Se reúnen pulsera, mat, destornilladores, aire comprimido, pasta y paño.

**Paso 2. Registro inicial.**

```powershell
Get-CimInstance Win32_BIOS | Select-Object SerialNumber, SMBIOSBIOSVersion
Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus
powercfg /batteryreport /output C:\SoporteTI\Lab02\bateria-antes.html
```

**Paso 3. Desarmado.** Se apaga, se desconecta y se descarga. Se retira la tapa inferior según el manual, se desconecta la batería y se fotografían los cables. Se retira el ventilador y se limpia el polvo con brocha y aire sujetando las aspas.

**Paso 4. Pasta térmica.** Se retira el disipador, se limpia la CPU y la base con alcohol isopropílico, se aplica pasta nueva y se monta en cruz. Se reconecta el ventilador.

**Paso 5. Armado y prueba.** Se conecta la batería, se cierra la tapa y se enciende. Se verifica POST, teclado, touchpad, puertos USB, WiFi y audio. Se mide temperatura en reposo y con carga moderada.

**Paso 6. Documentación.** Se registran temperaturas antes y después, pasta utilizada, hallazgos, número de serie y conformidad del usuario. Se actualiza la ficha y se programa el próximo mantenimiento.

## Preguntas de repaso conceptual

1. ¿Qué tareas incluye el mantenimiento preventivo además de limpiar?
2. ¿Cómo se planifica el mantenimiento de una flota sin detener la operación?
3. ¿Por qué se debe sujetar el ventilador al aplicar aire comprimido?
4. ¿Qué riesgos tiene la pasta de metal líquido?
5. ¿Qué es ESD y cómo se previene?
6. ¿Por qué no se debe abrir una fuente?
7. ¿Cuál es el orden seguro para desarmar y armar un equipo?
8. ¿Qué se verifica antes de reemplazar una CPU o una memoria?
9. ¿Qué debe contener una ficha de mantenimiento?
10. ¿Cómo se demuestra que el equipo quedó estable después de la intervención?

## Referencias

- [ESD Association](https://www.esda.org/) — ESD Association. Consultado: 2026-12-11.
- [Electrical Safety](https://www.osha.gov/electrical) — OSHA. Consultado: 2026-12-11.
- [Control of Hazardous Energy (Lockout/Tagout)](https://www.osha.gov/control-hazardous-energy) — OSHA. Consultado: 2026-12-11.
- [Checkpoint-Computer](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/checkpoint-computer) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-ComputerRestorePoint](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/get-computerrestorepoint) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-Counter](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.diagnostics/get-counter) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-PhysicalDisk](https://learn.microsoft.com/en-us/powershell/module/storage/get-physicaldisk) — Microsoft Learn. Consultado: 2026-12-11.
- [powercfg command-line options](https://learn.microsoft.com/en-us/windows-hardware/design/device-experiences/powercfg-command-line-options) — Microsoft Learn. Consultado: 2026-12-11.
- [NIST SP 800-88 Rev. 1](https://csrc.nist.gov/pubs/sp/800/88/r1/final) — NIST. Consultado: 2026-12-11.
- [UEFI Specifications](https://uefi.org/specifications) — UEFI Forum. Consultado: 2026-12-11.
