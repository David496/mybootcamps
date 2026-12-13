# Módulo 16 — ITIL, ITSM y mesa de ayuda

Este módulo explica cómo se organiza una mesa de ayuda profesional: qué servicios ofrece TI, cómo se reciben y clasifican los tickets, cómo se priorizan, cómo se escalan, cómo se comunican los incidentes y cómo se mide la calidad con SLA y KPI. Se apoya en ITIL 4 como marco de buenas prácticas y en herramientas reales de ticketing.

## 1. Introducción

En Andes Soluciones S.A.C. la mesa de ayuda recibe solicitudes por teléfono, correo, chat y portal. Sin un proceso común, cada técnico atiende a su manera: unos responden primero al usuario que más insiste, otros cierran el ticket sin confirmar la solución y nadie sabe cuántos casos están pendientes. El resultado es un usuario frustrado, un equipo saturado y una jefatura sin datos para decidir.

ITSM (IT Service Management, gestión de servicios de TI) aporta el marco para que el soporte sea un servicio medible y no una suma de esfuerzos individuales. ITIL 4 aporta prácticas, vocabulario y un modelo de creación de valor. La mesa de ayuda aporta el punto de contacto. Las herramientas de ticketing aportan el registro, el flujo y la evidencia.

Este módulo no convierte al estudiante en auditor de procesos. Lo prepara para trabajar en una mesa de ayuda real: recibir un caso, clasificarlo bien, priorizarlo con criterios, comunicar lo que corresponde, escalar a tiempo, cerrar con evidencia y dejar conocimiento reutilizable.

## 2. Objetivos de aprendizaje

Al finalizar, el estudiante será capaz de:

1. Explicar qué es un servicio de TI y qué diferencia a ITSM de la administración de infraestructura.
2. Distinguir mesa de ayuda, Service Desk y Help Desk en el contexto de una organización.
3. Describir los componentes de ITIL 4: principios, dimensiones, cadena de valor y prácticas.
4. Construir un catálogo de servicios con descripción, propietario, SLA y procedimiento de solicitud.
5. Clasificar incidentes, solicitudes, problemas y cambios sin confundirlos.
6. Priorizar con una matriz de impacto y urgencia.
7. Definir SLA, OLA y contratos de respaldo, y calcular su cumplimiento.
8. Calcular MTTR, MTTA, FCR, backlog, reapertura y satisfacción.
9. Ejecutar un flujo de incidente y un flujo de cambio con puntos de aprobación y reversión.
10. Redactar comunicaciones de incidente, notas de ticket y artículos de base de conocimiento.
11. Comparar GLPI, Jira Service Management, ServiceNow, Zammad y Freshservice según necesidades y licenciamiento.
12. Atender al usuario con expectativas claras, lenguaje comprensible y registro verificable.

## 3. Conocimientos previos

- Fundamentos de soporte técnico y diagnóstico de incidentes.
- Windows, redes, Active Directory y Microsoft 365 a nivel de usuario.
- Lectura de tablas y gráficos simples.
- Uso de correo, chat y navegador.
- Nociones de Excel o LibreOffice Calc.
- Haber completado el módulo 01 y el módulo 05, o tener experiencia equivalente.
- No se requiere experiencia previa con ITIL ni con una herramienta de ticketing.

## 4. Alcance y límites

Incluye:

- Fundamentos de ITSM y ITIL 4.
- Procesos de incidente, solicitud, problema y cambio.
- Catálogo de servicios, SLA, priorización, escalamiento y cierre.
- Indicadores de mesa de ayuda y comunicación con el usuario.
- Comparativa de herramientas y criterios de selección.
- Laboratorio con catálogo, tickets, KPI y base de conocimiento.

No incluye:

