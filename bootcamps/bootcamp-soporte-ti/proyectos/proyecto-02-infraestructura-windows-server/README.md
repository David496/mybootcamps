# Proyecto 02 — Infraestructura empresarial con Windows Server

Proyecto integrador de virtualización, directorio activo y servicios de red. Se construye una infraestructura funcional para **Andes Soluciones S.A.C.** con dos servidores virtuales, dominio `andes.local`, DNS, DHCP, unidades organizativas, usuarios, grupos, políticas de grupo, carpetas compartidas y administración remota.

## 1. Introducción

Una empresa sin directorio depende de cuentas locales, contraseñas repetidas y configuraciones manuales. Cuando crece, esa deuda se convierte en incidentes: usuarios que no acceden, permisos inconsistentes, equipos fuera de política y respaldos imposibles de auditar. Active Directory centraliza identidades y permite aplicar controles de forma uniforme.

Este proyecto simula el núcleo de TI de una sede: un controlador de dominio que también resuelve nombres y entrega direcciones, y un servidor de archivos unido al dominio. Sobre esa base se configuran usuarios, grupos, GPO, permisos y administración remota. El estudiante opera con PowerShell, no solo con asistentes gráficos, porque la repetibilidad es lo que hace sostenible la infraestructura.

El resultado es un laboratorio reproducible con dos máquinas virtuales, direcciones fijas, un dominio operativo y evidencia de validación. Sirve como base para los proyectos [03](../proyecto-03-mesa-ayuda/README.md), [04](../proyecto-04-infraestructura-integral/README.md) y [05](../proyecto-05-automatizacion/README.md).

## 2. Objetivos de aprendizaje

1. Dimensionar y crear un laboratorio virtualizado con Hyper-V para dos servidores.
2. Instalar Windows Server 2022/2025 y configurar red, nombre, hora y actualizaciones.
3. Promover un controlador de dominio con AD DS (Active Directory Domain Services) y DNS integrado.
4. Crear y administrar zonas DNS, reenviadores y registros.
5. Instalar y autorizar DHCP con ámbito, opciones, exclusiones y reservas.
6. Diseñar unidades organizativas (OU), usuarios, grupos y convenciones de nombres.
7. Unir una estación Windows 11 al dominio y aplicar políticas de grupo.
8. Crear recursos compartidos con permisos SMB y NTFS coherentes.
9. Administrar servidores con WinRM, PowerShell Remoting y RDP.
10. Validar el directorio, la replicación, los servicios y documentar la entrega.

## 3. Conocimientos previos

- Instalación de Windows y administración básica de discos (módulo [03-windows](../../03-windows/)).
- Virtualización: máquinas virtuales, switches virtuales y checkpoints (módulo [12-virtualizacion](../../12-virtualizacion/)).
- IPv4, subnetting, DNS y DHCP (módulo [04-redes](../../04-redes/)).
- Active Directory: conceptos de dominio, bosque, OU y GPO (módulo [07-active-directory](../../07-active-directory/)).
- PowerShell: cmdlets de AD, red y archivos (módulo [15-powershell-automatizacion](../../15-powershell-automatizacion/)).

## 4. Alcance y límites

**Incluido:**

- Un host con Hyper-V y un switch interno con NAT.
- Dos VM: `SRV-DC01` y `SRV-FS01`.
- Dominio `andes.local`, NetBIOS `ANDES`.
- AD DS, DNS, DHCP, OU, usuarios, grupos y GPO.
- Unión de un cliente Windows 11 y pruebas con dos usuarios.
- Carpetas compartidas por área y permisos.
- Administración remota y validación documentada.

**Excluido:**

- Alta disponibilidad, clústeres y segundo controlador de dominio.
- Sitio secundario y VPN site-to-site (se desarrollan en el Proyecto 04).
- Microsoft 365 híbrido y Entra Connect.
- PKI interna, RADIUS y certificados.
- Migración de un dominio existente.

