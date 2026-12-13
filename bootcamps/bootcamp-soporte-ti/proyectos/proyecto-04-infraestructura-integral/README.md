# Proyecto 04 — Administración integral de infraestructura

Proyecto final de infraestructura para **Andes Soluciones S.A.C.**, una empresa de 80 usuarios con sede principal en Lima y sede secundaria en Arequipa. Integra red, servidores, Active Directory, Microsoft 365, permisos, impresoras, respaldos, seguridad, monitoreo, inventario, automatización, gestión de incidentes, documentación, mantenimiento preventivo y continuidad del negocio.

## 1. Introducción

Hasta ahora la empresa creció por acumulación: un router doméstico, servidores comprados según la urgencia, carpetas compartidas con permisos directos y respaldos que nadie probaba. El resultado es un entorno que funciona mientras no falle nada. Este proyecto reemplaza esa informalidad por una arquitectura documentada, segmentada y operable.

El alcance es deliberadamente amplio porque el rol de soporte de infraestructura en una pyme no se limita a un servidor. La misma persona diseña VLAN, crea usuarios, revisa respaldos, atiende incidentes, negocia licencias y explica a la gerencia qué riesgo existe si no se invierte. El proyecto entrena esa visión integral.

La empresa ficticia mantiene coherencia con los proyectos anteriores: dominio `andes.local`, red principal `192.168.10.0/24`, sede secundaria `192.168.20.0/24`, servidores `SRV-DC01` y `SRV-FS01`. La diferencia es que aquí se documenta la operación completa, no solo la construcción.

## 2. Objetivos de aprendizaje

1. Diseñar una LAN segmentada por VLAN para dos sedes y documentar el direccionamiento.
2. Dimensionar servidores, hosts de virtualización, almacenamiento y respaldo.
3. Integrar Active Directory con Microsoft 365 mediante identidad híbrida.
4. Definir permisos por área con grupos, mínimo privilegio y auditoría.
5. Operar impresoras, respaldos, seguridad y monitoreo con procedimientos.
6. Inventariar activos y automatizar tareas repetitivas.
7. Gestionar incidentes con prioridades, SLA y escalamiento.
8. Documentar la infraestructura, el mantenimiento preventivo y el plan de continuidad.
9. Validar la recuperación y demostrar los resultados con evidencia.

## 3. Conocimientos previos

- Redes: VLAN, trunk, routing inter-VLAN, DHCP relay y VPN site-to-site (módulo [04-redes](../../04-redes/)).
- Windows Server, AD DS, DNS, DHCP y GPO (módulos [06-windows-server](../../06-windows-server/) y [07-active-directory](../../07-active-directory/)).
- Microsoft 365: Exchange Online, Teams, SharePoint y Entra ID (módulo [08-microsoft-365](../../08-microsoft-365/)).
- Virtualización y servidores (módulos [12-virtualizacion](../../12-virtualizacion/) y [13-servidores-respaldos](../../13-servidores-respaldos/)).
- Seguridad, respaldos y monitoreo (módulos [11-ciberseguridad](../../11-ciberseguridad/) y [18-monitoreo-infraestructura](../../18-monitoreo-infraestructura/)).
- ITIL, inventario y documentación (módulos [16-itil-mesa-ayuda](../../16-itil-mesa-ayuda/), [17-inventario-activos](../../17-inventario-activos/) y [20-documentacion-tecnica](../../20-documentacion-tecnica/)).

## 4. Alcance y límites

**Incluido:**

- Arquitectura de red de dos sedes, VLAN, direccionamiento y VPN.
- Servidores físicos y virtuales, almacenamiento y respaldo.
- Active Directory, DNS, DHCP y GPO.
- Microsoft 365 Business Premium, Entra Connect, Exchange Online y Teams.
- Permisos de archivos, impresoras y cuotas.
- Seguridad: Defender, MFA, Conditional Access, BitLocker y LAPS.
- Monitoreo con Zabbix, inventario con GLPI y automatización con PowerShell.
- Gestión de incidentes, mantenimiento preventivo y continuidad.
- Documentación y validación.

