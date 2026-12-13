# Lección 01 — Fundamentos, modelo OSI/TCP-IP y Ethernet

## Introducción

Toda comunicación en una red sigue un recorrido por capas: la aplicación genera datos, el sistema operativo los encapsula, la tarjeta de red los convierte en señales y el medio los transporta. Comprender ese recorrido permite responder preguntas que aparecen a diario en soporte: ¿el cable está conectado?, ¿la dirección IP es correcta?, ¿el nombre DNS resuelve?, ¿el firewall bloquea el puerto?

Esta lección construye el vocabulario base. Sin él, los comandos de diagnóstico son recetas memorizadas; con él, cada salida se interpreta como evidencia de una capa específica.

## Objetivos

Al terminar la lección, el estudiante podrá:

- Definir LAN, WAN, MAN, WLAN y PAN, y ubicar la red de Andes Soluciones S.A.C. en ese contexto.
- Describir las siete capas del modelo OSI y las cuatro capas de TCP/IP.
- Explicar encapsulación, PDU y dispositivos asociados a cada capa.
- Interpretar una trama Ethernet, una dirección MAC y el funcionamiento básico de un switch.
- Diferenciar dominio de colisión y dominio de broadcast.
- Explicar TCP, UDP, puertos y sockets.
- Reconocer el rol de ARP, DNS y DHCP en una comunicación típica.
- Usar comandos básicos para inspeccionar interfaz, MAC, ARP y tráfico.

## 1. Qué es una red y por qué importa

Una **red** es un conjunto de dispositivos conectados que intercambian datos mediante un medio y un conjunto de protocolos. En una empresa, la red transporta correo, archivos, voz, video, respaldos, autenticación y administración. Cuando falla, el negocio pierde productividad aunque los servidores estén encendidos.

Clasificación por alcance:

| Tipo | Alcance | Ejemplo en Andes Soluciones |
|---|---|---|
| PAN | Metros; alrededor de una persona | Audífonos Bluetooth, teclado inalámbrico |
| LAN | Un edificio o piso | Switch de piso, PCs, servidores, impresoras |
| WLAN | LAN inalámbrica | Wi-Fi corporativo y de invitados |
| MAN | Ciudad o campus metropolitano | Enlace entre oficinas de Lima |
| WAN | Países o sedes remotas | Conexión Lima con la sede secundaria |

Una red de empresa suele combinar todos los tipos. La sede principal tiene una LAN cableada, una WLAN para móviles, una WAN hacia la sede secundaria y enlaces a Internet.

### Modelos de servicio

- **Cliente-servidor:** el cliente solicita y el servidor responde. Ejemplo: PC consultando `SRV-DC01`.
- **Punto a punto:** dos extremos intercambian directamente. Ejemplo: una conexión SSH.
- **Difusión:** un emisor alcanza a varios receptores. Ejemplo: ARP dentro de la LAN.

## 2. Topologías de red

La topología física describe cómo se conectan los equipos; la lógica describe cómo fluye el tráfico.

| Topología | Ventaja | Limitación | Uso típico |
|---|---|---|---|
| Estrella | Falla un enlace y el resto sigue operativo | Depende del switch central | LAN moderna |
| Árbol jerárquico | Escala por pisos y armarios | Requiere diseño de uplinks | Campus de varios pisos |
| Malla | Alta redundancia | Costo y complejidad | Núcleo de red, WAN crítica |
| Hub-and-spoke | Centraliza la administración | El centro es punto único de falla | Sedes conectadas a la sede principal |
| Anillo | Protección ante un corte | Reconfiguración y costo | Fibra metropolitana |
| Bus | Sencilla y económica | Colisiones y falla total ante corte | Redes legacy |

En Andes se usa **estrella en cada piso** y **hub-and-spoke entre sedes**: los switches de piso suben a un switch de distribución; la sede secundaria se conecta a la principal por un enlace WAN.

```mermaid
flowchart TB
  WAN["WAN / Internet"] --> FW["Firewall"]
  FW --> CORE["Switch de distribución"]
  CORE --> P1["Switch piso 1"]
  CORE --> P2["Switch piso 2"]
  CORE --> SRV["Switch servidores"]
  P1 --> PC1["PC usuarios"]
  P2 --> AP["AP Wi-Fi"]
  SRV --> DC["SRV-DC01"]
```

## 3. Modelo OSI

El modelo OSI (Open Systems Interconnection, interconexión de sistemas abiertos) divide la comunicación en siete capas. Es un modelo de referencia para razonar, no una implementación obligatoria.

