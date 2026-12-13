# Lección 02 — Usuarios, permisos, procesos y servicios

## Introducción

En Linux todo archivo tiene dueño y todo proceso corre con la identidad de un usuario. Comprender esa relación es la base de la seguridad operativa: un permiso mal asignado expone datos, y un servicio mal aislado puede ejecutarse con más privilegios de los necesarios. Esta lección cubre el ciclo de vida de usuarios y grupos, el modelo de permisos, la administración de procesos y el control de servicios con systemd.

En Andes Soluciones S.A.C. se crean cuentas nominales para cada trabajador, se agrupan por área y se asignan permisos a carpetas compartidas por grupo, nunca por usuario individual. Cuando un usuario cambia de área, se modifica su membresía y se revisa el acceso; no se reutiliza su cuenta para otra persona.

## Objetivos de aprendizaje

- Crear, modificar, bloquear y eliminar usuarios y grupos con comandos oficiales.
- Interpretar los archivos `/etc/passwd`, `/etc/shadow` y `/etc/group`.
- Aplicar permisos con notación octal y simbólica, y calcular el efecto de `umask`.
- Asignar propietario y grupo, y usar ACL cuando el modelo clásico no alcanza.
- Identificar procesos, estados, consumo y señales para detenerlos de forma segura.
- Administrar servicios con systemd, incluidos unidades propias y drop-ins.
- Diagnosticar un servicio caído con `systemctl` y `journalctl`.

## 1. Modelo de identidad

Linux identifica a los usuarios por un número (UID) y a los grupos por un número (GID). Los nombres son una comodidad para las personas; el kernel trabaja con números. Cada proceso tiene un UID real, un UID efectivo y un GID efectivo. El UID efectivo determina qué permisos se aplican.

| Rango de UID | Uso habitual |
|---|---|
| `0` | root, superusuario sin restricciones |
| `1–999` | cuentas de sistema y servicios (en Ubuntu/Debian) |
| `1000+` | cuentas humanas, asignadas por el instalador |

Las cuentas de servicio no deben tener shell interactiva ni contraseña válida. Se crean con `/usr/sbin/nologin` como shell y se usan solo para ejecutar un demonio.

### Archivos de identidad

| Archivo | Contenido | Campos |
|---|---|---|
| `/etc/passwd` | Cuentas visibles para el sistema | usuario:contraseña(x):UID:GID:comentario:home:shell |
| `/etc/shadow` | Hashes y política de contraseñas | usuario:hash:último cambio:min:max:aviso:inactivo:expiración |
| `/etc/group` | Grupos y miembros secundarios | grupo:contraseña(x):GID:miembros |
| `/etc/gshadow` | Administración de grupos | grupo:hash:administradores:miembros |
| `/etc/login.defs` | Valores por defecto de cuentas | Rangos UID, expiración, umask |
| `/etc/default/useradd` | Valores por defecto de `useradd` | Shell, home, grupo |

Solo root puede leer `/etc/shadow`. Un hash no se revierte: si se compromete, la contraseña se cambia y se revocan sesiones y claves.

## 2. Gestión de usuarios

| Tarea | Comando | Observación |
|---|---|---|
| Crear usuario interactivo | `sudo adduser msalas` | Crea home, grupo primario y solicita contraseña |
| Crear usuario no interactivo | `sudo useradd -m -s /bin/bash -G ventas msalas` | No asigna contraseña; usar `passwd` después |
| Crear cuenta de servicio | `sudo useradd -r -s /usr/sbin/nologin appsvc` | Sin home ni login interactivo |
| Asignar contraseña | `sudo passwd msalas` | Pide dos veces la nueva contraseña |
| Bloquear cuenta | `sudo usermod -L msalas` | Antepone `!` al hash en shadow |
| Desbloquear cuenta | `sudo usermod -U msalas` | No reemplaza una contraseña vencida |
| Agregar a grupo | `sudo usermod -aG ventas msalas` | `-a` evita borrar otros grupos |
| Quitar de grupo | `sudo gpasswd -d msalas ventas` | Se valida con `groups msalas` |
| Cambiar shell | `sudo usermod -s /bin/bash msalas` | Verificar que la shell exista |
| Cambiar home | `sudo usermod -d /srv/home/msalas -m msalas` | `-m` mueve el contenido |
| Eliminar usuario | `sudo userdel -r msalas` | `-r` elimina home y correo |
| Listar sesiones | `who`, `w`, `last` | `last` lee `/var/log/wtmp` |

