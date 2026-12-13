# Lección 01 — Conceptos, hipervisores y máquinas virtuales

## Introducción

Virtualizar es separar los recursos físicos de los sistemas operativos que los usan. En lugar de un servidor dedicado para DNS y otro para archivos, un host puede ejecutar varias máquinas virtuales aisladas, cada una con su propio sistema operativo, direcciones y configuración.

Para soporte TI, la virtualización es un laboratorio portátil: permite reproducir un dominio, probar un parche, simular una red o recuperar una configuración sin tocar producción. También es una tecnología de producción: muchos servidores pequeños y departamentales corren virtualizados.

Esta lección explica los conceptos y el dimensionamiento. La práctica se desarrolla en la lección 02 y en el laboratorio.

## Objetivos

Al terminar la lección, el estudiante podrá:

- Definir virtualización, hipervisor, host, invitado y máquina virtual.
- Diferenciar hipervisores tipo 1 y tipo 2 con ejemplos reales.
- Explicar cómo se virtualizan CPU, memoria, almacenamiento y red.
- Dimensionar vCPU, RAM y disco para un laboratorio de Andes Soluciones.
- Identificar formatos de disco virtual y sus implicaciones.
- Explicar los tipos de red virtual y su nivel de aislamiento.
- Reconocer los límites de seguridad y licenciamiento.
- Verificar si un equipo soporta virtualización.

## 1. Qué es la virtualización

Un **hipervisor** es la capa que crea y administra máquinas virtuales. Asigna a cada VM una porción de CPU, memoria, disco y red, y mantiene el aislamiento entre invitados.

Conceptos básicos:

- **Host:** equipo físico que ejecuta el hipervisor.
- **Guest:** sistema operativo invitado dentro de una VM.
- **VM:** contenedor de software con hardware virtual, disco, firmware y red.
- **vCPU:** procesador virtual que el hipervisor planifica en núcleos físicos.
- **Datastore:** almacenamiento donde viven los discos y archivos de configuración.
- **Plantilla:** VM preparada para crear copias.
- **Snapshot/checkpoint:** estado puntual para pruebas o reversión.

### Beneficios

| Beneficio | Explicación |
|---|---|
| Consolidación | Varios servidores pequeños en un host |
| Aislamiento | Un fallo o cambio en una VM no afecta a las demás |
| Flexibilidad | Crear, clonar y mover entornos en minutos |
| Pruebas | Validar parches y configuraciones sin producción |
| Recuperación | Restaurar un estado anterior con checkpoint o backup |
| Capacitación | Entregar laboratorios reproducibles |
| Ahorro | Menos hardware, energía y espacio |

La virtualización no elimina la necesidad de capacidad, licencias, respaldos ni seguridad. Solo cambia dónde y cómo se administran.

## 2. Hipervisores tipo 1 y tipo 2

### Tipo 1

El hipervisor se ejecuta directamente sobre el hardware, sin un sistema operativo anfitrión tradicional. Ejemplos: Microsoft Hyper-V, VMware ESXi, Xen, KVM.

Hyper-V se instala como rol de Windows, pero el hipervisor se ejecuta debajo del sistema operativo y este pasa a ser la **partición raíz** (root partition), también llamada partición padre. Las VM corren en particiones hijas. Por eso Hyper-V se clasifica como tipo 1.

### Tipo 2

El hipervisor se ejecuta como aplicación sobre un sistema operativo anfitrión. Ejemplos: Oracle VirtualBox, VMware Workstation, Parallels Desktop.

| Característica | Tipo 1 | Tipo 2 |
|---|---|---|
| Ubicación | Directo sobre hardware | Sobre sistema operativo |
| Rendimiento | Menor sobrecarga | Mayor sobrecarga |
| Uso típico | Servidores, nube, data center | Escritorio, laboratorio, desarrollo |
| Administración | Consola central, PowerShell, API | Interfaz local y CLI |
| Ejemplos | Hyper-V, ESXi, KVM, Xen | VirtualBox, VMware Workstation |
| Aislamiento | Fuerte, con menos capas | Depende del host y del hipervisor |

```mermaid
flowchart TB
  subgraph T1["Tipo 1"]
    HW1["Hardware"] --> HYP1["Hipervisor"]
    HYP1 --> VMA["VM A"]
    HYP1 --> VMB["VM B"]
  end
  subgraph T2["Tipo 2"]
    HW2["Hardware"] --> OS["Sistema operativo anfitrión"]
    OS --> HYP2["Hipervisor"]
    HYP2 --> VMC["VM C"]
    HYP2 --> VMD["VM D"]
  end
```

