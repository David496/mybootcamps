# Módulo 09 — Linux para soporte técnico

Este módulo entrega las bases operativas de Linux que necesita un técnico de soporte: moverse con seguridad en la terminal, administrar usuarios y permisos, gestionar paquetes, discos y red, operar servicios con systemd, asegurar el acceso remoto con SSH y diagnosticar fallas con logs y herramientas del sistema.

## 1. Introducción

Linux está presente en servidores web, bases de datos, routers, firewalls, sistemas de respaldo, cámaras IP, plataformas de virtualización y equipos de escritorio de bajo costo. En Andes Soluciones S.A.C. conviven servidores Ubuntu Server con estaciones Linux Mint para áreas técnicas, además de appliances que ejecutan kernel Linux. El soporte de nivel 1 y 2 debe poder iniciar sesión, revisar un servicio, leer un log, corregir un permiso y explicar qué cambió. Sin esas habilidades, cada incidente se escala innecesariamente y se pierde tiempo de servicio.

La terminal no es un fin en sí mismo: es la interfaz más precisa para diagnosticar. Un técnico que entiende rutas, permisos, procesos y unidades de systemd puede resolver en minutos fallas que de otro modo se convierten en reinstalaciones.

## 2. Objetivos de aprendizaje

Al finalizar el módulo, el estudiante podrá:

- Explicar la arquitectura de Linux y el rol del kernel, la shell, systemd y el sistema de archivos.
- Ubicar archivos y directorios según el FHS (Filesystem Hierarchy Standard, estándar de jerarquía del sistema de archivos).
- Ejecutar con autonomía comandos de navegación, copia, búsqueda, empaquetado y edición de texto.
- Crear usuarios y grupos, asignar contraseñas y aplicar permisos con criterio de mínimo privilegio.
- Identificar procesos, señales y servicios, y operar unidades con systemctl y journalctl.
- Instalar, actualizar y retirar software con APT y dpkg, distinguiendo repositorios oficiales de paquetes externos.
- Revisar discos, particiones y montajes, y configurar un montaje persistente en /etc/fstab.
- Configurar direccionamiento IP con netplan o nmcli y verificar conectividad y puertos.
- Habilitar acceso SSH con clave pública, endurecer sshd y aplicar reglas de firewall con UFW.
- Automatizar tareas con cron y scripts Bash básicos, y documentar cada cambio.

## 3. Conocimientos previos

- Uso básico de un sistema operativo: archivos, carpetas, extensiones y permisos.
- Conceptos de red: dirección IP, máscara, puerta de enlace, DNS y puertos.
- Nociones de virtualización: crear una máquina virtual, asignar CPU, RAM y discos.
- Lectura de documentación técnica en inglés.
- Manejo de un editor de texto en terminal, preferiblemente `nano` o `vim` básico.

## 4. Alcance y límites

El módulo cubre administración local y remota de servidores Ubuntu Server 24.04 LTS y Debian 12/13, con referencias a Linux Mint 22 para escritorio. Incluye laboratorios reproducibles en una máquina virtual con 4 GB de RAM asignados, dentro del requisito general de 16 GB del equipo anfitrión.

No cubre: desarrollo de kernel, programación avanzada en C, contenedores a nivel de orquestación, configuración de clústeres de alta disponibilidad, SELinux/AppArmor en profundidad ni hardening certificado CIS completo. Esos temas se abordan en módulos posteriores o en especializaciones.

## 5. Índice de lecciones

1. [Fundamentos de Linux, terminal, FHS y comandos](01-fundamentos-terminal-fhs-comandos.md)
2. [Usuarios, permisos, procesos y servicios](02-usuarios-permisos-procesos-servicios.md)
3. [Paquetes, discos y red](03-paquetes-discos-red.md)
4. [SSH, firewall, logs, cron y Bash](04-ssh-firewall-logs-cron-bash.md)
5. [Laboratorio integrador](LABORATORIO.md)

## 6. Mapa de contenidos

