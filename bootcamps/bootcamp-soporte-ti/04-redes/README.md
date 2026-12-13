# Módulo 04 — Redes

Este módulo desarrolla los fundamentos de redes que necesita un profesional de soporte TI: desde el modelo OSI y Ethernet hasta el direccionamiento IP, VLAN, enrutamiento, Wi-Fi, cableado estructurado y diagnóstico de conectividad. El contenido se aplica a la empresa de referencia **Andes Soluciones S.A.C.**, con sede principal en Lima, sede secundaria, 80 usuarios, dominio `andes.local`, red `192.168.10.0/24` y servidor `SRV-DC01` en `192.168.10.10`.

## 1. Introducción

La mayor parte de los tickets de soporte tiene una causa de red: un equipo no obtiene dirección IP, una aplicación no resuelve un nombre DNS, una impresora de red dejó de responder, la VPN no conecta o la reunión de Teams se corta. Sin un método para leer direcciones, máscaras, rutas y tablas ARP, el soporte se convierte en prueba y error.

En Andes Soluciones S.A.C. conviven dos sedes conectadas por un enlace WAN, una red de usuarios, una red de servidores, una red de invitados y varios puntos de acceso Wi-Fi. El técnico de soporte debe identificar en qué capa falla la comunicación, recolectar evidencia con comandos y escalar con datos concretos cuando el problema supera su alcance.

Este módulo no forma especialistas en configuración de proveedores de Internet ni arquitectos de red. Forma profesionales capaces de instalar, verificar, documentar y diagnosticar una red pequeña o mediana, y de conversar con un administrador de red usando el vocabulario correcto.

## 2. Objetivos de aprendizaje medibles

Al finalizar el módulo, el estudiante podrá:

1. Explicar las siete capas del modelo OSI y las cuatro capas del modelo TCP/IP, asociando protocolos y dispositivos a cada capa.
2. Interpretar una dirección IPv4, su máscara, su red, su broadcast y su rango de hosts utilizables.
3. Dividir una red `/24` en subredes de tamaño fijo y variable, y documentar el plan de direccionamiento resultante.
4. Configurar y verificar direccionamiento IPv4/IPv6, gateway, DNS y DHCP en Windows y Linux.
5. Diferenciar switch, router, punto de acceso y firewall según su función y dominio de red.
6. Explicar VLAN, enlace troncal 802.1Q, enrutamiento entre VLAN y NAT/PAT con un ejemplo aplicado.
7. Diagnosticar conectividad con `ipconfig`, `ping`, `tracert`, `pathping`, `nslookup`, `netstat`, `arp`, `route`, `ip`, `ss`, `dig` y capturas de tráfico.
8. Interpretar pérdida de paquetes, latencia, jitter, errores de duplex y fallos de DNS o DHCP.
9. Diseñar una red pequeña para 80 usuarios con segmentación, direccionamiento, Wi-Fi y seguridad básica.
10. Documentar una incidencia de red con evidencia, hipótesis, acciones y verificación.

## 3. Conocimientos previos necesarios

- Uso básico de Windows 11 y línea de comandos (`cmd` y PowerShell).
- Nociones de Linux y acceso a una terminal (`bash`).
- Conceptos de hardware: tarjeta de red, switch, router, punto de acceso, cable UTP.
- Operaciones con binario y potencias de dos; si no se dominan, repasar antes de la lección 02.
- Manejo de máquinas virtuales, porque los laboratorios se ejecutan con Hyper-V, VirtualBox o VMware Workstation.
- Lectura de documentos técnicos en inglés; las referencias oficiales están en ese idioma.

## 4. Alcance y límites del módulo

**Incluye:**

- Fundamentos de LAN, WAN, MAN, WLAN, topologías y modelos de referencia.
- Ethernet, MAC, tramas, switching y dominios de red.
- IPv4, IPv6, máscaras, CIDR, subnetting, VLSM y direcciones públicas y privadas.
- Gateway, DNS, DHCP, ARP, NAT y PAT.
- TCP, UDP, puertos y protocolos de aplicación.
- Switches, routers, puntos de acceso, firewalls, VLAN, troncales y enrutamiento.
- Wi-Fi, estándares, bandas, seguridad y cableado estructurado.
- Diagnóstico de conectividad y diseño de una red pequeña.

**No incluye:**

