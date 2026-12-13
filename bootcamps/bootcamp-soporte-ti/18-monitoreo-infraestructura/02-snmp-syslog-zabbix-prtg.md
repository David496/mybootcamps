# Lección 02 — SNMP, Syslog, Zabbix y PRTG

**Módulo:** 18 — Monitoreo de infraestructura  
**Duración estimada:** 4 horas  
**Empresa de referencia:** Andes Soluciones S.A.C. (`andes.local`, `192.168.10.0/24`)

## Introducción y objetivos

Las métricas llegan al monitor por distintos caminos: un agente instalado, una consulta SNMP, un evento Syslog o una sonda sintética. Esta lección explica esos canales y los aplica con Zabbix y PRTG, las dos plataformas más usadas en pymes para monitorear servidores y red. El objetivo es que el estudiante pueda instalar Zabbix, dar de alta un host por SNMP, interpretar sus datos y comparar la solución con una alternativa comercial.

Al terminar, el estudiante podrá:

1. Explicar el modelo manager/agente/MIB/OID de SNMP y sus versiones.
2. Configurar SNMP en Windows Server y Linux con mínimo privilegio.
3. Probar consultas SNMP y diagnosticar timeouts.
4. Describir el formato Syslog, sus facilidades, severidades y puertos.
5. Configurar un servidor rsyslog y un cliente Linux.
6. Explicar la arquitectura de Zabbix y sus componentes.
7. Desplegar Zabbix 7.0 LTS con Docker Compose.
8. Crear un host SNMP, vincular una plantilla y verificar datos.
9. Diseñar triggers y notificaciones básicas.
10. Comparar Zabbix y PRTG según costo, operación y caso de uso.

## 1. SNMP: concepto y componentes

**SNMP (Simple Network Management Protocol)** es un protocolo estándar para consultar y administrar dispositivos de red y servidores. Se usa para leer estado, tráfico, interfaces, temperatura, uptime y otros objetos expuestos por el dispositivo.

| Componente | Función |
|---|---|
| Manager | Consulta o recibe datos (Zabbix, PRTG, `snmpwalk`) |
| Agent | Servicio en el dispositivo que responde las consultas |
| MIB | Base de definiciones de objetos administrados |
| OID | Identificador jerárquico de un objeto dentro de la MIB |
| Trap | Notificación asíncrona enviada por el agente al manager |
| Inform | Trap confirmado (SNMPv2c/v3) |

Un OID se escribe como una secuencia de números, por ejemplo `.1.3.6.1.2.1.1.3.0` para `sysUpTime`. La MIB traduce ese número a un nombre legible, pero el manager puede consultar sin cargar la MIB si conoce el OID.

## 2. Versiones y seguridad de SNMP

| Versión | Autenticación | Cifrado | Uso |
|---|---|---|---|
| v1 | Community string en claro | No | Legacy; evitar |
| v2c | Community string en claro | No | Común en switches y UPS; aislar |
| v3 | Usuario + autenticación | Opcional (authPriv) | Recomendado en producción |

SNMPv3 tiene tres niveles: `noAuthNoPriv`, `authNoPriv` y `authPriv`. Para `authPriv` se configura un protocolo de autenticación (SHA-1, SHA-2) y uno de privacidad (DES, AES). Prefiera SHA-2 y AES; SHA-1 y DES se consideran legados.

Puertos:

- **161/UDP:** consultas al agente.
- **162/UDP:** traps e informs al manager.

Operaciones:

| Operación | Uso |
|---|---|
| GET | Leer un OID |
| GETNEXT | Recorrer la MIB |
| GETBULK | Recorrer tablas eficientemente (v2c/v3) |
| SET | Cambiar un valor; riesgoso, casi nunca necesario para monitoreo |
| TRAP | Enviar un evento sin confirmación |
| INFORM | Enviar un evento con confirmación |