**Excluido:**

- Compra y negociación de hardware.
- Desarrollo de aplicaciones internas.
- Telefonía IP de proveedor externo, salvo la VLAN y la QoS.
- Cumplimiento de normativas sectoriales específicas.
- Un centro de datos redundante con ubicación geográfica independiente.

## 5. Índice de documentos

1. [Arquitectura de red y servidores](01-arquitectura-red-servidores.md): topología, VLAN, direccionamiento, servidores, AD, M365, permisos, impresoras y respaldos.
2. [Operación, seguridad y respaldo](02-operacion-seguridad-respaldo.md): administración diaria, seguridad, respaldo, restauración y mantenimiento.
3. [Monitoreo, automatización y documentación](03-monitoreo-automatizacion-documentacion.md): Zabbix, scripts, inventario, incidentes, continuidad y cierre.

## 6. Mapa de contenidos

| Tema | Documento | Producto |
|---|---|---|
| Diagrama de red | 01 | Topología de dos sedes |
| VLAN y direccionamiento | 01 | Plan IP y tabla de VLAN |
| Servidores y virtualización | 01 | Inventario y dimensionamiento |
| Active Directory | 01 | OU, usuarios, grupos y GPO |
| Microsoft 365 | 01 | Licencias, dominios y sincronización |
| Permisos e impresoras | 01 | Matriz y colas de impresión |
| Respaldos | 01 y 02 | Política 3-2-1 y pruebas |
| Seguridad | 02 | Controles y respuesta |
| Monitoreo | 03 | Zabbix y alertas |
| Inventario y automatización | 03 | GLPI y scripts |
| Incidentes y continuidad | 03 | Runbooks y DRP |
| Documentación | 03 | Paquete final y acta |

## 7. Herramientas y licenciamiento

| Herramienta | Uso | Licenciamiento |
|---|---|---|
| Windows Server 2022/2025 | AD, archivos, respaldo | Licencia por núcleo + CAL |
| Windows 11 Pro | Estaciones | OEM o por volumen |
| Microsoft 365 Business Premium | Correo, Teams, Office, Intune, Defender | Suscripción por usuario |
| Entra Connect | Identidad híbrida | Gratuito con suscripción |
| Hyper-V | Virtualización | Incluido en Windows Server |
| Veeam Backup & Replication Community Edition | Respaldo de VM | Gratuito hasta 10 workloads |
| Zabbix | Monitoreo | GPLv2 |
| GLPI | Inventario y mesa de ayuda | GPLv3 |
| PowerShell 7 | Automatización | MIT |
| FortiGate / pfSense | Firewall y VPN | Licencia según modelo / open source |
| Switch L3 administrable | VLAN y routing | Licencia del fabricante |

Las licencias se registran con cantidad, vigencia y responsable. Microsoft 365 Business Premium incluye Intune y Defender for Business, lo que permite administrar endpoints sin una consola adicional.

## 8. Conceptos fundamentales

**VLAN y segmentación.** Una VLAN separa dominios de broadcast y permite aplicar políticas por tipo de tráfico. Los usuarios, servidores, voz, gestión e invitados no deben compartir la misma red. El routing inter-VLAN se hace en un switch L3 o en el firewall, con reglas explícitas.

**DHCP relay.** El cliente envía un broadcast DHCP; el router lo reenvía al servidor DHCP central. Así una sola consola administra los ámbitos de ambas sedes, con la posibilidad de DHCP local de contingencia.

**VPN site-to-site.** Un túnel IPsec entre los firewalls de Lima y Arequipa permite que las redes privadas se comuniquen como si estuvieran conectadas. El tráfico de usuarios a servidores cruza el túnel; el tráfico a Internet sale por el firewall local.