- Configuración avanzada de proveedores WAN, MPLS o BGP a escala de operador.
- Diseño de centros de datos, SD-WAN, fabric de data center o redes inalámbricas de alta densidad.
- Certificaciones Cisco, CompTIA o equivalentes; el módulo prepara para el trabajo, no para un examen.
- Configuración de servidores de dominio, que se desarrolla en los módulos 06 y 07.
- Pruebas de intrusión, evasión de controles o técnicas ofensivas.

## 5. Índice de lecciones

1. [Fundamentos, modelo OSI/TCP-IP y Ethernet](01-fundamentos-osi-tcpip-ethernet.md)
2. [IPv4, IPv6, subnetting y servicios de red](02-ipv4-ipv6-subnetting.md)
3. [Switches, VLAN, enrutamiento y NAT](03-switches-vlan-routing-nat.md)
4. [Wi-Fi, cableado estructurado y seguridad](04-wifi-cableado-seguridad.md)
5. [Diagnóstico de conectividad](05-diagnostico-conectividad.md)
6. [Laboratorio integrador del módulo](LABORATORIO.md)

## 6. Mapa de contenidos

| Tema | Archivo | Resultado esperado |
|---|---|---|
| Capas, encapsulación, Ethernet, MAC | [01-fundamentos-osi-tcpip-ethernet.md](01-fundamentos-osi-tcpip-ethernet.md) | Explicar cómo viaja una trama y dónde falla |
| IPv4, IPv6, máscaras, CIDR, subnetting | [02-ipv4-ipv6-subnetting.md](02-ipv4-ipv6-subnetting.md) | Calcular redes y documentar direccionamiento |
| VLAN, troncales, routing, NAT/PAT | [03-switches-vlan-routing-nat.md](03-switches-vlan-routing-nat.md) | Segmentar y enrutar una red pequeña |
| Wi-Fi, cableado, seguridad física | [04-wifi-cableado-seguridad.md](04-wifi-cableado-seguridad.md) | Instalar y verificar accesos cableados e inalámbricos |
| Diagnóstico y comandos | [05-diagnostico-conectividad.md](05-diagnostico-conectividad.md) | Aislar fallas con evidencia |
| Práctica integral | [LABORATORIO.md](LABORATORIO.md) | Implementar y verificar la red de Andes |

## 7. Herramientas utilizadas y licenciamiento

| Herramienta | Uso | Licenciamiento |
|---|---|---|
| Windows 11 Pro/Enterprise | Cliente de pruebas, comandos `ipconfig`, `ping`, `tracert` | Licencia comercial de Microsoft |
| Windows Server 2022/2025 Evaluation | Servicios DNS y DHCP del laboratorio | Evaluación de 180 días, uso limitado a pruebas |
| Ubuntu Server 24.04 LTS | Cliente Linux, router virtual, capturas | Software libre, licencia GPL y componentes asociados |
| Hyper-V | Virtualización del laboratorio | Incluido en Windows Pro/Enterprise y Windows Server |
| Oracle VirtualBox | Alternativa de virtualización | GPLv3; Extension Pack con licencia PUEL |
| VMware Workstation Pro | Alternativa de virtualización | Licencia comercial; verificar condiciones vigentes |
| Wireshark | Análisis de tráfico | GPLv2 |
| Cisco Packet Tracer | Simulación opcional de switches y routers | Uso gratuito con cuenta de Cisco Networking Academy |
| Cable tester y certifier | Verificación física de cableado | Equipo de laboratorio o proveedor |

No se requiere comprar hardware de red para completar el módulo. Los ejercicios de VLAN y enrutamiento pueden simularse o realizarse con equipo administrable si el centro de formación dispone de él.

## 8. Resumen de conceptos fundamentales

- **LAN (Local Area Network, red de área local):** red de un edificio o campus, normalmente Ethernet o Wi-Fi.
- **WAN (Wide Area Network, red de área amplia):** interconecta sedes o redes remotas mediante un proveedor.
- **WLAN (Wireless Local Area Network, red local inalámbrica):** LAN implementada con IEEE 802.11.
- **Dirección IP:** identificador lógico de una interfaz; IPv4 tiene 32 bits e IPv6 tiene 128 bits.
- **Máscara de subred:** indica qué bits de la dirección identifican la red y cuáles el host.
- **Gateway predeterminado:** router al que se envía el tráfico cuando el destino no está en la red local.
- **DNS (Domain Name System, sistema de nombres de dominio):** traduce nombres a direcciones IP.
- **DHCP (Dynamic Host Configuration Protocol, protocolo de configuración dinámica de host):** entrega IP, máscara, gateway y DNS de forma automática.
- **ARP (Address Resolution Protocol, protocolo de resolución de direcciones):** obtiene la MAC asociada a una IPv4 dentro de la LAN.
- **NAT (Network Address Translation, traducción de direcciones de red):** traduce direcciones privadas a públicas; PAT además usa puertos.
- **VLAN (Virtual Local Area Network, red local virtual):** separa lógicamente una LAN en dominios de broadcast independientes.
- **Trunk:** enlace que transporta varias VLAN mediante etiquetas 802.1Q.
- **Switch:** reenvía tramas dentro de una VLAN según la MAC de destino.
- **Router:** reenvía paquetes entre redes según la tabla de enrutamiento.
- **Punto de acceso:** conecta clientes Wi-Fi a la red cableada.
- **Firewall:** filtra tráfico según reglas de seguridad.

