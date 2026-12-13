# Herramientas del bootcamp

Selección de software para estudiar y practicar. Prioriza herramientas gratuitas, de código abierto o versiones de evaluación. **No se promueve el uso de software pirata ni de claves de licencia no autorizadas.**

> Los requisitos y licencias pueden cambiar. Verifica siempre el sitio oficial antes de instalar. Fecha de referencia: 2026-12-11.

---

## 1. Sistemas operativos

| Herramienta | Propósito | Licenciamiento | Requisitos | Enlace oficial |
|---|---|---|---|---|
| Windows 11 | Estación de trabajo de práctica | Comercial; el equipo debe tener licencia | 4 GB RAM, 64 GB disco, UEFI, TPM 2.0 | [Especificaciones](https://www.microsoft.com/windows/windows-11-specifications) |
| Windows 10 | Práctica de soporte heredado | Comercial; fin de soporte general el 14/10/2025 | 4 GB RAM, 64 GB disco | [Soporte](https://support.microsoft.com/windows) |
| Windows Server 2022/2025 | Servicios de dominio, archivos, DNS, DHCP | Evaluación de 180 días; licencia por núcleo para producción | 2 GB+ RAM, 32 GB+ disco | [Evaluation Center](https://www.microsoft.com/evalcenter/) |
| Ubuntu Server 24.04 LTS | Servidor Linux de práctica | Open source (GPL y otras) | 2 GB RAM, 25 GB disco | [Ubuntu Server](https://ubuntu.com/download/server) |
| Debian 12/13 | Servidor Linux estable | Open source | 2 GB RAM, 20 GB disco | [Debian](https://www.debian.org/download) |
| Linux Mint | Escritorio Linux para soporte | Open source | 4 GB RAM, 25 GB disco | [Linux Mint](https://linuxmint.com/download.php) |

**Consejo:** no instales Windows 10 como base si tu equipo es nuevo; úsalo solo en una VM para practicar soporte de sistemas heredados.

---

## 2. Virtualización

| Herramienta | Tipo | Licenciamiento | Uso recomendado |
|---|---|---|---|
| VirtualBox 7.x | Hipervisor tipo 2 | Open source (GPLv3); Extension Pack con licencia PUEL | Laboratorios en Windows/Linux, redes internas y snapshots |
| VMware Workstation Pro | Hipervisor tipo 2 | Comercial; versión de evaluación | Laboratorios con buen rendimiento gráfico |
| Hyper-V | Hipervisor tipo 1 (en Windows Pro/Enterprise) | Incluido con Windows | Laboratorios nativos de Windows Server |
| Proxmox VE | Hipervisor tipo 1 | Open source (AGPL) | Servidor de laboratorio dedicado |

- [VirtualBox Manual](https://www.virtualbox.org/manual/)
- [VMware Documentation](https://docs.vmware.com/)
- [Hyper-V](https://learn.microsoft.com/windows-server/virtualization/hyper-v/)
- [Proxmox VE](https://pve.proxmox.com/pve-docs/)

**No ejecutes Hyper-V y VirtualBox al mismo tiempo** si comparten la virtualización por hardware; desactiva Hyper-V o usa solo un hipervisor durante el laboratorio. En Windows 11, características como WSL2, Docker Desktop y Sandbox también usan la plataforma de virtualización.

---

## 3. Redes

| Herramienta | Propósito | Licenciamiento | Enlace |
|---|---|---|---|
| Cisco Packet Tracer | Simulación de switches, routers, VLAN | Gratuito para estudiantes de NetAcad | [Packet Tracer](https://www.netacad.com/courses/packet-tracer) |
| Wireshark | Captura y análisis de tráfico | Open source (GPL) | [Wireshark](https://www.wireshark.org/download.html) |
| Nmap | Descubrimiento de hosts y puertos | Open source (GPL) / licencia comercial NPSL | [Nmap](https://nmap.org/download.html) |
| PuTTY | Cliente SSH/Telnet/serial | Open source (MIT) | [PuTTY](https://www.putty.org/) |
| OpenSSH | Cliente y servidor SSH | Open source | [OpenSSH](https://www.openssh.com/) |
| draw.io / diagrams.net | Diagramas de red | Gratuito; código abierto (Apache 2.0) | [diagrams.net](https://www.diagrams.net/) |

**Uso responsable:** Nmap y Wireshark solo sobre redes propias o con autorización escrita. No escanear redes de terceros.

---

## 4. Administración Windows y Microsoft 365

| Herramienta | Propósito | Licenciamiento | Enlace |
|---|---|---|---|
| PowerShell 7 | Automatización multiplataforma | Open source (MIT) | [PowerShell](https://learn.microsoft.com/powershell/) |
| Windows Admin Center | Administración de servidores | Gratuito | [WAC](https://learn.microsoft.com/windows-server/manage/windows-admin-center/overview) |
| RSAT | Herramientas de administración remota | Gratuito | [RSAT](https://learn.microsoft.com/windows-server/remote/remote-server-administration-tools) |
| Microsoft 365 | Correo, Teams, SharePoint, OneDrive | Suscripción por usuario | [Microsoft 365](https://www.microsoft.com/microsoft-365) |
| Microsoft Intune | Gestión de dispositivos | Suscripción (incluida en planes empresariales) | [Intune](https://learn.microsoft.com/mem/intune/) |
| Microsoft Entra ID | Identidad en la nube | Plan gratuito limitado; planes de pago | [Entra](https://learn.microsoft.com/entra/) |
| Azure CLI | Administración de Azure | Gratuito; consume recursos facturables | [Azure CLI](https://learn.microsoft.com/cli/azure/) |

**Laboratorio sin costo:** usa una suscripción de prueba o la capa gratuita, define un presupuesto y elimina los recursos al terminar. No introduzcas datos reales de usuarios.

---

## 5. Mesa de ayuda e inventario

| Herramienta | Propósito | Licenciamiento | Enlace |
|---|---|---|---|
| GLPI | ITSM, helpdesk, inventario, CMDB | Open source (GPLv3) | [GLPI](https://glpi-project.org/) |
| Zammad | Mesa de ayuda y base de conocimiento | Open source (AGPL) | [Zammad](https://zammad.org/) |
| Jira Service Management | ITSM en la nube | Comercial, plan gratuito limitado | [Atlassian](https://www.atlassian.com/software/jira/service-management) |
| ServiceNow | ITSM empresarial | Comercial | [ServiceNow](https://www.servicenow.com/) |
| Freshservice | ITSM en la nube | Comercial, prueba | [Freshservice](https://www.freshworks.com/freshservice/) |
| Snipe-IT | Inventario de activos | Open source (AGPL) | [Snipe-IT](https://snipeitapp.com/) |
| GLPI Inventory | Inventario automatizado | Open source | [GLPI](https://glpi-project.org/) |

Para el bootcamp se prioriza **GLPI** por ser gratuito, ampliable y muy usado en Perú y Latinoamérica. Se puede desplegar con Docker Compose o sobre LAMP.

---

## 6. Monitoreo

| Herramienta | Propósito | Licenciamiento | Enlace |
|---|---|---|---|
| Zabbix | Monitoreo de servidores y red | Open source (GPLv2) | [Zabbix](https://www.zabbix.com/) |
| Grafana | Dashboards y visualización | Open source (AGPLv3); edición Enterprise comercial | [Grafana](https://grafana.com/) |
| PRTG | Monitoreo de red | Comercial; versión gratuita hasta 100 sensores | [PRTG](https://www.paessler.com/prtg) |
| Prometheus | Métricas y alertas | Open source (Apache 2.0) | [Prometheus](https://prometheus.io/) |
| Net-SNMP | Agente y utilidades SNMP | Open source | [Net-SNMP](http://www.net-snmp.org/) |

---

## 7. Seguridad defensiva

| Herramienta | Propósito | Licenciamiento | Enlace |
|---|---|---|---|
| Microsoft Defender | Antivirus y EDR integrado | Incluido en Windows; funciones avanzadas con licencia | [Defender](https://learn.microsoft.com/defender/) |
| Windows Firewall | Firewall de host | Incluido en Windows | [Firewall](https://learn.microsoft.com/windows/security/operating-system-security/network-security/windows-firewall/) |
| BitLocker | Cifrado de disco | Incluido en Windows Pro/Enterprise | [BitLocker](https://learn.microsoft.com/windows/security/operating-system-security/data-protection/bitlocker/) |
| Wireshark | Análisis de tráfico | Open source | [Wireshark](https://www.wireshark.org/) |
| Nmap | Inventario y auditoría autorizada | Open source/comercial | [Nmap](https://nmap.org/) |
| Microsoft Safety Scanner | Análisis puntual de malware | Gratuito | [Safety Scanner](https://learn.microsoft.com/microsoft-365/security/intelligence/safety-scanner-download) |

No se incluyen herramientas de explotación, cracking de contraseñas ni evasión de controles. El enfoque del bootcamp es defensivo.

---

## 8. Automatización

| Herramienta | Propósito | Licenciamiento | Enlace |
|---|---|---|---|
| PowerShell 7 | Scripts de administración | Open source | [PowerShell](https://learn.microsoft.com/powershell/) |
| Visual Studio Code | Editor de scripts | Gratuito (Microsoft) | [VS Code](https://code.visualstudio.com/) |
| Git | Control de versiones | Open source (GPLv2) | [Git](https://git-scm.com/) |
| Python 3 | Automatización y APIs | Open source (PSF) | [Python](https://www.python.org/) |
| Bash | Shell de Linux | Open source (GPL) | [GNU Bash](https://www.gnu.org/software/bash/) |

---

## 9. Cloud

| Proveedor | Servicios de práctica | Licenciamiento | Enlace |
|---|---|---|---|
| Microsoft Azure | VM, red virtual, almacenamiento, Entra ID | Pago por uso; créditos de prueba | [Azure](https://azure.microsoft.com/free/) |
| AWS | EC2, S3, VPC, IAM | Pago por uso; capa gratuita con límites | [AWS](https://aws.amazon.com/free/) |
| Google Cloud | Compute Engine, Cloud Storage, VPC | Pago por uso; créditos de prueba | [GCP](https://cloud.google.com/free) |

**Control de costos:** crea un presupuesto con alertas, usa la región más cercana permitida, apaga las VM cuando no las uses y elimina los grupos de recursos al terminar.

---

## 10. Hardware y diagnóstico

| Herramienta | Propósito | Licenciamiento | Enlace |
|---|---|---|---|
| MemTest86 | Prueba de RAM | Versión gratuita; Pro de pago | [MemTest86](https://www.memtest86.com/) |
| CrystalDiskInfo | Estado SMART | Gratuito | [CrystalDiskInfo](https://crystalmark.info/en/software/crystaldiskinfo/) |
| CrystalDiskMark | Rendimiento de disco | Gratuito | [CrystalDiskMark](https://crystalmark.info/en/software/crystaldiskmark/) |
| HWiNFO | Sensores y componentes | Gratuito para uso personal | [HWiNFO](https://www.hwinfo.com/) |
| Rufus | USB de arranque | Open source (GPLv3) | [Rufus](https://rufus.ie/) |
| Ventoy | USB multiboot | Open source (GPLv3) | [Ventoy](https://www.ventoy.net/) |

**Herramientas integradas de Windows:** Administrador de dispositivos, Administrador de discos, Visor de eventos, Monitor de rendimiento, Diagnóstico de memoria de Windows (`mdsched.exe`), `chkdsk`, `sfc`, `DISM`.

---

## 11. Documentación

| Herramienta | Propósito | Licenciamiento | Enlace |
|---|---|---|---|
| Markdown | Documentación en texto plano | Formato abierto | [Markdown Guide](https://www.markdownguide.org/) |
| Mermaid | Diagramas como código | Open source (MIT) | [Mermaid](https://mermaid.js.org/) |
| diagrams.net | Diagramas visuales | Gratuito/open source | [diagrams.net](https://www.diagrams.net/) |
| Git | Versionado de documentos | Open source | [Git](https://git-scm.com/) |
| Obsidian / VS Code | Edición y organización | Gratuito para uso personal | [Obsidian](https://obsidian.md/) / [VS Code](https://code.visualstudio.com/) |

---

## 12. Matriz de decisión rápida

| Necesidad | Herramienta sugerida |
|---|---|
| Practicar Active Directory sin servidor físico | Hyper-V o VirtualBox + Windows Server evaluación |
| Simular una red con VLAN y routing | Cisco Packet Tracer |
| Analizar por qué un equipo no navega | `ipconfig`, `ping`, `nslookup`, Wireshark |
| Gestionar tickets e inventario | GLPI |
| Inventariar equipos sin dominio | Snipe-IT o script PowerShell + CSV |
| Monitorear servidores y switches | Zabbix + SNMP |
| Visualizar métricas | Grafana |
| Automatizar altas de usuarios | PowerShell + RSAT |
| Documentar la infraestructura | Markdown + Mermaid + Git |

---

## 13. Buenas prácticas de instalación

- Descarga siempre desde el sitio oficial y verifica la firma o el hash cuando esté disponible.
- Instala en una VM o en un equipo de laboratorio, no en tu equipo de trabajo principal.
- Registra versión, licencia y fecha de instalación en tu inventario personal.
- Desactiva o elimina las herramientas que no uses para reducir superficie de ataque.
- No compartas archivos ISO ni licencias fuera de los términos permitidos.
- Antes de una práctica riesgosa, toma un snapshot y documenta cómo revertir.