`adduser` es un script de Debian/Ubuntu que crea el home, copia `/etc/skel`, asigna grupo y contraseña. `useradd` es la herramienta de bajo nivel y no crea home salvo que se indique `-m`. En documentación y automatización se encuentra `useradd`; en operación diaria, `adduser` reduce errores.

### Política de contraseñas y expiración

```bash
sudo chage -l msalas                 # Ver política y fechas
sudo chage -M 90 -W 7 msalas         # Máximo 90 días, aviso 7 días antes
sudo chage -d 0 msalas               # Forzar cambio en el próximo inicio
sudo chage -E 2027-12-31 msalas      # Fecha de expiración de la cuenta
```

La política debe alinearse con la norma de la empresa. NIST SP 800-63B recomienda priorizar longitud, bloqueo por intentos y verificación contra listas de contraseñas comprometidas, en lugar de rotaciones periódicas obligatorias sin evidencia de compromiso. Para cuentas privilegiadas se exige MFA y contraseña administrada.

### Grupos

```bash
sudo groupadd ventas
sudo groupadd -g 1500 auditoria
sudo gpasswd -a msalas ventas
getent group ventas
id msalas
```

El grupo primario se define en `/etc/passwd`; los grupos secundarios en `/etc/group`. `id` muestra UID, GID y membresías. Los cambios de grupo se aplican a nuevas sesiones: el usuario debe cerrar y volver a iniciar sesión para que el proceso herede el nuevo GID.

### sudo y mínimo privilegio

`sudo` permite ejecutar un comando como otro usuario según reglas en `/etc/sudoers` y `/etc/sudoers.d/`. Se edita con `visudo`, que valida sintaxis antes de guardar. Nunca se edita con un editor común.

```bash
sudo visudo -f /etc/sudoers.d/ventas-soporte
# Contenido: %ventas-soporte ALL=(ALL:ALL) ALL
sudo -l                              # Ver privilegios del usuario actual
sudo -u postgres psql                # Ejecutar como otro usuario
```

Una regla más segura limita comandos y argumentos:

```text
%helpdesk ALL=(root) /usr/bin/systemctl restart nginx, /usr/bin/systemctl status nginx
```

Esta regla permite reiniciar y consultar nginx sin acceso total. Cualquier regla debe justificarse en el ticket y revisarse periódicamente. Los permisos `NOPASSWD` se reservan para automatizaciones controladas, nunca para cuentas humanas genéricas.

## 3. Permisos y propietarios

### Modelo clásico

Cada archivo tiene un propietario (UID), un grupo (GID) y tres conjuntos de permisos: usuario, grupo y otros. Los permisos se leen de izquierda a derecha en `ls -l`.

| Valor | Símbolo | Archivo | Directorio |
|---|---|---|---|
| `4` | `r` | Leer contenido | Listar nombres |
| `2` | `w` | Modificar contenido | Crear, borrar y renombrar entradas |
| `1` | `x` | Ejecutar | Entrar y atravesar |
| `0` | `-` | Sin permiso | Sin permiso |

| Octal | Símbolo | Uso típico |
|---|---|---|
| `644` | `rw-r--r--` | Archivo de configuración legible por todos, editable por dueño |
| `640` | `rw-r-----` | Archivo con datos internos, legible por grupo |
| `600` | `rw-------` | Clave privada o archivo personal |
| `755` | `rwxr-xr-x` | Directorio público o script ejecutable |
| `750` | `rwxr-x---` | Directorio compartido solo por grupo |
| `700` | `rwx------` | Directorio privado del usuario |
| `775` | `rwxrwxr-x` | Carpeta colaborativa con escritura de grupo |
| `770` | `rwxrwx---` | Carpeta de área, sin acceso de otros |
| `777` | `rwxrwxrwx` | Inseguro; no debe usarse en producción |

