# Módulo 12 — Virtualización

Este módulo explica cómo crear, configurar, administrar y proteger máquinas virtuales y contenedores en un equipo de trabajo. Se aplica a la empresa de referencia **Andes Soluciones S.A.C.**, que usa virtualización para laboratorios, servidores departamentales y pruebas de software antes de desplegar en producción.

El estudiante trabajará con Hyper-V, Oracle VirtualBox y VMware Workstation como hipervisores, instalará Windows Server y Ubuntu Server en máquinas virtuales, configurará redes NAT, puente e internas, creará snapshots y clones, y ejecutará contenedores Docker en Linux.

## 1. Introducción

La virtualización permite ejecutar varios sistemas operativos sobre un mismo hardware. En soporte TI se usa para probar actualizaciones sin afectar producción, reproducir fallos, capacitar usuarios, mantener aplicaciones legacy y consolidar servidores pequeños. También es la base de los laboratorios de Active Directory, DNS y DHCP que se usan en otros módulos del bootcamp.

Un técnico debe distinguir una máquina virtual de un contenedor, elegir el tipo de red correcto, asignar recursos sin sobrecargar el host y saber que un snapshot no es un respaldo. Estos errores son frecuentes y costosos: un disco virtual mal dimensionado llena el host, una red puente expone un servidor de laboratorio a la red corporativa o un snapshot antiguo degrada el rendimiento.

## 2. Objetivos de aprendizaje medibles

Al finalizar el módulo, el estudiante podrá:

1. Explicar qué es un hipervisor y diferenciar tipo 1 y tipo 2.
2. Dimensionar vCPU, RAM, disco y red de una VM según la carga.
3. Instalar y administrar VM en Hyper-V, VirtualBox y VMware Workstation.
4. Configurar redes NAT, puente, interna y host-only, y explicar su aislamiento.
5. Crear, listar, restaurar y eliminar snapshots y checkpoints.
6. Clonar una VM de forma completa o vinculada y aplicar Sysprep cuando corresponda.
7. Instalar Windows Server 2022/2025 y Ubuntu Server 24.04 en VM.
8. Implementar un laboratorio con AD DS, DNS y DHCP para `andes.local`.
9. Administrar servidores virtuales con PowerShell Remoting, SSH y RDP.
10. Ejecutar contenedores Docker, construir imágenes y usar Docker Compose.
11. Comparar VM y contenedor y elegir la tecnología adecuada.
12. Documentar y proteger un entorno virtualizado.

## 3. Conocimientos previos necesarios

- Uso de Windows 11 y PowerShell básico.
- Nociones de Linux y línea de comandos.
- Direccionamiento IPv4, gateway, DNS y DHCP; se recomienda el módulo 04.
- Instalación de sistemas operativos en hardware físico.
- Manejo de archivos, discos y particiones.
- Conceptos de Active Directory y Windows Server, aunque se refuerzan en el laboratorio.

## 4. Alcance y límites del módulo

**Incluye:**

- Conceptos de virtualización, hipervisores tipo 1 y 2, VM y recursos virtuales.
- Hyper-V, VirtualBox y VMware Workstation.
- Redes virtuales: NAT, puente, interna, host-only y switches virtuales.
- Discos virtuales VHDX, VDI, VMDK y QCOW2.
- Snapshots, checkpoints, clones y plantillas.
- Instalación de Windows Server y Ubuntu Server en VM.
- Laboratorio de AD DS, DNS, DHCP, clientes y administración remota.
- Docker, imágenes, contenedores, volúmenes, redes y Compose.
- Diferencias entre VM y contenedor, seguridad y buenas prácticas.

**No incluye:**

- Diseño de clusters de alta disponibilidad, SAN, hiperconvergencia o nubes privadas.
- VMware vSphere, Proxmox VE, Nutanix o plataformas empresariales a escala.
- Kubernetes, service mesh, operadores y orquestación avanzada.
- Licenciamiento definitivo de Microsoft, VMware, Oracle o Docker; se dan criterios y se remite al fabricante.
- Pruebas de penetración o evasión de controles.

