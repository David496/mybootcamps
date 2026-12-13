# Lección 01: VoIP, SIP y QoS

## Introducción y objetivos

La telefonía IP es la base del servicio de voz en Andes Soluciones S.A.C. y en la mayoría de empresas que ya no mantienen una central analógica dedicada. El objetivo de esta lección es que el estudiante comprenda cómo se registra un teléfono, cómo se establece una llamada, cómo viaja el audio y qué debe hacer la red para que ese audio llegue con calidad aceptable.

Al finalizar, el estudiante podrá:

- Describir el papel de SIP, SDP, RTP y RTCP en una llamada.
- Identificar los componentes de una central IP y un trunk SIP.
- Configurar una extensión en un teléfono IP o softphone de laboratorio.
- Explicar y aplicar QoS en capa 2 y capa 3.
- Diagnosticar los problemas más frecuentes de registro y audio con evidencia.

## Qué es VoIP

VoIP (Voice over IP) es el transporte de voz digitalizada dentro de paquetes IP. En lugar de reservar un circuito eléctrico entre dos teléfonos, la voz se muestrea, se comprime con un codec, se empaqueta y se envía por la red. El receptor descomprime los paquetes y reconstruye el audio.

La digitalización típica de voz telefónica usa 8 000 muestras por segundo y 8 bits por muestra, lo que produce 64 kbps sin compresión: es la base de G.711. Los codecs modernos reducen el ancho de banda o mejoran la inteligibilidad. La red no distingue la voz de otros datos salvo por las marcas de QoS y los puertos utilizados.

VoIP no es un único protocolo. Es un conjunto:

- **Señalización**: SIP o, en sistemas antiguos, H.323 o SCCP. Establece, modifica y termina la llamada.
- **Descripción de medios**: SDP, transportado dentro de SIP. Indica direcciones IP, puertos y codecs.
- **Transporte de medios**: RTP para audio y video, RTCP para estadísticas.
- **Soporte**: DHCP, DNS, NTP, TFTP o HTTP para aprovisionamiento.

## Funcionamiento interno de una llamada

Una llamada SIP típica sigue este orden:

1. El teléfono obtiene IP por DHCP, recibe la dirección del servidor de aprovisionamiento y la opción 66 o equivalente para obtener su configuración.
2. El teléfono envía un `REGISTER` a la central. La central responde `401 Unauthorized` o `407 Proxy Authentication Required` si exige autenticación.
3. El teléfono reintenta con credenciales y la central responde `200 OK`. El contacto queda asociado a la extensión.
4. El usuario marca. El teléfono envía `INVITE` con una oferta SDP.
5. La central responde `100 Trying`, luego `180 Ringing` y, cuando el destino contesta, `200 OK` con su respuesta SDP.
6. El teléfono origen confirma con `ACK`. Ambos extremos envían RTP en las direcciones y puertos negociados.
7. Al colgar, se envía `BYE` y se recibe `200 OK`. RTCP resume estadísticas de la sesión.

```mermaid
sequenceDiagram
  participant TEL as Teléfono 2101
  participant PBX as SRV-PBX01
  participant DST as Teléfono 2102
  TEL->>PBX: REGISTER (usuario 2101)
  PBX-->>TEL: 401 Unauthorized
  TEL->>PBX: REGISTER + credenciales
  PBX-->>TEL: 200 OK
  TEL->>PBX: INVITE 2102 (SDP oferta)
  PBX-->>TEL: 100 Trying
  PBX->>DST: INVITE 2102
  DST-->>PBX: 180 Ringing
  PBX-->>TEL: 180 Ringing
  DST-->>PBX: 200 OK (SDP respuesta)
  PBX-->>TEL: 200 OK
  TEL->>PBX: ACK
  TEL->>DST: RTP audio (directo, bidireccional)
  TEL->>PBX: BYE
  PBX-->>TEL: 200 OK
```

### Métodos SIP relevantes

| Método | Función | Uso en soporte |
|---|---|---|
| `REGISTER` | Asocia una extensión a una dirección de contacto. | Si falla, el teléfono no recibe llamadas. |
| `INVITE` | Inicia una sesión y transporta la oferta SDP. | Permite ver la ruta y los codecs ofrecidos. |
| `ACK` | Confirma el `200 OK` final. | Su ausencia indica un problema de señalización. |
| `BYE` | Termina una sesión establecida. | Ayuda a distinguir corte de red de fin normal. |
| `CANCEL` | Cancela una invitación antes de que sea contestada. | Aparece cuando el usuario cuelga antes de la respuesta. |
| `OPTIONS` | Consulta capacidades o disponibilidad. | Útil para monitoreo y pruebas de trunk. |
| `SUBSCRIBE` / `NOTIFY` | Suscripción a eventos, por ejemplo presencia o mensajes. | Explica tráfico adicional de algunos teléfonos. |
| `REFER` | Solicita transferir una llamada. | Involucrado en transferencias y desvíos. |

