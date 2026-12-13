# Lección 02 — IPv4, IPv6, subnetting y servicios de red

## Introducción

La dirección IP es el identificador lógico que permite entregar paquetes entre redes. Una configuración incorrecta de IP, máscara o gateway produce fallos que parecen aplicaciones caídas: no hay acceso a la intranet, no responde la impresora, no conecta la VPN. El subnetting permite dividir un bloque de direcciones en redes del tamaño necesario y documentar quién usa cada rango.

Esta lección trabaja IPv4 con ejercicios resueltos, introduce IPv6 y conecta el direccionamiento con gateway, DNS, DHCP, ARP y NAT/PAT. La meta no es memorizar fórmulas, sino calcular y verificar con evidencia.

## Objetivos

Al terminar la lección, el estudiante podrá:

- Convertir direcciones IPv4 entre decimal y binario para identificar la porción de red.
- Calcular red, broadcast, primer y último host, y cantidad de hosts utilizables.
- Aplicar CIDR y VLSM a un plan de direccionamiento empresarial.
- Distinguir direcciones públicas, privadas, loopback, link-local y reservadas.
- Configurar y verificar IPv4 e IPv6 en Windows y Linux.
- Explicar gateway, DNS, DHCP, ARP y NAT/PAT en una comunicación real.
- Diagnosticar un cliente sin IP, con gateway incorrecto o con DNS fallido.
- Documentar un plan de direcciones para la red de Andes Soluciones S.A.C.

## 1. Estructura de una dirección IPv4

IPv4 tiene 32 bits, agrupados en cuatro octetos separados por puntos. Cada octeto vale entre 0 y 255.

```text
192      .168      .10       .50
11000000 .10101000 .00001010 .00110010
```

La dirección se divide en dos partes según la máscara:

- **Porción de red:** bits que identifican la subred.
- **Porción de host:** bits que identifican la interfaz dentro de la subred.

Una máscara `/24` significa 24 bits de red y 8 bits de host:

```text
Máscara: 255.255.255.0
Binario: 11111111.11111111.11111111.00000000
```

La dirección `192.168.10.50/24` pertenece a la red `192.168.10.0`, tiene broadcast `192.168.10.255` y puede usar hosts entre `192.168.10.1` y `192.168.10.254`.

### Conversión rápida de octetos

| Valor | Binario | Valor | Binario |
|---|---|---|---|
| 128 | 10000000 | 16 | 00010000 |
| 192 | 11000000 | 32 | 00100000 |
| 224 | 11100000 | 64 | 01000000 |
| 240 | 11110000 | 128 | 10000000 |
| 248 | 11111000 | 192 | 11000000 |
| 252 | 11111100 | 224 | 11100000 |
| 254 | 11111110 | 240 | 11110000 |
| 255 | 11111111 | 248 | 11111000 |

Para sumar bits: `128 + 64 + 32 = 224`. Para restar un bloque: si la máscara termina en 192, el bloque es `256 - 192 = 64`.

## 2. Clases históricas y CIDR

Las clases A, B y C fueron el primer esquema de asignación. Hoy se usan solo como referencia histórica; el direccionamiento actual emplea **CIDR** (Classless Inter-Domain Routing, enrutamiento entre dominios sin clases).

| Clase | Primer octeto | Máscara histórica | Uso actual |
|---|---|---|---|
| A | 1–126 | /8 | Rangos grandes y bloques CIDR |
| B | 128–191 | /16 | Bloques medianos |
| C | 192–223 | /24 | Redes pequeñas |
| D | 224–239 | No aplica | Multicast |
| E | 240–255 | No aplica | Experimental/reservado |

CIDR permite cualquier prefijo, por ejemplo `/26`, `/27` o `/30`, y reduce el desperdicio de direcciones.

## 3. Máscaras, prefijos y hosts utilizables

