# Entornos de práctica

Este documento describe el laboratorio base del bootcamp: hardware, hipervisor, máquinas virtuales, redes, almacenamiento, credenciales y organización. El objetivo es que todos los módulos se puedan practicar en un equipo personal sin comprar servidores físicos.

---

## 1. Requisitos del equipo anfitrión (host)

| Recurso | Mínimo | Recomendado | Observación |
|---|---|---|---|
| CPU | 4 núcleos con VT-x/AMD-V | 8 núcleos / 16 hilos | La virtualización debe estar habilitada en UEFI |
| RAM | 16 GB | 32 GB | 16 GB permite 2–3 VMs simultáneas |
| Disco | 250 GB SSD libre | 500 GB SSD/NVMe | Los discos virtuales crecen rápido; reserva espacio |
| Red | Ethernet o Wi-Fi estable | Ethernet | Para laboratorios de red se recomienda cable |
| Sistema host | Windows 11 Pro, Linux o macOS | Windows 11 Pro | Pro permite Hyper-V y RSAT |
| Pantalla | 1920×1080 | 2 monitores | Útil para consola + documentación |

### Verificar virtualización

Windows:

```powershell
Get-ComputerInfo -Property "HyperV*"
Get-CimInstance Win32_Processor | Select-Object Name, VirtualizationFirmwareEnabled, SecondLevelAddressTranslationExtensions
```

Linux:

```bash
grep -E -c '(vmx|svm)' /proc/cpuinfo
lscpu | grep Virtualization
```

Si la virtualización está deshabilitada, entra a la UEFI/BIOS y habilita **Intel VT-x**, **Intel Virtualization Technology** o **AMD-V/SVM**. En equipos corporativos puede estar bloqueada por política; no la fuerces sin autorización.

---

## 2. Elección del hipervisor

| Escenario | Hipervisor sugerido | Motivo |
|---|---|---|
| Equipo Windows 11 Pro, laboratorio Microsoft | Hyper-V | Integración nativa, buena gestión de red y snapshots |
| Equipo Windows Home o Linux | VirtualBox | Gratuito, multiplataforma, fácil de instalar |
| Mayor rendimiento gráfico o USB | VMware Workstation Pro | Buena compatibilidad y herramientas de invitado |
| Servidor dedicado de laboratorio | Proxmox VE | Bare-metal, consola web, contenedores y VMs |

**Regla importante:** Hyper-V, VirtualBox y VMware pueden entrar en conflicto por la virtualización por hardware. Elige uno como principal. Si necesitas Hyper-V y VirtualBox, desactiva Hyper-V al usar VirtualBox o configura cuidadosamente la virtualización anidada.

### Desactivar Hyper-V temporalmente (Windows)

```powershell
# Ejecutar como administrador y reiniciar
Disable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
bcdedit /set hypervisorlaunchtype off
```

Para volver a habilitarlo:

```powershell
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
bcdedit /set hypervisorlaunchtype auto
```

> Desactivar Hyper-V afecta a WSL2, Docker Desktop, Sandbox y Credential Guard. Úsalo solo en un equipo de laboratorio.

---

## 3. Inventario de máquinas virtuales

| VM | Rol | Sistema | vCPU | RAM | Disco | Red | IP |
|---|---|---|---|---|---|---|---|
| `SRV-DC01` | Controlador de dominio, DNS, DHCP | Windows Server 2022/2025 | 2 | 3 GB | 60 GB | LAB-NET | 192.168.10.10 |
| `SRV-FS01` | Servidor de archivos, cuotas, respaldo | Windows Server 2022/2025 | 2 | 2 GB | 80 GB + disco de datos 40 GB | LAB-NET | 192.168.10.11 |
| `SRV-APP01` | Servidor de aplicaciones / GLPI | Ubuntu Server 24.04 | 2 | 4 GB | 60 GB | LAB-NET | 192.168.10.12 |
| `CLIENT-W11` | Estación de trabajo | Windows 11 Pro | 2 | 4 GB | 60 GB | LAB-NET | DHCP |
| `CLIENT-W10` | Estación heredada (opcional) | Windows 10 | 2 | 3 GB | 50 GB | LAB-NET | DHCP |
| `LINUX-01` | Servidor Linux de prácticas | Ubuntu Server 24.04 | 2 | 2 GB | 30 GB | LAB-NET | 192.168.10.20 |
| `MON-01` | Zabbix + Grafana | Ubuntu Server 24.04 | 2 | 4 GB | 60 GB | LAB-NET | 192.168.10.30 |
| `HELPDESK-01` | GLPI | Ubuntu Server 24.04 | 2 | 4 GB | 40 GB | LAB-NET | 192.168.10.40 |

**Con 16 GB de RAM** no ejecutes todas a la vez. Secuencia sugerida:

1. `SRV-DC01` + `CLIENT-W11` (6–7 GB).
2. `SRV-FS01` + `CLIENT-W11` (6 GB).
3. `LINUX-01` + `HELPDESK-01` (6 GB).
4. `MON-01` + un host a monitorear (6–8 GB).

