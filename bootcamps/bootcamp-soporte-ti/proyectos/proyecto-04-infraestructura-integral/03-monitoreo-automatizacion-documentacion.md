# 03 — Monitoreo, automatización y documentación

Este documento completa la operación de Andes Soluciones S.A.C.: cómo se observa la infraestructura, cómo se automatizan tareas repetitivas, cómo se gestionan incidentes y continuidad, y qué documentación debe existir para que el entorno no dependa de una persona. Se apoya en [01-arquitectura-red-servidores.md](01-arquitectura-red-servidores.md) y [02-operacion-seguridad-respaldo.md](02-operacion-seguridad-respaldo.md).

---

## 1. Objetivo

Pasar de una operación reactiva (“el usuario llama cuando algo falla”) a una operación proactiva: detectar antes de que el usuario reporte, medir el servicio, automatizar lo repetible y documentar para transferir conocimiento.

---

## 2. Arquitectura de monitoreo

```mermaid
flowchart LR
  subgraph SEDES["Sedes"]
    DC["SRV-DC01 / DC02"]
    FS["SRV-FS01 / FS02"]
    APP["SRV-APP01"]
    NET["Switches y firewall"]
    EP["Endpoints críticos"]
  end
  subgraph MON["SRV-MON01 · 192.168.30.14"]
    Z["Zabbix Server"]
    DB[("PostgreSQL")]
    G["Grafana"]
    Z --> DB
    G --> DB
  end
  DC -->|"Agente / SNMP"| Z
  FS -->|"Agente"| Z
  APP -->|"Agente / HTTP"| Z
  NET -->|"SNMP v3"| Z
  EP -->|"Agente"| Z
  Z -->|"Alertas"| MAIL["Correo / Teams"]
  Z -->|"Alertas"| SMS["Guardia"]
```

**Diseño:** un servidor Zabbix en Lima monitorea ambas sedes a través de la VPN. Si el enlace cae, un Zabbix Proxy en Arequipa mantiene la recolección local y sincroniza al recuperar la conexión. Grafana consume la base de Zabbix para tableros ejecutivos.

---

## 3. Inventario monitoreado

| Host | Rol | Método | Métricas principales |
|---|---|---|---|
| `SRV-DC01` | AD, DNS, DHCP | Agente Zabbix | CPU, RAM, disco, servicios NTDS/DNS/DHCP, replicación |
| `SRV-DC02` | DC secundario | Agente | Servicios, replicación, hora |
| `SRV-FS01` | Archivos | Agente | Disco, SMB, colas, latencia, backups |
| `SRV-FS02` | DFS | Agente | Replicación, disco, disponibilidad |
| `SRV-APP01` | ERP | Agente + checks HTTP | Proceso, puerto, tiempo de respuesta |
| `SRV-BKP01` | Respaldo | Agente | Jobs, repositorio, errores |
| `SRV-MON01` | Monitoreo | Agente | Salud del propio monitoreo |
| Firewall / switches | Red | SNMP v3 | Interfaces, CPU, sesiones, VPN, errores |
| Impresoras | Periféricos | SNMP | Tóner, estado, cola |
| Endpoints críticos | Usuarios clave | Agente | Disco, Defender, últimos parches |

---

## 4. Métricas, umbrales y alertas

| Métrica | Advertencia | Crítico | Acción |
|---|---|---|---|
| CPU sostenida | > 80 % 15 min | > 95 % 10 min | Revisar procesos, capacidad |
| RAM disponible | < 15 % | < 5 % | Revisar fugas, ampliar |
| Disco libre | < 20 % | < 10 % | Limpiar, mover datos, ampliar |
| Latencia WAN | > 80 ms | > 150 ms | Revisar ISP, QoS, MTU |
| Pérdida de paquetes | > 1 % | > 5 % | Revisar enlace y errores |
| Servicio crítico | Detenido 1 min | Detenido 3 min | Reiniciar y escalar |
| Backup | Fallido 1 vez | 2 veces seguidas | Corregir y restaurar prueba |
| AD replicación | > 1 h de retraso | Error | `repadmin`, DNS, red |
| Defender | Firma > 2 días | > 7 días | Actualizar y revisar agente |
| Cola de impresión | > 20 trabajos | > 50 | Revisar spooler y dispositivo |
| Certificado | < 30 días | < 7 días | Renovar |
| UPS | Batería < 50 % | En batería | Revisar energía |

**Regla:** toda alerta debe tener propietario, acción y documentación. Una alerta que nadie atiende se elimina o se corrige; no se deja “para que suene”.

---

