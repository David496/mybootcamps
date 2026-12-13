# Lección 05 — Diagnóstico de conectividad

## Introducción

Diagnosticar no es probar comandos al azar. Es formular hipótesis, recolectar evidencia y descartar causas por capas. Un usuario dice "no tengo Internet"; el técnico debe convertir esa frase en una secuencia verificable: ¿tiene IP?, ¿alcanza el gateway?, ¿resuelve DNS?, ¿el puerto de la aplicación responde?

Esta lección ordena ese proceso y explica cómo interpretar las salidas de las herramientas de Windows y Linux. El objetivo es reducir el tiempo de resolución y evitar cambios que oculten la causa raíz.

## Objetivos

Al terminar la lección, el estudiante podrá:

- Aplicar un método de diagnóstico bottom-up, top-down y divide-and-conquer.
- Verificar interfaz, IP, gateway, DNS, rutas y puertos con comandos.
- Medir pérdida de paquetes, latencia y jitter con `ping`, `pathping` y `mtr`.
- Aislar fallos de DNS, DHCP, ARP, NAT y firewall.
- Interpretar `tracert`/`traceroute`, `netstat`/`ss` y capturas de tráfico.
- Documentar una incidencia con evidencia y criterios de escalamiento.
- Resolver casos de conectividad de la red de Andes Soluciones S.A.C.

## 1. Método de diagnóstico

### Bottom-up

Se empieza por la capa física y se sube: cable, link, IP, gateway, DNS, aplicación. Es útil cuando no hay contexto o el equipo nunca funcionó.

### Top-down

Se empieza por la aplicación y se baja: ¿la aplicación abre?, ¿el puerto responde?, ¿el nombre resuelve?, ¿hay ruta? Es útil cuando la red funcionaba y solo falla un servicio.

### Divide and conquer

Se prueba el punto medio: si el gateway responde, la capa 1 y 2 local funcionan; el problema está más arriba. Si el gateway no responde, se investiga la LAN.

### Registro mínimo de la incidencia

| Dato | Ejemplo |
|---|---|
| Usuario y equipo | `jperez`, `CL01` |
| Hora y ubicación | 2026-12-11 09:15, piso 3 |
| Síntoma | No abre `\\SRV-FS01\Contabilidad` |
| Alcance | Solo un usuario, un equipo o toda el área |
| Cambios recientes | Actualización, mudanza, cambio de switch |
| Evidencia | Salidas de `ipconfig`, `ping`, `nslookup` |
| Hipótesis | DNS, VLAN, firewall, credenciales |
| Acción y resultado | Cambio aplicado y verificación |

Sin registro, la incidencia se repite y nadie aprende de ella.

## 2. Verificación de interfaz y direccionamiento

### Windows

```powershell
ipconfig /all
getmac /v /fo list
netsh interface ipv4 show config
netsh interface ipv4 show neighbors
```

Qué revisar:

- Adaptador correcto y estado "Conectado".
- Dirección IPv4, máscara y gateway.
- DHCP habilitado y servidor DHCP.
- DNS configurado.
- Velocidad y duplex del enlace, si el adaptador lo muestra.
- Dirección APIPA `169.254.x.x`: DHCP falló.
- Dirección `0.0.0.0`: interfaz sin concesión o configuración incompleta.

### Linux

```bash
ip -br addr
ip -br link
ip route
ip neigh
ethtool eth0
ip -s link show eth0
```

`ip -s link` muestra paquetes, errores, dropped, overrun y multicast. Un contador de errores que crece indica problema físico o de duplex.

### Prueba de capas

```mermaid
flowchart TD
  A["¿Link activo?"] -->|No| B["Cable, puerto, NIC, PoE"]
  A -->|Sí| C["¿IP válida?"]
  C -->|No| D["DHCP, VLAN, relay, scope"]
  C -->|Sí| E["¿Ping al gateway?"]
  E -->|No| F["VLAN, ARP, gateway, switch"]
  E -->|Sí| G["¿Ping a IP externa?"]
  G -->|No| H["Ruta, NAT, firewall, WAN"]
  G -->|Sí| I["¿DNS resuelve?"]
  I -->|No| J["DNS, sufijo, forwarder"]
  I -->|Sí| K["¿Puerto de aplicación?"]
  K -->|No| L["Servicio, firewall, ACL"]
  K -->|Sí| M["Aplicación, autenticación, permisos"]
```