| Prefijo | Máscara | Wildcard | Bloque | Hosts utilizables |
|---|---|---|---|---|
| /16 | 255.255.0.0 | 0.0.255.255 | 65,536 | 65,534 |
| /20 | 255.255.240.0 | 0.0.15.255 | 4,096 | 4,094 |
| /21 | 255.255.248.0 | 0.0.7.255 | 2,048 | 2,046 |
| /22 | 255.255.252.0 | 0.0.3.255 | 1,024 | 1,022 |
| /23 | 255.255.254.0 | 0.0.1.255 | 512 | 510 |
| /24 | 255.255.255.0 | 0.0.0.255 | 256 | 254 |
| /25 | 255.255.255.128 | 0.0.0.127 | 128 | 126 |
| /26 | 255.255.255.192 | 0.0.0.63 | 64 | 62 |
| /27 | 255.255.255.224 | 0.0.0.31 | 32 | 30 |
| /28 | 255.255.255.240 | 0.0.0.15 | 16 | 14 |
| /29 | 255.255.255.248 | 0.0.0.7 | 8 | 6 |
| /30 | 255.255.255.252 | 0.0.0.3 | 4 | 2 |
| /31 | 255.255.255.254 | 0.0.0.1 | 2 | 2 en enlace punto a punto (RFC 3021) |
| /32 | 255.255.255.255 | 0.0.0.0 | 1 | 1 dirección de host |

Fórmulas:

- Cantidad de subredes = `2^n`, donde `n` son los bits prestados a la red.
- Cantidad de hosts = `2^h - 2`, donde `h` son los bits de host.
- La dirección de red tiene todos los bits de host en 0.
- La dirección de broadcast tiene todos los bits de host en 1.

En una subred `/31` no se reservan red y broadcast; se usa en enlaces punto a punto modernos. En una `/32` se representa un único host, típicamente una ruta específica.

## 4. Direcciones públicas, privadas y especiales

| Rango | Direcciones | Uso |
|---|---|---|
| `10.0.0.0/8` | 10.0.0.0–10.255.255.255 | Privado, 16,777,216 direcciones |
| `172.16.0.0/12` | 172.16.0.0–172.31.255.255 | Privado, 1,048,576 direcciones |
| `192.168.0.0/16` | 192.168.0.0–192.168.255.255 | Privado, 65,536 direcciones |
| `100.64.0.0/10` | 100.64.0.0–100.127.255.255 | CGNAT, compartido por operadores |
| `127.0.0.0/8` | 127.0.0.1–127.255.255.254 | Loopback; `127.0.0.1` es localhost |
| `169.254.0.0/16` | 169.254.0.0–169.254.255.255 | Link-local/APIPA cuando falla DHCP |
| `224.0.0.0/4` | 224.0.0.0–239.255.255.255 | Multicast |
| `240.0.0.0/4` | 240.0.0.0–255.255.255.254 | Reservado |
| `255.255.255.255` | Broadcast limitado | Solo red local |
| `192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24` | Documentación | Ejemplos y pruebas |

Las direcciones privadas no se enrutan en Internet. Para salir, el firewall o router aplica NAT/PAT. Las direcciones públicas se asignan a la interfaz externa o se obtienen por DHCP del proveedor.

## 5. Método de subnetting fijo

Para dividir `192.168.10.0/24` en subredes iguales:

1. Determinar cuántas subredes se necesitan.
2. Elegir `n` bits tal que `2^n` sea mayor o igual a la cantidad necesaria.
3. Nuevo prefijo = 24 + n.
4. Calcular el bloque con `256 - valor del último octeto de la máscara`.
5. Listar las redes sumando el bloque.
6. Para cada red, el broadcast es la dirección anterior a la siguiente red.
7. El rango utilizable va desde red+1 hasta broadcast-1.

### Ejercicio 1: cuatro subredes iguales

Se necesitan 4 subredes en `192.168.10.0/24`. `2^2 = 4`, por lo tanto se prestan 2 bits y el prefijo es `/26`.

