# Módulo 18 — Monitoreo de infraestructura

**Nivel:** intermedio  
**Duración estimada:** 12 horas  
**Empresa de referencia:** Andes Soluciones S.A.C.  
**Dominio:** `andes.local` · **Red principal:** `192.168.10.0/24`

## 1. Descripción del módulo

Este módulo enseña a observar la infraestructura de TI con datos, no con suposiciones. Se cubren métricas de hardware, servidores y redes; disponibilidad y latencia; logs y alertas; protocolos SNMP y Syslog; herramientas como Zabbix, PRTG y Grafana; y prácticas de capacidad, rendimiento y mantenimiento preventivo.

El estudiante aprenderá a diseñar umbrales útiles, evitar la fatiga de alertas, construir un dashboard que responda preguntas y usar los logs de Windows y Linux para investigar incidentes. El laboratorio despliega Zabbix con Docker Compose, configura hosts por SNMP y arma un panel conceptual en Grafana.

## 2. Introducción: por qué importa en el trabajo real

En Andes Soluciones S.A.C., con 80 usuarios, dos sedes y servidores críticos como `SRV-DC01` (`192.168.10.10`) y `SRV-FS01` (`192.168.10.11`), los problemas rara vez avisan con un correo ordenado. El disco se llena un viernes, el servicio de respaldo falla en silencio, un switch empieza a descartar paquetes o un servidor pierde rendimiento por falta de memoria. Sin monitoreo, el soporte se enterra en reportes de usuarios y descubre la causa cuando el servicio ya está caído.

El monitoreo convierte síntomas vagos ("todo está lento") en evidencia: CPU al 95 % durante 30 minutos, latencia de 180 ms en el enlace, disco al 8 % libre, servicio detenido desde las 03:12. Esa evidencia permite priorizar, automatizar avisos y demostrar mejoras con informes de disponibilidad.

## 3. Objetivos de aprendizaje

Al finalizar el módulo, el estudiante será capaz de:

1. Explicar la diferencia entre monitoreo, observabilidad, métrica, log y traza.
2. Seleccionar métricas de CPU, memoria, almacenamiento, red, servicios y disponibilidad.
3. Calcular disponibilidad, MTBF, MTTR y presupuesto de downtime.
4. Diseñar umbrales estáticos y dinámicos, con severidad, histéresis y ventanas de mantenimiento.
5. Configurar la supervisión de un host Windows y un host Linux por SNMP y agente.
6. Centralizar logs con Syslog y consultar eventos con `Get-WinEvent` y `journalctl`.
7. Desplegar Zabbix con Docker Compose y verificar la recolección de datos.
8. Comparar Zabbix y PRTG según costo, despliegue y caso de uso.
9. Construir un dashboard conceptual en Grafana con paneles de disponibilidad, recursos y capacidad.
10. Detectar anomalías, proyectar capacidad y producir un informe de disponibilidad.
11. Diseñar un plan de mantenimiento preventivo y administración proactiva.

## 4. Conocimientos previos necesarios

- Fundamentos de redes: IP, máscara, gateway, DNS, puertos y VLAN.
- Windows Server y Windows 11 a nivel de administración.
- Linux básico: servicios `systemd`, archivos de configuración y `journalctl`.
- PowerShell básico y consultas CIM.
- Contenedores y Docker a nivel de ejecución de `docker compose`.
- Conceptos de mesa de ayuda, incidentes y cambios del módulo 16.

## 5. Alcance y límites del módulo

**Incluye:**

- Métricas de hardware, servidores, red, servicios y aplicaciones.
- Disponibilidad, latencia, umbrales, alertas y escalamiento.
- SNMP v1/v2c/v3, Syslog, Zabbix, PRTG, Grafana.
- Event Viewer, `Get-WinEvent`, `journalctl` y centralización de logs.
- Capacidad, rendimiento, anomalías y informes.
- Mantenimiento preventivo y administración proactiva.

**No incluye:**

- Observabilidad avanzada con trazas distribuidas y OpenTelemetry a gran escala.
- Desarrollo de plugins o exporters personalizados.
- Seguridad ofensiva, evasión de controles o pruebas de penetración.
- Dimensionamiento de infraestructura de nivel arquitecto.
- Licenciamiento definitivo de PRTG o de módulos empresariales; se dan criterios.

## 6. Índice de lecciones

