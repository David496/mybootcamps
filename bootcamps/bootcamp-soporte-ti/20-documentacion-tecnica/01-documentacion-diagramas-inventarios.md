# Lección 01: Documentación, diagramas e inventarios

## Introducción y objetivos

La documentación de infraestructura responde preguntas concretas: qué equipos existen, dónde están, qué dirección IP tienen, qué servicio prestan, quién los administra, cuándo vence su garantía y qué pasa si fallan. Sin esas respuestas, el soporte se vuelve improvisación y cada cambio puede romper algo que nadie recordaba.

Esta lección se enfoca en la base: inventario de activos, registro de direcciones IP, documentación de servidores y diagramas de red. Al finalizar, el estudiante podrá:

- Diseñar un inventario con campos suficientes para operar y auditar.
- Conciliar el inventario con el entorno real usando comandos de solo lectura.
- Gestionar el direccionamiento IP y detectar conflictos.
- Dibujar diagramas lógicos y físicos coherentes con la infraestructura.
- Mantener la documentación actualizada mediante disparadores y revisiones.

## Qué es documentar infraestructura

Documentar infraestructura es registrar de forma estructurada los componentes que sostienen los servicios y las relaciones entre ellos. No es solo una lista de modelos y números de serie. Incluye:

- **Inventario**: qué activos existen y cuáles son sus atributos.
- **Configuración**: cómo están configurados los servicios y equipos.
- **Topología**: cómo se conectan física y lógicamente.
- **Dependencias**: qué servicio depende de qué servidor, enlace o proveedor.
- **Ciclo de vida**: compra, garantía, mantenimiento, reemplazo y baja.
- **Responsabilidades**: quién administra, quién aprueba y a quién se escala.

La documentación debe ser útil para tres audiencias: el técnico que opera, la jefatura que decide y el auditor que verifica. Un mismo hecho puede requerir distinto nivel de detalle, pero nunca debe contradecirse.

## Tipos de documentación

| Tipo | Propósito | Ejemplo | Audiencia |
|---|---|---|---|
| Estratégica | Dirección y decisiones de largo plazo | Plan de renovación tecnológica | Gerencia |
| Táctica | Diseño y organización de servicios | Arquitectura de red, catálogo de servicios | Jefaturas y arquitectos |
| Operativa | Ejecución diaria | SOP, runbook, instructivo | Técnicos |
| De registro | Evidencia de lo que existe y ocurrió | Inventario, cambios, incidentes | Operación y auditoría |
| De usuario | Ayuda para usar un servicio | Guía de acceso a Teams | Usuarios finales |
| De conocimiento | Soluciones reutilizables | Artículo de KB | Mesa de ayuda |

No toda la documentación necesita la misma profundidad. Un servidor crítico merece ficha completa, monitoreo, respaldo y plan de recuperación. Una impresora de una oficina remota puede tener un registro más simple, pero igualmente identificable.

## Inventario de activos

### Campos mínimos

| Campo | Ejemplo | Por qué importa |
|---|---|---|
| ID de activo | ACT-2026-0042 | Identificador único y estable. |
| Tipo | Servidor, laptop, switch, impresora | Permite agrupar y reportar. |
| Marca y modelo | Dell PowerEdge R450 | Soporte y repuestos. |
| Número de serie | ABC1234 | Garantía y RMA. |
| Hostname | SRV-DC01 | Identificación en red. |
| FQDN | srv-dc01.andes.local | Resolución DNS. |
| IP y MAC | 192.168.10.10 / 00:1A:... | Diagnóstico y control. |
| Ubicación | Sede Lima, rack A, U12 | Acceso físico. |
| Usuario asignado | Área de Contabilidad | Responsabilidad. |
| Sistema operativo | Windows Server 2022 | Compatibilidad y soporte. |
| CPU, RAM, disco | 8 vCPU, 16 GB, 2 x 480 GB SSD | Capacidad y reemplazo. |
| Fecha de compra | 2025-03-14 | Depreciación y ciclo de vida. |
| Garantía | 2028-03-14 | Cobertura. |
| Proveedor | Distribuidor autorizado | Contacto de soporte. |
| Criticidad | Alta, media, baja | Priorización. |
| Estado | Producción, almacén, baja | Control del ciclo de vida. |
| Observaciones | Requiere actualización | Contexto operativo. |

