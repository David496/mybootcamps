# Lección 04 — SSH, firewall, logs, cron y Bash

## Introducción

La administración remota segura combina cuatro controles: un canal cifrado y autenticado, un firewall que reduce la superficie, logs que permiten reconstruir lo ocurrido y automatización confiable para tareas repetitivas. Esta lección integra SSH, UFW, journalctl, cron y scripts Bash en un flujo operativo único.

En Andes Soluciones S.A.C., los servidores Ubuntu se administran por SSH desde la red de gestión 192.168.10.0/24. No se expone SSH a Internet. Los cambios de configuración se prueban con una segunda sesión abierta y se registran en el ticket. Las tareas de respaldo y reporte se ejecutan por cron con rutas absolutas y logs verificables.

## Objetivos de aprendizaje

- Generar un par de claves, distribuirlo y autenticarse sin contraseña.
- Endurecer `sshd_config` sin perder acceso y validar la configuración efectiva.
- Aplicar reglas UFW por puerto, origen y servicio, con orden y verificación.
- Consultar logs con journalctl y ubicar los archivos de `/var/log`.
- Programar tareas con cron y diagnosticar por qué no se ejecutan.
- Escribir un script Bash robusto con validación, logging y manejo de errores.
- Ejecutar un diagnóstico ordenado de un servidor remoto.

## 1. SSH: acceso remoto seguro

SSH (Secure Shell) cifra la sesión, autentica al servidor y permite transferir archivos o tunelizar puertos. El servidor ejecuta `sshd`; el cliente usa `ssh`. La autenticación por clave pública es preferible a la contraseña porque la clave privada no viaja por la red y resiste mejor la fuerza bruta.

### Instalación y estado

```bash
sudo apt update
sudo apt install openssh-server
systemctl status ssh
sudo systemctl enable --now ssh
ss -tulpn | grep ':22'
```

En Ubuntu y Debian el servicio se llama `ssh`. El archivo principal es `/etc/ssh/sshd_config`; los archivos en `/etc/ssh/sshd_config.d/*.conf` se incluyen al inicio y, como sshd usa el primer valor obtenido, un drop-in puede prevalecer sobre la línea equivalente del archivo principal. Antes de editar se revisa qué archivos existen y qué valores efectivos tiene el servicio.

```bash
sudo sshd -T | grep -E 'port|permitrootlogin|passwordauthentication|pubkeyauthentication|kbdinteractiveauthentication|allowusers'
ls -l /etc/ssh/sshd_config.d/
```

### Claves de usuario

```bash
# En el equipo del técnico
ssh-keygen -t ed25519 -a 100 -C "msalas@andes.local"
# Guarda ~/.ssh/id_ed25519 y ~/.ssh/id_ed25519.pub

ssh-copy-id -i ~/.ssh/id_ed25519.pub msalas@192.168.10.50
ssh -i ~/.ssh/id_ed25519 msalas@192.168.10.50
```

Permisos correctos en el servidor:

```bash
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys
chmod 600 ~/.ssh/config
```

Permisos correctos en el cliente:

```bash
chmod 700 ~/.ssh
chmod 600 ~/.ssh/id_ed25519
chmod 644 ~/.ssh/id_ed25519.pub
```

Si `~/.ssh` o `authorized_keys` tienen permisos de escritura para grupo u otros, sshd rechaza la clave aunque el contenido sea correcto. El log indica `Authentication refused: bad ownership or modes`.

### Cliente SSH y archivo de configuración

```bash
ssh msalas@192.168.10.50
ssh -p 2222 msalas@192.168.10.50
ssh -v msalas@192.168.10.50
scp informe.pdf msalas@192.168.10.50:/srv/datos/
sftp msalas@192.168.10.50
rsync -avz --dry-run /srv/datos/ msalas@192.168.10.50:/srv/respaldos/
```

Un archivo `~/.ssh/config` evita repetir parámetros:

```text
Host srv-lnx01
    HostName 192.168.10.50
    User msalas
    IdentityFile ~/.ssh/id_ed25519
    Port 22
    ServerAliveInterval 60
```

Con esa configuración, `ssh srv-lnx01` es suficiente. `ServerAliveInterval` mantiene la sesión activa detrás de NAT y detecta conexiones muertas.

### Endurecimiento de sshd

```text
# /etc/ssh/sshd_config.d/99-hardening.conf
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

| Directiva | Efecto | Riesgo si se aplica mal |
|---|---|---|
| `PermitRootLogin no` | Prohíbe login directo de root | Requiere acceso con usuario y `sudo` |
| `PasswordAuthentication no` | Solo claves | Bloquea usuarios sin clave instalada |
| `KbdInteractiveAuthentication no` | Desactiva desafíos PAM interactivos | Puede bloquear MFA por PAM si se usa |
| `MaxAuthTries 3` | Limita intentos por conexión | Muy bajo puede afectar automatización |
| `AllowUsers` | Lista blanca de usuarios | Un nombre mal escrito deja fuera al técnico |
| `X11Forwarding no` | No reenvía X11 | Rompe aplicaciones gráficas remotas |

Procedimiento sin perder acceso:

1. Abrir una segunda sesión SSH y dejarla conectada.
2. Confirmar que la clave funciona: `ssh -o PreferredAuthentications=publickey msalas@192.168.10.50`.
3. Crear el drop-in con `sudoedit`.
4. Validar sintaxis: `sudo sshd -t`.
5. Revisar configuración efectiva: `sudo sshd -T`.
6. Recargar: `sudo systemctl reload ssh`.
7. Probar una conexión nueva en otra terminal.
8. Solo si funciona, cerrar la sesión antigua y documentar.

Nunca se reinicia sshd a ciegas ni se deshabilita la contraseña antes de probar la clave. Si se pierde el acceso, se usa la consola del hipervisor o el acceso físico.

### Transferencia y túneles

`scp` y `sftp` usan SSH. `rsync` es preferible para grandes volúmenes porque sincroniza diferencias y puede reanudar. `ssh -L 8080:localhost:80 usuario@servidor` crea un túnel local; `-R` uno remoto; `-J` salta por un host intermedio. Los túneles deben autorizarse por política y documentarse, porque pueden eludir controles de red.

### Diagnóstico de SSH

| Síntoma | Comprobación | Causa probable |
|---|---|---|
| `Connection refused` | `systemctl status ssh`, `ss -tulpn` | Servicio detenido o puerto distinto |
| `Connection timed out` | `ping`, ruta, firewall | Red, UFW o firewall perimetral |
| `Permission denied (publickey)` | `ssh -v`, permisos, `authorized_keys` | Clave no instalada o permisos incorrectos |
| `Host key verification failed` | `ssh-keygen -lf`, consola | Servidor reinstalado o posible MITM |
| `Too many authentication failures` | `ssh-add -l`, `-o IdentitiesOnly=yes` | Demasiadas claves ofrecidas |
| Se cae la sesión inactiva | `ClientAliveInterval` | NAT o timeout intermedio |

## 2. Firewall con UFW

UFW (Uncomplicated Firewall, firewall simplificado) es una interfaz para nftables/iptables. Su política por defecto debe ser denegar entrada y permitir salida, con excepciones explícitas. El orden de las reglas importa: la primera coincidencia se aplica.

```bash
sudo ufw status verbose
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp
sudo ufw allow from 192.168.10.0/24 to any port 22 proto tcp
sudo ufw limit 22/tcp
sudo ufw allow 'Nginx Full'
sudo ufw app list
sudo ufw enable
sudo ufw status numbered
```

| Regla | Uso | Comentario |
|---|---|---|
| `ufw allow 22/tcp` | SSH desde cualquier origen | Solo si el perímetro ya limita |
| `ufw allow from 192.168.10.0/24 to any port 22` | SSH desde red de gestión | Preferible en servidores internos |
| `ufw limit 22/tcp` | Limita intentos repetidos | Mitiga fuerza bruta, no la elimina |
| `ufw allow 443/tcp` | HTTPS | Web pública |
| `ufw allow from 192.168.10.10 to any port 3306` | MySQL solo desde app | Segmentación |
| `ufw deny 23/tcp` | Bloquea Telnet | Servicio inseguro |
| `ufw delete 3` | Elimina regla número 3 | Revisar `status numbered` |
| `ufw reset` | Borra todas las reglas | Acción destructiva, requiere consola |

Buenas prácticas:

- Habilitar UFW solo después de permitir SSH; de lo contrario se pierde la sesión.
- Usar comentarios: `sudo ufw allow 443/tcp comment 'HTTPS publico'`.
- Revisar `ufw status verbose` después de cada cambio.
- Activar logging: `sudo ufw logging on`; revisar `/var/log/ufw.log`.
- Recordar que Docker publica puertos en cadenas propias y puede omitir UFW; validar con `iptables -L DOCKER-USER -n -v` si hay contenedores.
- UFW no reemplaza la segmentación de red ni el firewall perimetral.

## 3. Logs y journalctl

systemd-journald recopila logs del kernel, servicios y aplicaciones. `journalctl` los consulta con filtros. Los archivos clásicos de texto siguen existiendo para compatibilidad y rotación.

| Ruta | Contenido |
|---|---|
| `/var/log/syslog` | Mensajes generales en Ubuntu/Debian con rsyslog |
| `/var/log/auth.log` | Autenticación, sudo, SSH |
| `/var/log/kern.log` | Mensajes del kernel |
| `/var/log/dpkg.log` | Instalaciones y cambios de paquetes |
| `/var/log/apt/history.log` | Historial de operaciones APT |
| `/var/log/ufw.log` | Eventos del firewall |
| `/var/log/nginx/access.log` | Accesos HTTP |
| `/var/log/nginx/error.log` | Errores HTTP |
| `/var/log/journal/` | Journal binario persistente |

```bash
journalctl -u nginx --since today
journalctl -u ssh -f
journalctl -b -p err
journalctl -b -1 --no-pager
journalctl --since "2026-12-11 08:00" --until "2026-12-11 10:00"
journalctl -k -g "error|fail"
journalctl --disk-usage
sudo journalctl --vacuum-time=14d
```

Prioridades: `0` emerg, `1` alert, `2` crit, `3` err, `4` warning, `5` notice, `6` info, `7` debug. `-p err` muestra error y niveles más graves. `-b` se refiere al arranque actual; `-b -1` al anterior.

El journal es persistente si existe `/var/log/journal`. Si no existe, se crea y se reinicia el servicio:

```bash
sudo mkdir -p /var/log/journal
sudo systemd-tmpfiles --create --prefix /var/log/journal
sudo systemctl restart systemd-journald
```

`logrotate` evita que los archivos de texto crezcan sin control. Su configuración vive en `/etc/logrotate.conf` y `/etc/logrotate.d/`. Se prueba con `sudo logrotate -d /etc/logrotate.conf` antes de forzar una rotación.

## 4. Cron y timers

cron ejecuta tareas según una expresión de cinco campos. En el crontab de usuario no se indica usuario; en `/etc/crontab` y `/etc/cron.d` sí se indica.

```text
# minuto hora día-mes mes día-semana comando
15 2 * * * /usr/local/bin/respaldo-datos.sh >> /var/log/respaldo-datos.log 2>&1
```

| Campo | Rango | Ejemplo |
|---|---|---|
| Minuto | 0–59 | `15` |
| Hora | 0–23 | `2` |
| Día del mes | 1–31 | `*` |
| Mes | 1–12 | `*` |
| Día de la semana | 0–7 (0 y 7 domingo) | `1-5` |

```bash
crontab -l
crontab -e
crontab -r                 # Elimina todo el crontab; usar con cuidado
sudo crontab -u msalas -l
ls -l /etc/cron.d /etc/cron.daily
journalctl -u cron --since today
grep CRON /var/log/syslog
```

Buenas prácticas para cron:

- Usar rutas absolutas para comandos, scripts y archivos.
- Definir `PATH`, `SHELL` y `MAILTO` al inicio del crontab si el script depende de ellos.
- Redirigir salida y errores a un log; cron no muestra la salida en pantalla.
- Usar `flock -n` para evitar ejecuciones solapadas.
- Probar el script manualmente con el mismo usuario y entorno.
- En servidores que se apagan, preferir systemd timers con `Persistent=true`.

```text
SHELL=/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
MAILTO=ops@andes.local
15 2 * * * flock -n /var/lock/respaldo-datos.lock /usr/local/bin/respaldo-datos.sh >> /var/log/respaldo-datos.log 2>&1
```

Un timer de systemd equivalente:

```ini
# /etc/systemd/system/respaldo-datos.timer
[Unit]
Description=Ejecuta respaldo diario de datos

