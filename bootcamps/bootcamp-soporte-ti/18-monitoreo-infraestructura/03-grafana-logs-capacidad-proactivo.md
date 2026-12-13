# Lección 03 — Grafana, logs, capacidad y administración proactiva

**Módulo:** 18 — Monitoreo de infraestructura  
**Duración estimada:** 4 horas  
**Empresa de referencia:** Andes Soluciones S.A.C. (`andes.local`, `192.168.10.0/24`)

## Introducción y objetivos

Recolectar métricas es solo la mitad del trabajo. La otra mitad es convertirlas en decisiones: un panel que muestra el estado de los servicios, un informe que demuestra disponibilidad, una proyección de capacidad y un plan de mantenimiento que evita fallas. Esta lección conecta Grafana con Zabbix, enseña a investigar logs de Windows y Linux, y propone un modelo de administración proactiva para Andes Soluciones S.A.C.

Al terminar, el estudiante podrá:

1. Explicar los componentes de Grafana y su relación con las fuentes de datos.
2. Conectar Grafana con Zabbix mediante el plugin oficial de la comunidad.
3. Diseñar un dashboard con variables, paneles, umbrales y enlaces.
4. Consultar Event Viewer y `journalctl` para investigar incidentes.
5. Centralizar y retener logs con criterios de costo y seguridad.
6. Calcular disponibilidad mensual y redactar un informe.
7. Proyectar capacidad con tasas de crecimiento y márgenes de seguridad.
8. Detectar anomalías con líneas base y métodos estadísticos simples.
9. Construir un calendario de mantenimiento preventivo.
10. Aplicar un flujo de administración proactiva con tickets y verificación.

## 1. Grafana: conceptos

Grafana es una plataforma de visualización y análisis. No recolecta métricas por sí sola: se conecta a una fuente de datos y consulta sus series.

| Concepto | Función |
|---|---|
| Data source | Conexión a Zabbix, Prometheus, InfluxDB, Loki u otra fuente |
| Dashboard | Conjunto de paneles organizados por filas |
| Panel | Visualización individual: serie, stat, gauge, tabla, logs |
| Query | Consulta que obtiene datos de la fuente |
| Variable | Filtro reutilizable, por ejemplo `$host` o `$group` |
| Threshold | Color o alerta asociada a un valor |
| Alert rule | Regla de Grafana Alerting (si se usa esa función) |
| Provisioning | Configuración por archivos YAML en lugar de la interfaz |
| Organization / Role | Separación de equipos y permisos |

Grafana es AGPLv3. La versión exacta y los plugins disponibles dependen de la imagen y del repositorio usado.

## 2. Conectar Grafana con Zabbix

El plugin `alexanderzobnin-zabbix-app` permite usar Zabbix como fuente de datos. En el laboratorio se instala con la variable `GF_PLUGINS_PREINSTALL` del contenedor.

### 2.1 Crear un usuario de solo lectura en Zabbix

1. En Zabbix, vaya a **Users > User roles > Create user role**.
2. Nombre: `Grafana Read`.
3. Tipo de usuario: `User`.
4. Permita acceso de lectura a monitoreo y a los grupos de hosts necesarios.
5. Cree el usuario `grafana-ro` con contraseña robusta y rol `Grafana Read`.
6. Verifique que puede iniciar sesión y ver los hosts, sin permisos de administración.

### 2.2 Configurar el data source

En Grafana:

1. Vaya a **Connections > Data sources > Add data source**.
2. Busque **Zabbix** y seleccione el plugin.
3. URL: `http://zabbix-web-nginx-pgsql:8080/api_jsonrpc.php` si Grafana y Zabbix comparten la red de Docker; `http://192.168.10.30:8080/api_jsonrpc.php` si Grafana está fuera.
4. Autenticación: usuario `grafana-ro` y su contraseña.
5. Active `Trends` si desea usar datos de tendencias para rangos largos.
6. Guarde y use **Save & test**.