### Códigos de respuesta útiles

| Código | Significado | Interpretación habitual |
|---|---|---|
| `100 Trying` | La central recibió la invitación. | Normal; no confirma que el destino exista. |
| `180 Ringing` | El destino está timbrando. | Si no hay audio al contestar, revise RTP. |
| `200 OK` | Operación exitosa. | Registro o llamada establecida. |
| `401` / `407` | Requiere autenticación. | Credenciales incorrectas o usuario mal configurado. |
| `403 Forbidden` | La central rechaza la petición. | Ruta, permisos o política de la extensión. |
| `404 Not Found` | La extensión o el dominio no existe. | Número mal marcado o plan de marcado. |
| `408 Request Timeout` | No hubo respuesta a tiempo. | Red, NAT o servidor inaccesible. |
| `480 Temporarily Unavailable` | El destino no está disponible. | Usuario desconectado, DND o registro caído. |
| `486 Busy Here` | El destino está ocupado. | Comportamiento normal; revise desvíos. |
| `503 Service Unavailable` | Servicio no disponible. | Trunk caído, central saturada o mantenimiento. |
| `603 Decline` | El destino rechaza la llamada. | Rechazo explícito o política. |

## Componentes de la arquitectura

- **Endpoint**: teléfono IP, softphone, cliente de escritorio o dispositivo de sala.
- **Central IP (IP PBX)**: registra extensiones, enruta llamadas, gestiona buzones, grupos, IVR y permisos.
- **Trunk SIP**: enlace con el proveedor telefónico o con otra sede.
- **SBC (Session Border Controller)**: controla el borde SIP, normaliza el tráfico, aplica seguridad y ayuda con NAT.
- **Gateway**: convierte entre VoIP y telefonía analógica o digital cuando existe infraestructura heredada.
- **DHCP**: entrega IP, gateway, DNS y opciones de aprovisionamiento.
- **DNS**: resuelve el nombre de la central y los servicios del trunk.
- **NTP**: sincroniza la hora de teléfonos, central y registros.
- **TFTP/HTTP/HTTPS**: entrega archivos de configuración y firmware a los teléfonos.

En una empresa pequeña, la central puede ser un servidor Asterisk o FreePBX, una aplicación en appliance o un servicio en la nube. En Andes Soluciones S.A.C. se usa `SRV-PBX01` en la sede principal, con trunk SIP contratado y teléfonos en la VLAN de voz 20.

## Puertos y protocolos

La tabla siguiente resume los puertos habituales. Los rangos RTP dependen del fabricante y de la configuración; siempre deben confirmarse en la documentación de la central y del proveedor.

| Servicio | Protocolo | Puerto | Dirección | Nota |
|---|---|---|---|---|
| SIP | UDP o TCP | 5060 | Cliente-servidor | Puerto estándar sin cifrar. |
| SIP sobre TLS | TCP | 5061 | Cliente-servidor | Requiere certificados válidos. |
| RTP | UDP | 10000-20000 | Bidireccional | Rango típico de Asterisk; otros fabricantes usan rangos distintos. |
| RTCP | UDP | RTP + 1 | Bidireccional | Generalmente el puerto siguiente al RTP. |
| SCCP (Skinny) | TCP | 2000 | Teléfono-central | Solo en sistemas Cisco heredados. |
| H.323 | TCP | 1720 | Terminal-gatekeeper | Sistemas antiguos. |
| TFTP | UDP | 69 | Teléfono-servidor | Aprovisionamiento; poco seguro. |
| HTTP/HTTPS | TCP | 80/443 | Teléfono-servidor | Aprovisionamiento y administración. |
| DHCP | UDP | 67/68 | Servidor-cliente | Opciones 66, 160 y otras según fabricante. |
| DNS | UDP/TCP | 53 | Cliente-servidor | Resolución de nombres. |
| NTP | UDP | 123 | Cliente-servidor | Hora correcta para logs y certificados. |
| SNMP | UDP | 161/162 | Monitoreo | Solo si el equipo lo soporta y está autorizado. |

