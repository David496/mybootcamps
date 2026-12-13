# Lección 03 — Paquetes, discos y red

## Introducción

Un servidor Linux se mantiene con tres flujos de trabajo permanentes: instalar y actualizar software sin romper dependencias, administrar almacenamiento sin perder datos y configurar red sin quedarse fuera del equipo. Esta lección cubre APT y dpkg, el ciclo de vida de discos y montajes, y la configuración de red con netplan y NetworkManager, con verificación en cada etapa.

En Andes Soluciones S.A.C., el servidor `SRV-LNX01` (192.168.10.50) atiende el repositorio documental de la sede principal. Recibe actualizaciones mensuales, tiene un volumen de datos separado y una dirección IP fija. Cualquier cambio en esos tres frentes se prueba en una máquina virtual antes de aplicarse en producción.

## Objetivos de aprendizaje

- Explicar cómo APT resuelve dependencias y qué hace cada operación habitual.
- Instalar, actualizar, retener y eliminar paquetes con APT y dpkg.
- Identificar discos, particiones, sistemas de archivos y puntos de montaje.
- Crear una partición, formatearla, montarla y dejarla persistente con `/etc/fstab`.
- Diagnosticar disco lleno, inodos agotados y archivos eliminados que siguen abiertos.
- Configurar IP estática, puerta de enlace y DNS con netplan y nmcli.
- Verificar conectividad, rutas, resolución de nombres y puertos en escucha.

## 1. Gestión de paquetes con APT

APT (Advanced Package Tool, herramienta avanzada de paquetes) es la capa de alto nivel que consulta repositorios, resuelve dependencias y ejecuta dpkg. dpkg instala y consulta paquetes `.deb`, pero no descarga dependencias. La combinación correcta es APT para operar y dpkg para auditar o instalar un archivo local.

### Ciclo de trabajo

```mermaid
flowchart LR
  R[Repositorios oficiales] -->|apt update| L[Listas locales en /var/lib/apt/lists]
  L -->|apt install| D[Descarga de .deb]
  D -->|dpkg| S[Sistema instalado]
  S -->|apt upgrade| A[Actualización]
  S -->|apt remove| Q[Configuración conservada]
  Q -->|apt purge| P[Eliminación completa]
```

`apt update` actualiza el índice de paquetes; no instala nada. `apt upgrade` instala versiones nuevas sin eliminar paquetes existentes. `apt full-upgrade` puede eliminar o agregar paquetes para resolver dependencias y se usa en ventanas controladas. `apt dist-upgrade` es un alias histórico de `full-upgrade`.

### Comandos esenciales

| Comando | Función | Verificación posterior |
|---|---|---|
| `sudo apt update` | Refresca índices | Revisar errores de firma o repositorio |
| `apt list --upgradable` | Lista actualizaciones | Confirmar versiones y origen |
| `sudo apt upgrade` | Aplica actualizaciones seguras | `apt list --upgradable` vacío |
| `sudo apt full-upgrade` | Resuelve cambios de dependencias | Revisar paquetes eliminados |
| `sudo apt install nginx` | Instala paquete y dependencias | `dpkg -l nginx`, `systemctl status nginx` |
| `sudo apt remove nginx` | Elimina binarios, conserva configuración | `dpkg -l nginx` |
| `sudo apt purge nginx` | Elimina binarios y configuración | Confirmar que no queden archivos en `/etc` |
| `sudo apt autoremove --purge` | Limpia dependencias huérfanas | Revisar lista antes de aceptar |
| `apt search nginx` | Busca por nombre o descripción | Leer nombre exacto |
| `apt show nginx` | Muestra versión, dependencias y origen | Revisar `APT-Sources` |
| `apt-cache policy nginx` | Versión instalada y candidata | Comparar repositorios |
| `sudo apt-mark hold nginx` | Retiene una versión | `apt-mark showhold` |
| `sudo apt-mark unhold nginx` | Libera la retención | `apt-mark showhold` |
| `sudo apt install --reinstall nginx` | Reinstala sin cambiar versión | Útil ante archivos dañados |

### dpkg

```bash
dpkg -l | grep nginx                 # Paquetes instalados que coinciden
dpkg -L nginx                        # Archivos que pertenecen al paquete
dpkg -S /usr/sbin/nginx              # Paquete propietario de un archivo
sudo dpkg -i paquete-local.deb       # Instala un .deb sin resolver dependencias
sudo apt -f install                  # Corrige dependencias sin resolver
sudo dpkg --configure -a             # Reconfigura paquetes a medio instalar
dpkg -l | awk '$1 != "ii" {print}'   # Paquetes en estado distinto de instalado
```