## 3. Ping

`ping` envía ICMP Echo Request y mide el tiempo hasta el Echo Reply. No prueba que un servicio TCP esté disponible.

### Windows

```powershell
ping -n 4 192.168.10.1
ping -n 4 192.168.10.10
ping -n 4 8.8.8.8
ping -n 4 www.google.com
ping -t 192.168.10.1
```

`-t` repite hasta Ctrl+C. `-n` define cantidad. `-l` define tamaño de carga. `-f` activa Don't Fragment, útil para MTU.

### Linux

```bash
ping -c 4 192.168.10.1
ping -c 4 192.168.10.10
ping -c 4 8.8.8.8
ping -c 4 www.google.com
```

### Interpretación

| Resultado | Significado | Siguiente paso |
|---|---|---|
| `Reply from ... time<1ms TTL=128` | Host local responde | Probar siguiente salto |
| `Request timed out` | Sin respuesta en el tiempo | Revisar ruta, firewall, host |
| `Destination host unreachable` | No hay ruta o ARP falló | Revisar gateway y subred |
| `General failure` | Problema local de interfaz o ruta | Revisar adaptador y configuración |
| `TTL expired in transit` | Bucle de routing | Revisar tablas y rutas |
| Pérdida intermitente | Enlace, Wi-Fi o saturación | Medir con más paquetes y `pathping` |

El TTL inicial orienta sobre el sistema remoto (128 en Windows, 64 en Linux), pero puede variar y no es una prueba forense.

### Medir pérdida y latencia

```powershell
ping -n 100 192.168.10.10
```

Al final, Windows muestra estadísticas: enviados, recibidos, perdidos, mínimo, máximo y promedio. Una pérdida del 1 % en LAN no es normal; en Wi-Fi puede indicar cobertura o interferencia.

En Linux:

```bash
ping -c 100 -i 0.2 192.168.10.10
```

`-i 0.2` envía cada 200 ms; requiere permisos según el sistema. Para calcular jitter, comparar la variación entre tiempos de respuesta; `mtr` lo resume.

## 4. Tracert, traceroute y pathping

### Windows

```powershell
tracert -d 8.8.8.8
tracert -d -h 15 192.168.20.50
pathping -n 8.8.8.8
```

`-d` evita resolución DNS y acelera la salida. `-h` limita saltos. `pathping` combina `tracert` con estadísticas por salto; tarda varios minutos porque envía múltiples pruebas.

Salida típica de `pathping`:

```text
Hop  RTT    Lost/Sent = Pct  Address
  0                                          192.168.10.150
  1    1ms     0/ 100 =  0%  192.168.10.1
  2    3ms     0/ 100 =  0%  200.1.2.1
  3   12ms     2/ 100 =  2%  203.0.113.9
```

Una pérdida que aparece en un salto y se mantiene en los siguientes puede ser real; una pérdida solo en un salto intermedio y cero en el destino suele ser limitación de ICMP de ese router.

### Linux

```bash
traceroute -n 8.8.8.8
tracepath 8.8.8.8
mtr -rw 8.8.8.8
```

`mtr` combina ping y traceroute y actualiza estadísticas por salto. `-r` genera reporte y `-w` modo amplio. Es útil para detectar el salto donde empieza la pérdida.

### Interpretación de `* * *`

- Un router puede no responder ICMP por política; no significa que no reenvíe tráfico.
- Si los saltos posteriores responden, la ruta funciona.
- Si todos los saltos después del gateway fallan, revisar firewall, NAT o enlace WAN.
- Una ruta asimétrica puede mostrar saltos distintos en ida y vuelta.

## 5. DNS

### Windows

```powershell
nslookup srv-dc01.andes.local
nslookup srv-dc01.andes.local 192.168.10.10
nslookup -type=MX andes.local 192.168.10.10
nslookup 192.168.10.10
Resolve-DnsName srv-dc01.andes.local -Server 192.168.10.10
ipconfig /displaydns
ipconfig /flushdns
```