| Tema | Qué resuelve | Archivo |
|---|---|---|
| Terminal y FHS | Navegación, rutas y comandos esenciales | [Lección 01](01-fundamentos-terminal-fhs-comandos.md) |
| Usuarios y permisos | Altas, grupos, chmod, chown, umask | [Lección 02](02-usuarios-permisos-procesos-servicios.md) |
| Procesos y systemd | Servicios, señales, arranque y logs | [Lección 02](02-usuarios-permisos-procesos-servicios.md) |
| Paquetes APT | Instalación, actualización y repositorios | [Lección 03](03-paquetes-discos-red.md) |
| Discos y montajes | Particiones, ext4, fstab y espacio | [Lección 03](03-paquetes-discos-red.md) |
| Red | IP, rutas, DNS, netplan y nmcli | [Lección 03](03-paquetes-discos-red.md) |
| SSH y UFW | Acceso remoto seguro y filtrado | [Lección 04](04-ssh-firewall-logs-cron-bash.md) |
| Logs, cron y Bash | Diagnóstico y automatización | [Lección 04](04-ssh-firewall-logs-cron-bash.md) |

## 7. Herramientas utilizadas y licenciamiento

| Herramienta | Uso | Licencia |
|---|---|---|
| Ubuntu Server 24.04 LTS | Sistema base del laboratorio | GPL y licencias libres compatibles |
| Debian 12/13 | Distribución de referencia comunitaria | Software libre |
| Linux Mint 22 | Escritorio para usuarios finales | GPL y componentes libres |
| OpenSSH | Acceso remoto y transferencia segura | Licencia BSD |
| systemd | Gestión de servicios y arranque | LGPL 2.1 |
| APT y dpkg | Gestión de paquetes | GPL 2.0 |
| UFW | Interfaz de firewall | GPL 3.0 |
| netplan | Configuración de red declarativa | GPL 3.0 |
| Bash | Shell y automatización | GPL 3.0 |
| VirtualBox o VMware Workstation Player | Virtualización del laboratorio | GPL 3.0 / uso personal gratuito |

## 8. Conceptos fundamentales

Linux es un kernel monolítico modular publicado bajo GPL. Sobre él corre un conjunto de utilidades (userland), normalmente del proyecto GNU, una shell y un gestor de servicios. Una distribución empaqueta kernel, userland, repositorios e instalador con una política de soporte. Ubuntu Server prioriza estabilidad y soporte empresarial; Debian prioriza software libre y ciclo de vida largo; Linux Mint prioriza facilidad de uso en escritorio.

El técnico debe distinguir cuatro capas: hardware, kernel, espacio de usuario y aplicaciones. Un fallo de disco se ve en `dmesg`; un fallo de aplicación en `journalctl -u`; un fallo de permisos en `ls -l`; un fallo de red en `ip` y `ss`. Diagnosticar es identificar la capa correcta antes de ejecutar comandos.

## 9. Arquitectura del módulo

```mermaid
flowchart TB
  U[Usuario técnico] --> SH[Shell Bash]
  SH --> CMD[Comandos GNU]
  SH --> SYS[systemctl / journalctl]
  CMD --> K[Kernel Linux]
  SYS --> K
  K --> HW[CPU, RAM, discos, NIC]
  APT[APT / dpkg] --> LIBS[Librerías y binarios]
  LIBS --> SH
  SSH[sshd] --> SH
  UFW[UFW / nftables] --> NET[Red 192.168.10.0/24]
  CRON[cron] --> SH
```

## 10. Procedimientos clave

| Procedimiento | Comando inicial | Detalle |
|---|---|---|
| Verificar identidad y contexto | `whoami; id; hostnamectl` | [Lección 01](01-fundamentos-terminal-fhs-comandos.md) |
| Crear usuario operativo | `sudo adduser soporte1` | [Lección 02](02-usuarios-permisos-procesos-servicios.md) |
| Corregir propietario de carpeta | `sudo chown -R usuario:grupo /ruta` | [Lección 02](02-usuarios-permisos-procesos-servicios.md) |
| Revisar servicio caído | `systemctl status nginx` | [Lección 02](02-usuarios-permisos-procesos-servicios.md) |
| Instalar actualizaciones | `sudo apt update && sudo apt upgrade` | [Lección 03](03-paquetes-discos-red.md) |
| Montar disco nuevo | `lsblk; sudo mount UUID=... /srv/datos` | [Lección 03](03-paquetes-discos-red.md) |
| Aplicar configuración de red | `sudo netplan try` | [Lección 03](03-paquetes-discos-red.md) |
| Endurecer SSH | `sudo sshd -t; sudo systemctl reload ssh` | [Lección 04](04-ssh-firewall-logs-cron-bash.md) |
| Revisar intentos de acceso | `sudo journalctl -u ssh --since today` | [Lección 04](04-ssh-firewall-logs-cron-bash.md) |
| Programar respaldo | `crontab -e` | [Lección 04](04-ssh-firewall-logs-cron-bash.md) |

