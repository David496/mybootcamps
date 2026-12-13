# Módulo 01 — Fundamentos de TI y soporte técnico

Este módulo presenta el área de TI como una función empresarial organizada, no como un conjunto aislado de personas que "arreglan computadoras". Explica qué hace cada rol, cómo se recibe y resuelve una incidencia, qué servicios sostienen la operación y qué responsabilidades éticas acompañan al acceso privilegiado.

## 1. Introducción

En **Andes Soluciones S.A.C.**, una empresa de servicios con sede principal en Lima, sede secundaria en Arequipa, 80 usuarios y dominio `andes.local`, el área de TI mantiene la red `192.168.10.0/24` y `192.168.20.0/24`, los servidores de dominio, archivos, ERP y respaldo, además de las estaciones de trabajo. Cada minuto de indisponibilidad afecta ventas, facturación o atención al cliente.

El soporte técnico es la cara visible de esa función. Un técnico no solo restablece un servicio: clasifica el impacto, comunica con honestidad, protege la información y deja evidencia para que el próximo caso se resuelva mejor. Este módulo entrega el marco conceptual y operativo para actuar con criterio desde el primer día.

## 2. Objetivos de aprendizaje

Al finalizar el módulo, el estudiante será capaz de:

- Describir las funciones de un área de TI y las responsabilidades de sus roles principales.
- Diferenciar soporte técnico, asistencia de TI, administración de sistemas, infraestructura y desarrollo.
- Clasificar una solicitud como incidente, requerimiento o problema y asignar prioridad con criterios de impacto y urgencia.
- Explicar los niveles de soporte L1, L2 y L3, sus límites y sus criterios de escalamiento.
- Recorrer el ciclo de vida completo de una incidencia, desde el registro hasta el cierre y la retroalimentación.
- Identificar servicios críticos, métricas de disponibilidad y conceptos de continuidad como RTO, RPO, MTTR y MTBF.
- Aplicar principios de mínimo privilegio, confidencialidad y comunicación profesional con usuarios y áreas de negocio.
- Documentar una atención de mesa de ayuda con evidencia verificable y lenguaje comprensible.

## 3. Conocimientos previos

- Uso cotidiano de Windows 10 u 11: explorador de archivos, panel de control, configuración y símbolo del sistema.
- Navegación web y manejo de correo electrónico.
- Conceptos elementales de red: dirección IP, máscara, puerta de enlace y DNS.
- Lectura de tablas y elaboración de documentos en un procesador de texto.
- No se requiere experiencia laboral previa ni conocimiento de servidores.

## 4. Alcance y límites

El módulo cubre el marco organizacional y de servicio: roles, niveles, ciclo de incidencias, servicios críticos, continuidad, ética y comunicación. Incluye ejemplos y comandos de consulta en Windows y Active Directory, pero no enseña aún la implementación profunda de Active Directory, redes, virtualización ni seguridad ofensiva.

Quedan fuera del alcance:

- Diseño e implementación de infraestructura de red y servidores.
- Desarrollo de aplicaciones y administración de bases de datos.
- Procedimientos de recuperación ante desastres a gran escala.
- Investigación forense y respuesta a incidentes de ciberseguridad.
- Negociación de contratos, presupuestos y licenciamiento corporativo.

Los comandos que requieren permisos de administrador se identifican como tales. Ningún procedimiento de este módulo debe ejecutarse en producción sin autorización y sin una ventana de cambio aprobada.

## 5. Índice de lecciones

| Lección | Tema central | Archivo |
|---|---|---|
| 1 | Área de TI, organización y roles | [01-area-ti-y-roles.md](01-area-ti-y-roles.md) |
| 2 | Soporte L1/L2/L3 y ciclo de incidencias | [02-soporte-n1-n2-n3-y-ciclo-incidencias.md](02-soporte-n1-n2-n3-y-ciclo-incidencias.md) |
| 3 | Servicios críticos, continuidad y ética | [03-servicios-criticos-continuidad-etica.md](03-servicios-criticos-continuidad-etica.md) |
| Laboratorio | Mesa de ayuda simulada en Andes Soluciones | [LABORATORIO.md](LABORATORIO.md) |

## 6. Mapa de contenidos

| Tema | Qué se aprende | Lección |
|---|---|---|
| Función de TI | Objetivos, clientes internos y valor del servicio | 1 |
| Organización | Estructura centralizada, descentralizada e híbrida | 1 |
| Roles | Soporte, asistencia, administración, infraestructura y desarrollo | 1 |
| Niveles de soporte | Alcance, autonomía y escalamiento L1/L2/L3 | 2 |
| Ciclo de incidencias | Registro, clasificación, diagnóstico, resolución y cierre | 2 |
| Prioridad y SLA | Matriz impacto-urgencia y acuerdos de servicio | 2 |
| Servicios críticos | Catálogo, dependencias y mapas de servicio | 3 |
| Continuidad | Disponibilidad, RTO, RPO, respaldo y pruebas | 3 |
| Ética | Confidencialidad, mínimo privilegio y conflicto de interés | 3 |
| Comunicación | Lenguaje claro, manejo de expectativas y escalamiento | 3 |