- Certificación oficial ITIL 4 ni su examen.
- Implantación completa de ServiceNow, Jira o GLPI en producción.
- Diseño de arquitectura empresarial, TOGAF o gestión de portafolio avanzada.
- Gestión financiera de TI, chargeback o presupuestos.
- Desarrollo de plugins o integraciones a medida.
- Asesoría legal sobre protección de datos; cada organización debe validar su cumplimiento.

## 5. Índice de lecciones

| Lección | Contenido | Archivo |
|---|---|---|
| 01 | ITSM, ITIL 4, servicios, Service Desk, catálogo y prácticas | [01-itsm-itil4-servicios.md](01-itsm-itil4-servicios.md) |
| 02 | Incidentes, solicitudes, problemas, cambios, SLA, KPI, priorización y escalamiento | [02-incidentes-solicitudes-problemas-cambios-sla.md](02-incidentes-solicitudes-problemas-cambios-sla.md) |
| 03 | Ticketing, GLPI, Jira SM, ServiceNow, Zammad, Freshservice, atención y comunicación | [03-herramientas-ticketing-buenas-practicas.md](03-herramientas-ticketing-buenas-practicas.md) |
| Lab | Catálogo, SLA, tickets, KPI, flujos Mermaid y base de conocimiento | [LABORATORIO.md](LABORATORIO.md) |

## 6. Mapa de contenidos

| Tema | Qué se aprende | Dónde se usa |
|---|---|---|
| Servicio | Valor, utilidad, garantía y experiencia | Catálogo y conversaciones con el usuario |
| ITSM | Gestión de servicios como sistema | Operación diaria |
| ITIL 4 | Principios, dimensiones, cadena de valor y prácticas | Diseño y mejora del proceso |
| Service Desk | Punto único de contacto y captura de demanda | Recepción de tickets |
| Catálogo | Servicios, ofertas, propietarios y SLAs | Portal y solicitudes |
| Incidente | Restauración del servicio | Mesa de ayuda y guardias |
| Solicitud | Entrega de un servicio predefinido | Onboarding, accesos, equipos |
| Problema | Causa raíz y errores conocidos | Mejora y prevención |
| Cambio | Modificación controlada con riesgo evaluado | Producción e infraestructura |
| SLA | Compromiso de nivel de servicio | Contratos y reportes |
| KPI | Medición de calidad y capacidad | Gestión y mejora |
| Ticketing | Registro, flujo y evidencia | Herramienta diaria |
| Conocimiento | Reutilización de soluciones | Autoservicio y formación |
| Comunicación | Expectativas y transparencia | Incidentes y cierres |

## 7. Herramientas y licenciamiento

| Herramienta | Modelo | Licenciamiento | Cuándo considerarla |
|---|---|---|---|
| GLPI | Código abierto, autohospedado o nube | GPLv3; soporte y servicios de pago opcionales | Presupuesto limitado, control de datos, ITAM y mesa de ayuda |
| Jira Service Management | SaaS o Data Center | Propietario; plan gratuito hasta 3 agentes y planes por agente | Organizaciones que ya usan Jira y Confluence |
| ServiceNow | SaaS empresarial | Propietario; suscripción por paquetes y cotización | Empresas grandes con procesos complejos e integraciones |
| Zammad | Código abierto, autohospedado o nube | AGPLv3; planes de nube y soporte de pago | Mesa de ayuda multicanal con correo, chat y teléfono |
| Freshservice | SaaS | Propietario; planes por agente según módulos | Empresas que buscan SaaS rápido con ITAM y automatización |
| LibreOffice Calc | Local | MPL 2.0 | Laboratorio y cálculos de KPI |
| Mermaid | Markdown | MIT | Diagramas de flujo y arquitectura |

Las tarifas cambian con frecuencia y dependen del número de agentes, módulos, región y contrato. Antes de comprar se solicita cotización y se compara el costo total de implementación, migración, formación y soporte. La fecha de consulta de las referencias es 2026-12-11.

## 8. Conceptos fundamentales

