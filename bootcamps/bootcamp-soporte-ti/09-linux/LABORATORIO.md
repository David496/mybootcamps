# Laboratorio 09 — Servidor Linux integrado para Andes Soluciones S.A.C.

## 1. Objetivo

Construir y dejar operativo un servidor Ubuntu Server 24.04 LTS llamado `SRV-LNX01`, con usuarios y grupos, carpeta compartida con permisos por grupo, servicio web, disco de datos persistente, red estática, acceso SSH con clave, firewall UFW, respaldo automatizado por cron y un script de reporte. El laboratorio integra las cuatro lecciones del módulo en un solo entregable verificable.

## 2. Escenario empresarial

Andes Soluciones S.A.C. necesita un servidor Linux para publicar el portal interno de documentación y almacenar archivos del área de ventas. El servidor se ubica en la sede principal, red `192.168.10.0/24`, dominio `andes.local`. Debe ser administrado solo desde la red de gestión, autenticarse con claves y respaldar la carpeta de datos cada cinco minutos en el entorno de laboratorio para demostrar el funcionamiento.

| Dato | Valor |
|---|---|
| Hostname | `SRV-LNX01` |
| Dominio | `andes.local` |
| IP | `192.168.10.50/24` |
| Puerta de enlace | `192.168.10.1` |
| DNS | `192.168.10.10` |
| Servidor DNS de referencia | `SRV-DC01.andes.local` |
| Área usuaria | `ventas` |
| Admin | `msalas` |
| Servicio web | nginx en puerto 80/443 |

## 3. Requisitos

Hardware del anfitrión: 16 GB de RAM como mínimo, 4 núcleos y 40 GB libres. La máquina virtual se configura con 2 vCPU, 4 GB de RAM, disco de 25 GB y un segundo disco de 5 GB para datos.

Software: VirtualBox 7.x o VMware Workstation Player 17.x, imagen ISO de Ubuntu Server 24.04 LTS, un cliente SSH en el equipo anfitrión y un navegador.

Red: adaptador en modo NAT con reenvío de puerto 2222 al 22 de la VM, o adaptador puente en la red de laboratorio. Si se usa puente, la IP 192.168.10.50 no debe estar ocupada. Se requiere acceso a la consola de la VM para cambiar la red sin perder SSH.

Advertencia: el laboratorio formatea un disco. Se ejecuta solo en la VM, nunca en un equipo físico con datos. Se toma una instantánea antes de empezar y otra antes de cambiar la red.

## 4. Topología

```mermaid
flowchart LR
  HOST[Equipo anfitrión<br/>192.168.10.20] -->|SSH 22 / HTTP 80| VM[SRV-LNX01<br/>Ubuntu Server 24.04<br/>192.168.10.50]
  VM -->|DNS| DC[SRV-DC01<br/>192.168.10.10]
  VM -->|Gateway| GW[Router<br/>192.168.10.1]
  VM --- D1[Disco 25 GB<br/>sistema]
  VM --- D2[Disco 5 GB<br/>/srv/datos]
  USR[Usuario ventas] -->|HTTPS interno| VM
```

## 5. Preparación

1. Crear la VM con 2 vCPU, 4 GB de RAM y disco de 25 GB.
2. Instalar Ubuntu Server 24.04 LTS con usuario administrador `msalas`, hostname `SRV-LNX01` y OpenSSH habilitado.
3. Agregar un segundo disco virtual de 5 GB antes de encender.
4. Iniciar sesión en consola y actualizar el sistema.
5. Tomar una instantánea llamada `base-limpia`.

```bash
sudo apt update
sudo apt upgrade -y
sudo apt install -y nginx tree ufw
hostnamectl
lsblk
ip -brief address
```

## 6. Paso 1 — Identidad y usuarios

Objetivo: crear grupos y cuentas nominales, asignar sudo solo al administrador y una cuenta de soporte.

```bash
sudo groupadd ventas
sudo groupadd soporte
sudo adduser --ingroup ventas --gecos "" --disabled-password msalas
sudo passwd msalas
sudo adduser --ingroup soporte --gecos "" --disabled-password soporte1
sudo passwd soporte1
sudo usermod -aG sudo msalas
sudo usermod -aG sudo soporte1
id msalas
id soporte1
getent group ventas
getent group soporte
```