Reglas de firewall para un trunk SIP: permitir señalización desde y hacia las direcciones del proveedor, permitir el rango RTP acordado en ambos sentidos y evitar inspección SIP profunda si altera las direcciones SDP. El SIP ALG de muchos firewalls domésticos o de gama baja reescribe encabezados de forma incorrecta y provoca llamadas sin audio. Si se necesita NAT traversal, es preferible un SBC o las funciones soportadas por la central y el proveedor.

## Codecs y calidad de voz

| Codec | Tasa nominal | Ancho de banda | Calidad | Cuándo usarlo |
|---|---|---|---|---|
| G.711 (PCMU/PCMA) | 64 kbps | Banda angosta | Muy buena inteligibilidad, alta compatibilidad | Red local y trunks tradicionales. |
| G.722 | 64 kbps | Banda ancha | Mejor que G.711 | Telefonía moderna y salas. |
| G.729 | 8 kbps | Banda angosta | Aceptable, con procesamiento | Enlaces muy limitados; requiere licencia. |
| Opus | 6-40 kbps variable | Banda ancha | Muy buena | WebRTC, softphones y plataformas modernas. |

El ancho de banda real incluye cabeceras IP, UDP, RTP y Ethernet. Una llamada G.711 con paquetización de 20 ms consume alrededor de 80 kbps de payload y cabeceras IP, y cerca de 90 kbps en el cable. Para dimensionar se recomienda planificar 100 kbps por llamada G.711 y agregar margen para señalización, reintentos y picos.

Parámetros de calidad recomendados para voz interactiva:

| Parámetro | Objetivo de diseño | Efecto si empeora |
|---|---|---|
| Latencia de ida | Menos de 150 ms | Conversación incómoda, se habla encima. |
| Jitter | Menos de 30 ms | Audio entrecortado o robótico. |
| Pérdida de paquetes | Menos de 1 % | Sílabas perdidas, cortes. |
| MOS estimado | 4.0 o más | Calidad percibida baja. |

Estos valores son objetivos de diseño, no una garantía. La percepción depende del codec, del eco, del ruido ambiental y de la calidad de los teléfonos.

## QoS: proteger la voz

QoS (Quality of Service) es el conjunto de mecanismos que clasifican, marcan y priorizan el tráfico. En telefonía IP se aplica en varias capas:

- **Capa 2**: CoS en la trama Ethernet, con VLAN de voz y prioridad 802.1p.
- **Capa 3**: DSCP en la cabecera IP. La voz se marca típicamente EF (Expedited Forwarding, DSCP 46); el video, AF41 (DSCP 34); la señalización, CS3 (DSCP 24).
- **Colas y políticas**: el switch y el router reservan ancho de banda y aplican colas de baja latencia.
- **Admisión de llamadas**: limita el número de llamadas para no saturar el enlace.

| Clase | DSCP | CoS sugerido | Uso |
|---|---|---|---|
| Voz | EF (46) | 5 | RTP de audio. |
| Video interactivo | AF41 (34) | 4 | Videoconferencia. |
| Señalización | CS3 (24) | 3 | SIP, SCCP, H.323. |
| Datos críticos | AF31 (26) | 3 | Aplicaciones de negocio sensibles. |
| Best effort | 0 | 0 | Navegación y tráfico general. |

La marca debe aplicarse lo más cerca posible del origen y confiarse solo en el borde. Si un usuario puede marcar arbitrariamente sus paquetes como EF, la QoS pierde valor. En Windows se puede aplicar una política de QoS por aplicación o por puerto, pero la política del sistema operativo no reemplaza la configuración de switches y routers.

### VLAN de voz y aprovisionamiento

Una VLAN de voz separa el tráfico de teléfonos del tráfico de computadoras. El puerto del switch se configura como access para la VLAN de voz o como trunk con voice VLAN, según el diseño. El teléfono puede recibir la VLAN por LLDP-MED o por DHCP, y la computadora conectada detrás del teléfono puede usar otra VLAN.

Ventajas: segmentación, políticas de QoS más simples, control de broadcast y mayor claridad para el diagnóstico. Riesgos: mala configuración de DHCP, VLAN nativa incorrecta, teléfonos sin opción 66 y pérdida de administración remota.

## Procedimiento: configurar un teléfono IP

**Objetivo**: dejar una extensión registrada y capaz de llamar y recibir llamadas.