## 5. Índice de lecciones

1. [Conceptos, hipervisores y máquinas virtuales](01-conceptos-hipervisores-vms.md)
2. [Laboratorios, redes, snapshots y administración](02-laboratorios-redes-snapshots.md)
3. [Docker, contenedores y buenas prácticas](03-docker-contenedores-buenas-practicas.md)
4. [Laboratorio integrador del módulo](LABORATORIO.md)

## 6. Mapa de contenidos

| Tema | Archivo | Resultado esperado |
|---|---|---|
| Hipervisores, VM, CPU/RAM/disco | [01-conceptos-hipervisores-vms.md](01-conceptos-hipervisores-vms.md) | Dimensionar y explicar una VM |
| Hyper-V, VirtualBox, VMware, redes, snapshots, clones | [02-laboratorios-redes-snapshots.md](02-laboratorios-redes-snapshots.md) | Crear y administrar el laboratorio |
| Docker, imágenes, volúmenes, Compose | [03-docker-contenedores-buenas-practicas.md](03-docker-contenedores-buenas-practicas.md) | Ejecutar y documentar contenedores |
| Práctica integral | [LABORATORIO.md](LABORATORIO.md) | Implementar AD, DNS, DHCP y Docker |

## 7. Herramientas utilizadas y licenciamiento

| Herramienta | Uso | Licenciamiento |
|---|---|---|
| Hyper-V | Hipervisor tipo 1 en Windows Pro/Enterprise y Windows Server | Incluido con la licencia de Windows; requiere virtualización en firmware |
| Oracle VirtualBox | Hipervisor tipo 2 multiplataforma | GPLv3; Extension Pack bajo licencia PUEL |
| VMware Workstation Pro | Hipervisor tipo 2 para Windows/Linux | Licencia comercial; verificar condiciones vigentes con Broadcom |
| Windows Server 2022/2025 Evaluation | Servidor de laboratorio | Evaluación de 180 días; no para producción |
| Ubuntu Server 24.04 LTS | Servidor Linux y host Docker | Software libre |
| Docker Engine | Motor de contenedores | Apache License 2.0 |
| Docker Desktop | Entorno Docker para Windows/macOS | Suscripción según tamaño de empresa; verificar términos |
| Docker Compose | Definición de aplicaciones multicontenedor | Apache License 2.0 |
| OpenSSH | Administración remota Linux | Licencia BSD |
| PowerShell Remoting | Administración remota Windows | Incluido en Windows |

Antes de instalar en una empresa, revisar el contrato de licencia y la política de software aprobada. Las licencias de evaluación no deben usarse para servicios de producción.

## 8. Resumen de conceptos fundamentales

- **Virtualización:** abstracción de recursos físicos para ejecutar sistemas operativos invitados.
- **Hipervisor:** software o firmware que crea y administra máquinas virtuales.
- **Tipo 1:** se ejecuta directamente sobre el hardware; ejemplos Hyper-V, ESXi, Xen, KVM.
- **Tipo 2:** se ejecuta sobre un sistema operativo anfitrión; ejemplos VirtualBox, VMware Workstation.
- **VM:** entorno aislado con CPU, memoria, disco, red y firmware virtuales.
- **vCPU:** CPU virtual asignada a una VM; no equivale a un núcleo físico dedicado.
- **Disco virtual:** archivo que representa un disco; VHDX, VDI, VMDK o QCOW2.
- **Snapshot/checkpoint:** estado puntual de disco y memoria; útil para pruebas, no es respaldo.
- **Clon:** copia completa o vinculada de una VM.
- **Switch virtual:** componente que conecta VM entre sí y con la red física.
- **NAT:** las VM comparten la IP del host para salir; no son accesibles desde fuera sin reenvío.
- **Puente:** la VM obtiene presencia directa en la red física.
- **Interna:** solo comunica VM del mismo host; el host puede o no participar.
- **Host-only:** red entre VM y host, sin salida física.
- **Contenedor:** proceso aislado que comparte el kernel del host.
- **Imagen:** plantilla de solo lectura para crear contenedores.
- **Volumen:** almacenamiento persistente gestionado por Docker.