Si el plugin no aparece, confirme que se instaló y que está habilitado en **Administration > Plugins**. Si la prueba falla, revise URL, credenciales, reloj del servidor y conectividad.

### 2.3 Provisioning opcional

Para reproducir la configuración, cree `provisioning/datasources/zabbix.yaml`:

```yaml
apiVersion: 1
datasources:
  - name: Zabbix
    type: alexanderzobnin-zabbix-datasource
    access: proxy
    url: http://zabbix-web-nginx-pgsql:8080/api_jsonrpc.php
    jsonData:
      username: grafana-ro
      trends: true
      trendsFrom: 7d
      trendsRange: 4d
      cacheTTL: 1h
    secureJsonData:
      password: CAMBIAR_CLAVE
```

**Advertencia:** no guarde la contraseña real en un repositorio. Use variables de entorno o un gestor de secretos, y restrinja los permisos del archivo.

## 3. Dashboard para Andes Soluciones

Un dashboard debe responder preguntas, no decorar. Para la operación diaria de Andes se propone:

| Fila | Panel | Tipo | Pregunta |
|---|---|---|---|
| Resumen | Disponibilidad de hosts | Stat | ¿Cuántos hosts están arriba? |
| Resumen | Problemas activos | Stat / tabla | ¿Qué requiere atención ahora? |
| Recursos | CPU por host | Serie | ¿Hay saturación sostenida? |
| Recursos | Memoria disponible | Serie | ¿Falta memoria o hay presión? |
| Almacenamiento | Espacio libre por volumen | Bar gauge | ¿Qué disco se llena primero? |
| Almacenamiento | Latencia de disco | Serie | ¿El almacenamiento es el cuello de botella? |
| Red | Tráfico por interfaz | Serie | ¿El enlace está saturado? |
| Red | Errores y descartes | Serie | ¿Hay problemas físicos o de configuración? |
| Servicios | Estado de servicios críticos | Tabla | ¿AD, DNS, SMB y backup están activos? |
| Capacidad | Proyección a 90 días | Stat / texto | ¿Cuándo se agota el recurso? |
| Logs | Eventos críticos recientes | Tabla / logs | ¿Qué ocurrió antes de la falla? |

### 3.1 Variables

- `$group`: grupo de hosts (`Andes / Servidores`).
- `$host`: host seleccionado.
- `$interval`: intervalo de agregación (5m, 1h, 1d).
- `$env`: `prod`, `lab`.

Las variables permiten reutilizar un dashboard para `SRV-DC01`, `SRV-FS01` y `SRV-MON01` sin duplicarlo.

### 3.2 Umbrales visuales

| Panel | Verde | Amarillo | Rojo |
|---|---|---|---|
| CPU | < 70 % | 70–85 % | > 85 % |
| Memoria disponible | > 25 % | 15–25 % | < 15 % |
| Disco libre | > 25 % | 15–25 % | < 15 % |
| Latencia p95 | < 100 ms | 100–300 ms | > 300 ms |
| Disponibilidad mensual | > 99.9 % | 99.5–99.9 % | < 99.5 % |

Los umbrales del panel son visuales; las alertas reales deben vivir en Zabbix o en Grafana Alerting, no solo en el color.

### 3.3 Buenas prácticas de diseño

- Una fila por dominio: resumen, recursos, red, servicios, capacidad.
- Título del panel con la unidad y el host.
- No mezcle escalas incompatibles en el mismo eje.
- Use el mismo rango temporal en todos los paneles.
- Enlace cada panel al host o a la vista de Zabbix correspondiente.
- Marque la zona horaria (`America/Lima`) y el intervalo de actualización.
- Documente el dashboard con una descripción y un dueño.

## 4. Logs: Event Viewer y journalctl

### 4.1 Event Viewer en Windows

Los canales principales son:

| Canal | Contenido |
|---|---|
| System | Arranque, servicios, drivers, hardware |
| Application | Aplicaciones y errores de software |
| Security | Inicios de sesión, auditoría, cambios de privilegios |
| Setup | Instalación y actualización de componentes |
| ForwardedEvents | Eventos recolectados por WEF |

Niveles: Critical, Error, Warning, Information y Verbose. No todos los errores son incidentes; correlacione con métricas y hora.

Abrir la consola:

```powershell
eventvwr.msc
```

Consultar los últimos eventos del sistema:

```powershell
Get-WinEvent -LogName System -MaxEvents 20 |
  Select-Object TimeCreated, Id, LevelDisplayName, ProviderName, Message
```

Filtrar errores de las últimas 24 horas:

```powershell
Get-WinEvent -FilterHashtable @{
  LogName   = 'System'
  StartTime = (Get-Date).AddHours(-24)
  Level     = 2
} | Select-Object TimeCreated, Id, ProviderName, Message
```

Filtrar por evento y proveedor:

```powershell
Get-WinEvent -FilterHashtable @{
  LogName      = 'System'
  Id           = 41
  ProviderName = 'Microsoft-Windows-Kernel-Power'
} | Select-Object TimeCreated, Id, Message
```

Eventos útiles:

| ID | Canal | Significado |
|---|---|---|
| 41 | System | Reinicio inesperado |
| 6008 | System | Apagado inesperado |
| 1074 | System | Apagado o reinicio planificado |
| 7036 | System | Cambio de estado de un servicio |
| 7045 | System | Servicio instalado |
| 4624 | Security | Inicio de sesión exitoso |
| 4625 | Security | Inicio de sesión fallido |
| 4740 | Security | Cuenta bloqueada |
| 1102 | Security | Registro de auditoría borrado |

```powershell
wevtutil qe System /c:10 /f:text /rd:true
```

`wevtutil` es útil en scripts antiguos; `Get-WinEvent` es preferible en PowerShell moderno por su filtrado estructurado.

### 4.2 journalctl en Linux

`journalctl` consulta el journal de systemd.

```bash
journalctl -xe
journalctl -u nginx --since "1 hour ago"
journalctl -f
journalctl -p err -b
journalctl -k
journalctl --disk-usage
```

| Comando | Uso |
|---|---|
| `journalctl -u ssh` | Logs de una unidad |
| `journalctl -f` | Seguir en tiempo real |
| `journalctl --since "2026-12-11 08:00"` | Rango de tiempo |
| `journalctl -p err` | Prioridad error y superior |
| `journalctl -b` | Arranque actual |
| `journalctl -b -1` | Arranque anterior |
| `journalctl -k` | Mensajes del kernel |
| `journalctl -o json-pretty` | Salida estructurada |
| `journalctl --no-pager` | Sin paginador |

Para conservar logs entre reinicios, configure `/etc/systemd/journald.conf`:

```ini
Storage=persistent
SystemMaxUse=2G
```

Luego:

```bash
sudo mkdir -p /var/log/journal
sudo systemctl restart systemd-journald
journalctl --disk-usage
```

La retención debe equilibrar investigación, auditoría y espacio. `journalctl --vacuum-time=30d` o `--vacuum-size=1G` libera espacio, pero elimina evidencia; aplique la política de retención antes.

### 4.3 Centralización y correlación

Syslog y los recolectores permiten buscar en varios equipos a la vez. Para investigar un incidente:

1. Determine la hora exacta y la zona horaria.
2. Busque el síntoma en métricas (CPU, disco, latencia).
3. Correlacione eventos de sistema, aplicación y seguridad.
4. Revise cambios recientes: parches, GPO, configuración, despliegue.
5. Documente la línea de tiempo y la causa probable.
6. Verifique la solución con una métrica y con el usuario.

Sincronice los relojes con NTP. Un desfase de minutos entre `SRV-DC01` y `SRV-MON01` arruina la correlación.

