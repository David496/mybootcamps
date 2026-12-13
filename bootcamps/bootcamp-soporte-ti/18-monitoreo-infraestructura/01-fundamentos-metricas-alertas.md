# Lección 01 — Fundamentos de monitoreo, métricas y alertas

**Módulo:** 18 — Monitoreo de infraestructura  
**Duración estimada:** 3 horas  
**Empresa de referencia:** Andes Soluciones S.A.C. (`andes.local`, `192.168.10.0/24`)

## Introducción y objetivos

Monitorear no es llenar una pantalla de gráficos. Es definir qué señales importan, medirlas con una frecuencia adecuada, compararlas contra un objetivo y avisar a la persona correcta cuando algo requiere acción. Un sistema de monitoreo mal diseñado produce ruido; uno bien diseñado reduce el tiempo de detección y permite explicar qué pasó con evidencia.

En esta lección se estudian las métricas, la disponibilidad, la latencia, los umbrales y el diseño de alertas. Se usan ejemplos de Andes Soluciones S.A.C., donde `SRV-DC01` (`192.168.10.10`) y `SRV-FS01` (`192.168.10.11`) sostienen servicios críticos para 80 usuarios.

Al terminar, el estudiante podrá:

1. Diferenciar monitoreo, observabilidad, métrica, log y traza.
2. Elegir métricas de hardware, servidores, red y servicios.
3. Calcular disponibilidad, MTBF, MTTR y presupuesto de downtime.
4. Interpretar promedios, percentiles y tasas.
5. Diseñar umbrales con severidad, duración e histéresis.
6. Crear alertas accionables con dueño y runbook.
7. Supervisar servicios por puerto, proceso, HTTP y evento.
8. Construir un plan de monitoreo para una empresa pequeña.
9. Diagnosticar falsos positivos, alertas ausentes y ruido.
10. Consultar métricas locales con PowerShell y CIM.

## 1. Monitoreo y observabilidad

El **monitoreo** responde preguntas conocidas: ¿está vivo el servidor?, ¿cuánta CPU usa?, ¿responde el puerto 443? La **observabilidad** permite investigar preguntas nuevas a partir de datos ricos: ¿por qué la latencia aumentó solo para los usuarios de la sede secundaria?, ¿qué cambio se aplicó antes del pico?

| Disciplina | Pregunta típica | Datos |
|---|---|---|
| Monitoreo | ¿El servicio está disponible? | Métricas y checks sintéticos |
| Observabilidad | ¿Por qué se degradó? | Métricas, logs, trazas y eventos |
| Gestión de servicios | ¿Cumplimos el SLA? | Disponibilidad, incidentes, reportes |
| Capacidad | ¿Cuándo se agotará el recurso? | Tendencias y proyecciones |

En una pyme no hace falta implementar una plataforma de observabilidad completa. Sí hace falta evitar el extremo contrario: un ping cada cinco minutos no explica por qué el servidor de archivos tarda 40 segundos en abrir una carpeta.

## 2. Qué monitorear

### 2.1 Capas

| Capa | Métricas y señales | Ejemplo en Andes |
|---|---|---|
| Hardware | Temperatura, ventiladores, fuente, batería, SMART | `SRV-FS01` con disco en riesgo |
| Servidor | CPU, memoria, disco, red, uptime, servicios | `SRV-DC01` con LDAP/DNS |
| Red | Interfaces, errores, descartes, latencia, pérdida | `SW-LIMA-01` y enlace a sede 2 |
| Aplicación | Disponibilidad, errores, tiempos, colas | Portal interno, correo, archivos |
| Servicio de TI | Tickets, SLA, backup, certificados | Respaldo nocturno fallido |
| Seguridad | Intentos fallidos, cambios, malware | Picos de logon fallido |

### 2.2 Hardware

- Temperatura de CPU, placa y discos.
- Estado de ventiladores y fuente de alimentación.
- Salud SMART: sectores reasignados, errores de lectura, desgaste de SSD.
- Batería de UPS y de laptops críticas.
- Estado de RAID y discos predictivos.

No todos los equipos exponen estos datos. Los servidores suelen hacerlo por IPMI, iDRAC, iLO o SNMP; los switches por SNMP; las laptops, por el agente del fabricante.

### 2.3 Servidores