## 9. Arquitectura de referencia

```mermaid
flowchart TB
  subgraph HOST["Host físico Windows 11 - 16 GB RAM"]
    HV["Hipervisor Hyper-V / VirtualBox"]
    VSW["Switch virtual LAN-10<br/>192.168.10.1/24"]
    HV --> VSW
    VSW --> DC["SRV-DC01<br/>AD DS, DNS, DHCP<br/>192.168.10.10"]
    VSW --> FS["SRV-FS01<br/>Archivos<br/>192.168.10.20"]
    VSW --> APP["SRV-APP01<br/>Ubuntu + Docker<br/>192.168.10.30"]
    VSW --> CL["CL01<br/>Windows 11<br/>DHCP"]
  end
  NAT["Red NAT / Internet"] -. opcional .-> HV
```

La red interna aísla el laboratorio. Si se necesita Internet, se agrega un adaptador NAT a las VM que lo requieran, nunca un puente directo a la red corporativa sin autorización.

## 10. Procedimientos clave

| Procedimiento | Herramienta | Lección |
|---|---|---|
| Crear una VM | `New-VM`, `VBoxManage createvm` | [02](02-laboratorios-redes-snapshots.md) |
| Listar y apagar VM | `Get-VM`, `VBoxManage list runningvms` | [02](02-laboratorios-redes-snapshots.md) |
| Crear switch interno | `New-VMSwitch -SwitchType Internal` | [02](02-laboratorios-redes-snapshots.md) |
| Configurar NAT | `New-NetNat`, adaptador NAT de VirtualBox | [02](02-laboratorios-redes-snapshots.md) |
| Crear checkpoint | `Checkpoint-VM` | [02](02-laboratorios-redes-snapshots.md) |
| Restaurar checkpoint | `Restore-VMSnapshot` | [02](02-laboratorios-redes-snapshots.md) |
| Clonar VM | `Export-VM`/`Import-VM`, `VBoxManage clonevm` | [02](02-laboratorios-redes-snapshots.md) |
| Instalar Windows Server | ISO y VM Generation 2 | [02](02-laboratorios-redes-snapshots.md) |
| Instalar Ubuntu Server | ISO, LVM y OpenSSH | [02](02-laboratorios-redes-snapshots.md) |
| Ejecutar contenedor | `docker run` | [03](03-docker-contenedores-buenas-practicas.md) |
| Construir imagen | `docker build` | [03](03-docker-contenedores-buenas-practicas.md) |
| Levantar Compose | `docker compose up -d` | [03](03-docker-contenedores-buenas-practicas.md) |

## 11. Escenarios empresariales que cubre

1. **Laboratorio de Active Directory:** crear un dominio `andes.local` sin afectar la producción.
2. **Prueba de actualizaciones:** aplicar un parche en una VM clonada antes de desplegarlo.
3. **Servidor departamental:** consolidar DNS, DHCP y archivos en VM separadas.
4. **Aplicación legacy:** mantener Windows Server antiguo aislado en una VM.
5. **Capacitación:** entregar a cada estudiante una copia de la misma VM base.
6. **Recuperación de configuración:** volver a un checkpoint antes de un cambio riesgoso.
7. **Desarrollo web:** ejecutar varios contenedores con Nginx, base de datos y aplicación.
8. **Prueba de red:** simular dos subredes y un router Linux sin hardware.
9. **Administración remota:** gestionar servidores con PowerShell Remoting, SSH y RDP.
10. **Distribución de software:** publicar una imagen Docker interna con la aplicación de Andes.