Con 32 GB puedes mantener el laboratorio completo encendido.

---

## 4. Redes virtuales

### Diseño lógico

```mermaid
flowchart TB
  subgraph HOST[Equipo anfitrión]
    NIC[Adaptador físico]
    VSW[Switch virtual LAB-NET]
    NAT[Red NAT para actualizaciones]
  end
  subgraph LAB[Laboratorio 192.168.10.0/24]
    DC[SRV-DC01 .10]
    FS[SRV-FS01 .11]
    APP[SRV-APP01 .12]
    W11[CLIENT-W11 DHCP]
    LX[LINUX-01 .20]
    MON[MON-01 .30]
    HD[HELPDESK-01 .40]
  end
  NIC --> NAT
  NAT --> VSW
  VSW --> DC & FS & APP & W11 & LX & MON & HD
```

### Tipos de adaptador

| Tipo | Uso | Ventaja | Precaución |
|---|---|---|---|
| **NAT** | Salida a Internet para actualizaciones | Aísla el laboratorio de la LAN real | Las VMs no son visibles desde la LAN |
| **Interna / host-only** | Comunicación entre VMs y con el host | Entorno controlado | Requiere configurar IP y router si se necesita Internet |
| **Puente (bridged)** | La VM aparece en la LAN física | Útil para probar DHCP o acceso desde otro equipo | Expone la VM a la red real; úsalo con cuidado |

**Configuración recomendada:**

- Un adaptador **NAT** para descargar actualizaciones.
- Un adaptador **interno** (`LAB-NET`) para el dominio y las prácticas.
- Opcional: un adaptador **host-only** para administrar las VMs desde el equipo anfitrión.

En VirtualBox: `Archivo → Herramientas → Administrador de red` para crear la red NAT y la red solo-anfitrión. En Hyper-V: `Administrador de Hyper-V → Administrador de conmutadores virtuales`.

### Direccionamiento del laboratorio

| Elemento | Valor |
|---|---|
| Red | `192.168.10.0/24` |
| Máscara | `255.255.255.0` |
| Gateway (según diseño) | `192.168.10.1` |
| DNS | `192.168.10.10` |
| Rango DHCP | `192.168.10.100–192.168.10.200` |
| Exclusión | `192.168.10.1–192.168.10.99` |
| Dominio | `andes.local` |
| Sede secundaria (simulada) | `192.168.20.0/24` |

Reserva las primeras 99 direcciones para servidores, impresoras, switches y equipos de infraestructura.

---

## 5. Preparación del controlador de dominio

Antes de instalar AD DS:

1. Asignar IP estática `192.168.10.10/24`.
2. Configurar DNS preferido `127.0.0.1` o `192.168.10.10`.
3. Configurar nombre `SRV-DC01`.
4. Sincronizar la hora (en laboratorio, `w32tm /resync`).
5. Verificar que el equipo no esté unido a otro dominio.
6. Instalar el rol AD DS y promover el bosque `andes.local`.

```powershell
# Ejemplo de configuración de red
New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 192.168.10.10 -PrefixLength 24 -DefaultGateway 192.168.10.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 192.168.10.10

# Instalación del rol
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools

# Promoción del bosque (ejecutar en PowerShell como administrador)
Install-ADDSForest -DomainName "andes.local" -DomainNetbiosName "ANDES" -InstallDns -Force
```

> La promoción reinicia el servidor. Guarda el snapshot antes. No uses `-Force` en producción sin revisar el impacto.

---

## 6. Medios de instalación y licencias

| Producto | Medio | Licencia de laboratorio |
|---|---|---|
| Windows 11 | ISO oficial + Rufus/Ventoy | Licencia del equipo o evaluación |
| Windows Server | ISO de Evaluation Center | 180 días; se puede rearmar un número limitado de veces |
| Ubuntu Server | ISO oficial | Libre |
| Debian | ISO netinst | Libre |
| Herramientas | Descarga oficial | Según tabla en `HERRAMIENTAS.md` |

Buenas prácticas:

- Guarda las ISO en una carpeta fuera de las VMs.
- Verifica el hash SHA-256 cuando el fabricante lo publique.
- No descargues imágenes de sitios no oficiales.
- Documenta la versión exacta (por ejemplo, Windows Server 2022 21H2, Ubuntu 24.04.1).

---

## 7. Almacenamiento del laboratorio

- Usa discos virtuales de tamaño fijo o asignación dinámica según espacio disponible.
- Separa el disco del sistema del disco de datos en `SRV-FS01` para practicar RAID y cuotas.
- En VirtualBox, los discos `.vdi`; en Hyper-V, `.vhdx`; en VMware, `.vmdk`.
- No guardes las VMs en OneDrive o en una carpeta sincronizada: la sincronización corrompe discos virtuales en uso.
- Excluye la carpeta de VMs del antivirus del host si notas lentitud extrema (solo en laboratorio).
- Deja al menos 20 % de espacio libre en el disco del host.

---

## 8. Snapshots y línea base

### Política

