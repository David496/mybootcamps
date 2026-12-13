# Lección 02: Videoconferencia, salas y equipos AV

## Introducción y objetivos

Una sala de reuniones es un sistema, no un conjunto de aparatos independientes. La cámara, los micrófonos, el procesador de audio, la pantalla, el proyector, la computadora de sala y la plataforma de videoconferencia deben funcionar juntos. Cuando una reunión con un cliente empieza y "no se escucha" o "no se ve", el costo no es solo técnico: se pierde credibilidad y tiempo de varias personas a la vez.

Esta lección explica la arquitectura de una sala de videoconferencia, los dispositivos que la componen, la configuración básica de audio y video, y un método de soporte aplicable a Microsoft Teams Rooms y a otras plataformas. Al finalizar, el estudiante podrá:

- Identificar cada componente de una sala y su función.
- Preparar y verificar una sala antes de una reunión crítica.
- Diagnosticar fallas de cámara, micrófono, altavoz, pantalla y proyector.
- Documentar la sala y escalar con evidencia al especialista AV o al fabricante.

## Qué es una sala de videoconferencia

Una sala de videoconferencia es un espacio equipado para que varias personas participen en una reunión remota con audio y video de calidad aceptable. Se diferencia de una computadora con webcam en que usa micrófonos y altavoces con cobertura para varias personas, una cámara con encuadre amplio, una pantalla grande y un sistema de control simplificado.

En una empresa como Andes Soluciones S.A.C. suelen existir tres tipos de espacios:

- **Sala informal o huddle room**: 2 a 4 personas, pantalla grande, barra de videoconferencia o cámara con micrófono integrado.
- **Sala de reuniones estándar**: 6 a 10 personas, cámara PTZ, micrófonos de mesa o techo, altavoces y computadora de sala.
- **Sala de directorio o auditorio**: 12 o más personas, múltiples micrófonos, DSP, cámaras, pantallas duales, control de sala y soporte dedicado.

Los rangos son orientativos: la capacidad real depende del área, la acústica, la distribución y la normativa de seguridad de cada edificio.

## Arquitectura de una sala

```mermaid
flowchart LR
  CAM[Cámara USB/IP] --> PC[Computadora de sala<br/>Teams Rooms]
  MIC[Micrófonos] --> DSP[DSP / interfaz de audio]
  DSP --> PC
  PC --> DSP
  DSP --> SPK[Altavoces]
  PC --> DISP[Pantalla o proyector]
  PC --> RED[Switch de sala<br/>VLAN AV]
  RED --> FW[Firewall]
  FW --> TEAMS[Microsoft Teams]
  CTRL[Panel de control] --> PC
  HDMI[Fuente HDMI<br/>portátil] --> SWI[Switcher / extensor]
  SWI --> DISP
```

### Cadena de video

1. La cámara captura la imagen y la entrega por USB o por red IP.
2. La computadora de sala recibe el video y lo envía a la plataforma.
3. La plataforma devuelve el video de los participantes remotos.
4. La computadora entrega la imagen a la pantalla o al proyector.
5. Si hay una fuente local, como un portátil, un switcher o un extensor HDMI selecciona la entrada y la muestra.

### Cadena de audio

1. Los micrófonos capturan la voz de la sala.
2. El DSP o interfaz de audio aplica ganancia, cancelación de eco, supresión de ruido y mezcla.
3. La computadora envía el audio a la plataforma.
4. El audio remoto llega a la computadora y se reproduce por los altavoces.
5. El DSP debe evitar que el sonido de los altavoces vuelva a entrar por los micrófonos.

La separación entre captura y reproducción es clave. Si el micrófono está demasiado cerca del altavoz, la cancelación de eco no siempre puede compensar la realimentación. La ubicación física es parte del diseño técnico.

## Dispositivos y sus funciones

