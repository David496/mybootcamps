# Lección 03 — Switches, VLAN, enrutamiento y NAT

## Introducción

Un switch de acceso conecta los equipos de un piso; un router decide cómo salir de esa red. En una empresa pequeña, ambos pueden convivir en un switch capa 3 o en un firewall, pero los conceptos son los mismos: dominios de broadcast, tablas MAC, VLAN, enlaces troncales, rutas y traducción de direcciones.

Cuando Andes Soluciones S.A.C. crece, la red plana deja de ser suficiente: invitados, teléfonos IP, servidores y administración necesitan separación. VLAN y enrutamiento permiten segmentar sin comprar un switch físico por cada grupo. NAT/PAT permite que 80 usuarios compartan el enlace a Internet.

## Objetivos

Al terminar la lección, el estudiante podrá:

- Explicar cómo un switch aprende, inunda y reenvía tramas.
- Configurar VLAN de acceso y un enlace troncal 802.1Q.
- Explicar el etiquetado 802.1Q y el riesgo de la VLAN nativa.
- Implementar enrutamiento entre VLAN con router-on-a-stick o switch capa 3.
- Interpretar una tabla de enrutamiento y aplicar rutas estáticas.
- Diferenciar rutas conectadas, estáticas y dinámicas, y comprender métricas y distancia administrativa.
- Configurar NAT/PAT y explicar su diferencia con un firewall.
- Verificar VLAN, trunk, MAC table, STP, rutas y traducciones con comandos.

## 1. Cómo funciona un switch

Un switch de capa 2 mantiene una **tabla de direcciones MAC** que asocia MAC con puerto y VLAN. El proceso es:

1. **Aprendizaje:** registra la MAC de origen y el puerto por donde llegó la trama.
2. **Inundación:** si la MAC de destino es desconocida o broadcast, envía la trama por todos los puertos de la VLAN excepto el de entrada.
3. **Reenvío:** si conoce la MAC de destino, envía solo por ese puerto.
4. **Filtrado:** si origen y destino están en el mismo puerto, descarta la trama.
5. **Envejecimiento:** elimina entradas antiguas para adaptarse a cambios.

Modos de conmutación:

- **Store-and-forward:** recibe la trama completa, verifica FCS y luego reenvía. Es el modo habitual y detecta errores.
- **Cut-through:** reenvía al leer la MAC de destino; menor latencia, no detecta errores posteriores.
- **Fragment-free:** espera los primeros 64 bytes; compromiso entre latencia y detección de colisiones.

Un switch full-duplex no usa CSMA/CD. Cada puerto es un dominio de colisión independiente. La VLAN define el dominio de broadcast.

### PoE

PoE (Power over Ethernet) alimenta teléfonos IP, AP y cámaras por el mismo cable de datos. Estándares habituales:

| Estándar | Potencia por puerto | Uso típico |
|---|---|---|
| 802.3af (PoE) | Hasta 15.4 W | Teléfonos, AP básicos |
| 802.3at (PoE+) | Hasta 30 W | AP Wi-Fi 6, cámaras PTZ |
| 802.3bt (PoE++) | Hasta 60 W u 90 W | AP de alto consumo, paneles |

Antes de conectar un dispositivo, verificar el presupuesto PoE del switch y el consumo del equipo. Un AP que reinicia al encender otra cámara es un síntoma de presupuesto agotado.

## 2. VLAN

Una **VLAN** (Virtual Local Area Network) es un dominio de broadcast lógico dentro de una infraestructura física. Los puertos se asignan a VLAN y el switch mantiene tablas MAC separadas por VLAN.

Ventajas:

- Reduce el tamaño del dominio de broadcast.
- Separa usuarios, invitados, voz, servidores y gestión.
- Permite aplicar políticas por segmento.
- Facilita mover usuarios sin cambiar cableado.
- Mejora la seguridad al limitar el alcance de un incidente.

### Puertos de acceso y troncales

| Tipo | Comportamiento | Uso |
|---|---|---|
| Access | Pertenece a una VLAN; tramas sin etiqueta hacia el dispositivo | PC, impresora, AP con SSID único |
| Trunk | Transporta varias VLAN con etiquetas 802.1Q | Enlace switch-switch, switch-router, switch-AP |
| Voice | VLAN de datos y VLAN de voz en el mismo puerto | Teléfono IP con PC conectada detrás |