Estados de dpkg: `ii` instalado correctamente, `rc` eliminado con configuración restante, `iU` desempaquetado sin configurar, `iF` configuración fallida. Un `rc` se limpia con `apt purge`.

### Repositorios y claves

Ubuntu 24.04 usa el formato deb822 en `/etc/apt/sources.list.d/ubuntu.sources`:

```text
Types: deb
URIs: http://archive.ubuntu.com/ubuntu/
Suites: noble noble-updates noble-backports
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
```

Debian 12 usa `/etc/apt/sources.list` con líneas clásicas:

```text
deb http://deb.debian.org/debian bookworm main contrib non-free-firmware
deb http://security.debian.org/debian-security bookworm-security main contrib non-free-firmware
```

Reglas de seguridad:

- Instalar solo desde repositorios oficiales o fuentes aprobadas por la empresa.
- No agregar PPAs ni repositorios de terceros sin revisar el paquete y su clave.
- Verificar que `apt update` no muestre `NO_PUBKEY` ni `GPG error`.
- No mezclar repositorios de Debian y Ubuntu.
- Guardar una copia del archivo de sources antes de modificarlo.

### Actualizaciones automáticas

```bash
sudo apt install unattended-upgrades
sudo dpkg-reconfigure unattended-upgrades
systemctl status unattended-upgrades
cat /etc/apt/apt.conf.d/20auto-upgrades
```

La configuración `APT::Periodic::Update-Package-Lists "1";` y `APT::Periodic::Unattended-Upgrade "1";` habilita la actualización diaria. En servidores productivos conviene limitar los orígenes a seguridad, definir ventana y reinicio controlado, y monitorear el resultado en `/var/log/unattended-upgrades/`. Los parches de kernel requieren reinicio: verificar `/var/run/reboot-required` y `needrestart`.

### Snap

Ubuntu Server incluye `snapd` en muchas imágenes. Los snaps se actualizan de forma independiente y se consultan con `snap list`, `snap refresh`, `snap info`. No se mezclan con APT para el mismo servicio sin desinstalar el anterior.

## 2. Discos y sistemas de archivos

### Identificación

```bash
lsblk -f                                  # Árbol de discos, particiones, FS y UUID
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT,UUID
sudo blkid                                # UUID y tipo de cada dispositivo
df -hT                                    # Uso por sistema de archivos y tipo
df -i                                     # Uso de inodos
sudo fdisk -l                             # Tabla de particiones
sudo parted -l                            # Discos y tablas GPT/MBR
sudo findmnt --verify                     # Valida fstab y unidades de montaje
```

Nombres habituales: `/dev/sda` para discos SATA/SAS/SCSI y USB, `/dev/nvme0n1` para NVMe, con particiones `sda1`, `sda2`, `nvme0n1p1`. El nombre puede cambiar si se agregan discos; por eso `/etc/fstab` usa UUID o etiquetas, no `/dev/sdX`.

### Particionar y formatear

Advertencia: estas operaciones destruyen datos. Se ejecutan solo sobre un disco identificado, con respaldo y ventana de mantenimiento. Antes de escribir, confirmar el dispositivo con `lsblk` y el tamaño.

```bash
# Ejemplo con un disco de laboratorio /dev/sdb de 5 GB
sudo parted /dev/sdb --script mklabel gpt
sudo parted /dev/sdb --script mkpart primary ext4 0% 100%
sudo partprobe /dev/sdb
lsblk -f /dev/sdb
sudo mkfs.ext4 -L datos /dev/sdb1
sudo blkid /dev/sdb1
```

`mkfs.ext4` crea el sistema de archivos. La etiqueta `-L datos` ayuda a identificar el volumen, pero el montaje persistente se hace por UUID. Para XFS se usa `mkfs.xfs`; para swap, `mkswap` y `swapon`. `fsck` se ejecuta solo con el sistema desmontado.

### Montaje manual

```bash
sudo mkdir -p /srv/datos
sudo mount /dev/sdb1 /srv/datos
findmnt /srv/datos
df -h /srv/datos
sudo umount /srv/datos
```

Si `umount` responde `target is busy`, se identifica el proceso que usa el punto de montaje:

```bash
sudo lsof +D /srv/datos
sudo fuser -vm /srv/datos
```

No se fuerza `umount -l` ni `-f` sin entender la causa; puede dejar procesos con archivos inconsistentes.

### Montaje persistente con fstab

`/etc/fstab` tiene seis campos:

```text
<dispositivo> <punto de montaje> <tipo> <opciones> <dump> <pass>
UUID=1234abcd-... /srv/datos ext4 defaults,noatime 0 2
```