**Requisitos**: extensión creada en la central, credenciales, VLAN o red de pruebas, dirección de la central, hora correcta y acceso a la interfaz del teléfono.

**Preparación**:

1. Confirme el número de extensión, el nombre del usuario y la contraseña SIP.
2. Verifique que el teléfono tenga firmware compatible con la central.
3. Identifique la MAC y el número de serie del equipo.
4. Prepare un puerto de switch con PoE y VLAN de voz.
5. Confirme la dirección IP de la central y el transporte permitido: UDP 5060 o TLS 5061.

**Pasos**:

1. Conecte el teléfono al puerto PoE. Espere a que la luz de red indique enlace.
2. Ingrese a la interfaz web del teléfono con la IP que obtuvo por DHCP. Si no tiene IP, revise el display y el servidor DHCP.
3. Configure la cuenta SIP: extensión, usuario de autenticación, contraseña, dominio o IP de la central y transporte.
4. Configure el servidor NTP y la zona horaria `America/Lima` (UTC-5).
5. Ajuste el codec: priorice G.722 o G.711 en red local; use Opus solo si la central y el trunk lo soportan.
6. Configure el servidor de aprovisionamiento si el equipo lo admite, para no repetir parámetros manualmente.
7. Guarde y reinicie la aplicación del teléfono si es necesario.
8. Verifique el registro en la central y en la pantalla del teléfono.
9. Llame a otra extensión y confirme audio en ambos sentidos.
10. Llame a un número externo si el trunk está disponible y confirme facturación y ruta.

**Verificación**:

- La central muestra el endpoint como registrado y con la dirección correcta.
- La llamada interna presenta audio claro en los dos sentidos.
- El identificador de llamada muestra el nombre y número esperados.
- El registro de la central no muestra errores de autenticación repetidos.
- La hora del teléfono coincide con la hora de Lima.

**Errores posibles**: credenciales incorrectas, extensión duplicada, VLAN sin DHCP, opción 66 apuntando a un servidor antiguo, codec no permitido, firewall bloqueando RTP.

## Procedimiento: validar QoS en la red

**Objetivo**: comprobar que la voz se marca y se trata con prioridad.

1. Identifique el switch de acceso y el puerto del teléfono.
2. Confirme que el puerto tiene la VLAN de voz y que el teléfono recibe la marca configurada.
3. En el switch, revise la configuración de confianza y la política de colas.
4. Capture tráfico en el puerto espejo o en el teléfono y filtre RTP.
5. En Wireshark, revise el campo DSCP de los paquetes RTP.
6. Repita la captura en el enlace de subida y confirme que la marca se conserva.
7. Genere tráfico de prueba y observe pérdida, jitter y latencia.
8. Documente los valores y compare con la línea base.

En un switch Cisco IOS, comandos de referencia (la sintaxis varía según modelo y versión):

```text
show interfaces status
show power inline
show lldp neighbors
show mls qos interface
show policy-map interface
```

No ejecute comandos de configuración en producción sin autorización y sin ventana de cambio. Los comandos de solo lectura también deben usarse con criterio y quedan registrados.

## Comandos y herramientas

### Windows

```powershell
# Configuración IP y gateway
Get-NetIPConfiguration

# Adaptadores y velocidad de enlace
Get-NetAdapter | Format-Table Name, Status, LinkSpeed, MacAddress

# DNS efectivo
Get-DnsClientServerAddress

# Resolución del nombre de la central
Resolve-DnsName SRV-PBX01.andes.local

# Prueba TCP (no sirve para UDP)
Test-NetConnection -ComputerName 192.168.10.12 -Port 5060

# Políticas QoS locales
Get-NetQosPolicy

# Crear una política de ejemplo para un softphone (requiere administrador)
New-NetQosPolicy -Name "Voz-EF" -AppPathNameMatchCondition "softphone.exe" -DSCPAction 46 -NetworkProfile All
```

`Test-NetConnection -Port` solo comprueba TCP. Para SIP sobre UDP, use una captura, `ncat -u -v 192.168.10.12 5060` si está autorizado, o una herramienta SIP como `sipsak`/`sipexer` en el laboratorio. Un `ping` exitoso solo demuestra que hay respuesta ICMP; no demuestra que SIP o RTP funcionen.

### Linux

```bash
ip -brief address
ip route
ss -lunp | grep 5060
tcpdump -i any -nn port 5060
tcpdump -i any -nn udp portrange 10000-20000
mtr -n 192.168.10.12
```

### Wireshark y tshark

Filtros de visualización útiles:

```text
sip
rtp
rtcp
sip || rtp
ip.addr == 192.168.30.21 && udp
```

Para analizar una llamada: abra `Telephony > SIP` para ver el flujo de mensajes y `Telephony > RTP > Show All Streams` para revisar pérdida, jitter y codec. Un `200 OK` de SIP no garantiza audio; hay que confirmar que los paquetes RTP llegan en ambos sentidos y que las direcciones coinciden con las del SDP.

Captura por línea de comandos:

```bash
tshark -D
tshark -i 5 -f "udp port 5060 or udp portrange 10000-20000" -Y "sip || rtp" -w captura-voz.pcapng
```

### Central Asterisk

```text
pjsip show endpoints
pjsip show endpoint 2101
core show channels
pjsip set logger on
rtp set debug on
```

La salida de `pjsip show endpoint` confirma el estado del endpoint, el transporte, los codecs permitidos y el contacto registrado. `pjsip set logger on` muestra los mensajes SIP en la consola; actívelo solo durante una prueba acotada porque genera mucho volumen.

## Diagnóstico de problemas de voz

| Síntoma | Evidencia a buscar | Causa probable | Acción |
|---|---|---|---|
| No registra | `REGISTER` sin `200 OK` | Credenciales, VLAN, DNS o puerto bloqueado | Corregir credenciales y ruta; probar desde otra VLAN. |
| Registra pero no recibe | Contacto ausente o expirado | NAT, registro múltiple o extensión duplicada | Revisar contacto y parámetros de registro. |
| No hay audio en un sentido | RTP solo en una dirección | NAT, SDP con IP privada, firewall | Corregir NAT/SBC; abrir rango RTP. |
| Audio entrecortado | Jitter alto, pérdida | Congestión o falta de QoS | Priorizar voz y ampliar enlace. |
| Llamada corta a los 30 s | `BYE` inesperado | NAT, timers SIP, firewall | Ajustar timers y keepalive; usar SBC. |
| Eco | RTP duplicado o realimentación | Micrófono cerca del altavoz, ganancia alta | Reubicar, bajar volumen, activar cancelación. |
| Audio robótico | Codec y jitter | Cambio de codec o pérdida | Fijar codecs compatibles y revisar red. |
| Un solo usuario afectado | Su teléfono o su puerto | Cable, PoE, configuración local | Probar otro teléfono y otro puerto. |
| Todos los usuarios afectados | Central o trunk | Caída de servicio o ruta | Verificar central, trunk y proveedor. |

```mermaid
flowchart TD
  A[Reporte: no hay audio] --> B{¿El teléfono registra?}
  B -- No --> C[Revisar IP, DHCP, DNS y SIP 5060/5061]
  B -- Sí --> D{¿La llamada se establece?}
  D -- No --> E[Revisar ruta, permisos y trunk]
  D -- Sí --> F{¿Hay RTP en ambos sentidos?}
  F -- No --> G[Revisar NAT, SDP, firewall y codec]
  F -- Sí --> H{¿Pérdida o jitter altos?}
  H -- Sí --> I[Revisar QoS, enlace y congestión]
  H -- No --> J[Revisar audio local, volumen y eco]
```

## Buenas prácticas y seguridad

- Use contraseñas SIP únicas y robustas; no reutilice la contraseña del usuario de dominio.
- Restrinja el registro por dirección IP o rango cuando la plataforma lo permita.
- Desactive el acceso web del teléfono desde la VLAN de datos si no es necesario.
- Aplique firmware soportado y pruebe en un equipo piloto antes del despliegue.
- Mantenga la central y el SBC con parches de seguridad y acceso administrativo restringido.
- Configure límites de llamadas salientes y alertas de consumo para prevenir fraude.
- Use TLS/SRTP cuando el trunk y los endpoints lo soporten.
- Separe la VLAN de voz y aplique QoS de extremo a extremo.
- Monitoree registro de endpoints, trunks, pérdida y jitter.
- Documente cada cambio de numeración, ruta o trunk con fecha, autor y reversión.
- No capture ni grabe llamadas sin autorización y sin base legal.
- No publique capturas con números, IP públicas o credenciales en tickets abiertos.

## Errores que debe evitar un profesional

