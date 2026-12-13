# Proyecto 03 — Mesa de ayuda con GLPI

Proyecto integrador de gestión de servicios. Se implementa una mesa de ayuda para **Andes Soluciones S.A.C.** con GLPI, se definen categorías, usuarios, activos, flujos de incidencias y solicitudes, prioridades, asignación, escalamiento, SLA, base de conocimiento, inventario, reportes e indicadores.

## 1. Introducción

Una mesa de ayuda no es un buzón de correo. Es un sistema de registro, clasificación, priorización, asignación y seguimiento que permite responder con tiempos medibles y aprender de los incidentes. Sin ese sistema, el soporte trabaja por memoria, los usuarios repiten el problema y la jefatura no puede justificar decisiones con datos.

GLPI es una aplicación de código abierto para ITAM (gestión de activos de TI) y ITSM (gestión de servicios de TI). Permite registrar tickets, asociar equipos, documentar soluciones, aplicar SLA y generar reportes. En este proyecto se instala con Docker Compose para reproducir el entorno rápido, y se documenta una alternativa LAMP para quienes prefieran servicios nativos.

El proyecto cubre el ciclo completo: instalación, configuración organizativa, operación diaria, base de conocimiento, inventario, reportes y mejora continua. Se apoya en el dominio y los usuarios del [Proyecto 02](../proyecto-02-infraestructura-windows-server/README.md), aunque puede ejecutarse con autenticación local si el laboratorio es independiente.

## 2. Objetivos de aprendizaje

1. Instalar GLPI con Docker Compose o LAMP, con base de datos y almacenamiento persistente.
2. Configurar la entidad, las categorías, los perfiles y los usuarios de la mesa de ayuda.
3. Registrar activos y vincularlos a tickets e inventario.
4. Operar incidencias y solicitudes con prioridades, asignación y escalamiento.
5. Definir SLA, horarios de servicio y reglas de escalamiento.
6. Crear artículos de base de conocimiento y medir su uso.
7. Generar reportes e indicadores de desempeño.
8. Aplicar seguridad, respaldo y actualización del sistema.

## 3. Conocimientos previos

- Fundamentos de ITIL y gestión de servicios (módulo [16-itil-mesa-ayuda](../../16-itil-mesa-ayuda/)).
- Linux y administración de servicios (módulo [09-linux](../../09-linux/)).
- Docker y contenedores (módulo [12-virtualizacion](../../12-virtualizacion/) y [14-cloud-computing](../../14-cloud-computing/)).
- Redes, DNS y HTTP (módulo [04-redes](../../04-redes/)).
- Bases de datos relacionales y SQL básico.
- Inventario de activos (módulo [17-inventario-activos](../../17-inventario-activos/)).

## 4. Alcance y límites

**Incluido:**

- GLPI 10.0 LTS o versión estable vigente, con MariaDB y almacenamiento persistente.
- Instalación por Docker Compose y procedimiento alternativo LAMP sobre Ubuntu Server 24.04.
- Configuración de entidad, categorías, perfiles, usuarios y grupos.
- Registro de activos: computadoras, impresoras y equipos de red.
- Flujo de incidencias y solicitudes, prioridades y escalamiento.
- SLA con horario laboral y reglas de cumplimiento.
- Base de conocimiento con artículos de ejemplo.
- Reportes e indicadores básicos.
- Respaldo y restauración del entorno.

**Excluido:**

- Integración con Microsoft 365, Teams o telefonía.
- portal de autoservicio personalizado con marca corporativa completa.
- Facturación, gestión de cambios avanzada y gestión de problemas formal.
- Alta disponibilidad y clúster de base de datos.
- Cumplimiento normativo específico distinto de buenas prácticas.

## 5. Índice de documentos

1. [Instalación de GLPI](01-instalacion-glpi.md): Docker Compose, LAMP, configuración inicial y seguridad.
2. [Operación, SLA y base de conocimiento](02-operacion-sla-base-conocimiento.md): categorías, activos, tickets, prioridades, escalamiento y KB.
3. [Reportes y mejora](03-reportes-mejora.md): indicadores, consultas, dashboard y plan de mejora.

## 6. Mapa de contenidos

