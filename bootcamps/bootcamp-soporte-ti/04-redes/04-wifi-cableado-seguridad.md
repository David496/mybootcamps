# Lección 04 — Wi-Fi, cableado estructurado y seguridad

## Introducción

La red de una oficina no termina en el switch: llega al escritorio por un cable y al usuario por Wi-Fi. Un patch cord mal crimpado, un AP mal ubicado o una red inalámbrica con WPA2 débil generan tickets recurrentes que consumen más tiempo que un cambio de configuración.

Esta lección cubre el medio físico y el acceso inalámbrico. El objetivo es que el técnico pueda instalar un puesto de trabajo, verificar un enlace, interpretar errores de cableado, elegir una configuración Wi-Fi segura y documentar la instalación.

## Objetivos

Al terminar la lección, el estudiante podrá:

- Explicar los estándares IEEE 802.11 y las bandas de 2.4, 5 y 6 GHz.
- Elegir canal, ancho de canal y ubicación de AP según el entorno.
- Configurar una red Wi-Fi con WPA2/WPA3 y segmentación de invitados.
- Diferenciar WPA2, WPA3, WPA2-Enterprise y 802.1X.
- Identificar categorías de cable UTP y sus límites de distancia y velocidad.
- Armar un cable RJ45 con norma T568A o T568B y verificarlo.
- Instalar patch panels, racks y cableado con etiquetado y buenas prácticas.
- Diagnosticar interferencia, cobertura, roaming, errores CRC y enlaces flapping.

## 1. Fundamentos de Wi-Fi

Wi-Fi es una familia de estándares IEEE 802.11 para redes locales inalámbricas. Un AP (Access Point) conecta clientes Wi-Fi a la red cableada. Los clientes comparten el medio radioeléctrico; no existe un cable dedicado por usuario.

Conceptos:

- **SSID:** nombre de la red inalámbrica que ve el usuario.
- **BSSID:** dirección MAC del radio del AP para un SSID.
- **Canal:** porción de espectro donde transmite el AP.
- **Ancho de canal:** 20, 40, 80, 160 o 320 MHz; más ancho ofrece más velocidad, pero consume más espectro y aumenta la interferencia.
- **RSSI:** potencia de señal recibida; valores menos negativos son mejores (-50 dBm es fuerte, -80 dBm es débil).
- **SNR:** relación señal/ruido; un SNR bajo degrada la velocidad y la estabilidad.
- **Roaming:** paso de un cliente de un AP a otro sin perder la sesión.
- **MIMO:** múltiples antenas para aumentar velocidad y fiabilidad.
- **MU-MIMO/OFDMA:** técnicas de Wi-Fi 5/6 para atender varios clientes con mayor eficiencia.

### Bandas y canales

| Banda | Ventajas | Limitaciones | Uso recomendado |
|---|---|---|---|
| 2.4 GHz | Mayor alcance, atraviesa mejor paredes | Pocos canales, interferencia de Bluetooth y microondas | IoT, invitados, dispositivos antiguos |
| 5 GHz | Más canales, menos interferencia | Menor alcance, DFS en algunos canales | Usuarios corporativos, videollamadas |
| 6 GHz | Espectro limpio, canales amplios | Requiere Wi-Fi 6E/7; menor alcance | Alta densidad, oficinas modernas |

En 2.4 GHz los canales de 20 MHz se solapan. Las combinaciones 1, 6 y 11 son las únicas no solapadas en entornos de 1–11; en otras regiones se usan 1, 5, 9 y 13. En 5 GHz hay más canales y algunos requieren DFS (Dynamic Frequency Selection) para no interferir con radar. En 6 GHz no hay dispositivos legacy y se dispone de canales de 20 MHz hasta 320 MHz, según la regulación local.

La regulación varía por país. Antes de cambiar potencia, canal o ancho de banda, verificar las normas de la autoridad local y la configuración del fabricante.

### Estándares

| Estándar | Nombre comercial | Banda | Velocidad teórica máxima | Año |
|---|---|---|---|---|
| 802.11b | — | 2.4 GHz | 11 Mbps | 1999 |
| 802.11a | — | 5 GHz | 54 Mbps | 1999 |
| 802.11g | — | 2.4 GHz | 54 Mbps | 2003 |
| 802.11n | Wi-Fi 4 | 2.4/5 GHz | 600 Mbps | 2009 |
| 802.11ac | Wi-Fi 5 | 5 GHz | 6.9 Gbps | 2013 |
| 802.11ax | Wi-Fi 6 / 6E | 2.4/5/6 GHz | 9.6 Gbps | 2019 |
| 802.11be | Wi-Fi 7 | 2.4/5/6 GHz | 46 Gbps | 2024 |