Un inventario sin responsable y sin fecha de actualización se convierte en un archivo histórico. Agregue siempre `actualizado_por` y `fecha_actualizacion`.

### Inventario de software y licencias

Los equipos no son el único activo. Registre también:

- Aplicaciones instaladas y versión.
- Licencias, cantidad contratada y cantidad asignada.
- Fecha de renovación y responsable.
- Contratos de soporte y niveles de servicio.
- Certificados, dominios y servicios en la nube.
- Bases de datos y ubicación de los respaldos.

| Software | Licencia | Cantidad | Asignadas | Renovación | Responsable |
|---|---|---|---|---|---|
| Microsoft 365 Business Premium | Suscripción anual | 80 | 76 | 2027-01-31 | TI |
| Windows Server 2022 Standard | Perpetua | 4 | 4 | No aplica | TI |
| Antivirus corporativo | Suscripción anual | 80 | 78 | 2026-09-30 | Seguridad |
| Software contable | Licencia concurrente | 25 | 25 | 2027-03-15 | Contabilidad |

Las cifras son de ejemplo y deben validarse con las facturas y el portal del proveedor. No invente cantidades ni fechas: un inventario incorrecto es peor que uno incompleto, porque genera falsa confianza.

## Procedimiento: construir un inventario

**Objetivo**: obtener una lista confiable de activos de un entorno, con evidencia y responsables.

**Requisitos**: autorización de la jefatura, acceso de solo lectura, alcance definido, plantilla de inventario y ventana de trabajo.

**Preparación**:

1. Defina el alcance: sede, red, tipo de activo o servicio.
2. Elija los campos mínimos y el identificador único.
3. Prepare la plantilla en CSV o en la herramienta corporativa.
4. Identifique las fuentes: directorio activo, DHCP, DNS, monitoreo, compras, mesa de ayuda.
5. Comunique el levantamiento a los usuarios y evite interrupciones.

**Pasos**:

1. Exporte los equipos conocidos desde Active Directory o la herramienta de inventario.
2. Recoja datos locales de una muestra representativa con PowerShell.
3. Descubra hosts en la red con autorización y herramientas aprobadas.
4. Compare las fuentes y marque diferencias.
5. Visite físicamente los equipos críticos y confirme serie, ubicación y estado.
6. Complete los campos faltantes con el proveedor o la factura.
7. Identifique equipos sin dueño, sin garantía o fuera de soporte.
8. Revise los conflictos de IP y las reservas DHCP.
9. Firme la versión con fecha y responsable.
10. Programe la próxima revisión.

### Recolección en Windows