| Campo | Significado | Valor típico |
|---|---|---|
| Dispositivo | UUID, LABEL o ruta | `UUID=...` |
| Punto de montaje | Directorio existente | `/srv/datos` |
| Tipo | Sistema de archivos | `ext4`, `xfs`, `swap` |
| Opciones | Comportamiento del montaje | `defaults,noatime` |
| dump | Respaldo con dump | `0` |
| pass | Orden de fsck | `1` raíz, `2` otros, `0` sin chequeo |

Procedimiento seguro:

1. Obtener el UUID con `sudo blkid /dev/sdb1`.
2. Crear el punto de montaje con `sudo mkdir -p /srv/datos`.
3. Respaldar: `sudo cp -a /etc/fstab /etc/fstab.bak-2026-12-11`.
4. Agregar la línea con `sudoedit /etc/fstab`.
5. Validar sintaxis: `sudo findmnt --verify`.
6. Probar sin reiniciar: `sudo systemctl daemon-reload && sudo mount -a`.
7. Confirmar con `findmnt /srv/datos` y `df -h`.
8. Solo entonces reiniciar en ventana controlada si el cambio lo requiere.

Opciones útiles: `noatime` reduce escrituras; `nofail` permite arrancar si el disco no está (útil en equipos portátiles, riesgoso en servidores de datos); `x-systemd.device-timeout=10s` limita la espera; `ro` monta solo lectura. Un error en fstab puede impedir el arranque; se debe tener acceso a consola y saber entrar en modo rescate.

### Diagnóstico de espacio

```bash
df -h
sudo du -xh --max-depth=1 /srv | sort -h
sudo find /srv -xdev -type f -size +500M -printf "%s %p\n" | sort -n
sudo lsof | grep deleted
df -i
```

Un disco puede tener espacio libre pero inodos agotados; `df -i` lo revela. Un archivo borrado que sigue abierto no libera espacio hasta que el proceso cierra el descriptor; `lsof | grep deleted` identifica el caso y el servicio se reinicia de forma controlada.

### LVM y swap

LVM (Logical Volume Manager, gestor de volúmenes lógicos) permite ampliar volúmenes sin reparticionar. Flujo básico: `pvcreate`, `vgcreate`, `lvcreate`, `mkfs`, y para ampliar `lvextend -r`. Se documenta en el módulo de servidores; aquí basta reconocer `pvs`, `vgs`, `lvs` y `df`.

La swap se activa con `mkswap` y `swapon`, y se declara en fstab con `swap` y `pass 0`. En servidores con RAM suficiente se dimensiona según la carga; no se usa para compensar fugas de memoria.

## 3. Red

### Inspección con ip

| Comando | Función |
|---|---|
| `ip -brief address` | Interfaces y direcciones resumidas |
| `ip address show dev enp0s3` | Detalle de una interfaz |
| `ip route` | Tabla de rutas y puerta de enlace |
| `ip neigh` | Vecinos ARP/NDP |
| `ip link` | Estado físico de las interfaces |
| `hostname -I` | Direcciones IP del host |
| `resolvectl status` | DNS efectivo por interfaz |
| `ss -tulpn` | Puertos TCP/UDP en escucha con proceso |
| `ss -tan state established` | Conexiones establecidas |

`ip addr add` y `ip route add` cambian la configuración en caliente, pero no persisten tras reiniciar. Para persistir se usa netplan en Ubuntu Server o NetworkManager en escritorio.

### netplan en Ubuntu Server

```yaml
# /etc/netplan/50-static.yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    enp0s3:
      dhcp4: false
      addresses:
        - 192.168.10.50/24
      routes:
        - to: default
          via: 192.168.10.1
      nameservers:
        addresses: [192.168.10.10, 1.1.1.1]
        search: [andes.local]
```

```bash
sudo chmod 600 /etc/netplan/50-static.yaml
sudo netplan generate
sudo netplan try        # Aplica y revierte en 120 s si no se confirma
sudo netplan apply      # Aplica de forma definitiva
ip -brief address
ip route
resolvectl query andes.local
```

`gateway4` está obsoleto; se usa `routes` con `to: default`. No se mezclan archivos con renderers distintos para la misma interfaz. Si se cambia la IP por SSH, se mantiene una sesión de consola abierta y se usa `netplan try` para evitar perder el acceso.

### NetworkManager con nmcli

```bash
nmcli device status
nmcli connection show
nmcli connection show "Wired connection 1"
sudo nmcli connection modify "Wired connection 1" \
  ipv4.method manual \
  ipv4.addresses 192.168.10.60/24 \
  ipv4.gateway 192.168.10.1 \
  ipv4.dns "192.168.10.10 1.1.1.1"
sudo nmcli connection up "Wired connection 1"
nmcli -p connection show "Wired connection 1"
```