Las cifras son teóricas y dependen de ancho de canal, streams MIMO, distancia, interferencia y número de clientes. La velocidad real suele ser una fracción de la nominal.

## 2. Seguridad Wi-Fi

| Seguridad | Cifrado | Estado | Recomendación |
|---|---|---|---|
| WEP | RC4 | Roto | No usar |
| WPA | TKIP | Obsoleto | No usar |
| WPA2-Personal | AES-CCMP | Aceptable | Usar solo si no hay WPA3 |
| WPA2-Enterprise | AES-CCMP + 802.1X | Aceptable | Empresas con RADIUS |
| WPA3-Personal | AES-CCMP + SAE | Recomendado | Redes nuevas |
| WPA3-Enterprise | AES-CCMP + 802.1X | Recomendado | Corporativo |
| WPA3-Enterprise 192 bits | AES-GCMP 256 | Alta seguridad | Datos sensibles |

WPA3-Personal reemplaza el PSK por SAE (Simultaneous Authentication of Equals), que resiste mejor los ataques de diccionario sin conexión. WPA3-Enterprise puede exigir 192 bits y certificados. En transición se configura WPA2/WPA3 mixto, pero reduce las garantías de WPA3 puro.

### 802.1X y RADIUS

802.1X autentica el dispositivo o el usuario antes de permitir el acceso a la red. El cliente usa EAP; el AP actúa como autenticador y reenvía la autenticación a un servidor RADIUS.

| Método EAP | Credencial | Uso |
|---|---|---|
| EAP-TLS | Certificado de cliente y servidor | Máxima seguridad, requiere PKI |
| PEAP-MSCHAPv2 | Usuario y contraseña dentro de TLS | Común en empresas, validar certificado |
| EAP-TTLS | Usuario y contraseña o certificado | Flexible |

Buenas prácticas: validar el certificado del servidor RADIUS en los clientes, usar cuentas individuales, segmentar por VLAN según el resultado de la autenticación y registrar los accesos.

### Seguridad del AP

- Cambiar credenciales de administración por defecto.
- Deshabilitar WPS y administración desde la WAN.
- Usar HTTPS para la interfaz de gestión y firmware firmado.
- Separar SSID corporativo y de invitados en VLAN distintas.
- Aplicar aislamiento de clientes en la red de invitados.
- Deshabilitar SSID oculto como medida de seguridad; no protege.
- No confiar en filtrado por MAC como control principal.
- Habilitar 802.11w (Management Frame Protection) cuando los clientes lo soporten.
- Monitorear AP no autorizados (rogue AP) y ataques de desautenticación.

## 3. Diseño inalámbrico

Un diseño básico para Andes Soluciones:

- SSID `Andes-Corp` con WPA3-Enterprise o WPA2/WPA3-Enterprise, VLAN 10.
- SSID `Andes-Voz` para teléfonos Wi-Fi, VLAN 20, QoS.
- SSID `Andes-Invitados` con portal cautivo, VLAN 30, solo Internet.
- SSID `Andes-IoT` para impresoras y dispositivos, VLAN 40, acceso restringido.
- AP en 5 GHz para usuarios; 2.4 GHz para cobertura e IoT.
- Potencia ajustada para evitar que los clientes se peguen a un AP lejano.
- Canales planificados para minimizar cobertura solapada.

Objetivos habituales de cobertura:

| Métrica | Objetivo orientativo |
|---|---|
| RSSI en zona de trabajo | -67 dBm o mejor |
| SNR | 25 dB o más |
| Utilización del canal | Menos de 50 % en hora punta |
| Latencia Wi-Fi | Menos de 30 ms en LAN |
| Cobertura por AP | 15–25 usuarios según aplicación y densidad |

Los valores son referencias de diseño, no garantías. Una videollamada y una consulta web tienen requisitos distintos.

### Site survey

1. Revisar planos y ubicación de paredes, metal, vidrio y mobiliario.
2. Realizar un survey pasivo con un analizador para medir canales y interferencia.
3. Realizar un survey activo con un cliente para medir RSSI, SNR y throughput.
4. Ajustar ubicación, potencia y canales.
5. Repetir en hora punta y en zonas críticas.
6. Documentar mapa de calor, canales y resultados.

Los AP no deben instalarse dentro de armarios metálicos, cerca de microondas o sobre cielos rasos con estructura metálica densa.

