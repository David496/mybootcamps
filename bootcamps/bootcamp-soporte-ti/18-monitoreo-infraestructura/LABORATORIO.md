# Laboratorio 18 — Monitoreo con Zabbix, SNMP y Grafana

**Módulo:** 18 — Monitoreo de infraestructura  
**Duración estimada:** 5 horas  
**Empresa de referencia:** Andes Soluciones S.A.C.  
**Red:** `192.168.10.0/24` · **Monitor:** `SRV-MON01` (`192.168.10.30`)

## 1. Objetivo del laboratorio

Desplegar una plataforma de monitoreo para Andes Soluciones S.A.C., agregar `SRV-DC01` (`192.168.10.10`) y `SRV-FS01` (`192.168.10.11`) por SNMP, verificar métricas, configurar una alerta, centralizar un evento Syslog, consultar logs con `journalctl` y construir un dashboard conceptual en Grafana.

Al finalizar, el estudiante tendrá:

- Zabbix 7.0 LTS y Grafana funcionando en Docker.
- Dos servidores Windows monitoreados por SNMP.
- Un host Linux monitoreado por agente.
- Una alerta probada y documentada.
- Un dashboard con disponibilidad, CPU, memoria, disco y red.
- Un informe de disponibilidad y una proyección de capacidad.
- Un plan de mantenimiento preventivo.

## 2. Escenario empresarial

La jefatura de TI de Andes pide visibilidad sobre los servidores críticos y evidencia mensual de disponibilidad. El presupuesto no permite una herramienta comercial de alto costo, así que se implementa Zabbix con Docker sobre una VM Linux y se usa Grafana para la vista gerencial.

`SRV-DC01` presta servicios de dominio, DNS y autenticación. `SRV-FS01` presta archivos compartidos y respaldo. Una caída de cualquiera de los dos afecta a los 80 usuarios. El monitor debe avisar antes de que el usuario llame.

## 3. Requisitos

| Recurso | Mínimo | Recomendado |
|---|---|---|
| Host físico | 16 GB RAM, 4 vCPU, 80 GB libres | 32 GB RAM, SSD |
| VM de monitoreo | Ubuntu Server 24.04 LTS, 4 GB RAM, 2 vCPU, 40 GB | 8 GB RAM, 4 vCPU |
| VM Windows Server | 4 GB RAM, 2 vCPU, 40 GB | Windows Server 2022/2025 |
| Windows 11 (opcional) | 4 GB RAM | Para consultas CIM locales |
| Docker | Engine 24+, Compose v2 | Última versión estable |
| Red | `192.168.10.0/24`, host-only o NAT | VLAN de gestión |
| Navegador | Chrome, Edge o Firefox actualizado | — |

**Advertencia:** no ejecute este laboratorio en la red de producción sin autorización. Los escaneos SNMP y los cambios de firewall deben coordinarse. Use contraseñas de laboratorio y no reutilice credenciales corporativas.

## 4. Topología

```mermaid
flowchart LR
  subgraph Sede Lima
    DC[SRV-DC01<br/>192.168.10.10]
    FS[SRV-FS01<br/>192.168.10.11]
    MON[SRV-MON01<br/>192.168.10.30]
    SW[SW-LIMA-01]
  end
  DC --- SW
  FS --- SW
  MON --- SW
  MON -->|SNMP 161| DC
  MON -->|SNMP 161| FS
  MON -->|Docker| Z[Zabbix + Grafana]
  MON -->|Syslog 514| R[rsyslog]
  Z --> D[(PostgreSQL)]
```

Direcciones y nombres:

| Host | IP | Rol |
|---|---|---|
| `SRV-DC01` | `192.168.10.10` | AD, DNS, autenticación |
| `SRV-FS01` | `192.168.10.11` | Archivos y respaldo |
| `SRV-MON01` | `192.168.10.30` | Zabbix, Grafana, rsyslog |
| `SRV-LNX01` (opcional) | `192.168.10.40` | Cliente Linux para Syslog |

## 5. Preparación de la VM de monitoreo

### 5.1 Instalar Ubuntu Server 24.04 LTS

Cree una VM con 4 GB de RAM, 2 vCPU, 40 GB de disco y red host-only/NAT. Configure una IP estática o reserva DHCP:

```bash
sudo nano /etc/netplan/50-cloud-init.yaml
```

Ejemplo con `ens33`; ajuste el nombre real de la interfaz:

```yaml
network:
  version: 2
  ethernets:
    ens33:
      addresses:
        - 192.168.10.30/24
      routes:
        - to: default
          via: 192.168.10.1
      nameservers:
        addresses:
          - 192.168.10.10
          - 1.1.1.1
```

```bash
sudo netplan apply
ip -brief address
ping -c 3 192.168.10.10
```

### 5.2 Instalar Docker

```bash
sudo apt update
sudo apt install -y ca-certificates curl gnupg
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg |
  sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo $VERSION_CODENAME) stable" |
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io \
  docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
sudo docker run --rm hello-world
```

Opcional, para usar Docker sin `sudo`:

```bash
sudo usermod -aG docker "$USER"
newgrp docker
```

Pertenecer al grupo `docker` equivale a privilegios de root; no lo haga en equipos compartidos sin justificación.

### 5.3 Verificar puertos y reloj

```bash
date
timedatectl
sudo ss -lntup | grep -E ':(80|443|8080|3000|10051|514)\b' || true
```

Sincronice la hora. Un desfase entre Zabbix y los hosts rompe la correlación de eventos.

## 6. Desplegar Zabbix y Grafana

### 6.1 Crear el proyecto

```bash
sudo mkdir -p /opt/zabbix-lab
sudo chown "$USER":"$USER" /opt/zabbix-lab
cd /opt/zabbix-lab
```

### 6.2 Crear `.env`

```ini
POSTGRES_PASSWORD=ZabbixLab2026_Cambiar
GRAFANA_PASSWORD=GrafanaLab2026_Cambiar
```

```bash
chmod 600 .env
```

### 6.3 Crear `compose.yaml`

```yaml
services:
  postgres-server:
    image: postgres:16-alpine
    restart: unless-stopped
    environment:
      POSTGRES_USER: zabbix
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
      POSTGRES_DB: zabbix
    volumes:
      - postgres-data:/var/lib/postgresql/data

  zabbix-server:
    image: zabbix/zabbix-server-pgsql:ubuntu-7.0-latest
    restart: unless-stopped
    environment:
      DB_SERVER_HOST: postgres-server
      POSTGRES_USER: zabbix
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
      POSTGRES_DB: zabbix
      ZBX_ENABLE_SNMP_TRAPS: "true"
    ports:
      - "10051:10051"
      - "162:162/udp"
    depends_on:
      - postgres-server
    volumes:
      - zabbix-scripts:/usr/lib/zabbix/alertscripts
      - zabbix-externalscripts:/usr/lib/zabbix/externalscripts

  zabbix-web-nginx-pgsql:
    image: zabbix/zabbix-web-nginx-pgsql:ubuntu-7.0-latest
    restart: unless-stopped
    environment:
      ZBX_SERVER_HOST: zabbix-server
      DB_SERVER_HOST: postgres-server
      POSTGRES_USER: zabbix
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
      POSTGRES_DB: zabbix
      PHP_TZ: America/Lima
    ports:
      - "8080:8080"
    depends_on:
      - postgres-server
      - zabbix-server

  zabbix-agent:
    image: zabbix/zabbix-agent:ubuntu-7.0-latest
    restart: unless-stopped
    environment:
      ZBX_SERVER_HOST: zabbix-server
      ZBX_HOSTNAME: SRV-MON01
    ports:
      - "10050:10050"

  grafana:
    image: grafana/grafana:11.4.0
    restart: unless-stopped
    environment:
      GF_SECURITY_ADMIN_PASSWORD: ${GRAFANA_PASSWORD}
      GF_PLUGINS_PREINSTALL: alexanderzobnin-zabbix-app
      GF_USERS_ALLOW_SIGN_UP: "false"
    ports:
      - "3000:3000"
    volumes:
      - grafana-data:/var/lib/grafana
    depends_on:
      - zabbix-web-nginx-pgsql

volumes:
  postgres-data:
  zabbix-scripts:
  zabbix-externalscripts:
  grafana-data:
```

### 6.4 Levantar

```bash
sudo docker compose up -d
sudo docker compose ps
sudo docker compose logs --tail=100 zabbix-server
```

Verificación:

```bash
curl -I http://192.168.10.30:8080/
curl -I http://192.168.10.30:3000/
```

**Resultado esperado:** los cinco contenedores en estado `running` (o `healthy` cuando aplique) y respuestas HTTP 200/302.

### 6.5 Primer acceso

1. Abra `http://192.168.10.30:8080`.
2. Inicie sesión con `Admin` / `zabbix`.
3. Cambie la contraseña inmediatamente.
4. Abra `http://192.168.10.30:3000`.
5. Inicie sesión con `admin` y la contraseña definida en `.env`.
6. Cambie la contraseña si el asistente lo solicita.

No exponga estos puertos a Internet. El laboratorio debe quedar en la red de gestión.

## 7. Configurar SNMP en los servidores Windows

Repita en `SRV-DC01` y `SRV-FS01` con PowerShell elevado.

### 7.1 Instalar el servicio

```powershell
Install-WindowsFeature -Name SNMP-Service -IncludeManagementTools
Get-Service SNMP
Restart-Service SNMP
```

En Windows 11 use la característica opcional:

```powershell
Enable-WindowsOptionalFeature -Online -FeatureName SNMP -All -NoRestart
```

### 7.2 Comunidad de solo lectura

1. Abra `services.msc`.
2. **SNMP Service > Propiedades > Seguridad**.
3. Agregue la comunidad `AndesRO` con derechos de **solo lectura**.
4. Agregue el host `192.168.10.30` como gerente autorizado.
5. Aplique y reinicie el servicio.

### 7.3 Firewall

```powershell
New-NetFirewallRule -DisplayName 'SNMP desde SRV-MON01' `
  -Direction Inbound -Protocol UDP -LocalPort 161 `
  -RemoteAddress 192.168.10.30 -Action Allow
```

### 7.4 Verificar desde SRV-MON01

```bash
sudo apt install -y snmp
snmpwalk -v2c -c AndesRO 192.168.10.10 1.3.6.1.2.1.1
snmpwalk -v2c -c AndesRO 192.168.10.11 1.3.6.1.2.1.1
```

**Resultado esperado:** `sysDescr`, `sysName` y `sysUpTime` de cada servidor. Si hay timeout, revise firewall, comunidad, ruta y ACL antes de continuar.

## 8. Agregar los hosts en Zabbix

### 8.1 Crear el grupo

1. **Data collection > Host groups > Create host group**.
2. Nombre: `Andes / Servidores`.

### 8.2 Crear SRV-DC01

1. **Data collection > Hosts > Create host**.
2. Nombre: `SRV-DC01`; grupo: `Andes / Servidores`.
3. Interfaz **SNMP**: `192.168.10.10`, puerto `161`, versión `SNMPv2c`.
4. Macro `{$SNMP_COMMUNITY}` = `AndesRO` (marque como secreta si está disponible).
5. Plantilla: `Windows by SNMP` (o `Generic by SNMP` si no existe).
6. Guarde y espere dos minutos.
7. **Monitoring > Latest data**, filtre `SRV-DC01`.

Repita para `SRV-FS01` con `192.168.10.11`.

### 8.3 Agregar SRV-MON01 por agente

1. **Data collection > Hosts > Create host**.
2. Nombre: `SRV-MON01`; grupo: `Andes / Servidores`.
3. Interfaz **Agent**: `192.168.10.30`, puerto `10050`.
4. Plantilla: `Linux by Zabbix agent`.
5. Guarde y verifique **Latest data**.

### 8.4 Verificación

```text
Host SRV-DC01: datos de CPU, memoria, disco y red con hora reciente.
Host SRV-FS01: datos de CPU, memoria, disco y red con hora reciente.
Host SRV-MON01: datos de CPU, memoria, disco y carga.
```

Si un host aparece `SNMP not available`, revise la comunidad y el firewall. Si aparece `No data`, revise la plantilla y la interfaz.

## 9. Consultas PowerShell y CIM

Ejecute en `SRV-DC01` o `SRV-FS01` y guarde la salida en `C:\Lab18\`:

```powershell
New-Item -ItemType Directory -Path C:\Lab18 -Force