| Capa | Nombre | Función | PDU | Ejemplos |
|---|---|---|---|---|
| 7 | Aplicación | Interfaz con el usuario y servicios | Datos | HTTP, DNS, SMTP |
| 6 | Presentación | Formato, cifrado, compresión | Datos | TLS, JPEG, UTF-8 |
| 5 | Sesión | Diálogo y sesiones | Datos | RPC, NetBIOS |
| 4 | Transporte | Entrega extremo a extremo, puertos | Segmento/datagrama | TCP, UDP |
| 3 | Red | Direccionamiento lógico y routing | Paquete | IP, ICMP |
| 2 | Enlace de datos | Direccionamiento físico y tramas | Trama | Ethernet, 802.11, ARP |
| 1 | Física | Señales, conectores, medio | Bits | UTP, fibra, radio |

Regla práctica: cada capa ofrece un servicio a la capa superior y utiliza el servicio de la inferior. Un problema en la capa 1 impide que las capas superiores funcionen, aunque la configuración de la aplicación sea correcta.

### Dispositivos por capa

- **Capa 1:** repetidor, hub, cable, conector, transceptor.
- **Capa 2:** switch, bridge, punto de acceso (en su función de puente).
- **Capa 3:** router, firewall con routing, switch capa 3.
- **Capa 4 y superiores:** balanceador, proxy, servidor de aplicaciones, firewall de aplicación.

Un firewall moderno puede inspeccionar varias capas; se clasifica según la función que realiza en el diseño.

## 4. Modelo TCP/IP

TCP/IP es la suite que usa Internet y la mayoría de las redes corporativas. Se describe en cuatro capas:

| TCP/IP | Equivalencia OSI | Protocolos |
|---|---|---|
| Aplicación | 5, 6 y 7 | HTTP, HTTPS, DNS, DHCP, SMTP, SSH |
| Transporte | 4 | TCP, UDP, QUIC |
| Internet | 3 | IPv4, IPv6, ICMP, ICMPv6 |
| Acceso a red | 1 y 2 | Ethernet, Wi-Fi, ARP, PPP |

El modelo TCP/IP no tiene una capa de sesión separada; esas funciones las asumen la aplicación y el transporte.

### Encapsulación

Cuando un navegador abre `https://intranet.andes.local`:

1. La aplicación genera una solicitud HTTP.
2. TLS cifra el contenido y agrega su cabecera.
3. TCP agrega puertos de origen y destino, secuencia y control.
4. IP agrega direcciones de origen y destino.
5. Ethernet agrega MAC de origen y destino, y FCS.
6. La tarjeta transmite bits por el cable o el aire.

En el receptor ocurre el proceso inverso: desencapsulación capa por capa. Un analizador como Wireshark muestra ese resultado.

```mermaid
flowchart LR
  APP["Datos de aplicación"] --> TCP["Segmento TCP"]
  TCP --> IP["Paquete IP"]
  IP --> ETH["Trama Ethernet"]
  ETH --> BITS["Bits en el medio"]
```

## 5. Ethernet y direcciones MAC

Ethernet es el estándar IEEE 802.3 para LAN cableadas. Define el formato de trama, el direccionamiento MAC, las velocidades y los medios físicos.

### Formato de trama Ethernet II

| Campo | Tamaño | Función |
|---|---|---|
| Preámbulo | 7 bytes | Sincronización del receptor |
| SFD | 1 byte | Inicio de trama |
| MAC destino | 6 bytes | Dispositivo o grupo destinatario |
| MAC origen | 6 bytes | Interfaz que transmite |
| EtherType | 2 bytes | Protocolo de capa superior; `0x0800` IPv4, `0x86DD` IPv6, `0x8100` 802.1Q |
| Datos | 46–1500 bytes | Carga útil; se rellena si es menor de 46 |
| FCS | 4 bytes | Verificación CRC |

La trama mínima es de 64 bytes incluyendo FCS; la máxima estándar es 1518 bytes sin etiqueta VLAN y 1522 bytes con 802.1Q. El MTU habitual es 1500 bytes de carga IP.

### Dirección MAC

Una MAC tiene 48 bits, escrita como seis octetos hexadecimales: `3C:52:82:1A:4B:7E`.

- Los primeros 24 bits son el **OUI** (Organizationally Unique Identifier) y identifican al fabricante.
- Los últimos 24 bits los asigna el fabricante a la interfaz.
- `FF:FF:FF:FF:FF:FF` es broadcast y llega a todos los hosts del dominio de broadcast.
- Una MAC con el bit menos significativo del primer octeto en 1 es multicast.
- Las MAC son locales al segmento; un router las reemplaza en cada salto.