## 4. Cableado estructurado

El cableado estructurado organiza la infraestructura física en subsistemas: entrada de servicios, backbone, horizontal, área de trabajo, armarios de telecomunicaciones y administración.

### UTP y categorías

| Categoría | Frecuencia | Velocidad típica | Distancia | Uso |
|---|---|---|---|---|
| Cat5e | 100 MHz | 1 Gbps; 2.5G en condiciones | 100 m | Oficina básica |
| Cat6 | 250 MHz | 1 Gbps; 10G hasta 55 m | 100 m | Oficina nueva |
| Cat6a | 500 MHz | 10 Gbps | 100 m | Backbone y alta velocidad |
| Cat7 | 600 MHz | 10 Gbps | 100 m | Instalaciones específicas |
| Cat8 | 2000 MHz | 25/40 Gbps | 30 m | Data center |

La canalización horizontal máxima es de 90 m, más 10 m de patch cords, para un total de 100 m. El cable UTP se conecta con RJ45; el cableado de backbone puede usar fibra.

### Blindaje

- **UTP:** sin blindaje; económico y suficiente en la mayoría de oficinas.
- **FTP/STP:** pantalla global o por pares; requiere puesta a tierra correcta.
- **Fibra:** inmune a interferencia electromagnética; single-mode para larga distancia, multimode para distancias medias.

Un blindaje mal conectado a tierra puede actuar como antena y empeorar el ruido.

### Pinout T568A y T568B

| Pin | T568A | T568B |
|---|---|---|
| 1 | Blanco/verde | Blanco/naranja |
| 2 | Verde | Naranja |
| 3 | Blanco/naranja | Blanco/verde |
| 4 | Azul | Azul |
| 5 | Blanco/azul | Blanco/azul |
| 6 | Naranja | Verde |
| 7 | Blanco/marrón | Blanco/marrón |
| 8 | Marrón | Marrón |

- **Cable directo (straight-through):** misma norma en ambos extremos, normalmente T568B. Se usa para PC a switch, AP a switch, impresora a switch.
- **Cable cruzado (crossover):** T568A en un extremo y T568B en el otro. Se usaba para switch a switch o PC a PC; Auto-MDIX lo hace innecesario en equipos modernos.
- **Cable de consola (rollover):** invierte el orden de pines; se usa con adaptador USB-serial para consola de switches y routers. No es un cable Ethernet.

### Procedimiento: crimpar un patch cord

**Objetivo:** fabricar un cable directo T568B y verificar su continuidad.

**Materiales:** cable UTP Cat6, dos conectores RJ45, tool de crimpar, pelacables, tester de cable.

1. Cortar el cable a la longitud necesaria, dejando margen.
2. Retirar aproximadamente 25 mm de funda sin dañar los pares.
3. Destrenzar lo mínimo indispensable.
4. Ordenar los hilos según T568B: blanco/naranja, naranja, blanco/verde, azul, blanco/azul, verde, blanco/marrón, marrón.
5. Recortar los hilos rectos a unos 12 mm.
6. Insertar en el conector con el clip hacia abajo y verificar que cada hilo llegue al fondo.
7. Crimpar con la herramienta.
8. Repetir en el otro extremo con la misma norma.
9. Verificar con tester: continuidad pin a pin, sin cortos ni pares invertidos.
10. Etiquetar ambos extremos.

**Errores frecuentes:** hilos mal ordenados, funda dentro del conector, longitud insuficiente, crimpado incompleto, pares destrenzados en exceso. **Verificación:** tester de mapa de pines y, si se requiere certificación, equipo certificador.

### Patch panel, rack y etiquetado

- **Patch panel:** concentra los cables horizontales; se conecta al switch con patch cords.
- **Rack 19 pulgadas:** unidad de rack (U) de 44.45 mm; los switches y servidores se miden en U.
- **Organizadores horizontales y verticales:** ordenan patch cords y respetan el radio de curvatura.
- **Etiquetado:** identificar pared, patch panel, puerto y switch en ambos extremos.
- **Separación:** alejar el cableado de datos de fuentes eléctricas; cruzar en ángulo recto cuando sea inevitable.
- **Puesta a tierra:** obligatoria para racks y cableado blindado, según normativa local.

Un radio de curvatura excesivo, un cable aplastado o un patch cord tenso pueden degradar la señal y generar errores intermitentes.

### Fibra óptica