## 5. Capacidad y rendimiento

### 5.1 Capacidad

La gestión de capacidad responde: ¿tenemos recursos suficientes para la demanda actual y futura? Se analiza con tendencias, no con un valor puntual.

Ejemplo de disco:

```text
Capacidad total: 500 GB
Usado: 420 GB
Libre: 80 GB
Crecimiento: 6 GB/mes
Umbral de alerta: 15 % libre = 75 GB
Tiempo hasta el umbral: (80 - 75) / 6 = 0,83 meses ≈ 25 días
Tiempo hasta llenarse: 80 / 6 = 13,3 meses
```

La alerta al 15 % da menos de un mes para actuar. Si la ampliación tarda dos meses, el umbral debe ser más alto o el crecimiento debe frenarse.

| Recurso | Métrica | Señal de riesgo |
|---|---|---|
| CPU | Uso p95, carga, ready/steal | Saturación sostenida |
| Memoria | Disponible, swap, páginas/s | Presión y swapping |
| Disco | Libre, IOPS, latencia, cola | Espacio o rendimiento |
| Red | Throughput, errores, pérdida | Saturación o enlace deficiente |
| Licencias | Asientos usados vs comprados | Déficit o desperdicio |

### 5.2 Rendimiento

No confunda capacidad con rendimiento. Un disco puede tener espacio libre y aun así estar saturado. Revise:

- **IOPS:** operaciones por segundo.
- **Latencia:** tiempo por operación.
- **Cola:** operaciones esperando.
- **CPU ready/steal:** tiempo que la VM espera al hipervisor.
- **Memoria:** presión, swap y page faults.
- **Red:** pérdida, jitter y retransmisiones.

Comandos de referencia en Windows:

```powershell
Get-Counter '\PhysicalDisk(_Total)\Disk Reads/sec',
            '\PhysicalDisk(_Total)\Disk Writes/sec',
            '\PhysicalDisk(_Total)\Avg. Disk sec/Read',
            '\PhysicalDisk(_Total)\Avg. Disk sec/Write',
            '\PhysicalDisk(_Total)\Current Disk Queue Length' `
  -SampleInterval 5 -MaxSamples 3 |
  Select-Object -ExpandProperty CounterSamples |
  Select-Object Path, CookedValue

Get-Counter '\Memory\Available MBytes',
            '\Memory\Pages/sec',
            '\Memory\% Committed Bytes In Use' `
  -SampleInterval 5 -MaxSamples 3 |
  Select-Object -ExpandProperty CounterSamples |
  Select-Object Path, CookedValue
```

Interprete la latencia en milisegundos (segundos × 1000) y compárela con la línea base del equipo. Un valor alto sostenido con cola mayor que 2 indica saturación.

### 5.3 Proyección simple

Con una serie histórica, calcule la pendiente por mínimos cuadrados o use el crecimiento promedio de los últimos tres meses. Grafana puede mostrar la tendencia; para un informe, documente:

```text
Crecimiento mensual = (uso actual - uso hace 3 meses) / 3
Meses hasta el umbral = (uso actual - umbral) / crecimiento mensual
```

Si el crecimiento no es lineal, use escenarios: conservador, esperado y agresivo. Revise la proyección cada mes.

## 6. Disponibilidad e informes

### 6.1 Cálculo mensual

```text
Minutos del mes:
  30 días = 43.200
  31 días = 44.640

Disponibilidad (%) =
  (Minutos del mes - Minutos de indisponibilidad) / Minutos del mes × 100
```

Ejemplo: diciembre (44.640 min), 120 min de caída no planificada y 60 min de mantenimiento planificado.

- Si el mantenimiento se excluye: `(44.640 - 120) / 44.640 = 99,731 %`.
- Si se incluye: `(44.640 - 180) / 44.640 = 99,597 %`.

La política del SLA debe decir qué se excluye y cómo se justifica. No excluya una caída no planificada solo para mejorar el número.