### Comparación de plataformas

| Plataforma | Tipo | Host | Formato de disco | CLI principal |
|---|---|---|---|---|
| Hyper-V | 1 | Windows Pro/Enterprise/Server | VHDX | PowerShell `Hyper-V` |
| VMware ESXi | 1 | Bare metal | VMDK | PowerCLI, vSphere |
| KVM | 1 | Linux | QCOW2, raw | `virsh`, `qemu-img` |
| Xen | 1 | Bare metal | VHD, raw | `xl` |
| VirtualBox | 2 | Windows, Linux, macOS | VDI, VHD, VMDK | `VBoxManage` |
| VMware Workstation | 2 | Windows, Linux | VMDK | `vmrun`, GUI |
| Parallels | 2 | macOS | HDS | `prlctl` |

Para el laboratorio de Andes se usa Hyper-V por estar incluido en Windows 11 Pro y Windows Server, o VirtualBox por ser multiplataforma y gratuito. VMware Workstation es una alternativa válida si la institución cuenta con licencia.

## 3. Virtualización de CPU

La CPU física ejecuta instrucciones de todos los invitados. El hipervisor planifica tiempo de CPU y mantiene el estado de cada VM.

### Extensiones de hardware

Intel VT-x y AMD-V agregan modos de ejecución para que el hipervisor controle los invitados sin emulación completa. SLAT (Second Level Address Translation), implementado como EPT en Intel y NPT en AMD, acelera la traducción de direcciones de memoria.

Sin VT-x/AMD-V habilitado en firmware, Hyper-V no inicia y otros hipervisores funcionan en modo emulado, con rendimiento muy bajo.

### vCPU y sobreasignación

Una VM con 4 vCPU no reserva 4 núcleos físicos. El hipervisor multiplexa las vCPU sobre los núcleos disponibles. Asignar más vCPU de las que la carga puede usar no mejora el rendimiento y puede aumentarlo:

- Más vCPU implica más colas y sincronización.
- Si la suma de vCPU supera los hilos físicos, aparece contención.
- Una VM con 8 vCPU en un host de 4 núcleos espera turno y puede tener peor latencia que una con 2 vCPU.

Regla práctica: empezar con 1–2 vCPU por servicio pequeño; aumentar solo si la utilización y las colas lo justifican. En Hyper-V, `Get-VMProcessor` muestra conteo, reserva, límite y peso.

### Métricas

| Métrica | Qué indica |
|---|---|
| CPU del host | Uso total; por encima del 80 % sostenido hay riesgo |
| CPU de la VM | Uso del invitado, no equivalente al host |
| CPU Ready / % | Tiempo que la vCPU espera un núcleo físico |
| Cola de procesador | Procesos esperando CPU |
| Steal time (Linux) | Tiempo robado por el hipervisor |

En un laboratorio pequeño no se necesita ajuste fino. En producción, una VM con CPU Ready alto necesita menos vCPU, más núcleos o menos carga.

## 4. Virtualización de memoria

Cada VM recibe memoria virtual respaldada por memoria física del host. El hipervisor traduce direcciones y puede recuperar páginas no usadas mediante ballooning o gestión dinámica, según la plataforma.

### Asignación

- **Memoria estática:** se reserva completa al encender la VM. Predecible, pero desperdicia si el invitado no la usa.
- **Memoria dinámica:** el hipervisor ajusta la memoria entre un mínimo y un máximo. Hyper-V la configura con `Set-VM -DynamicMemory`.
- **Ballooning:** un controlador en el invitado devuelve páginas al host cuando hay presión. VMware y KVM lo usan.
- **Swap del host:** último recurso; degrada el rendimiento de todas las VM.

### Buenas prácticas

- Dejar 2–4 GB para el sistema anfitrión y el hipervisor.
- No asignar a una VM toda la RAM del host.
- En controladores de dominio, usar memoria de inicio suficiente y evitar mínimos demasiado bajos.
- Monitorear presión de memoria, no solo porcentaje usado.
- No habilitar overcommit agresivo en un host de laboratorio con discos lentos.

Ejemplo para un host de 16 GB: 4 GB para Windows e Hyper-V, 4 GB para `SRV-DC01`, 2 GB para `SRV-FS01`, 4 GB para `SRV-APP01` y 2 GB para un cliente Linux. Total: 16 GB, sin margen para picos. Si se necesita un cliente Windows, usar 24 GB o reducir servicios.

## 5. Almacenamiento virtual