En un puerto access, el switch agrega la etiqueta internamente y la quita al entregar la trama al dispositivo final. El dispositivo no necesita soportar VLAN.

### Etiqueta 802.1Q

El estándar IEEE 802.1Q inserta 4 bytes en la trama Ethernet:

| Campo | Bits | Función |
|---|---|---|
| TPID | 16 | `0x8100`, identifica la etiqueta |
| PCP | 3 | Prioridad de clase de servicio (0–7) |
| DEI | 1 | Indicador de elegibilidad para descarte |
| VID | 12 | Identificador de VLAN (0–4095) |

Los VID utilizables van de 1 a 4094. El VID 0 indica prioridad sin VLAN y el 4095 está reservado. La trama etiquetada puede llegar a 1522 bytes.

### VLAN nativa

En un trunk, la **VLAN nativa** transporta tramas sin etiqueta. Por defecto suele ser la VLAN 1, pero dejarla así es una mala práctica: tráfico no etiquetado puede mezclarse con una VLAN de usuario y facilitar saltos de segmento.

Recomendaciones:

- Cambiar la VLAN nativa a una VLAN de infraestructura no usada, por ejemplo VLAN 99.
- Configurar la misma VLAN nativa en ambos extremos del trunk.
- No usar la VLAN nativa para usuarios.
- Deshabilitar puertos no utilizados y asignarlos a una VLAN de cuarentena.

Un desajuste de VLAN nativa genera bucles, tráfico en la VLAN equivocada y fallos difíciles de diagnosticar.

## 3. Enrutamiento entre VLAN

Dos hosts en VLAN distintas no se comunican por el switch de acceso, aunque estén en el mismo equipo físico. Necesitan una función de capa 3.

### Router-on-a-stick

El router tiene una interfaz física conectada al trunk y subinterfaces para cada VLAN:

```cisco
interface GigabitEthernet0/0
 description TRONCAL-HACIA-SWITCH
 no shutdown
!
interface GigabitEthernet0/0.10
 encapsulation dot1Q 10
 ip address 192.168.10.1 255.255.255.0
!
interface GigabitEthernet0/0.30
 encapsulation dot1Q 30
 ip address 192.168.30.1 255.255.255.0
!
interface GigabitEthernet0/0.99
 encapsulation dot1Q 99 native
 ip address 192.168.99.1 255.255.255.0
```

El router aprende las rutas conectadas de cada subinterfaz. Los hosts usan como gateway la dirección de su subinterfaz.

### Switch capa 3

Un switch capa 3 enruta con interfaces virtuales (SVI):

```cisco
ip routing
!
interface Vlan10
 description USUARIOS
 ip address 192.168.10.1 255.255.255.0
 no shutdown
!
interface Vlan30
 description INVITADOS
 ip address 192.168.30.1 255.255.255.0
 no shutdown
```

La SVI toma el estado up cuando al menos un puerto de esa VLAN está activo y el VLAN interface no está administrativamente apagado. Es la opción recomendada para una red de campus pequeña porque evita el cuello de botella del router-on-a-stick.

## 4. STP, agregación y protección de puertos

### Spanning Tree Protocol

STP (Spanning Tree Protocol, IEEE 802.1D) evita bucles en topologías redundantes. Los switches eligen un **root bridge** con el menor bridge ID (prioridad + MAC) y bloquean puertos redundantes.

| Versión | Estándar | Característica |
|---|---|---|
| STP | 802.1D | Convergencia lenta, estados blocking/listening/learning/forwarding |
| RSTP | 802.1w | Convergencia rápida, estados discarding/learning/forwarding |
| MSTP | 802.1s | Múltiples instancias y VLAN |

Buenas prácticas: definir el root bridge manualmente, habilitar PortFast y BPDU Guard en puertos de usuario, y Root Guard en puertos hacia switches no confiables. Un bucle de capa 2 puede saturar la red en segundos; STP es protección, no una licencia para diseñar sin cuidado.

### Agregación de enlaces

LACP (Link Aggregation Control Protocol, IEEE 802.3ad) combina varios enlaces físicos en un canal lógico. Aumenta ancho de banda y redundancia.

```cisco
interface range GigabitEthernet1/0/23-24
 channel-group 1 mode active
!
interface Port-Channel1
 switchport mode trunk
 switchport trunk allowed vlan 10,20,30,99
```

Ambos extremos deben configurarse con la misma velocidad, duplex, VLAN y modo LACP. Un desajuste deja el canal en estado suspendido.