Máscara `/26` = `255.255.255.192`; bloque = `256 - 192 = 64`.

| Subred | Dirección de red | Primer host | Último host | Broadcast | Hosts |
|---|---|---|---|---|---|
| 1 | 192.168.10.0/26 | 192.168.10.1 | 192.168.10.62 | 192.168.10.63 | 62 |
| 2 | 192.168.10.64/26 | 192.168.10.65 | 192.168.10.126 | 192.168.10.127 | 62 |
| 3 | 192.168.10.128/26 | 192.168.10.129 | 192.168.10.190 | 192.168.10.191 | 62 |
| 4 | 192.168.10.192/26 | 192.168.10.193 | 192.168.10.254 | 192.168.10.255 | 62 |

Verificación: la suma de hosts útiles es `4 × 62 = 248`; se pierden 6 direcciones (4 redes, 4 broadcasts y 2 extremos no asignables por subred), coherente con el bloque de 256.

### Ejercicio 2: seis subredes

Se necesitan 6 subredes. `2^2 = 4` no alcanza; `2^3 = 8` sí. Prefijo `/27`, máscara `255.255.255.224`, bloque 32.

| Subred | Red | Rango útil | Broadcast |
|---|---|---|---|
| 1 | 192.168.10.0/27 | .1–.30 | .31 |
| 2 | 192.168.10.32/27 | .33–.62 | .63 |
| 3 | 192.168.10.64/27 | .65–.94 | .95 |
| 4 | 192.168.10.96/27 | .97–.126 | .127 |
| 5 | 192.168.10.128/27 | .129–.158 | .159 |
| 6 | 192.168.10.160/27 | .161–.190 | .191 |
| 7 | 192.168.10.192/27 | .193–.222 | .223 |
| 8 | 192.168.10.224/27 | .225–.254 | .255 |

Se obtienen 8 subredes y se usan 6; quedan 2 para crecimiento. Cada una admite 30 hosts.

### Ejercicio 3: identificar la subred de un host

¿A qué subred pertenece `192.168.10.200/26`?

El bloque es 64. Los múltiplos son 0, 64, 128, 192. `200` está entre 192 y 255, por lo tanto:

- Red: `192.168.10.192/26`
- Rango útil: `192.168.10.193–192.168.10.254`
- Broadcast: `192.168.10.255`
- Hosts: 62

### Ejercicio 4: VLSM para cuatro departamentos y un enlace

Se dispone de `192.168.10.0/24` y se necesitan:

- 100 hosts para usuarios.
- 50 hosts para servidores.
- 25 hosts para voz.
- 10 hosts para administración.
- 2 hosts para un enlace punto a punto.

Se ordenan de mayor a menor y se asigna el bloque más pequeño que cubra cada necesidad:

| Necesidad | Hosts requeridos | Prefijo | Red asignada | Rango útil | Broadcast |
|---|---|---|---|---|---|
| Usuarios | 100 | /25 (126) | 192.168.10.0/25 | .1–.126 | .127 |
| Servidores | 50 | /26 (62) | 192.168.10.128/26 | .129–.190 | .191 |
| Voz | 25 | /27 (30) | 192.168.10.192/27 | .193–.222 | .223 |
| Administración | 10 | /28 (14) | 192.168.10.224/28 | .225–.238 | .239 |
| Enlace WAN | 2 | /30 (2) | 192.168.10.240/30 | .241–.242 | .243 |

Quedan libres `192.168.10.244–192.168.10.255`, que pueden reservarse para un segundo enlace `/30` y futuras subredes. VLSM evita desperdiciar un `/24` completo en un enlace de dos routers.

### Ejercicio 5: subredes de 500 hosts

Se necesita dividir `10.20.0.0/16` en subredes de al menos 500 hosts. `2^9 - 2 = 510`, por lo tanto se necesitan 9 bits de host y el prefijo es `/23`.