## 12. Diagnóstico y solución de problemas

| Síntoma | Causa probable | Comprobación |
|---|---|---|
| VM no enciende | Virtualización deshabilitada, RAM insuficiente | `systeminfo`, BIOS/UEFI, `Get-VM` |
| VM sin red | Switch virtual mal asignado, cable desconectado | `Get-VMNetworkAdapter`, `ip link` |
| IP `169.254.x.x` | DHCP no accesible en la red virtual | Revisar switch, scope y firewall |
| No hay Internet en NAT | NAT mal configurado o DNS | `ping` gateway, `ip route`, `Get-NetNat` |
| Host lento | Sobreasignación de vCPU/RAM, discos dinámicos | `Get-VM`, Administrador de tareas |
| Snapshot consume disco | Checkpoints acumulados | `Get-VMSnapshot`, `VBoxManage snapshot list` |
| Clon con conflicto | Misma IP, MAC o SID | Revisar configuración y Sysprep |
| Docker no inicia | Servicio detenido, permisos, disco lleno | `docker info`, `systemctl status docker` |
| Contenedor reinicia | Aplicación falla, límite de memoria | `docker logs`, `docker inspect` |
| No se puede acceder a un puerto | Puerto no publicado o firewall | `docker ps`, `ss -tulpn` |

El diagnóstico debe seguir el orden: host, hipervisor, VM, sistema operativo invitado, red y aplicación. Cambiar varios elementos a la vez impide identificar la causa.

## 13. Errores frecuentes

- Asignar a una VM más vCPU que núcleos físicos y esperar más rendimiento.
- Usar discos dinámicos sin monitorear el crecimiento y llenar el host.
- Creer que un snapshot reemplaza un backup.
- Mantener checkpoints durante meses y degradar el disco.
- Conectar una VM de laboratorio a la red corporativa con adaptador puente.
- Clonar un controlador de dominio sin planificación y provocar conflictos.
- Instalar Docker Desktop en una empresa sin revisar licencia.
- Ejecutar contenedores con `--privileged` por comodidad.
- Publicar bases de datos en `0.0.0.0` sin firewall.
- Guardar contraseñas en un Dockerfile o en un repositorio.
- No documentar IP, MAC, nombre y propósito de cada VM.

## 14. Seguridad y consideraciones profesionales

- Aislar laboratorios en redes internas o NAT; no usar puente sin autorización.
- Aplicar mínimo privilegio a cuentas de administración y a contenedores.
- Usar contraseñas de laboratorio distintas de las de producción y almacenarlas en un gestor de secretos.
- Mantener hipervisor, sistema invitado y Docker actualizados.
- Cifrar discos de VM que contengan datos sensibles cuando la plataforma lo permita.
- Restringir RDP y SSH por red de gestión, VPN o bastión.
- Firmar imágenes y escanear vulnerabilidades antes de desplegarlas.
- No ejecutar contenedores como root ni con capacidades innecesarias.
- Respaldar la configuración del hipervisor y los volúmenes persistentes.
- Documentar la cadena de custodia de las VM y las imágenes.

## 15. Documentación que debe producir el estudiante

1. Inventario de VM con nombre, rol, IP, MAC, vCPU, RAM, disco y red.
2. Diagrama de switches virtuales y conexiones.
3. Procedimiento de creación de VM y de instalación del sistema operativo.
4. Registro de snapshots con fecha, motivo y fecha de eliminación.
5. Plan de direccionamiento del laboratorio.
6. Evidencia de AD DS, DNS, DHCP y unión del cliente.
7. Pruebas de conectividad y administración remota.
8. Dockerfile y `compose.yaml` documentados.
9. Informe de seguridad con riesgos y mitigaciones.
10. Conclusiones y recomendaciones de capacidad.

## 16. Glosario del módulo