**Identidad híbrida.** Active Directory y Microsoft Entra ID comparten usuarios mediante Entra Connect. El usuario tiene una sola identidad para la red y para la nube. La sincronización de hash de contraseña permite autenticar en la nube sin exponer el controlador de dominio a Internet.

**3-2-1.** Tres copias de los datos, en dos medios distintos, con una copia fuera de la sede. Se complementa con una copia inmutable o fuera de línea para resistir ransomware.

**RTO y RPO.** RTO (Recovery Time Objective) es el tiempo máximo aceptable para restaurar un servicio. RPO (Recovery Point Objective) es la cantidad máxima de datos que se acepta perder. Se definen por servicio, no por tecnología.

## 9. Arquitectura

```mermaid
flowchart TB
  subgraph LIMA["Sede Lima — 55 usuarios"]
    ISP1["ISP principal<br/>300/150 Mbps"] --> FW1["Firewall Lima"]
    FW1 --> CORE1["Core L3"]
    CORE1 --> V10["VLAN 10 Usuarios<br/>192.168.10.0/24"]
    CORE1 --> V30["VLAN 30 Servidores<br/>192.168.30.0/24"]
    CORE1 --> V40["VLAN 40 Gestión<br/>192.168.40.0/24"]
    CORE1 --> V50["VLAN 50 Voz<br/>192.168.50.0/24"]
    CORE1 --> V60["VLAN 60 Invitados<br/>192.168.60.0/24"]
    CORE1 --> V70["VLAN 70 Impresoras/IoT<br/>192.168.70.0/24"]
    CORE1 --> HV["Hyper-V<br/>SRV-DC01 / FS01 / APP01<br/>BKP01 / MON01"]
  end
  subgraph AQP["Sede Arequipa — 25 usuarios"]
    ISP2["ISP secundario<br/>100/50 Mbps"] --> FW2["Firewall Arequipa"]
    FW2 --> CORE2["Switch L3"]
    CORE2 --> V110["VLAN 110 Usuarios<br/>192.168.20.0/24"]
    CORE2 --> V120["VLAN 120 Voz<br/>192.168.21.0/24"]
    CORE2 --> V130["VLAN 130 Invitados<br/>192.168.22.0/24"]
    CORE2 --> V140["VLAN 140 Servidores<br/>192.168.23.0/24"]
    V140 --> SRV2["SRV-DC02<br/>SRV-FS02"]
  end
  FW1 <-->|"IPsec site-to-site"| FW2
  FW1 --> M365["Microsoft 365<br/>Exchange / Teams / SharePoint"]
  FW2 --> M365
```

## 10. Plan de VLAN y direccionamiento

| Sede | VLAN | Nombre | Subred | Gateway | DHCP |
|---|---|---|---|---|---|
| Lima | 10 | Usuarios | 192.168.10.0/24 | 192.168.10.1 | SRV-DC01 |
| Lima | 30 | Servidores | 192.168.30.0/24 | 192.168.30.1 | Estático |
| Lima | 40 | Gestión | 192.168.40.0/24 | 192.168.40.1 | Estático / reservas |
| Lima | 50 | Voz | 192.168.50.0/24 | 192.168.50.1 | DHCP local |
| Lima | 60 | Invitados | 192.168.60.0/24 | 192.168.60.1 | Firewall |
| Lima | 70 | Impresoras/IoT | 192.168.70.0/24 | 192.168.70.1 | Reservas |
| Arequipa | 110 | Usuarios | 192.168.20.0/24 | 192.168.20.1 | SRV-DC01 vía relay |
| Arequipa | 120 | Voz | 192.168.21.0/24 | 192.168.21.1 | DHCP local |
| Arequipa | 130 | Invitados | 192.168.22.0/24 | 192.168.22.1 | Firewall |
| Arequipa | 140 | Servidores | 192.168.23.0/24 | 192.168.23.1 | Estático |