Nota: las contraseñas se ingresan de forma interactiva y deben ser de laboratorio, únicas y no documentadas. No se reutiliza ninguna contraseña real.

Verificación: `id msalas` muestra `ventas`, `sudo` y su grupo primario; `id soporte1` muestra `soporte` y `sudo`. `getent group ventas` lista a `msalas`.

## 7. Paso 2 — Carpeta compartida y permisos

Objetivo: crear `/srv/ventas` con escritura para el grupo `ventas`, sin acceso para otros, y lectura para auditoría mediante ACL.

```bash
sudo mkdir -p /srv/ventas
sudo chown root:ventas /srv/ventas
sudo chmod 2770 /srv/ventas
sudo groupadd auditoria
sudo setfacl -m g:auditoria:rX /srv/ventas
sudo -u msalas touch /srv/ventas/prueba-msalas.txt
ls -ld /srv/ventas
ls -l /srv/ventas
getfacl /srv/ventas
namei -l /srv/ventas
```

Verificación: el directorio aparece como `drwxrws--- root ventas`; el archivo creado por `msalas` hereda el grupo `ventas`; `getfacl` muestra la entrada `group:auditoria:r-x`; un usuario que no pertenece a `ventas` ni `auditoria` recibe `Permission denied`.

Prueba negativa controlada:

```bash
sudo useradd -m -s /bin/bash prueba-sin-acceso
sudo -u prueba-sin-acceso ls /srv/ventas
# Resultado esperado: Permission denied
```

## 8. Paso 3 — Servicio web con nginx

Objetivo: publicar una página interna y operar el servicio con systemd.

```bash
sudo systemctl status nginx
sudo systemctl enable --now nginx
echo "<h1>Portal interno Andes Soluciones S.A.C.</h1>" | sudo tee /var/www/html/index.html
curl -I http://127.0.0.1/
curl -s http://192.168.10.50/ | head
sudo systemctl restart nginx
journalctl -u nginx -n 20 --no-pager
```

Verificación: `systemctl is-active nginx` devuelve `active`; `curl -I` devuelve `HTTP/1.1 200 OK`; el journal no muestra errores de configuración.

Diagnóstico intencional: cambiar temporalmente el puerto a uno inválido o renombrar el archivo de sitio, recargar, leer el error en `journalctl -xeu nginx` y revertir. No se deja el servicio roto.

## 9. Paso 4 — Disco de datos persistente

Objetivo: usar el disco de 5 GB como `/srv/datos`, con montaje por UUID y persistencia en fstab.

Advertencia: confirmar que `/dev/sdb` es el disco de 5 GB y no el del sistema. Si el nombre difiere, ajustar todos los comandos. Esta operación destruye los datos del disco elegido.

```bash
lsblk -o NAME,SIZE,TYPE,MODEL
sudo parted /dev/sdb --script mklabel gpt
sudo parted /dev/sdb --script mkpart primary ext4 0% 100%
sudo partprobe /dev/sdb
sudo mkfs.ext4 -L datos /dev/sdb1
sudo blkid /dev/sdb1
sudo mkdir -p /srv/datos
UUID=$(sudo blkid -s UUID -o value /dev/sdb1)
echo "UUID=$UUID /srv/datos ext4 defaults,noatime 0 2" | sudo tee -a /etc/fstab
sudo cp -a /etc/fstab /root/fstab.bak-$(date +%F)
sudo systemctl daemon-reload
sudo findmnt --verify
sudo mount -a
findmnt /srv/datos
df -h /srv/datos
sudo touch /srv/datos/archivo-prueba.txt
```

Nota: el respaldo de fstab se toma antes de la modificación en un procedimiento real; en el laboratorio se conserva una copia adicional en `/root` para practicar la reversión. Si `findmnt --verify` falla, no reiniciar: corregir la línea.