$os = Get-CimInstance Win32_OperatingSystem
[PSCustomObject]@{
  Host = $os.CSName
  SO = $os.Caption
  Version = $os.Version
  RAMTotalGB = [math]::Round($os.TotalVisibleMemorySize/1MB,1)
  RAMLibreGB = [math]::Round($os.FreePhysicalMemory/1MB,1)
  UltimoArranque = $os.LastBootUpTime
} | Export-Csv C:\Lab18\sistema.csv -NoTypeInformation -Encoding UTF8

Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" |
  Select-Object DeviceID, VolumeName,
    @{N='LibreGB';E={[math]::Round($_.FreeSpace/1GB,1)}},
    @{N='TotalGB';E={[math]::Round($_.Size/1GB,1)}} |
  Export-Csv C:\Lab18\discos.csv -NoTypeInformation -Encoding UTF8

Get-NetAdapter |
  Select-Object Name, Status, MacAddress, LinkSpeed |
  Export-Csv C:\Lab18\red.csv -NoTypeInformation -Encoding UTF8
```

Métricas en vivo:

```powershell
Get-Counter '\Processor(_Total)\% Processor Time',
            '\Memory\Available MBytes' `
  -SampleInterval 5 -MaxSamples 3 |
  Select-Object -ExpandProperty CounterSamples |
  Select-Object Path, CookedValue
```

Consulta remota opcional, si PowerShell Remoting está habilitado:

```powershell
Invoke-Command -ComputerName SRV-DC01, SRV-FS01 -ScriptBlock {
  Get-CimInstance Win32_OperatingSystem |
    Select-Object CSName, LastBootUpTime
}
```

**Resultado esperado:** archivos CSV con datos del servidor y valores de CPU/memoria coherentes. Documente la fecha y el host.

## 10. Logs: journalctl y Syslog

### 10.1 journalctl

```bash
journalctl --since "30 min ago" --no-pager | tail -n 30
logger -p local0.info "Prueba LAB18 desde SRV-MON01"
sleep 2
journalctl -p info --since "2 min ago" --no-pager | tail -n 10
journalctl --disk-usage
```

### 10.2 Servidor Syslog

Cree `/etc/rsyslog.d/10-remotes.conf`:

```ini
module(load="imudp")
input(type="imudp" port="514")

module(load="imtcp")
input(type="imtcp" port="514")

$FileCreateMode 0640
$DirCreateMode 0750

template(name="PerHost" type="string"
  string="/var/log/remote/%HOSTNAME%/%$YEAR%-%$MONTH%-%$DAY%.log")

*.* action(type="omfile" dynaFile="PerHost")
```

```bash
sudo systemctl restart rsyslog
sudo ufw allow from 192.168.10.0/24 to any port 514 proto udp
logger --server 127.0.0.1 --port 514 --udp --tag LAB18 "Prueba Syslog LAB18"
sleep 2
sudo find /var/log/remote -type f -maxdepth 2
sudo tail -n 5 /var/log/remote/SRV-MON01/$(date +%F).log
```

**Resultado esperado:** el archivo del host contiene la línea `Prueba Syslog LAB18`. Si no aparece, revise `imudp`, firewall y que `logger` haya enviado al puerto correcto.

## 11. Crear una alerta y probarla

### 11.1 Trigger de CPU

1. **Data collection > Hosts > SRV-DC01 > Triggers > Create trigger**.
2. Nombre: `CPU alta en SRV-DC01`.
3. Severidad: `Warning`.
4. Expresión: `min(/SRV-DC01/system.cpu.util,5m)>85` (ajuste la clave al item real).
5. Recuperación: `max(/SRV-DC01/system.cpu.util,10m)<75`.
6. Guarde y confirme que la expresión es válida.

### 11.2 Prueba controlada

Para probar sin afectar producción, use el host `SRV-MON01` y un umbral de laboratorio:

1. Cree un trigger temporal con `last(/SRV-MON01/system.cpu.util)>1`.
2. Espere el siguiente ciclo de recolección.
3. Verifique **Monitoring > Problems** y la notificación.
4. Deshabilite o elimine el trigger temporal.
5. Documente la prueba y restaure la configuración.

También puede detener temporalmente el servicio SNMP en un host de laboratorio y observar el evento de indisponibilidad; restáurelo al terminar.

### 11.3 Notificación

1. **Alerts > Media types**: configure correo o webhook.
2. **Users > Media**: asocie el medio al usuario administrador.
3. **Alerts > Actions > Trigger actions**: cree una acción para `Warning` y superiores.
4. Use **Test** para enviar una notificación.
5. Documente el canal y el destinatario.