[Timer]
OnCalendar=*-*-* 02:15:00
Persistent=true

[Install]
WantedBy=timers.target
```

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now respaldo-datos.timer
systemctl list-timers --all
journalctl -u respaldo-datos.service
```

## 5. Bash básico para soporte

Un script profesional declara intérprete, falla ante errores, valida argumentos, registra y limpia. `set -euo pipefail` detiene el script ante error, variable no definida o fallo en una tubería.

```bash
#!/usr/bin/env bash
set -euo pipefail

ORIGEN="/srv/datos"
DESTINO="/srv/respaldos"
FECHA="$(date +%F)"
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

| Elemento | Uso | Ejemplo |
|---|---|---|
| `$1`, `$2` | Argumentos posicionales | `USUARIO="${1:?Falta usuario}"` |
| `$#` | Número de argumentos | `if [[ $# -ne 1 ]]; then ...` |
| `$?` | Código del último comando | `if ! comando; then ...` |
| `$(comando)` | Sustitución de salida | `FECHA="$(date +%F)"` |
| `[[ ]]` | Prueba condicional Bash | `[[ -f "$ARCHIVO" ]]` |
| `for` | Iteración | `for f in /srv/datos/*; do ...` |
| `while read` | Lee líneas | `while IFS= read -r linea; do ...` |
| `trap` | Limpieza al salir | `trap 'rm -f "$TMP"' EXIT` |
| `mktemp` | Archivo temporal seguro | `TMP="$(mktemp)"` |
| `flock` | Evita concurrencia | `flock -n 9` |