### Seguridad de puertos

| Control | Función |
|---|---|
| Port security | Limita MAC por puerto y bloquea MAC no autorizadas |
| DHCP snooping | Bloquea servidores DHCP no autorizados y crea tabla de bindings |
| Dynamic ARP Inspection | Valida ARP contra la tabla DHCP snooping |
| BPDU Guard | Deshabilita puerto de usuario que recibe BPDU |
| Storm control | Limita broadcast, multicast o unicast desconocido |
| 802.1X | Autentica el dispositivo o usuario antes de dar acceso |

```cisco
interface GigabitEthernet1/0/5
 switchport mode access
 switchport access vlan 10
 switchport port-security
 switchport port-security maximum 1
 switchport port-security violation restrict
 switchport port-security mac-address sticky
```

Port security con `violation restrict` genera logs y descarta tráfico; `shutdown` apaga el puerto y requiere intervención. Elegir según la operación y documentar la recuperación.

## 5. Router y tabla de enrutamiento

Un router recibe un paquete, examina la IP de destino y busca la ruta más específica en su tabla. El principio es **longest prefix match**: gana la ruta con el prefijo más largo, no necesariamente la primera que aparece.

| Tipo de ruta | Origen | Ejemplo |
|---|---|---|
| Conectada | Interfaz con IP y up | `192.168.10.0/24` por `Gi0/0.10` |
| Estática | Configuración manual | `192.168.20.0/24` vía `192.168.10.254` |
| Predeterminada | Ruta `0.0.0.0/0` | Salida a Internet |
| Dinámica | Protocolo de routing | OSPF, EIGRP, BGP, RIP |

### Distancia administrativa

Cuando varias fuentes ofrecen la misma ruta, el router prefiere la de menor distancia administrativa (AD):

| Fuente | AD habitual en Cisco |
|---|---|
| Conectada | 0 |
| Estática | 1 |
| eBGP | 20 |
| EIGRP interno | 90 |
| OSPF | 110 |
| RIP | 120 |
| iBGP | 200 |

La AD es local al fabricante y al equipo; no se anuncia en los protocolos. Una ruta estática flotante usa una AD mayor para actuar como respaldo.

### Rutas estáticas

```cisco
ip route 192.168.20.0 255.255.255.0 192.168.10.254
ip route 0.0.0.0 0.0.0.0 200.1.2.1
```

En Windows:

```powershell
route add 192.168.20.0 mask 255.255.255.0 192.168.10.1 -p
route print
```

`-p` hace persistente la ruta. También se puede usar PowerShell:

```powershell
New-NetRoute -DestinationPrefix "192.168.20.0/24" -NextHop "192.168.10.1" -InterfaceIndex 12 -PolicyStore PersistentStore
Get-NetRoute -DestinationPrefix "192.168.20.0/24"
```

El `InterfaceIndex` se obtiene con `Get-NetAdapter` o `Get-NetIPInterface`. Una ruta con next hop inalcanzable no se instala o queda inválida.

En Linux:

```bash
sudo ip route add 192.168.20.0/24 via 192.168.10.1
ip route show
ip route get 192.168.20.50
```

Para persistir en Ubuntu Server 24.04, declarar la ruta en Netplan:

```yaml
network:
  version: 2
  ethernets:
    ens33:
      dhcp4: false
      addresses: [192.168.10.1/24]
      routes:
        - to: 192.168.20.0/24
          via: 192.168.10.254
```

### Routing dinámico

En redes pequeñas suele bastar una ruta predeterminada. En redes con varias sedes o routers, un protocolo dinámico descubre rutas y converge ante fallos:

| Protocolo | Tipo | Métrica | Uso |
|---|---|---|---|
| RIP | Vector distancia | Saltos, máximo 15 | Redes legacy o laboratorio |
| OSPF | Estado de enlace | Costo basado en ancho de banda | Empresas medianas, áreas |
| EIGRP | Vector distancia avanzado | Métrica compuesta | Entornos Cisco |
| BGP | Vector de rutas | Atributos y AS path | Internet y proveedores |

Para conectar dos sedes con un solo enlace, una ruta estática o una default es más simple y fácil de auditar. OSPF se justifica cuando hay varios routers, rutas redundantes o crecimiento.

## 6. NAT y PAT

NAT (Network Address Translation) traduce direcciones IP. PAT (Port Address Translation) traduce además puertos para que muchos hosts compartan una IP pública.