## 7. Herramientas utilizadas y licenciamiento

| Herramienta | Uso en el módulo | Licenciamiento |
|---|---|---|
| Windows 11 Pro 24H2 | Equipo de usuario y comandos de diagnóstico | Licencia comercial de Microsoft |
| Windows Server 2022/2025 | Servicios de dominio, DNS y DHCP en ejemplos | Licencia comercial o evaluación |
| PowerShell 7 y Windows PowerShell 5.1 | Consultas de inventario y estado | MIT / componente de Windows |
| Active Directory Users and Computers | Administración de cuentas en ejemplos | Incluido con Windows Server |
| GLPI | Registro de tickets y base de conocimiento | GPLv3 |
| Microsoft 365 | Correo, calendario y colaboración | Suscripción por usuario |
| Mermaid | Diagramas en Markdown | MIT |
| Navegador web | Consulta de documentación oficial | Según navegador |

Las versiones deben confirmarse en el entorno real. Una evaluación de Windows Server no debe usarse en producción sin la licencia correspondiente.

## 8. Resumen de conceptos fundamentales

- **TI** es una función de negocio que entrega servicios medibles a usuarios y procesos.
- Un **servicio** es una capacidad entregada con un nivel acordado, no solo un equipo encendido.
- Un **incidente** interrumpe o degrada un servicio; un **requerimiento** solicita algo nuevo; un **problema** es la causa raíz de uno o más incidentes.
- **L1** resuelve casos conocidos y de bajo riesgo; **L2** diagnostica y aplica soluciones técnicas; **L3** diseña, corrige defectos y atiende infraestructura especializada.
- La **prioridad** combina impacto y urgencia; no debe confundirse con el orden de llegada.
- **SLA** es el acuerdo de nivel de servicio; **OLA** es el acuerdo interno entre equipos de TI.
- La **disponibilidad** se mide como tiempo operativo dividido entre tiempo total del período.
- **RTO** es el tiempo objetivo de recuperación; **RPO** es la cantidad máxima de datos que se acepta perder.
- **MTTR** mide el tiempo medio de reparación; **MTBF** mide el tiempo medio entre fallas.
- El **mínimo privilegio** limita el acceso a lo estrictamente necesario para la función.
- La **confidencialidad** obliga a no revelar datos de usuarios, credenciales ni incidentes fuera del canal autorizado.
- La **documentación** convierte una solución individual en conocimiento reutilizable.

## 9. Arquitectura o mapa conceptual

```mermaid
flowchart TD
  U[Usuario o área de negocio] --> SD[Mesa de ayuda]
  SD --> CL[Clasificación y prioridad]
  CL --> L1[Soporte L1]
  L1 -->|Resuelto| C[Cierre y encuesta]
  L1 -->|Requiere especialidad| L2[Soporte L2]
  L2 -->|Resuelto| C
  L2 -->|Causa raíz o cambio mayor| L3[Infraestructura / L3]
  L3 --> C
  C --> KB[(Base de conocimiento)]
  KB --> L1
  SD --> SLA[Acuerdos de servicio]
  L3 --> CAM[Gestión de cambios]
```

El diagrama muestra una mesa de ayuda como punto único de contacto, con escalamiento progresivo y retroalimentación hacia la base de conocimiento. La gestión de cambios aparece porque una solución permanente puede requerir modificar infraestructura, no solo reiniciar un servicio.

## 10. Procedimientos clave

| Procedimiento | Resultado esperado | Lección |
|---|---|---|
| Recibir y registrar una solicitud | Ticket con usuario, equipo, descripción, impacto y evidencia | 2 |
| Clasificar y priorizar | Categoría y prioridad consistentes con la matriz | 2 |
| Diagnosticar en L1 | Hipótesis verificada con preguntas y comandos de solo lectura | 2 |
| Escalar a L2 o L3 | Traspaso con contexto, pruebas realizadas y resultados | 2 |
| Ejecutar un cambio controlado | Autorización, ventana, plan de reversión y verificación | 3 |
| Cerrar un ticket | Confirmación del usuario, causa, solución y artículo de conocimiento | 2 |
| Revisar servicios críticos | Catálogo actualizado y dependencias identificadas | 3 |
| Comunicar una indisponibilidad | Mensaje claro, canal oficial, frecuencia y próximo aviso | 3 |