**Nota de evolución:** el laboratorio del [Proyecto 02](../proyecto-02-infraestructura-windows-server/README.md) ubicó `SRV-DC01` y `SRV-FS01` en `192.168.10.10` y `.11`. En este diseño integral los servidores se trasladan a la VLAN 30 y se renumeran. Si se reutiliza el laboratorio, se actualizan DNS, DHCP y referencias antes de aplicar el cambio.

## 11. Servidores

| Servidor | Rol | IP | vCPU / RAM | Disco | Ubicación |
|---|---|---|---|---|---|
| `SRV-DC01` | AD DS, DNS, DHCP, GPO | 192.168.30.10 | 4 / 8 GB | 100 GB | Lima |
| `SRV-FS01` | Archivos, impresión, quotas | 192.168.30.11 | 4 / 8 GB | 100 GB + 1 TB | Lima |
| `SRV-APP01` | ERP y aplicación interna | 192.168.30.12 | 4 / 16 GB | 200 GB | Lima |
| `SRV-BKP01` | Veeam, repositorio local | 192.168.30.13 | 4 / 8 GB | 100 GB + 4 TB | Lima |
| `SRV-MON01` | Zabbix, GLPI, utilidades | 192.168.30.14 | 4 / 8 GB | 200 GB | Lima |
| `SRV-DC02` | DC adicional, DNS | 192.168.23.10 | 2 / 4 GB | 80 GB | Arequipa |
| `SRV-FS02` | DFS Replica, archivos locales | 192.168.23.11 | 2 / 4 GB | 80 GB + 500 GB | Arequipa |

Los servidores de Lima se distribuyen en dos hosts Hyper-V para tolerar el fallo de un host. `SRV-DC02` en Arequipa mantiene autenticación y DNS locales si el túnel WAN cae. Los servicios críticos tienen réplica o respaldo, no solo un checkpoint.

## 12. Microsoft 365

| Componente | Configuración |
|---|---|
| Dominio | `andes.com.pe` verificado en Microsoft 365 |
| Licencias | 80 × Microsoft 365 Business Premium |
| Identidad | Entra Connect con sincronización de hash de contraseña |
| Correo | Exchange Online, buzones de 50 GB |
| Colaboración | Teams, SharePoint Online, OneDrive |
| Seguridad | MFA, Conditional Access, Defender for Business |
| Endpoints | Intune, BitLocker, Windows LAPS |
| Respaldo | Copia de terceros para Exchange/SharePoint/OneDrive |

El dominio interno `andes.local` no se usa como sufijo de correo. El UPN de los usuarios se alinea con `@andes.com.pe` para evitar confusiones entre la identidad de red y la nube.

## 13. Procedimientos clave

| Procedimiento | Herramienta | Verificación |
|---|---|---|
| Crear VLAN | Switch L3 / firewall | `show vlan`, ping al gateway |
| Configurar DHCP relay | Firewall / switch | Cliente obtiene IP de la subred |
| Unir sucursal por VPN | IPsec | Túnel activo y ping entre sedes |
| Crear usuario híbrido | ADUC / PowerShell / Entra Connect | Usuario en AD y en Entra |
| Asignar licencia | Centro de administración M365 | Buzón y apps activos |
| Configurar permisos | Grupos AD + NTFS | Prueba positiva y negativa |
| Publicar impresora | Print Server + GPO | Página de prueba |
| Respaldar VM | Veeam | Restore verificado |
| Monitorear | Zabbix | Alertas y dashboard |
| Inventariar | GLPI Agent | Activo actualizado |
| Automatizar | PowerShell + tareas | Reporte generado |
| Gestionar incidente | GLPI | SLA cumplido y cierre |

## 14. Escenario empresarial

**Caso.** Andes Soluciones S.A.C. tiene 55 usuarios en Lima y 25 en Arequipa. La sede de Lima concentra dirección, ventas, administración y soporte; Arequipa tiene operaciones y atención al cliente. El enlace entre sedes es un túnel VPN sobre Internet. La empresa usa Microsoft 365 Business Premium y un ERP alojado en Lima.