- CPU: uso total, por núcleo, carga media, steal time en virtualización.
- Memoria: disponible, usada, swap/paging, presión, caché.
- Almacenamiento: espacio libre, IOPS, latencia, cola, errores.
- Red: ancho de banda, errores, descartes.
- Servicios: AD, DNS, DHCP, SMB, SQL, web, backup.
- Uptime y reinicios inesperados.
- Actualizaciones y reinicios requeridos.

### 2.4 Red

- Disponibilidad de interfaces y enlaces.
- Tráfico de entrada/salida y saturación.
- Errores, descartes y colisiones.
- Latencia (RTT), jitter y pérdida de paquetes.
- Uso de puertos y sesiones.
- Configuración y cambios de red.

Para un enlace entre sedes, la latencia y la pérdida importan más que el ancho de banda nominal. Un enlace de 100 Mbps con 5 % de pérdida puede rendir peor que uno de 20 Mbps estable.

## 3. Métricas: tipos y calidad

### 3.1 Tipos

| Tipo | Comportamiento | Ejemplo | Cómo se analiza |
|---|---|---|---|
| Gauge | Sube y baja | CPU %, temperatura, memoria libre | Valor actual, mínimo, máximo, promedio |
| Counter | Solo aumenta | Bytes transmitidos, requests totales | Derivada o tasa por segundo |
| Histogram | Distribución | Latencia de solicitudes | Percentiles y buckets |
| Estado | Categórico | UP/DOWN, servicio activo | Transiciones y duración |

En Zabbix, un ítem numérico puede ser entero o flotante; un contador de bytes requiere calcular la tasa. En Grafana, una serie temporal se representa como pares tiempo-valor y se agrega según el panel.

### 3.2 Etiquetas y cardinalidad

Las etiquetas (`host`, `interface`, `service`, `environment`) permiten filtrar y agrupar. Demasiadas combinaciones generan **alta cardinalidad**: millones de series, consultas lentas y almacenamiento costoso. Evite etiquetas con IDs de usuario, direcciones IP de clientes o valores únicos por transacción si no son necesarios.

### 3.3 Frecuencia de muestreo

| Tipo de métrica | Intervalo típico | Razón |
|---|---|---|
| Disponibilidad / ping | 30–60 s | Detectar caídas razonablemente rápido |
| CPU / memoria | 60 s | Equilibrio entre detalle y volumen |
| Disco / capacidad | 5–15 min | Cambia lentamente |
| Latencia de aplicación | 10–30 s | Detectar degradación |
| Temperatura | 1–5 min | Cambia lentamente |
| Logs | Tiempo real o por lote | Investigación y auditoría |

Un intervalo de 1 segundo para todo multiplica el almacenamiento sin aportar valor. Uno de 1 hora puede ocultar una caída de 20 minutos.

### 3.4 Agregación

- Para CPU, use **máximo** o percentil alto; el promedio oculta picos.
- Para disco libre, use **mínimo**; el promedio oculta el momento crítico.
- Para latencia, use **p95** o **p99**; el promedio esconde la cola.
- Para tráfico, use suma o tasa; no promedie contadores crudos.

## 4. Señales que siempre debe observar

### 4.1 Golden signals

| Señal | Qué mide | Ejemplo |
|---|---|---|
| Latencia | Tiempo de respuesta | p95 de la API < 300 ms |
| Tráfico | Demanda | Requests por segundo |
| Errores | Tasa de fallos | 5xx / total > 1 % |
| Saturación | Recurso al límite | CPU > 85 %, cola de disco > 2 |

### 4.2 Método USE

Para cada recurso (CPU, memoria, disco, red): **Utilization** (uso), **Saturation** (cola o espera) y **Errors** (errores). Ejemplo de disco:

- Utilización: porcentaje de tiempo ocupado.
- Saturación: longitud de la cola y latencia.
- Errores: lecturas/escrituras fallidas y SMART.

### 4.3 Método RED

Para servicios: **Rate** (solicitudes por segundo), **Errors** (fallos), **Duration** (latencia). Es útil para APIs y portales web.

## 5. Disponibilidad y niveles de servicio

### 5.1 Fórmula

```text
Disponibilidad (%) = (Tiempo total - Tiempo de caída) / Tiempo total × 100
```

También se calcula con MTBF y MTTR:

```text
Disponibilidad (%) = MTBF / (MTBF + MTTR) × 100
```