El disco virtual es un archivo o conjunto de archivos que el invitado ve como disco. El hipervisor lo presenta mediante un controlador virtual (SATA, SCSI, NVMe o virtio).

### Formatos

| Formato | Plataforma | Tamaño máximo | Características |
|---|---|---|---|
| VHD | Hyper-V, legacy | 2 TB | Compatible, sin las mejoras modernas |
| VHDX | Hyper-V | 64 TB | Log de resiliencia, TRIM, bloques 4K |
| VDI | VirtualBox | Limitado por host | Formato nativo, dinámico o fijo |
| VMDK | VMware | Grande, según versión | Multiple files, snapshots |
| QCOW2 | QEMU/KVM | Limitado por host | Copy-on-write, compresión, cifrado |

### Tipos de aprovisionamiento

- **Fijo/grueso:** reserva todo el espacio al crear el disco. Rendimiento predecible, menos riesgo de llenar el host.
- **Dinámico/delgado:** crece a medida que el invitado escribe. Ahorra espacio inicial, pero puede llenar el datastore y fragmentarse.
- **Diferencial:** disco hijo que depende de un padre; se usa en snapshots y clones vinculados.
- **Pass-through:** el invitado accede a un LUN o disco físico; requiere planificación y no es habitual en laboratorio.

Para el laboratorio, discos dinámicos de 60 GB para Windows Server y 20 GB para Linux son suficientes. Monitorear el espacio real consumido: un VHDX de 60 GB puede ocupar 12 GB al inicio y crecer con actualizaciones y logs.

### Rendimiento

- Usar SSD/NVMe para discos de VM.
- No ejecutar muchas VM con discos dinámicos en un HDD lento.
- Separar discos de sistema, datos y logs cuando la carga lo justifique.
- Alinear particiones y usar el controlador recomendado por el hipervisor.
- Evitar snapshots prolongados: cada escritura va a un disco diferencial.
- Respaldar el archivo de disco y la configuración, no solo el interior del invitado.

## 6. Redes virtuales

El hipervisor crea switches virtuales que conectan las VM entre sí y con el host o la red física.

| Tipo | Conecta | IP | Acceso desde fuera | Uso |
|---|---|---|---|---|
| Puente/externa | VM a red física | DHCP o estática de la LAN | Sí, como un equipo más | Servidores que deben ser accesibles |
| NAT | VM a host y salida | Red interna del hipervisor | Solo con reenvío de puertos | Laboratorio con Internet |
| Interna | VM a VM y host | Estática o DHCP interno | No | Laboratorio aislado |
| Privada | VM a VM, sin host | Estática | No | Simulación de red |
| Host-only | VM a host | Red dedicada | No | Pruebas cliente-servidor |

En Hyper-V, un switch **External** se vincula a un adaptador físico; uno **Internal** crea un adaptador virtual en el host; uno **Private** solo conecta VM. El **Default Switch** de Hyper-V es una red NAT automática, útil para uso rápido, pero su rango y comportamiento pueden cambiar; para un laboratorio con IP fija se recomienda un switch interno propio.

En VirtualBox, los modos se llaman NAT, Bridged, Internal Network y Host-only. El modo NAT usa `10.0.2.0/24` por defecto y no permite acceso entrante sin reglas de reenvío.

Nunca conectar una VM de laboratorio con un servidor DHCP a la red corporativa en modo puente sin autorización: puede entregar direcciones a usuarios reales.

## 7. Hardware virtual y ciclo de vida

### Generación de VM en Hyper-V

| Generación | Firmware | Arranque | Uso |
|---|---|---|---|
| Generación 1 | BIOS heredado | IDE/legacy | Sistemas antiguos |
| Generación 2 | UEFI | SCSI, PXE, Secure Boot | Windows 11/Server moderno, Linux UEFI |

Una VM de generación 2 admite Secure Boot y TPM virtual (vTPM), necesarios para Windows 11. Para Linux, el template de Secure Boot debe ser compatible con la distribución; si no, se desactiva Secure Boot en el laboratorio.

### Ciclo de vida

```mermaid
flowchart LR
  A["Crear VM"] --> B["Instalar sistema"]
  B --> C["Instalar herramientas"]
  C --> D["Configurar red y servicios"]
  D --> E["Checkpoint / prueba"]
  E --> F["Producción o laboratorio"]
  F --> G["Clonar / exportar"]
  G --> H["Archivar o eliminar"]
```

En cada etapa se documenta nombre, propósito, IP, MAC, recursos, disco y responsable.

## 8. Capacidad y rendimiento

Para dimensionar un host de laboratorio:

