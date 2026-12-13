# Módulo 19: Telefonía IP y colaboración

La voz dejó de ser un servicio de infraestructura separado del resto de la red. Hoy comparte switches, enlaces, direccionamiento IP y políticas de seguridad con los sistemas de datos, y al mismo tiempo sostiene reuniones, atención al cliente y coordinación interna. Este módulo prepara para operar y dar soporte a telefonía IP, salas de videoconferencia y dispositivos de colaboración en una empresa como Andes Soluciones S.A.C.

## Introducción

En una pyme peruana es habitual que la misma persona que atiende tickets de Windows reciba llamadas porque "la extensión no suena", porque "no me escuchan en la reunión" o porque "el proyector de la sala no muestra la imagen". La telefonía IP y las salas AV (audio y video) son servicios visibles: cuando fallan, interrumpen ventas, reuniones con clientes y coordinación con proveedores. El técnico de soporte debe saber distinguir si el problema está en el teléfono, en la red, en la central, en el proveedor del enlace SIP o en el equipo de la sala.

La telefonía tradicional usaba cableado dedicado y una central analógica o digital. La telefonía IP transporta la voz en paquetes sobre la misma red de datos. Eso reduce costos y facilita la administración, pero introduce dependencias nuevas: sin DHCP el teléfono no arranca, sin QoS una descarga puede degradar el audio, sin NTP los registros quedan con hora incorrecta y un firewall mal configurado puede permitir la señalización SIP y bloquear el audio RTP.

Las salas de reuniones siguen la misma lógica. Un sistema de videoconferencia combina una computadora o appliance, una cámara, micrófonos, altavoces, pantalla o proyector y conectividad a Microsoft Teams u otra plataforma. El soporte de salas exige método: comprobar energía, red, periféricos, sesión, audio de entrada y salida, y finalmente la plataforma. Cambiar cables al azar o reinstalar software sin diagnóstico alarga la interrupción.

Este módulo no convierte al estudiante en ingeniero de telecomunicaciones. Lo prepara para operar, documentar y resolver la mayoría de incidentes de primer y segundo nivel, y para escalar con evidencia al especialista o al proveedor cuando corresponda.

## Objetivos de aprendizaje

Al terminar el módulo, el estudiante será capaz de:

1. Explicar el flujo básico de una llamada VoIP y ubicar sus componentes: teléfono, central IP, trunk SIP, SBC y red.
2. Configurar una extensión y un teléfono IP o softphone en un entorno de laboratorio, verificando registro y llamadas en ambos sentidos.
3. Identificar los puertos y protocolos de SIP, RTP, RTCP, TFTP, NTP y DHCP usados por telefonía IP.
4. Aplicar criterios de QoS para voz y video, reconociendo DSCP, CoS, VLAN de voz y límites de ancho de banda.
5. Diagnosticar problemas de audio con capturas de tráfico, pruebas de red y revisión de codecs, NAT y firewall.
6. Describir la arquitectura de una sala de videoconferencia y los periféricos que la componen.
7. Ejecutar una lista de verificación de soporte para salas AV y Teams Rooms, documentando hallazgos y escalamiento.
8. Producir documentación operativa: inventario de extensiones, plano de sala, registro de Incidencias y procedimiento de atención.

## Conocimientos previos

Se asume que el estudiante completó o domina los siguientes temas:

- Modelo TCP/IP, direccionamiento IPv4, máscara, puerta de enlace, DNS y DHCP.
- VLAN, trunk 802.1Q y switching básico.
- Diagnóstico de red con `ping`, `tracert`, `ipconfig`, `Test-NetConnection` y captura de paquetes.
- Windows 10/11 y Windows Server en nivel de operación.
- Microsoft 365 y Microsoft Teams en nivel de usuario y administración básica.
- Lectura de documentación técnica y elaboración de tablas.

Si falta alguno, conviene repasar los módulos 04, 05 y 08 antes de continuar.

## Alcance y límites

El módulo cubre:

- Operación y soporte de telefonía IP en una red empresarial pequeña o mediana.
- Configuración de extensiones, teléfonos IP, softphones y troncales SIP.
- Calidad de servicio, segmentación y diagnóstico de voz.
- Salas de videoconferencia, periféricos AV, Teams Rooms y soporte de reuniones.
- Inventario, documentación y atención de incidentes de estos servicios.

No cubre:

- Diseño de red de operador, interconexión SS7 ni numeración telefónica pública.
- Ingeniería acústica de salas ni certificación de instalaciones eléctricas.
- Configuración avanzada de plataformas propietarias específicas.
- Compras de equipos, negociación de contratos con operadores o aspectos legales de telecomunicaciones.