- **Servicio**: medio para entregar valor al usuario sin que este asuma los costos y riesgos de la operación.
- **Utilidad**: el servicio hace lo que el usuario necesita. **Garantía**: lo hace de forma confiable, disponible, segura y con capacidad suficiente.
- **ITSM**: gestión de servicios de TI con procesos, personas, tecnología y proveedores.
- **ITIL 4**: marco de buenas prácticas, no una norma certificable de la organización.
- **Service Desk**: punto único de contacto entre usuarios y proveedor de servicios.
- **Incidente**: interrupción no planificada o reducción de la calidad de un servicio.
- **Solicitud**: pedido predefinido y habitual de un usuario, como un acceso o un equipo.
- **Problema**: causa real o potencial de uno o más incidentes.
- **Cambio**: adición, modificación o eliminación de algo que puede afectar servicios.
- **SLA**: acuerdo de nivel de servicio entre proveedor y cliente.
- **OLA**: acuerdo interno entre áreas del proveedor para sostener el SLA.
- **UC**: contrato con un proveedor externo que respalda el SLA.
- **KPI**: indicador clave de desempeño; debe tener fórmula, fuente y periodicidad.
- **MTTR**: tiempo medio de reparación o de resolución; la organización debe definir cuál usa.
- **CMDB**: base de datos de configuración con los elementos que sostienen los servicios.
- **CI**: configuration item, elemento de configuración inventariado y relacionado.
- **Base de conocimiento**: artículos verificados para resolver o diagnosticar casos.

## 9. Arquitectura y mapa conceptual

```mermaid
flowchart LR
    U[Usuarios de Andes Soluciones] --> C[Portal, correo, teléfono, chat]
    C --> SD[Service Desk]
    SD --> T[Ticket único]
    T --> CL[Clasificación y prioridad]
    CL --> L1[Soporte L1]
    L1 -->|Resuelto| V[Verificación con el usuario]
    L1 -->|Escalamiento| L2[Soporte L2]
    L2 -->|Especialista| L3[Infraestructura, aplicaciones, seguridad]
    L2 --> P[Problemas]
    L3 --> CH[Cambios]
    V --> KB[(Base de conocimiento)]
    P --> KB
    CH --> CMDB[(CMDB / activos)]
    V --> KPI[KPI y SLA]
    P --> KPI
    CH --> KPI
```

El ticket es la unidad de registro, pero no es el proceso completo. El valor aparece cuando el usuario confirma la solución y el conocimiento queda disponible para el siguiente caso.

## 10. Procedimientos clave

| Procedimiento | Resultado esperado | Lección |
|---|---|---|
| Definir un servicio del catálogo | Ficha con propietario, alcance, SLA y solicitud | 01 |
| Recibir y clasificar un ticket | Categoría, impacto, urgencia y prioridad | 02 |
| Atender un P1 | Sala de crisis, comunicación y restauración | 02 |
| Escalar a L2 o L3 | Evidencia, hipótesis y expectativa de tiempo | 02 |
| Registrar un problema | Causa, workaround y error conocido | 02 |
| Aprobar un cambio | Riesgo, ventana, reversión y responsable | 02 |
| Calcular KPI | MTTR, MTTA, SLA, FCR y backlog | 02 |
| Comparar herramientas | Matriz de requisitos y costo total | 03 |
| Comunicar un incidente | Mensaje claro con próximo update | 03 |
| Escribir un artículo de KB | Síntoma, causa, solución y verificación | 03 |

## 11. Escenarios empresariales que cubre