Donde **MTBF (Mean Time Between Failures)** es el tiempo medio entre fallas y **MTTR (Mean Time To Repair)** es el tiempo medio de reparación. Si un servidor falla cada 90 días y tarda 2 horas en recuperarse, la disponibilidad aproximada es:

```text
MTBF = 90 días = 2160 horas
MTTR = 2 horas
Disponibilidad = 2160 / (2160 + 2) × 100 = 99.907 %
```

### 5.2 Los "nueves"

| Disponibilidad | Caída anual aproximada | Caída mensual aproximada |
|---|---|---|
| 99 % | 3 días 15 h 39 min | 7 h 18 min |
| 99.9 % | 8 h 46 min | 43 min 50 s |
| 99.95 % | 4 h 23 min | 21 min 55 s |
| 99.99 % | 52 min 34 s | 4 min 23 s |
| 99.999 % | 5 min 16 s | 26 s |

Estas cifras son aproximadas y dependen de si se excluye mantenimiento planificado. Definir qué cuenta como caída es tan importante como calcular el porcentaje.

### 5.3 SLI, SLO y SLA

- **SLI (Service Level Indicator):** lo que se mide, por ejemplo, porcentaje de solicitudes exitosas o disponibilidad mensual.
- **SLO (Service Level Objective):** objetivo interno, por ejemplo, 99.9 % mensual.
- **SLA (Service Level Agreement):** compromiso contractual con el cliente, con consecuencias si no se cumple.

Un SLA de 99.9 % no se sostiene con un solo servidor sin redundancia, respaldo y monitoreo. No prometa un nivel que la arquitectura no puede entregar.

### 5.4 Presupuesto de downtime

Si el SLO mensual es 99.9 %, el presupuesto es 43 minutos 50 segundos al mes. Cada incidente consume parte del presupuesto. El equipo debe decidir si prioriza confiabilidad o velocidad de cambio; no se puede gastar el presupuesto dos veces.

## 6. Latencia y percentiles

La latencia es el tiempo que tarda una operación. Se mide en milisegundos o segundos y puede incluir red, cola, procesamiento y respuesta.

| Medida | Interpretación | Uso |
|---|---|---|
| p50 | Mediana; 50 % de muestras por debajo | Experiencia típica |
| p95 | 95 % por debajo | Objetivo de servicio |
| p99 | 99 % por debajo; cola | Detectar casos extremos |
| Máximo | Peor caso | Investigación puntual |
| Promedio | Suma / cantidad | Poco útil si hay picos |

Ejemplo: si el promedio es 120 ms pero el p99 es 2.400 ms, la mayoría de usuarios está bien y un grupo experimenta esperas graves. Un tablero que solo muestra el promedio oculta el problema.

La latencia de red se mide con ping o sondas; la de aplicación, con el tiempo de respuesta HTTP o de la consulta. No mezcle ambas en un mismo panel sin etiquetarlas.

## 7. Líneas base, umbrales y alertas

### 7.1 Línea base

Una **línea base** es el comportamiento normal de una métrica en un contexto: hora del día, día de la semana, carga estacional. Para establecerla, recolecte datos durante al menos dos semanas y observe el patrón. Un CPU al 60 % puede ser normal en un servidor de base de datos y anómalo en un controlador de dominio.

### 7.2 Umbrales estáticos

Son reglas simples y explicables:

| Métrica | Advertencia | Crítico | Duración |
|---|---|---|---|
| CPU | > 85 % | > 95 % | 10 min |
| Memoria disponible | < 15 % | < 5 % | 15 min |
| Disco libre | < 15 % | < 5 % | 5 min |
| Latencia p95 | > 150 ms | > 500 ms | 10 min |
| Pérdida de paquetes | > 1 % | > 5 % | 5 min |
| Servicio | — | Detenido | 2 comprobaciones |
| Backup | — | Fallido | 1 ejecución |

Los valores son puntos de partida; ajústelos con la línea base y el impacto real.

### 7.3 Umbrales dinámicos

Comparan el valor actual con una línea base móvil o con el mismo periodo de la semana anterior. Son útiles para tráfico, solicitudes y métricas con estacionalidad. Requieren más datos y pueden generar falsos positivos cuando cambia el negocio. No reemplazan los umbrales de capacidad absolutos: un disco al 95 % es crítico aunque sea "normal" para la hora.

### 7.4 Histéresis y duración