```powershell
# Identidad y sistema
Get-CimInstance Win32_ComputerSystem |
  Select-Object Name, Manufacturer, Model, TotalPhysicalMemory, UserName

Get-CimInstance Win32_OperatingSystem |
  Select-Object Caption, Version, BuildNumber, InstallDate, LastBootUpTime

Get-CimInstance Win32_BIOS |
  Select-Object SerialNumber, Manufacturer, SMBIOSBIOSVersion, ReleaseDate

# Discos y salud
Get-PhysicalDisk |
  Select-Object FriendlyName, SerialNumber, MediaType, Size, HealthStatus

Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" |
  Select-Object DeviceID, VolumeName, Size, FreeSpace

# Red
Get-NetAdapter |
  Select-Object Name, InterfaceDescription, MacAddress, Status, LinkSpeed

Get-NetIPConfiguration |
  Select-Object InterfaceAlias, IPv4Address, IPv4DefaultGateway, DNSServer

# Exportar a CSV
$equipo = [PSCustomObject]@{
  Hostname = $env:COMPUTERNAME
  Fabricante = (Get-CimInstance Win32_ComputerSystem).Manufacturer
  Modelo = (Get-CimInstance Win32_ComputerSystem).Model
  Serie = (Get-CimInstance Win32_BIOS).SerialNumber
  SO = (Get-CimInstance Win32_OperatingSystem).Caption
  Version = (Get-CimInstance Win32_OperatingSystem).Version
  RAM_GB = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 1)
  IP = (Get-NetIPConfiguration | Where-Object IPv4Address).IPv4Address.IPAddress -join ';'
  MAC = (Get-NetAdapter | Where-Object Status -eq 'Up').MacAddress -join ';'
}
$equipo | Export-Csv -Path ".\inventario-$env:COMPUTERNAME.csv" -NoTypeInformation -Encoding UTF8
```

La salida debe revisarse: un equipo virtual puede mostrar un número de serie genérico, una laptop puede tener más de una IP y un adaptador deshabilitado puede confundir la MAC. El inventario es un dato que se valida, no un volcado automático.

### Recolección en Linux

```bash
hostnamectl
sudo dmidecode -s system-serial-number
sudo dmidecode -s system-manufacturer
sudo dmidecode -s system-product-name
lscpu
lsblk -o NAME,SIZE,SERIAL,MODEL,TYPE
ip -brief address
ip route
```

`dmidecode` requiere privilegios. En máquinas virtuales el serial puede ser genérico; documente esa limitación.

### Descubrimiento de red

Con autorización expresa y en la red de laboratorio:

```bash
nmap -sn 192.168.10.0/24
```

`nmap -sn` solo descubre hosts; no identifica puertos. Un host puede no responder a ICMP y aun así estar activo. Combine el descubrimiento con la tabla ARP, DHCP, DNS y el inventario.

```powershell
Get-NetNeighbor -AddressFamily IPv4 |
  Where-Object State -ne 'Unreachable' |
  Select-Object IPAddress, LinkLayerAddress, State
```

No ejecute descubrimientos en redes de terceros sin permiso. Escanear una red ajena puede violar políticas y leyes.

## Procedimiento: gestionar el direccionamiento IP

**Objetivo**: mantener un IPAM que evite conflictos y documente cada asignación.

1. Defina los rangos por VLAN y sede.
2. Reserve las primeras y últimas direcciones para infraestructura.
3. Documente gateway, DNS, DHCP, broadcast y rango utilizable.
4. Registre las reservas DHCP con MAC y propósito.
5. Registre las IP estáticas con equipo, servicio y responsable.
6. Mantenga un rango para pruebas y otro para invitados.
7. Verifique conflictos antes de asignar una IP nueva.
8. Actualice el IPAM en el mismo cambio en que se asigna la IP.

| VLAN | Nombre | Subred | Gateway | Uso |
|---|---|---|---|---|
| 10 | Datos | 192.168.10.0/24 | 192.168.10.1 | Usuarios y servidores |
| 20 | Voz | 192.168.30.0/24 | 192.168.30.1 | Teléfonos IP |
| 30 | Invitados | 192.168.60.0/24 | 192.168.60.1 | Acceso temporal |
| 40 | Gestión | 192.168.70.0/24 | 192.168.70.1 | Administración de red |
| 50 | AV | 192.168.50.0/24 | 192.168.50.1 | Salas de reuniones |

La sede secundaria usa 192.168.20.0/24 para datos y su propia VLAN de voz. Las subredes adicionales deben estar documentadas y aprobadas; no se inventan rangos al vuelo.

### Registro de una asignación

