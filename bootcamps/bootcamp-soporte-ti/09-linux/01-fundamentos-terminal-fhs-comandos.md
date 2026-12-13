# Lección 01 — Fundamentos de Linux, terminal, FHS y comandos

## Introducción

Esta lección establece el lenguaje mínimo para operar Linux: qué es el sistema, cómo se organiza el árbol de directorios y cómo se ejecutan comandos sin depender de una interfaz gráfica. El objetivo no es memorizar una lista, sino entender por qué un comando produce un resultado y cómo verificar el efecto antes de continuar.

En Andes Soluciones S.A.C., el servidor de archivos de la sede principal ejecuta Ubuntu Server 24.04 LTS y no tiene entorno gráfico. Todo el soporte se realiza por terminal o SSH. Un técnico que confunde una ruta relativa con una absoluta, o que copia archivos sin preservar permisos, puede afectar datos de 80 usuarios en minutos.

## Objetivos de aprendizaje

- Describir la arquitectura de Linux y la función del kernel, la shell y systemd.
- Comparar Ubuntu Server, Debian y Linux Mint según su uso empresarial.
- Interpretar el FHS y ubicar configuraciones, logs, binarios y datos.
- Navegar el sistema de archivos con rutas absolutas y relativas.
- Crear, copiar, mover, renombrar, enlazar y eliminar archivos con verificación previa.
- Buscar archivos por nombre, tamaño, fecha y contenido.
- Comprimir y extraer archivos con `tar` y verificar su integridad.
- Leer documentación local con `man`, `--help` y `apropos`.

## 1. Qué es Linux

Linux es un kernel de código abierto, monolítico y modular, creado por Linus Torvalds en 1991 y publicado bajo la licencia GPL (GNU General Public License, licencia pública general de GNU). El kernel administra CPU, memoria, procesos, dispositivos y llamadas al sistema. Por sí solo no ofrece comandos ni entorno: se combina con utilidades del proyecto GNU, una shell, librerías y un gestor de paquetes para formar una distribución.

Una distribución Linux es un conjunto integrado de kernel, userland, repositorios, instalador y política de soporte. La misma orden `apt install nginx` puede comportarse distinto según la versión de la distribución porque los repositorios y las versiones de paquetes cambian.

### Distribuciones de referencia

| Distribución | Versión de referencia | Enfoque | Uso típico en Andes Soluciones |
|---|---|---|---|
| Ubuntu Server | 24.04 LTS | Servidores, soporte empresarial, ciclos de 5 años | Servidor de archivos, nginx, base de datos de pruebas |
| Debian | 12 (bookworm) y 13 (trixie) | Estabilidad, software libre, comunidad | Servidores internos de bajo mantenimiento |
| Linux Mint | 22 | Escritorio amigable basado en Ubuntu | Estaciones de trabajo del área técnica |

LTS (Long Term Support, soporte a largo plazo) significa que la versión recibe actualizaciones de seguridad durante un periodo definido. Ubuntu 24.04 LTS tiene soporte estándar de cinco años; Debian combina soporte de la comunidad con LTS extendido. Linux Mint 22 se basa en Ubuntu 24.04 y sigue su ciclo.

## 2. Arquitectura de Linux

```mermaid
flowchart TB
  subgraph Usuario
    A[Aplicaciones: nginx, bash, ssh]
    B[Shell Bash]
    C[Utilidades GNU: ls, cp, grep]
  end
  subgraph Nucleo
    D[Kernel Linux]
    E[Controladores de dispositivo]
    F[Gestión de memoria y procesos]
  end
  subgraph Hardware
    G[CPU]
    H[RAM]
    I[Discos]
    J[NIC]
  end
  A --> B
  B --> C
  C --> D
  A --> D
  D --> E
  D --> F
  E --> G
  E --> H
  E --> I
  E --> J
  K[systemd PID 1] --> A
  L[journald] --> D
```

Componentes clave:

- **Kernel**: recibe llamadas al sistema, planifica procesos, asigna memoria y habla con el hardware mediante controladores.
- **Shell**: interpreta líneas de comando, expande variables, redirecciones y comodines, y ejecuta programas.
- **Userland**: utilidades como `ls`, `cp`, `grep`, `tar` y `systemctl`.
- **systemd**: primer proceso del espacio de usuario (PID 1); arranca unidades y supervisa servicios.
- **journald**: recolecta logs del kernel, servicios y aplicaciones.
- **Sistema de archivos**: organiza datos en inodos y bloques; ext4 es el estándar en Ubuntu Server.