En un directorio, `w` sin `x` permite crear nombres pero no acceder a los archivos; `r` sin `x` permite ver nombres pero no leer metadatos. El permiso `x` es necesario para atravesar cada nivel de la ruta.

### chmod

```bash
chmod 640 informe.txt                 # Octal
chmod u+rw,g+r,o-rwx informe.txt      # Simbólico
chmod -R g+rX /srv/ventas             # X solo en directorios y ejecutables
chmod 2770 /srv/ventas                # setgid para heredar grupo
chmod 1777 /srv/compartido            # sticky: solo el dueño borra
```

La `X` mayúscula agrega ejecución solo si el archivo ya es ejecutable o si es un directorio. Es la forma correcta de aplicar permisos recursivos sin convertir documentos en ejecutables.

### chown y chgrp

```bash
sudo chown msalas informe.txt
sudo chown msalas:ventas informe.txt
sudo chown -R :ventas /srv/ventas
sudo chgrp auditoria reporte.pdf
sudo chown --reference=/srv/ventas /srv/ventas2
```

`chown` con `-R` recorre todo el árbol. Antes de usarlo se confirma la ruta con `pwd` y `ls -ld`; un `-R` en el directorio equivocado puede romper un servicio.

### umask

`umask` define los permisos que se restan a los valores base de creación: `666` para archivos y `777` para directorios. Una máscara `022` produce archivos `644` y directorios `755`; `027` produce `640` y `750`; `077` produce `600` y `700`.

```bash
umask                                # Ver máscara actual
umask 027                            # Cambiar solo la sesión
```

Para persistirla se ajusta en `/etc/profile`, `/etc/login.defs` o el perfil del servicio. En servidores con datos sensibles se usa `027` como mínimo.

### Bits especiales

| Bit | Octal | Efecto | Riesgo |
|---|---|---|---|
| setuid | `4000` | Ejecuta con UID del dueño | Escalada si el binario es modificable |
| setgid | `2000` | Archivo: GID del dueño; directorio: hereda grupo | Herencia de grupo incorrecta |
| sticky | `1000` | Solo dueño o root borra en directorio | Bajo, es el comportamiento esperado en `/tmp` |

```bash
find / -xdev -type f -perm -4000 -ls 2>/dev/null   # Auditoría de setuid
```

Un binario setuid de root debe pertenecer a root, ser de solo lectura para el resto y provenir de un paquete firmado. Si aparece uno desconocido, se investiga antes de eliminarlo.

### ACL

Las ACL (Access Control Lists, listas de control de acceso) permiten permisos por usuario o grupo adicional sin cambiar el propietario.

```bash
sudo setfacl -m u:jperez:rx /srv/ventas
sudo setfacl -m g:auditoria:r /srv/ventas/reportes
sudo setfacl -R -m g:auditoria:rX /srv/ventas/reportes
sudo getfacl /srv/ventas
sudo setfacl -b /srv/ventas          # Elimina ACL extendidas
```

`ls -l` muestra un `+` al final de los permisos cuando hay ACL. La máscara ACL limita el máximo efectivo de las entradas extendidas y se ajusta con `setfacl -m m::rx`.

## 4. Procesos

Un proceso es un programa en ejecución con PID, PPID, estado, memoria, CPU y descriptores. Los estados más comunes son `R` ejecutando, `S` durmiendo, `D` esperando I/O, `Z` zombi, `T` detenido e `I` inactivo del kernel.

| Comando | Uso | Salida relevante |
|---|---|---|
| `ps aux` | Todos los procesos con usuario y CPU | PID, %CPU, %MEM, STAT, COMMAND |
| `ps -ef` | Formato System V con PPID | UID, PID, PPID, C, STIME, TTY, TIME, CMD |
| `ps -eo pid,ppid,user,stat,etime,cmd` | Columnas personalizadas | Estado y tiempo transcurrido |
| `pgrep -a nginx` | Busca por nombre | PID y línea de comando |
| `pidof nginx` | PIDs exactos por nombre | Lista de PIDs |
| `top` | Monitor interactivo | Carga, memoria, procesos |
| `htop` | Monitor mejorado (paquete aparte) | Árbol, filtros, señales |
| `free -h` | Memoria y swap | total, used, free, available |
| `uptime` | Carga promedio | 1, 5 y 15 minutos |