Los sistemas operativos pueden mostrar la MAC con `ipconfig /all`, `getmac /v`, `ip link` o `ip -br link`.

## 6. Switch, dominios y aprendizaje de MAC

Un switch aprende la MAC de origen de cada trama y la asocia al puerto de entrada. Luego reenvía las tramas dirigidas a esa MAC solo por el puerto correspondiente. Si no conoce la MAC de destino, la inunda por todos los puertos de la VLAN, excepto por el que recibió la trama.

Conceptos clave:

- **Dominio de colisión:** conjunto de dispositivos que compiten por el mismo medio. Cada puerto de switch full-duplex es su propio dominio de colisión.
- **Dominio de broadcast:** conjunto de dispositivos que reciben una trama broadcast. Un switch sin VLAN forma un solo dominio; cada VLAN forma uno distinto.
- **Full-duplex:** transmisión simultánea en ambos sentidos; no hay colisiones.
- **Half-duplex:** un solo sentido a la vez; requiere CSMA/CD en Ethernet clásico.
- **Duplex mismatch:** un extremo en full y otro en half genera colisiones, CRC y bajo rendimiento.

Un hub repite señales a todos los puertos y comparte el dominio de colisión. Ya no se instala en redes nuevas.

## 7. TCP, UDP, puertos y sockets

### TCP

TCP (Transmission Control Protocol) es orientado a conexión y confiable:

- Establece la conexión con un saludo de tres vías: SYN, SYN-ACK, ACK.
- Numera los bytes y confirma recepción.
- Retransmite lo perdido y ordena los segmentos.
- Controla el flujo con ventana y la congestión con algoritmos del emisor.
- Cierra con FIN/ACK o aborta con RST.

Se usa en HTTP/HTTPS, SSH, SMTP, IMAP, POP3, SMB, RDP y bases de datos.

### UDP

UDP (User Datagram Protocol) no establece conexión ni garantiza entrega, orden o duplicados. Su cabecera es de 8 bytes y tiene menos sobrecarga. Se usa en DNS, DHCP, NTP, SNMP, TFTP, VoIP y video en tiempo real. QUIC, base de HTTP/3, usa UDP con control de congestión propio.

### Puertos y sockets

Un puerto identifica un servicio dentro de un host. Un socket es la combinación de dirección IP, protocolo y puerto. Los puertos 0–1023 son bien conocidos; 1024–49151 son registrados; 49152–65535 son efímeros o dinámicos en la práctica.

| Puerto | Protocolo | Servicio |
|---|---|---|
| 20/21 | TCP | FTP (datos/control) |
| 22 | TCP | SSH y SFTP |
| 23 | TCP | Telnet, inseguro |
| 25 | TCP | SMTP entre servidores |
| 53 | UDP/TCP | DNS |
| 67/68 | UDP | DHCP servidor/cliente |
| 69 | UDP | TFTP |
| 80 | TCP | HTTP |
| 110 | TCP | POP3 |
| 123 | UDP | NTP |
| 143 | TCP | IMAP |
| 161/162 | UDP | SNMP |
| 389/636 | TCP | LDAP/LDAPS |
| 443 | TCP/UDP | HTTPS y HTTP/3 |
| 445 | TCP | SMB |
| 587 | TCP | SMTP submission |
| 993 | TCP | IMAPS |
| 995 | TCP | POP3S |
| 3389 | TCP | RDP |

Abrir un puerto en el firewall no garantiza que el servicio escuche. Primero se verifica el servicio en el host y después la regla de red.

## 8. ARP, DNS y DHCP en una comunicación

### ARP

ARP (Address Resolution Protocol) resuelve una IPv4 a una MAC dentro de la LAN. El emisor difunde una petición "¿Quién tiene `192.168.10.10`?" y el destinatario responde con su MAC. La respuesta se guarda en la caché ARP.

Si el destino está en otra red, el host no pide la MAC del destino final: pide la MAC de su **gateway**. El router recibe la trama, la desencapsula y genera una nueva trama hacia el siguiente salto.

### DNS

DNS traduce nombres como `srv-dc01.andes.local` a direcciones IP. Sin DNS, el usuario tendría que recordar direcciones; además, Active Directory depende de DNS para localizar servicios. En la red de Andes, `SRV-DC01` es el servidor DNS de los clientes.

### DHCP

DHCP entrega configuración IP automáticamente mediante cuatro mensajes: Discover, Offer, Request y Ack (DORA). El servidor puede entregar IP, máscara, gateway, DNS, dominio y duración de la concesión. Si el cliente no recibe respuesta, Windows usa una dirección APIPA `169.254.x.x`, señal clásica de fallo DHCP.