En Linux Mint se usa NetworkManager; netplan no es el mecanismo principal. `nmcli device wifi list` y `nmcli device wifi connect` permiten unirse a Wi-Fi, pero la contraseña no debe quedar en el historial: usar `nmcli --ask device wifi connect SSID`.

### DNS y hosts

`/etc/hosts` resuelve nombres locales antes de consultar DNS. `192.168.10.10 SRV-DC01.andes.local SRV-DC01` permite que el servidor resuelva el controlador de dominio aunque falle el DNS. `resolvectl query` prueba la resolución y muestra el servidor usado. `dig` y `nslookup` consultan DNS directamente.

```bash
getent hosts SRV-DC01
dig +short SRV-DC01.andes.local
cat /etc/resolv.conf
```

En sistemas con systemd-resolved, `/etc/resolv.conf` apunta a `127.0.0.53`; no se edita a mano. La configuración se hace en netplan, NetworkManager o `/etc/systemd/resolved.conf`.

### Diagnóstico de conectividad

```bash
ping -c 4 192.168.10.1
ping -c 4 192.168.10.10
tracepath 8.8.8.8
ip route get 8.8.8.8
dig +short www.ubuntu.com
curl -I --max-time 10 https://www.ubuntu.com
nc -zv 192.168.10.50 22
```

Orden de diagnóstico: interfaz (`ip link`), dirección (`ip a`), ruta (`ip r`), vecino (`ip neigh`), DNS (`resolvectl`), puerto (`ss`), firewall local (`ufw status`), firewall de red y servidor remoto. `ping` puede estar bloqueado por ICMP sin que el servicio falle; no es prueba suficiente de un puerto.

## 4. Caso de uso empresarial

**Situación**: se agrega un disco de 1 TB a `SRV-LNX01` para el repositorio documental. Además, el área de infraestructura pide fijar la IP 192.168.10.50.

**Pasos**:

1. Identificar el disco nuevo con `lsblk` y confirmar tamaño y modelo.
2. Crear tabla GPT, partición y sistema ext4 con etiqueta `datos`.
3. Crear `/srv/datos`, montar por UUID y verificar escritura con un archivo de prueba.
4. Agregar la entrada a fstab, ejecutar `findmnt --verify` y `mount -a`.
5. Aplicar netplan con `netplan try`, confirmar y verificar IP, ruta y DNS.
6. Reiniciar en ventana controlada y comprobar que el montaje y la red persisten.
7. Documentar UUID, IP, máscara, gateway, DNS y pruebas.

**Verificación**: `findmnt /srv/datos`, `df -h /srv/datos`, `ip -brief address`, `ping 192.168.10.1`, `resolvectl query SRV-DC01.andes.local`.

## 5. Diagnóstico de problemas

| Síntoma | Comprobación | Causa probable | Acción |
|---|---|---|---|
| `apt update` con GPG error | `apt-cache policy`, sources | Clave vencida o repo mal configurado | Corregir clave o retirar repo |
| Paquete retenido | `apt-mark showhold` | Hold administrativo | Liberar con justificación |
| Dependencias rotas | `sudo apt -f install` | Instalación `.deb` incompleta | Reparar y revisar origen |
| Disco lleno | `df -h`, `du -xh` | Logs, respaldos o datos | Mover o limpiar con autorización |
| Inodos agotados | `df -i` | Millones de archivos pequeños | Limpiar caché o reubicar datos |
| Montaje no persiste | `findmnt --verify`, fstab | UUID incorrecto o error de sintaxis | Corregir y probar `mount -a` |
| IP no aplica | `netplan generate`, `ip a` | YAML inválido o interfaz errónea | Revisar indentación y nombre |
| Sin DNS | `resolvectl status` | nameservers mal configurados | Corregir netplan y reiniciar resolved |
| Puerto no accesible | `ss -tulpn`, `ufw status` | Servicio no escucha o firewall | Iniciar servicio o abrir puerto |
| Rutas duplicadas | `ip route` | Configuración manual y persistente | Limpiar y dejar una sola fuente |

## 6. Buenas prácticas