1. [Fundamentos de monitoreo, métricas y alertas](./01-fundamentos-metricas-alertas.md)
2. [SNMP, Syslog, Zabbix y PRTG](./02-snmp-syslog-zabbix-prtg.md)
3. [Grafana, logs, capacidad y administración proactiva](./03-grafana-logs-capacidad-proactivo.md)
4. [Laboratorio del módulo](./LABORATORIO.md)

## 7. Mapa de contenidos

| Tema | Archivo | Qué se aprende |
|---|---|---|
| Métricas, disponibilidad y alertas | `01-fundamentos-metricas-alertas.md` | SLI/SLO, umbrales, golden signals, diagnóstico |
| SNMP y Syslog | `02-snmp-syslog-zabbix-prtg.md` | Protocolos, OIDs, logs, Zabbix y PRTG |
| Grafana y análisis | `03-grafana-logs-capacidad-proactivo.md` | Dashboards, Event Viewer, journalctl, capacidad |
| Práctica integral | `LABORATORIO.md` | Zabbix en Docker, hosts SNMP, alertas y dashboard |

## 8. Herramientas utilizadas y licenciamiento

| Herramienta | Uso | Licenciamiento |
|---|---|---|
| Zabbix 7.0 LTS | Monitoreo, alertas y recolección | GPLv2 |
| Grafana | Visualización y dashboards | AGPLv3 |
| PRTG | Monitoreo comercial con sensores | Propietario; edición gratuita limitada a 100 sensores |
| Docker Engine / Compose | Despliegue del laboratorio | Apache 2.0 |
| SNMP (net-snmp) | Consulta de dispositivos | Licencias BSD y similares |
| rsyslog / journald | Registro y centralización de logs | GPLv3 / LGPLv2.1 |
| PowerShell | Consultas CIM y automatización | MIT |
| Navegador web | Acceso a Zabbix y Grafana | Según navegador |

Confirme siempre la licencia y el límite de sensores de la versión instalada. Para PRTG, la edición gratuita tiene un máximo de sensores; superarlo requiere licencia comercial.

## 9. Resumen de conceptos fundamentales

- **Monitoreo:** recolección y evaluación continua de señales para detectar fallas.
- **Observabilidad:** capacidad de entender el estado interno a partir de métricas, logs y trazas.
- **Métrica:** valor numérico en el tiempo (CPU, memoria, latencia).
- **Log:** registro de eventos con fecha, severidad y contexto.
- **Traza:** recorrido de una solicitud a través de servicios.
- **SLI:** indicador medido; **SLO:** objetivo interno; **SLA:** compromiso contractual.
- **Disponibilidad:** porcentaje del tiempo en que el servicio está operativo.
- **Latencia:** tiempo que tarda una operación o respuesta.
- **Umbral:** valor que dispara una alerta.
- **Histéresis:** margen para evitar que una alerta oscile.
- **Alerta accionable:** aviso con dueño, causa probable y runbook.
- **Fatiga de alertas:** pérdida de atención por exceso de avisos irrelevantes.
- **Capacidad:** recursos necesarios para sostener la demanda futura.
- **Anomalía:** comportamiento que se aparta de la línea base.
- **Mantenimiento preventivo:** acciones planificadas antes de la falla.

## 10. Arquitectura y mapa conceptual

```mermaid
flowchart LR
  subgraph Fuentes
    W[Windows: agente / WMI / Event Log]
    L[Linux: agente / journald]
    N[Red: switches, routers, UPS]
    P[Impresoras y servidores]
  end
  subgraph Recolección
    Z[Zabbix Server]
    R[PRTG Probe]
    S[rsyslog]
  end
  subgraph Almacenamiento
    DB[(Base de datos de series)]
    LOG[(Logs centralizados)]
  end
  subgraph Consumo
    G[Grafana]
    A[Alertas: correo / Teams]
    I[Informes de disponibilidad]
  end
  W --> Z
  L --> Z
  N -->|SNMP| Z
  P -->|SNMP| Z
  W -->|Syslog| S
  L -->|Syslog| S
  Z --> DB
  R -. alternativa .-> DB
  S --> LOG
  DB --> G
  DB --> A
  LOG --> G
  G --> I
```

Flujo de una alerta:

```mermaid
sequenceDiagram
  participant F as Fuente (host)
  participant Z as Zabbix
  participant A as Motor de alertas
  participant T as Técnico
  F->>Z: métrica cada 60 s
  Z->>Z: evalúa trigger y umbral
  Z->>A: problema confirmado
  A->>T: notificación con host, métrica y hora
  T->>Z: reconoce y consulta dashboard
  T->>F: diagnostica y corrige
  F->>Z: valor normal
  Z->>A: resolución
```

