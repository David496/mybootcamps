# Módulo 20: Documentación técnica

La documentación no es un trámite posterior al trabajo: es parte del trabajo. Un inventario actualizado, un diagrama correcto y un procedimiento reproducible reducen el tiempo de resolución, evitan dependencias de personas y permiten que otra persona continúe una tarea sin adivinar. Este módulo enseña a documentar infraestructura, operaciones y conocimiento con estándares utilizables en Andes Soluciones S.A.C.

## Introducción

En muchas áreas de TI el conocimiento vive en la cabeza de dos o tres personas. Cuando alguien se va de vacaciones, renuncia o simplemente no está disponible, el resto del equipo pierde capacidad de respuesta. Los tickets se resuelven dos veces, las IP se duplican, los servidores no se sabe qué hacen y las credenciales circulan en hojas de cálculo sin control. La documentación técnica es el antídoto, pero solo si es precisa, está fechada, tiene responsable y se actualiza cuando cambia el entorno.

Documentar también es un requisito de continuidad y de auditoría. Un cliente o una norma pueden exigir evidencia de controles, inventario de activos, registro de cambios y procedimientos aprobados. En Perú, la Ley N.º 29733 de Protección de Datos Personales obliga a tratar los datos personales con medidas de seguridad; la documentación debe describir dónde están esos datos, quién accede y cómo se protegen, sin exponerlos innecesariamente.

Este módulo combina tres frentes: documentación de infraestructura, procedimientos operativos y comunicación del conocimiento. El estudiante aprenderá a usar Markdown, Mermaid, Git y plantillas reutilizables, y a producir informes que una jefatura pueda leer y decidir.

## Objetivos de aprendizaje

Al terminar, el estudiante será capaz de:

1. Justificar la documentación como control operativo y de continuidad.
2. Construir un inventario de activos coherente y verificable.
3. Dibujar diagramas de red y arquitectura con niveles y convenciones claras.
4. Redactar un SOP (Standard Operating Procedure, procedimiento operativo estándar) completo y reproducible.
5. Crear manuales diferenciados para usuarios y técnicos.
6. Redactar informes de mantenimiento, incidencias y cambios con datos verificables.
7. Gestionar contraseñas y secretos sin exponerlos en repositorios.
8. Versionar documentación con Git y revisarla mediante un flujo de cambios.
9. Escribir Markdown válido y diagramas Mermaid legibles.
10. Adaptar el mismo contenido a una audiencia técnica y a una jefatura.

## Conocimientos previos

- Operación básica de Windows y Linux.
- Redes: IP, VLAN, DNS, DHCP y servicios.
- Microsoft 365 y Active Directory a nivel de usuario.
- Uso de archivos, carpetas y editores de texto.
- Lectura de tickets y procedimientos del módulo 16.

No se requiere experiencia previa con Git o Mermaid; se explican desde cero en las lecciones.

## Alcance y límites

El módulo cubre documentación operativa de infraestructura, inventarios, diagramas, SOP, manuales, informes, registro de cambios, secretos, control de versiones y gestión del conocimiento en una pyme.

No cubre:

- Redacción legal de contratos, políticas de privacidad o expedientes de auditoría formal.
- Diseño de sitios web o portales corporativos a escala.
- Certificación ISO completa; solo se relacionan buenas prácticas.
- Herramientas propietarias que el estudiante no pueda licenciar.
- Publicación de información confidencial en Internet.

La documentación producida en el bootcamp es de laboratorio. No debe contener datos reales de clientes, credenciales productivas ni información sensible de una organización.

## Lecciones del módulo

1. [Documentación, diagramas e inventarios](01-documentacion-diagramas-inventarios.md): tipos de documentación, activos, IPAM, diagramas de red y registros de servidores.
2. [SOP, Markdown y Mermaid](02-sop-markdown-mermaid.md): cómo se escribe un procedimiento, un manual y un diagrama reproducible.
3. [Informes, gestión del conocimiento y comunicación](03-informes-gestion-conocimiento.md): reportes, análisis de causa, base de conocimiento y comunicación con jefaturas.