| Subred | Red | Rango útil | Broadcast | Hosts |
|---|---|---|---|---|
| 1 | 10.20.0.0/23 | 10.20.0.1–10.20.1.254 | 10.20.1.255 | 510 |
| 2 | 10.20.2.0/23 | 10.20.2.1–10.20.3.254 | 10.20.3.255 | 510 |
| 3 | 10.20.4.0/23 | 10.20.4.1–10.20.5.254 | 10.20.5.255 | 510 |
| 4 | 10.20.6.0/23 | 10.20.6.1–10.20.7.254 | 10.20.7.255 | 510 |

El bloque `/16` contiene 128 subredes `/23`. La fórmula es `2^(23-16) = 2^7 = 128`.

### Ejercicio 6: ¿dos hosts están en la misma subred?

Host A: `192.168.10.35/27`. Host B: `192.168.10.70/27`.

Con `/27` el bloque es 32:

- A cae en `192.168.10.32/27` (rango .33–.62).
- B cae en `192.168.10.64/27` (rango .65–.94).

No están en la misma subred; necesitan un router o un gateway para comunicarse. Si A fuera `192.168.10.40/27`, sí compartiría subred con B.

## 6. Plan de direccionamiento de Andes Soluciones

| VLAN | Nombre | Red | Gateway | Uso |
|---|---|---|---|---|
| 10 | Usuarios y servidores | 192.168.10.0/24 | 192.168.10.1 | PCs, SRV-DC01, SRV-FS01, impresoras |
| 20 | Voz | 192.168.11.0/24 | 192.168.11.1 | Teléfonos IP |
| 30 | Invitados | 192.168.30.0/24 | 192.168.30.1 | Wi-Fi de visitantes, solo Internet |
| 99 | Gestión | 192.168.99.0/24 | 192.168.99.1 | Switches, AP, iDRAC/iLO |
| 10 | Sede secundaria | 192.168.20.0/24 | 192.168.20.1 | Usuarios de la segunda sede |

Dentro de la VLAN 10:

| Rango | Asignación |
|---|---|
| 192.168.10.1 | Gateway/firewall |
| 192.168.10.2–9 | Reservado para infraestructura |
| 192.168.10.10 | SRV-DC01 (AD DS, DNS, DHCP) |
| 192.168.10.11–19 | Servidores auxiliares |
| 192.168.10.20 | SRV-FS01 |
| 192.168.10.30–39 | Impresoras |
| 192.168.10.40–59 | Servidores futuros |
| 192.168.10.100–199 | DHCP para clientes |
| 192.168.10.200–254 | Reserva estática |

Las direcciones `.0` y `.255` no se asignan a hosts. El gateway `.1` debe configurarse en todos los clientes de la VLAN 10; si falta, el cliente solo alcanza su propia subred.

## 7. IPv6

IPv6 usa 128 bits y se escribe como ocho grupos de cuatro dígitos hexadecimales:

```text
2001:0db8:acad:0010:0000:0000:0000:0050
```

Reglas de compresión:

1. Se eliminan los ceros a la izquierda de cada grupo: `2001:db8:acad:10:0:0:0:50`.
2. Un único grupo consecutivo de ceros se reemplaza por `::`: `2001:db8:acad:10::50`.
3. `::` solo puede aparecer una vez en una dirección.
4. `::1` es loopback y `::` es la dirección no especificada.

El prefijo `/64` es el estándar para una LAN: 64 bits de red y 64 bits de interfaz. Un sitio suele recibir un `/48` o `/56` y divide en subredes `/64` por VLAN.

| Tipo | Prefijo | Ejemplo | Función |
|---|---|---|---|
| Global unicast | `2000::/3` | `2001:db8:acad:10::10` | Equivalente a IPv4 pública |
| Link-local | `fe80::/10` | `fe80::1` | Comunicación en el enlace; se genera automáticamente |
| Unique local | `fc00::/7` | `fd00:andes:10::/64` | Equivalente a IPv4 privada |
| Multicast | `ff00::/8` | `ff02::1` | Grupo de todos los nodos del enlace |
| Loopback | `::1/128` | `::1` | Localhost |
| Documentación | `2001:db8::/32` | `2001:db8:acad::/48` | Ejemplos y documentación |