Reglas de estilo: citar variables, no usar `eval`, validar entradas, no guardar contraseñas en el script, usar `shellcheck` y probar en una VM. Para tareas complejas de configuración se prefiere Ansible u otra herramienta idempotente.

## 6. Diagnóstico integral de un servidor

Orden recomendado:

1. Identidad y contexto: `hostnamectl`, `uptime`, `who`.
2. Fallos de servicios: `systemctl --failed`.
3. Errores recientes: `journalctl -p err -b --no-pager`.
4. Disco: `df -h`, `df -i`, `du -xh --max-depth=1 /var`.
5. Memoria: `free -h`, `ps aux --sort=-%mem | head`.
6. CPU y carga: `top -b -n1 | head -20`.
7. Red: `ip -brief address`, `ip route`, `ss -tulpn`.
8. DNS: `resolvectl status`, `getent hosts SRV-DC01.andes.local`.
9. Firewall: `ufw status verbose`.
10. Seguridad: `sudo last -n 20`, `sudo lastb -n 20`, `sudo journalctl -u ssh --since yesterday`.

No se reinicia un servidor productivo como primer paso. Se recopila evidencia, se identifica la capa y se aplica el cambio mínimo. Si el servidor es crítico, se coordina ventana y respaldo antes de tocar servicios.