## 12. Grafana: data source y dashboard

### 12.1 Usuario de solo lectura en Zabbix

1. **Users > User roles > Create user role**: `Grafana Read`, tipo `User`, acceso de lectura.
2. **Users > Create user**: `grafana-ro`, rol `Grafana Read`.
3. Asigne acceso al grupo `Andes / Servidores`.

### 12.2 Data source

1. En Grafana: **Connections > Data sources > Add data source > Zabbix**.
2. URL interna: `http://zabbix-web-nginx-pgsql:8080/api_jsonrpc.php`.
3. Usuario: `grafana-ro`; contraseña: la definida.
4. Active `Trends`.
5. **Save & test**.

### 12.3 Dashboard conceptual

Cree `Andes — Operación TI` con las filas y paneles de la tabla. Use la variable `$host` con los hosts `SRV-DC01`, `SRV-FS01` y `SRV-MON01`.

| Fila | Panel | Tipo | Consulta / criterio |
|---|---|---|---|
| Resumen | Hosts disponibles | Stat | Conteo de hosts `up` |
| Resumen | Problemas activos | Stat | Severidad >= Warning |
| Recursos | CPU | Time series | `system.cpu.util` del host |
| Recursos | Memoria disponible | Time series | `vm.memory.size[available]` o equivalente |
| Almacenamiento | Disco libre | Bar gauge | `vfs.fs.size[/,pfree]` |
| Red | Tráfico | Time series | `net.if.in` / `net.if.out` |
| Servicios | Estado de servicios | Table | Items de servicio del template |
| Capacidad | Proyección | Text / Stat | Cálculo documentado |
| Logs | Eventos recientes | Table | Eventos de Zabbix o fuente de logs |

Ajuste las claves a los items reales de cada plantilla. No copie una consulta sin verificar que existe en **Latest data**.

### 12.4 Verificación del dashboard

- El panel de CPU muestra datos de los tres hosts.
- El panel de disco muestra el volumen correcto.
- La variable `$host` cambia todos los paneles.
- La zona horaria es `America/Lima`.
- Un problema de Zabbix aparece en el panel de resumen.

## 13. Informe de disponibilidad y capacidad

### 13.1 Disponibilidad de diciembre

Diciembre tiene 31 días:

```text
Minutos del mes = 31 × 24 × 60 = 44.640
```

Datos del escenario:

| Servicio | Caída no planificada | Mantenimiento planificado |
|---|---|---|
| `SRV-DC01` | 15 min | 0 min |
| `SRV-FS01` | 45 min | 30 min (excluido) |

Cálculo con PowerShell:

```powershell
$periodo = 44640
$dc = [math]::Round((($periodo - 15) / $periodo) * 100, 3)
$fs = [math]::Round((($periodo - 45) / $periodo) * 100, 3)
[PSCustomObject]@{ Servicio='SRV-DC01'; Disponibilidad=$dc }
[PSCustomObject]@{ Servicio='SRV-FS01'; Disponibilidad=$fs }
```

**Resultado esperado:** `SRV-DC01 = 99,966 %` y `SRV-FS01 = 99,899 %`, excluyendo el mantenimiento planificado de FS01.

### 13.2 Proyección de capacidad

Datos de `SRV-FS01`:

```text
Disco C: total: 500 GB
Usado: 410 GB
Libre: 90 GB
Crecimiento: 5 GB/mes
Umbral de alerta: 15 % = 75 GB
Meses hasta el umbral: (90 - 75) / 5 = 3 meses
Meses hasta llenarse: 90 / 5 = 18 meses
```

Conclusión: la alerta al 15 % da tres meses para ampliar o limpiar. Si la compra tarda más, el umbral debe subir o el crecimiento debe reducirse.

### 13.3 Plan de mantenimiento

| Frecuencia | Tarea | Responsable |
|---|---|---|
| Diaria | Revisar problemas y backup | Soporte |
| Semanal | Revisar disco, eventos y capacidad | Infraestructura |
| Mensual | Parches y prueba de restauración | Infraestructura |
| Trimestral | Firmware, certificados y UPS | Infraestructura |
| Semestral | Revisión de runbooks | TI |