Verificación: `findmnt /srv/datos` muestra `ext4` y el UUID; `df -h` refleja aproximadamente 5 GB; un archivo creado en `/srv/datos` persiste tras `sudo umount /srv/datos && sudo mount -a`.

## 10. Paso 5 — Red estática con netplan

Objetivo: fijar `192.168.10.50/24`, gateway y DNS. Este paso se ejecuta desde la consola de la VM, no por SSH, porque la conexión se interrumpe.

```bash
ip -brief link
ls /etc/netplan/
sudo cp -a /etc/netplan/ /root/netplan.bak-$(date +%F)
sudo nano /etc/netplan/99-static.yaml
```

Contenido, reemplazando `enp0s3` por la interfaz real:

```yaml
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
sudo chmod 600 /etc/netplan/99-static.yaml
sudo netplan generate
sudo netplan try
sudo netplan apply
ip -brief address
ip route
resolvectl status
ping -c 3 192.168.10.1
getent hosts SRV-DC01.andes.local
```

Si existe otro archivo de netplan que configura la misma interfaz, se respalda y se retira para evitar conflicto. Si `netplan try` no se confirma en 120 segundos, revierte automáticamente. Verificación: la IP es fija, la ruta por defecto apunta a `192.168.10.1` y el DNS resuelve `SRV-DC01.andes.local` o, si el laboratorio no tiene DNS, se usa `/etc/hosts` como respaldo documentado.

## 11. Paso 6 — SSH con clave y endurecimiento

Objetivo: autenticación por clave, sin root y sin contraseña, restringida a la red de gestión.

En el equipo anfitrión:

```bash
ssh-keygen -t ed25519 -a 100 -C "lab-msalas"
ssh-copy-id -i ~/.ssh/id_ed25519.pub msalas@192.168.10.50
ssh -o PreferredAuthentications=publickey msalas@192.168.10.50 'whoami; id'
```

En el servidor, con una segunda sesión SSH abierta:

```bash
sudoedit /etc/ssh/sshd_config.d/99-hardening.conf
```

Contenido:

```text
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
PubkeyAuthentication yes
PermitEmptyPasswords no
MaxAuthTries 3
LoginGraceTime 30
X11Forwarding no
AllowUsers msalas soporte1
ClientAliveInterval 300
ClientAliveCountMax 2
```

```bash
sudo sshd -t
sudo sshd -T | grep -E 'permitrootlogin|passwordauthentication|maxauthtries|allowusers'
sudo systemctl reload ssh
```

Verificación: una conexión nueva con `ssh -o PreferredAuthentications=publickey msalas@192.168.10.50` funciona; `ssh -o PreferredAuthentications=password msalas@192.168.10.50` es rechazada; `sshd -T` confirma los valores. No cerrar la segunda sesión hasta comprobar.

## 12. Paso 7 — Firewall UFW

Objetivo: denegar entrada por defecto, permitir SSH solo desde `192.168.10.0/24` y HTTP/HTTPS para el portal.

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw limit from 192.168.10.0/24 to any port 22 proto tcp comment 'SSH gestion'
sudo ufw allow 80/tcp comment 'HTTP portal'
sudo ufw allow 443/tcp comment 'HTTPS portal'
sudo ufw enable
sudo ufw status verbose
sudo ufw status numbered
```

Verificación: `ufw status` muestra `Status: active`, la política `deny (incoming)` y las reglas con comentarios. Desde el anfitrión, `curl -I http://192.168.10.50/` funciona y un puerto no autorizado, por ejemplo `nc -zv 192.168.10.50 3306`, falla.

Advertencia: si se habilita UFW antes de permitir SSH, la sesión se corta. La consola de la VM es el plan de reversión.

## 13. Paso 8 — Logs y diagnóstico

Objetivo: localizar eventos de autenticación, errores de servicio y actividad del firewall.

```bash
sudo journalctl -u ssh --since today --no-pager | tail -30
sudo journalctl -u nginx -p err --no-pager
sudo journalctl -b -p err --no-pager
sudo tail -n 20 /var/log/auth.log
sudo tail -n 20 /var/log/ufw.log
sudo systemctl --failed
df -h
df -i
free -h
ss -tulpn
```