## 5. Índice de documentos

1. [Arquitectura e instalación](01-arquitectura-instalacion.md): host, red virtual, VM y sistema operativo.
2. [Active Directory, DNS, DHCP y GPO](02-active-directory-dns-dhcp-gpo.md): configuración del dominio y servicios.
3. [Validación y documentación](03-validacion-documentacion.md): pruebas, respaldo y entrega.

## 6. Mapa de contenidos

| Tema | Documento | Producto |
|---|---|---|
| Diseño de red y capacidad | 01-arquitectura-instalacion.md | Diagrama y tabla de recursos |
| Hyper-V y switch NAT | 01-arquitectura-instalacion.md | Conectividad entre VM y host |
| Instalación de Windows Server | 01-arquitectura-instalacion.md | Dos servidores actualizados |
| AD DS y DNS | 02-active-directory-dns-dhcp-gpo.md | Dominio `andes.local` |
| DHCP | 02-active-directory-dns-dhcp-gpo.md | Ámbito y reservas |
| OU, usuarios y grupos | 02-active-directory-dns-dhcp-gpo.md | Estructura organizativa |
| Unión del cliente | 02-active-directory-dns-dhcp-gpo.md | Windows 11 en el dominio |
| GPO | 02-active-directory-dns-dhcp-gpo.md | Baseline aplicada |
| Carpetas y permisos | 02-active-directory-dns-dhcp-gpo.md | Acceso por área |
| Validación y respaldo | 03-validacion-documentacion.md | Informe y evidencia |

## 7. Herramientas y licenciamiento

| Herramienta | Uso | Licenciamiento |
|---|---|---|
| Hyper-V | Virtualización | Incluido en Windows Pro/Enterprise y Windows Server |
| Windows Server 2022 Standard | DC y servidor de archivos | Evaluación de 180 días o licencia con CAL |
| Windows 11 Pro | Cliente de dominio | Licencia OEM o por volumen |
| PowerShell 5.1 / 7.4 | Administración | Incluido / MIT |
| RSAT | Administración de AD desde el cliente | Gratuito, Microsoft |
| Windows Admin Center | Administración gráfica opcional | Gratuito, Microsoft |
| DNS y DHCP Server | Servicios de red | Roles de Windows Server |
| SMB | Carpetas compartidas | Incluido |

**Licenciamiento:** Windows Server se licencia por núcleo y requiere CAL (Client Access License) por usuario o dispositivo. Para el laboratorio se puede usar la edición de evaluación; no se usa en producción sin licencia. Las dos VM consumen licencias de sistema operativo y deben registrarse en el inventario.

## 8. Conceptos fundamentales

**Dominio, bosque y árbol.** Un dominio es una unidad administrativa de identidad y seguridad. Un bosque agrupa dominios que comparten esquema y catálogo global. `andes.local` será un dominio nuevo en un bosque nuevo. El nombre NetBIOS `ANDES` se usa para compatibilidad con aplicaciones antiguas.

**Controlador de dominio.** Servidor que ejecuta AD DS y mantiene una copia de la base de datos del directorio. Autentica usuarios, aplica políticas y responde consultas LDAP y Kerberos. En este laboratorio hay uno solo; en producción se requieren al menos dos para tolerancia a fallos.

**DNS integrado en AD.** El servicio DNS es crítico: sin él, los clientes no encuentran el controlador de dominio. Al integrar la zona en AD, los registros se replican y se protegen con permisos del directorio. El DC debe apuntar a sí mismo como DNS, no a un resolver público.

**DHCP.** Entrega direcciones IP, máscara, puerta de enlace, DNS y sufijo de dominio. El servidor debe autorizarse en AD para evitar servidores no autorizados. Las reservas se usan para impresoras, servidores y equipos críticos.