IPv6 no usa broadcast. La resolución de vecinos se hace con **NDP** (Neighbor Discovery Protocol), que emplea mensajes ICMPv6 Neighbor Solicitation y Neighbor Advertisement, equivalentes a ARP. Los routers anuncian prefijos con Router Advertisement (RA); los clientes pueden autoconfigurar direcciones con **SLAAC** o usar DHCPv6.

### Subnetting IPv6

Un prefijo `/48` deja 16 bits para subredes. Se asignan en fronteras de nibble (4 bits):

```text
2001:db8:acad::/48          bloque del sitio
2001:db8:acad:10::/64       VLAN 10
2001:db8:acad:20::/64       VLAN 20
2001:db8:acad:30::/64       VLAN 30
2001:db8:acad:99::/64       VLAN 99
```

No se realiza subnetting de hosts dentro de `/64` en redes LAN estándar; se cambia el prefijo de subred, no la longitud de interfaz.

## 8. Gateway, DNS, DHCP, ARP y NAT/PAT

### Gateway

El gateway predeterminado es la dirección del router en la subred local. Si el host envía a `192.168.10.10` y está en `192.168.10.0/24`, lo hace directamente. Si envía a `192.168.20.50`, lo envía al gateway `192.168.10.1`; el router consulta su tabla y reenvía.

Un gateway inalcanzable o fuera de subred rompe todo el tráfico remoto, aunque el DNS sea correcto.

### DNS

DNS resuelve nombres a IPv4 (registro A) o IPv6 (AAAA). Otros registros:

| Registro | Función |
|---|---|
| A | Nombre a IPv4 |
| AAAA | Nombre a IPv6 |
| CNAME | Alias de otro nombre |
| MX | Servidor de correo |
| TXT | Texto, SPF, DKIM, verificación |
| PTR | Resolución inversa IP a nombre |
| SRV | Servicio, puerto y destino |

En Andes, los clientes usan `192.168.10.10` como DNS. Si el servidor DNS no responde, el cliente puede tener conectividad IP y fallar solo en nombres.

### DHCP

El servidor DHCP entrega:

- Dirección IP y máscara.
- Gateway (opción 003).
- Servidores DNS (opción 006).
- Sufijo de dominio (opción 015).
- Duración de la concesión.

Una concesión típica de oficina es de 8 horas a 7 días. Las impresoras y servidores usan reserva por MAC o dirección estática fuera del rango dinámico. Si hay VLANs, el router debe reenviar DHCP con `ip helper-address` o el servidor debe tener una interfaz en cada subred.

### ARP

ARP solo existe en IPv4. El host pregunta por la MAC de su gateway o del destino local. La respuesta se guarda temporalmente. Si la MAC cambia, la entrada se actualiza; si hay dos hosts con la misma IP, ARP puede alternar entre dos MAC y causar intermitencia.

### NAT y PAT

NAT traduce direcciones privadas a públicas. PAT (Port Address Translation) permite que muchos clientes compartan una sola IP pública usando puertos de origen distintos.

| Tipo | Función | Ejemplo |
|---|---|---|
| NAT estático | Una IP privada se mapea a una pública | Servidor web interno publicado |
| NAT dinámico | Pool de IP públicas para clientes | Salida a Internet con varias IP |
| PAT/overload | Muchos clientes comparten una IP y puertos | Red de 80 usuarios con un enlace |
| Port forwarding | Publica un servicio interno en un puerto público | RDP o web interna con control |

NAT no es un firewall. Oculta direcciones privadas, pero las reglas de filtrado deben existir por separado. El reenvío de puertos aumenta la superficie de ataque y requiere autorización, autenticación multifactor y restricción de origen.