## 9. Procedimiento: inspeccionar la configuración y el vecindario

**Objetivo:** obtener evidencia de capa 2 y capa 3 en un cliente Windows y en un cliente Linux.

**Requisitos:** equipo con Windows 11 o Linux, acceso a una red con gateway, permisos de usuario; algunos comandos requieren administrador.

### Windows

```powershell
ipconfig /all
getmac /v
arp -a
ping -n 4 192.168.10.10
tracert -d 192.168.10.10
```

Qué revisar en `ipconfig /all`:

- **Descripción:** modelo de la tarjeta y Driver.
- **Dirección física:** MAC.
- **DHCP habilitado:** sí o no.
- **Dirección IPv4:** debe pertenecer a la subred correcta.
- **Máscara de subred:** define la red local.
- **Puerta de enlace predeterminada:** debe estar en la misma subred.
- **Servidores DNS:** deben responder.
- **Concesión obtenida/expira:** indica si el DHCP renovó.

`arp -a` muestra la tabla ARP. Una entrada `dinámica` para el gateway es normal. Una entrada duplicada con MAC distinta puede indicar conflicto o suplantación.

### Linux

```bash
ip -br addr
ip -br link
ip route
ip neigh
ping -c 4 192.168.10.10
```

`ip -br addr` resume interfaz, estado, dirección y prefijo. `ip route` muestra la ruta por defecto con la palabra `default`. `ip neigh` es la tabla ARP/ND; `REACHABLE` indica una entrada válida y `STALE` una entrada antigua que se verificará al usarla.

## 10. Procedimiento: observar ARP y ICMP con tcpdump

**Objetivo:** ver la resolución ARP y el intercambio ICMP de un `ping`.

**Preparación:** en Linux, instalar `tcpdump` y ejecutar con `sudo`. En Windows se puede usar Wireshark con el adaptador correcto.

```bash
sudo tcpdump -i any -nn -c 10 'arp or icmp'
```

En otra terminal:

```bash
ping -c 2 192.168.10.10
```

Salida esperada, simplificada:

```text
ARP, Request who-has 192.168.10.10 tell 192.168.10.50
ARP, Reply 192.168.10.10 is-at 3c:52:82:1a:4b:7e
IP 192.168.10.50 > 192.168.10.10: ICMP echo request
IP 192.168.10.10 > 192.168.10.50: ICMP echo reply
```

Interpretación:

- La petición ARP es broadcast; la respuesta es unicast.
- El primer `ping` puede tardar más por la resolución ARP; los siguientes usan la caché.
- Si hay petición ARP sin respuesta, el problema está en capa 2 o en el host destino.
- Si hay ARP y no hay ICMP reply, revisar firewall del host, VLAN o ruta de retorno.

## 11. Caso empresarial: usuario no accede a la carpeta compartida

**Síntomas:** el usuario abre `\\SRV-FS01\Contabilidad` y recibe "no se puede acceder a esta ubicación".

**Preguntas de diagnóstico:**

1. ¿Otros usuarios acceden a la misma carpeta?
2. ¿El equipo tiene IP válida o APIPA?
3. ¿Resuelve `SRV-FS01.andes.local`?
4. ¿Responde `ping` a la IP del servidor?
5. ¿El puerto 445 está accesible?
6. ¿El usuario conserva permisos NTFS y de recurso compartido?

**Hipótesis y comprobaciones:**

- Si la IP es `169.254.x.x`, el problema es DHCP o VLAN.
- Si el nombre no resuelve pero la IP responde, el problema es DNS.
- Si la IP no responde, revisar ruta, switch, firewall o servidor.
- Si el puerto 445 no conecta, revisar firewall y servicio SMB.
- Si la conexión funciona pero niega acceso, revisar permisos y credenciales.

**Solución típica:** renovar DHCP, corregir DNS, habilitar la regla de firewall o corregir la pertenencia a grupo. **Verificación:** `ping`, `Test-NetConnection -Port 445` y acceso a la carpeta. **Documentación:** hora, usuario, equipo, IP, causa y cambio aplicado.

## 12. Buenas prácticas

- Documentar el direccionamiento antes de configurar equipos.
- Usar etiquetas en puertos, cables y patch panels.
- No asignar direcciones estáticas dentro del rango DHCP sin exclusión.
- Verificar duplex y velocidad en enlaces críticos; evitar autonegociación inconsistente.
- Mantener un diagrama actualizado de switches, VLAN y enlaces.
- Separar la red de invitados de la red corporativa.
- Desconfiar de un `ping` exitoso: no prueba que la aplicación, el puerto o la autenticación funcionen.
- Capturar tráfico solo con autorización y durante el tiempo mínimo necesario.