Cada procedimiento se desarrolla con pasos, comandos y criterios de verificación en las lecciones enlazadas.

## 11. Escenarios empresariales que cubre

- Un trabajador no puede iniciar sesión porque su cuenta está bloqueada.
- Un equipo no obtiene dirección IP en la red de Lima.
- Un usuario perdió acceso a una carpeta compartida después de un cambio de área.
- Una impresora de red dejó de responder para un equipo y para el resto del piso.
- Outlook no recibe correos y el usuario reporta demora en la atención.
- Un equipo presenta lentitud al abrir el ERP.
- Un servidor de archivos no responde y varias áreas quedan sin acceso.
- Una cuenta de dominio está bloqueada por intentos fallidos repetidos.
- Un usuario necesita acceso a Teams para una reunión con un cliente.
- Se prepara una computadora para un nuevo empleado.
- Se detecta comportamiento sospechoso en un endpoint.
- Se recupera información desde un respaldo después de un borrado accidental.

Cada caso se analiza con síntomas, preguntas de diagnóstico, hipótesis, comprobaciones, solución, verificación y documentación.

## 12. Diagnóstico y solución de problemas

El enfoque del módulo es ordenado y verificable:

1. **Definir el síntoma** con hechos observables, no con interpretaciones.
2. **Delimitar el alcance**: un usuario, un equipo, un piso, una sede o toda la empresa.
3. **Formular hipótesis** de causa probable y ordenarlas por probabilidad y bajo riesgo.
4. **Comprobar** con la prueba menos invasiva posible.
5. **Resolver** solo cuando se tiene autorización y un plan de reversión.
6. **Verificar** con el usuario y con una prueba objetiva.
7. **Documentar** causa, solución, evidencias y prevención.

Un error frecuente es reiniciar servidores o cambiar configuraciones antes de confirmar el alcance. Otro es cerrar el ticket cuando el síntoma desaparece, sin comprobar la causa ni la experiencia del usuario.

## 13. Errores frecuentes

- Confundir "el equipo funciona" con "el servicio está disponible".
- Atender por orden de llegada sin evaluar impacto real en el negocio.
- Escalar sin adjuntar pruebas, obligando al siguiente nivel a repetir el diagnóstico.
- Usar la cuenta de administrador para tareas cotidianas.
- Compartir credenciales por chat, correo o documentación.
- Prometer plazos sin consultar el SLA ni la disponibilidad del especialista.
- Cerrar tickets sin confirmación del usuario.
- Ocultar errores por temor a reproches, impidiendo la mejora.
- Copiar comandos de internet sin entender su efecto.
- Ejecutar cambios en producción sin ventana ni reversión.

## 14. Seguridad y consideraciones profesionales

Todo acceso debe seguir el principio de mínimo privilegio. Un técnico de soporte no necesita ser administrador de dominio para restablecer una contraseña, y un asistente de TI no debe acceder a datos de nómina sin autorización.

Reglas mínimas:

- Nunca solicitar la contraseña del usuario; usar el restablecimiento o el desbloqueo controlado.
- No registrar contraseñas, tokens ni datos personales sensibles en el ticket.
- Verificar la identidad del solicitante antes de cambiar credenciales o accesos.
- Usar cuentas nominativas y elevar privilegios solo durante la tarea.
- Cerrar sesión y bloquear el equipo al alejarse.
- No conectar dispositivos desconocidos ni ejecutar software sin licencia.
- Reportar de inmediato sospechas de fraude, pérdida de datos o acceso no autorizado.
- Tratar la información del usuario como confidencial, incluso después de finalizar la relación laboral.

## 15. Documentación que debe producir el estudiante

- Un catálogo de roles y responsabilidades del área de TI de Andes Soluciones.
- Un diagrama de escalamiento L1/L2/L3 con criterios de activación.
- Una matriz de prioridad basada en impacto y urgencia.
- Un registro de tickets de laboratorio con estados y tiempos.
- Un informe de incidente con causa, solución y prevención.
- Un artículo de base de conocimiento para una solución repetible.
- Una lista de verificación de seguridad y ética para atención de usuarios.

## 16. Glosario del módulo