| Escenario | Traducción | Ejemplo |
|---|---|---|
| Cliente navega | PAT de origen | `192.168.10.150:51515` → `200.1.2.3:40001` |
| Servidor publicado | NAT estático o port forwarding | `200.1.2.3:443` → `192.168.10.20:443` |
| Sede remota | NAT de origen o routing | `192.168.20.0/24` sale por el mismo borde |

Configuración Cisco de PAT de salida:

```cisco
interface GigabitEthernet0/0.10
 ip address 192.168.10.1 255.255.255.0
 ip nat inside
!
interface GigabitEthernet0/1
 ip address 200.1.2.3 255.255.255.248
 ip nat outside
!
access-list 10 permit 192.168.10.0 0.0.0.255
ip nat inside source list 10 interface GigabitEthernet0/1 overload
```

Verificación:

```cisco
show ip nat translations
show ip nat statistics
```

NAT rompe la conectividad extremo a extremo salvo que se publique el servicio. Protocolos que incluyen direcciones en su carga, como SIP o FTP activo, pueden requerir inspección de aplicación (ALG) o configuración adicional. Un ALG mal configurado es causa frecuente de fallos de VoIP.

## 7. Firewall y ACL

Un firewall filtra tráfico entre zonas. Una ACL (Access Control List) es una lista ordenada de reglas; se evalúa de arriba hacia abajo y la primera coincidencia gana. Al final hay un deny implícito en muchas plataformas.

Diseño básico para Andes:

```text
Zona LAN usuarios  -> Internet: permitir HTTP/HTTPS/DNS/NTP
Zona LAN usuarios  -> Servidores: permitir servicios necesarios (SMB, LDAP, DNS)
Zona invitados     -> Internet: permitir; hacia LAN: denegar
Zona gestión       -> LAN: permitir solo desde estaciones de administración
Internet           -> Servicios publicados: permitir solo puertos y origen necesarios
```

Una ACL no reemplaza la autenticación ni el mínimo privilegio. Publicar RDP a Internet es una mala práctica; si es imprescindible, usar VPN, MFA, restricción de origen y monitoreo.

## 8. Topología de referencia

```mermaid
flowchart TB
  INET["Internet"] --> FW["Firewall / NAT"]
  FW --> RTR["Router o switch L3"]
  RTR --> SW10["SW acceso VLAN 10"]
  RTR --> SW20["SW acceso VLAN 20"]
  RTR --> SW30["SW acceso VLAN 30"]
  RTR --> SW99["SW gestión VLAN 99"]
  SW10 --> DC["SRV-DC01 .10"]
  SW10 --> FS["SRV-FS01 .20"]
  SW10 --> PC["Usuarios DHCP"]
  SW20 --> PHONE["Teléfonos IP"]
  SW30 --> GUEST["Wi-Fi invitados"]
  SW99 --> MGMT["AP y switches"]
```

El trunk entre el switch de acceso y el router transporta las VLAN 10, 20, 30 y 99. La VLAN 99 es la nativa y no tiene hosts de usuario. El firewall aplica NAT y reglas entre zonas.

## 9. Procedimiento: configurar VLAN y trunk

**Objetivo:** crear VLAN 10, 20, 30 y 99, asignar puertos de acceso y configurar un trunk 802.1Q.

**Requisitos:** switch administrable, acceso por consola o SSH, respaldo de la configuración actual, ventana de mantenimiento.

**Preparación:** guardar configuración con `copy running-config startup-config`, verificar enlaces redundantes y confirmar que el puerto hacia el router será trunk.

```cisco
enable
configure terminal
hostname SW-ACCESO-01
!
vlan 10
 name USUARIOS
vlan 20
 name VOZ
vlan 30
 name INVITADOS
vlan 99
 name GESTION
exit
!
interface range GigabitEthernet1/0/1-20
 description PUERTOS-USUARIOS
 switchport mode access
 switchport access vlan 10
 spanning-tree portfast
 spanning-tree bpduguard enable
!
interface range GigabitEthernet1/0/21-22
 description TELEFONOS-IP
 switchport mode access
 switchport access vlan 20
 spanning-tree portfast
!
interface GigabitEthernet1/0/24
 description TRONCAL-ROUTER
 switchport mode trunk
 switchport trunk allowed vlan 10,20,30,99
 switchport trunk native vlan 99
!
end
write memory
```