1. **Usuario no puede iniciar sesión**: cuenta bloqueada, contraseña vencida o problema de red; se clasifica como incidente y se prioriza según impacto.
2. **Outlook no recibe correos**: se verifica servicio, conectividad, buzón y reglas; puede ser incidente o problema si afecta a varios usuarios.
3. **Impresora de red no funciona**: incidente de baja prioridad si afecta a una persona, alto si bloquea facturación.
4. **Solicitud de acceso a Teams**: solicitud estándar con aprobación del jefe y registro en el catálogo.
5. **Preparación de equipo para nuevo empleado**: solicitud con checklist, activo asignado y fecha de entrega.
6. **Servidor caído**: incidente mayor, comunicación cada 30 minutos y sala de crisis.
7. **Fallo repetido de VPN**: problema con causa raíz y cambio correctivo.
8. **Actualización de servidor de archivos**: cambio normal con ventana, respaldo y reversión.
9. **Phishing reportado**: incidente de seguridad con escalamiento a seguridad y preservación de evidencia.
10. **Reporte mensual de mesa de ayuda**: KPI, SLA y plan de mejora.

## 12. Diagnóstico y solución de problemas del proceso

| Síntoma | Causa probable | Acción |
|---|---|---|
| Usuarios no usan el portal | Catálogo pobre o experiencia difícil | Simplificar formularios y comunicar beneficios |
| Tickets sin categoría | Formulario incompleto o falta de formación | Campos obligatorios y guía de clasificación |
| Prioridades infladas | Todos creen que su caso es urgente | Matriz aprobada y revisión de prioridad |
| SLA incumplido | Capacidad insuficiente o mal dimensionamiento | Analizar volumen, tiempos y cuellos de botella |
| Tickets reabiertos | Cierre sin confirmación | Verificación con el usuario y criterios de cierre |
| Conocimiento duplicado | Falta de búsqueda y revisión | Proceso de KB, propietario y revisión periódica |
| Cambios fallidos | Riesgo mal evaluado o sin reversión | Change enablement, plan de rollback y PIR |
| Herramienta lenta | Sobrecarga, mala configuración o integraciones | Revisar infraestructura, índices y automatizaciones |

## 13. Errores frecuentes

- Llamar “incidente” a toda solicitud y perder la distinción de flujo.
- Priorizar por quién grita más y no por impacto y urgencia.
- Cerrar un ticket porque el técnico cree que está resuelto, sin confirmar con el usuario.
- Usar el SLA como excusa para no comunicar.
- Crear un cambio de emergencia para evitar la aprobación normal.
- Documentar “se reinició el servicio” sin decir qué se verificó.
- Duplicar artículos de conocimiento en lugar de mejorar el existente.
- Medir solo cantidad de tickets y no calidad, reapertura o satisfacción.
- Comprar una herramienta antes de definir el proceso.
- Migrar datos sin limpiar duplicados ni definir propietarios.

## 14. Seguridad y consideraciones profesionales

- Aplicar mínimo privilegio en la herramienta: un agente no necesita administración total.
- Proteger los datos del ticket: nombre, correo, teléfono y descripción pueden ser datos personales.
- No incluir contraseñas, tokens, datos de tarjetas ni información médica en notas.
- Verificar la identidad antes de desbloquear cuentas o cambiar accesos.
- Usar aprobaciones formales para accesos privilegiados y cambios.
- Registrar quién vio, modificó o exportó información sensible.
- Conservar evidencia de incidentes de seguridad sin alterarla.
- Definir retención y eliminación de tickets según política y normativa.
- Revisar permisos de integraciones y APIs.
- No usar datos reales de usuarios en demostraciones ni en el laboratorio.

## 15. Documentación que debe producir el estudiante

- Catálogo de servicios con fichas y propietarios.
- Matriz de prioridad aprobada.
- Tabla de SLA con horarios, metas y exclusiones.
- Flujo de incidente y flujo de cambio en Mermaid.
- Registro de tickets del laboratorio con clasificación y tiempos.
- Cálculo de KPI con fórmulas y resultados.
- Artículo de base de conocimiento.
- Plantilla de comunicación de incidente y cierre.
- Comparativa de herramientas con criterios y costos estimados.
- Conclusiones y plan de mejora.