| IP | Hostname | MAC | VLAN | Tipo | Servicio | Responsable | Fecha |
|---|---|---|---|---|---|---|---|
| 192.168.10.10 | SRV-DC01 | 00-15-5D-01-10-01 | 10 | Estática | AD, DNS, DHCP | TI | 2026-01-15 |
| 192.168.10.12 | SRV-PBX01 | 00-15-5D-01-10-03 | 10 | Estática | Telefonía IP | TI | 2026-02-01 |
| 192.168.10.50 | IMP-CONT-01 | 00-1B-A9-22-33-44 | 10 | Reserva DHCP | Impresión | Contabilidad | 2025-11-20 |

Una IP no se considera documentada hasta que tiene propósito, responsable y fecha. Si no se sabe quién la usa, el registro está incompleto.

## Registro de servidores

Cada servidor debe tener una ficha que permita operarlo y recuperarlo. Campos recomendados:

| Campo | Contenido |
|---|---|
| Hostname / FQDN | `SRV-DC01` / `srv-dc01.andes.local` |
| IP / VLAN | 192.168.10.10 / VLAN 10 |
| Ubicación | Sede Lima, rack A, U10 |
| Rol | Controlador de dominio, DNS, DHCP |
| Sistema operativo | Windows Server 2022 Standard |
| CPU / RAM / disco | 4 vCPU / 8 GB / 2 x 200 GB |
| Criticidad | Alta |
| Responsable | Administrador de sistemas |
| Monitoreo | Zabbix, alertas de disco y servicio |
| Respaldo | Diario, retención 30 días, prueba mensual |
| Ventana de parcheo | Sábado 22:00-01:00 |
| Dependencias | Switch core, almacenamiento, NTP |
| Recuperación | Restaurar VM y validar DNS/DHCP |
| Licencia | Windows Server 2022 Standard |
| Garantía / soporte | 2028-03-14 |
| Documentación relacionada | Diagrama lógico, SOP de restauración |

La ficha debe enlazar a los procedimientos, no duplicarlos. Si el procedimiento cambia, el enlace sigue siendo válido; si se copia el texto, quedan dos versiones.

## Procedimiento: dibujar un diagrama de red

**Objetivo**: representar la red de forma que otra persona pueda entenderla y diagnosticarla.

1. Defina el alcance y el nivel de detalle: contexto, lógico, físico o rack.
2. Reúna direcciones, VLAN, enlaces, equipos y proveedores.
3. Elija una convención de formas y colores.
4. Dibuje primero los límites: sedes, WAN, Internet y firewall.
5. Agregue segmentos, switches, servidores y servicios críticos.
6. Etiquete enlaces con velocidad, medio y VLAN.
7. Incluya direcciones solo cuando aporten; evite saturar.
8. Revise el diagrama con quien opera la red.
9. Guarde la fuente editable y exporte una imagen.
10. Registre fecha, autor, versión y alcance.

### Convenciones

| Elemento | Forma sugerida | Etiqueta |
|---|---|---|
| Internet / WAN | Nube | Proveedor y velocidad |
| Firewall | Rectángulo con barrera | Modelo y política |
| Switch | Rectángulo | Nombre y VLAN |
| Servidor | Cilindro o rectángulo | Hostname e IP |
| Usuario / sede | Rectángulo | Área o cantidad |
| Enlace | Línea | Velocidad y medio |
| VLAN | Contenedor | ID y subred |

El color debe tener significado y no ser decorativo. Si usa rojo para "crítico", no lo use también para "invitados". Incluya una leyenda.

```mermaid
flowchart TB
  subgraph SedeLima[Sede Lima 192.168.10.0/24]
    USR[Usuarios y equipos]
    SWC[Switch core]
    SRV[Servidores<br/>DC, archivos, PBX]
    USR --> SWC
    SRV --> SWC
  end
  subgraph SedeSecundaria[Sede secundaria 192.168.20.0/24]
    USR2[Usuarios]
    SW2[Switch de sede]
    USR2 --> SW2
  end
  SWC --> FW[Firewall perimetral]
  SW2 --> WAN[Enlace WAN]
  WAN --> FW
  FW --> ISP[Internet]
  FW --> SIP[Trunk SIP]
```