**Advertencia:** habilitar SET con una community de escritura permite cambiar configuración del dispositivo. Para monitoreo use solo lectura y restrinja por ACL.

## 3. SNMP en Windows Server

Windows Server incluye un servicio SNMP que soporta v1 y v2c, no v3. Está marcado como obsoleto, pero sigue disponible para compatibilidad. Si necesita v3, use el agente del fabricante o una herramienta de monitoreo con otro método.

### 3.1 Instalar el servicio

En Windows Server 2022/2025, desde PowerShell elevado:

```powershell
Install-WindowsFeature -Name SNMP-Service -IncludeManagementTools
Get-Service SNMP
```

En Windows 11, el componente se instala como característica opcional:

```powershell
Get-WindowsOptionalFeature -Online | Where-Object FeatureName -like '*SNMP*'
Enable-WindowsOptionalFeature -Online -FeatureName SNMP -All -NoRestart
```

### 3.2 Configurar comunidad y gerentes autorizados

La forma más segura es usar la interfaz del servicio:

1. Abra `services.msc`.
2. Seleccione **SNMP Service** > **Propiedades** > **Seguridad**.
3. Agregue una comunidad de **solo lectura**, por ejemplo `AndesRO`.
4. Agregue los hosts desde los que se permite consultar: `192.168.10.30` (servidor de monitoreo).
5. Seleccione **Aceptar** y reinicie el servicio.

```powershell
Restart-Service SNMP
Get-Service SNMP | Select-Object Name, Status, StartType
```

**No use `public`** ni una community de escritura. La comunidad viaja sin cifrar en v2c; su protección depende de la segmentación y de la ACL.

### 3.3 Firewall

```powershell
New-NetFirewallRule -DisplayName 'SNMP desde SRV-MON01' `
  -Direction Inbound -Protocol UDP -LocalPort 161 `
  -RemoteAddress 192.168.10.30 -Action Allow
```

### 3.4 Verificar localmente

```powershell
Get-CimInstance Win32_Service -Filter "Name='SNMP'" |
  Select-Object Name, State, StartMode
Get-NetUDPEndpoint -LocalPort 161 |
  Select-Object LocalAddress, LocalPort, OwningProcess
```

Si el puerto 161 no aparece, el servicio no está escuchando o el firewall lo bloquea.

## 4. SNMP en Linux

```bash
sudo apt update
sudo apt install -y snmpd snmp
sudo systemctl enable --now snmpd
sudo systemctl status snmpd --no-pager
```

Edite `/etc/snmp/snmpd.conf` y restrinja la comunidad al servidor de monitoreo:

```ini
agentAddress udp:161
rocommunity AndesRO 192.168.10.30
sysLocation "Lima - Rack A2"
sysContact infra@andes.local
```

Reinicie y abra el puerto solo para el monitor:

```bash
sudo systemctl restart snmpd
sudo ufw allow from 192.168.10.30 to any port 161 proto udp
sudo ss -lunp | grep ':161'
```

Para SNMPv3, cree un usuario de solo lectura con autenticación y privacidad:

```bash
sudo net-snmp-config --create-snmpv3-user -ro \
  -a SHA-256 -A 'CAMBIAR_CLAVE_AUTH' \
  -x AES -X 'CAMBIAR_CLAVE_PRIV' monitor
```

Las claves son de ejemplo; use un gestor de secretos y no las escriba en el repositorio.

## 5. Pruebas SNMP y OIDs útiles

Desde el servidor de monitoreo (Ubuntu con `snmp` instalado):

```bash
snmpget -v2c -c AndesRO 192.168.10.10 1.3.6.1.2.1.1.1.0
snmpwalk -v2c -c AndesRO 192.168.10.10 1.3.6.1.2.1.1
snmpwalk -v2c -c AndesRO 192.168.10.11 1.3.6.1.2.1.2.2.1.8
```