## 11. Procedimientos clave

| Procedimiento | Resultado | Lección |
|---|---|---|
| Definir el plan de monitoreo | Inventario de hosts, métricas y umbrales | 01 |
| Configurar SNMP en un host | Datos disponibles para Zabbix/PRTG | 02 |
| Instalar Zabbix con Docker Compose | Servidor y frontend operativos | 02 / laboratorio |
| Crear un host y vincular plantilla | Métricas y triggers activos | 02 / laboratorio |
| Consultar logs de Windows y Linux | Evidencia de un incidente | 03 |
| Construir un dashboard | Vista única de disponibilidad y recursos | 03 / laboratorio |
| Generar informe de disponibilidad | Evidencia para jefatura y SLA | 03 |

## 12. Escenarios empresariales que cubre

1. **Servidor de archivos lento:** se revisan CPU, memoria, disco, latencia y colas.
2. **Sitio web caído:** se comprueba ping, puerto 443, servicio y logs.
3. **Disco casi lleno:** alerta al 15 % libre; se identifica el crecimiento y se planifica ampliación.
4. **Switch con errores:** se consultan interfaces, descartes y tráfico por SNMP.
5. **Backup fallido:** alerta por servicio o tarea y revisión del log.
6. **Servidor que reinicia:** se correlacionan eventos de Windows, temperatura y UPS.
7. **Latencia alta entre sedes:** se mide RTT, pérdida y saturación del enlace.
8. **Certificado vencido:** alerta programada antes de la fecha de expiración.
9. **Capacidad de almacenamiento:** proyección a 6 y 12 meses.
10. **Fatiga de alertas:** se eliminan avisos duplicados y se ajustan umbrales.

## 13. Diagnóstico y solución de problemas

| Síntoma | Causa probable | Verificación | Solución |
|---|---|---|---|
| No llegan métricas | Agente detenido, firewall, credenciales | Probar `snmpwalk`, revisar servicio | Corregir conectividad o credenciales |
| Alertas duplicadas | Varias plantillas o triggers | Revisar configuración del host | Unificar y silenciar duplicados |
| Alertas que oscilan | Umbral sin histéresis | Ver historial de la métrica | Añadir histéresis y duración |
| Dashboard sin datos | Fuente mal configurada o zona horaria | Probar la consulta en Zabbix | Corregir datasource y rango |
| Logs no llegan a Syslog | UDP bloqueado o servicio detenido | `ss -lunp`, `tcpdump` | Abrir puerto y reiniciar rsyslog |
| Disco lleno sin alerta | Umbral no configurado o dato viejo | Revisar latest data | Crear trigger y validar |
| Servicio caído sin aviso | Trigger ausente o mantenimiento activo | Revisar maintenance y trigger | Configurar y cerrar mantenimiento |
| Rendimiento degradado sin causa | Métricas insuficientes | Revisar IOPS, colas y memoria | Ampliar instrumentación |

## 14. Errores frecuentes

- Monitorear todo sin definir qué preguntas debe responder el sistema.
- Configurar alertas para cada métrica y saturar al equipo.
- Usar promedios de CPU y ocultar picos de 100 %.
- No monitorear el espacio libre ni la salud de los discos.
- Dejar alertas sin dueño ni procedimiento de respuesta.
- Ignorar la zona horaria y comparar eventos desfasados.
- Usar SNMPv2c con comunidad `public` en producción.
- Abrir Syslog a toda la red sin filtrar ni proteger.
- Creer que un dashboard bonito reemplaza el diagnóstico.
- No documentar los cambios de umbrales ni las ventanas de mantenimiento.
- Medir disponibilidad sin definir qué cuenta como caída.

## 15. Seguridad y consideraciones profesionales

- Aplicar mínimo privilegio a las cuentas de monitoreo; usar solo lectura.
- Preferir SNMPv3 con autenticación y cifrado; si se usa v2c, restringir por ACL y VLAN.
- Cambiar comunidades por defecto y almacenarlas en un gestor de secretos.
- Proteger la interfaz web con HTTPS, autenticación fuerte y actualizaciones.
- Segmentar la red de gestión y limitar el acceso al servidor de monitoreo.
- No registrar datos personales en logs sin necesidad; aplicar retención.
- Cifrar las notificaciones y evitar incluir credenciales o rutas sensibles.
- Revisar permisos de dashboards y exportaciones.
- Documentar el alcance del monitoreo y las autorizaciones de descubrimiento.
- Tener un plan de continuidad para el servidor de monitoreo.