El trabajo práctico integrador está en [LABORATORIO.md](LABORATORIO.md).

## Mapa de contenidos

| Tema | Qué responde | Archivo |
|---|---|---|
| Importancia y tipos | ¿Qué documentar y para quién? | [01](01-documentacion-diagramas-inventarios.md) |
| Inventario de activos | ¿Qué tenemos y dónde está? | [01](01-documentacion-diagramas-inventarios.md) |
| IPAM y direccionamiento | ¿Qué IP está libre y quién la usa? | [01](01-documentacion-diagramas-inventarios.md) |
| Diagramas de red | ¿Cómo se conecta todo? | [01](01-documentacion-diagramas-inventarios.md) |
| Registro de servidores | ¿Qué hace cada servidor y cómo se administra? | [01](01-documentacion-diagramas-inventarios.md) |
| SOP | ¿Cómo se ejecuta una tarea siempre igual? | [02](02-sop-markdown-mermaid.md) |
| Markdown | ¿Cómo se escribe documentación versionable? | [02](02-sop-markdown-mermaid.md) |
| Mermaid | ¿Cómo se dibujan flujos y arquitecturas en texto? | [02](02-sop-markdown-mermaid.md) |
| Informes | ¿Cómo se reporta un período o un incidente? | [03](03-informes-gestion-conocimiento.md) |
| Registro de cambios | ¿Qué cambió, cuándo y por qué? | [03](03-informes-gestion-conocimiento.md) |
| Base de conocimiento | ¿Cómo se reutiliza lo aprendido? | [03](03-informes-gestion-conocimiento.md) |
| Comunicación | ¿Cómo se explica a técnicos y a jefaturas? | [03](03-informes-gestion-conocimiento.md) |
| Práctica integral | ¿Cómo se documenta un entorno completo? | [LABORATORIO.md](LABORATORIO.md) |

## Herramientas y licenciamiento

| Herramienta | Uso | Licenciamiento / nota |
|---|---|---|
| Visual Studio Code | Editor de Markdown y código | Microsoft, uso gratuito; código fuente MIT |
| Git | Control de versiones | GPLv2 |
| GitHub / GitLab | Repositorios y revisión | Planes gratuitos y comerciales |
| draw.io / diagrams.net | Diagramas gráficos | Apache 2.0 |
| Mermaid | Diagramas como texto | MIT |
| markdownlint-cli2 | Validación de estilo Markdown | MIT |
| MkDocs | Publicación de documentación | BSD |
| Docusaurus | Portal de documentación | MIT |
| Pandoc | Conversión entre formatos | GPL |
| KeePass | Bóveda local de contraseñas | GPLv2 |
| Bitwarden | Bóveda de contraseñas | Cliente de código abierto; servicio con planes |
| Obsidian | Notas y conocimiento personal | Gratis para uso personal; licencia comercial según caso |
| BookStack | Wiki autohospedada | MIT |
| Confluence | Documentación colaborativa | Licencia comercial |
| GLPI | Inventario y mesa de ayuda | GPL |

Antes de instalar una herramienta, verifique la licencia vigente, el costo, la política de la empresa y el tratamiento de datos. No suba información confidencial a servicios gratuitos sin autorización.

## Conceptos fundamentales