## 7. Caso de uso empresarial

**Situación**: el monitor de seguridad alerta múltiples intentos SSH fallidos contra `SRV-LNX01` desde una IP externa. El puerto 22 está publicado por error en el firewall perimetral.

**Respuesta**:

1. Confirmar intentos: `sudo journalctl -u ssh --since "2 hours ago" | grep -i "failed password"`.
2. Identificar origen y volumen: `sudo grep "Failed password" /var/log/auth.log | awk '{print $(NF-3)}' | sort | uniq -c | sort -nr | head`.
3. Verificar si hubo éxito: `sudo grep "Accepted" /var/log/auth.log | tail -20`.
4. Cerrar la exposición en el firewall perimetral y restringir UFW a la red de gestión.
5. Aplicar `ufw limit 22/tcp` y deshabilitar contraseña si aún estaba activa.
6. Revisar cuentas nuevas, claves y procesos: `sudo grep -E "useradd|usermod" /var/log/auth.log`, `sudo find /root/.ssh -type f -ls`.
7. Si hubo acceso exitoso, escalar a seguridad y aplicar el procedimiento de incidentes del módulo 11.
8. Documentar IPs, horarios, reglas cambiadas y evidencia.

**Verificación**: `ss -tulpn`, `ufw status verbose`, `journalctl -u ssh -f` sin nuevos intentos y acceso legítimo por clave funcionando.

## 8. Diagnóstico de problemas

| Síntoma | Comprobación | Causa probable | Acción |
|---|---|---|---|
| SSH rechaza la clave | `ssh -v`, permisos, `sshd -T` | Home o `.ssh` con permisos incorrectos | `chmod 700` y `600` |
| SSH pide contraseña y no debe | `sshd -T \| grep password` | Drop-in no aplicado | Revisar include y recargar |
| UFW bloquea todo | `ufw status verbose` | Regla SSH ausente o política deny | Acceso por consola y permitir SSH |
| Cron no ejecuta | `crontab -l`, `journalctl -u cron` | Ruta relativa, entorno o permiso | Ejecutar manual y corregir |
| Script falla por variable vacía | `bash -x script.sh` | `set -u` y variable no definida | Validar argumentos |
| Journal no persiste | `ls /var/log/journal` | Directorio ausente | Crear y reiniciar journald |
| Disco lleno por logs | `du -sh /var/log/*` | Rotación ausente | Configurar logrotate y limpiar |
| `rsync` borra archivos | `--dry-run` | `--delete` mal usado | Revisar origen y destino |

## 9. Buenas prácticas y seguridad

- Claves Ed25519 con passphrase; usar agente SSH para no repetirla.
- Prohibir root y contraseña por SSH cuando la operación esté madura.
- Restringir el origen de SSH en UFW y en el firewall perimetral.
- Revisar logs de autenticación semanalmente, no solo tras un incidente.
- No usar `crontab -r` sin respaldo; exportar con `crontab -l > archivo`.
- Scripts con `set -euo pipefail`, rutas absolutas y logs.
- Rotar y retener logs según política; no borrar evidencia de un incidente.
- Documentar cada regla de firewall y cada automatización.
- Mantener el servidor actualizado y verificar `reboot-required`.

## 10. Errores que debe evitar un profesional

- Deshabilitar la autenticación por contraseña antes de probar la clave.
- Reiniciar sshd en lugar de recargarlo y perder la sesión sin consola.
- Abrir `ufw allow 22` a todo Internet "para probar".
- Usar `ufw reset` por SSH sin regla previa.
- Programar cron sin redirección y creer que no se ejecutó.
- Escribir scripts que dependen del directorio actual.
- Guardar contraseñas o claves privadas dentro del repositorio.
- Borrar `/var/log/auth.log` para "liberar espacio" en un equipo comprometido.
- Ignorar el aviso de host key cambiada y aceptar sin verificar.