### Cómo se ejecuta un comando

1. La shell lee la línea y aplica expansión de variables, comodines y alias.
2. Busca el ejecutable en el `PATH` si no es una ruta absoluta o relativa.
3. El kernel crea un proceso hijo con `fork` y carga el programa con `exec`.
4. El proceso hereda descriptores de archivo, usuario y entorno.
5. La shell espera el código de salida: `0` significa éxito; distinto de `0`, error.
6. El código queda en `$?`, consultable con `echo $?`.

## 3. Terminal y shell

La terminal es el emulador que muestra texto; la shell es el programa que interpreta los comandos. En Ubuntu Server, el usuario operativo usa Bash por defecto. El prompt típico `usuario@SRV-LNX01:~$` indica usuario, host, directorio actual y que se trabaja sin privilegios. El símbolo `#` indica root.

| Elemento | Significado | Ejemplo |
|---|---|---|
| `~` | Directorio personal del usuario | `cd ~` |
| `.` | Directorio actual | `./script.sh` |
| `..` | Directorio padre | `cd ..` |
| `-` | Directorio anterior | `cd -` |
| `/` | Raíz del sistema | `cd /` |
| `$` | Prompt de usuario sin privilegios | `usuario@host:~$` |
| `#` | Prompt de root | `root@host:~#` |

Atajos útiles de Bash:

| Atajo | Acción |
|---|---|
| `Tab` | Completa comandos, rutas y nombres de archivo |
| `Ctrl+C` | Interrumpe el proceso en primer plano |
| `Ctrl+D` | Envía fin de archivo; cierra la shell |
| `Ctrl+L` | Limpia la pantalla |
| `Ctrl+R` | Busca en el historial de comandos |
| `Ctrl+A` / `Ctrl+E` | Inicio / final de la línea |
| `Ctrl+U` / `Ctrl+K` | Borra desde el cursor al inicio / al final |
| `history` | Lista comandos previos con número |
| `!!` | Repite el último comando |
| `alias ll='ls -alF'` | Crea un alias temporal en la sesión |

Los alias y variables definidos en la terminal desaparecen al cerrar la sesión. Para persistirlos se edita `~/.bashrc` y se recarga con `source ~/.bashrc`.

## 4. FHS: estructura de directorios

El FHS define qué debe contener cada directorio para que scripts, paquetes y administradores encuentren las cosas en el mismo lugar. En distribuciones modernas, `/bin`, `/sbin` y `/lib` son enlaces simbólicos a `/usr/bin`, `/usr/sbin` y `/usr/lib` por el esquema *usrmerge*.

| Directorio | Contenido | Ejemplo real |
|---|---|---|
| `/` | Raíz del árbol | Punto de partida |
| `/bin` | Binarios esenciales accesibles para todos | `ls`, `cp`, `bash` |
| `/sbin` | Binarios de administración | `fdisk`, `mkfs` |
| `/boot` | Kernel, initramfs y configuración de arranque | `vmlinuz-6.8.0`, `grub/` |
| `/etc` | Configuración del sistema y servicios | `/etc/ssh/sshd_config`, `/etc/fstab` |
| `/home` | Directorios personales | `/home/msalas` |
| `/root` | Directorio personal de root | `/root/.ssh` |
| `/var` | Datos variables: logs, colas, bases de datos | `/var/log`, `/var/lib` |
| `/var/log` | Registros del sistema y aplicaciones | `auth.log`, `syslog` |
| `/tmp` | Archivos temporales; se limpia al reiniciar | Descargas temporales |
| `/usr` | Programas, librerías y documentación no esenciales | `/usr/bin`, `/usr/share/doc` |
| `/opt` | Software adicional de terceros | `/opt/monitoreo` |
| `/srv` | Datos servidos por el sistema | `/srv/datos`, `/srv/www` |
| `/mnt` | Puntos de montaje manuales temporales | `/mnt/usb` |
| `/media` | Montajes automáticos de medios extraíbles | `/media/usuario/USB` |
| `/dev` | Dispositivos representados como archivos | `/dev/sda`, `/dev/null` |
| `/proc` | Interfaz virtual al kernel y procesos | `/proc/cpuinfo` |
| `/sys` | Interfaz virtual a dispositivos y kernel | `/sys/class/net` |
| `/run` | Datos volátiles de la sesión actual | `/run/sshd` |
| `/lib` | Librerías compartidas esenciales | `libc.so.6` |