**Verificación:**

```cisco
show vlan brief
show interfaces trunk
show interfaces GigabitEthernet1/0/24 switchport
show spanning-tree vlan 10
```

Resultados esperados: las VLAN aparecen activas, el puerto 24 está en modo trunk, la VLAN 99 es nativa y las VLAN permitidas son las cuatro. Si el trunk muestra `nonegotiate` o VLAN incompletas, revisar la configuración de ambos extremos.

**Errores frecuentes:** olvidar `switchport mode trunk`, permitir solo VLAN 1, dejar la VLAN nativa por defecto o asignar un puerto a una VLAN que no existe. **Reversión:** restaurar la configuración guardada o aplicar los comandos inversos en la ventana de cambio.

## 10. Procedimiento: verificar enrutamiento y NAT

**Objetivo:** confirmar que un cliente de VLAN 10 alcanza un servidor de VLAN 30 y sale a Internet.

**Pasos:**

1. En el cliente, `ipconfig /all` y confirmar gateway `192.168.10.1`.
2. `ping 192.168.10.1` para validar gateway.
3. `ping 192.168.30.10` para validar enrutamiento entre VLAN.
4. `tracert -d 8.8.8.8` para validar salida y NAT.
5. En el router, `show ip route` y `show ip nat translations`.
6. En el firewall, revisar logs de la regla aplicada.

**Interpretación:** si el ping al gateway falla, el problema es capa 2 o gateway. Si el gateway responde y el destino remoto no, revisar ruta, ACL o firewall. Si `tracert` muestra la IP privada del gateway pero no la pública, revisar NAT.

## 11. Diagnóstico de VLAN y routing

| Síntoma | Comprobación | Causa probable |
|---|---|---|
| Dos PCs en la misma VLAN no se ven | `show mac address-table`, `arp -a` | Puerto en VLAN incorrecta, cable, port security |
| Un cliente no obtiene DHCP | `show vlan brief`, `ip helper-address` | VLAN sin gateway DHCP o relay faltante |
| Invitados alcanzan servidores | `show ip route`, reglas firewall | ACL ausente o ruta mal aplicada |
| Trunk no pasa una VLAN | `show interfaces trunk` | VLAN no permitida o nativa distinta |
| Bucle y saturación | `show spanning-tree`, LEDs | STP mal diseñado o puerto duplicado |
| Internet falla solo para una VLAN | `show ip nat translations` | NAT no incluye esa subred |
| Ruta estática no aparece | `show ip route`, next hop | Interfaz o next hop inalcanzable |

## 12. Buenas prácticas

- Documentar VLAN, subred, gateway y puertos antes de configurar.
- Usar VLAN 99 para gestión y cambiar la VLAN nativa del trunk.
- No transportar VLAN de usuarios por puertos de acceso innecesarios.
- Aplicar PortFast y BPDU Guard solo en puertos de usuario.
- Definir el root bridge de STP de forma explícita.
- Configurar LACP en ambos extremos y verificar el estado del canal.
- Aplicar ACL y reglas de firewall con criterio de mínimo privilegio.
- Monitorear errores CRC, flaps y saturación de uplinks.
- Guardar configuración y respaldo antes de cada cambio.
- Revisar la tabla de rutas después de cualquier cambio de enlace.

## 13. Errores que debe evitar un profesional

- Crear VLAN y no asignar el gateway ni el DHCP relay.
- Conectar un switch de usuario al puerto trunk sin controlar STP.
- Usar la VLAN 1 para todo y confiar en ella como segmentación.
- Configurar una ruta estática con next hop en otra subred sin ruta de retorno.
- Cambiar la VLAN nativa en un solo extremo del trunk.
- Publicar RDP directamente a Internet.
- Aplicar NAT y creer que reemplaza las reglas de firewall.
- Deshabilitar STP para "resolver" un bucle.
- Copiar configuraciones entre fabricantes sin adaptar la sintaxis.

## 14. Caso empresarial: invitados con acceso a servidores

**Síntoma:** la red de invitados `192.168.30.0/24` navega por Internet, pero un visitante puede abrir `\\192.168.10.20`.

**Diagnóstico:**

1. Confirmar la VLAN del SSID de invitados y la IP del cliente.
2. Revisar la tabla de rutas: el router conoce `192.168.30.0/24` y `192.168.10.0/24`.
3. Revisar la regla del firewall entre la zona invitados y la zona servidores.
4. Probar `Test-NetConnection 192.168.10.20 -Port 445` desde el cliente invitado.
5. Revisar si existe una regla "permit any" antes de la regla de denegación.