## 11. Escenarios empresariales que cubre

- Un servidor Ubuntu de archivos deja de responder y hay que identificar si el problema es disco, servicio o red.
- Un usuario nuevo de Linux Mint necesita acceso a una carpeta compartida del servidor con permisos de solo lectura.
- El servicio nginx no inicia después de una actualización y hay que leer el error real en journalctl.
- Un disco de 500 GB se llena y se debe localizar el directorio que consume espacio sin borrar datos productivos.
- Un administrador debe conectarse por SSH sin contraseña y bloquear el acceso directo de root.
- Se detectan intentos repetidos de inicio de sesión y hay que revisar logs y aplicar UFW.
- Se requiere un respaldo diario automatizado de una carpeta y su verificación semanal.

## 12. Diagnóstico y solución de problemas

| Síntoma | Primera comprobación | Herramienta |
|---|---|---|
| Comando no encontrado | ¿Está instalado el paquete? | `command -v`, `apt-file` |
| Permiso denegado | Propietario y bits del archivo | `ls -l`, `namei -l` |
| Servicio no arranca | Estado y último error | `systemctl status`, `journalctl -xeu` |
| Disco lleno | Uso por sistema de archivos y carpeta | `df -h`, `du -xh --max-depth=1` |
| Sin conectividad | Interfaz, IP, ruta y DNS | `ip a`, `ip r`, `ping`, `resolvectl` |
| Puerto cerrado | ¿Escucha el servicio? ¿UFW lo permite? | `ss -tulpn`, `ufw status` |
| SSH rechazado | Config efectiva y logs | `sshd -T`, `journalctl -u ssh` |
| Tarea cron no ejecuta | Ruta, permisos, entorno y log | `crontab -l`, `journalctl -u cron` |

## 13. Errores frecuentes

- Ejecutar `chmod 777` para resolver un permiso: elimina la trazabilidad y expone datos.
- Usar `rm -rf` con variables sin comillas o desde la ruta incorrecta.
- Editar `/etc/fstab` sin probar el montaje y dejar el servidor sin arranque.
- Reiniciar un servicio sin leer el log que explica la causa.
- Instalar paquetes `.deb` descargados de sitios no oficiales sin verificar procedencia.
- Aplicar `netplan apply` por SSH sin `netplan try` y perder la conexión.
- Programar cron con rutas relativas o sin cargar el entorno necesario.
- Deshabilitar SELinux/AppArmor o el firewall para "probar" y no restaurarlos.

## 14. Seguridad y consideraciones profesionales

Todo cambio se ejecuta con la cuenta personal y `sudo`, nunca con root directo. Antes de modificar `/etc/ssh/sshd_config`, `/etc/fstab`, `/etc/netplan/*.yaml` o reglas de firewall, se abre una segunda sesión de consola y se prepara la reversión. Los archivos de configuración se respaldan con fecha. No se comparten claves privadas ni contraseñas por chat o correo. Los permisos se asignan por grupo y por necesidad, no por comodidad.

En producción se aplica el principio de mínimo privilegio, se desactiva el acceso directo de root por SSH, se fuerza clave pública, se mantiene UFW activo y se revisan los logs de autenticación. Cualquier cambio en un servidor productivo requiere ventana de mantenimiento, aprobación y registro en el ticket correspondiente.

## 15. Documentación que debe producir el estudiante

- Inventario del servidor: hostname, IP, sistema operativo, kernel, CPU, RAM y discos.
- Registro de usuarios y grupos creados, con justificación del acceso.
- Tabla de permisos aplicados a carpetas compartidas y su verificación.
- Captura o transcripción de `systemctl status` y `journalctl` del servicio instalado.
- Configuración de red aplicada y prueba de conectividad.
- Configuración SSH endurecida y evidencia de acceso con clave.
- Reglas UFW y justificación de cada puerto abierto.
- Script de respaldo, entrada cron y prueba de restauración.
- Acta de cierre con cambios, riesgos y acciones de seguimiento.