`nslookup` sin servidor usa el DNS configurado. Con servidor permite comparar respuestas. `Resolve-DnsName` muestra el registro y el servidor que respondió.

### Linux

```bash
dig srv-dc01.andes.local
dig @192.168.10.10 srv-dc01.andes.local
dig +short srv-dc01.andes.local
dig -x 192.168.10.10
resolvectl query srv-dc01.andes.local
resolvectl status
```

### Diagnóstico DNS

| Prueba | Resultado | Interpretación |
|---|---|---|
| `ping 8.8.8.8` funciona, `ping www.google.com` falla | Conectividad IP OK, nombres fallan | DNS o sufijo |
| `nslookup` responde con IP correcta | DNS funciona | Revisar aplicación o caché |
| `nslookup` devuelve `NXDOMAIN` | El nombre no existe en la zona | Crear registro o corregir nombre |
| `nslookup` devuelve `SERVFAIL` | Fallo del servidor o reenvío | Revisar servicio y forwarders |
| `nslookup` agota tiempo | DNS inalcanzable o firewall 53 | Probar otro servidor y ruta |
| Respuesta antigua | Caché de cliente o TTL | `flushdns` y revisar TTL |

En Active Directory, un cliente con DNS público puede resolver Internet pero no encontrar controladores de dominio. La solución es usar solo DNS interno en los clientes del dominio y configurar forwarders en el servidor.

## 6. Puertos y servicios

### Windows

```powershell
netstat -ano
netstat -ano | findstr :443
netstat -ano | findstr :3389
netstat -e -s
Get-NetTCPConnection -State Listen
Test-NetConnection -ComputerName 192.168.10.10 -Port 445 -InformationLevel Detailed
Test-NetConnection -ComputerName 192.168.20.50 -Port 3389 -TraceRoute
```

`netstat -ano` muestra protocolo, dirección local, dirección remota, estado y PID. Para identificar el proceso:

```powershell
Get-Process -Id 1234
```

`Test-NetConnection` prueba TCP; un `TcpTestSucceeded: False` puede deberse a firewall, servicio detenido, ruta o ACL.

### Linux

```bash
ss -tulpn
ss -tan state established
ss -s
nc -zv 192.168.10.10 445
curl -I https://intranet.andes.local
openssl s_client -connect intranet.andes.local:443 -servername intranet.andes.local
```

`ss -tulpn` muestra sockets TCP/UDP, listening y procesos. `ss -s` resume. `nc` prueba un puerto TCP; `curl -I` prueba HTTP/HTTPS y muestra código de estado.

### Lectura de estados TCP

| Estado | Significado |
|---|---|
| LISTEN | Servicio esperando conexiones |
| ESTABLISHED | Conexión activa |
| TIME_WAIT | Cierre normal, espera de temporizadores |
| CLOSE_WAIT | El par remoto cerró y la aplicación local no cerró |
| SYN_SENT | Intento de conexión sin respuesta |
| FIN_WAIT | Cierre en curso |

Muchos `TIME_WAIT` son normales en servidores web. Muchos `CLOSE_WAIT` pueden indicar una aplicación que no libera conexiones.

## 7. ARP, rutas y MTU

### ARP

```powershell
arp -a
arp -a 192.168.10.1
```

```bash
ip neigh
ip neigh show 192.168.10.1
```

Una entrada `incomplete` indica que no hubo respuesta ARP. Dos IP con la misma MAC o una MAC que cambia puede indicar conflicto o suplantación. No borrar la caché antes de capturar evidencia.

### Rutas

```powershell
route print
Get-NetRoute -AddressFamily IPv4
```

```bash
ip route
ip route get 192.168.20.50
```

Revisar que exista una ruta por defecto, que el gateway sea alcanzable y que no haya rutas más específicas incorrectas. Una ruta `0.0.0.0/0` con next hop en otra subred no funcionará.

### MTU

El MTU estándar de Ethernet es 1500 bytes. Una cabecera IP (20) y ICMP (8) dejan 1472 bytes de carga para una prueba sin fragmentación.

```powershell
ping -f -l 1472 8.8.8.8
ping -f -l 1400 8.8.8.8
```