## 9. Comandos de verificación

### Windows

```powershell
ipconfig /all
ipconfig /release
ipconfig /renew
ipconfig /flushdns
ping -4 192.168.10.10
ping -6 ::1
nslookup srv-dc01.andes.local
nslookup -type=AAAA andes.local
route print
arp -a
Test-NetConnection -ComputerName 192.168.10.10 -Port 53
```

`ipconfig /release` y `/renew` requieren adaptador con DHCP. `ipconfig /flushdns` limpia la caché del cliente, no la del servidor. `Test-NetConnection` combina resolución, ruta y prueba de puerto TCP.

Para configurar una IP estática con PowerShell, ejecutar como administrador:

```powershell
New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 192.168.10.50 -PrefixLength 24 -DefaultGateway 192.168.10.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 192.168.10.10
```

### Linux

```bash
ip -br addr
ip -6 addr show
ip route
ip -6 route
ip neigh
resolvectl status
dig A srv-dc01.andes.local
dig AAAA andes.local
ping -c 4 192.168.10.10
ping -6 -c 2 ::1
```

Configuración estática con Netplan en Ubuntu Server 24.04 (`/etc/netplan/50-cloud-init.yaml` o un archivo propio):

```yaml
network:
  version: 2
  ethernets:
    ens33:
      dhcp4: false
      addresses: [192.168.10.50/24]
      routes:
        - to: default
          via: 192.168.10.1
      nameservers:
        addresses: [192.168.10.10]
```

Aplicar con `sudo netplan try` y confirmar, o `sudo netplan apply`. Un error de indentación en YAML puede dejar la interfaz sin configuración; se recomienda acceso por consola.

## 10. Diagnóstico de direccionamiento

| Síntoma | Evidencia | Causa probable | Acción |
|---|---|---|---|
| IP `169.254.x.x` | `ipconfig /all` | DHCP no responde o VLAN incorrecta | Revisar cable, switch, scope y relay |
| IP correcta, sin Internet | `ping` gateway falla | Gateway apagado, VLAN o ARP | Revisar gateway y puerto de switch |
| Gateway responde, nombre no | `nslookup` falla | DNS mal configurado o zona ausente | Corregir DNS y probar con IP |
| Nombre resuelve, puerto falla | `Test-NetConnection` | Servicio detenido o firewall | Revisar servicio y regla |
| Dos hosts con misma IP | ARP alterna MAC | Conflicto de direcciones | Reservar/excluir y corregir |
| IPv6 sin conectividad | `ip -6 route` vacío | RA no llega o forwarding deshabilitado | Revisar router y firewall ICMPv6 |

## 11. Buenas prácticas

- Documentar cada subred con propósito, gateway, rango DHCP y exclusiones.
- Reservar bloques para infraestructura, impresoras y crecimiento.
- No usar `192.168.1.0/24` en todas las sedes; planificar direcciones únicas.
- Usar DHCP con reservas para servidores e impresoras, o direcciones estáticas fuera del pool.
- Configurar DNS primario y secundario; probar ambos.
- Habilitar IPv6 si el sistema operativo y la red lo soportan; no desactivarlo por reflejo.
- Aplicar NAT/PAT en el borde, no en cada servidor.
- Revisar que el gateway esté en la misma subred antes de asignarlo.
- Etiquetar direcciones estáticas y mantener un IPAM o planilla controlada.

## 12. Errores que debe evitar un profesional

- Asignar la dirección de red o de broadcast a un host.
- Usar una máscara distinta entre hosts de la misma VLAN.
- Configurar `192.168.10.1` como gateway de una red `192.168.20.0/24`.
- Poner un DNS público en un cliente de dominio, evitando que resuelva recursos internos.
- Crear un scope DHCP sin exclusiones para servidores e impresoras.
- Suponer que NAT protege de todo ataque; no reemplaza firewall ni segmentación.
- Desactivar IPv6 sin evaluar dependencias de Active Directory o aplicaciones.
- Copiar una configuración de Netplan sin adaptar el nombre de la interfaz.
- Cambiar la IP de un servidor sin actualizar DNS, firewall y monitoreo.