**Problemas actuales:**

- Red plana con broadcast excesivo y sin prioridad para voz.
- Permisos de carpetas asignados a personas, no a grupos.
- Respaldos semanales sin prueba de restauración.
- Sin monitoreo; los fallos se detectan por llamadas.
- Inventario en una hoja de cálculo desactualizada.
- Incidentes sin prioridad ni SLA.

**Meta:** reducir el tiempo de restauración a 4 horas para servicios críticos, eliminar accesos innecesarios, tener visibilidad de la infraestructura y documentar la operación para que no dependa de una sola persona.

## 15. Diagnóstico y solución de problemas

| Síntoma | Pregunta | Comprobación | Solución |
|---|---|---|---|
| Sucursal sin acceso a Lima | ¿Túnel activo? | Estado IPsec, `ping` | Reiniciar túnel, revisar rutas |
| Usuario sin IP | ¿DHCP relay? | `ipconfig`, logs DHCP | Corregir helper y ámbito |
| Lentitud general | ¿Broadcast, WAN, disco? | Zabbix, switch, `iperf` | Segmentar, QoS, ampliar enlace |
| No accede a carpeta | ¿Grupo y NTFS? | `whoami /groups`, `icacls` | Corregir grupo o permiso |
| Correo no llega | ¿MX, spam, licencia? | Exchange admin, headers | Revisar DNS, reglas y licencia |
| Respaldo falla | ¿Espacio, credenciales? | Consola Veeam | Corregir y relanzar |
| Servidor no responde | ¿Host, disco, red? | Hyper-V, Zabbix | Migrar VM o restaurar |
| Impresora offline | ¿IP, cola, tóner? | `Test-NetConnection`, cola | Revisar red y driver |
| Alerta de seguridad | ¿Origen y alcance? | Defender, logs | Aislar, investigar, erradicar |
| VPN lenta | ¿Throughput, MTU? | Pruebas de velocidad | Ajustar MTU, QoS, enlace |

## 16. Errores frecuentes

1. Crear VLAN sin configurar el routing y dejar a los usuarios sin gateway.
2. Poner servidores en la VLAN de usuarios "para simplificar".
3. Asignar permisos a personas en lugar de grupos.
4. Sincronizar identidades sin depurar cuentas duplicadas.
5. Comprar licencias sin inventariar usuarios activos.
6. Respaldar solo las VM y no los datos de Microsoft 365.
7. No probar la restauración y descubrir el fallo en una emergencia.
8. Exponer RDP o WinRM a Internet.
9. Usar la misma cuenta administrativa para todo.
10. Monitorear solo CPU y no los servicios de negocio.
11. Documentar la red una vez y no actualizarla.
12. Ignorar el mantenimiento de UPS y aire acondicionado.

## 17. Seguridad y consideraciones profesionales

- MFA obligatorio para todas las cuentas de Microsoft 365, con Conditional Access por ubicación y dispositivo.
- Cuentas administrativas separadas y con acceso privilegiado just-in-time cuando la licencia lo permita.
- Defender for Business en endpoints y servidores; revisiones semanales de alertas.
- BitLocker y LAPS en estaciones; recuperación custodiada.
- Segmentación y reglas de firewall: solo los puertos necesarios entre VLAN.
- Respaldos cifrados, con copia inmutable y prueba de restauración.
- Registro de auditoría de accesos a datos sensibles.
- Plan de respuesta a incidentes con roles, contactos y plazos.
- Capacitación anual en phishing y uso seguro de la información.
- Revisión trimestral de accesos y licencias.

## 18. Documentación que debe producir el estudiante