| Tema | Documento | Producto |
|---|---|---|
| Arquitectura GLPI | README y 01 | Diagrama y requisitos |
| Docker Compose | 01-instalacion-glpi.md | Servicios GLPI y MariaDB |
| Instalación LAMP | 01-instalacion-glpi.md | Alternativa nativa |
| Configuración inicial | 01-instalacion-glpi.md | Entidad, idioma, correo |
| Categorías y perfiles | 02-operacion-sla-base-conocimiento.md | Árbol ITIL |
| Activos | 02-operacion-sla-base-conocimiento.md | Inventario vinculado |
| Tickets e incidencias | 02-operacion-sla-base-conocimiento.md | Flujo operativo |
| SLA y escalamiento | 02-operacion-sla-base-conocimiento.md | Matriz y reglas |
| Base de conocimiento | 02-operacion-sla-base-conocimiento.md | Artículos publicados |
| Reportes | 03-reportes-mejora.md | Dashboard e indicadores |
| Mejora continua | 03-reportes-mejora.md | Plan de acción |

## 7. Herramientas y licenciamiento

| Herramienta | Uso | Licenciamiento |
|---|---|---|
| GLPI | ITSM e inventario | GPLv3 |
| MariaDB | Base de datos | GPLv2 |
| Docker Engine / Compose | Contenedores | Apache 2.0 |
| Apache HTTP Server | Servidor web en LAMP | Apache 2.0 |
| PHP | Runtime de GLPI | PHP License |
| Ubuntu Server 24.04 LTS | Sistema operativo base | GPL y licencias libres |
| GLPI Agent | Inventario automático | GPLv3 |
| Nginx / Caddy | Proxy inverso y HTTPS | BSD / Apache 2.0 |
| OpenSSL | Certificados y cifrado | Apache 2.0 |

GLPI es software libre; el costo real está en la infraestructura, el soporte especializado y el tiempo de operación. Si se contrata soporte comercial o se usan plugins de pago, se registra la licencia correspondiente.

## 8. Conceptos fundamentales

**ITIL e ITSM.** ITIL es un marco de buenas prácticas para la gestión de servicios de TI. ITSM es la disciplina de diseñar, entregar y mejorar servicios. GLPI implementa conceptos de incidente, solicitud, cambio, problema, activo, SLA y base de conocimiento.

**Incidencia frente a solicitud.** Una incidencia es una interrupción o degradación no planificada de un servicio. Una solicitud es una petición de algo que el usuario necesita: acceso, equipo, instalación o información. La clasificación correcta determina el flujo, el SLA y los reportes.

**Impacto, urgencia y prioridad.** El impacto mide a cuántos usuarios o servicios afecta; la urgencia mide la rapidez requerida. La prioridad se calcula a partir de ambos, no se elige al azar. GLPI permite matrices de prioridad y reglas de negocio.

**SLA, OLA y horario de servicio.** El SLA (Service Level Agreement, acuerdo de nivel de servicio) define compromisos con el usuario. La OLA (Operational Level Agreement, acuerdo de nivel operativo) define compromisos internos entre equipos. Ambos dependen del horario de servicio y del calendario laboral.

**Base de conocimiento.** Repositorio de soluciones verificadas. Un artículo útil reduce el tiempo de resolución y permite que el usuario resuelva casos simples por autoservicio. No es un blog: debe estar revisado, fechado y vinculado a categorías.

**Inventario y CMDB.** El inventario registra los activos; la CMDB (Configuration Management Database) agrega relaciones entre activos y servicios. GLPI permite asociar un ticket al equipo afectado, lo que mejora el diagnóstico y la trazabilidad.

## 9. Arquitectura

```mermaid
flowchart LR
  U["Usuarios<br/>80 personas"] -->|"HTTPS 443"| PROXY["Proxy inverso<br/>Nginx / Caddy"]
  PROXY --> GLPI["GLPI<br/>Apache + PHP"]
  GLPI --> DB[("MariaDB<br/>glpi")]
  GLPI --> FILES[("Volumen<br/>files / config")]
  AGENT["GLPI Agent<br/>PC y servidores"] -->|"Inventario"| GLPI
  TECH["Técnicos L1 / L2"] --> PROXY
  MAIL["SMTP corporativo"] <--> GLPI
  GLPI --> REPORTS["Reportes<br/>SLA / carga / activos"]
```

La aplicación se compone de tres capas: presentación (navegador y proxy), lógica (PHP) y datos (MariaDB y archivos). El proxy termina TLS y publica el servicio con un nombre interno, por ejemplo `https://glpi.andes.local`.

## 10. Plan de servicio