1. Sumar RAM de las VM y dejar 2–4 GB para el host.
2. Sumar vCPU y comparar con hilos físicos; no superar 2:1 en cargas interactivas.
3. Calcular disco real consumido, no solo tamaño virtual.
4. Estimar IOPS; los discos dinámicos y los snapshots aumentan la carga.
5. Reservar red y direcciones IP.
6. Probar con la carga real antes de agregar más VM.

Ejemplo de Andes:

| VM | vCPU | RAM | Disco virtual | Disco real estimado |
|---|---|---|---|---|
| SRV-DC01 | 2 | 4 GB | 60 GB | 25 GB |
| SRV-FS01 | 2 | 2 GB | 40 GB | 15 GB |
| SRV-APP01 | 2 | 4 GB | 40 GB | 12 GB |
| CL01 | 2 | 4 GB | 60 GB | 30 GB |
| **Total** | **8** | **14 GB** | **200 GB** | **82 GB** |

En un host de 16 GB, 14 GB de VM más 2 GB de host es el límite; no se debe abrir un navegador pesado. En un host de 32 GB hay margen para pruebas.

## 9. Licenciamiento

- **Windows Server:** se licencia por núcleos físicos del host. Standard permite normalmente dos sistemas operativos virtuales; Datacenter permite un número ilimitado, sujeto a los términos vigentes. Verificar el modelo de core packs y los derechos de virtualización.
- **Windows cliente:** ejecutar Windows 11 en una VM requiere el derecho correspondiente (por ejemplo, suscripción o VDA) según el contrato. Una licencia OEM de un equipo físico no autoriza automáticamente una VM.
- **Evaluaciones:** Windows Server Evaluation dura 180 días y no debe usarse en producción.
- **VirtualBox:** el programa es GPLv3; el Extension Pack tiene licencia PUEL con condiciones para uso personal, educativo o comercial. Revisar el FAQ oficial.
- **VMware Workstation:** licencia comercial; las condiciones han cambiado y deben verificarse con Broadcom antes de desplegar.
- **Docker Desktop:** tiene condiciones de suscripción según tamaño de empresa; Docker Engine es Apache 2.0. Verificar antes de instalar en una organización.

El área legal o de compras debe aprobar el licenciamiento. El soporte TI documenta, no improvisa.

## 10. Seguridad

La virtualización agrega capas y riesgos:

- **Escape de VM:** una vulnerabilidad del hipervisor podría permitir salir del invitado. Mantener parches.
- **Aislamiento de red:** una VM puente expuesta a Internet o a la LAN corporativa amplía la superficie.
- **Snapshots con datos:** pueden contener credenciales y bases de datos; proteger el datastore.
- **Imágenes y plantillas:** una plantilla contaminada replica el problema en cada clon.
- **Hipervisor:** la consola de administración debe estar en una red de gestión y con MFA.
- **Contenedores:** comparten kernel; un contenedor privilegiado reduce el aislamiento.
- **Secretos:** no incluir contraseñas en archivos de configuración versionados.

Aplicar mínimo privilegio, parches, respaldo, segmentación y monitoreo. La comodidad de un laboratorio no justifica desactivar controles en producción.

## 11. Verificar soporte de virtualización

### Windows

```powershell
systeminfo
Get-ComputerInfo -Property HyperV*
Get-CimInstance Win32_Processor |
  Select-Object Name, NumberOfCores, NumberOfLogicalProcessors,
    VirtualizationFirmwareEnabled, VMMonitorModeExtensions,
    SecondLevelAddressTranslationExtensions
Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
```

`systeminfo` muestra los requisitos de Hyper-V: virtualización habilitada en firmware, VM Monitor Mode Extensions, SLAT y Data Execution Prevention. Si la virtualización está deshabilitada, se habilita en UEFI/BIOS.

### Linux

```bash
lscpu | grep -i virtualization
grep -m1 -o -E 'vmx|svm' /proc/cpuinfo
systemd-detect-virt
```

`vmx` indica Intel VT-x; `svm` indica AMD-V. `systemd-detect-virt` devuelve `none` en hardware físico o el nombre del hipervisor si el sistema ya es una VM. Para KVM:

```bash
sudo apt install cpu-checker
sudo kvm-ok
```

### Inventario del hipervisor

```powershell
Get-VMHost
Get-VM
Get-VMProcessor -VMName "SRV-DC01"
Get-VMMemory -VMName "SRV-DC01"
Get-VHD -Path "D:\VMs\SRV-DC01\SRV-DC01.vhdx"
```

Estos comandos confirman que el rol está activo y muestran el estado real de las VM. No basta con que la interfaz gráfica abra.