| OID | Nombre | Uso |
|---|---|---|
| `.1.3.6.1.2.1.1.1.0` | sysDescr | Descripción del dispositivo |
| `.1.3.6.1.2.1.1.3.0` | sysUpTime | Tiempo desde el arranque |
| `.1.3.6.1.2.1.1.5.0` | sysName | Nombre del dispositivo |
| `.1.3.6.1.2.1.2.1.0` | ifNumber | Cantidad de interfaces |
| `.1.3.6.1.2.1.2.2.1.2` | ifDescr | Nombre de cada interfaz |
| `.1.3.6.1.2.1.2.2.1.8` | ifOperStatus | Estado operativo (1=up, 2=down) |
| `.1.3.6.1.2.1.2.2.1.10` | ifInOctets | Bytes recibidos |
| `.1.3.6.1.2.1.2.2.1.16` | ifOutOctets | Bytes enviados |
| `.1.3.6.1.2.1.25.2.3.1.5` | hrStorageSize | Tamaño de almacenamiento |
| `.1.3.6.1.2.1.25.2.3.1.6` | hrStorageUsed | Almacenamiento usado |
| `.1.3.6.1.2.1.25.3.3.1.2` | hrProcessorLoad | Carga de CPU |

Si `snmpwalk` responde `Timeout: No Response`, revise en este orden: ruta, firewall, community, ACL del agente, versión y puerto. No cambie la configuración del dispositivo sin confirmar que la consulta llega.

## 6. Syslog

**Syslog** es un estándar para enviar eventos de sistema a un colector central. Permite correlacionar equipos y conservar logs cuando el dispositivo se reinicia o se pierde.

### 6.1 Formato y prioridad

RFC 5424 define un mensaje con PRI, versión, timestamp, hostname, aplicación, proceso, ID de mensaje, datos estructurados y mensaje. La prioridad se calcula:

```text
PRI = facility × 8 + severity
```

| Severity | Valor | Significado |
|---|---|---|
| emerg | 0 | Sistema inutilizable |
| alert | 1 | Acción inmediata |
| crit | 2 | Condición crítica |
| err | 3 | Error |
| warning | 4 | Advertencia |
| notice | 5 | Evento normal pero significativo |
| info | 6 | Informativo |
| debug | 7 | Depuración |

Facilidades comunes: `kern` (0), `user` (1), `mail` (2), `daemon` (3), `auth` (4), `syslog` (5), `local0`–`local7` (16–23).

Puertos: 514/UDP, 514/TCP y 6514/TCP con TLS. UDP es simple pero no confirma entrega; TCP/TLS es preferible cuando el dispositivo lo soporta.

### 6.2 Servidor rsyslog en Ubuntu

```bash
sudo apt install -y rsyslog
sudo mkdir -p /var/log/remote
sudo chown syslog:adm /var/log/remote
```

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

Reinicie y permita el puerto solo desde la red de gestión:

```bash
sudo systemctl restart rsyslog
sudo ufw allow from 192.168.10.0/24 to any port 514 proto udp
sudo ss -lunp | grep ':514'
```

### 6.3 Cliente Linux

En `/etc/rsyslog.d/50-remote.conf`:

```ini
*.* @@192.168.10.30:514
```

`@@` envía por TCP; `@` envía por UDP. Reinicie y pruebe:

```bash
sudo systemctl restart rsyslog
logger -p local0.info "Prueba Syslog desde SRV-LNX01"
sudo tail -f /var/log/remote/SRV-LNX01/$(date +%Y-%m-%d).log
```

### 6.4 Windows y dispositivos de red

Windows no envía Syslog de forma nativa. Opciones:

- **Windows Event Forwarding (WEF):** recolecta eventos entre Windows por WS-Man; no es Syslog, pero centraliza eventos.
- **Agente de terceros:** convierte eventos de Windows a Syslog; requiere licencia y hardening.
- **Dispositivos de red:** suelen tener `logging host` o configuración equivalente; consulte el manual del fabricante.