### Diagrama físico y de rack

El diagrama físico muestra ubicación, puertos y cableado. El de rack muestra la posición de cada equipo en unidades U, la alimentación y la ventilación. Son especialmente útiles cuando se debe enviar a alguien a intervenir una sede remota.

| U | Equipo | Modelo | Alimentación | Notas |
|---|---|---|---|---|
| 42 | Switch core | 24 puertos PoE | PDU A | Enlace a firewall |
| 41 | Firewall | Modelo de borde | PDU A | VPN y salida |
| 40 | Servidor | SRV-DC01 | PDU A/B | Virtualización |
| 39 | Patch panel | 24 puertos | No aplica | Etiquetado |
| 38 | UPS | 1500 VA | PDU A | Autonomía 15 min |

## Documentación de configuraciones

Registre la configuración relevante sin copiar secretos. Para cada equipo o servicio:

- Versión de firmware o software.
- Plantilla o configuración aplicada.
- Fecha y autor del cambio.
- Diferencias respecto de la versión anterior.
- Justificación y autorización.
- Plan de reversión.
- Evidencia de prueba.

Para configuraciones de texto, guarde una versión sanitizada y un hash. Nunca incluya contraseñas, claves SNMP, tokens de API ni certificados privados. Si necesita conservar una configuración completa, hágalo en la bóveda o en un repositorio con acceso restringido y cifrado.

```text
Archivo: config-sw-core-2026-12-11.txt
Equipo: SW-CORE-01
Versión: 15.2
Autor: Administrador de red
Cambio: alta de VLAN 50 para salas AV
Aprobación: CHG-2026-0142
Hash SHA-256: <hash de la versión sanitizada>
```

El hash permite detectar cambios no registrados; no reemplaza el control de acceso.

## Mantenimiento de la documentación

La documentación se desactualiza por cambios no registrados, personas que se van, herramientas que se reemplazan y prisas operativas. Para combatirlo:

- Asigne un dueño por documento.
- Defina revisión trimestral de inventario y diagramas.
- Actualice en el mismo ticket de cambio.
- Use una lista de verificación de cierre de cambios.
- Detecte enlaces rotos en cada publicación.
- Compare el inventario con el monitoreo y DHCP.
- Archive versiones antiguas sin borrar el historial.
- Marque explícitamente lo que está fuera de soporte.

## Diagnóstico de problemas de documentación

| Problema | Cómo detectarlo | Corrección |
|---|---|---|
| IP duplicada | Ping, ARP, alertas de red | Identificar ambos equipos y corregir asignación. |
| Equipo no inventariado | Comparación DHCP/AD/monitoreo | Registrar, etiquetar y asignar responsable. |
| Servidor sin ficha | Inventario sin enlace | Crear ficha y validar con operación. |
| Diagrama obsoleto | Revisión con el equipo de red | Actualizar y versionar. |
| Enlace roto | Verificación automática | Corregir ruta o retirar enlace. |
| Secreto expuesto | Revisión de repositorio | Rotar, limpiar y documentar el incidente. |
| Garantía vencida | Reporte de fechas | Planificar reemplazo o renovación. |

## Buenas prácticas

- Use un identificador único e inmutable por activo.
- Registre la fecha y el responsable de cada actualización.
- Separe inventario, IPAM y documentación de configuraciones, pero enlácelos.
- No duplique la misma información en cinco archivos.
- Documente lo que existe, no lo que debería existir.
- Marque supuestos y pendientes de validación.
- Use nombres consistentes: `SRV-DC01`, `SW-CORE-01`, `IMP-CONT-01`.
- Mantenga una fuente editable y una exportación para compartir.
- Revise la documentación con quien ejecuta la tarea.
- Proteja los datos personales y los secretos.

## Errores que debe evitar un profesional