## 11. Ejemplo práctico guiado

**Objetivo**: habilitar acceso por clave, endurecer SSH y activar UFW sin perder la sesión.

```bash
# 1. Desde el cliente, generar clave y copiarla
ssh-keygen -t ed25519 -a 100 -C "msalas@andes.local"
ssh-copy-id -i ~/.ssh/id_ed25519.pub msalas@192.168.10.50

# 2. Probar autenticación solo con clave
ssh -o PreferredAuthentications=publickey msalas@192.168.10.50 'whoami; id'

# 3. En el servidor, crear drop-in de endurecimiento
sudoedit /etc/ssh/sshd_config.d/99-hardening.conf
# PermitRootLogin no
# PasswordAuthentication no
# KbdInteractiveAuthentication no
# PubkeyAuthentication yes
# MaxAuthTries 3
# AllowUsers msalas

# 4. Validar y recargar
sudo sshd -t
sudo sshd -T | grep -E 'permitrootlogin|passwordauthentication|maxauthtries'
sudo systemctl reload ssh

# 5. Configurar UFW
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw limit from 192.168.10.0/24 to any port 22 proto tcp
sudo ufw allow 443/tcp comment 'HTTPS'
sudo ufw enable
sudo ufw status verbose

# 6. Verificar desde otra terminal antes de cerrar la sesión actual
ssh msalas@192.168.10.50 'sudo ufw status; systemctl is-active ssh'
```

**Resultado esperado**: la nueva sesión entra sin contraseña, `sshd -T` muestra los valores endurecidos, UFW está activo con SSH restringido a la red de gestión y HTTPS permitido.

**Plan de reversión**: desde consola, `sudo rm /etc/ssh/sshd_config.d/99-hardening.conf && sudo systemctl reload ssh` y `sudo ufw disable`. Se documenta el cambio y la causa.

## 12. Preguntas de repaso

1. ¿Por qué la autenticación por clave es preferible a la contraseña?
2. ¿Qué permisos debe tener `~/.ssh` y `authorized_keys`?
3. ¿Qué hace `sshd -t` y en qué se diferencia de `sshd -T`?
4. ¿Por qué se recarga sshd en lugar de reiniciarlo?
5. ¿Cuál es la política UFW recomendada para un servidor interno?
6. ¿Qué significa que la primera regla UFW coincidente gana?
7. ¿Cómo se consulta el journal del arranque anterior?
8. ¿Por qué un script funciona manualmente pero falla en cron?
9. ¿Qué hace `set -euo pipefail`?
10. ¿Qué evidencia se recopila ante intentos SSH sospechosos?

## Referencias

- [OpenSSH manual pages](https://www.openssh.com/manual.html) — Documentación oficial. Consultado: 2026-12-11.
- [Ubuntu Server: OpenSSH](https://ubuntu.com/server/docs/service-openssh) — Documentación oficial. Consultado: 2026-12-11.
- [Ubuntu UFW documentation](https://help.ubuntu.com/community/UFW) — Documentación oficial de Ubuntu. Consultado: 2026-12-11.
- [systemd journalctl manual](https://www.freedesktop.org/software/systemd/man/latest/journalctl.html) — Documentación oficial. Consultado: 2026-12-11.
- [crontab(5) manual](https://man7.org/linux/man-pages/man5/crontab.5.html) — Documentación oficial. Consultado: 2026-12-11.
- [GNU Bash Reference Manual](https://www.gnu.org/software/bash/manual/) — Documentación oficial. Consultado: 2026-12-11.
- [ShellCheck](https://www.shellcheck.net/) — Herramienta oficial de análisis de scripts. Consultado: 2026-12-11.
- [Debian Administrator's Handbook](https://debian-handbook.info/browse/stable/) — Documentación oficial. Consultado: 2026-12-11.