En `top`, `P` ordena por CPU, `M` por memoria, `k` envía señal, `r` cambia prioridad y `q` sale. La carga promedio (load average) se interpreta respecto al número de CPU: 4.0 en un equipo de 4 núcleos está saturado; en uno de 16 puede ser normal.

### Señales

| Señal | Número | Efecto |
|---|---|---|
| `SIGHUP` | 1 | Recarga configuración o cierra terminal |
| `SIGINT` | 2 | Interrupción desde teclado (`Ctrl+C`) |
| `SIGTERM` | 15 | Terminación ordenada, permitida de capturar |
| `SIGKILL` | 9 | Terminación forzada, no capturable |
| `SIGSTOP` | 19 | Detiene el proceso |
| `SIGCONT` | 18 | Reanuda el proceso |

```bash
kill -TERM 4242          # Primero siempre SIGTERM
kill -HUP 4242           # Recargar si el servicio lo soporta
kill -KILL 4242          # Último recurso, sin limpieza
pkill -TERM -f "php-fpm" # Por patrón de línea de comando
killall nginx            # Por nombre exacto
kill -l                  # Lista de señales
```

`kill -9` no permite guardar estado ni cerrar archivos; puede dejar locks y datos corruptos. Se usa solo cuando el proceso no responde a `SIGTERM` y se documenta la causa.

### Prioridad y trabajos

```bash
nice -n 10 tar -czf /srv/backup.tar.gz /srv/datos   # Menos prioridad
renice -n 5 -p 4242                                 # Ajusta proceso existente
comando &                                            # Envía a segundo plano
jobs                                                 # Lista trabajos
fg %1                                                # Trae al frente
bg %1                                                # Reanuda en segundo plano
nohup comando > salida.log 2>&1 &                    # Sobrevive al cierre de sesión
```

Los valores de `nice` van de `-20` (máxima prioridad) a `19` (mínima). Solo root puede asignar valores negativos.

## 5. systemd y servicios

systemd es el sistema de inicio y el gestor de servicios. Arranca unidades según dependencias, las supervisa y registra eventos en journald. Una unidad es un archivo declarativo con secciones `[Unit]`, `[Service]` e `[Install]`.

| Tipo de unidad | Extensión | Función |
|---|---|---|
| Servicio | `.service` | Proceso supervisado |
| Socket | `.socket` | Activación por conexión |
| Timer | `.timer` | Tarea programada alternativa a cron |
| Montaje | `.mount` | Punto de montaje |
| Target | `.target` | Agrupación y estado de arranque |
| Path | `.path` | Activación por cambios en archivos |

Ubicaciones: `/lib/systemd/system/` para paquetes, `/etc/systemd/system/` para administración y `/run/systemd/system/` para runtime. Nunca se edita directamente un archivo de `/lib`; se usa `systemctl edit` para crear un drop-in en `/etc`.

### Comandos esenciales

```bash
systemctl status nginx
systemctl start nginx
systemctl stop nginx
systemctl restart nginx
systemctl reload nginx
systemctl enable nginx
systemctl disable nginx
systemctl mask cups
systemctl unmask cups
systemctl is-enabled nginx
systemctl is-active nginx
systemctl list-units --type=service --state=running
systemctl list-unit-files --state=enabled
systemctl --failed
systemctl cat nginx
systemctl show -p MainPID -p ActiveState nginx
systemctl daemon-reload
journalctl -u nginx --since today
```

`restart` detiene y arranca; `reload` aplica configuración sin cortar el servicio si la unidad lo soporta. `enable` crea enlaces para el arranque; `mask` impide que la unidad se inicie incluso por dependencia. `daemon-reload` es obligatorio después de crear o modificar una unidad.