| Dispositivo | Función | Punto de falla habitual |
|---|---|---|
| Cámara | Captura la imagen de la sala. | Cable USB, puerto, controlador, obturador de privacidad. |
| Micrófono de mesa | Captura voz de participantes cercanos. | Batería, cable, silencio activado, cobertura insuficiente. |
| Micrófono de techo | Cobertura amplia y menos cables visibles. | Instalación, DSP, configuración de mezcla. |
| DSP | Procesa audio, eco, ruido y mezcla. | Configuración, firmware, entrada/salida equivocada. |
| Altavoces | Reproducen el audio remoto. | Volumen, amplificador, cableado, zona. |
| Pantalla | Muestra video, contenido y participantes. | Entrada, resolución, EDID, CEC. |
| Proyector | Proyecta imagen en sala grande. | Lámpara, filtro, señal, enfoque, temperatura. |
| Computadora de sala | Ejecuta Teams Rooms y controla periféricos. | Actualizaciones, sesión, USB, red. |
| Panel de control | Inicia, silencia, ajusta volumen y comparte. | Red, emparejamiento, batería. |
| Switcher / extensor | Selecciona y transporta señales. | EDID, HDCP, cable, alimentación. |
| Barra de videoconferencia | Integra cámara, micrófono y altavoz. | USB, firmware, cobertura. |

## Cámaras: selección y encuadre

Para elegir una cámara se consideran:

- **Campo de visión (FOV)**: una sala ancha necesita más campo de visión o capacidad PTZ.
- **Resolución**: 1080p es suficiente para la mayoría de salas; 4K aporta margen para recortes y autoframing.
- **Zoom**: óptico si se necesita enfocar personas lejanas; el zoom digital pierde detalle.
- **Autoframing**: encuadra automáticamente a quienes hablan; útil en salas medianas, pero puede distraer.
- **Conexión**: USB 3.0 para video sin compresión excesiva; IP para instalaciones distribuidas.
- **Privacidad**: obturador físico o indicador visible de cámara activa.

Una cámara 4K conectada por USB 2.0 puede entregar menos resolución o menos cuadros por segundo. Revise el ancho de banda del puerto, la longitud del cable y si hay un hub intermedio. Para distancias largas se usan extensores USB activos o soluciones IP, no cables pasivos fuera de especificación.

## Micrófonos, altavoces y acústica

La inteligibilidad depende de la relación entre voz y ruido. Un micrófono bien configurado en una sala con reverberación alta seguirá sonando mal. Recomendaciones:

- Cubra la zona de conversación con micrófonos; evite que una persona tenga que gritar.
- Separe micrófonos y altavoces; oriente los micrófonos hacia las personas y no hacia los altavoces.
- Ajuste la ganancia para que la voz normal llegue al nivel adecuado sin saturar.
- Active cancelación de eco y supresión de ruido solo después de verificar que no degradan la voz.
- Controle el volumen de la sala; un volumen excesivo aumenta el eco y la fatiga.
- Revise ruido de HVAC, fluorescentes, ascensores y equipos cercanos.
- Use paneles absorbentes o cortinas en salas con vidrio y superficies duras si el eco es evidente.

El técnico no necesita ser ingeniero acústico, pero sí debe reconocer cuándo el problema es físico y no se resuelve con un reinicio.

## Pantallas y proyectores

### Pantallas

- Confirme la resolución nativa y la relación de aspecto.
- Use la entrada correcta y desactive el overscan si recorta la imagen.
- Configure la pantalla como extendida o duplicada según el uso.
- Revise EDID: una pantalla que no informa capacidades puede limitar la resolución.
- CEC puede encender o apagar equipos, pero su comportamiento varía; úselo con cuidado.
- Para contenido, verifique HDCP cuando la fuente lo requiera; no intente evadir protecciones.

### Proyectores

- Revise encendido, lámpara o fuente láser, filtro y temperatura.
- Confirme la entrada seleccionada y el cable.
- Ajuste enfoque, zoom, keystone y posición.
- Verifique la resolución de salida y la relación de aspecto.
- En instalaciones fijas, documente distancia, tamaño de imagen y entrada usada.
- Si la imagen se ve pero no hay audio, revise la salida de audio de la fuente y el amplificador.

| Síntoma de proyector | Causa probable | Verificación |
|---|---|---|
| Sin señal | Entrada incorrecta, cable o resolución | Cambiar entrada y probar otro cable. |
| Imagen borrosa | Enfoque o lente sucia | Ajustar enfoque y limpiar según manual. |
| Colores incorrectos | Cable, conexión o configuración | Probar otro cable y otra fuente. |
| Se apaga solo | Temperatura, filtro o lámpara | Revisar ventilación y avisos. |
| Imagen recortada | Overscan o relación de aspecto | Ajustar escala en pantalla o fuente. |
| Sin audio | Fuente o salida equivocada | Revisar mezclador y altavoces. |

## Microsoft Teams Rooms