## 5. Configuración de Zabbix

### Alta de host

1. `Data collection → Hosts → Create host`.
2. Nombre visible: `SRV-FS01`; grupo: `Servidores Windows`.
3. Interfaz: IP `192.168.30.11`, puerto 10050 (agente) o 161 (SNMP).
4. Plantilla: `Windows by Zabbix agent` o `Windows by Zabbix agent active`.
5. Macros: `{$DISK.CRITICAL}` = `10`, `{$DISK.WARNING}` = `20`.
6. Guardar y esperar la primera recolección.

### Verificación desde el servidor

```bash
# Agente Zabbix
zabbix_get -s 192.168.30.11 -k system.hostname

# SNMP v3 (ejemplo; ajustar credenciales)
snmpwalk -v3 -l authPriv -u monitor -a SHA -A "[AUTH-PASS]" -x AES -X "[PRIV-PASS]" 192.168.30.1 1.3.6.1.2.1.1
```

### Alerta por correo o Teams

- `Alerts → Media types`: configurar SMTP o webhook de Teams.
- `Users → Media`: asociar el medio y el horario de guardia.
- `Actions → Trigger actions`: condición de severidad, mensaje y escalamiento.
- Probar con `Test` y documentar la recepción.

### Dashboard mínimo

| Panel | Contenido |
|---|---|
| Disponibilidad | Hosts UP/DOWN por sede |
| Capacidad | CPU, RAM y disco de servidores |
| Servicios | Estado de AD, DNS, DHCP, SMB, ERP |
| Red | Latencia, pérdida, ancho de banda, VPN |
| Respaldos | Éxito/fallo de los últimos 7 días |
| Seguridad | Alertas de Defender y parches pendientes |
| Mesa de ayuda | Tickets abiertos, P1/P2, SLA |

---

## 6. Logs y correlación

### Windows

```powershell
# Errores críticos de las últimas 24 horas
Get-WinEvent -FilterHashtable @{LogName='System'; Level=1,2; StartTime=(Get-Date).AddDays(-1)} |
  Select-Object TimeCreated, Id, ProviderName, Message -First 30

# Inicios de sesión fallidos (security)
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4625; StartTime=(Get-Date).AddHours(-24)} |
  Select-Object TimeCreated, Message -First 20
```

### Linux

```bash
journalctl --since "24 hours ago" -p err
journalctl -u ssh --since today
tail -n 100 /var/log/auth.log
```

### Centralización

- Enviar eventos de Windows y Linux a Syslog o a un SIEM.
- Retener logs según política (mínimo 90 días para investigación).
- Sincronizar la hora de todos los equipos (NTP).
- Proteger los logs contra modificación.

---

## 7. Automatización con PowerShell

### Reporte diario de salud

```powershell
$Servidores = "SRV-DC01","SRV-DC02","SRV-FS01","SRV-FS02","SRV-APP01","SRV-BKP01"
$Reporte = foreach ($s in $Servidores) {
    try {
        $disco = Get-CimInstance Win32_LogicalDisk -ComputerName $s -Filter "DriveType=3" -ErrorAction Stop
        foreach ($d in $disco) {
            [pscustomobject]@{
                Servidor = $s
                Unidad   = $d.DeviceID
                LibreGB  = [math]::Round($d.FreeSpace/1GB,1)
                TotalGB  = [math]::Round($d.Size/1GB,1)
                PorcentajeLibre = [math]::Round(($d.FreeSpace/$d.Size)*100,1)
                Fecha = Get-Date
            }
        }
    } catch {
        [pscustomobject]@{ Servidor=$s; Unidad="ERROR"; LibreGB=$null; TotalGB=$null; PorcentajeLibre=$null; Fecha=Get-Date }
    }
}
$Reporte | Export-Csv "D:\Reportes\salud-diaria.csv" -NoTypeInformation -Encoding UTF8
$Reporte | Where-Object PorcentajeLibre -lt 20 | Format-Table -AutoSize
```

### Inventario semanal

```powershell
$Equipos = Get-ADComputer -Filter * -SearchBase "OU=Equipos,OU=Andes,DC=andes,DC=local" |
           Select-Object -ExpandProperty Name

$Inventario = Invoke-Command -ComputerName $Equipos -ErrorAction SilentlyContinue -ScriptBlock {
    [pscustomobject]@{
        Equipo = $env:COMPUTERNAME
        SO = (Get-CimInstance Win32_OperatingSystem).Caption
        CPU = (Get-CimInstance Win32_Processor).Name
        RAMGB = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB,1)
        DiscoLibreGB = [math]::Round((Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'").FreeSpace/1GB,1)
        UltimoArranque = (Get-CimInstance Win32_OperatingSystem).LastBootUpTime
    }
}
$Inventario | Export-Csv "D:\Reportes\inventario-semanal.csv" -NoTypeInformation -Encoding UTF8
```