Cuando el caso exceda estos límites, el estudiante debe documentar, contener el impacto y escalar.

## Lecciones del módulo

1. [VoIP, SIP y QoS](01-voip-sip-qos.md): fundamentos de voz sobre IP, señalización SIP, transporte RTP, puertos, codecs, VLAN de voz y calidad de servicio.
2. [Videoconferencia, salas y equipos AV](02-videoconferencia-salas-av.md): arquitectura de salas, cámaras, micrófonos, pantallas, proyectores, Teams Rooms y soporte de reuniones.

El trabajo práctico integrador está en [LABORATORIO.md](LABORATORIO.md).

## Mapa de contenidos

| Tema | Qué responde | Archivo |
|---|---|---|
| VoIP y señalización | ¿Cómo viaja una llamada por la red? | [01-voip-sip-qos.md](01-voip-sip-qos.md) |
| SIP y SDP | ¿Cómo se registra y negocia un teléfono? | [01-voip-sip-qos.md](01-voip-sip-qos.md) |
| RTP y codecs | ¿Cómo se transporta y comprime el audio? | [01-voip-sip-qos.md](01-voip-sip-qos.md) |
| Puertos y firewall | ¿Qué debe permitir la red para voz? | [01-voip-sip-qos.md](01-voip-sip-qos.md) |
| QoS y VLAN de voz | ¿Cómo se protege la calidad del audio? | [01-voip-sip-qos.md](01-voip-sip-qos.md) |
| Diagnóstico de voz | ¿Por qué no se escucha o se corta? | [01-voip-sip-qos.md](01-voip-sip-qos.md) |
| Salas de videoconferencia | ¿Qué equipos forman una sala? | [02-videoconferencia-salas-av.md](02-videoconferencia-salas-av.md) |
| Cámaras y micrófonos | ¿Cómo se captura y reproduce el audio/video? | [02-videoconferencia-salas-av.md](02-videoconferencia-salas-av.md) |
| Pantallas y proyectores | ¿Cómo se presenta la imagen? | [02-videoconferencia-salas-av.md](02-videoconferencia-salas-av.md) |
| Teams Rooms | ¿Cómo se administra una sala Microsoft Teams? | [02-videoconferencia-salas-av.md](02-videoconferencia-salas-av.md) |
| Soporte de salas | ¿Cómo se atiende una reunión fallida? | [02-videoconferencia-salas-av.md](02-videoconferencia-salas-av.md) |
| Práctica integral | ¿Cómo se monta y verifica el servicio? | [LABORATORIO.md](LABORATORIO.md) |

## Herramientas y licenciamiento

| Herramienta | Uso | Licenciamiento / nota |
|---|---|---|
| Wireshark | Captura y análisis de SIP/RTP | GPLv2, gratuito |
| tshark | Captura por línea de comandos | GPLv2, incluido con Wireshark |
| Asterisk | Central IP de laboratorio | GPLv2, gratuito |
| FreePBX | Interfaz de administración sobre Asterisk | GPLv2, gratuito |
| 3CX | Central IP comercial | Licencia comercial; verificar edición vigente |
| Teléfonos Yealink, Grandstream, Poly | Endpoints SIP | Firmware y licencias del fabricante |
| Softphones | Cliente SIP para pruebas | Varía; usar software legal y vigente |
| iperf3 | Pruebas de rendimiento y jitter | BSD, gratuito |
| Microsoft Teams | Reuniones y salas | Requiere licencia Microsoft 365 |
| Microsoft Teams Rooms | Sala de reuniones | Requiere licencia y hardware compatibles |
| Audacity | Análisis y edición de audio | GPLv2, gratuito |

No se deben usar herramientas sin autorización sobre redes de producción. Una captura de tráfico puede contener audio, números marcados y datos personales; trátela como información confidencial.

## Conceptos fundamentales