## 13. Ejemplo práctico guiado

**Caso:** `CL01` tiene `192.168.10.150/24`, gateway `192.168.10.1`, DNS `192.168.10.10`. Puede abrir la intranet por IP, pero no por nombre.

1. `ping 192.168.10.10` responde: la conectividad IP es correcta.
2. `nslookup intranet.andes.local 192.168.10.10` responde `can't find intranet.andes.local: Non-existent domain`.
3. Se consulta el servidor DNS y se verifica que el registro A no existe o apunta a una IP antigua.
4. Se crea o corrige el registro A hacia `192.168.10.20`.
5. Se ejecuta `ipconfig /flushdns` en el cliente.
6. `nslookup` devuelve `192.168.10.20`; el navegador abre la intranet.
7. Se documenta el registro creado, la fecha y el responsable.

**Conclusión:** el problema era DNS, no conectividad. La evidencia diferencia ambas capas y evita reiniciar el servidor sin necesidad.

## 14. Preguntas de repaso

1. ¿Cuántos hosts utilizables tiene una `/27` y por qué?
2. ¿Cuál es la red de `172.16.45.200/22`?
3. ¿Qué diferencia hay entre una dirección privada y una link-local?
4. ¿Para qué sirve VLSM y qué problema evita?
5. ¿Qué hace un cliente cuando el destino está fuera de su subred?
6. ¿Qué mensajes usa DHCP y en qué orden?
7. ¿Qué registro DNS se usa para IPv6?
8. ¿Por qué IPv6 no necesita ARP?
9. ¿Qué traduce PAT además de direcciones?
10. ¿Qué comando confirma que el gateway responde?

## 15. Referencias

- [Cisco — IP Addressing and Subnetting for New Users](https://www.cisco.com/c/en/us/support/docs/ip/routing-information-protocol-rip/13788-3.html) — Documentación oficial. Consultado: 2026-12-11.
- [IETF RFC 791 — Internet Protocol](https://datatracker.ietf.org/doc/html/rfc791) — Documento oficial. Consultado: 2026-12-11.
- [IETF RFC 1918 — Address Allocation for Private Internets](https://datatracker.ietf.org/doc/html/rfc1918) — Documento oficial. Consultado: 2026-12-11.
- [IETF RFC 4632 — CIDR](https://datatracker.ietf.org/doc/html/rfc4632) — Documento oficial. Consultado: 2026-12-11.
- [IETF RFC 8200 — IPv6 Specification](https://datatracker.ietf.org/doc/html/rfc8200) — Documento oficial. Consultado: 2026-12-11.
- [IETF RFC 4861 — Neighbor Discovery for IPv6](https://datatracker.ietf.org/doc/html/rfc4861) — Documento oficial. Consultado: 2026-12-11.
- [IETF RFC 2131 — DHCP](https://datatracker.ietf.org/doc/html/rfc2131) — Documento oficial. Consultado: 2026-12-11.
- [Microsoft Learn — New-NetIPAddress](https://learn.microsoft.com/en-us/powershell/module/nettcpip/new-netipaddress) — Documentación oficial. Consultado: 2026-12-11.
- [Ubuntu — Network Configuration](https://ubuntu.com/server/docs/network-configuration) — Documentación oficial. Consultado: 2026-12-11.
- [Netplan — Documentation](https://netplan.readthedocs.io/en/stable/) — Documentación oficial. Consultado: 2026-12-11.

## 16. Navegación

- [Lección anterior: fundamentos y Ethernet](01-fundamentos-osi-tcpip-ethernet.md)
- [README del módulo](README.md)
- [Siguiente lección: switches, VLAN y routing](03-switches-vlan-routing-nat.md)
- [Laboratorio del módulo](LABORATORIO.md)