Regla práctica: la configuración se respalda en `/etc`, los datos en `/srv` o `/home`, los logs en `/var/log` y el software instalado manualmente en `/opt`. Nunca se guardan datos de negocio en `/tmp` ni se edita a mano un archivo dentro de `/usr`.

## 5. Rutas absolutas y relativas

Una ruta absoluta comienza en `/` y no depende del directorio actual: `/var/log/syslog`. Una ruta relativa parte del directorio actual: `logs/syslog` o `../etc/hosts`. Los comandos aceptan ambas, pero los scripts y las entradas de cron deben usar rutas absolutas para evitar fallos por contexto.

```bash
pwd                         # Muestra el directorio actual
cd /var/log                 # Ruta absoluta
cd ../log                   # Ruta relativa desde /var
cd ~                        # Directorio personal
cd -                        # Vuelve al directorio anterior
realpath ./syslog           # Convierte una ruta relativa en absoluta
```

## 6. Comandos fundamentales

### Navegación e inspección

| Comando | Función | Ejemplo |
|---|---|---|
| `pwd` | Muestra el directorio actual | `pwd` |
| `ls` | Lista contenido | `ls -lah /var/log` |
| `cd` | Cambia de directorio | `cd /etc/ssh` |
| `file` | Identifica el tipo real de archivo | `file backup.tar.gz` |
| `stat` | Muestra inodo, permisos y fechas | `stat /etc/passwd` |
| `tree` | Árbol de directorios (paquete `tree`) | `tree -L 2 /srv` |
| `du` | Uso de disco por directorio | `du -sh /var/log/*` |
| `df` | Espacio libre por sistema de archivos | `df -h` |
| `mount` | Lista o realiza montajes | `mount \| grep sda` |

Opciones frecuentes de `ls`:

| Opción | Efecto |
|---|---|
| `-l` | Formato largo con permisos, propietario, tamaño y fecha |
| `-a` | Incluye archivos ocultos que empiezan con punto |
| `-h` | Tamaños legibles (`K`, `M`, `G`) |
| `-t` | Ordena por fecha de modificación, más reciente primero |
| `-S` | Ordena por tamaño, mayor primero |
| `-i` | Muestra el número de inodo |
| `-d` | Muestra el directorio en sí, no su contenido |

La primera columna de `ls -l` tiene diez caracteres. El primero indica el tipo: `-` archivo regular, `d` directorio, `l` enlace simbólico, `c` dispositivo de caracteres, `b` dispositivo de bloques, `s` socket y `p` tubería nombrada. Los nueve restantes son permisos de propietario, grupo y otros.

### Gestión de archivos y directorios

| Comando | Función | Ejemplo seguro |
|---|---|---|
| `mkdir -p` | Crea directorios y padres intermedios | `mkdir -p /srv/datos/2026/enero` |
| `touch` | Crea archivo vacío o actualiza fecha | `touch informe.txt` |
| `cp -a` | Copia preservando permisos, fechas y enlaces | `cp -a /etc/ssh /root/backup-ssh` |
| `mv` | Mueve o renombra | `mv informe.txt /srv/datos/` |
| `rm -i` | Elimina con confirmación | `rm -i prueba.txt` |
| `rmdir` | Elimina directorio vacío | `rmdir carpeta-vacia` |
| `ln -s` | Crea enlace simbólico | `ln -s /srv/datos actual` |
| `ln` | Crea enlace duro | `ln archivo.txt copia-dura.txt` |
| `readlink -f` | Resuelve el destino de un enlace | `readlink -f actual` |
| `install -m 640` | Copia con permisos definidos | `install -m 640 origen.conf /etc/app/` |