### Unidad propia

```ini
# /etc/systemd/system/saludo.service
[Unit]
Description=Servicio de saludo de ejemplo
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=appsvc
Group=appsvc
WorkingDirectory=/opt/saludo
ExecStart=/usr/bin/bash /opt/saludo/saludo.sh
Restart=on-failure
RestartSec=5
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
```

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now saludo.service
systemctl status saludo.service
journalctl -u saludo.service -n 20 --no-pager
```

El usuario `appsvc` debe existir y tener permisos solo sobre `/opt/saludo`. `Restart=on-failure` reinicia el servicio si termina con error, pero no corrige la causa; se revisa el log.

### Targets

| Target | Uso |
|---|---|
| `multi-user.target` | Servidor sin entorno gráfico |
| `graphical.target` | Escritorio con interfaz |
| `rescue.target` | Modo de rescate con servicios mínimos |
| `emergency.target` | Shell de emergencia, solo root |

```bash
systemctl get-default
sudo systemctl set-default multi-user.target
systemd-analyze blame
systemd-analyze critical-chain
```

## 6. Caso de uso empresarial

**Situación**: María Salas reporta que no puede acceder a la carpeta compartida `/srv/ventas` después de cambiar de área.

**Diagnóstico**:

1. Confirmar identidad y grupos: `id msalas` y `groups msalas`.
2. Revisar la carpeta: `ls -ld /srv/ventas` y `namei -l /srv/ventas`.
3. Revisar ACL: `getfacl /srv/ventas`.
4. Verificar el servicio que publica la carpeta: `systemctl status smbd` o `systemctl status nginx`.
5. Revisar el log del servicio: `journalctl -u smbd --since "1 hour ago"`.
6. Confirmar que la sesión del usuario se renovó después del cambio de grupo.

**Hipótesis comunes**: falta de membresía, permiso de grupo sin `x`, ACL denegatoria, servicio caído, sesión antigua con GID previo.

**Solución**: agregar al grupo correcto, ajustar permisos `2770`, renovar sesión y probar con `sudo -u msalas test -r /srv/ventas/archivo.txt`.

**Verificación**: el usuario lista, lee y escribe según su rol; el cambio queda en el ticket.

## 7. Diagnóstico de problemas

| Síntoma | Comprobación | Causa probable | Acción |
|---|---|---|---|
| `Permission denied` en carpeta | `namei -l /ruta` | Falta `x` en un nivel | Corregir permisos del padre |
| Usuario no ve grupo nuevo | `id usuario` | Sesión antigua | Cerrar y abrir sesión |
| Servicio no inicia | `systemctl status`, `journalctl -xeu` | Configuración o permisos | Leer error real y corregir |
| Servicio se reinicia en bucle | `journalctl -u servicio -f` | Falla de ejecución | Validar `ExecStart` y variables |
| Proceso consume 100 % CPU | `top`, `ps -eo pcpu,pid,cmd` | Bucle o tarea pesada | Analizar, priorizar o detener |
| Memoria agotada | `free -h`, `ps aux --sort=-%mem` | Fuga o exceso | Reiniciar servicio, ajustar límites |
| No se puede eliminar archivo en `/tmp` | `ls -ld /tmp` | Sticky bit | Borrar como dueño o root |
| Unidad no encontrada | `systemctl list-unit-files` | Archivo mal ubicado | Colocar en `/etc/systemd/system` y recargar |

## 8. Buenas prácticas y seguridad

- Una cuenta por persona; prohibido compartir credenciales.
- Cuentas de servicio sin shell y sin contraseña válida.
- Grupos por función, no por persona.
- `sudo` por comando y con registro; root directo solo en consola de emergencia.
- Revisar membresías trimestralmente y al cambiar de puesto.
- Permisos `640`/`750` para datos internos; `600`/`700` para información sensible.
- Nunca `chmod 777`; usar grupo, ACL o un servicio que medie el acceso.
- Auditar binarios setuid y archivos con ACL inesperadas.
- Toda unidad propia debe declarar `User`, `Group` y `Restart`.
- Antes de `kill -9`, intentar `SIGTERM` y revisar el log.

## 9. Errores que debe evitar un profesional

- Usar `usermod -G` sin `-a` y eliminar al usuario de sus otros grupos.
- Crear usuarios con UID manual dentro del rango de sistema.
- Editar `/etc/sudoers` sin `visudo` y dejar el sistema sin sudo.
- Aplicar `chown -R` a un directorio de sistema sin revisar la ruta.
- Dar `x` a un archivo de datos por confundir permisos de archivo y directorio.
- Ejecutar `kill -9` a un motor de base de datos en producción.
- Crear unidades en `/lib/systemd/system` que se pierden en la actualización.
- Reiniciar el servidor para "arreglar" un servicio sin leer el journal.

## 10. Ejemplo práctico guiado

**Objetivo**: crear el grupo `ventas`, dos usuarios, una carpeta compartida con herencia de grupo y una ACL de lectura para auditoría.

```bash
# 1. Crear grupo y usuarios
sudo groupadd ventas
sudo adduser --ingroup ventas msalas
sudo adduser --ingroup ventas jperez