## 16. Glosario del módulo

| Término | Definición |
|---|---|
| ITSM | Gestión de servicios de TI |
| ITIL | Marco de buenas prácticas para la gestión de servicios |
| Servicio | Medio para entregar valor sin que el usuario asuma la operación |
| Service Desk | Punto único de contacto entre usuarios y TI |
| Help Desk | Mesa de ayuda centrada habitualmente en incidentes |
| Catálogo | Lista de servicios y ofertas disponibles para el usuario |
| Incidente | Interrupción o degradación no planificada de un servicio |
| Solicitud | Pedido predefinido de un servicio |
| Problema | Causa real o potencial de incidentes |
| Error conocido | Problema con causa identificada y workaround documentado |
| Cambio | Modificación controlada de un servicio o componente |
| SLA | Acuerdo de nivel de servicio con el cliente |
| OLA | Acuerdo interno de nivel de servicio |
| UC | Contrato de respaldo con un proveedor externo |
| KPI | Indicador clave de desempeño |
| MTTR | Tiempo medio de reparación o resolución |
| MTTA | Tiempo medio de primera respuesta |
| FCR | Resolución en el primer contacto |
| Backlog | Tickets abiertos al cierre de un periodo |
| CMDB | Base de datos de configuración |
| CI | Elemento de configuración |
| Prioridad | Orden de atención según impacto y urgencia |
| Escalamiento | Transferencia a un nivel superior o especialista |
| PIR | Post-implementation review, revisión posterior al cambio |
| KCS | Knowledge-Centered Service, enfoque de gestión del conocimiento |

## 17. Referencias oficiales

- [ITIL 4](https://www.peoplecert.org/business/ITIL/itil-4) — PeopleCert, propietario del marco. Consultado: 2026-12-11.
- [ITIL 4 Foundation](https://www.peoplecert.org/business/ITIL/itil-4) — Certificación y marco ITIL 4. Consultado: 2026-12-11.
- [ISO/IEC 20000-1:2018](https://www.iso.org/standard/70636.html) — Norma de gestión de servicios. Consultado: 2026-12-11.
- [GLPI](https://glpi-project.org/) — Proyecto y documentación oficial. Consultado: 2026-12-11.
- [Jira Service Management](https://www.atlassian.com/software/jira/service-management) — Producto oficial. Consultado: 2026-12-11.
- [ServiceNow ITSM](https://www.servicenow.com/products/itsm.html) — Producto oficial. Consultado: 2026-12-11.
- [Zammad](https://zammad.org/) — Proyecto y documentación oficial. Consultado: 2026-12-11.
- [Freshservice](https://www.freshworks.com/freshservice/) — Producto oficial. Consultado: 2026-12-11.
- [Atlassian pricing](https://www.atlassian.com/software/jira/service-management/pricing) — Tarifas de referencia. Consultado: 2026-12-11.

## 18. Enlaces a módulos relacionados

- [Módulo 01 — Fundamentos de TI](../01-fundamentos-ti/) — Conceptos de servicio, usuario y soporte.
- [Módulo 05 — Troubleshooting](../05-troubleshooting/) — Diagnóstico y método de resolución.
- [Módulo 07 — Active Directory](../07-active-directory/) — Cuentas, bloqueos y permisos.
- [Módulo 11 — Ciberseguridad](../11-ciberseguridad/) — Incidentes de seguridad y evidencia.
- [Módulo 15 — PowerShell y automatización](../15-powershell-automatizacion/) — Reportes, CSV y tareas programadas.
- [Módulo 17 — Inventario de activos](../17-inventario-activos/) — Activos, CMDB y ciclo de vida.
- [Módulo 20 — Documentación técnica](../20-documentacion-tecnica/) — Runbooks, KB y comunicación escrita.
- [Módulo 21 — Entorno laboral](../21-entorno-laboral/) — Atención al usuario y trabajo en equipo.