1. Crear un inventario en Excel que nadie actualiza.
2. Copiar direcciones IP de un diagrama antiguo.
3. Documentar solo los servidores y olvidar switches, Wi-Fi, impresoras y licencias.
4. Guardar contraseñas en la hoja de inventario.
5. Dibujar la red sin indicar fecha ni alcance.
6. Confundir el diagrama lógico con el físico.
7. Asignar IP sin reserva ni registro.
8. Eliminar versiones antiguas y perder la trazabilidad.
9. Publicar información interna en un repositorio público.
10. Documentar una configuración sin probar que funciona.

## Ejemplo práctico guiado

**Situación**: Andes Soluciones S.A.C. tiene 80 usuarios y quiere ordenar su inventario antes de una auditoría. La mesa de ayuda tiene 92 equipos registrados, Active Directory muestra 85 computadoras y DHCP entrega 88 direcciones activas.

**Desarrollo**:

1. Se exportan las tres fuentes a CSV.
2. Se normalizan hostnames y se comparan por MAC y número de serie.
3. Se detectan 6 equipos en DHCP que no están en el inventario.
4. Se detectan 3 equipos en el inventario que ya no existen.
5. Se visita la sede principal y se confirma la ubicación de 20 equipos críticos.
6. Se identifican 2 direcciones IP duplicadas en la tabla de estáticos.
7. Se corrige el IPAM, se reservan las direcciones de impresoras y se actualiza el diagrama.
8. Se documenta el hallazgo y se propone una revisión trimestral.

**Resultado**: el inventario queda conciliado, con dueño, fecha y evidencia. La auditoría no se aprueba por tener un Excel bonito, sino porque los datos coinciden con la realidad y existe un proceso para mantenerlos.

## Preguntas de repaso

1. ¿Qué diferencia hay entre inventario, CMDB e IPAM?
2. ¿Qué campos mínimos debe tener un activo para poder rastrear su garantía?
3. ¿Por qué un descubrimiento de red no reemplaza al inventario?
4. ¿Cómo se detecta una IP duplicada y cómo se corrige?
5. ¿Qué debe incluir una ficha de servidor para facilitar la recuperación?
6. ¿Cuándo conviene un diagrama lógico y cuándo uno físico?
7. ¿Qué información no debe guardarse en un repositorio de documentación?
8. ¿Cómo se mantiene actualizada la documentación después de un cambio?
9. ¿Qué evidencia demostraría que un inventario está conciliado?
10. ¿Qué haría si encuentra un equipo crítico sin responsable?

## Referencias

- [NIST SP 800-128: Guide for Security-Focused Configuration Management](https://csrc.nist.gov/pubs/sp/800/128/final) — Documentación oficial. Consultado: 2026-12-11.
- [NIST SP 800-53 Rev. 5](https://csrc.nist.gov/pubs/sp/800/53/r5/final) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn: Get-CimInstance](https://learn.microsoft.com/en-us/powershell/module/cimcmdlets/get-ciminstance) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn: Get-NetIPConfiguration](https://learn.microsoft.com/en-us/powershell/module/nettcpip/get-netipconfiguration) — Documentación oficial. Consultado: 2026-12-11.
- [Nmap Reference Guide](https://nmap.org/book/man.html) — Documentación oficial. Consultado: 2026-12-11.
- [Git Documentation](https://git-scm.com/doc) — Documentación oficial. Consultado: 2026-12-11.
- [Mermaid Documentation](https://mermaid.js.org/intro/) — Documentación oficial. Consultado: 2026-12-11.
- [ISO/IEC 27001](https://www.iso.org/standard/27001) — Documentación oficial. Consultado: 2026-12-11.

## Navegación

- [Volver al README del módulo](README.md)
- [Lección 02: SOP, Markdown y Mermaid](02-sop-markdown-mermaid.md)
- [Laboratorio del módulo](LABORATORIO.md)