- Probar particionado y fstab en una VM antes de producción.
- Usar UUID en fstab, nunca nombres `/dev/sdX`.
- Respaldar `/etc/fstab` y `/etc/netplan` antes de editar.
- Validar con `findmnt --verify` y `netplan generate` antes de aplicar.
- Mantener una consola o sesión de rescate al cambiar red por SSH.
- Aplicar actualizaciones en ventana definida y revisar reinicio requerido.
- No instalar paquetes de origen desconocido ni claves GPG sin verificación.
- Documentar cada repositorio agregado y cada retención de versión.
- Monitorear espacio y salud SMART (`smartctl -a`) de discos productivos.

## 7. Errores que debe evitar un profesional

- Ejecutar `mkfs` sobre el disco equivocado sin confirmar con `lsblk`.
- Editar fstab con el UUID de otra máquina o un UUID truncado.
- Reiniciar antes de probar `mount -a` y dejar el servidor sin arranque.
- Aplicar `netplan apply` por SSH sin `netplan try` ni consola.
- Mezclar `networkd` y `NetworkManager` sobre la misma interfaz.
- Usar `apt upgrade` en producción sin revisar paquetes retenidos ni kernel.
- Confundir `df` con `du` y borrar el archivo equivocado.
- Ignorar `df -i` cuando hay espacio libre pero no se pueden crear archivos.
- Agregar repositorios PPA a un servidor sin aprobación.

## 8. Ejemplo práctico guiado

**Objetivo**: agregar un disco de laboratorio de 5 GB, montarlo en `/srv/datos` de forma persistente y verificar escritura.

```bash
# 1. Identificar el disco correcto
lsblk -o NAME,SIZE,TYPE,MODEL
sudo parted /dev/sdb --script mklabel gpt
sudo parted /dev/sdb --script mkpart primary ext4 0% 100%
sudo partprobe /dev/sdb

# 2. Formatear con etiqueta
sudo mkfs.ext4 -L datos /dev/sdb1
sudo blkid /dev/sdb1

# 3. Montar y probar
sudo mkdir -p /srv/datos
UUID=$(sudo blkid -s UUID -o value /dev/sdb1)
echo "UUID=$UUID /srv/datos ext4 defaults,noatime 0 2" | sudo tee -a /etc/fstab
sudo systemctl daemon-reload
sudo findmnt --verify
sudo mount -a
findmnt /srv/datos
sudo touch /srv/datos/prueba.txt && ls -l /srv/datos/prueba.txt

# 4. Revisar espacio
df -h /srv/datos
```

**Resultado esperado**: `findmnt` muestra `/srv/datos` con `ext4`, `df` refleja el tamaño del volumen y el archivo de prueba pertenece a root.

**Verificación adicional**: `sudo umount /srv/datos && sudo mount -a` demuestra que fstab funciona sin reiniciar. Si `findmnt --verify` reporta errores, no se reinicia: se corrige primero.

## 9. Preguntas de repaso

1. ¿Qué hace exactamente `apt update` y qué no hace?
2. ¿Cuándo se usa `apt full-upgrade` en lugar de `apt upgrade`?
3. ¿Qué diferencia hay entre `apt remove` y `apt purge`?
4. ¿Qué información proporciona `dpkg -S /ruta`?
5. ¿Por qué fstab debe usar UUID en lugar de `/dev/sdb1`?
6. ¿Qué significa cada campo de una línea de fstab?
7. ¿Cómo se prueba un cambio de fstab sin reiniciar?
8. ¿Qué diferencia hay entre `netplan try` y `netplan apply`?
9. ¿Cómo se comprueba qué proceso escucha el puerto 22?
10. ¿Qué se revisa cuando hay espacio libre pero no se pueden crear archivos?

## Referencias

- [Ubuntu Server: package management](https://ubuntu.com/server/docs/package-management) — Documentación oficial. Consultado: 2026-12-11.
- [Debian APT documentation](https://www.debian.org/doc/manuals/apt-guide/) — Documentación oficial. Consultado: 2026-12-11.
- [Ubuntu Server: storage](https://ubuntu.com/server/docs/how-to/storage/) — Documentación oficial. Consultado: 2026-12-11.
- [Ubuntu Server: networking](https://ubuntu.com/server/docs/how-to/networking) — Documentación oficial. Consultado: 2026-12-11.
- [Netplan documentation](https://netplan.readthedocs.io/en/stable/) — Documentación oficial. Consultado: 2026-12-11.
- [NetworkManager nmcli reference](https://networkmanager.dev/docs/api/latest/nmcli.html) — Documentación oficial. Consultado: 2026-12-11.
- [fstab(5) manual](https://man7.org/linux/man-pages/man5/fstab.5.html) — Documentación oficial. Consultado: 2026-12-11.
- [Debian Administrator's Handbook: storage](https://debian-handbook.info/browse/stable/advanced-administration.html) — Documentación oficial. Consultado: 2026-12-11.