| Tipo | Núcleo | Uso |
|---|---|---|
| Single-mode | 9 µm | Enlaces largos entre edificios o sedes |
| Multimode OM3/OM4 | 50 µm | Data center y backbone corto |
| Multimode OM5 | 50 µm | Aplicaciones de alta velocidad |

Conectores comunes: LC, SC y ST. Los transceptores SFP/SFP+ convierten la señal eléctrica a óptica. La fibra requiere limpieza de conectores y medición de potencia; un conector sucio causa pérdida y errores.

## 5. Comandos de verificación

### Windows

```powershell
netsh wlan show interfaces
netsh wlan show networks mode=bssid
netsh wlan show profiles
netsh wlan show profile name="Andes-Corp"
netsh wlan show wlanreport
```

`netsh wlan show interfaces` muestra SSID, BSSID, señal, canal, banda, velocidad y estado de autenticación. `show networks mode=bssid` lista AP, canales y cifrado. `show wlanreport` genera un informe HTML con eventos de conexión; requiere administrador.

### Linux

```bash
nmcli device status
nmcli device wifi list
nmcli connection show
iw dev
iw dev wlan0 link
sudo iwlist wlan0 scan
```

`nmcli` es la interfaz de NetworkManager. `iw dev wlan0 link` muestra SSID, frecuencia, señal y tasa. `iwlist scan` requiere privilegios y puede estar limitado por regulatory domain.

### Cableado

| Herramienta | Función |
|---|---|
| Tester de continuidad | Verifica mapa de pines y cortos |
| Certificador | Mide longitud, atenuación, NEXT, return loss |
| TDR | Localiza cortes o impedancias anómalas |
| Power meter y fuente óptica | Mide pérdida en fibra |
| Toner y probe | Identifica un cable entre extremos |
| Punch-down tool | Termina cables en patch panel o keystone |

## 6. Diagnóstico de problemas

| Síntoma | Causa probable | Comprobación |
|---|---|---|
| Wi-Fi conecta pero sin Internet | VLAN o firewall del SSID | IP, gateway, DNS, política de invitados |
| Velocidad baja en 2.4 GHz | Canal congestionado, 20 MHz, interferencia | `netsh wlan show networks`, analizador |
| Cortes al caminar | Roaming mal ajustado, celdas sin solape | RSSI, canales, roaming 802.11r/k/v |
| No aparece el SSID | AP apagado, canal DFS, SSID oculto | Estado del AP, logs, escaneo |
| Autenticación falla | Certificado RADIUS, credenciales, hora | Logs del cliente y servidor RADIUS |
| Link de cable baja y sube | Patch cord, puerto, PoE, duplex | `show interfaces`, contadores CRC |
| Errores CRC en switch | Cable dañado, interferencia, longitud | Tester, certificador, reemplazo |
| PoE insuficiente | Presupuesto del switch agotado | `show power inline`, consumo del AP |

### Caso: Wi-Fi intermitente en sala de reuniones

**Síntomas:** videollamadas se congelan, laptops muestran señal fuerte pero velocidad baja.

**Diagnóstico:**

1. Medir RSSI y SNR en la sala; señal fuerte no descarta interferencia.
2. Revisar utilización de canal y AP vecinos.
3. Verificar ancho de canal; 80 MHz en 5 GHz puede ser contraproducente en alta densidad.
4. Revisar roaming y cantidad de clientes por AP.
5. Revisar DHCP: un pool agotado impide nuevas conexiones.
6. Revisar QoS y prioridad de voz/video.

**Solución típica:** mover el AP, bajar potencia, cambiar canal, reducir ancho, agregar un AP con planificación o separar la red de invitados. **Verificación:** prueba de throughput y latencia en hora punta.

### Caso: enlace de cable con errores

**Síntomas:** un puesto pierde red de forma intermitente; el switch registra CRC y flaps.

**Diagnóstico:** revisar `show interfaces` y contadores de errores, probar otro patch cord, revisar bend radius, certificar el enlace horizontal y verificar la fuente de alimentación o PoE. **Solución:** reemplazar el cable o el conector, reparar la terminación y certificar. **Verificación:** contadores en cero durante 24 horas y prueba de throughput.

## 7. Buenas prácticas y seguridad

- Usar Cat6 o Cat6a en instalaciones nuevas; Cat5e solo para reutilización controlada.
- Etiquetar cables, puertos, patch panels y AP.
- Documentar planos, canales, potencias y VLAN de cada SSID.
- Usar WPA3 o WPA2-Enterprise; evitar PSK compartido en redes grandes.
- Separar invitados, IoT, voz y corporativo.
- Validar certificados RADIUS en los clientes.
- Deshabilitar puertos de switch no usados y AP no autorizados.
- Actualizar firmware de AP y switches con soporte del fabricante.
- Proteger armarios con cerradura y control de acceso.
- No instalar AP en lugares públicos sin autorización.
- Revisar el presupuesto PoE antes de agregar cámaras o AP.
- Medir antes y después de cada cambio de radio.