- **Checkpoint:** estado guardado de una VM en Hyper-V.
- **Clon completo:** copia independiente de todos los discos.
- **Clon vinculado:** copia que comparte discos base y requiere el original.
- **Contenedor:** proceso aislado con su propio sistema de archivos y namespaces.
- **Dockerfile:** receta para construir una imagen.
- **Hipervisor:** capa que administra recursos virtuales.
- **Host:** equipo físico que ejecuta el hipervisor.
- **Imagen:** plantilla inmutable para crear contenedores.
- **NAT:** traducción de direcciones para salir a otra red.
- **Overcommit:** asignar más recursos virtuales que físicos.
- **Puente:** conexión de la VM a la red física como un equipo más.
- **Snapshot:** estado puntual de disco y, opcionalmente, memoria.
- **Sysprep:** preparación de Windows para clonar y generalizar.
- **vCPU:** procesador virtual asignado a una VM.
- **VHDX:** formato de disco virtual de Hyper-V.
- **VDI:** formato de disco virtual de VirtualBox.
- **VMDK:** formato de disco virtual de VMware.
- **Volumen:** almacenamiento persistente de Docker.
- **VM:** máquina virtual con hardware emulado o paravirtualizado.

## 17. Referencias oficiales

- [Microsoft Learn — Hyper-V overview](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/hyper-v-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — PowerShell Hyper-V module](https://learn.microsoft.com/en-us/powershell/module/hyper-v/) — Documentación oficial. Consultado: 2026-12-11.
- [Oracle VM VirtualBox — User Manual](https://www.virtualbox.org/manual/) — Documentación oficial. Consultado: 2026-12-11.
- [Oracle VM VirtualBox — Licensing FAQ](https://www.virtualbox.org/wiki/Licensing_FAQ) — Documentación oficial. Consultado: 2026-12-11.
- [VMware Workstation Pro — Documentation](https://techdocs.broadcom.com/us/en/vmware-cis/desktop-hypervisors/workstation-pro.html) — Documentación oficial. Consultado: 2026-12-11.
- [Docker — Documentation](https://docs.docker.com/) — Documentación oficial. Consultado: 2026-12-11.
- [Docker — Engine security](https://docs.docker.com/engine/security/) — Documentación oficial. Consultado: 2026-12-11.
- [NIST SP 800-125 — Guide to Security for Full Virtualization Technologies](https://csrc.nist.gov/pubs/sp/800/125/final) — Documento oficial. Consultado: 2026-12-11.
- [NIST SP 800-190 — Application Container Security Guide](https://csrc.nist.gov/pubs/sp/800/190/final) — Documento oficial. Consultado: 2026-12-11.
- [Ubuntu — Server documentation](https://ubuntu.com/server/docs) — Documentación oficial. Consultado: 2026-12-11.

## 18. Enlaces a módulos relacionados

- [Módulo 03 — Windows](../03-windows/): administración del sistema operativo invitado.
- [Módulo 04 — Redes](../04-redes/README.md): direccionamiento, VLAN y diagnóstico.
- [Módulo 06 — Windows Server](../06-windows-server/): roles y administración.
- [Módulo 07 — Active Directory](../07-active-directory/): dominio, DNS y objetos.
- [Módulo 09 — Linux](../09-linux/): administración de Ubuntu Server.
- [Módulo 11 — Ciberseguridad](../11-ciberseguridad/): hardening y respuesta.
- [Módulo 13 — Servidores y respaldos](../13-servidores-respaldos/): backup y recuperación.

## 19. Criterio de finalización del módulo

El estudiante completa el módulo cuando puede crear una VM desde cero, instalar Windows Server o Ubuntu Server, configurarla en una red virtual aislada, implementar AD DS, DNS y DHCP, unir un cliente, tomar y restaurar un checkpoint, clonar la VM y ejecutar una aplicación con Docker Compose. El laboratorio integrador y su informe son la evidencia principal.