Verificación: se identifica al menos un inicio de sesión exitoso, el servicio nginx sin errores críticos, UFW registrando tráfico y los puertos 22, 80 y 443 en escucha. Se documenta el comando y la salida relevante, no capturas ilegibles de pantalla completa.

## 14. Paso 9 — Respaldo automatizado con cron

Objetivo: respaldar `/srv/datos` cada cinco minutos en el laboratorio, con compresión, hash y retención de siete días.

```bash
sudo nano /usr/local/bin/respaldo-datos.sh
```

Contenido:

```bash
#!/usr/bin/env bash
set -euo pipefail

ORIGEN="/srv/datos"
DESTINO="/srv/respaldos"
FECHA="$(date +%F-%H%M)"
ARCHIVO="${DESTINO}/datos-${FECHA}.tar.gz"
LOG="/var/log/respaldo-datos.log"

exec >>"$LOG" 2>&1
echo "[$(date --iso-8601=seconds)] Inicio de respaldo"

if [[ ! -d "$ORIGEN" ]]; then
  echo "ERROR: no existe $ORIGEN" >&2
  exit 1
fi

mkdir -p "$DESTINO"
tar -czf "$ARCHIVO" -C "$ORIGEN" .
sha256sum "$ARCHIVO" > "${ARCHIVO}.sha256"
find "$DESTINO" -maxdepth 1 -name 'datos-*' -mtime +7 -delete
echo "[$(date --iso-8601=seconds)] Fin de respaldo: $ARCHIVO"
```

```bash
sudo chmod 750 /usr/local/bin/respaldo-datos.sh
sudo /usr/local/bin/respaldo-datos.sh
sudo ls -lh /srv/respaldos/
sudo tail -n 5 /var/log/respaldo-datos.log
sudo crontab -e
```

Entrada de cron:

```text
*/5 * * * * flock -n /var/lock/respaldo-datos.lock /usr/local/bin/respaldo-datos.sh
```

```bash
sudo crontab -l
sudo systemctl status cron
```

Verificación: esperar al menos cinco minutos, comprobar un nuevo archivo en `/srv/respaldos` y la línea de inicio y fin en el log. Validar integridad con `sha256sum -c` sobre el archivo `.sha256`. Si no se ejecuta, revisar `journalctl -u cron` y el formato del crontab.

## 15. Paso 10 — Script de reporte

Objetivo: generar un informe diario del estado del servidor.

```bash
sudo nano /usr/local/bin/reporte-servidor.sh
```

Contenido:

```bash
#!/usr/bin/env bash
set -euo pipefail

DESTINO="/srv/reportes"
ARCHIVO="${DESTINO}/reporte-$(date +%F).txt"
mkdir -p "$DESTINO"

{
  echo "Reporte de SRV-LNX01"
  date --iso-8601=seconds
  hostnamectl
  uptime
  echo "--- Disco ---"
  df -h
  echo "--- Memoria ---"
  free -h
  echo "--- Servicios fallidos ---"
  systemctl --failed --no-pager
  echo "--- Puertos ---"
  ss -tulpn
  echo "--- Firewall ---"
  ufw status verbose
  echo "--- Ultimos accesos ---"
  last -n 10
} > "$ARCHIVO"

echo "Reporte generado: $ARCHIVO"
```

```bash
sudo chmod 750 /usr/local/bin/reporte-servidor.sh
sudo /usr/local/bin/reporte-servidor.sh
sudo less /srv/reportes/reporte-$(date +%F).txt
```

Verificación: el archivo existe, tiene contenido de todas las secciones y no incluye errores de permisos. Se puede programar con cron a las 07:00, pero en el laboratorio basta la ejecución manual documentada.

## 16. Criterios de verificación