## 9. Arquitectura de referencia de Andes Soluciones S.A.C.

La sede principal usa `192.168.10.0/24` para usuarios y servidores, `192.168.30.0/24` para invitados y `192.168.99.0/24` para gestión. La sede secundaria usa `192.168.20.0/24`. El enlace entre sedes se enruta por un firewall o router.

```mermaid
flowchart TB
  Internet((Internet)) --> FW["Firewall perimetral"]
  FW --> RTR["Router / L3"]
  RTR --> SW10["Switch VLAN 10<br/>Usuarios y servidores"]
  RTR --> SW30["Switch VLAN 30<br/>Invitados"]
  RTR --> SW99["Switch VLAN 99<br/>Gestión"]
  SW10 --> DC["SRV-DC01<br/>192.168.10.10"]
  SW10 --> FS["SRV-FS01<br/>192.168.10.20"]
  SW10 --> PC["Clientes DHCP<br/>192.168.10.100-199"]
  SW30 --> GUEST["Wi-Fi invitados<br/>192.168.30.0/24"]
  SW99 --> AP["AP y switches<br/>192.168.99.0/24"]
  RTR --> WAN["Enlace WAN"]
  WAN --> SEDE2["Sede secundaria<br/>192.168.20.0/24"]
```

Plan de direccionamiento base de la sede principal:

| Rol | Dirección o rango | Asignación |
|---|---|---|
| Gateway | `192.168.10.1` | Estática en firewall/router |
| SRV-DC01 | `192.168.10.10` | Estática; DNS y DHCP |
| SRV-FS01 | `192.168.10.20` | Estática; archivos |
| Impresoras | `192.168.10.30-39` | Estática o reserva DHCP |
| Switches y AP | `192.168.99.10-29` | VLAN 99, estática |
| Clientes | `192.168.10.100-199` | DHCP |
| Servidores futuros | `192.168.10.40-59` | Estática |
| Reserva | `192.168.10.200-254` | Equipos temporales |

## 10. Procedimientos clave

| Procedimiento | Resumen | Lección |
|---|---|---|
| Verificar configuración IP | `ipconfig /all` en Windows; `ip -br addr` en Linux | [02](02-ipv4-ipv6-subnetting.md) |
| Probar alcance | `ping` al gateway, al servidor y a un destino externo | [05](05-diagnostico-conectividad.md) |
| Trazar ruta | `tracert -d` o `traceroute -n`; `pathping` para pérdida | [05](05-diagnostico-conectividad.md) |
| Resolver DNS | `nslookup nombre servidor` o `dig nombre @servidor` | [05](05-diagnostico-conectividad.md) |
| Revisar puertos | `netstat -ano` o `ss -tulpn` | [05](05-diagnostico-conectividad.md) |
| Revisar ARP | `arp -a` o `ip neigh` | [01](01-fundamentos-osi-tcpip-ethernet.md) |
| Revisar rutas | `route print` o `ip route` | [03](03-switches-vlan-routing-nat.md) |
| Configurar VLAN y trunk | Crear VLAN, asignar puertos access, configurar trunk 802.1Q | [03](03-switches-vlan-routing-nat.md) |
| Certificar cableado | Prueba de mapa de pines, longitud y certificación | [04](04-wifi-cableado-seguridad.md) |

## 11. Escenarios empresariales que cubre