**OU y GPO.** Una OU es un contenedor administrativo donde se organizan usuarios, grupos y equipos. Las GPO se enlazan a sitios, dominios u OU y se aplican por herencia. Una GPO mal diseñada puede bloquear a toda la empresa; se prueba en una OU piloto.

**Permisos SMB y NTFS.** El permiso de share controla el acceso a través de la red; el permiso NTFS controla el acceso al sistema de archivos, incluso localmente. Windows aplica el más restrictivo de ambos. La práctica recomendada es dar `Full Control` en el share a administradores y controlar el acceso real con NTFS.

## 9. Arquitectura

```mermaid
flowchart TB
  subgraph HOST["Host Hyper-V - Windows 11 Pro"]
    NAT["vEthernet LAN-Andes<br/>192.168.10.1/24"]
    VMSW["Switch virtual interno<br/>LAN-Andes"]
  end
  subgraph DOMAIN["Dominio andes.local"]
    DC["SRV-DC01<br/>192.168.10.10<br/>AD DS + DNS + DHCP"]
    FS["SRV-FS01<br/>192.168.10.11<br/>Archivos + impresoras"]
    WS["WS-VENTAS-01<br/>Windows 11<br/>DHCP 192.168.10.100-200"]
  end
  INTERNET["Internet"]
  VMSW --- DC
  VMSW --- FS
  VMSW --- WS
  NAT --- VMSW
  NAT -->|"NAT"| INTERNET
  DC -->|"Replica y LDAP"| FS
  WS -->|"DNS / Kerberos"| DC
  WS -->|"SMB"| FS
```

## 10. Plan de direccionamiento

| Recurso | Dirección | Máscara | Gateway | DNS |
|---|---|---|---|---|
| Host / gateway NAT | 192.168.10.1 | /24 | — | 192.168.10.10 |
| SRV-DC01 | 192.168.10.10 | /24 | 192.168.10.1 | 127.0.0.1 |
| SRV-FS01 | 192.168.10.11 | /24 | 192.168.10.1 | 192.168.10.10 |
| Reservado para servidores | 192.168.10.12–192.168.10.99 | /24 | 192.168.10.1 | 192.168.10.10 |
| Ámbito DHCP | 192.168.10.100–192.168.10.200 | /24 | 192.168.10.1 | 192.168.10.10 |
| Reservas e impresoras | 192.168.10.201–192.168.10.254 | /24 | 192.168.10.1 | 192.168.10.10 |

El dominio usa `andes.local` para el laboratorio. En producción se recomienda un nombre de dominio registrado y delegado, no un sufijo `.local`, para evitar conflictos con resoluciones especiales.

## 11. Procedimientos clave

| Procedimiento | Herramienta | Verificación |
|---|---|---|
| Crear switch NAT | `New-VMSwitch`, `New-NetNat` | `Get-NetNat`, ping al gateway |
| Crear VM | `New-VM`, `Set-VMMemory` | `Get-VM` |
| Instalar Windows Server | ISO oficial | `Get-ComputerInfo` |
| Promover DC | `Install-ADDSForest` | `Get-ADDomain` |
| Configurar DNS | `Add-DnsServerPrimaryZone`, `Set-DnsServerForwarder` | `Resolve-DnsName` |
| Configurar DHCP | `Add-DhcpServerv4Scope` | `Get-DhcpServerv4Lease` |
| Crear OU y usuarios | `New-ADOrganizationalUnit`, `New-ADUser` | `Get-ADUser` |
| Unir cliente | `Add-Computer` | `nltest /dsgetdc` |
| Crear GPO | `New-GPO`, `New-GPLink` | `gpresult /r` |
| Crear share | `New-SmbShare`, `icacls` | `Get-SmbShareAccess` |
| Administrar remoto | `Enable-PSRemoting`, `Invoke-Command` | Sesión remota |
| Validar | `dcdiag`, `repadmin` | Informe sin errores críticos |

## 12. Escenario empresarial