### Tarea programada

```powershell
$Accion = New-ScheduledTaskAction -Execute "pwsh.exe" -Argument "-File D:\Scripts\SaludServidores.ps1"
$Disparador = New-ScheduledTaskTrigger -Daily -At "07:00"
$Principal = New-ScheduledTaskPrincipal -UserId "ANDES\svc-monitor" -LogonType Password -RunLevel Highest
Register-ScheduledTask -TaskName "Reporte-Salud-Diario" -Action $Accion -Trigger $Disparador -Principal $Principal
```

**Buenas prácticas:** ejecutar con una cuenta de servicio de mínimo privilegio, registrar errores, no guardar contraseñas en el script y probar en un piloto antes de generalizar.

---

## 8. Inventario y CMDB

- GLPI Agent en servidores y estaciones; frecuencia diaria.
- Sincronización con Active Directory para usuarios y equipos.
- Campos obligatorios: nombre, serie, IP, MAC, ubicación, responsable, garantía, licencia y estado.
- Relaciones: servidor → VM → servicio → usuarios.
- Revisión mensual de activos sin agente o sin actualización.
- Bajas con acta y borrado seguro antes de reutilizar el equipo.

---

## 9. Gestión de incidentes y continuidad

### Prioridades

| Prioridad | Criterio | Respuesta | Resolución | Comunicación |
|---|---|---|---|---|
| P1 | Servicio crítico caído para toda la empresa | 10 min | 4 h | Cada 30 min |
| P2 | Área o servicio importante afectado | 30 min | 8 h | Cada 2 h |
| P3 | Usuario o función limitada | 2 h | 24 h | Al cerrar |
| P4 | Solicitud o consulta | 8 h | 72 h | Al cerrar |

### Runbook P1 — Servidor de archivos inaccesible

1. Confirmar el alcance: ¿un usuario, un área o todos?
2. Verificar Zabbix, ping, puerto 445 y disponibilidad de la VM.
3. Revisar eventos de `SRV-FS01`, espacio en disco y servicios SMB.
4. Si el host está caído, verificar Hyper-V y migrar/restaurar la VM.
5. Comunicar estado y workaround (acceso temporal a DFS o copia).
6. Restaurar el servicio y validar con un usuario.
7. Documentar causa raíz, tiempo y acciones preventivas.

### Escenarios de continuidad

| Escenario | Impacto | RTO | RPO | Estrategia |
|---|---|---|---|---|
| Falla de un host Hyper-V | Varias VM | 2 h | 24 h | Migración/restauración |
| Pérdida de `SRV-FS01` | Archivos | 4 h | 4 h | Restaurar VM + DFS |
| Ransomware | Datos y endpoints | 8 h | 1 h | Aislar, restaurar copia inmutable |
| Caída de VPN | Sede Arequipa | 4 h | 0 | Enlace de respaldo / DC local |
| Caída de Microsoft 365 | Correo y colaboración | Proveedor | Proveedor | Plan de comunicación y canales alternos |
| Pérdida del DC principal | Autenticación | 2 h | 24 h | DC secundario y transferencia FSMO |
| Falla de UPS | Servidores | 30 min | 0 | Apagado ordenado y generador |

### Prueba de continuidad

- Definir alcance, responsables y hora.
- Simular el escenario en un entorno aislado o con una VM de prueba.
- Medir el RTO real y comparar con el objetivo.
- Registrar brechas, acciones y fecha de reevaluación.
- No declarar “probado” sin evidencia de restauración y verificación funcional.

---

## 10. Documentación obligatoria

| Documento | Contenido | Responsable | Revisión |
|---|---|---|---|
| Diagrama de red | VLAN, enlaces, IPs, VPN | Infraestructura | Trimestral |
| Plan de direccionamiento | Subredes, gateways, DHCP, reservas | Infraestructura | Al cambiar |
| Inventario de servidores | Rol, IP, recursos, licencia, responsable | Infraestructura | Mensual |
| Inventario de activos | Usuario, equipo, serie, garantía | Soporte | Mensual |
| Matriz de permisos | Carpeta, grupo, NTFS, SMB, auditoría | Soporte L2 | Trimestral |
| Catálogo de servicios | Servicio, SLA, propietario, canal | Jefatura TI | Semestral |
| Runbooks | P1/P2, backups, altas y bajas | Todo el equipo | Semestral |
| Plan de respaldo | Alcance, frecuencia, retención, pruebas | Infraestructura | Anual |
| Plan de continuidad | BIA, RTO/RPO, escenarios, contactos | Jefatura TI | Anual |
| Registro de cambios | Fecha, cambio, riesgo, aprobación, rollback | Responsable del cambio | Continuo |
| Informe mensual | Disponibilidad, SLA, incidentes, mejoras | Jefatura TI | Mensual |