1. **Un equipo no obtiene dirección IP.** El cliente muestra `169.254.x.x`; se revisa DHCP, cable, switch y alcance.
2. **Un usuario no abre la carpeta compartida.** Se verifica IP, DNS, ping al servidor, puerto 445 y permisos.
3. **La impresora de red dejó de funcionar.** Se comprueba IP, ARP, ping, puerto 9100 o 631 y cola de impresión.
4. **La sede secundaria no accede a los servidores de Lima.** Se revisan rutas, gateway, firewall y NAT.
5. **El Wi-Fi se cae en la sala de reuniones.** Se mide cobertura, interferencia, roaming y seguridad.
6. **La VPN conecta pero no resuelve nombres.** Se revisan DNS, sufijos de búsqueda y rutas divididas.
7. **La red va lenta en horas punta.** Se mide latencia, pérdida, saturación de enlace, duplex y broadcast.
8. **Se habilita un nuevo puesto de trabajo.** Se asigna VLAN, IP, DNS, correo, impresora y se documenta.
9. **Se detecta un switch con errores.** Se revisan CRC, colisiones, flaps de puerto y cableado.
10. **Se segmenta la red de invitados.** Se crea VLAN, se aplican reglas de firewall y se limita el acceso a la LAN.

## 12. Diagnóstico y solución de problemas

El método del módulo es bottom-up cuando no hay contexto y top-down cuando se sospecha una aplicación:

```mermaid
flowchart TD
  A["Falla reportada"] --> B{"¿Hay enlace físico?"}
  B -->|No| C["Cable, puerto, switch, NIC"]
  B -->|Sí| D{"¿Tiene IP válida?"}
  D -->|No| E["DHCP, VLAN, alcance, reserva"]
  D -->|Sí| F{"¿Ping al gateway?"}
  F -->|No| G["VLAN, cable, ARP, gateway"]
  F -->|Sí| H{"¿Ping a IP remota?"}
  H -->|No| I["Ruta, firewall, NAT, WAN"]
  H -->|Sí| J{"¿Resuelve DNS?"}
  J -->|No| K["DNS, sufijo, firewall 53"]
  J -->|Sí| L["Aplicación, puerto, credenciales"]
```

Antes de cambiar configuraciones se registra el estado: dirección IP, máscara, gateway, DNS, ruta, tabla ARP, hora y usuario. Un cambio sin evidencia impide saber qué resolvió el problema.

## 13. Errores frecuentes

- Confundir dirección de red o broadcast con direcciones asignables a hosts.
- Configurar un gateway fuera de la subred del equipo.
- Usar `192.168.1.0/24` en todas las sedes y provocar conflictos de direcciones.
- Crear VLAN sin actualizar el trunk o sin enrutamiento entre VLAN.
- Conectar un cable de consola o crossover donde se requiere un patch straight-through.
- Asignar direcciones estáticas dentro del rango DHCP sin exclusión.
- Olvidar el DNS del cliente y diagnosticar la aplicación cuando falla la resolución.
- Interpretar un `ping` exitoso como prueba de que la aplicación funciona.
- Reiniciar equipos sin recolectar evidencia ni documentar la incidencia.
- Abrir todos los puertos del firewall para "probar" y dejarlos abiertos.

## 14. Seguridad y consideraciones profesionales

- Aplicar mínimo privilegio: el técnico no debe usar cuentas de administrador de dominio para tareas rutinarias.
- Segmentar invitados, voz, usuarios, servidores y gestión en VLAN o redes separadas.
- No conectar switches o routers no autorizados a la red de producción.
- Cambiar credenciales por defecto de switches, AP y firewalls; almacenarlas en un gestor de secretos.
- Usar WPA3 o WPA2-Enterprise con 802.1X; evitar WEP, WPA y TKIP.
- Mantener firmware de red actualizado y con soporte del fabricante.
- Documentar direcciones, VLAN, puertos y reglas antes de modificarlos.
- Solicitar autorización del área de seguridad o jefatura para cambios en firewall, VLAN o enlaces WAN.
- No capturar tráfico ajeno sin autorización; las capturas pueden contener datos personales.
- Tener un plan de reversión: configuración anterior, respaldo, ventana de cambio y responsable.

## 15. Documentación que debe producir el estudiante

1. Plano lógico de la red con subredes, VLAN, gateway y enlaces.
2. Tabla de direccionamiento con rol, IP, máscara, gateway, DNS y VLAN.
3. Inventario de switches, routers, AP y firewalls con marca, modelo, serie, firmware y ubicación.
4. Diagrama de cableado y etiquetado de patch panels y puertos.
5. Registro de cambios con fecha, autor, motivo, configuración anterior y nueva.
6. Procedimiento de diagnóstico con comandos y resultados esperados.
7. Capturas o salidas de comandos de verificación del laboratorio.
8. Informe final con hallazgos, limitaciones y recomendaciones.

## 16. Glosario del módulo