No instale un agente de terceros sin revisar procedencia, firma, permisos y política de seguridad.

## 7. Zabbix: arquitectura

Zabbix es una plataforma de monitoreo de código abierto (GPLv2) con servidor, base de datos, frontend web, proxies y agentes.

```mermaid
flowchart LR
  A[Zabbix Agent] --> S[Zabbix Server]
  B[SNMP devices] --> S
  C[SNMP traps] --> S
  D[Zabbix Proxy] --> S
  S --> DB[(PostgreSQL)]
  S --> W[Frontend web]
  S --> N[Notificaciones]
  W --> U[Usuarios]
```

| Componente | Función |
|---|---|
| Server | Programa los checks, evalúa triggers y envía alertas |
| Base de datos | Guarda configuración, histórico y tendencias |
| Frontend | Interfaz web de administración y visualización |
| Proxy | Recolecta en ubicaciones remotas y envía al server |
| Agent | Recolecta métricas del sistema operativo |
| Item | Definición de una métrica |
| Trigger | Regla que evalúa un item y genera un evento |
| Template | Conjunto de items, triggers y gráficos reutilizable |
| Macro | Variable configurable por host o plantilla |

## 8. Instalación de Zabbix con Docker Compose

**Requisitos del laboratorio:** host Linux (Ubuntu 24.04 LTS recomendado), Docker Engine 24+, Docker Compose v2, 4 vCPU, 8 GB RAM y 40 GB libres. El host físico debe tener al menos 16 GB de RAM si además ejecuta las VM monitoreadas.

### 8.1 Preparar el directorio

```bash
sudo mkdir -p /opt/zabbix-lab
sudo chown "$USER":"$USER" /opt/zabbix-lab
cd /opt/zabbix-lab
```

### 8.2 Crear `.env`

```ini
POSTGRES_PASSWORD=ZabbixLab2026_Cambiar
GRAFANA_PASSWORD=GrafanaLab2026_Cambiar
```

```bash
chmod 600 .env
```

Son credenciales de laboratorio. En producción genere secretos aleatorios y adminístrelos con un gestor de secretos.

### 8.3 Crear `compose.yaml`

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

### 8.4 Levantar los servicios

```bash
sudo docker compose up -d
sudo docker compose ps
sudo docker compose logs --tail=80 zabbix-server
```

Verifique que los contenedores estén `running` y que el frontend responda:

```bash
curl -I http://192.168.10.30:8080/
curl -I http://192.168.10.30:3000/
```

Abra `http://192.168.10.30:8080` con las credenciales iniciales `Admin` / `zabbix` y cambie la contraseña de inmediato. La contraseña inicial es pública; no deje la instancia expuesta.

### 8.5 Firewall del servidor de monitoreo

```bash
sudo ufw allow from 192.168.10.0/24 to any port 8080 proto tcp
sudo ufw allow from 192.168.10.0/24 to any port 3000 proto tcp
sudo ufw allow from 192.168.10.0/24 to any port 10051 proto tcp
```

No abra estos puertos a Internet. Para administración remota, use VPN.

## 9. Configurar un host SNMP en Zabbix

**Objetivo:** monitorear `SRV-DC01` (`192.168.10.10`) por SNMP.

**Requisitos:** SNMP habilitado en el host, comunidad de solo lectura, conectividad desde `SRV-MON01`, plantilla SNMP disponible.