**Formato:** Markdown en Git, con revisión y control de versiones. Los documentos críticos también se publican en PDF para aprobación.

---

## 11. Validación y cierre del proyecto

| # | Prueba | Evidencia | Criterio |
|---|---|---|---|
| 1 | Red segmentada | `show vlan`, ping entre VLAN | Usuarios, servidores y voz separados |
| 2 | VPN activa | Estado de túnel, ping entre sedes | Latencia y pérdida dentro del umbral |
| 3 | AD y DNS | `dcdiag`, `repadmin`, `Resolve-DnsName` | Sin errores críticos |
| 4 | DHCP | Cliente en cada VLAN obtiene IP | Gateway y DNS correctos |
| 5 | GPO | `gpresult /r` | Políticas aplicadas |
| 6 | Permisos | Prueba positiva y negativa | Solo el grupo autorizado accede |
| 7 | M365 | Usuario accede a correo, Teams y OneDrive | MFA y licencia activos |
| 8 | Respaldo | Job exitoso + restauración | RTO medido y documentado |
| 9 | Monitoreo | Host y alerta en Zabbix | Alerta llega al responsable |
| 10 | Inventario | Activo en GLPI | Datos completos y actualizados |
| 11 | Automatización | Script programado | Reporte generado y registrado |
| 12 | Documentación | Paquete completo | Otro técnico puede operar con él |

**Acta de cierre:** incluye alcance entregado, limitaciones, riesgos residuales, responsables, fecha y firma de la jefatura. Las limitaciones deben ser explícitas: por ejemplo, “un solo enlace WAN en Arequipa” o “respaldo de M365 con retención de 12 meses”.

---

## 12. Diagnóstico del monitoreo y la automatización

| Síntoma | Causa probable | Solución |
|---|---|---|
| Zabbix no recibe datos | Agente detenido, firewall, IP | `zabbix_get`, servicio, puerto 10050 |
| Alertas duplicadas | Trigger mal definido o proxy | Revisar dependencias y acciones |
| Falso positivo de CPU | Pico puntual | Ajustar ventana y umbral |
| Script falla en remoto | WinRM, credenciales, DNS | `Test-WSMan`, `Enable-PSRemoting` |
| CSV vacío | Error silencioso en el pipeline | `-ErrorAction Stop` y log |
| Tarea no ejecuta | Cuenta sin permisos o ruta | Revisar historial y principal |
| Dashboard sin datos | Fuente o consulta | Probar query en Zabbix/Grafana |
| Alerta no llega | Media type o acción | Probar envío y revisar logs |

---

## 13. Referencias

- [Zabbix Documentation](https://www.zabbix.com/documentation/current/en/manual) — Zabbix. Consultado: 2026-12-11.
- [Grafana Documentation](https://grafana.com/docs/) — Grafana Labs. Consultado: 2026-12-11.
- [SNMP](https://learn.microsoft.com/en-us/troubleshoot/windows-server/networking/configure-snmp-service) — Microsoft Learn. Consultado: 2026-12-11.
- [PowerShell Remoting](https://learn.microsoft.com/en-us/powershell/scripting/security/remoting/running-remote-commands) — Microsoft Learn. Consultado: 2026-12-11.
- [GLPI Agent](https://glpi-agent.readthedocs.io/) — GLPI. Consultado: 2026-12-11.
- [NIST Cybersecurity Framework](https://www.nist.gov/cyberframework) — NIST. Consultado: 2026-12-11.
- [ITIL 4](https://www.peoplecert.org/business/ITIL/itil-4) — PeopleCert. Consultado: 2026-12-11.

---

## 14. Cierre del proyecto

Con este documento se completa la trilogía del Proyecto 04:

1. [Arquitectura de red y servidores](01-arquitectura-red-servidores.md).
2. [Operación, seguridad y respaldo](02-operacion-seguridad-respaldo.md).
3. Monitoreo, automatización y documentación.

El entregable final es un paquete documental y técnico que otra persona puede operar, auditar y recuperar. Si alguna pieza no está probada, se declara como limitación; no se presenta como terminada.