Sin histéresis, una métrica que oscila alrededor del umbral genera alertas y resoluciones constantes (flapping). Ejemplo:

- Alerta cuando CPU > 85 % durante 10 minutos.
- Recuperación cuando CPU < 75 % durante 10 minutos.

La duración evita avisos por picos de un solo muestreo. Para servicios, dos comprobaciones fallidas consecutivas reducen falsos positivos.

### 7.5 Ventanas de mantenimiento

Durante un parcheo o migración planificada, se puede suprimir la notificación, pero se debe seguir recolectando. Una ventana de mantenimiento no debe ocultar una falla real ni prolongarse sin control.

### 7.6 Dependencias

Si el switch que conecta un servidor falla, se generarán alertas de todos los hosts. Configure dependencias o agrupación para no enviar veinte avisos del mismo incidente. Primero se diagnostica la causa raíz; las alertas derivadas se silencian o se agrupan.

## 8. Diseño de alertas accionables

Una alerta debe responder:

1. **Qué** falla: host, servicio, métrica y valor.
2. **Cuándo** empezó y cuánto dura.
3. **Impacto**: usuarios o servicios afectados.
4. **Quién** es el responsable.
5. **Qué hacer**: runbook con comprobaciones y mitigación.
6. **Cómo escalar** si no se resuelve.

### 8.1 Severidades

| Severidad | Criterio | Ejemplo | Respuesta |
|---|---|---|---|
| P1 / Crítica | Servicio crítico caído o riesgo de datos | `SRV-DC01` sin LDAP | Inmediata, 24×7 |
| P2 / Alta | Degradación significativa | Disco de `SRV-FS01` al 8 % | Horario laboral prioritario |
| P3 / Media | Riesgo o tendencia | Garantía por vencer, backup lento | Planificada |
| P4 / Baja | Informativa | Actualización disponible | Sin urgencia |

### 8.2 Fatiga de alertas

Si el equipo recibe cien correos al día, dejará de leerlos. Síntomas:

- Alertas que se ignoran o se archivan sin acción.
- Duplicados por la misma causa.
- Umbrales demasiado sensibles.
- Notificaciones fuera de horario para temas no críticos.
- Falta de dueño o de runbook.

Corrección: eliminar alertas sin acción, agrupar duplicados, ajustar umbrales, definir mantenimiento y separar canales por severidad.

### 8.3 Runbook mínimo

```text
Alerta: CPU alta en SRV-FS01
Severidad: P2
Impacto: lentitud en compartición de archivos
1. Verificar CPU en Zabbix (últimos 30 min).
2. Revisar procesos con Get-Process ordenados por CPU.
3. Revisar colas de disco y latencia.
4. Verificar backup o antivirus en ejecución.
5. Si el pico persiste > 30 min, escalar a Infraestructura.
6. Registrar hallazgos en el ticket.
```

## 9. Supervisión de servicios

No basta con hacer ping. Un servidor puede responder a ICMP y tener el servicio de archivos detenido. Combine:

| Comprobación | Herramienta | Limitación |
|---|---|---|
| ICMP | `Test-Connection`, Zabbix `icmpping` | No prueba el servicio |
| Puerto TCP | `Test-NetConnection`, `nc` | No valida la aplicación |
| HTTP/HTTPS | `Invoke-WebRequest`, curl | Un 200 no siempre significa funcional |
| Servicio Windows | `Get-Service` | Requiere agente o WMI |
| Unidad systemd | `systemctl is-active` | Requiere agente Linux |
| Proceso | `Get-Process`, `ps` | El proceso puede estar colgado |
| Transacción sintética | Login o consulta de prueba | Más complejo, más realista |

Para `SRV-DC01`, supervise LDAP (389), DNS (53), Kerberos (88) y el servicio `NTDS`. Para `SRV-FS01`, SMB (445), el servicio `LanmanServer` y la latencia de disco. Para el portal, HTTP 200 con contenido esperado y tiempo de respuesta.

## 10. Logs: el complemento de las métricas

Las métricas dicen "qué"; los logs dicen "por qué". Un pico de CPU puede coincidir con un evento de aplicación, un error de disco o un inicio de sesión sospechoso.