## 14. Criterios de verificación

| Criterio | Evidencia | Puntaje |
|---|---|---|
| Stack desplegado | `docker compose ps` con servicios arriba | 15 % |
| Hosts SNMP | `Latest data` con datos de DC01 y FS01 | 20 % |
| Host Linux | Datos del agente de MON01 | 10 % |
| Alerta probada | Captura de problema y resolución | 15 % |
| Syslog / journalctl | Archivo remoto y consulta de logs | 10 % |
| Dashboard | Captura con variables y cinco paneles | 15 % |
| Informe | Disponibilidad y capacidad calculadas | 10 % |
| Documentación | Runbook y plan de mantenimiento | 5 % |

## 15. Errores frecuentes y solución

| Error | Causa | Solución |
|---|---|---|
| `permission denied` al usar Docker | Usuario sin grupo docker | Usar `sudo` o agregar al grupo |
| Puerto 8080 ocupado | Otro servicio en el host | Cambiar el mapeo de puertos |
| Zabbix muestra error de base de datos | Contraseña o arranque de PostgreSQL | Revisar `.env` y logs |
| `snmpwalk` timeout | Firewall, community o ACL | Verificar UDP 161 y gerente autorizado |
| Host sin datos | Interfaz o plantilla incorrecta | Revisar IP, puerto y macro |
| Grafana no conecta | URL o credenciales | Usar URL interna y usuario de solo lectura |
| Plugin no aparece | No se instaló o no se habilitó | Revisar logs y habilitar en Plugins |
| Syslog no llega | `imudp` o firewall | Revisar configuración y `ss -lunp` |
| Hora desfasada | Zona horaria | Ajustar `PHP_TZ` y hora del host |
| Trigger no se dispara | Clave de item incorrecta | Verificar en Latest data |

## 16. Entregables

1. `compose.yaml` y `.env` sin contraseñas reales.
2. Captura de `docker compose ps`.
3. Captura de `Latest data` de `SRV-DC01`, `SRV-FS01` y `SRV-MON01`.
4. Captura de un problema y su resolución.
5. Archivo Syslog de prueba y salida de `journalctl`.
6. Captura del dashboard con la variable `$host`.
7. Informe de disponibilidad y capacidad en Markdown o PDF.
8. Plan de mantenimiento y runbook de una alerta.

## 17. Limpieza y seguridad

- Guarde las capturas y el informe antes de destruir el laboratorio.
- Detenga el stack:

```bash
cd /opt/zabbix-lab
sudo docker compose down
```

- Si desea eliminar también los volúmenes (destruye la base de datos):

```bash
sudo docker compose down -v
```

- Elimine la regla de firewall de SNMP si ya no se usa.
- Deshabilite SNMP en los servidores de laboratorio si no es necesario.
- No deje contraseñas de laboratorio en el repositorio.
- Apague las VM y libere los recursos del host.
- Documente los cambios y restaure la configuración de los hosts.

## 18. Preguntas de cierre

1. ¿Qué diferencia hay entre monitorear por ICMP y por SNMP?
2. ¿Qué datos aporta el agente que SNMP no entrega?
3. ¿Cómo se confirma que un trigger está bien diseñado?
4. ¿Qué política se aplica al mantenimiento planificado en el SLA?
5. ¿Qué evidencia respalda el informe de disponibilidad?
6. ¿Cómo se proyecta el agotamiento de un disco?
7. ¿Qué riesgo tiene exponer Zabbix o Grafana a Internet?
8. ¿Qué haría si el dashboard muestra datos de ayer?
9. ¿Qué logs revisaría ante un reinicio inesperado?
10. ¿Cómo se prueba una notificación sin esperar una falla real?

## 19. Enlaces relacionados

- [README del módulo 18](./README.md)
- [Lección 01 — Fundamentos de métricas y alertas](./01-fundamentos-metricas-alertas.md)
- [Lección 02 — SNMP, Syslog, Zabbix y PRTG](./02-snmp-syslog-zabbix-prtg.md)
- [Lección 03 — Grafana, logs y capacidad](./03-grafana-logs-capacidad-proactivo.md)
- [Módulo 13 — Servidores y respaldos](../13-servidores-respaldos/README.md)
- [Módulo 15 — PowerShell y automatización](../15-powershell-automatizacion/README.md)