### 6.2 Estructura del informe mensual

| Sección | Contenido |
|---|---|
| Resumen | Disponibilidad global, incidentes P1/P2, tendencia |
| Servicios | Disponibilidad por servicio y por sede |
| Incidentes | Fecha, duración, causa, acción, ticket |
| Capacidad | Recursos al límite y proyección |
| Mantenimiento | Actividades planificadas y resultado |
| Acciones | Correcciones, responsables y fechas |
| Anexos | Gráficos, eventos y evidencia |

### 6.3 Buenas prácticas de medición

- Defina el horario de servicio (24×7 o laboral).
- Defina si el mantenimiento planificado cuenta.
- Use la misma fuente y método todos los meses.
- Registre las caídas manualmente si el monitor no las detectó.
- Revise los falsos positivos antes de publicar.
- Guarde el informe y los datos fuente.

## 7. Detección de anomalías

Una anomalía es un valor que se aparta del comportamiento esperado. Métodos simples:

| Método | Fórmula / idea | Uso |
|---|---|---|
| Línea base fija | Media + desviación estándar | Métricas estables |
| Z-score | `(x - media) / desviación` | Detectar picos |
| Media móvil | Promedio de ventana | Suavizar ruido |
| Comparación semanal | Mismo día y hora de la semana anterior | Tráfico estacional |
| Percentiles | p95/p99 vs histórico | Latencia |

Ejemplo: el tráfico de backup de `SRV-FS01` suele ser 40 Mbps a las 02:00. Si a las 11:00 alcanza 900 Mbps y no hay backup, es anomalía. Un umbral estático de 800 Mbps también lo detectaría, pero la comparación con la línea base evita alertar durante la ventana de backup.

Zabbix incluye funciones de línea base en versiones recientes, como `baselinedev` y `baselinewma`; verifique la disponibilidad en su versión. Grafana puede complementar con media móvil, pero no sustituye el análisis de causa.

**Limitación:** un modelo estadístico no entiende el negocio. Un pico puede ser una campaña, un despliegue o un ataque. Correlacione con cambios y logs antes de concluir.

## 8. Mantenimiento preventivo

| Frecuencia | Actividad | Evidencia |
|---|---|---|
| Diaria | Revisar alertas activas y backup | Captura / ticket |
| Diaria | Verificar espacio libre y servicios críticos | Panel |
| Semanal | Revisar errores de disco y eventos críticos | Informe |
| Semanal | Validar actualizaciones y reinicios pendientes | Reporte |
| Mensual | Aplicar parches en ventana aprobada | Ticket de cambio |
| Mensual | Probar restauración de un respaldo | Acta de prueba |
| Mensual | Revisar capacidad y proyección | Informe |
| Trimestral | Revisar firmware y certificados | Inventario |
| Trimestral | Probar UPS y failover | Registro |
| Semestral | Revisar runbooks y contactos | Documento |
| Anual | Auditoría de accesos y política | Informe |

### 8.1 Checklist de ventana de mantenimiento

- [ ] Cambio aprobado y comunicado.
- [ ] Respaldo reciente y restauración verificada.
- [ ] Ventana de mantenimiento configurada en Zabbix.
- [ ] Plan de reversión documentado.
- [ ] Responsable y testigo disponibles.
- [ ] Servicios detenidos y verificados.
- [ ] Parche o cambio aplicado.
- [ ] Servicios reiniciados y probados.
- [ ] Métricas y logs revisados.
- [ ] Ventana cerrada y usuario informado.
- [ ] Resultado documentado en el ticket.

## 9. Administración proactiva

```mermaid
flowchart LR
  D[Detectar] --> T[Triar]
  T --> P[Priorizar]
  P --> R[Registrar ticket]
  R --> C[Cambio o corrección]
  C --> V[Verificar]
  V --> Doc[Documentar]
  Doc --> M[Mejorar]
  M --> D
```