## 16. Documentación que debe producir el estudiante

1. Plan de monitoreo con hosts, métricas, umbrales, severidad y dueño.
2. Diagrama de flujo de métricas y alertas.
3. Configuración de SNMP y Syslog documentada.
4. Capturas de Zabbix y Grafana con fecha.
5. Runbook de al menos tres alertas.
6. Informe mensual de disponibilidad y capacidad.
7. Registro de mantenimiento preventivo.
8. Lecciones aprendidas de un incidente simulado.

## 17. Glosario del módulo

| Término | Definición |
|---|---|
| Agente | Programa instalado en el host que recopila y envía métricas. |
| SNMP | Protocolo simple de administración de red. |
| OID | Identificador de un objeto en la MIB. |
| MIB | Base de definiciones de objetos administrados. |
| Trap | Notificación asíncrona enviada por un agente SNMP. |
| Syslog | Protocolo y formato de registro de eventos. |
| Métrica | Valor medido a lo largo del tiempo. |
| Trigger | Regla que evalúa una métrica y genera un evento. |
| Item | Definición de una métrica en Zabbix. |
| Plantilla | Conjunto reutilizable de items, triggers y gráficos. |
| Dashboard | Vista gráfica de métricas y estados. |
| SLI | Indicador medido de nivel de servicio. |
| SLO | Objetivo interno de nivel de servicio. |
| SLA | Acuerdo contractual de nivel de servicio. |
| MTBF | Tiempo medio entre fallas. |
| MTTR | Tiempo medio de reparación. |
| Latencia | Tiempo de respuesta o retardo. |
| Throughput | Cantidad de trabajo o datos por unidad de tiempo. |
| Capacidad | Recursos disponibles para sostener la demanda. |
| Anomalía | Desviación respecto de la línea base. |
| Runbook | Procedimiento operativo para atender una alerta. |

## 18. Referencias oficiales

- [Zabbix: documentación](https://www.zabbix.com/documentation/current/en/manual) — Documentación oficial. Consultado: 2026-12-11.
- [Zabbix: instalación con contenedores](https://www.zabbix.com/documentation/current/en/manual/installation/containers) — Documentación oficial. Consultado: 2026-12-11.
- [Zabbix: monitoreo SNMP](https://www.zabbix.com/documentation/current/en/manual/config/items/itemtypes/snmp) — Documentación oficial. Consultado: 2026-12-11.
- [Grafana: documentación](https://grafana.com/docs/grafana/latest/) — Documentación oficial. Consultado: 2026-12-11.
- [Grafana: dashboards](https://grafana.com/docs/grafana/latest/dashboards/) — Documentación oficial. Consultado: 2026-12-11.
- [PRTG: manual](https://www.paessler.com/manuals/prtg) — Documentación oficial. Consultado: 2026-12-11.
- [RFC 3411: SNMP management frameworks](https://www.rfc-editor.org/rfc/rfc3411) — Documentación oficial. Consultado: 2026-12-11.
- [RFC 5424: The Syslog Protocol](https://www.rfc-editor.org/rfc/rfc5424) — Documentación oficial. Consultado: 2026-12-11.
- [journalctl](https://www.freedesktop.org/software/systemd/man/latest/journalctl.html) — Documentación oficial. Consultado: 2026-12-11.
- [Get-WinEvent](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.diagnostics/get-winevent) — Documentación oficial. Consultado: 2026-12-11.
- [Docker Compose](https://docs.docker.com/compose/) — Documentación oficial. Consultado: 2026-12-11.

## 19. Enlaces a módulos relacionados

- [04 — Redes](../04-redes/README.md): IP, puertos, latencia y SNMP.
- [06 — Windows Server](../06-windows-server/README.md): servicios, roles y eventos.
- [09 — Linux](../09-linux/README.md): systemd, journald y logs.
- [12 — Virtualización](../12-virtualizacion/README.md): recursos, CPU ready y almacenamiento.
- [13 — Servidores y respaldos](../13-servidores-respaldos/README.md): disponibilidad y continuidad.
- [15 — PowerShell y automatización](../15-powershell-automatizacion/README.md): consultas CIM y reportes.
- [16 — ITIL y mesa de ayuda](../16-itil-mesa-ayuda/README.md): incidentes, cambios y SLA.
- [20 — Documentación técnica](../20-documentacion-tecnica/README.md): runbooks e informes.