- **VoIP (Voice over IP)**: transporte de voz en paquetes IP.
- **SIP (Session Initiation Protocol)**: protocolo de señalización para iniciar, modificar y terminar sesiones.
- **RTP (Real-time Transport Protocol)**: transporte del audio y video en tiempo real.
- **RTCP**: control y estadísticas de la sesión RTP.
- **SDP (Session Description Protocol)**: descripción de medios, direcciones, puertos y codecs dentro de SIP.
- **Central IP o IP PBX**: sistema que gestiona extensiones, troncales, buzones y reglas de llamada.
- **Trunk SIP**: enlace lógico con un proveedor o con otra sede.
- **Extensión**: número interno asociado a un usuario o dispositivo.
- **Codec**: algoritmo de compresión de voz, por ejemplo G.711, G.722 u Opus.
- **MOS (Mean Opinion Score)**: estimación de calidad percibida, en escala de 1 a 5.
- **Jitter**: variación del retardo entre paquetes.
- **QoS**: priorización del tráfico para reducir pérdida, retardo y jitter.
- **DSCP**: marca de prioridad en la cabecera IP.
- **VLAN de voz**: segmento lógico separado para teléfonos.
- **PoE**: alimentación eléctrica por el cable de red.
- **Teams Rooms**: solución de sala basada en Microsoft Teams.
- **AV**: audio y video.
- **Echo cancellation**: supresión del eco producido por la realimentación altavoz-micrófono.
- **DID**: número público que entra directamente a una extensión.

## Arquitectura de referencia

Andes Soluciones S.A.C. tiene 80 usuarios, sede principal en Lima y una sede secundaria. La central IP se ubica en la sede principal y publica un trunk SIP hacia el proveedor. Los teléfonos de la sede principal usan la VLAN de voz 20 con subred 192.168.30.0/24; la sede secundaria usa VLAN 20 con subred 192.168.40.0/24. El direccionamiento de datos principal es 192.168.10.0/24 y el de la sede secundaria es 192.168.20.0/24. La central es `SRV-PBX01` y se documenta con IP 192.168.10.12.

```mermaid
flowchart LR
  TEL[Teléfonos IP<br/>VLAN 20] --> SW[Switch PoE<br/>LLDP-MED]
  SW --> FW[Firewall<br/>SIP ALG desactivado]
  FW --> PBX[SRV-PBX01<br/>Central IP]
  PBX --> SBC[SBC / borde SIP]
  SBC --> ISP[Trunk SIP<br/>Proveedor]
  PBX --> CORREO[Buzón de voz<br/>y correo]
  ROOM[Teams Rooms<br/>Sala de directorio] --> FW
  ROOM --> M365[Microsoft 365<br/>Teams]
  SW --> DHCP[DHCP con option 66]
  SW --> NTP[NTP andes.local]
```

El flujo de una llamada interna es: el teléfono se registra por SIP, marca la extensión, la central valida la ruta, invita al destino y ambos extremos negocian codecs y direcciones RTP. Una llamada externa agrega el trunk SIP y, si existe, el SBC. Un problema de registro afecta todas las llamadas del equipo; un problema de RTP afecta solo el audio de una llamada o de un tramo.

## Procedimientos clave