- Snapshot **BASE-LIMPIA** después de instalar el sistema operativo y las herramientas de integración.
- Snapshot **PRE-CAMBIO** antes de instalar un rol, cambiar red o aplicar GPO.
- Snapshot **POST-LAB** al terminar un laboratorio exitoso.
- Elimina snapshots antiguos: consumen espacio y degradan el rendimiento.

### Ejemplo en Hyper-V

```powershell
Checkpoint-VM -Name "SRV-DC01" -SnapshotName "PRE-ADDS"
Get-VMSnapshot -VMName "SRV-DC01"
Restore-VMSnapshot -VMName "SRV-DC01" -Name "PRE-ADDS" -Confirm:$false
```

### Ejemplo en VirtualBox

```powershell
VBoxManage snapshot "SRV-DC01" take "PRE-ADDS"
VBoxManage snapshot "SRV-DC01" list
VBoxManage snapshot "SRV-DC01" restore "PRE-ADDS"
```

> Un snapshot no reemplaza un backup. Si el disco virtual se corrompe, el snapshot puede ser inservible. Exporta o copia las VMs terminadas a un disco externo.

---

## 9. Credenciales de laboratorio

- No uses contraseñas reales de trabajo, correo o banca.
- No reutilices la contraseña del equipo anfitrión.
- Define una contraseña única para el laboratorio y guárdala en un gestor de contraseñas.
- En los documentos, usa el marcador `[LAB-PASSWORD]` en lugar de la contraseña real.
- Cambia las contraseñas por defecto de GLPI, Zabbix, Grafana y las aplicaciones que instales.
- El laboratorio debe estar aislado: no expongas RDP, SSH, GLPI ni Zabbix a Internet.

Ejemplo de creación de contraseña segura para el laboratorio (PowerShell):

```powershell
$LabPassword = Read-Host "Contraseña de laboratorio" -AsSecureString
```

---

## 10. Fases del laboratorio

| Fase | Semanas | Infraestructura activa |
|---|---|---|
| F1 — Base | 1–3 | Host + hipervisor + VM Windows cliente |
| F2 — Red y servidores | 4–8 | DC01, FS01, cliente unido al dominio |
| F3 — Servicios | 9–12 | Linux, GLPI, Microsoft 365, impresora |
| F4 — Operación | 13–16 | Zabbix, respaldos, monitoreo, documentación |

Cada fase debe terminar con las VMs apagadas, snapshots nombrados y documentación actualizada.

---

## 11. Problemas frecuentes del entorno

| Síntoma | Causa probable | Solución |
|---|---|---|
| La VM va muy lenta | Poca RAM asignada o disco del host lleno | Apagar VMs innecesarias, liberar espacio, asignar recursos |
| No hay Internet en la VM | Adaptador NAT desconectado o DNS incorrecto | Revisar adaptador, `ipconfig /all`, probar `ping 8.8.8.8` |
| No se ven las VMs entre sí | Adaptadores en redes distintas | Conectar todas a `LAB-NET` |
| El dominio no resuelve | DNS del cliente apunta al router | Configurar DNS `192.168.10.10` |
| Hora desincronizada | Integración de servicios o zona horaria | Sincronizar con el DC y configurar zona |
| Suspendida la VM y falla la red | Cambio de red del host | Reiniciar la VM y revisar adaptador |
| Disco virtual sin espacio | Snapshots acumulados | Consolidar/eliminar snapshots y ampliar disco |
| Conflicto Hyper-V/VirtualBox | Hypervisor de Windows activo | Usar un solo hipervisor o desactivar Hyper-V |

---

## 12. Limpieza y cierre

1. Apagar las VMs de forma ordenada (`shutdown /s /t 0` o `sudo shutdown -h now`).
2. Guardar snapshots finales si el laboratorio quedó operativo.
3. Documentar cambios, credenciales de laboratorio (en gestor) y pendientes.
4. Eliminar recursos cloud y comprobar que no queden discos ni IPs facturables.
5. Exportar una copia de las VMs a un disco externo si necesitas conservarlas.
6. No dejes servicios escuchando en `0.0.0.0` ni puertos abiertos al exterior.

---

## 13. Escenarios de práctica reutilizables

- **Nuevo ingreso:** crear usuario en AD, preparar equipo, asignar licencia, configurar correo y Teams, entregar acta.
- **Falla de red:** el cliente no obtiene IP; diagnosticar DHCP, switch virtual y firewall.
- **Permisos:** un usuario no accede a una carpeta; revisar grupos, NTFS y SMB.
- **Impresión:** la impresora aparece sin conexión; revisar spooler, IP, cola y driver.
- **Seguridad:** un usuario reporta un correo sospechoso; analizar cabeceras, aislar el equipo y documentar.
- **Respaldo:** restaurar un archivo borrado y medir el RTO real del laboratorio.
- **Monitoreo:** apagar un servicio y comprobar que Zabbix genera la alerta.
- **Documentación:** actualizar el diagrama de red y el registro de IP después de un cambio.

Estos escenarios se repiten en distintos módulos con más profundidad y constituyen la base del portafolio.