| Documento | Contenido |
|---|---|
| Diagrama de red | Sedes, VLAN, enlaces, servidores y nube |
| Plan de direccionamiento | VLAN, subredes, gateways, DHCP, reservas |
| Inventario de servidores | Rol, IP, recursos, sistema, licencia, responsable |
| Inventario de activos | Usuarios, estaciones, impresoras, red |
| Matriz de permisos | Carpeta, grupo, share, NTFS, auditoría |
| Diseño de AD | OU, grupos, GPO y delegaciones |
| Diseño de M365 | Dominios, licencias, políticas y grupos |
| Política de respaldo | Alcance, frecuencia, retención, RTO/RPO |
| Plan de monitoreo | Métricas, umbrales, alertas, responsables |
| Runbook de incidentes | Prioridades, escalamiento, comunicación |
| Plan de mantenimiento | Calendario y responsables |
| Plan de continuidad | BIA, RTO/RPO, escenarios y pruebas |
| Acta de entrega | Aprobación y limitaciones |

## 19. Glosario

| Término | Definición |
|---|---|
| AD DS | Active Directory Domain Services |
| BIA | Business Impact Analysis |
| CMDB | Configuration Management Database |
| DFS | Distributed File System |
| DHCP relay | Reenvío de solicitudes DHCP entre subredes |
| DRP | Disaster Recovery Plan |
| Entra ID | Servicio de identidad en la nube de Microsoft |
| GPO | Group Policy Object |
| IPAM | IP Address Management |
| IPsec | Protocolo de seguridad para VPN |
| LAPS | Local Administrator Password Solution |
| MFA | Autenticación multifactor |
| M365 | Microsoft 365 |
| NAS | Network Attached Storage |
| QoS | Calidad de servicio |
| RPO | Recovery Point Objective |
| RTO | Recovery Time Objective |
| SLA | Service Level Agreement |
| SNMP | Simple Network Management Protocol |
| VLAN | Virtual Local Area Network |
| VPN | Virtual Private Network |
| Zabbix | Plataforma de monitoreo open source |

## 20. Referencias oficiales

- [Microsoft 365 Business Premium](https://learn.microsoft.com/microsoft-365/business-premium/) — Microsoft Learn. Consultado: 2026-12-11.
- [Entra Connect](https://learn.microsoft.com/entra/identity/hybrid/connect/whatis-azure-ad-connect) — Microsoft Learn. Consultado: 2026-12-11.
- [Active Directory Domain Services](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/active-directory-domain-servicesactive-directory-domain-services) — Microsoft Learn. Consultado: 2026-12-11.
- [Hyper-V](https://learn.microsoft.com/windows-server/virtualization/hyper-v/hyper-v-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [Veeam Backup & Replication](https://helpcenter.veeam.com/docs/vbr/qsg/about_vbr.html) — Veeam. Consultado: 2026-12-11.
- [Zabbix Documentation](https://www.zabbix.com/documentation/current/en/manual) — Zabbix. Consultado: 2026-12-11.
- [GLPI](https://glpi-project.org/documentation/) — GLPI Project. Consultado: 2026-12-11.
- [NIST Cybersecurity Framework](https://www.nist.gov/cyberframework) — NIST. Consultado: 2026-12-11.
- [CIS Benchmarks](https://www.cisecurity.org/cis-benchmarks) — CIS. Consultado: 2026-12-11.

## 21. Módulos relacionados

- [04 — Redes](../../04-redes/)
- [06 — Windows Server](../../06-windows-server/)
- [07 — Active Directory](../../07-active-directory/)
- [08 — Microsoft 365](../../08-microsoft-365/)
- [11 — Ciberseguridad](../../11-ciberseguridad/)
- [12 — Virtualización](../../12-virtualizacion/)
- [13 — Servidores y respaldos](../../13-servidores-respaldos/)
- [16 — ITIL y mesa de ayuda](../../16-itil-mesa-ayuda/)
- [17 — Inventario de activos](../../17-inventario-activos/)
- [18 — Monitoreo de infraestructura](../../18-monitoreo-infraestructura/)
- [20 — Documentación técnica](../../20-documentacion-tecnica/)