```bash
ping -M do -s 1472 8.8.8.8
ping -M do -s 1400 8.8.8.8
```

Si 1472 falla y 1400 funciona, hay un problema de MTU o PMTUD en la ruta, frecuente en VPN, túneles y PPPoE. Ajustar el MTU de la interfaz o la MSS del router, no reducir el MTU de toda la red sin análisis.

## 8. Captura de tráfico

Wireshark o `tcpdump` permiten ver ARP, DNS, TCP handshake, retransmisiones y RST.

```bash
sudo tcpdump -i any -nn -c 20 'host 192.168.10.10 and (port 53 or port 445)'
```

Filtros útiles:

```text
icmp
arp
tcp port 443
udp port 53
host 192.168.10.10
tcp[tcpflags] & (tcp-syn|tcp-rst) != 0
```

Interpretación:

- SYN sin SYN-ACK: destino inalcanzable, firewall o servicio caído.
- SYN, SYN-ACK y RST: el puerto está cerrado o el servicio rechaza.
- Retransmisiones TCP: pérdida, latencia o saturación.
- ARP request sin reply: host apagado, VLAN incorrecta o aislamiento.
- DNS query sin response: servidor DNS o firewall.

Capturar solo el tráfico necesario, con autorización y por tiempo limitado. Las capturas pueden contener datos personales y credenciales.

## 9. Casos empresariales

### Caso 1: equipo sin dirección IP

**Síntomas:** `ipconfig` muestra `169.254.12.45`; el usuario no accede a la red.

**Diagnóstico:**

1. Confirmar link y VLAN del puerto.
2. `ipconfig /release` y `ipconfig /renew`.
3. Revisar el scope DHCP y las concesiones.
4. Si la VLAN es nueva, verificar `ip helper-address` o relay.
5. Probar otro puerto y otro cable.
6. Revisar si el servidor DHCP está autorizado en AD.

**Solución típica:** corregir VLAN, habilitar relay o ampliar el scope. **Verificación:** el cliente obtiene IP del rango correcto, gateway y DNS.

### Caso 2: hay LAN pero no Internet

**Diagnóstico:**

1. `ping 192.168.10.1` responde.
2. `ping 8.8.8.8` falla.
3. `tracert -d 8.8.8.8` se detiene en el gateway.
4. Revisar NAT, ruta por defecto y firewall.
5. Revisar el estado del enlace WAN y los logs.

**Causa probable:** NAT sin traducción para la subred, ruta por defecto ausente o regla de firewall. **Verificación:** `tracert` llega a Internet y `show ip nat translations` muestra la traducción.

### Caso 3: DNS falla solo para un usuario

**Diagnóstico:** `ping 8.8.8.8` funciona; `nslookup` usa un DNS incorrecto. Revisar configuración DHCP, VPN y adaptador. Si el usuario cambió el DNS manualmente, corregirlo y bloquear cambios no autorizados.

### Caso 4: aplicación específica no conecta

**Diagnóstico:** `Test-NetConnection -Port 443` falla, pero `ping` responde. Revisar servicio, firewall, certificado y proxy. Si el puerto responde, revisar autenticación y logs de la aplicación.

### Caso 5: sede secundaria inaccesible

**Diagnóstico:** `tracert -d 192.168.20.50` muestra el gateway local y luego timeout. Revisar la ruta `192.168.20.0/24` en el router principal, la ruta de retorno en la sede secundaria y las reglas del firewall. Un ping desde el router al destino confirma si el problema es routing o host.

## 10. Escalamiento y documentación

Escalar cuando:

- El cambio requiere configuración de firewall, router o switch fuera del alcance del soporte.
- Hay sospecha de incidente de seguridad o conflicto de direcciones generalizado.
- El proveedor WAN no responde o hay pérdida en el enlace contratado.
- Se necesita ventana de mantenimiento o autorización de jefatura.

El ticket debe incluir: usuario, equipo, hora, síntoma, alcance, comandos ejecutados, salidas relevantes, hipótesis descartadas, cambios realizados y estado actual. "Ya funciona" no es documentación suficiente.

## 11. Buenas prácticas