## 13. Errores que debe evitar un profesional

- Decir "la red está caída" sin especificar qué red, qué servicio y qué usuarios.
- Cambiar la IP del servidor sin revisar DNS, DHCP y reglas de firewall.
- Conectar un switch adicional sin controlar bucles; STP puede bloquear puertos, pero un diseño incorrecto genera tormentas.
- Confundir la dirección MAC del gateway con la del destino final.
- Usar `arp -d` o `ip neigh flush` como primera acción, borrando evidencia.
- Interpretar `request timed out` como "el servidor está apagado" sin probar gateway y ruta.
- Instalar un AP con la misma SSID y seguridad distinta, provocando fallos de roaming.
- Abrir ICMP a Internet y creer que eso resuelve problemas de aplicación.

## 14. Preguntas de repaso

1. ¿Qué diferencia hay entre una trama Ethernet y un paquete IP?
2. ¿Qué dispositivo separa dominios de broadcast y cuál no?
3. ¿Por qué un host envía ARP al gateway y no al servidor remoto?
4. ¿Qué campos de `ipconfig /all` confirman que DHCP funcionó?
5. ¿Qué indica una dirección `169.254.x.x`?
6. ¿En qué se diferencian TCP y UDP?
7. ¿Qué puerto usa HTTPS y qué protocolo de transporte emplea normalmente?
8. ¿Qué evidencia aporta `tcpdump` que no aporta `ping`?
9. ¿Por qué un ping a una IP puede funcionar y el acceso por nombre fallar?
10. ¿Qué se debe documentar antes de cambiar la configuración de un switch?

## 15. Ejemplo práctico guiado

**Escenario:** el equipo `CL01` de Andes Soluciones tiene IP `192.168.10.150/24`, gateway `192.168.10.1` y DNS `192.168.10.10`. El usuario no abre `intranet.andes.local`, pero sí responde `ping 192.168.10.10`.

1. Ejecutar `ipconfig /all` y confirmar IP, máscara, gateway y DNS.
2. Ejecutar `ping 192.168.10.1` para validar el gateway.
3. Ejecutar `ping 192.168.10.10` para validar el servidor.
4. Ejecutar `nslookup intranet.andes.local 192.168.10.10`.
5. Si `nslookup` devuelve `can't find`, revisar la zona DNS y el registro del servidor.
6. Si devuelve una IP, ejecutar `Test-NetConnection intranet.andes.local -Port 443`.
7. Si el puerto falla, revisar firewall del servidor y servicio web.
8. Si el puerto responde, revisar certificado, proxy y configuración del navegador.
9. Documentar cada salida y la causa raíz.

La conclusión no se escribe hasta tener evidencia. "DNS no resuelve" es una hipótesis; la salida de `nslookup` la confirma o la descarta.

## 16. Referencias

- [Cisco — OSI Model](https://www.cisco.com/c/en/us/support/docs/ip/routing-information-protocol-rip/13788-3.html) — Documentación oficial. Consultado: 2026-12-11.
- [IEEE 802.3 — Ethernet](https://standards.ieee.org/ieee/802.3/) — Estándar oficial. Consultado: 2026-12-11.
- [IETF RFC 826 — Ethernet Address Resolution Protocol](https://datatracker.ietf.org/doc/html/rfc826) — Documento oficial. Consultado: 2026-12-11.
- [IETF RFC 9293 — Transmission Control Protocol](https://datatracker.ietf.org/doc/html/rfc9293) — Documento oficial. Consultado: 2026-12-11.
- [IETF RFC 768 — User Datagram Protocol](https://datatracker.ietf.org/doc/html/rfc768) — Documento oficial. Consultado: 2026-12-11.
- [IANA — Service Name and Transport Protocol Port Number Registry](https://www.iana.org/assignments/service-names-port-numbers/service-names-port-numbers.xhtml) — Registro oficial. Consultado: 2026-12-11.
- [Microsoft Learn — ipconfig](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/ipconfig) — Documentación oficial. Consultado: 2026-12-11.
- [Wireshark — User's Guide](https://www.wireshark.org/docs/wsug_html_chunked/) — Documentación oficial. Consultado: 2026-12-11.

## 17. Navegación

- [README del módulo](README.md)
- [Siguiente lección: IPv4, IPv6 y subnetting](02-ipv4-ipv6-subnetting.md)
- [Laboratorio del módulo](LABORATORIO.md)