1. Asumir que un teléfono con IP tiene conectividad SIP.
2. Cambiar el rango RTP del firewall sin coordinarlo con el proveedor.
3. Activar el SIP ALG "porque arregla el NAT" sin probar el resultado.
4. Mezclar la VLAN de voz con la de invitados o con la de administración.
5. Poner QoS solo en el router y olvidar el switch de acceso.
6. Documentar la extensión sin usuario, ubicación ni MAC.
7. Reutilizar extensiones y dejar buzones con mensajes de la persona anterior.
8. Ignorar la hora del teléfono: los logs y certificados quedan inconsistentes.
9. Probar una sola llamada y declarar resuelto un problema intermitente.
10. Compartir capturas de tráfico con audio en canales no autorizados.

## Ejemplo práctico guiado

**Situación**: Andes Soluciones S.A.C. cambió el firewall de la sede principal. Desde entonces, las llamadas internas funcionan, pero las llamadas que entran por el trunk SIP no tienen audio. Los usuarios escuchan el timbre, contestan y no se oyen.

**Diagnóstico**:

1. Se confirma que el trunk está registrado y que la central recibe el `INVITE`.
2. Se captura tráfico en la interfaz de la central. Se observa señalización SIP correcta y ausencia de RTP hacia el proveedor.
3. En el SDP se ve que la central anuncia una dirección privada 192.168.10.12.
4. El firewall anterior tenía una regla de NAT y un SBC que corregían esa dirección. El nuevo firewall no tiene la regla equivalente.
5. Se revisa el rango RTP permitido: el proveedor espera 10000-20000 UDP y el firewall solo permite 10000-10100.

**Solución**:

- Se configura el SBC para reescribir las direcciones SDP y aplicar NAT de forma controlada.
- Se abre el rango RTP acordado en ambos sentidos.
- Se desactiva la inspección SIP que alteraba los encabezados.
- Se prueba una llamada entrante y una saliente, con captura en ambos extremos.
- Se documenta el cambio, la ventana, el responsable y la reversión.

**Verificación**: las llamadas entrantes y salientes tienen audio bidireccional; RTCP no muestra pérdida significativa; el proveedor confirma que recibe los puertos correctos. Se actualiza el diagrama de red y la tabla de reglas de firewall.

## Preguntas de repaso

1. ¿Qué diferencia hay entre SIP y RTP?
2. ¿Para qué sirve SDP dentro de una invitación SIP?
3. ¿Por qué un `ping` exitoso no garantiza que una llamada funcione?
4. ¿Qué ocurre si el firewall bloquea el rango RTP pero permite SIP?
5. ¿Por qué la VLAN de voz mejora la operación y la seguridad?
6. ¿Qué significa DSCP EF y en qué se diferencia de CoS?
7. ¿Cómo se calcula aproximadamente el ancho de banda de una llamada G.711?
8. ¿Qué evidencia buscaría en Wireshark si un usuario no recibe llamadas?
9. ¿Por qué una llamada se corta a los 30 segundos y cómo se investiga?
10. ¿Qué precauciones debe tomar antes de capturar tráfico de voz en producción?

## Referencias

- [RFC 3261: SIP](https://www.rfc-editor.org/rfc/rfc3261) — Documentación oficial. Consultado: 2026-12-11.
- [RFC 3550: RTP](https://www.rfc-editor.org/rfc/rfc3550) — Documentación oficial. Consultado: 2026-12-11.
- [RFC 3551: RTP Profile for Audio and Video Conferences](https://www.rfc-editor.org/rfc/rfc3551) — Documentación oficial. Consultado: 2026-12-11.
- [RFC 8866: SDP](https://www.rfc-editor.org/rfc/rfc8866) — Documentación oficial. Consultado: 2026-12-11.
- [RFC 4733: RTP Payload for DTMF Digits](https://www.rfc-editor.org/rfc/rfc4733) — Documentación oficial. Consultado: 2026-12-11.
- [RFC 4594: DiffServ Service Classes](https://www.rfc-editor.org/rfc/rfc4594) — Documentación oficial. Consultado: 2026-12-11.
- [Asterisk Documentation](https://docs.asterisk.org/) — Documentación oficial. Consultado: 2026-12-11.
- [Wireshark User's Guide](https://www.wireshark.org/docs/wsug_html_chunked/) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft: Quality of Service Policy](https://learn.microsoft.com/en-us/windows-server/networking/technologies/qos/qos-policy-top) — Documentación oficial. Consultado: 2026-12-11.

## Navegación

- [Volver al README del módulo](README.md)
- [Lección 02: Videoconferencia, salas y equipos AV](02-videoconferencia-salas-av.md)
- [Laboratorio del módulo](LABORATORIO.md)