El flujo se apoya en:

- Alertas con dueño y runbook.
- Revisión semanal de tendencias, no solo de incidentes.
- Capacidad planificada con meses de anticipación.
- Mantenimiento calendariado.
- Documentación de cambios y lecciones aprendidas.
- Indicadores: MTTR, disponibilidad, alertas falsas, tareas vencidas.

Una alerta que se repite sin acción es deuda técnica. Un mantenimiento que se posterga sin registro es un riesgo oculto.

## 10. Procedimiento: dashboard, informe y plan

### 10.1 Dashboard

1. Cree el usuario de solo lectura y el data source.
2. Cree un dashboard llamado `Andes — Operación TI`.
3. Agregue variables `$group` y `$host`.
4. Agregue la fila de resumen con disponibilidad y problemas.
5. Agregue CPU, memoria, disco y latencia.
6. Agregue servicios críticos y eventos recientes.
7. Configure umbrales visuales y enlaces a Zabbix.
8. Guarde, comparta con el equipo y documente el dueño.

### 10.2 Informe de disponibilidad

1. Exporte los eventos del mes desde Zabbix o el sistema de tickets.
2. Clasifique caídas planificadas y no planificadas.
3. Calcule minutos de indisponibilidad por servicio.
4. Aplique la fórmula y documente la política.
5. Compare con el mes anterior y con el SLO.
6. Agregue causas y acciones.
7. Revise con la jefatura y archive.

### 10.3 Plan de mantenimiento

1. Inventarie servidores, servicios y contratos.
2. Defina ventanas y responsables.
3. Incorpore las tareas del calendario.
4. Cree recordatorios y tickets recurrentes.
5. Verifique la ejecución y el resultado.
6. Ajuste la frecuencia según incidentes.

## 11. Diagnóstico de problemas

| Síntoma | Causa probable | Comprobación | Solución |
|---|---|---|---|
| Panel sin datos | Data source, rango o host | Probar la consulta en Zabbix | Corregir origen y variable |
| Hora desfasada | Zona horaria del contenedor | Comparar con `date` | Ajustar `PHP_TZ`/Grafana |
| Plugin no aparece | No instalado o no habilitado | Revisar logs de Grafana | Instalar y habilitar |
| Logs incompletos | Retención o rotación | `journalctl --disk-usage` | Ajustar retención |
| Evento no encontrado | Canal o filtro incorrecto | Probar `Get-WinEvent` sin filtro | Corregir filtro |
| Informe no cuadra | Caídas no registradas | Comparar tickets y monitor | Conciliar fuentes |
| Proyección irreal | Crecimiento no lineal | Revisar 6–12 meses | Usar escenarios |
| Dashboard lento | Muchas series o consultas pesadas | Revisar rango y cardinalidad | Agregar y limitar variables |

## 12. Buenas prácticas y seguridad

- Use un usuario de solo lectura para Grafana.
- No comparta el dashboard con acceso anónimo.
- Aplique HTTPS y autenticación fuerte.
- Restrinja la visualización de logs con datos personales.
- Defina retención y protección de logs.
- No incluya secretos en paneles ni anotaciones.
- Documente las consultas y los umbrales.
- Revise el acceso de los plugins de terceros.
- Respalde dashboards y provisioning.
- Pruebe el informe con datos de un mes completo.

## 13. Errores que debe evitar un profesional

- Construir un dashboard con veinte gráficos y sin preguntas.
- Usar solo promedios y ocultar la cola.
- Medir disponibilidad sin política de mantenimiento.
- Reportar un SLA sin datos conciliados.
- Ignorar los logs por tener métricas.
- Ajustar la retención sin revisar la política.
- Proyectar capacidad con una sola semana de datos.
- Confundir anomalía estadística con incidente.
- Crear mantenimiento sin plan de reversión.
- Copiar dashboards sin adaptar host, unidades y zona horaria.