**Solución:** crear una regla explícita de denegación de invitados hacia LAN y servidores, permitir solo DNS, DHCP y HTTP/HTTPS hacia Internet, y aplicar la regla a la interfaz de la VLAN 30. **Verificación:** el cliente obtiene IP, navega y el puerto 445 queda bloqueado. **Documentación:** captura de la regla, fecha, autor y prueba.

## 15. Ejemplo práctico guiado

**Objetivo:** conectar `CL01` (VLAN 10, `192.168.10.150`) con `SRV-FS01` (VLAN 30, `192.168.30.20`) en un laboratorio con router-on-a-stick.

1. Crear VLAN 10 y 30 en el switch.
2. Asignar el puerto de `CL01` a VLAN 10 y el de `SRV-FS01` a VLAN 30.
3. Configurar el puerto hacia el router como trunk con ambas VLAN.
4. Crear subinterfaces `.10` y `.30` con gateways `.1`.
5. Configurar `CL01` con gateway `192.168.10.1` y `SRV-FS01` con `192.168.30.1`.
6. Verificar `show vlan brief` y `show interfaces trunk`.
7. Desde `CL01`, `ping 192.168.30.20`; desde `SRV-FS01`, `ping 192.168.10.150`.
8. Ejecutar `tracert -d 192.168.30.20` y observar el gateway como primer salto.
9. Documentar direcciones, VLAN, puertos y resultado.

Si el ping funciona en un sentido y no en el otro, revisar la puerta de enlace del servidor y la ruta de retorno. El routing es bidireccional: ambos hosts deben conocer el camino de vuelta.

## 16. Preguntas de repaso

1. ¿Qué diferencia hay entre un puerto access y un trunk?
2. ¿Qué contiene una etiqueta 802.1Q y cuántos bytes agrega?
3. ¿Por qué se recomienda cambiar la VLAN nativa?
4. ¿Cómo aprende un switch la MAC de un host?
5. ¿Qué es longest prefix match?
6. ¿Cuándo se usa una ruta estática y cuándo OSPF?
7. ¿Qué diferencia hay entre NAT y PAT?
8. ¿Qué hace BPDU Guard en un puerto de usuario?
9. ¿Qué evidencia confirma que el trunk transporta la VLAN 30?
10. ¿Por qué una ACL mal ordenada puede no bloquear el tráfico esperado?

## 17. Referencias

- [Cisco — VLANs and Trunking](https://www.cisco.com/c/en/us/tech/lan-switching/vlan/index.html) — Documentación oficial. Consultado: 2026-12-11.
- [Cisco — Spanning Tree Protocol](https://www.cisco.com/c/en/us/tech/lan-switching/spanning-tree-protocol/index.html) — Documentación oficial. Consultado: 2026-12-11.
- [IEEE 802.1Q — Bridges and Bridged Networks](https://standards.ieee.org/ieee/802.1Q/) — Estándar oficial. Consultado: 2026-12-11.
- [IEEE 802.3ad — Link Aggregation](https://standards.ieee.org/ieee/802.3/) — Estándar oficial. Consultado: 2026-12-11.
- [IETF RFC 1918 — Private Address Allocation](https://datatracker.ietf.org/doc/html/rfc1918) — Documento oficial. Consultado: 2026-12-11.
- [Microsoft Learn — route](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/route_ws2008) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — New-NetRoute](https://learn.microsoft.com/en-us/powershell/module/nettcpip/new-netroute) — Documentación oficial. Consultado: 2026-12-11.
- [Linux man-pages — ip(8)](https://man7.org/linux/man-pages/man8/ip.8.html) — Documentación oficial. Consultado: 2026-12-11.
- [Cisco — NAT Configuration Guide](https://www.cisco.com/c/en/us/td/docs/ios-xml/ios/ipaddr_nat/configuration/15-mt/nat-15-mt-book.html) — Documentación oficial. Consultado: 2026-12-11.

## 18. Navegación

- [Lección anterior: IPv4, IPv6 y subnetting](02-ipv4-ipv6-subnetting.md)
- [README del módulo](README.md)
- [Siguiente lección: Wi-Fi y cableado](04-wifi-cableado-seguridad.md)
- [Laboratorio del módulo](LABORATORIO.md)