- **Documentación operativa**: instrucciones y registros necesarios para operar el servicio.
- **Inventario**: lista controlada de activos con atributos que permiten identificarlos y administrarlos.
- **CMDB**: base de datos de gestión de configuración; relaciona activos y servicios.
- **IPAM**: gestión del direccionamiento IP, reservas y asignaciones.
- **Diagrama lógico**: muestra redes, segmentos y flujos sin depender de la ubicación física.
- **Diagrama físico**: muestra equipos, puertos y ubicación.
- **SOP**: procedimiento documentado, con pasos, responsables, verificación y reversión.
- **Manual de usuario**: guía orientada a la tarea del usuario final.
- **Manual técnico**: guía de operación, configuración y diagnóstico para TI.
- **Runbook**: guía operativa para una tarea o incidente concreto.
- **Registro de cambios (RFC)**: solicitud y autorización de un cambio.
- **Base de conocimiento (KB)**: artículos reutilizables que resuelven problemas o explican procesos.
- **Secreto**: contraseña, token, clave o certificado que debe protegerse.
- **Markdown**: formato de texto ligero que se convierte en HTML.
- **Mermaid**: lenguaje de diagramas en texto.
- **Control de versiones**: historial de cambios con autor, fecha y motivo.
- **Front matter**: metadatos al inicio de un documento.
- **Documentación como código**: documentación versionada junto con scripts y configuraciones.

## Arquitectura de referencia

```mermaid
flowchart LR
  FUENTES[Fuentes<br/>inventario, tickets, monitoreo] --> REPO[Repositorio Git<br/>Markdown + Mermaid]
  REPO --> REV[Revisión por pares]
  REV --> PUB[Publicación<br/>wiki o portal]
  PUB --> TEC[Técnicos]
  PUB --> USR[Usuarios]
  PUB --> JEF[Jefaturas]
  BOVEDA[Bóveda de secretos] -. referencia, no contenido .-> REPO
  TICKETS[Sistema de tickets] --> KB[Base de conocimiento]
  KB --> REPO
  MONITOREO[Monitoreo] --> REPO
```

La documentación debe tener una fuente de verdad. Si el inventario vive en tres hojas distintas y el diagrama en una presentación de hace dos años, el equipo no sabrá cuál creer. El repositorio centraliza el texto; la bóveda guarda los secretos; el sistema de tickets aporta evidencia; el monitoreo confirma el estado real.

## Procedimientos clave