| Elemento | Valor de referencia |
|---|---|
| Entidad | Andes Soluciones S.A.C. |
| Sede principal | Lima |
| Sede secundaria | Arequipa |
| Usuarios | 80 |
| Técnicos | 4 (2 L1, 2 L2) |
| Horario de servicio | Lunes a viernes, 08:00–18:00 (GMT-5) |
| Canal principal | Portal GLPI |
| Canales secundarios | Correo y teléfono |
| Prioridades | Muy baja, baja, media, alta, muy alta |
| SLA de respuesta | 15 min a 8 h según prioridad |
| SLA de resolución | 2 h a 5 días hábiles según prioridad |

## 11. Procedimientos clave

| Procedimiento | Herramienta | Verificación |
|---|---|---|
| Levantar GLPI | `docker compose up -d` | `docker compose ps` saludable |
| Instalar en LAMP | Apache, PHP, MariaDB | Asistente web completa |
| Crear entidad | GLPI > Administración | Entidad visible |
| Crear categorías | GLPI > Asistencia > Categorías | Árbol coherente |
| Alta de usuario | GLPI > Administración > Usuarios | Usuario con perfil |
| Registrar activo | GLPI > Activos | Equipo asociado |
| Crear ticket | GLPI > Asistencia > Tickets | Ticket con SLA |
| Asignar y escalar | Ticket > Asignación | Técnico y grupo correctos |
| Publicar KB | GLPI > Herramientas > Base de conocimiento | Artículo visible |
| Reporte | GLPI > Informes | Datos exportables |
| Respaldo | `mariadb-dump` + volumen | Restauración probada |

## 12. Escenario empresarial

**Caso.** Andes Soluciones S.A.C. tiene 80 usuarios, dos sedes y cuatro técnicos. Hasta ahora los pedidos llegan por WhatsApp, llamadas y correo, sin registro único. La jefatura no sabe cuántos tickets se resuelven, cuánto tardan ni qué activos fallan más. Se decide implementar GLPI en un servidor Linux de la sede Lima, con acceso por HTTPS y autenticación contra Active Directory.

**Requerimientos:**

- Portal único para incidencias y solicitudes.
- Categorías alineadas a los servicios de la empresa.
- SLA diferenciados por prioridad.
- Inventario de equipos, impresoras y switches.
- Base de conocimiento para las 20 consultas más frecuentes.
- Reportes mensuales de volumen, cumplimiento y satisfacción.
- Respaldo diario y retención de 30 días.

**Restricciones:** presupuesto limitado, un solo servidor, sin equipo de desarrollo. Se prioriza una instalación estándar, plugins mínimos y documentación clara.

## 13. Diagnóstico y solución de problemas

| Síntoma | Pregunta | Comprobación | Solución |
|---|---|---|---|
| GLPI no abre | ¿Contenedor activo? | `docker compose ps` | Revisar logs y puertos |
| Error 500 | ¿Permisos o PHP? | `docker compose logs glpi` | Corregir permisos y extensiones |
| No conecta a la base | ¿Credenciales y red? | `docker compose logs db` | Revisar variables y salud |
| No envía correo | ¿SMTP y puerto? | Prueba de configuración | Corregir host, TLS y credenciales |
| Tickets sin SLA | ¿Categoría y prioridad? | Reglas de SLA | Asociar SLA a la entidad |
| Usuario no ve tickets | ¿Perfil y entidad? | Perfil del usuario | Ajustar perfil y asignación |
| Inventario vacío | ¿Agente y URL? | Log del agente | Corregir URL y token |
| Reporte sin datos | ¿Filtros y fechas? | Vista previa | Ajustar rango y criterios |
| Lentitud | ¿Recursos y BD? | `docker stats` | Aumentar RAM o limpiar logs |
| Pérdida de archivos | ¿Volumen montado? | `docker inspect` | Restaurar volumen y BD |

## 14. Errores frecuentes

1. Instalar GLPI sin volumen persistente y perder datos al recrear el contenedor.
2. Usar contraseñas por defecto en la base o en el usuario `glpi`.
3. Dejar el directorio `install/` accesible después de la instalación.
4. Crear categorías con nombres ambiguos que impiden reportar.
5. Asignar todos los tickets al mismo técnico.
6. Definir SLA sin horario de servicio ni calendario.
7. Publicar artículos sin revisión técnica.
8. No vincular el activo al ticket.
9. No respaldar la base y los archivos de forma coordinada.
10. Actualizar GLPI sin leer las notas de versión ni probar en laboratorio.
11. Permitir que cualquier usuario cree categorías o cambie SLA.
12. No cerrar tickets con solución documentada.