Advertencia: `rm` no mueve archivos a una papelera. Un borrado por SSH es definitivo. Antes de ejecutar `rm -rf`, se verifica la ruta con `pwd`, se lista el contenido con `ls -la` y se comprueba que la variable usada no esté vacía. Nunca se ejecuta `rm -rf $DIR/` sin comillas y sin validar `DIR`.

### Enlaces duros y simbólicos

Un enlace duro es otro nombre para el mismo inodo: comparte contenido y no ocupa espacio adicional por el dato. No puede cruzar sistemas de archivos ni apuntar a directorios. Un enlace simbólico es un archivo especial que contiene una ruta; si el destino se elimina, el enlace queda roto.

```bash
ln /srv/datos/reporte.txt /srv/datos/reporte-hd.txt   # Enlace duro
ln -s /srv/datos /home/msalas/datos                   # Enlace simbólico
ls -li /srv/datos/reporte*.txt                        # Mismo inodo en el duro
```

### Lectura de archivos

| Comando | Uso | Detalle |
|---|---|---|
| `cat` | Muestra archivos pequeños | `cat /etc/hostname` |
| `less` | Pagina archivos grandes | `less /var/log/syslog` |
| `head` | Primeras líneas | `head -n 20 archivo.log` |
| `tail` | Últimas líneas | `tail -n 50 archivo.log` |
| `tail -f` | Sigue el crecimiento en vivo | `tail -f /var/log/auth.log` |
| `wc -l` | Cuenta líneas | `wc -l /etc/passwd` |
| `sort` | Ordena líneas | `sort -u nombres.txt` |
| `uniq -c` | Cuenta repetidos consecutivos | `sort ips.txt \| uniq -c` |
| `cut` | Extrae columnas | `cut -d: -f1 /etc/passwd` |
| `nl` | Numera líneas | `nl -ba script.sh` |

Navegación en `less`: `Espacio` avanza una página, `b` retrocede, `/texto` busca, `n` siguiente coincidencia, `g` inicio, `G` final, `q` sale. Para archivos que crecen, `tail -f` es preferible a reabrir el archivo.

### Búsqueda

```bash
find /var/log -type f -name "*.log" -mtime +7        # Logs con más de 7 días
find /srv -type f -size +100M                        # Archivos mayores a 100 MB
find /etc -type f -newermt "2026-12-01"              # Modificados desde una fecha
find / -xdev -type f -perm -4000 2>/dev/null         # Binarios con setuid
find /srv/datos -type d -name "2025" -prune -o -type f -print
find . -type f -name "*.conf" -exec grep -l "8080" {} \;
grep -RIn --exclude-dir=.git "192.168.10.50" /etc    # Busca contenido
grep -E "error|fail|denied" /var/log/syslog          # Patrón extendido
grep -v "^#" /etc/ssh/sshd_config                    # Omite comentarios
```

`find` recorre el sistema de archivos y evalúa predicados; `grep` busca dentro del contenido. Para nombres de archivo recién creados, `locate` es más rápido si la base `plocate` está actualizada con `sudo updatedb`.

### Compresión y empaquetado

`tar` agrupa archivos y opcionalmente los comprime. No elimina los originales.

```bash
tar -czf respaldo-etc-2026-12-11.tar.gz /etc          # Crear gzip
tar -tzf respaldo-etc-2026-12-11.tar.gz | head       # Listar sin extraer
tar -xzf respaldo-etc-2026-12-11.tar.gz -C /restore  # Extraer en destino
tar -cjf respaldo.tar.bz2 /srv/datos                 # bzip2
tar -cJf respaldo.tar.xz /srv/datos                  # xz
sha256sum respaldo-etc-2026-12-11.tar.gz             # Huella de integridad
```

| Opción | Significado |
|---|---|
| `-c` | Crear archivo |
| `-x` | Extraer |
| `-t` | Listar contenido |
| `-z` | Compresión gzip |
| `-j` | Compresión bzip2 |
| `-J` | Compresión xz |
| `-f` | Nombre del archivo (debe ir antes del nombre) |
| `-v` | Verbose, muestra progreso |
| `-C` | Cambia al directorio destino antes de operar |

Para verificar un respaldo no basta con que el comando termine sin error: se lista el contenido con `-t`, se compara el tamaño y se extrae una muestra en `/tmp` o `/restore`.