# 2. Crear carpeta y asignar propietario/grupo
sudo mkdir -p /srv/ventas
sudo chown root:ventas /srv/ventas
sudo chmod 2770 /srv/ventas

# 3. Verificar herencia de grupo
sudo -u msalas touch /srv/ventas/prueba-msalas.txt
ls -l /srv/ventas/prueba-msalas.txt

# 4. ACL de solo lectura para auditoría
sudo groupadd auditoria
sudo setfacl -m g:auditoria:rX /srv/ventas
sudo getfacl /srv/ventas

# 5. Probar acceso y denegación
sudo -u msalas test -w /srv/ventas && echo "msalas escribe"
sudo -u jperez test -w /srv/ventas && echo "jperez escribe"
```

**Resultado esperado**: la carpeta es `drwxrws--- root ventas`, los archivos nuevos heredan el grupo `ventas` y la ACL muestra `group:auditoria:r-x`.

**Verificación**: `namei -l /srv/ventas`, `getfacl` y pruebas con `sudo -u`. Si un usuario no está en `ventas`, debe recibir `Permission denied`.

## 11. Preguntas de repaso

1. ¿Qué diferencia hay entre UID real y UID efectivo?
2. ¿Por qué `usermod -aG` es obligatorio al agregar un grupo secundario?
3. ¿Qué representa cada campo de `/etc/passwd`?
4. ¿Cómo se calcula el permiso final de un archivo con `umask 027`?
5. ¿Qué hace el bit setgid en un directorio?
6. ¿Cuándo se usa una ACL en lugar de cambiar el grupo propietario?
7. ¿Qué diferencia hay entre `SIGTERM` y `SIGKILL`?
8. ¿Por qué `systemctl reload` es preferible a `restart`?
9. ¿Dónde se coloca una unidad creada por el administrador?
10. ¿Qué comando muestra el error detallado de un servicio que no inicia?

## Referencias

- [Ubuntu Server documentation](https://ubuntu.com/server/docs) — Documentación oficial. Consultado: 2026-12-11.
- [Ubuntu Server: user management](https://ubuntu.com/server/docs/user-management) — Documentación oficial. Consultado: 2026-12-11.
- [systemd manual pages](https://www.freedesktop.org/software/systemd/man/latest/) — Documentación oficial. Consultado: 2026-12-11.
- [Debian Administrator's Handbook](https://debian-handbook.info/browse/stable/) — Documentación oficial. Consultado: 2026-12-11.
- [GNU Coreutils manual](https://www.gnu.org/software/coreutils/manual/) — Documentación oficial. Consultado: 2026-12-11.
- [NIST SP 800-63B: Digital Identity Guidelines](https://pages.nist.gov/800-63-4/sp800-63b.html) — Documentación oficial. Consultado: 2026-12-11.
- [Linux man-pages: proc(5)](https://man7.org/linux/man-pages/man5/proc.5.html) — Documentación oficial. Consultado: 2026-12-11.