1. En Zabbix, vaya a **Data collection > Hosts > Create host**.
2. Nombre: `SRV-DC01`. Grupo: `Andes / Servidores`.
3. En **Interfaces**, agregue una interfaz **SNMP**: IP `192.168.10.10`, puerto `161`, versión SNMPv2c.
4. En **Macros**, defina `{$SNMP_COMMUNITY}` con el valor de la comunidad. Marque la macro como secreta si la versión lo permite.
5. En **Templates**, vincule la plantilla adecuada, por ejemplo `Windows by SNMP`. Si no existe, use `Generic by SNMP` y cree items específicos.
6. Guarde y espere el primer ciclo de recolección.
7. Abra **Monitoring > Latest data**, filtre por `SRV-DC01` y confirme que hay valores recientes.
8. Si no hay datos, revise **Monitoring > Hosts** y los logs del servidor.

**Verificación:**

```bash
snmpwalk -v2c -c AndesRO 192.168.10.10 1.3.6.1.2.1.1.3.0
```

Debe devolver un `sysUpTime` creciente. Si el comando funciona pero Zabbix no muestra datos, revise la interfaz SNMP del host, la macro y la plantilla.

## 10. Triggers y notificaciones

### 10.1 Expresiones de ejemplo

Las claves exactas dependen de la plantilla. Confirme el nombre del item en **Latest data > Items** antes de crear el trigger.

```text
# CPU alta sostenida
min(/SRV-DC01/system.cpu.util,5m)>85

# Poco espacio libre
last(/SRV-DC01/vfs.fs.size[C:,pfree])<15

# Interfaz caída
last(/SRV-DC01/net.if.status[ifOperStatus.1])<>1

# Sin datos (host inaccesible)
nodata(/SRV-DC01/icmpping,3m)=1
```

Para evitar oscilación, configure una expresión de recuperación:

```text
# Problema
min(/SRV-DC01/system.cpu.util,5m)>85

# Recuperación
max(/SRV-DC01/system.cpu.util,10m)<75
```

### 10.2 Severidad y etiquetas

Asigne severidad `Warning`, `Average`, `High` o `Disaster` según impacto. Use etiquetas como `service:ad`, `site:lima` o `owner:infra` para filtrar y enrutar notificaciones.

### 10.3 Notificación

1. Cree un medio de usuario (correo, webhook o Teams).
2. Asocie el medio al usuario o grupo responsable.
3. Configure una acción con condiciones: severidad, grupo, etiqueta y horario.
4. Personalice el mensaje con host, trigger, valor y hora.
5. Pruebe el envío desde **Alerts > Media types > Test**.
6. Documente el canal y el escalamiento.

No envíe todo a un único buzón. Separe P1/P2 del ruido informativo.

## 11. PRTG

PRTG es una plataforma comercial de monitoreo para redes, servidores y aplicaciones. Se organiza en:

| Concepto | Función |
|---|---|
| Core server | Administra la configuración, la interfaz y el almacenamiento |
| Probe | Ejecuta los sensores; puede ser local o remoto |
| Device | Dispositivo monitoreado (servidor, switch, UPS) |
| Sensor | Comprobación concreta (ping, SNMP, HTTP, WMI, disco) |
| Notification | Regla de aviso por correo, SMS, webhook o ticket |
| Map | Vista gráfica de estado |

PRTG incluye autodescubrimiento, plantillas por fabricante, mapas y reportes. La licencia se cuenta por **sensores**; la edición gratuita está limitada a 100 sensores. Confirme el límite y las condiciones vigentes antes de diseñar el despliegue.

### 11.1 Comparación Zabbix y PRTG

| Criterio | Zabbix | PRTG |
|---|---|---|
| Licencia | GPLv2 | Comercial; edición gratuita limitada |
| Instalación | Linux/Windows, Docker, appliance | Principalmente Windows; hosted disponible |
| Curva de aprendizaje | Media/alta | Media |
| Flexibilidad | Muy alta, plantillas y scripts | Alta, sensores predefinidos |
| Costo | Infraestructura y tiempo | Licencia por sensores |
| Escalabilidad | Proxies y gran volumen | Probes y licencia |
| Ideal para | Equipos con conocimientos técnicos | Empresas que priorizan rapidez y soporte |