**Caso.** Andes Soluciones S.A.C. abre su sede de Lima con 25 trabajadores iniciales. Se requiere un dominio para autenticación centralizada, un servidor de archivos por áreas y DHCP para los puestos. La empresa adquiere un host con 32 GB de RAM y dos licencias de Windows Server 2022 Standard. Se decide virtualizar ambos servidores para aprovechar el hardware y facilitar la recuperación.

**Requerimientos:**

- Los usuarios deben iniciar sesión con `ANDES\usuario`.
- Cada área debe tener su carpeta y sus grupos de seguridad.
- El servidor de archivos debe estar unido al dominio y administrarse remotamente.
- Las políticas deben bloquear USB en equipos de atención al público y exigir bloqueo de pantalla.
- El respaldo del estado del sistema debe probarse antes de la entrega.

**Restricciones:** un solo controlador de dominio, presupuesto limitado, sin Microsoft 365 híbrido. La documentación debe advertir que un DC único es un punto único de falla y proponer la ruta de crecimiento.

## 13. Diagnóstico y solución de problemas

| Síntoma | Pregunta | Comprobación | Solución |
|---|---|---|---|
| El cliente no se une al dominio | ¿DNS apunta al DC? | `Resolve-DnsName andes.local` | Corregir DNS en el cliente |
| Error "no se puede contactar el dominio" | ¿Puerto 389/445/88 accesible? | `Test-NetConnection` | Revisar switch, firewall y NAT |
| `dcdiag` falla en DNS | ¿Zona y registros correctos? | `dcdiag /test:dns /v` | Revisar zona integrada y reenviadores |
| DHCP no entrega IP | ¿Servidor autorizado? ¿Ámbito activo? | `Get-DhcpServerInDC` | Autorizar y activar el ámbito |
| GPO no se aplica | ¿Equipo en OU correcta? | `gpresult /r` | Mover objeto y `gpupdate /force` |
| No accede a la carpeta | ¿Grupo correcto? ¿NTFS? | `Get-SmbShareAccess`, `icacls` | Corregir grupo o permiso |
| Hora desincronizada | ¿Servicio de hora? | `w32tm /query /status` | Configurar NTP y reiniciar servicio |
| No hay Internet en las VM | ¿NAT configurado? | `Get-NetNat`, `tracert` | Revisar NAT y reenvío |
| WinRM rechaza conexión | ¿Servicio y firewall? | `Test-WSMan` | Habilitar PSRemoting y regla |
| El DC no arranca | ¿Checkpoint o disco? | Hyper-V y WinRE | Restaurar checkpoint o reparar |

## 14. Errores frecuentes

1. Configurar el DC con DNS público. El dominio deja de resolver sus propios registros.
2. Crear usuarios en el contenedor por defecto `Users` en lugar de la OU diseñada.
3. Dar permisos directos a usuarios en lugar de grupos.
4. Olvidar autorizar DHCP en AD y dejar el servicio sin responder.
5. Enlazar GPO al dominio completo sin probar en una OU piloto.
6. Usar el mismo disco para sistema y datos sin separar volúmenes.
7. No documentar las direcciones IP y las reservas.
8. Desactivar el firewall del servidor para "probar" y olvidar reactivarlo.
9. No probar la restauración del estado del sistema.
10. Confundir permisos de share con permisos NTFS y otorgar más de lo necesario.
11. Dejar la contraseña de recuperación de DSRM en un archivo sin custodia.
12. No sincronizar la hora del host y de las VM.

## 15. Seguridad y consideraciones profesionales