| N.º | Criterio | Comando de comprobación | Resultado esperado |
|---|---|---|---|
| 1 | Hostname correcto | `hostnamectl` | `SRV-LNX01` |
| 2 | Usuarios y grupos | `id msalas`, `getent group ventas` | Membresías correctas |
| 3 | Carpeta compartida | `ls -ld /srv/ventas`, `getfacl` | `2770` y ACL de auditoría |
| 4 | nginx activo | `systemctl is-active nginx` | `active` |
| 5 | Portal responde | `curl -I http://192.168.10.50/` | `200 OK` |
| 6 | Disco montado | `findmnt /srv/datos` | ext4 por UUID |
| 7 | fstab válido | `findmnt --verify` | Sin errores |
| 8 | IP estática | `ip -brief address` | `192.168.10.50/24` |
| 9 | DNS | `resolvectl query SRV-DC01.andes.local` | Resolución correcta |
| 10 | SSH con clave | `ssh -o PreferredAuthentications=publickey` | Acceso sin contraseña |
| 11 | SSH endurecido | `sshd -T` | root no, password no |
| 12 | UFW activo | `ufw status verbose` | Reglas y política deny |
| 13 | Respaldo | `ls /srv/respaldos` | Archivo y `.sha256` |
| 14 | Cron | `crontab -l` | Entrada cada 5 minutos |
| 15 | Reporte | `/srv/reportes/reporte-*.txt` | Informe completo |

## 17. Errores frecuentes y solución

| Error | Causa | Solución |
|---|---|---|
| `netplan try` revierte | YAML mal indentado o IP en uso | Corregir indentación y verificar IP libre |
| Se pierde SSH al aplicar red | Cambio por SSH sin consola | Usar consola de la VM y `netplan try` |
| `mount: wrong fs type` | Partición no formateada o UUID incorrecto | Revisar `lsblk -f` y `blkid` |
| `findmnt --verify` falla | Error de sintaxis en fstab | Corregir línea y volver a validar |
| nginx no inicia | Puerto ocupado o configuración inválida | `ss -tulpn`, `nginx -t`, journal |
| SSH pide contraseña | Drop-in no aplicado o clave ausente | `sshd -T`, permisos de `.ssh` |
| UFW bloquea HTTP | Regla 80 ausente | `ufw allow 80/tcp` desde consola |
| cron no ejecuta | Ruta relativa o script sin permiso | Ejecutar manual, `journalctl -u cron` |
| ACL no aplica | Sistema sin ACL o máscara restrictiva | `getfacl`, `setfacl -m m::rx` |

## 18. Entregables

- Documento `LAB09-Informe-ApellidoNombre.md` o PDF con portada, objetivo y fecha.
- Tabla de usuarios, grupos y justificación del acceso.
- Salida de `ls -ld /srv/ventas`, `getfacl` y prueba de acceso permitido/denegado.
- Captura o transcripción de `systemctl status nginx` y `curl -I`.
- Salida de `lsblk`, `findmnt /srv/datos` y `df -h`.
- Archivo de netplan aplicado y salida de `ip -brief address`, `ip route`, `resolvectl`.
- Configuración SSH endurecida y evidencia de acceso con clave.
- Salida de `ufw status verbose`.
- Scripts `respaldo-datos.sh` y `reporte-servidor.sh`, entrada cron y log.
- Conclusión con tres hallazgos, tres riesgos y tres mejoras.

## 19. Limpieza y consideraciones de seguridad

Al finalizar, apagar la VM y restaurar la instantánea `base-limpia`, o eliminar la VM completa. Si se reutiliza el entorno, ejecutar:

```bash
sudo crontab -l
sudo crontab -r
sudo rm -f /usr/local/bin/respaldo-datos.sh /usr/local/bin/reporte-servidor.sh
sudo rm -rf /srv/ventas /srv/datos /srv/respaldos /srv/reportes
sudo userdel -r prueba-sin-acceso
sudo ufw disable
sudo systemctl stop nginx
```

Advertencia: `rm -rf`, `userdel -r` y `crontab -r` son destructivos. Se ejecutan solo en la VM de laboratorio y después de confirmar las rutas con `pwd` y `ls -ld`. Nunca se aplican en producción.

Consideraciones: las contraseñas de laboratorio no se documentan; las claves privadas no se comparten; los logs pueden contener nombres de usuario e IP y se tratan como información interna. Todo cambio en producción requiere ticket, ventana, respaldo y aprobación.