Microsoft Teams Rooms es una solución de sala que integra una cuenta de recurso, una licencia adecuada, hardware certificado y una aplicación de sala. La versión Windows y la versión Android tienen consolas y capacidades diferentes; verifique siempre la documentación vigente antes de comprar o actualizar.

Elementos típicos:

- Cuenta de recurso de sala con buzón y calendario.
- Licencia de Teams Rooms Pro o Basic, según las funciones requeridas y la oferta vigente.
- Computadora o appliance certificado.
- Cámara, micrófonos, altavoces y pantallas compatibles.
- Red cableada con acceso a Microsoft 365 y calidad suficiente.
- Panel de control o consola de sala.
- Herramientas de administración, como el portal de Pro Management y el centro de administración de Teams.

La cuenta de sala no debe usarse como cuenta personal. Debe tener mínimo privilegio, contraseña administrada, registro de auditoría y un proceso claro de cambio de responsible. El calendario de la sala se alimenta de las reuniones creadas por los usuarios; una reunión que no aparece puede ser un problema de calendario, de licencia o de sincronización, no de la cámara.

## Red para salas de colaboración

Requisitos recomendados:

- Conexión cableada para la computadora de sala; Wi-Fi solo como respaldo autorizado.
- VLAN separada para dispositivos AV, con reglas de firewall documentadas.
- Salida a Internet estable, sin proxies que rompan el tráfico de medios.
- QoS para video y voz, con prioridad coherente en switches y router.
- NTP y DNS correctos; los certificados y la autenticación dependen de la hora.
- Certificados raíz actualizados en el equipo de sala.
- Ancho de banda suficiente para la cantidad de salas y la calidad configurada.

Como referencia de planificación, una sala con video HD puede requerir del orden de 2 a 4 Mbps simétricos, además de margen para contenido y actualizaciones. No es una cifra contractual: depende de la plataforma, la resolución, el número de participantes y la política de la organización. Para varias salas, sume la demanda y agregue margen de enlace.

```mermaid
flowchart TD
  A[Reunión con problemas] --> B{¿La sala inicia sesión?}
  B -- No --> C[Cuenta, licencia, calendario y red]
  B -- Sí --> D{¿Hay video local?}
  D -- No --> E[Cámara, USB, obturador y aplicación]
  D -- Sí --> F{¿Hay audio local?}
  F -- No --> G[Micrófono, DSP, silencio y dispositivo predeterminado]
  F -- Sí --> H{¿Los remotos ven y escuchan?}
  H -- No --> I[Red, firewall, QoS y plataforma]
  H -- Sí --> J[Revisar contenido, pantalla y controles]
```

## Procedimiento: preparar una sala de reuniones

**Objetivo**: dejar la sala lista para una reunión, con audio, video, pantalla y sesión verificados.

**Requisitos**: acceso físico, credenciales de administración autorizadas, lista de equipos, red operativa y ventana de prueba.

**Preparación**:

1. Confirme la reunión, el horario y la plataforma.
2. Revise que la sala esté reservada y que la cuenta tenga calendario activo.
3. Verifique que la sala no esté en mantenimiento.
4. Prepare un usuario de prueba o coordine con el organizador.
5. Tenga a mano el inventario de la sala y los contactos de soporte.

**Pasos**:

1. Encienda la sala y espere a que la computadora de sala inicie sesión.
2. Confirme que la pantalla muestra la interfaz de la plataforma.
3. Revise que la cámara aparezca y que el obturador esté abierto.
4. Confirme el micrófono predeterminado y hable desde el extremo más lejano de la mesa.
5. Reproduzca una prueba de audio y verifique el volumen de los altavoces.
6. Inicie una reunión de prueba con un colega remoto.
7. Confirme video local, video remoto, audio en ambos sentidos y uso compartido.
8. Pruebe el cambio de entrada local si la sala tiene HDMI.
9. Silencie y reactive el micrófono; confirme que el indicador cambia.
10. Cierre la reunión y deje la sala en el estado de reposo definido.

**Verificación**:

- El usuario remoto ve la sala y escucha a los participantes.
- Los participantes ven y escuchan al usuario remoto.
- El contenido compartido se ve nítido y sin recortes.
- El control de volumen y silencio responde.
- No hay eco ni realimentación.
- La sala vuelve al estado inicial y no queda una sesión abierta.

