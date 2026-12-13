# Glosario de términos y acrónimos

Definiciones breves orientadas al trabajo de soporte de TI. La columna **Módulo** indica dónde se desarrolla el concepto. La primera aparición de un acrónimo en el material siempre se explica.

| Término | Definición | Módulo |
|---|---|---|
| **Active Directory (AD)** | Servicio de directorio de Microsoft para administrar usuarios, equipos, grupos y políticas en un dominio Windows. | 07 |
| **AD DS** | Active Directory Domain Services: rol de Windows Server que implementa el directorio y la autenticación del dominio. | 07 |
| **AES** | Advanced Encryption Standard: algoritmo de cifrado simétrico usado, entre otros, por BitLocker y TLS. | 11 |
| **Agente** | Software instalado en un equipo que recopila datos o ejecuta acciones para una plataforma central (inventario, monitoreo, EDR). | 17, 18 |
| **Alerta** | Notificación generada cuando una métrica supera un umbral o se cumple una condición definida. | 18 |
| **Antivirus** | Software que detecta y bloquea malware mediante firmas y análisis heurístico. | 11 |
| **APT** | Advanced Persistent Threat: actor con recursos y persistencia que ataca de forma sostenida; también *Advanced Package Tool* en Debian/Ubuntu. El contexto distingue el significado. | 09, 11 |
| **ARP** | Address Resolution Protocol: obtiene la dirección MAC asociada a una IPv4 dentro de la LAN. | 04 |
| **Backup** | Copia de datos o sistemas para restaurarlos ante pérdida, corrupción o desastre. | 13 |
| **BitLocker** | Cifrado de volumen de Windows que protege los datos en reposo, especialmente en equipos portátiles. | 11 |
| **BIOS** | Basic Input/Output System: firmware heredado que inicializa el hardware y arranca el sistema operativo. | 02 |
| **BSOD** | Blue Screen of Death: pantalla azul de Windows que indica un error crítico del kernel. | 03, 05 |
| **CIDR** | Classless Inter-Domain Routing: notación de prefijo de red, por ejemplo `192.168.10.0/24`. | 04 |
| **CIM** | Common Information Model: modelo estándar para representar recursos del sistema; PowerShell lo consulta con `Get-CimInstance`. | 15 |
| **CMDB** | Configuration Management Database: base de datos de elementos de configuración y sus relaciones. | 17 |
| **CMOS** | Chip de memoria que conserva la configuración básica y el reloj del equipo; su batería puede agotarse. | 02 |
| **CPU** | Central Processing Unit: procesador que ejecuta instrucciones. | 02 |
| **Cron** | Programador de tareas de Linux que ejecuta comandos según una expresión de fecha y hora. | 09 |
| **CSV** | Comma-Separated Values: formato de texto tabular usado para inventarios y reportes. | 15 |
| **DHCP** | Dynamic Host Configuration Protocol: asigna automáticamente IP, máscara, puerta de enlace y DNS a los clientes. | 04 |
| **DNS** | Domain Name System: traduce nombres de dominio en direcciones IP y localiza servicios. | 04 |
| **Docker** | Plataforma de contenedores que empaqueta aplicaciones y sus dependencias. | 12 |
| **Dominio** | Conjunto de cuentas, equipos y recursos administrados por un controlador de dominio. | 07 |
| **EDR** | Endpoint Detection and Response: solución que detecta, investiga y responde a amenazas en endpoints. | 11 |
| **ESD** | Electrostatic Discharge: descarga electrostática que puede dañar componentes; se previene con pulsera y superficies adecuadas. | 02 |
| **Ethernet** | Estándar de red cableada IEEE 802.3, con velocidades de 100 Mbps a 100 Gbps o más. | 04 |
| **FHS** | Filesystem Hierarchy Standard: convención de directorios de Linux (`/etc`, `/var`, `/home`, etc.). | 09 |
| **Firmware** | Software grabado en hardware que controla su funcionamiento básico (BIOS, UEFI, controladoras). | 02 |
| **Firewall** | Control de tráfico que permite o bloquea conexiones según reglas. Puede ser de host o de red. | 04, 11 |
| **GPO** | Group Policy Object: objeto de política de grupo que aplica configuraciones a usuarios y equipos de un dominio. | 07 |
| **GPU** | Graphics Processing Unit: procesador gráfico, integrado o dedicado. | 02 |
| **GPT** | GUID Partition Table: esquema de particiones moderno, requerido por UEFI en discos grandes. | 03 |
| **Hipervisor** | Capa de software que crea y ejecuta máquinas virtuales; puede ser tipo 1 (bare-metal) o tipo 2 (sobre un SO). | 12 |
| **Hostname** | Nombre de un equipo en la red. | 03, 06 |
| **IaaS** | Infrastructure as a Service: infraestructura virtualizada (cómputo, red, almacenamiento) consumida como servicio. | 14 |
| **ICMP** | Internet Control Message Protocol: se usa en `ping` y mensajes de error de red. | 04 |
| **IMAP** | Internet Message Access Protocol: protocolo para leer correo manteniendo los mensajes en el servidor. | 04, 08 |
| **Incidente** | Interrupción no planificada o degradación de un servicio que requiere restauración. | 16 |
| **IP** | Internet Protocol: direccionamiento y enrutamiento de paquetes en redes. | 04 |
| **ITIL** | Marco de buenas prácticas para la gestión de servicios de TI. | 16 |
| **ITSM** | IT Service Management: gestión de servicios de TI, procesos, personas y herramientas. | 16 |
| **Kerberos** | Protocolo de autenticación basado en tickets, usado por Active Directory. | 07 |
| **LAN** | Local Area Network: red de área local, normalmente dentro de un edificio o campus. | 04 |
| **LDAP** | Lightweight Directory Access Protocol: protocolo de consulta y modificación de directorios. | 07 |
| **Licencia** | Derecho de uso de un software según sus términos; puede ser perpetua, por suscripción o por usuario/dispositivo. | 08, 17 |
| **MAC** | Media Access Control: dirección física de 48 bits de una interfaz de red. | 04 |
| **Malware** | Software malicioso: virus, gusanos, troyanos, spyware, ransomware, etc. | 11 |
| **MBR** | Master Boot Record: esquema de particiones heredado, limitado a discos de 2 TB y arranque BIOS. | 03 |
| **MFA** | Multi-Factor Authentication: autenticación con dos o más factores (algo que sabes, tienes o eres). | 08, 11 |
| **NAS** | Network Attached Storage: almacenamiento conectado a la red que comparte archivos por SMB/NFS. | 13 |
| **NAT** | Network Address Translation: traduce direcciones privadas a públicas; PAT traduce también puertos. | 04 |
| **NIC** | Network Interface Card: tarjeta o interfaz de red. | 02, 04 |
| **NTFS** | New Technology File System: sistema de archivos de Windows con permisos, cuotas y journaling. | 03 |
| **NVMe** | Non-Volatile Memory Express: protocolo de alta velocidad para SSD sobre PCIe. | 02 |
| **OSI** | Open Systems Interconnection: modelo de referencia de siete capas para comunicaciones de red. | 04 |
| **OU** | Organizational Unit: unidad organizativa de Active Directory para organizar y delegar administración. | 07 |
| **PaaS** | Platform as a Service: plataforma administrada para desplegar aplicaciones sin gestionar el sistema operativo. | 14 |
| **Parche** | Actualización que corrige errores o vulnerabilidades. | 03, 11 |
| **PAT** | Port Address Translation: variante de NAT que traduce puertos para compartir una IP pública. | 04 |
| **PowerShell** | Shell y lenguaje de automatización de Microsoft basado en objetos y cmdlets. | 15 |
| **PSU** | Power Supply Unit: fuente de alimentación del equipo. | 02 |
| **QoS** | Quality of Service: priorización de tráfico para voz, video o aplicaciones críticas. | 19 |
| **RAID** | Redundant Array of Independent Disks: combinación de discos para rendimiento y/o tolerancia a fallos. | 13 |
| **RAM** | Random Access Memory: memoria volátil de trabajo del sistema. | 02 |
| **RDP** | Remote Desktop Protocol: protocolo de escritorio remoto de Microsoft, puerto TCP 3389 por defecto. | 03 |
| **RPO** | Recovery Point Objective: cantidad máxima de datos que la organización puede perder, medida en tiempo. | 13 |
| **RTO** | Recovery Time Objective: tiempo máximo aceptable para restaurar un servicio. | 13 |
| **SAN** | Storage Area Network: red dedicada de almacenamiento de bloques, típicamente Fibre Channel o iSCSI. | 13 |
| **SATA** | Serial ATA: interfaz de almacenamiento para HDD y SSD de 2.5"/3.5". | 02 |
| **SID** | Security Identifier: identificador único de cuentas y grupos en Windows. | 07 |
| **SIP** | Session Initiation Protocol: señalización para establecer, modificar y terminar sesiones de voz/video sobre IP. | 19 |
| **SLA** | Service Level Agreement: acuerdo de nivel de servicio con tiempos y condiciones comprometidas. | 16 |
| **SMB** | Server Message Block: protocolo de compartición de archivos e impresoras en Windows; también Small and Medium Business según contexto. | 06 |
| **SMTP** | Simple Mail Transfer Protocol: envío y relay de correo electrónico. | 04, 08 |
| **SNMP** | Simple Network Management Protocol: protocolo para consultar y recibir alertas de dispositivos de red y servidores. | 18 |
| **SSD** | Solid State Drive: unidad de almacenamiento sin partes móviles, basada en memoria flash. | 02 |
| **SSH** | Secure Shell: acceso remoto cifrado a sistemas Linux/Unix, puerto TCP 22 por defecto. | 09 |
| **SSL/TLS** | Protocolos criptográficos que protegen comunicaciones; TLS es la versión moderna. | 04, 11 |
| **Subnetting** | División lógica de una red IP en subredes más pequeñas. | 04 |
| **Switch** | Dispositivo de capa 2 que conmuta tramas dentro de una LAN; los switches capa 3 también enrutan. | 04 |
| **Syslog** | Protocolo y formato estándar para enviar registros de eventos a un servidor central. | 18 |
| **TCP** | Transmission Control Protocol: transporte orientado a conexión, confiable y ordenado. | 04 |
| **Ticket** | Registro de una solicitud o incidente en una herramienta de mesa de ayuda. | 16 |
| **Troubleshooting** | Metodología estructurada para identificar, diagnosticar y resolver problemas. | 05 |
| **UEFI** | Unified Extensible Firmware Interface: firmware moderno que reemplaza a BIOS, con GPT y arranque seguro. | 02, 03 |
| **UPS** | Uninterruptible Power Supply: sistema de alimentación ininterrumpida con batería. | 02, 13 |
| **UTP** | Unshielded Twisted Pair: cable de par trenzado sin blindaje usado en redes Ethernet. | 04 |
| **VLAN** | Virtual Local Area Network: segmentación lógica de una LAN en dominios de broadcast separados. | 04 |
| **VM** | Virtual Machine: sistema completo emulado que ejecuta su propio sistema operativo sobre un hipervisor. | 12 |
| **VoIP** | Voice over IP: transmisión de voz mediante redes IP. | 19 |
| **VPN** | Virtual Private Network: túnel cifrado que conecta redes o usuarios remotos. | 04, 11 |
| **WAN** | Wide Area Network: red que conecta sedes o ubicaciones geográficamente separadas. | 04 |
| **WMI** | Windows Management Instrumentation: infraestructura de gestión y consulta del sistema Windows. | 15 |
| **Zabbix** | Plataforma de monitoreo open source para métricas, alertas y dashboards. | 18 |

---

## Siglas de soporte y gestión

| Sigla | Significado |
|---|---|
| **L1 / L2 / L3** | Niveles de soporte: atención inicial, especialización y experto/proveedor. |
| **SOP** | Standard Operating Procedure: procedimiento operativo estándar. |
| **KB** | Knowledge Base: base de conocimiento; también kilobyte según contexto. |
| **KPI** | Key Performance Indicator: indicador clave de desempeño. |
| **MTTR** | Mean Time To Repair/Resolve: tiempo medio de reparación o resolución. |
| **MTBF** | Mean Time Between Failures: tiempo medio entre fallas. |
| **RCA** | Root Cause Analysis: análisis de causa raíz. |
| **CMDB** | Configuration Management Database. |
| **CI** | Configuration Item: elemento de configuración registrado en la CMDB. |

---

## Cómo mantener este glosario

- Agregar un término cuando aparezca por primera vez en una lección y no esté definido.
- Usar la definición más precisa y breve posible; ampliar en la lección.
- No duplicar términos con definiciones contradictorias.
- Al cambiar una definición, revisar los módulos enlazados.