- Recolectar evidencia antes de cambiar configuraciones.
- Probar de lo local a lo remoto y de lo simple a lo complejo.
- Usar direcciones IP en las primeras pruebas y nombres después.
- Medir pérdida con suficientes paquetes; un ping de 4 no representa una hora punta.
- Revisar hora y zona horaria; afectan certificados, Kerberos y logs.
- No desactivar firewall ni antivirus para "probar".
- No reiniciar servidores de producción sin autorización.
- Documentar la causa raíz y la acción preventiva.
- Cerrar el ticket solo con verificación del usuario y evidencia técnica.

## 12. Errores que debe evitar un profesional

- Concluir "es la red" sin probar gateway, DNS y puerto.
- Confundir `ping` con prueba de aplicación.
- Ignorar pérdida del 1–2 % en una LAN.
- Interpretar `* * *` de `tracert` como caída total.
- Borrar caché ARP o DNS antes de capturarla.
- Cambiar DNS a un servidor público en un equipo de dominio.
- Ajustar MTU sin confirmar el tamaño real del problema.
- Usar `netstat` sin privilegios y confundir procesos.
- Escalar sin salidas de comandos ni hora del incidente.
- Aplicar un cambio y no verificar ni documentar.

## 13. Ejemplo práctico guiado

**Escenario:** `CL01` (`192.168.10.150`) no accede a `SRV-FS01` (`192.168.20.50`), pero sí navega por Internet.

1. `ipconfig /all`: IP, máscara, gateway y DNS correctos.
2. `ping 192.168.10.1`: responde.
3. `ping 192.168.20.50`: timeout.
4. `tracert -d 192.168.20.50`: primer salto `192.168.10.1`, luego timeouts.
5. `ping 8.8.8.8`: responde; el problema no es Internet.
6. En el router, `show ip route 192.168.20.50`: no hay ruta o apunta a una interfaz caída.
7. Se corrige la ruta estática o se restaura el enlace WAN.
8. `tracert` muestra el segundo salto y el destino.
9. `Test-NetConnection 192.168.20.50 -Port 445`: responde.
10. Se documenta la ruta corregida y se verifica el acceso a la carpeta.

**Conclusión:** el fallo estaba en el enrutamiento hacia la sede secundaria. El ping a Internet descartó DNS y NAT; `tracert` localizó el salto.

## 14. Preguntas de repaso

1. ¿Qué diferencia hay entre bottom-up y top-down?
2. ¿Qué indica una IP `169.254.x.x`?
3. ¿Qué prueba `ping` y qué no prueba?
4. ¿Cómo se interpreta una pérdida que aparece en un solo salto?
5. ¿Qué comando compara la respuesta de dos servidores DNS?
6. ¿Qué significa `SYN_SENT` en `netstat`?
7. ¿Para qué sirve `ping -f -l 1472`?
8. ¿Qué evidencia aporta `tcpdump` frente a `ping`?
9. ¿Cuándo se debe escalar una incidencia de red?
10. ¿Qué datos mínimos debe contener el ticket?

## 15. Referencias

- [Microsoft Learn — ipconfig](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/ipconfig) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — ping](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/ping) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — tracert](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/tracert) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — pathping](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/pathping) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — nslookup](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/nslookup) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — netstat](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/netstat) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Test-NetConnection](https://learn.microsoft.com/en-us/powershell/module/nettcpip/test-netconnection) — Documentación oficial. Consultado: 2026-12-11.
- [Linux man-pages — ip(8)](https://man7.org/linux/man-pages/man8/ip.8.html) — Documentación oficial. Consultado: 2026-12-11.
- [Linux man-pages — ss(8)](https://man7.org/linux/man-pages/man8/ss.8.html) — Documentación oficial. Consultado: 2026-12-11.
- [Wireshark — User's Guide](https://www.wireshark.org/docs/wsug_html_chunked/) — Documentación oficial. Consultado: 2026-12-11.

## 16. Navegación

- [Lección anterior: Wi-Fi y cableado](04-wifi-cableado-seguridad.md)
- [README del módulo](README.md)
- [Laboratorio del módulo](LABORATORIO.md)
- [Módulo 05 — Troubleshooting](../05-troubleshooting/)