| Término | Definición |
|---|---|
| **Active Directory** | Servicio de directorio de Microsoft para autenticar usuarios y administrar recursos de dominio. |
| **DNS** | Domain Name System; traduce nombres como `srv-dc01.andes.local` a direcciones IP. |
| **DHCP** | Protocolo que asigna direcciones IP y parámetros de red a los equipos. |
| **Incidente** | Interrupción o degradación no planificada de un servicio. |
| **Requerimiento** | Solicitud de un servicio nuevo o de un cambio estándar. |
| **Problema** | Causa raíz desconocida de uno o más incidentes. |
| **SLA** | Acuerdo documentado sobre nivel de servicio, tiempos y responsabilidades. |
| **OLA** | Acuerdo interno entre equipos de TI que contribuye al SLA. |
| **L1, L2, L3** | Niveles de soporte con alcance y especialización crecientes. |
| **Mesa de ayuda** | Punto único de contacto para registrar, atender y escalar solicitudes. |
| **Prioridad** | Clasificación que combina impacto y urgencia para ordenar la atención. |
| **Escalamiento** | Transferencia de un caso a un nivel con mayor especialidad o autoridad. |
| **RTO** | Recovery Time Objective; tiempo máximo aceptable para restaurar un servicio. |
| **RPO** | Recovery Point Objective; pérdida máxima aceptable de datos medida en tiempo. |
| **MTTR** | Mean Time To Repair; tiempo medio para restablecer un servicio. |
| **MTBF** | Mean Time Between Failures; tiempo medio entre fallas. |
| **Disponibilidad** | Proporción del tiempo en que un servicio está operativo según lo acordado. |
| **Mínimo privilegio** | Principio de otorgar solo los permisos necesarios para una función. |
| **Confidencialidad** | Deber de proteger la información contra divulgación no autorizada. |

## 17. Referencias oficiales

- [ITIL 4 Foundation](https://www.peoplecert.org/browse-certifications/it-governance-and-service-management/ITIL-1/itil-4-foundation) — PeopleCert, marco de gestión de servicios. Consultado: 2026-12-11.
- [ISO/IEC 20000-1:2018](https://www.iso.org/standard/70636.html) — ISO, requisitos de sistemas de gestión de servicios de TI. Consultado: 2026-12-11.
- [NIST SP 800-53 Rev. 5](https://csrc.nist.gov/pubs/sp/800/53/r5/upd1/final) — NIST, controles de seguridad y privacidad. Consultado: 2026-12-11.
- [Active Directory Domain Services overview](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/get-started/virtual-dc/active-directory-domain-services-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [DHCP overview](https://learn.microsoft.com/en-us/windows-server/networking/technologies/dhcp/dhcp-top) — Microsoft Learn. Consultado: 2026-12-11.
- [DNS overview](https://learn.microsoft.com/en-us/windows-server/networking/dns/dns-top) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-ADUser](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-aduser) — Microsoft Learn. Consultado: 2026-12-11.
- [Unlock-ADAccount](https://learn.microsoft.com/en-us/powershell/module/activedirectory/unlock-adaccount) — Microsoft Learn. Consultado: 2026-12-11.
- [Test-NetConnection](https://learn.microsoft.com/en-us/powershell/module/nettcpip/test-netconnection) — Microsoft Learn. Consultado: 2026-12-11.
- [Resolve-DnsName](https://learn.microsoft.com/en-us/powershell/module/dnsclient/resolve-dnsname) — Microsoft Learn. Consultado: 2026-12-11.
- [Microsoft 365 service health](https://learn.microsoft.com/en-us/microsoft-365/enterprise/view-service-health) — Microsoft Learn. Consultado: 2026-12-11.
- [NIST Cybersecurity Framework](https://www.nist.gov/cyberframework) — NIST. Consultado: 2026-12-11.

## 18. Enlaces a módulos relacionados

- [Módulo 02 — Hardware y mantenimiento](../02-hardware-mantenimiento/README.md): complementa los fundamentos con arquitectura, diagnóstico y mantenimiento del equipo.
- Módulo 03 — Sistemas operativos: instalación, configuración y administración de Windows y Linux.
- Módulo 04 — Redes: direccionamiento IP, DNS, DHCP, switching y troubleshooting.
- Módulo 05 — Directorio activo y servidores: usuarios, grupos, políticas y servicios.
- Módulo 06 — Seguridad: controles, respuesta a incidentes y protección de datos.
- Módulo 07 — Mesa de ayuda y ITIL: operación real de tickets, SLA y mejora continua.

Los módulos posteriores se incorporan al repositorio a medida que se publican; este README se actualizará con sus enlaces relativos cuando estén disponibles.

## 19. Criterio de avance

El estudiante puede continuar al siguiente módulo cuando:

- Explica con sus palabras la diferencia entre incidente, requerimiento y problema.
- Justifica una prioridad usando impacto y urgencia, no la antigüedad del ticket.
- Identifica qué casos puede resolver L1 y cuáles debe escalar.
- Reconoce los servicios críticos de Andes Soluciones y sus dependencias.
- Aplica mínimo privilegio y confidencialidad en un caso concreto.
- Produce documentación comprensible para un usuario y útil para otro técnico.