| Procedimiento | Resultado esperado | Dónde se desarrolla |
|---|---|---|
| Registrar un teléfono IP | Extensión registrada y llamada bidireccional | [Lección 01](01-voip-sip-qos.md#procedimiento-configurar-un-teléfono-ip) |
| Validar QoS | Marcas DSCP y prioridad configuradas | [Lección 01](01-voip-sip-qos.md#procedimiento-validar-qos-en-la-red) |
| Capturar y leer SIP/RTP | Flujo de llamada identificado | [Lección 01](01-voip-sip-qos.md#comandos-y-herramientas) |
| Preparar una sala AV | Sala usable y documentada | [Lección 02](02-videoconferencia-salas-av.md#procedimiento-preparar-una-sala-de-reuniones) |
| Diagnosticar una reunión sin audio | Causa aislada y corregida | [Lección 02](02-videoconferencia-salas-av.md#diagnóstico-de-problemas-de-audio-y-video) |
| Montar central y softphones | Laboratorio funcional | [LABORATORIO.md](LABORATORIO.md) |

## Escenarios empresariales

**Caso 1: la extensión 2104 no recibe llamadas.** El usuario indica que puede llamar, pero nadie lo escucha. Se verifica el registro SIP, la ruta de la central, el desvío activo y la configuración de no molestar. Si el teléfono está registrado y la llamada llega, se revisa el audio: direcciones SDP, NAT, firewall y codec.

**Caso 2: audio entrecortado en hora punta.** Varias llamadas presentan cortes entre 11:00 y 12:00. Se revisan estadísticas de RTP, utilización del enlace, QoS, pérdida y jitter. Si la voz no está marcada ni priorizada, se propone VLAN de voz y política de QoS.

**Caso 3: sala de directorio sin cámara.** La reunión empieza en diez minutos. Se comprueba alimentación, cable USB, puerto, dispositivo predeterminado y aplicación. Si la cámara no aparece en el administrador de dispositivos, se prueba otro cable y otro puerto antes de reiniciar el equipo de sala.

**Caso 4: eco en una sala pequeña.** Los participantes se quejan de escucharse a sí mismos. Se revisa distancia y orientación de micrófonos, volumen de altavoces, cancelación de eco y ubicación de la pantalla. El problema suele ser acústico antes que de software.

**Caso 5: llamada externa sin audio.** La señalización funciona, pero no hay voz. Se confirma que el firewall no inspecciona o altera SIP, que los puertos RTP están abiertos en ambos sentidos y que el proveedor recibe la dirección pública correcta.

## Diagnóstico y solución de problemas

| Síntoma | Primera comprobación | Segunda comprobación | Escalamiento |
|---|---|---|---|
| Teléfono no enciende | PoE, puerto, cable | Consumo y clase PoE del switch | Cambio de equipo o puerto |
| Teléfono no registra | IP, gateway, DNS, opción 66 | SIP 5060/5061 y credenciales | Central o proveedor |
| No hay tono | Estado del registro y del trunk | Ruta saliente y permisos | Operador SIP |
| Una sola vía de audio | SDP, NAT, firewall, RTP | Captura en ambos extremos | Red o proveedor |
| Audio metálico o robótico | Jitter, pérdida, codec | QoS y utilización del enlace | Red |
| Eco | Posición de micrófono y altavoz | Cancelación de eco y ganancia | Especialista AV |
| Llamada se corta a los 30 s | NAT, timers SIP, firewall | Session timer y keepalive | Proveedor |
| Sala sin video | Cámara, USB, aplicación | Controladores y puerto | Fabricante |
| Proyector sin señal | Entrada, cable, resolución | EDID y adaptador | Mantenimiento AV |

## Errores frecuentes

- Reiniciar la central o el firewall sin autorización y sin ventana de cambio.
- Probar solo con `ping`: la voz usa UDP y puertos específicos; un ping correcto no garantiza RTP.
- Dejar el SIP ALG del firewall activo sin validarlo; puede reescribir direcciones y romper el audio.
- Mezclar teléfonos y computadoras en la misma VLAN sin QoS ni control, o segmentar sin documentar.
- Usar contraseñas débiles o credenciales compartidas en extensiones y cuentas de administración.
- Instalar firmware sin comprobar compatibilidad con la central y sin plan de reversión.
- Cambiar cables y componentes de una sala sin registrar el estado inicial.
- Documentar solo la IP y olvidar el número de serie, la ubicación, la garantía y la extensión.
- Confundir una falla de la plataforma de reuniones con una falla de la red local.
- Tratar el audio de las llamadas como dato no sensible.

## Seguridad y consideraciones profesionales

La telefonía IP es un objetivo frecuente de fraude. Un trunk SIP mal protegido puede usarse para realizar llamadas internacionales costosas. Aplique mínimo privilegio, contraseñas robustas y únicas, restricción de rutas salientes, límites de gasto, bloqueo de horarios y alertas de consumo anómalo. Desactive servicios de administración expuestos a Internet y cambie las credenciales por defecto de teléfonos y centrales.

Use TLS para SIP y SRTP para medios cuando la plataforma y el proveedor lo soporten. No basta con que la señalización esté cifrada: el audio también puede ser interceptado. Separe la VLAN de voz, limite el acceso a la interfaz web de los teléfonos y aplique 802.1X cuando esté disponible.

Las capturas de tráfico y las grabaciones contienen datos personales y conversaciones privadas. Guárdelas solo el tiempo necesario, en una ubicación con acceso restringido, y elimínelas al cerrar el incidente. En Perú, la Ley N.º 29733 de Protección de Datos Personales establece obligaciones sobre el tratamiento de datos; consulte al área legal o de seguridad antes de grabar llamadas o reuniones.

Las salas AV también tienen riesgos físicos y lógicos: cámaras que pueden quedar activas, micrófonos siempre escuchando, cuentas de sala con privilegios excesivos y equipos sin cifrado. Documente la política de privacidad de la sala y verifique que las actualizaciones se apliquen en ventanas aprobadas.

## Documentación que debe producir el estudiante

- Inventario de extensiones y teléfonos con ubicación, MAC, IP, número de serie y usuario asignado.
- Plano lógico de la red de voz con VLAN, subredes, central, SBC y trunk.
- Tabla de puertos y reglas de firewall necesarias.
- Procedimiento de alta, baja y cambio de extensión.
- Ficha de cada sala AV con equipos, entradas, configuración y contactos de soporte.
- Registro de incidentes con síntoma, diagnóstico, acción, resultado y evidencia.
- Checklist de verificación previa a reuniones críticas.
- Informe mensual de disponibilidad, incidentes recurrentes y mejoras propuestas.

## Glosario

| Término | Definición |
|---|---|
| SIP | Protocolo de señalización para sesiones multimedia. |
| RTP | Protocolo de transporte de audio y video en tiempo real. |
| RTCP | Protocolo de control y estadísticas de RTP. |
| SDP | Descripción de medios y codecs intercambiada en SIP. |
| IP PBX | Central telefónica basada en IP. |
| Trunk SIP | Enlace SIP con un proveedor o entre sedes. |
| Extensión | Número interno asignado a un usuario o dispositivo. |
| DID | Número público que entra directamente a una extensión. |
| Codec | Algoritmo de compresión y descompresión de audio. |
| G.711 | Codec de banda angosta, 64 kbps, muy compatible. |
| G.722 | Codec de banda ancha, mejor inteligibilidad. |
| Opus | Codec moderno de baja latencia y buena calidad. |
| Jitter | Variación del retardo entre paquetes. |
| MOS | Escala subjetiva de calidad de voz. |
| QoS | Priorización y control del tráfico de red. |
| DSCP | Campo de prioridad de la cabecera IP. |
| CoS | Prioridad de capa 2 en tramas Ethernet. |
| PoE | Alimentación por Ethernet. |
| LLDP-MED | Descubrimiento de dispositivos y VLAN de voz. |
| ALG | Pasarela de aplicación que puede reescribir SIP. |
| SBC | Controlador de borde de sesiones SIP. |
| Teams Rooms | Sistema de sala integrado con Microsoft Teams. |
| AV | Audio y video. |
| EDID | Información que el monitor envía sobre sus capacidades. |

## Referencias oficiales

- [RFC 3261: SIP: Session Initiation Protocol](https://www.rfc-editor.org/rfc/rfc3261) — Documentación oficial. Consultado: 2026-12-11.
- [RFC 3550: RTP: A Transport Protocol for Real-Time Applications](https://www.rfc-editor.org/rfc/rfc3550) — Documentación oficial. Consultado: 2026-12-11.
- [RFC 3551: RTP Profile for Audio and Video Conferences](https://www.rfc-editor.org/rfc/rfc3551) — Documentación oficial. Consultado: 2026-12-11.
- [RFC 8866: SDP: Session Description Protocol](https://www.rfc-editor.org/rfc/rfc8866) — Documentación oficial. Consultado: 2026-12-11.
- [RFC 2474: Definition of the Differentiated Services Field](https://www.rfc-editor.org/rfc/rfc2474) — Documentación oficial. Consultado: 2026-12-11.
- [RFC 4594: Configuration Guidelines for DiffServ Service Classes](https://www.rfc-editor.org/rfc/rfc4594) — Documentación oficial. Consultado: 2026-12-11.
- [Asterisk Documentation](https://docs.asterisk.org/) — Documentación oficial. Consultado: 2026-12-11.
- [Wireshark User's Guide](https://www.wireshark.org/docs/wsug_html_chunked/) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Teams Rooms](https://learn.microsoft.com/en-us/microsoftteams/rooms/) — Documentación oficial. Consultado: 2026-12-11.
- [Prepare your network for Microsoft Teams](https://learn.microsoft.com/en-us/microsoftteams/prepare-network) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft 365 URLs and IP address ranges](https://learn.microsoft.com/en-us/microsoft-365/enterprise/urls-and-webendpoints) — Documentación oficial. Consultado: 2026-12-11.
- [Quality of Service (QoS) Policy](https://learn.microsoft.com/en-us/windows-server/networking/technologies/qos/qos-policy-top) — Documentación oficial. Consultado: 2026-12-11.

## Módulos relacionados

- [Redes](../04-redes/README.md): VLAN, enrutamiento, DHCP, DNS y diagnóstico.
- [Troubleshooting](../05-troubleshooting/README.md): método de diagnóstico y análisis de causas.
- [Microsoft 365](../08-microsoft-365/README.md): Teams, cuentas y licencias.
- [Ciberseguridad](../11-ciberseguridad/README.md): mínimo privilegio, cifrado y protección de datos.
- [ITIL y mesa de ayuda](../16-itil-mesa-ayuda/README.md): prioridades, SLA e Incidencias.
- [Documentación técnica](../20-documentacion-tecnica/README.md): inventarios, diagramas y procedimientos.