## 16. Glosario

| Término | Definición |
|---|---|
| Kernel | Núcleo que gestiona CPU, memoria, dispositivos y llamadas al sistema. |
| Shell | Intérprete de comandos; Bash es el estándar en la mayoría de distribuciones. |
| FHS | Estándar que define la jerarquía de directorios del sistema. |
| systemd | Sistema de inicio y gestor de servicios y unidades. |
| Unidad | Objeto de systemd que describe un servicio, montaje, timer o target. |
| APT | Herramienta de alto nivel para gestionar paquetes Debian. |
| dpkg | Gestor de paquetes de bajo nivel que instala y consulta `.deb`. |
| Repositorio | Fuente firmada de paquetes que APT consulta. |
| Montaje | Acción de asociar un sistema de archivos a un directorio. |
| fstab | Archivo que declara montajes persistentes al arranque. |
| UUID | Identificador único de una partición o sistema de archivos. |
| UID | Identificador numérico de un usuario. |
| GID | Identificador numérico de un grupo. |
| umask | Máscara que resta permisos por defecto a archivos nuevos. |
| Proceso | Programa en ejecución con PID, memoria y descriptores. |
| Señal | Aviso al proceso para terminar, recargar o continuar. |
| Daemon | Proceso en segundo plano sin terminal interactiva. |
| SSH | Protocolo cifrado para administración remota. |
| UFW | Interfaz simplificada para reglas de firewall en Ubuntu. |
| journald | Servicio que recopila logs binarios consultables con journalctl. |
| cron | Planificador de tareas por fecha y hora. |
| netplan | Configuración de red declarativa en YAML para Ubuntu. |
| LTS | Versión con soporte extendido; Ubuntu Server 24.04 es LTS. |
| Mínimo privilegio | Asignar solo los permisos necesarios para la tarea. |

## 17. Referencias oficiales

- [Ubuntu Server documentation](https://ubuntu.com/server/docs) — Documentación oficial. Consultado: 2026-12-11.
- [Debian GNU/Linux documentation](https://www.debian.org/doc/) — Documentación oficial. Consultado: 2026-12-11.
- [Filesystem Hierarchy Standard 3.0](https://refspecs.linuxfoundation.org/FHS_3.0/fhs-3.0.html) — Estándar oficial. Consultado: 2026-12-11.
- [GNU Bash Reference Manual](https://www.gnu.org/software/bash/manual/) — Documentación oficial. Consultado: 2026-12-11.
- [OpenSSH manual pages](https://www.openssh.com/manual.html) — Documentación oficial. Consultado: 2026-12-11.
- [systemd manual pages](https://www.freedesktop.org/software/systemd/man/latest/) — Documentación oficial. Consultado: 2026-12-11.
- [Netplan documentation](https://netplan.readthedocs.io/en/stable/) — Documentación oficial. Consultado: 2026-12-11.
- [Linux Mint documentation](https://linuxmint.com/documentation.php) — Documentación oficial. Consultado: 2026-12-11.

## 18. Enlaces a módulos relacionados

- Módulo 11 — Ciberseguridad: [README](../11-ciberseguridad/README.md), útil para hardening, respuesta a incidentes y controles de acceso.
- Módulo 04 — Redes: fundamentos de IP, DNS, subnetting y puertos que se aplican en la lección 03.
- Módulo 06 — Windows Server: comparación de administración de servicios, usuarios y permisos.
- Módulo 13 — Servidores y respaldos: políticas de respaldo y restauración que complementan el laboratorio.
- Módulo 15 — PowerShell y automatización: equivalentes de automatización en Windows.

## 19. Criterio de avance

El estudiante avanza cuando puede instalar un servidor Ubuntu Server desde cero, dejarlo actualizado, accesible por SSH con clave, con UFW activo, un servicio funcionando, un disco montado de forma persistente, un respaldo programado y la documentación completa. No basta con que los comandos se ejecuten: debe explicar qué hace cada uno, qué riesgo tiene y cómo revertirlo.