## 8. Errores que debe evitar un profesional

- Usar WEP o WPA/TKIP porque "el equipo antiguo lo necesita".
- Ocultar el SSID y creer que eso protege la red.
- Filtrar por MAC como única seguridad.
- Poner todos los AP en el mismo canal.
- Usar 80 MHz en 2.4 GHz, que no existe, o en 5 GHz saturado sin evaluar.
- Crimpar T568A en un extremo y T568B en el otro esperando un cable directo.
- Exceder 90 m de cable horizontal o tensar el cable en el rack.
- Conectar el blindaje a tierra de forma incorrecta.
- Publicar el SSID de invitados en la misma VLAN que los servidores.
- Ignorar errores CRC porque "la red funciona a ratos".

## 9. Ejemplo práctico guiado

**Objetivo:** habilitar un puesto cableado y un acceso Wi-Fi corporativo para un nuevo usuario de Andes.

1. Verificar que el patch panel del piso tiene un puerto libre y etiquetado.
2. Medir el enlace horizontal; debe estar dentro de 90 m.
3. Crimpar o certificar el patch cord de la estación de trabajo.
4. Conectar el puesto al switch y confirmar link y velocidad con `show interfaces status`.
5. Asignar el puerto a la VLAN 10 y verificar que el cliente obtiene DHCP.
6. Registrar la MAC del equipo y la reserva si corresponde.
7. Configurar el SSID `Andes-Corp` con WPA3-Enterprise y VLAN 10.
8. Validar `netsh wlan show interfaces`: SSID, BSSID, canal, señal y autenticación.
9. Probar `ping` al gateway, DNS y un recurso interno.
10. Etiquetar, documentar y entregar el puesto al usuario.

La verificación incluye cableado, VLAN, DHCP, DNS, Wi-Fi y aplicación. Un puesto "conectado" que no resuelve nombres no está terminado.

## 10. Preguntas de repaso

1. ¿Qué diferencia hay entre 2.4, 5 y 6 GHz?
2. ¿Por qué 1, 6 y 11 son canales habituales en 2.4 GHz?
3. ¿Qué ventaja ofrece WPA3-Personal sobre WPA2-Personal?
4. ¿Qué función cumple un servidor RADIUS en 802.1X?
5. ¿Cuál es la longitud máxima del cableado horizontal y del canal completo?
6. ¿Qué diferencia hay entre T568A y T568B?
7. ¿Cuándo se usa un cable cruzado en equipos modernos?
8. ¿Qué mide un certificador que no mide un tester básico?
9. ¿Qué síntomas produce un radio de curvatura excesivo?
10. ¿Por qué separar el SSID de invitados en otra VLAN?

## 11. Referencias

- [IEEE 802.11 — Wireless LAN](https://standards.ieee.org/ieee/802.11/) — Estándar oficial. Consultado: 2026-12-11.
- [Wi-Fi Alliance — Security](https://www.wi-fi.org/discover-wi-fi/security) — Documentación oficial. Consultado: 2026-12-11.
- [Wi-Fi Alliance — Wi-Fi 7](https://www.wi-fi.org/discover-wi-fi/wi-fi-7) — Documentación oficial. Consultado: 2026-12-11.
- [IEEE 802.3 — Ethernet](https://standards.ieee.org/ieee/802.3/) — Estándar oficial. Consultado: 2026-12-11.
- [TIA — Standards](https://tiaonline.org/standards/) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — netsh wlan](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/netsh-wlan) — Documentación oficial. Consultado: 2026-12-11.
- [NetworkManager — nmcli](https://networkmanager.dev/docs/api/latest/nmcli.html) — Documentación oficial. Consultado: 2026-12-11.
- [Wireshark — User's Guide](https://www.wireshark.org/docs/wsug_html_chunked/) — Documentación oficial. Consultado: 2026-12-11.

## 12. Navegación

- [Lección anterior: switches, VLAN y routing](03-switches-vlan-routing-nat.md)
- [README del módulo](README.md)
- [Siguiente lección: diagnóstico de conectividad](05-diagnostico-conectividad.md)
- [Laboratorio del módulo](LABORATORIO.md)