### Ayuda y documentación

```bash
man ls                 # Manual completo; q para salir
ls --help              # Resumen de opciones
apropos "copy files"   # Busca en descripciones de manuales
info coreutils         # Documentación GNU extendida
man 5 crontab          # Sección 5: formato de archivos
man 8 mount            # Sección 8: comandos de administración
```

Las secciones del manual importan: `1` comandos de usuario, `5` formatos de archivo, `8` administración. `man 5 passwd` explica el archivo; `man 1 passwd` explica el comando.

## 7. Caso de uso empresarial

**Situación**: el servidor de archivos `SRV-LNX01` reporta 96 % de uso en `/srv`. El servicio se degrada y los usuarios no pueden guardar documentos.

**Preguntas de diagnóstico**: ¿qué carpeta creció?, ¿desde cuándo?, ¿hay archivos temporales o respaldos antiguos?, ¿el crecimiento es legítimo o anómalo?

**Procedimiento**:

1. Confirmar el sistema de archivos afectado: `df -h`.
2. Identificar las carpetas más pesadas sin salir del sistema de archivos: `sudo du -xh --max-depth=1 /srv | sort -h`.
3. Descender en la carpeta mayor: `sudo du -xh --max-depth=1 /srv/datos | sort -h`.
4. Buscar archivos grandes: `sudo find /srv -xdev -type f -size +500M -printf "%s %p\n" | sort -n`.
5. Revisar antigüedad: `sudo find /srv/datos -type f -mtime +180 -printf "%TY-%Tm-%Td %p\n" | head`.
6. Informar al dueño del dato antes de borrar o mover. Mover a un volumen de respaldo, no eliminar.
7. Verificar después: `df -h /srv` y una escritura de prueba con `touch`.

**Verificación**: el uso baja, el servicio sigue activo y existe registro de qué se movió y con autorización de quién.

## 8. Diagnóstico de problemas

| Síntoma | Causa probable | Comprobación | Solución |
|---|---|---|---|
| `bash: comando: command not found` | Paquete no instalado o `PATH` incorrecto | `command -v comando`, `echo $PATH` | Instalar paquete o corregir ruta |
| `Permission denied` | Permisos o propietario incorrectos | `ls -l`, `namei -l /ruta` | Ajustar permisos con criterio |
| `No such file or directory` | Ruta mal escrita o enlace roto | `ls -l`, `readlink -f` | Corregir ruta o recrear enlace |
| `Is a directory` | Se pasó una carpeta a un comando de archivo | `file /ruta` | Usar `-r` o el comando adecuado |
| `Text file busy` | Binario en ejecución | `fuser /ruta` | Detener el servicio antes de reemplazar |
| `Disk quota exceeded` | Cuota de usuario agotada | `quota -s`, `df -h` | Liberar espacio o ampliar cuota |
| `Too many open files` | Límite de descriptores | `ulimit -n` | Ajustar límites del servicio |
| Comando tarda y no responde | Proceso bloqueado o I/O lento | `top`, `iostat`, `Ctrl+C` | Identificar proceso y esperar o interrumpir |

## 9. Buenas prácticas

- Leer la salida de cada comando y comprobar `$?` antes de encadenar pasos destructivos.
- Usar `-i` en `rm`, `cp` y `mv` cuando se opera manualmente sobre datos productivos.
- Citar variables: `"$DIR"` evita errores con espacios y globos.
- Preferir rutas absolutas en scripts y cron.
- Respaldar un archivo de configuración antes de editarlo: `sudo cp -a /etc/fstab /etc/fstab.bak-2026-12-11`.
- No ejecutar `chmod 777`; asignar grupo y permisos mínimos.
- No usar `sudo` para comandos que no lo requieren.
- Verificar un `tar` con `-t` antes de confiar en él.
- Documentar el comando exacto y el resultado en el ticket.

## 10. Errores que debe evitar un profesional