No hay una respuesta única. Para Andes, Zabbix puede ser atractivo por costo y flexibilidad; PRTG, por despliegue rápido y soporte comercial.

## 12. Procedimiento: monitorear dos servidores por SNMP

1. Instale SNMP en `SRV-DC01` y `SRV-FS01`.
2. Configure una comunidad de solo lectura y permita únicamente `192.168.10.30`.
3. Abra UDP 161 en el firewall de cada servidor.
4. Desde `SRV-MON01`, valide con `snmpwalk`.
5. En Zabbix, cree el grupo `Andes / Servidores`.
6. Cree los hosts con interfaz SNMP y la macro de comunidad.
7. Vincule la plantilla `Windows by SNMP` o equivalente.
8. Espere la recolección y revise **Latest data**.
9. Cree triggers de CPU, disco y disponibilidad.
10. Configure notificaciones y pruebe una alerta.
11. Documente IP, comunidad, plantilla, triggers y dueño.

**Verificación:** ambos hosts muestran datos actualizados; una prueba de desconexión genera una alerta y su recuperación la resuelve.

## 13. Diagnóstico de problemas

| Síntoma | Causa probable | Comprobación | Solución |
|---|---|---|---|
| `snmpwalk` timeout | Firewall, ruta o comunidad | `ping`, `nc -vzu`, revisar ACL | Corregir red o credenciales |
| Zabbix no ve el host | Interfaz SNMP mal configurada | Revisar IP, puerto y macro | Corregir interfaz |
| Datos incompletos | Plantilla no compatible | Revisar items no soportados | Crear items específicos |
| Triggers no se disparan | Expresión o item incorrecto | Probar expresión en Zabbix | Ajustar clave y umbral |
| Frontend no carga | Contenedor detenido o base de datos | `docker compose ps`, logs | Reiniciar y revisar DB |
| Syslog no llega | UDP bloqueado o rsyslog detenido | `ss -lunp`, `tcpdump` | Abrir puerto y reiniciar |
| Traps no aparecen | Servicio snmptrapd o puerto 162 | `docker compose logs`, `ss -lunp` | Habilitar traps y firewall |
| Notificación no llega | SMTP/webhook mal configurado | Prueba de medio | Corregir credenciales y destino |

## 14. Buenas prácticas y seguridad

- Use SNMPv3 con authPriv cuando el dispositivo lo soporte.
- Si usa v2c, restrinja por ACL, VLAN de gestión y community robusta.
- No reutilice la community entre clientes o sedes.
- Separe el servidor de monitoreo de la red de usuarios.
- Actualice Zabbix, Grafana y los plugins; revise avisos de seguridad.
- Cambie la contraseña inicial de Zabbix y limite el acceso por IP.
- Use cuentas de solo lectura para SNMP y WMI.
- Cifre Syslog con TLS cuando atraviese redes no confiables.
- Configure retención y rotación de logs.
- Respalde la base de datos y la configuración de Zabbix/Grafana.
- Documente el puerto, la versión y las credenciales por referencia, no en texto plano.

## 15. Errores que debe evitar un profesional

- Usar `public` como community en producción.
- Abrir SNMP a cualquier origen.
- Instalar Zabbix y no cambiar la contraseña `zabbix`.
- Exponer el frontend a Internet sin VPN.
- Vincular todas las plantillas y llenar el sistema de items irrelevantes.
- Crear triggers sin verificar la clave del item.
- Ignorar los traps y confiar solo en polling.
- Enviar logs a un servidor sin disco suficiente.
- No probar la recuperación de una alerta.
- Comparar Zabbix y PRTG solo por precio, sin contar horas de operación.

## 16. Ejemplo práctico guiado

**Escenario:** Andes necesita monitorear `SRV-DC01` y `SRV-FS01` sin instalar agentes.

1. En cada servidor, instale `SNMP-Service` y configure `AndesRO` de solo lectura para `192.168.10.30`.
2. Abra UDP 161 solo para esa IP.
3. Desde `SRV-MON01`, ejecute:

```bash
snmpwalk -v2c -c AndesRO 192.168.10.10 1.3.6.1.2.1.1
snmpwalk -v2c -c AndesRO 192.168.10.11 1.3.6.1.2.1.25.2
```

4. Cree los hosts en Zabbix con interfaz SNMP y la macro `{$SNMP_COMMUNITY}`.
5. Vincule la plantilla de Windows por SNMP.
6. Espere dos minutos y revise **Latest data**.
7. Cree un trigger de CPU > 85 % durante 5 minutos y otro de disco libre < 15 %.
8. Configure una acción de correo al grupo de infraestructura.
9. Simule una alerta en un host de laboratorio bajando el umbral o deteniendo el servicio SNMP.
10. Documente la configuración y restaure los valores.

**Resultado esperado:** ambos servidores con datos, dos triggers activos y una notificación recibida.

## 17. Preguntas de repaso

1. ¿Qué diferencia hay entre SNMPv2c y SNMPv3?
2. ¿Qué puerto usa una consulta SNMP y cuál un trap?
3. ¿Qué es un OID y para qué sirve la MIB?
4. ¿Por qué Windows SNMP no es suficiente para v3?
5. ¿Qué significa PRI en Syslog?
6. ¿Qué ventaja tiene Syslog por TCP/TLS sobre UDP?
7. ¿Qué componentes forman Zabbix?
8. ¿Cómo se verifica que un host SNMP responde antes de agregarlo a Zabbix?
9. ¿Qué diferencia hay entre item, trigger y plantilla?
10. ¿Cómo se cobra PRTG y qué límite tiene la edición gratuita?

## 18. Referencias

- [Zabbix: documentación](https://www.zabbix.com/documentation/current/en/manual) — Documentación oficial. Consultado: 2026-12-11.
- [Zabbix: instalación con contenedores](https://www.zabbix.com/documentation/current/en/manual/installation/containers) — Documentación oficial. Consultado: 2026-12-11.
- [Zabbix: configuración de hosts](https://www.zabbix.com/documentation/current/en/manual/config/hosts) — Documentación oficial. Consultado: 2026-12-11.
- [Zabbix: monitoreo SNMP](https://www.zabbix.com/documentation/current/en/manual/config/items/itemtypes/snmp) — Documentación oficial. Consultado: 2026-12-11.
- [Zabbix: triggers](https://www.zabbix.com/documentation/current/en/manual/config/triggers) — Documentación oficial. Consultado: 2026-12-11.
- [PRTG: manual](https://www.paessler.com/manuals/prtg) — Documentación oficial. Consultado: 2026-12-11.
- [Net-SNMP: documentación](http://www.net-snmp.org/docs/) — Documentación oficial. Consultado: 2026-12-11.
- [RFC 3411: SNMP management frameworks](https://www.rfc-editor.org/rfc/rfc3411) — Documentación oficial. Consultado: 2026-12-11.
- [RFC 5424: The Syslog Protocol](https://www.rfc-editor.org/rfc/rfc5424) — Documentación oficial. Consultado: 2026-12-11.
- [rsyslog: documentación](https://www.rsyslog.com/doc/) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft: SNMP](https://learn.microsoft.com/en-us/troubleshoot/windows-client/networking/cannot-install-snmp-wmisnmpprovider) — Documentación oficial. Consultado: 2026-12-11.

## 19. Enlaces relacionados

- [README del módulo 18](./README.md)
- [Lección 01 — Fundamentos de métricas y alertas](./01-fundamentos-metricas-alertas.md)
- [Lección 03 — Grafana, logs y capacidad](./03-grafana-logs-capacidad-proactivo.md)
- [Laboratorio del módulo](./LABORATORIO.md)
- [Módulo 04 — Redes](../04-redes/README.md)