- **AP (Access Point, punto de acceso):** dispositivo que conecta clientes inalámbricos a la LAN.
- **ARP:** protocolo que resuelve IPv4 a MAC dentro de la LAN.
- **Broadcast:** transmisión a todos los hosts del dominio de broadcast.
- **CIDR:** notación de prefijo que indica cuántos bits identifican la red.
- **DHCP:** servicio que asigna configuración IP automáticamente.
- **DNS:** sistema jerárquico que traduce nombres a direcciones.
- **Ethernet:** estándar IEEE 802.3 para redes cableadas.
- **Gateway:** puerta de enlace hacia otras redes.
- **MAC:** dirección física de 48 bits de una interfaz de red.
- **MTU:** tamaño máximo de unidad de transmisión en una interfaz.
- **NAT:** traducción de direcciones entre redes.
- **PAT:** NAT con traducción de puertos para compartir una IP pública.
- **Ping:** utilidad que envía ICMP Echo Request y mide respuesta.
- **PoE:** alimentación eléctrica por el cable Ethernet.
- **Subred:** división lógica de una red IP.
- **Switch:** dispositivo de capa 2 que reenvía tramas por MAC.
- **TCP:** protocolo de transporte orientado a conexión y confiable.
- **Trunk:** enlace que transporta múltiples VLAN etiquetadas.
- **UDP:** protocolo de transporte sin conexión ni garantía de entrega.
- **VLAN:** red local virtual separada lógicamente.
- **WLAN:** red local inalámbrica basada en IEEE 802.11.
- **WPA3:** estándar de seguridad Wi-Fi que reemplaza a WPA2.

## 17. Referencias oficiales

- [Cisco — IP Addressing and Subnetting for New Users](https://www.cisco.com/c/en/us/support/docs/ip/routing-information-protocol-rip/13788-3.html) — Documentación oficial. Consultado: 2026-12-11.
- [IEEE 802.3 — Ethernet](https://standards.ieee.org/ieee/802.3/) — Estándar oficial. Consultado: 2026-12-11.
- [IEEE 802.1Q — Bridges and Bridged Networks](https://standards.ieee.org/ieee/802.1Q/) — Estándar oficial. Consultado: 2026-12-11.
- [IETF RFC 1918 — Address Allocation for Private Internets](https://datatracker.ietf.org/doc/html/rfc1918) — Documento oficial. Consultado: 2026-12-11.
- [IETF RFC 8200 — Internet Protocol, Version 6](https://datatracker.ietf.org/doc/html/rfc8200) — Documento oficial. Consultado: 2026-12-11.
- [Microsoft Learn — ipconfig](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/ipconfig) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Test-NetConnection](https://learn.microsoft.com/en-us/powershell/module/nettcpip/test-netconnection) — Documentación oficial. Consultado: 2026-12-11.
- [Wireshark — User's Guide](https://www.wireshark.org/docs/wsug_html_chunked/) — Documentación oficial. Consultado: 2026-12-11.
- [Wi-Fi Alliance — Security](https://www.wi-fi.org/discover-wi-fi/security) — Documentación oficial. Consultado: 2026-12-11.
- [TIA — Standards](https://tiaonline.org/standards/) — Documentación oficial. Consultado: 2026-12-11.

## 18. Enlaces a módulos relacionados

- [Módulo 03 — Windows](../03-windows/): configuración de red del cliente y comandos del sistema operativo.
- [Módulo 05 — Troubleshooting](../05-troubleshooting/): método general de resolución de incidencias.
- [Módulo 06 — Windows Server](../06-windows-server/): servicios de red y administración del servidor.
- [Módulo 07 — Active Directory](../07-active-directory/): DNS integrado con dominio y autenticación.
- [Módulo 11 — Ciberseguridad](../11-ciberseguridad/): firewall, segmentación y respuesta a incidentes.
- [Módulo 12 — Virtualización](../12-virtualizacion/README.md): laboratorios de red con máquinas virtuales.
- [Módulo 18 — Monitoreo de infraestructura](../18-monitoreo-infraestructura/): disponibilidad, latencia y alertas.

## 19. Criterio de finalización del módulo

El estudiante completa el módulo cuando puede implementar la red de laboratorio, obtener direcciones por DHCP, resolver nombres con DNS, enrutar entre dos subredes, capturar y explicar el tráfico de un `ping` y documentar el resultado con capturas y tabla de direcciones. El laboratorio integrador es la evidencia principal; las lecciones aportan el fundamento que permite explicar cada decisión.