- **Windows Event Viewer:** canales System, Application, Security, Setup y ForwardedEvents; niveles Critical, Error, Warning, Information y Verbose.
- **Linux journald:** logs de systemd y servicios; se consultan con `journalctl`.
- **Syslog:** centraliza equipos y dispositivos de red.
- **Aplicaciones:** logs propios con niveles y correlación por ID.

No todos los logs deben conservarse para siempre. Defina retención, tamaño, rotación y protección. En la lección 03 se profundiza en `Get-WinEvent` y `journalctl`.

## 11. Arquitectura de un sistema de monitoreo

```mermaid
flowchart LR
  A[Hosts y dispositivos] -->|Agente / SNMP / API| B[Recolector]
  B --> C[(Series temporales)]
  B --> D[(Logs)]
  C --> E[Motor de alertas]
  D --> F[Análisis de eventos]
  E --> G[Notificaciones]
  C --> H[Dashboards]
  D --> H
  E --> I[Tickets]
  H --> J[Informes]
```

Componentes:

1. **Fuente:** host, switch, UPS, aplicación.
2. **Recolector:** Zabbix server, PRTG probe, agente, syslog.
3. **Almacenamiento:** base de datos de series y logs.
4. **Evaluación:** triggers, reglas, umbrales.
5. **Notificación:** correo, Teams, SMS, ticket.
6. **Visualización:** Grafana, frontend de Zabbix, reportes.
7. **Retención:** cuánto tiempo se guarda y con qué granularidad.

## 12. Casos de uso empresariales

### 12.1 Servidor de archivos lento

**Síntomas:** usuarios reportan que abrir carpetas tarda. **Preguntas:** ¿afecta a todos o a una sede?, ¿desde cuándo?, ¿coincide con backup o antivirus? **Hipótesis:** disco saturado, memoria insuficiente, red congestionada, backup en curso. **Comprobaciones:** CPU, memoria, latencia de disco, cola, tráfico, eventos. **Solución:** programar backup fuera del horario, ampliar disco, ajustar antivirus. **Verificación:** p95 de latencia y queja del usuario. **Documentación:** ticket con métricas y causa.

### 12.2 Enlace entre sedes con pérdida

**Síntomas:** aplicaciones lentas en sede 2. **Preguntas:** ¿solo sede 2?, ¿todos los servicios? **Hipótesis:** saturación, errores de interfaz, ruta. **Comprobaciones:** ping, pérdida, errores SNMP, uso del enlace. **Solución:** QoS, ampliación, revisión del proveedor. **Verificación:** pérdida < 0.1 % y latencia estable.

### 12.3 Respaldo fallido

**Síntomas:** alerta de tarea de backup. **Preguntas:** ¿falló por espacio, credenciales o ventana? **Comprobaciones:** log del backup, espacio, servicio, evento. **Solución:** corregir causa y relanzar. **Verificación:** job exitoso y prueba de restauración. **Documentación:** incidente y acción preventiva.

## 13. Procedimiento: plan de monitoreo para Andes

**Objetivo:** definir qué se monitorea, con qué umbral y quién responde.

**Requisitos:** inventario actualizado, mapa de servicios, criticidad, contactos.

1. Liste los hosts y servicios críticos.
2. Asigne criticidad y dueño a cada uno.
3. Defina 3–6 métricas por host; no intente cubrir todo el primer día.
4. Establezca umbrales iniciales con duración e histéresis.
5. Defina severidad y canal de notificación.
6. Escriba un runbook para cada alerta P1/P2.
7. Configure mantenimiento y dependencias.
8. Revise semanalmente falsos positivos y alertas no atendidas.
9. Ajuste y documente los cambios.
10. Presente un informe mensual de disponibilidad y capacidad.

### 13.1 Tabla inicial

| Host | Criticidad | Métricas | Umbral | Severidad | Dueño |
|---|---|---|---|---|---|
| `SRV-DC01` | Alta | CPU, RAM, C:, LDAP, DNS, NTDS | CPU > 85 % 10 min; servicio caído 2 checks | P1 | Infraestructura |
| `SRV-FS01` | Alta | CPU, RAM, C:, SMB, latencia, backup | Disco < 10 %; latencia > 20 ms | P1/P2 | Infraestructura |
| `SW-LIMA-01` | Alta | Uptime, interfaces, errores, tráfico | Enlace down; errores > 1 % | P1 | Redes |
| `UPS-LIMA-01` | Media | Batería, carga, entrada | Batería < 20 %; carga > 80 % | P2 | Infraestructura |
| `SRV-MON01` | Media | CPU, RAM, disco, contenedores | Disco < 20 % | P2 | Infraestructura |