**Errores posibles**: dispositivo predeterminado equivocado, cámara ocupada por otra aplicación, micrófono silenciado, cuenta sin licencia, firewall bloqueando medios, pantalla en la entrada incorrecta.

## Diagnóstico de problemas de audio y video

### Video

| Síntoma | Comprobación | Causa frecuente | Acción |
|---|---|---|---|
| Cámara no aparece | Administrador de dispositivos, cable, puerto | USB, controlador o alimentación | Probar otro cable y puerto; reinstalar controlador. |
| Imagen negra | Obturador, lente, aplicación | Privacidad o cámara ocupada | Abrir obturador; cerrar otras apps. |
| Imagen congelada | USB, red, CPU | Ancho de banda o conflicto | Reducir resolución; probar otro puerto. |
| Colores extraños | Cable, formato, controlador | Señal o configuración | Probar otra fuente y otro cable. |
| Pantalla sin señal | Entrada, cable, EDID | Fuente o resolución | Cambiar entrada; probar resolución menor. |
| Proyector apagado | Energía, lámpara, temporizador | Falla de hardware o configuración | Revisar avisos y mantenimiento. |

### Audio

| Síntoma | Comprobación | Causa frecuente | Acción |
|---|---|---|---|
| No me escuchan | Micrófono predeterminado, silencio, ganancia | Dispositivo o mute | Seleccionar micrófono correcto y reactivar. |
| No escucho | Volumen, salida, altavoz | Salida equivocada o mute | Elegir altavoz correcto; probar tono. |
| Eco | Ubicación y volumen | Realimentación | Bajar volumen; separar micrófono y altavoz. |
| Audio metálico | Red, DSP, codec | Pérdida o procesamiento | Revisar QoS, cable y configuración del DSP. |
| Ruido constante | Fuente externa | HVAC, interferencia | Identificar y aislar la fuente. |
| Volumen bajo | Ganancia o cobertura | Micrófono lejano | Ajustar ganancia o agregar micrófono. |
| Audio duplicado | Dos rutas activas | DSP y USB simultáneos | Dejar una sola ruta de audio. |

### Comandos de diagnóstico en Windows

```powershell
# Dispositivos de cámara y audio
Get-PnpDevice -Class Camera | Format-Table FriendlyName, Status, InstanceId
Get-PnpDevice -Class AudioEndpoint | Format-Table FriendlyName, Status
Get-PnpDevice -Status Error | Format-Table FriendlyName, Class, Status

# Dispositivos de sonido y video
Get-CimInstance Win32_SoundDevice | Format-Table Name, Status
Get-CimInstance Win32_VideoController | Format-Table Name, DriverVersion, CurrentHorizontalResolution, CurrentVerticalResolution

# Red
Get-NetAdapter | Format-Table Name, Status, LinkSpeed
Get-NetIPConfiguration
Resolve-DnsName teams.microsoft.com
Test-NetConnection teams.microsoft.com -Port 443

# Eventos recientes del sistema
Get-WinEvent -LogName System -MaxEvents 50 |
  Where-Object LevelDisplayName -in @('Error', 'Warning') |
  Format-Table TimeCreated, Id, LevelDisplayName, ProviderName

# Evitar que la sala entre en suspensión durante una reunión
powercfg /requests

# Informe de hardware y controladores
dxdiag /t "$env:TEMP\dxdiag-sala.txt"
```

En Windows 11, el Administrador de dispositivos y la configuración de sonido permiten ver el estado de los dispositivos y probar entradas y salidas. En Teams Rooms, muchas opciones están bloqueadas por diseño; no intente instalar software general ni cambiar la configuración del sistema fuera del procedimiento aprobado.

### Registros y plataforma

- Revise el historial de la reunión y los diagnósticos disponibles en el centro de administración.
- Confirme la salud del dispositivo en el portal de administración de salas.
- Verifique la versión de la aplicación y del firmware.
- Recopile fecha, hora, sala, usuario, plataforma, dispositivo afectado y pasos realizados.
- Si el problema es de un participante remoto, no cambie la sala: confirme primero su audio y su red.

## Buenas prácticas y seguridad