| Procedimiento | Resultado | Dónde se desarrolla |
|---|---|---|
| Crear inventario | Activos identificados y conciliados | [Lección 01](01-documentacion-diagramas-inventarios.md#procedimiento-construir-un-inventario) |
| Documentar una IP | Asignación y propietario claros | [Lección 01](01-documentacion-diagramas-inventarios.md#procedimiento-gestionar-el-direccionamiento-ip) |
| Dibujar la red | Diagrama lógico y físico coherente | [Lección 01](01-documentacion-diagramas-inventarios.md#procedimiento-dibujar-un-diagrama-de-red) |
| Escribir un SOP | Procedimiento reproducible y aprobado | [Lección 02](02-sop-markdown-mermaid.md#procedimiento-redactar-un-sop) |
| Versionar un documento | Historial y revisión trazables | [Lección 02](02-sop-markdown-mermaid.md#procedimiento-versionar-documentación-con-git) |
| Redactar un informe | Decisión informada por la jefatura | [Lección 03](03-informes-gestion-conocimiento.md#procedimiento-redactar-un-informe-mensual) |
| Publicar conocimiento | Artículo reutilizable en la KB | [Lección 03](03-informes-gestion-conocimiento.md#procedimiento-convertir-un-ticket-en-artículo) |

## Escenarios empresariales

**Caso 1: se duplica una IP.** Un equipo nuevo recibe 192.168.10.50, que ya pertenece a la impresora del área contable. El inventario y el IPAM deben mostrar la reserva y el conflicto antes de asignar. La solución incluye reserva DHCP, actualización del registro y revisión de la tabla.

**Caso 2: renuncia el administrador de red.** Nadie sabe por qué el switch tiene una VLAN 99 ni quién usa el trunk. La documentación de configuración, el diagrama y el registro de cambios permiten reconstruir el diseño y validar el acceso.

**Caso 3: auditoría de licencias.** La empresa necesita demostrar que las licencias de Microsoft 365 y del software contable están asignadas y vigentes. El inventario debe relacionar contrato, cantidad, usuario y fecha de renovación.

**Caso 4: incidente repetido.** La VPN falla cada vez que se reinicia el firewall. El artículo de la KB describe el síntoma, la causa y el procedimiento, y evita que el equipo investigue desde cero.

**Caso 5: jefatura pide un resumen.** La gerencia quiere saber por qué aumentaron los tickets. Un informe con datos del período, causas y acciones propuestas permite decidir, en lugar de presentar una lista interminable de tickets.

**Caso 6: cambio de contraseña de servicio.** Alguien guarda la nueva clave en un archivo de texto dentro del repositorio. El procedimiento correcto es registrar la referencia en la bóveda y actualizar la documentación sin incluir el secreto.

## Diagnóstico y solución de problemas de documentación

| Síntoma | Causa probable | Acción |
|---|---|---|
| El documento está desactualizado | No tiene dueño ni revisión | Asignar responsable y fecha de revisión. |
| Hay enlaces rotos | Archivos movidos o renombrados | Verificar enlaces en cada cambio. |
| El diagrama no coincide con la red | Cambios sin actualización | Revisar el diagrama en cada cambio de infraestructura. |
| Nadie encuentra el documento | Búsqueda deficiente o títulos ambiguos | Mejorar nombres, etiquetas e índice. |
| El SOP no se puede seguir | Pasos ambiguos o faltantes | Probarlo con otra persona y corregir. |
| Hay secretos en el repositorio | Falta de política y formación | Rotar credenciales, limpiar historial y usar bóveda. |
| El informe no se lee | Demasiado detalle o falta de conclusión | Reestructurar con resumen ejecutivo y acciones. |
| La KB repite artículos | Sin revisión ni búsqueda previa | Consolidar y enlazar desde el ticket. |

## Errores frecuentes

- Documentar una sola vez y no asignar mantenimiento.
- Copiar el diagrama de una presentación sin validar direcciones y equipos.
- Guardar contraseñas en Markdown, Excel o capturas de pantalla.
- Escribir procedimientos con "hacer lo necesario" en lugar de pasos verificables.
- Mezclar información de producción con datos de laboratorio.
- Publicar documentos sin fecha, autor ni versión.
- Usar herramientas distintas para el mismo inventario.
- Crear una KB que nadie enlaza desde el ticket.
- Redactar informes para impresionar y no para decidir.
- Versionar archivos como `informe-final-v2-ahora-si.docx`.

## Seguridad y consideraciones profesionales

La documentación puede ser tan sensible como los sistemas que describe. Un diagrama con direcciones internas, un inventario con nombres de usuarios o un procedimiento con rutas de administración facilitan un ataque si se filtran. Aplique clasificación de la información, control de acceso y mínimo privilegio.

Nunca incluya contraseñas, tokens, claves privadas ni cadenas de conexión en el repositorio. Use una bóveda de secretos, registre solo la referencia y rote las credenciales si sospecha exposición. Revise el historial de Git: borrar un archivo no elimina el secreto de los commits anteriores.

Los datos personales deben tratarse según la Ley N.º 29733 y las políticas internas. Minimice la información, anonimice ejemplos y limite la distribución. Los informes de incidentes no deben exponer conversaciones, documentos de clientes ni datos de salud.

La documentación de proveedores y contratos puede estar sujeta a confidencialidad. Comparta solo lo necesario y respete los acuerdos firmados.

## Documentación que debe producir el estudiante

- Inventario de activos del laboratorio con campos completos.
- Tabla de direccionamiento IP y reservas.
- Diagrama lógico de red en Mermaid.
- Diagrama de flujo de un proceso de soporte.
- SOP de una tarea frecuente, probado por otra persona.
- Manual breve para usuario final.
- Informe mensual de mantenimiento con métricas verificables.
- Registro de cambios de un entorno de laboratorio.
- Política de manejo de secretos y evidencia de bóveda.
- Repositorio Git con historial y revisión.

## Glosario

| Término | Definición |
|---|---|
| Activo | Elemento con valor para la organización: equipo, software, dato o servicio. |
| CMDB | Base de datos de gestión de configuración. |
| IPAM | Gestión del direccionamiento IP. |
| Inventario | Registro controlado de activos y sus atributos. |
| Diagrama lógico | Representación de redes y flujos independiente de la ubicación física. |
| Diagrama físico | Representación de equipos, puertos y ubicación. |
| SOP | Procedimiento operativo estándar. |
| Runbook | Guía de operación para una tarea o incidente. |
| KB | Base de conocimiento. |
| RFC | Solicitud de cambio. |
| Front matter | Metadatos al inicio de un documento. |
| Markdown | Lenguaje de marcado ligero. |
| Mermaid | Herramienta de diagramas en texto. |
| Git | Sistema de control de versiones distribuido. |
| Commit | Registro de un cambio en Git. |
| Branch | Línea de trabajo separada en Git. |
| Pull request | Solicitud de revisión e integración de cambios. |
| Secreto | Credencial o clave que debe protegerse. |
| Bóveda | Almacén cifrado de secretos. |
| Redacción | Eliminación o enmascaramiento de datos sensibles. |
| Trazabilidad | Capacidad de reconstruir quién hizo qué y cuándo. |
| Continuidad | Capacidad de mantener o recuperar el servicio. |
| Audiencia | Personas a las que está dirigido un documento. |

## Referencias oficiales

- [Git Documentation](https://git-scm.com/doc) — Documentación oficial. Consultado: 2026-12-11.
- [Pro Git Book](https://git-scm.com/book/es/v2) — Documentación oficial. Consultado: 2026-12-11.
- [CommonMark Specification](https://spec.commonmark.org/) — Documentación oficial. Consultado: 2026-12-11.
- [Mermaid Documentation](https://mermaid.js.org/intro/) — Documentación oficial. Consultado: 2026-12-11.
- [markdownlint](https://github.com/DavidAnson/markdownlint) — Documentación oficial. Consultado: 2026-12-11.
- [NIST SP 800-128: Guide for Security-Focused Configuration Management](https://csrc.nist.gov/pubs/sp/800/128/final) — Documentación oficial. Consultado: 2026-12-11.
- [NIST SP 800-53 Rev. 5](https://csrc.nist.gov/pubs/sp/800/53/r5/final) — Documentación oficial. Consultado: 2026-12-11.
- [ISO/IEC 27001](https://www.iso.org/standard/27001) — Documentación oficial. Consultado: 2026-12-11.
- [KeePass Help](https://keepass.info/help/base/) — Documentación oficial. Consultado: 2026-12-11.
- [Diátaxis Documentation Framework](https://diataxis.fr/) — Marco de documentación. Consultado: 2026-12-11.
- [Microsoft Writing Style Guide](https://learn.microsoft.com/en-us/style-guide/welcome/) — Documentación oficial. Consultado: 2026-12-11.
- [Autoridad Nacional de Protección de Datos Personales](https://www.gob.pe/anpd) — Entidad oficial. Consultado: 2026-12-11.

## Módulos relacionados

- [ITIL y mesa de ayuda](../16-itil-mesa-ayuda/README.md): incidencias, cambios, SLA y base de conocimiento.
- [Inventario de activos](../17-inventario-activos/README.md): control de equipos y ciclo de vida.
- [Monitoreo de infraestructura](../18-monitoreo-infraestructura/README.md): datos para informes y capacidad.
- [Telefonía y colaboración](../19-telefonia-colaboracion/README.md): documentación de extensiones y salas.
- [Entorno laboral](../21-entorno-laboral/README.md): comunicación profesional y reportes a jefaturas.