**Verificación:** cada fila tiene dueño, umbral y acción. Si un umbral no tiene acción asociada, no debe generar alerta.

## 14. Comandos de diagnóstico en Windows

### 14.1 CPU y memoria

```powershell
Get-Counter '\Processor(_Total)\% Processor Time' `
  -SampleInterval 5 -MaxSamples 3 |
  Select-Object -ExpandProperty CounterSamples |
  Select-Object Path, CookedValue
```

`CookedValue` es el porcentaje de CPU. Un valor aislado no es concluyente; observe la tendencia y la duración.

```powershell
$os = Get-CimInstance Win32_OperatingSystem
[PSCustomObject]@{
  RAMTotalGB = [math]::Round($os.TotalVisibleMemorySize / 1MB, 1)
  RAMLibreGB = [math]::Round($os.FreePhysicalMemory / 1MB, 1)
  RAMLibrePct = [math]::Round(($os.FreePhysicalMemory / $os.TotalVisibleMemorySize) * 100, 1)
}
```

### 14.2 Disco y latencia

```powershell
Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'" |
  Select-Object DeviceID, @{N='LibreGB';E={[math]::Round($_.FreeSpace/1GB,1)}},
                @{N='LibrePct';E={[math]::Round(($_.FreeSpace/$_.Size)*100,1)}}

Get-Counter '\PhysicalDisk(_Total)\Avg. Disk sec/Read',
            '\PhysicalDisk(_Total)\Avg. Disk Queue Length' `
  -SampleInterval 5 -MaxSamples 3 |
  Select-Object -ExpandProperty CounterSamples |
  Select-Object Path, CookedValue
```

`Avg. Disk sec/Read` está en segundos; multiplique por 1000 para milisegundos. `Avg. Disk Queue Length` mayor que 2 de forma sostenida sugiere saturación.

### 14.3 Servicios y puertos

```powershell
Get-Service NTDS, DNS, LanmanServer |
  Select-Object Name, Status, StartType

Test-NetConnection -ComputerName SRV-DC01 -Port 389 |
  Select-Object ComputerName, RemotePort, TcpTestSucceeded

Get-NetTCPConnection -LocalPort 445 -State Listen |
  Select-Object LocalAddress, LocalPort, State, OwningProcess
```

### 14.4 Eventos

```powershell
Get-WinEvent -FilterHashtable @{
  LogName   = 'System'
  Id        = 41
  StartTime = (Get-Date).AddDays(-7)
} | Select-Object TimeCreated, Id, LevelDisplayName, Message
```

El evento 41 de System indica un reinicio inesperado en Windows. Correlacione con temperatura, UPS, actualizaciones o fallos de disco.

## 15. Diagnóstico de problemas de monitoreo

| Problema | Preguntas | Comprobación | Acción |
|---|---|---|---|
| No hay datos | ¿Agente activo? ¿Firewall? ¿Credenciales? | Servicio, `Test-NetConnection`, log | Corregir y reintentar |
| Datos antiguos | ¿Check-in? ¿Zona horaria? | Última métrica y hora del servidor | Sincronizar y forzar envío |
| Alerta falsa | ¿Umbral? ¿Duración? ¿Mantenimiento? | Historial de la métrica | Ajustar y documentar |
| Alerta ausente | ¿Trigger? ¿Host en mantenimiento? | Revisar configuración y maintenance | Crear o corregir trigger |
| Panel vacío | ¿Datasource? ¿Rango? | Probar consulta en la fuente | Corregir consulta |
| Duplicados | ¿Dos agentes? ¿Dos plantillas? | Revisar hosts y macros | Unificar |
| Notificación no llega | ¿Canal? ¿Permisos? | Probar notificación | Corregir SMTP/webhook |
| Métrica no existe | ¿SO o versión? ¿OID? | Consultar documentación | Usar otra métrica |

## 16. Buenas prácticas y seguridad

- Empiece por los servicios críticos y amplíe por valor, no por moda.
- Documente cada métrica: qué mide, unidad, fuente y dueño.
- Use HTTPS y autenticación fuerte en las consolas.
- Separe la red de gestión de la red de usuarios.
- Use cuentas de monitoreo de solo lectura.
- Proteja SNMPv3 o restrinja v2c por ACL.
- No envíe credenciales ni datos personales en alertas.
- Mantenga respaldos de la configuración de Zabbix/Grafana.
- Pruebe las notificaciones y los runbooks.
- Revise la retención de métricas y logs según la política.