## 12. Caso empresarial: consolidar servidores de Andes

**Situación:** Andes tiene tres servidores físicos antiguos: DNS/DHCP, archivos y una aplicación de inventario. Consumen energía, no tienen garantía y ocupan espacio en el armario.

**Análisis:**

1. Inventariar CPU, RAM, disco y uso real de cada servidor.
2. Verificar licencias y compatibilidad de las aplicaciones.
3. Elegir un host con suficientes núcleos, RAM y almacenamiento.
4. Crear VM con recursos ajustados y discos fijos o dinámicos monitoreados.
5. Migrar un servicio a la vez, con ventana de mantenimiento y respaldo.
6. Probar DNS, DHCP y acceso a archivos antes de apagar el servidor físico.
7. Documentar IP, nombres, MAC y dependencias.
8. Mantener un plan de reversión hasta validar una semana de operación.

**Resultado esperado:** tres VM en un host, respaldo configurado, monitoreo de capacidad y un plan de recuperación. La consolidación no es solo "mover a virtual"; implica licencias, red, backup y operación.

## 13. Buenas prácticas

- Documentar el inventario antes de crear la primera VM.
- Reservar recursos para el host; no asignar el 100 %.
- Usar discos fijos en servidores críticos y dinámicos en laboratorio con monitoreo.
- Nombrar VM con un estándar: `SRV-DC01`, `SRV-FS01`, `CL01`.
- Usar redes internas para laboratorios y NAT para salida controlada.
- Instalar herramientas del invitado para reloj, drivers y apagado ordenado.
- Tomar checkpoint antes de cambios riesgosos y eliminarlo al validar.
- Exportar o respaldar la VM antes de actualizaciones mayores.
- Mantener el hipervisor y las VM parcheados.
- Revisar el espacio del datastore semanalmente.

## 14. Errores que debe evitar un profesional

- Creer que más vCPU siempre significa más velocidad.
- Asignar toda la RAM del host a las VM.
- Usar un único disco dinámico gigante para todo.
- Dejar snapshots activos como si fueran respaldos.
- Conectar un laboratorio a la red corporativa en modo puente.
- Clonar un controlador de dominio sin entender el riesgo de USN rollback.
- Instalar Docker Desktop en una empresa sin revisar licencia.
- Compartir imágenes con contraseñas incluidas.
- Ignorar la fecha y hora del invitado; afecta Kerberos y certificados.
- Eliminar una VM sin exportar o respaldar sus datos.

## 15. Preguntas de repaso

1. ¿Qué diferencia hay entre hipervisor tipo 1 y tipo 2?
2. ¿Por qué Hyper-V se considera tipo 1 si se instala como rol?
3. ¿Qué es una vCPU y cómo se relaciona con los núcleos físicos?
4. ¿Qué riesgos tiene sobreasignar memoria?
5. ¿Qué diferencia hay entre VHDX, VDI y VMDK?
6. ¿Cuándo usaría una red interna en lugar de una puente?
7. ¿Por qué un snapshot no es un respaldo?
8. ¿Qué requiere Windows 11 en una VM de generación 2?
9. ¿Qué comandos verifican VT-x/AMD-V en Windows y Linux?
10. ¿Qué debe incluir el inventario de una VM?

## 16. Referencias

- [Microsoft Learn — Hyper-V overview](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/hyper-v-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Hyper-V architecture](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/architecture) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Hyper-V processor and memory](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/dynamic-memory) — Documentación oficial. Consultado: 2026-12-11.
- [Oracle VM VirtualBox — User Manual](https://www.virtualbox.org/manual/) — Documentación oficial. Consultado: 2026-12-11.
- [VMware Workstation Pro — Documentation](https://techdocs.broadcom.com/us/en/vmware-cis/desktop-hypervisors/workstation-pro.html) — Documentación oficial. Consultado: 2026-12-11.
- [NIST SP 800-125 — Guide to Security for Full Virtualization Technologies](https://csrc.nist.gov/pubs/sp/800/125/final) — Documento oficial. Consultado: 2026-12-11.
- [Linux man-pages — lscpu(1)](https://man7.org/linux/man-pages/man1/lscpu.1.html) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Windows Server licensing](https://learn.microsoft.com/en-us/windows-server/get-started/windows-server-licensing) — Documentación oficial. Consultado: 2026-12-11.

## 17. Navegación

- [README del módulo](README.md)
- [Siguiente lección: laboratorios, redes y snapshots](02-laboratorios-redes-snapshots.md)
- [Laboratorio del módulo](LABORATORIO.md)