## 15. Seguridad y consideraciones profesionales

- Publicar GLPI detrás de HTTPS; no exponer HTTP en producción.
- Cambiar las contraseñas de los usuarios de demostración y eliminar cuentas innecesarias.
- Aplicar mínimo privilegio: cada técnico tiene el perfil que necesita.
- Restringir la administración a la red corporativa o VPN.
- Configurar autenticación LDAP/AD y, si está disponible, segundo factor.
- Proteger la base de datos: no publicar el puerto 3306, usar una red interna de Docker.
- Respaldar base y archivos con la misma marca temporal; probar la restauración.
- Revisar los logs y actualizar GLPI y sus dependencias con una ventana de mantenimiento.
- No registrar datos personales innecesarios en los tickets.
- Documentar el tratamiento de datos y el acceso a la información.

## 16. Documentación que debe producir el estudiante

| Documento | Contenido |
|---|---|
| Diseño del servicio | Entidad, canales, horarios, perfiles |
| Arquitectura | Diagrama, componentes, puertos, volúmenes |
| Manual de instalación | Comandos, variables, configuración inicial |
| Catálogo de categorías | Árbol, descripción y ejemplos |
| Matriz de SLA | Prioridad, respuesta, resolución, escalamiento |
| Inventario de activos | Equipo, usuario, ubicación, garantía |
| Base de conocimiento | Artículos publicados y revisores |
| Runbook operativo | Alta, baja, asignación, cierre y escalamiento |
| Informe mensual | Volumen, cumplimiento, reaperturas, satisfacción |
| Plan de respaldo | Frecuencia, retención, restauración |

## 17. Glosario

| Término | Definición |
|---|---|
| Activo | Componente de TI con valor para la organización |
| CMDB | Configuration Management Database |
| CSAT | Customer Satisfaction Score |
| FCR | First Contact Resolution |
| GLPI | Gestión Libre de Parc Informatique |
| ITAM | IT Asset Management |
| ITIL | Information Technology Infrastructure Library |
| ITSM | IT Service Management |
| KB | Knowledge Base, base de conocimiento |
| KPI | Key Performance Indicator |
| MTTR | Mean Time To Resolve |
| OLA | Operational Level Agreement |
| SLA | Service Level Agreement |
| TTO | Time To Own, tiempo hasta la toma del ticket |
| TTR | Time To Resolve, tiempo hasta la resolución |
| Ticket | Registro de una incidencia o solicitud |
| Entidad | Unidad organizativa dentro de GLPI |
| Perfil | Conjunto de permisos de un usuario |
| Prioridad | Criticidad calculada por impacto y urgencia |
| Escalamiento | Transferencia a un nivel superior |

## 18. Referencias oficiales

- [Documentación de GLPI](https://glpi-project.org/documentation/) — GLPI Project. Consultado: 2026-12-11.
- [Guía de instalación de GLPI](https://glpi-install.readthedocs.io/en/latest/) — GLPI Install. Consultado: 2026-12-11.
- [GLPI en Docker](https://help.glpi-project.org/procedures/running_glpi_on_docker) — GLPI Install. Consultado: 2026-12-11.
- [GLPI Agent](https://glpi-agent.readthedocs.io/) — Documentación oficial. Consultado: 2026-12-11.
- [MariaDB Documentation](https://mariadb.org/documentation/) — MariaDB Foundation. Consultado: 2026-12-11.
- [Docker Compose](https://docs.docker.com/compose/) — Docker Docs. Consultado: 2026-12-11.
- [Ubuntu Server Documentation](https://ubuntu.com/server/docs) — Canonical. Consultado: 2026-12-11.
- [ITIL 4 Foundation](https://www.peoplecert.org/browse-certifications/it-governance-and-service-management/ITIL-1/itil-4-foundation-2565) — PeopleCert. Consultado: 2026-12-11.

## 19. Módulos relacionados

- [09 — Linux](../../09-linux/)
- [12 — Virtualización](../../12-virtualizacion/)
- [14 — Cloud computing](../../14-cloud-computing/)
- [15 — PowerShell y automatización](../../15-powershell-automatizacion/)
- [16 — ITIL y mesa de ayuda](../../16-itil-mesa-ayuda/)
- [17 — Inventario de activos](../../17-inventario-activos/)
- [18 — Monitoreo de infraestructura](../../18-monitoreo-infraestructura/)
- [20 — Documentación técnica](../../20-documentacion-tecnica/)