## 17. Errores que debe evitar un profesional

- Creer que "tener Zabbix" es tener monitoreo.
- Configurar alertas sin dueño ni acción.
- Usar solo promedios.
- Medir ping y llamarlo disponibilidad del servicio.
- Ignorar la capacidad hasta que el disco se llena.
- No excluir mantenimiento y generar falsas alarmas.
- Cambiar umbrales sin registrar el motivo.
- Monitorear en exceso y no revisar nada.
- Dejar la consola expuesta a Internet.
- No probar la restauración de los respaldos del propio monitoreo.

## 18. Ejemplo práctico guiado

**Escenario:** `SRV-FS01` presenta lentitud. El monitoreo muestra CPU 45 %, memoria 70 %, disco C: 12 % libre y latencia de disco de 35 ms. El backup corre a las 10:00.

1. Revise la tendencia de latencia en las últimas 24 horas.
2. Compare con el horario del backup y del antivirus.
3. Consulte los eventos de disco y aplicación.
4. Verifique el espacio libre y el crecimiento.
5. Revise la cola de disco y los procesos con más E/S.
6. Concluya: el backup compite con la carga de usuarios y el disco está por debajo del umbral de capacidad.
7. Acciones: mover el backup a las 02:00, liberar espacio y programar ampliación; crear alerta de disco < 15 % y latencia > 20 ms durante 15 min.
8. Verifique al día siguiente y documente.

**Resultado esperado:** latencia p95 menor a 20 ms en horario laboral, disco sobre 20 % libre y alerta configurada.

## 19. Preguntas de repaso

1. ¿Qué diferencia hay entre monitoreo y observabilidad?
2. ¿Qué es un SLI y cómo se relaciona con un SLO?
3. ¿Cuánto downtime permite un SLO de 99.9 % mensual?
4. ¿Por qué el promedio de latencia puede ser engañoso?
5. ¿Qué es la histéresis y qué problema resuelve?
6. ¿Qué debe contener una alerta accionable?
7. ¿Por qué no basta con ICMP para supervisar un servicio?
8. ¿Qué mide el método USE?
9. ¿Qué señales de fatiga de alertas reconoce?
10. ¿Qué comandos usaría para revisar CPU, disco y servicios en Windows?

## 20. Referencias

- [Zabbix: documentación](https://www.zabbix.com/documentation/current/en/manual) — Documentación oficial. Consultado: 2026-12-11.
- [Zabbix: triggers](https://www.zabbix.com/documentation/current/en/manual/config/triggers) — Documentación oficial. Consultado: 2026-12-11.
- [Grafana: introducción](https://grafana.com/docs/grafana/latest/introduction/) — Documentación oficial. Consultado: 2026-12-11.
- [PRTG: manual](https://www.paessler.com/manuals/prtg) — Documentación oficial. Consultado: 2026-12-11.
- [Get-Counter](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.diagnostics/get-counter) — Documentación oficial. Consultado: 2026-12-11.
- [Get-WinEvent](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.diagnostics/get-winevent) — Documentación oficial. Consultado: 2026-12-11.
- [Test-NetConnection](https://learn.microsoft.com/es-es/powershell/module/nettcpip/test-netconnection) — Documentación oficial. Consultado: 2026-12-11.
- [Google SRE: Monitoring Distributed Systems](https://sre.google/sre-book/monitoring-distributed-systems/) — Documentación oficial. Consultado: 2026-12-11.
- [RFC 5424: Syslog](https://www.rfc-editor.org/rfc/rfc5424) — Documentación oficial. Consultado: 2026-12-11.

## 21. Enlaces relacionados

- [README del módulo 18](./README.md)
- [Lección 02 — SNMP, Syslog, Zabbix y PRTG](./02-snmp-syslog-zabbix-prtg.md)
- [Lección 03 — Grafana, logs, capacidad y administración proactiva](./03-grafana-logs-capacidad-proactivo.md)
- [Laboratorio del módulo](./LABORATORIO.md)
- [Módulo 16 — ITIL y mesa de ayuda](../16-itil-mesa-ayuda/README.md)