- Usar contraseñas robustas y únicas para las cuentas administrativas; no reutilizar la del host.
- Separar la cuenta de administrador del dominio de la cuenta diaria. La cuenta `Administrator` se usa solo para tareas excepcionales.
- Aplicar el mínimo privilegio: los usuarios no son administradores de sus equipos ni del dominio.
- Restringir RDP y WinRM a la red de administración o a los equipos de soporte.
- Mantener el firewall activo y documentar cada excepción.
- Configurar auditoría de inicio de sesión y de cambios en el directorio.
- Proteger el archivo de contraseña del modo de restauración de servicios de directorio (DSRM).
- Realizar respaldo del estado del sistema y probar la restauración en un entorno aislado.
- No exponer el controlador de dominio directamente a Internet.
- Documentar la topología y las credenciales en un gestor de secretos, nunca en el repositorio.

## 16. Documentación que debe producir el estudiante

| Documento | Contenido mínimo |
|---|---|
| Diagrama de arquitectura | Host, switch, VM, direcciones y servicios |
| Plan de direccionamiento | IP, gateway, DNS, DHCP, reservas |
| Ficha de servidores | Nombre, rol, IP, disco, sistema, versión |
| Estructura de AD | OU, usuarios, grupos y convenciones |
| Matriz de permisos | Carpeta, grupo, share, NTFS |
| Inventario de GPO | Nombre, objetivo, enlace, configuración |
| Runbook de administración | Altas, bajas, cambios y respaldo |
| Informe de validación | Pruebas, resultados, incidencias |
| Acta de entrega | Responsables, fecha y aceptación |

## 17. Glosario

| Término | Definición |
|---|---|
| AD DS | Active Directory Domain Services |
| Bosque | Conjunto de dominios que comparten esquema y configuración |
| CAL | Client Access License |
| DC | Domain Controller, controlador de dominio |
| DHCP | Dynamic Host Configuration Protocol |
| DNS | Domain Name System |
| DSRM | Directory Services Restore Mode |
| FSMO | Flexible Single Master Operations |
| GPO | Group Policy Object |
| Hyper-V | Hipervisor de Microsoft |
| KDC | Key Distribution Center, componente de Kerberos |
| LDAP | Lightweight Directory Access Protocol |
| NAT | Network Address Translation |
| NetBIOS | Nombre corto heredado para compatibilidad |
| OU | Organizational Unit |
| RDP | Remote Desktop Protocol |
| SMB | Server Message Block |
| SRV | Service record de DNS |
| WinRM | Windows Remote Management |
| WINS | Windows Internet Name Service, legado |

## 18. Referencias oficiales

- [Active Directory Domain Services](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/active-directory-domain-servicesactive-directory-domain-services) — Microsoft Learn. Consultado: 2026-12-11.
- [Instalar un nuevo bosque de AD DS](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/deploy/install-active-directory-domain-services--level-100-) — Microsoft Learn. Consultado: 2026-12-11.
- [DNS Server](https://learn.microsoft.com/windows-server/networking/dns/dns-top) — Microsoft Learn. Consultado: 2026-12-11.
- [DHCP Server](https://learn.microsoft.com/windows-server/networking/technologies/dhcp/dhcp-top) — Microsoft Learn. Consultado: 2026-12-11.
- [Group Policy](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/active-directory-domain-servicesmanage/group-policy/group-policy-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [Hyper-V](https://learn.microsoft.com/windows-server/virtualization/hyper-v/hyper-v-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [PowerShell Remoting](https://learn.microsoft.com/powershell/scripting/learn/ps101/08-powershell-remoting) — Microsoft Learn. Consultado: 2026-12-11.
- [Windows Server Backup](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/windows-server-backup-command-reference) — Microsoft Learn. Consultado: 2026-12-11.

## 19. Módulos relacionados

- [04 — Redes](../../04-redes/)
- [06 — Windows Server](../../06-windows-server/)
- [07 — Active Directory](../../07-active-directory/)
- [12 — Virtualización](../../12-virtualizacion/)
- [13 — Servidores y respaldos](../../13-servidores-respaldos/)
- [15 — PowerShell y automatización](../../15-powershell-automatizacion/)
- [17 — Inventario de activos](../../17-inventario-activos/)
- [20 — Documentación técnica](../../20-documentacion-tecnica/)