## 14. Ejemplo práctico guiado

**Escenario:** `SRV-FS01` tuvo una caída el 2026-12-03 de 09:10 a 09:55 y un mantenimiento planificado el 2026-12-10 de 22:00 a 22:30.

1. Calcule la indisponibilidad no planificada: 45 minutos.
2. Calcule el mantenimiento: 30 minutos.
3. Para diciembre (44.640 minutos), aplique la política que excluye mantenimiento:

```text
Disponibilidad = (44.640 - 45) / 44.640 × 100 = 99,899 %
```

4. Revise el evento 41/6008 en `SRV-FS01` y los logs de Zabbix.
5. Confirme la causa: fallo de UPS o reinicio del hipervisor.
6. Cree una acción: revisar batería y configurar alerta de UPS.
7. Agregue el panel de disponibilidad y la anotación del mantenimiento.
8. Documente en el informe mensual con ticket, causa y acción.

**Resultado esperado:** informe con 99,899 % de disponibilidad, exclusión justificada, evidencia del evento y acción preventiva.

## 15. Preguntas de repaso

1. ¿Qué diferencia hay entre un data source y un dashboard?
2. ¿Por qué Grafana no reemplaza a Zabbix?
3. ¿Qué variables usaría para reutilizar un dashboard?
4. ¿Qué evento de Windows indica un reinicio inesperado?
5. ¿Qué comando muestra los logs de una unidad systemd?
6. ¿Cómo se calcula la disponibilidad mensual?
7. ¿Qué debe definir el SLA sobre el mantenimiento planificado?
8. ¿Cómo se proyecta el agotamiento de un disco?
9. ¿Qué limitaciones tiene la detección de anomalías?
10. ¿Qué tareas incluye un mantenimiento preventivo mensual?

## 16. Referencias

- [Grafana: documentación](https://grafana.com/docs/grafana/latest/) — Documentación oficial. Consultado: 2026-12-11.
- [Grafana: dashboards](https://grafana.com/docs/grafana/latest/dashboards/) — Documentación oficial. Consultado: 2026-12-11.
- [Grafana: provisioning](https://grafana.com/docs/grafana/latest/administration/provisioning/) — Documentación oficial. Consultado: 2026-12-11.
- [Zabbix: plugin para Grafana](https://grafana.com/grafana/plugins/alexanderzobnin-zabbix-app/) — Documentación oficial. Consultado: 2026-12-11.
- [journalctl](https://www.freedesktop.org/software/systemd/man/latest/journalctl.html) — Documentación oficial. Consultado: 2026-12-11.
- [systemd-journald.conf](https://www.freedesktop.org/software/systemd/man/latest/journald.conf.html) — Documentación oficial. Consultado: 2026-12-11.
- [Get-WinEvent](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.diagnostics/get-winevent) — Documentación oficial. Consultado: 2026-12-11.
- [Event Viewer](https://learn.microsoft.com/en-us/training/modules/explore-support-diagnostic-tools/4-examine-event-viewer) — Documentación oficial. Consultado: 2026-12-11.
- [Get-Counter](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.diagnostics/get-counter) — Documentación oficial. Consultado: 2026-12-11.
- [Zabbix: triggers](https://www.zabbix.com/documentation/current/en/manual/config/triggers) — Documentación oficial. Consultado: 2026-12-11.

## 17. Enlaces relacionados

- [README del módulo 18](./README.md)
- [Lección 01 — Fundamentos de métricas y alertas](./01-fundamentos-metricas-alertas.md)
- [Lección 02 — SNMP, Syslog, Zabbix y PRTG](./02-snmp-syslog-zabbix-prtg.md)
- [Laboratorio del módulo](./LABORATORIO.md)
- [Módulo 13 — Servidores y respaldos](../13-servidores-respaldos/README.md)
- [Módulo 16 — ITIL y mesa de ayuda](../16-itil-mesa-ayuda/README.md)