- Mantenga un inventario actualizado por sala, con modelo, serie, MAC/IP, firmware y garantía.
- Etiquete cables y puertos; documente la entrada HDMI y el extensor.
- Bloquee el acceso físico a puertos de administración y evite dejar cables sueltos.
- Use una cuenta de sala con mínimo privilegio y sin buzón personal.
- Aplique actualizaciones en ventanas aprobadas y pruebe antes en una sala piloto.
- No conecte dispositivos USB desconocidos a la computadora de sala.
- Cubra la cámara cuando no esté en uso si la sala lo permite.
- Avise a los participantes cuando se grabe o transmita una reunión.
- No publique capturas con nombres de participantes, correos o contenidos confidenciales.
- Mantenga un plan de contingencia: teléfono de la sala, enlace de reunión alternativo y contacto de soporte.

## Errores que debe evitar un profesional

1. Reinstalar la aplicación antes de revisar el cable y el dispositivo predeterminado.
2. Cambiar la resolución del proyector sin conocer la resolución nativa.
3. Usar un hub USB sin alimentación para cámara y micrófono.
4. Dejar dos micrófonos o dos rutas de audio activas y provocar eco.
5. Probar solo el video y no verificar el audio de ida y vuelta.
6. Reiniciar la sala durante una reunión sin avisar.
7. Suponer que un problema de sala es de Teams cuando el calendario no tiene la reunión.
8. Conectar un portátil sin revisar HDCP, resolución o adaptador.
9. Documentar la sala solo por número y no por ubicación y equipos.
10. Compartir la contraseña de la cuenta de sala en un grupo de chat.

## Ejemplo práctico guiado

**Situación**: faltan cinco minutos para una reunión con un cliente en la sala de directorio. El proyector muestra "Sin señal" y el equipo de sala sí está encendido.

**Diagnóstico**:

1. Se confirma que la computadora de sala está en la pantalla de Teams y que la reunión existe.
2. Se revisa el proyector: está encendido, en la entrada HDMI 2.
3. Se cambia a HDMI 1 y aparece la imagen de la computadora de sala. La entrada estaba mal seleccionada.
4. Se prueba el audio: el micrófono está silenciado en el panel de la sala. Se reactiva.
5. Se inicia una prueba con un colega y se confirma audio y video.
6. Se documenta el cambio de entrada y se deja una etiqueta en el control.

**Lección**: el incidente no era de red ni de Teams. La verificación inicial de entrada, silencio y dispositivos habría evitado la interrupción. La sala debe tener una lista de verificación visible y una prueba previa para reuniones críticas.

## Preguntas de repaso

1. ¿Cuál es la diferencia entre un huddle room y una sala de directorio?
2. ¿Qué función cumple un DSP en la cadena de audio?
3. ¿Por qué una cámara 4K puede rendir menos si se conecta por USB 2.0?
4. ¿Qué es EDID y por qué puede causar una pantalla sin señal?
5. ¿Qué revisaría primero si los participantes remotos no escuchan a la sala?
6. ¿Cómo se evita el eco en una sala pequeña?
7. ¿Qué diferencia hay entre un problema de calendario y un problema de cámara en Teams Rooms?
8. ¿Qué evidencia debe incluir un ticket de sala AV?
9. ¿Por qué la VLAN AV y la QoS importan en videoconferencia?
10. ¿Qué precauciones de privacidad debe tomar antes de grabar una reunión?

## Referencias

- [Microsoft Teams Rooms](https://learn.microsoft.com/en-us/microsoftteams/rooms/) — Documentación oficial. Consultado: 2026-12-11.
- [Prepare your network for Microsoft Teams](https://learn.microsoft.com/en-us/microsoftteams/prepare-network) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft 365 URLs and IP address ranges](https://learn.microsoft.com/en-us/microsoft-365/enterprise/urls-and-webendpoints) — Documentación oficial. Consultado: 2026-12-11.
- [Teams Rooms Pro Management portal](https://learn.microsoft.com/en-us/microsoftteams/rooms/rooms-pro-management) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Teams Rooms requirements](https://learn.microsoft.com/en-us/microsoftteams/rooms/requirements) — Documentación oficial. Consultado: 2026-12-11.
- [HDMI Licensing Administrator](https://www.hdmi.org/) — Documentación oficial del estándar. Consultado: 2026-12-11.
- [USB Implementers Forum](https://www.usb.org/) — Documentación oficial del estándar. Consultado: 2026-12-11.

## Navegación

- [Volver al README del módulo](README.md)
- [Lección 01: VoIP, SIP y QoS](01-voip-sip-qos.md)
- [Laboratorio del módulo](LABORATORIO.md)