- Ejecutar `rm -rf` sobre una variable vacía o una ruta con espacio sin comillas.
- Trabajar como root de forma permanente en lugar de usar `sudo` por comando.
- Extraer un `tar` como root en el directorio actual sin revisar rutas internas.
- Copiar con `cp` sin `-a` y perder propietario, permisos o fechas.
- Confundir `df` (sistema de archivos) con `du` (directorios) al buscar espacio.
- Editar archivos de sistema con un editor que no preserve fin de línea o permisos.
- Ignorar que `/tmp` se limpia y usarlo para datos persistentes.
- Suponer que un enlace simbólico sigue funcionando si se mueve el destino.

## 11. Ejemplo práctico guiado

**Objetivo**: preparar una carpeta de evidencias para el ticket INC-2026-0412, comprimirla y verificar su integridad.

```bash
# 1. Crear estructura con rutas absolutas
sudo mkdir -p /srv/evidencias/INC-2026-0412/{logs,config,capturas}

# 2. Copiar logs preservando atributos
sudo cp -a /var/log/syslog /srv/evidencias/INC-2026-0412/logs/
sudo cp -a /var/log/auth.log /srv/evidencias/INC-2026-0412/logs/

# 3. Copiar configuración relevante
sudo cp -a /etc/ssh/sshd_config /srv/evidencias/INC-2026-0412/config/
sudo cp -a /etc/hosts /srv/evidencias/INC-2026-0412/config/

# 4. Registrar contexto del sistema
{
  date --iso-8601=seconds
  hostnamectl
  uptime
  df -h
  ip -brief address
} | sudo tee /srv/evidencias/INC-2026-0412/contexto.txt

# 5. Empaquetar y calcular huella
sudo tar -czf /srv/evidencias/INC-2026-0412.tar.gz -C /srv/evidencias INC-2026-0412
sha256sum /srv/evidencias/INC-2026-0412.tar.gz | sudo tee /srv/evidencias/INC-2026-0412.sha256

# 6. Verificar contenido y restauración de muestra
tar -tzf /srv/evidencias/INC-2026-0412.tar.gz | head
mkdir -p /tmp/verifica && tar -xzf /srv/evidencias/INC-2026-0412.tar.gz -C /tmp/verifica
diff -r /srv/evidencias/INC-2026-0412 /tmp/verifica/INC-2026-0412
```

**Resultado esperado**: el archivo `.tar.gz` existe, `sha256sum` devuelve una huella de 64 caracteres hexadecimales, el listado muestra las carpetas y `diff` no reporta diferencias.

**Verificación**: `stat` muestra tamaño y fecha; `gzip -t` valida la compresión; el hash se guarda junto al archivo y se registra en el ticket.

## 12. Preguntas de repaso

1. ¿Qué diferencia hay entre kernel, shell y distribución?
2. ¿Por qué `/bin` suele ser un enlace a `/usr/bin` en Ubuntu moderno?
3. ¿Cuándo conviene una ruta absoluta y cuándo una relativa?
4. ¿Qué diferencia existe entre un enlace duro y uno simbólico?
5. ¿Por qué `cp -a` es preferible a `cp` en una migración?
6. ¿Cómo se verifica que un respaldo `tar.gz` es legible?
7. ¿Qué indica un código de salida distinto de cero?
8. ¿Qué comando usaría para encontrar archivos mayores a 1 GB en `/srv`?
9. ¿Por qué no se deben guardar datos en `/tmp`?
10. ¿Qué revisa primero ante un `Permission denied`?

## Referencias

- [Ubuntu Server documentation](https://ubuntu.com/server/docs) — Documentación oficial. Consultado: 2026-12-11.
- [Filesystem Hierarchy Standard 3.0](https://refspecs.linuxfoundation.org/FHS_3.0/fhs-3.0.html) — Estándar oficial. Consultado: 2026-12-11.
- [GNU Coreutils manual](https://www.gnu.org/software/coreutils/manual/) — Documentación oficial. Consultado: 2026-12-11.
- [GNU Bash Reference Manual](https://www.gnu.org/software/bash/manual/) — Documentación oficial. Consultado: 2026-12-11.
- [Debian Administrator's Handbook](https://debian-handbook.info/browse/stable/) — Documentación oficial. Consultado: 2026-12-11.
- [Linux man-pages project](https://man7.org/linux/man-pages/) — Documentación oficial. Consultado: 2026-12-11.
- [Linux Mint documentation](https://linuxmint.com/documentation.php) — Documentación oficial. Consultado: 2026-12-11.
