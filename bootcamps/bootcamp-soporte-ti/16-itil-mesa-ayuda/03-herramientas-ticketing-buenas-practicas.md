# Lección 03 — Herramientas de ticketing, atención al usuario y comunicación

## Introducción y objetivos

Una mesa de ayuda puede tener el mejor proceso del mundo y fracasar si el usuario no entiende qué está pasando, si el ticket no refleja la realidad o si la herramienta obliga a trabajar de forma artificial. Esta lección conecta el proceso con la operación diaria: herramientas de ticketing, atención al usuario, comunicación de incidentes y documentación reutilizable.

Al terminar, el estudiante podrá:

1. Identificar las funciones mínimas de una herramienta de ticketing.
2. Comparar GLPI, Jira Service Management, ServiceNow, Zammad y Freshservice.
3. Evaluar licenciamiento, costo total, alojamiento e integraciones.
4. Atender a un usuario con expectativas claras y lenguaje comprensible.
5. Redactar actualizaciones de incidente con estructura y periodicidad.
6. Crear notas de ticket y artículos de base de conocimiento útiles.
7. Auditar la calidad de un ticket y detectar documentación deficiente.
8. Aplicar controles de seguridad y protección de datos en la herramienta.

## 1. Funciones de una herramienta de ticketing

| Función | Para qué sirve |
|---|---|
| Registro único | Evitar duplicados y pérdida de contexto |
| Canales | Portal, correo, chat, teléfono, API |
| Catálogo | Servicios y ofertas solicitables |
| Clasificación | Servicio, categoría, impacto y urgencia |
| Prioridad y SLA | Colas y compromisos medibles |
| Asignación | Responsable, grupo y estado |
| Línea de tiempo | Notas, adjuntos y comunicación |
| Automatización | Reglas, recordatorios y escalamiento |
| Base de conocimiento | Soluciones y autoservicio |
| Activos y CMDB | Relación entre tickets, CI y servicios |
| Reportes | KPI, SLA, volumen y tendencias |
| Seguridad | Roles, SSO, auditoría y retención |
| Integraciones | Correo, Teams, monitoreo, directorio, APIs |

Una hoja de cálculo puede servir para un laboratorio, pero no para una mesa de ayuda con SLA, approvals, historial y varias personas. La herramienta debe reducir el trabajo administrativo, no aumentarlo.

## 2. Comparativa de herramientas

| Herramienta | Modelo | Licenciamiento | Fortalezas | Límites habituales |
|---|---|---|---|---|
| GLPI | Autohospedado o nube | GPLv3; soporte y plugins de pago opcionales | ITAM, CMDB, catálogo, SLA, formularios, bajo costo | Requiere administración de servidor y plugins |
| Jira Service Management | SaaS o Data Center | Propietario; plan gratuito hasta 3 agentes y planes por agente | Integración con Jira y Confluence, automatización, equipos ágiles | Costo por agente y dependencia del ecosistema Atlassian |
| ServiceNow | SaaS empresarial | Propietario; suscripción por paquetes y cotización | CMDB, workflow, ITOM, ITAM, escalabilidad | Costo e implementación altos; requiere especialistas |
| Zammad | Autohospedado o nube | AGPLv3; nube y soporte de pago | Multicanal, correo, chat, teléfono, KB, buena experiencia | Menos enfoque en ITAM y CMDB profunda |
| Freshservice | SaaS | Propietario; planes por agente y módulos | Implementación rápida, ITAM, automatización, analítica | Costo recurrente y personalización limitada |

### Criterios de selección

1. Tamaño del equipo y número de agentes.
2. Volumen mensual de tickets y picos.
3. Servicios y catálogo requeridos.
4. Necesidad de ITAM, CMDB o descubrimiento.
5. Integraciones con correo, Teams, AD, monitoreo y ERP.
6. Requisitos de seguridad, SSO, MFA y auditoría.
7. Alojamiento: SaaS, nube privada u on-premise.
8. Residencia y protección de datos.
9. Presupuesto de licencia, implementación, formación y soporte.
10. Capacidad interna para administrar la herramienta.
11. Facilidad para generar reportes y exportar datos.
12. Soporte del proveedor y comunidad.

El costo total no es solo la licencia. Incluye migración, limpieza de datos, configuración, integraciones, formación, horas de administración y salida futura. Una herramienta gratuita mal administrada puede costar más que una suscripción.

### Nota sobre licenciamiento

Las condiciones y tarifas cambian. Antes de decidir se consulta la página oficial y se solicita cotización. Los planes gratuitos suelen tener límites de agentes, almacenamiento o funciones. Las licencias de código abierto obligan a revisar las condiciones de distribución y los plugins de terceros.

## 3. GLPI

GLPI es una aplicación de código abierto para mesa de ayuda, inventario y gestión de servicios. Se ejecuta típicamente sobre Linux con Apache/Nginx, PHP y MySQL/MariaDB. Sus módulos cubren tickets, problemas, cambios, catálogo, SLA, formularios, aprobaciones, activos, licencias, contratos y conocimiento.

Ventajas:

- Costo de licencia bajo.
- Control de datos si se autohospeda.
- ITAM y CMDB integrados.
- Personalización por formularios y perfiles.
- Comunidad y plugins.

Consideraciones:

- Requiere administración de servidor, respaldos, actualizaciones y seguridad.
- Algunas funciones avanzadas dependen de plugins o servicios de pago.
- La experiencia de usuario depende de cómo se configure el portal.
- La migración de datos y la personalización pueden consumir tiempo.

Es una opción razonable para Andes Soluciones si busca control de datos y tiene capacidad de administrar Linux. No es “instalar y olvidar”: necesita propietario, respaldo y ventana de actualización.

## 4. Jira Service Management

Jira Service Management forma parte del ecosistema Atlassian. Usa tipos de solicitud, colas, SLA, automatizaciones y espacios de conocimiento vinculados a Confluence. Es fuerte cuando la organización ya usa Jira para desarrollo o proyectos.

Ventajas:

- Flujos configurables y automatización.
- Integración con Jira Software y Confluence.
- Portal de autoservicio y formularios.
- Gestión de incidentes y alertas según el plan.
- Ecosistema de apps y APIs.

Consideraciones:

- El costo crece con el número de agentes.
- La configuración puede volverse compleja sin gobierno.
- Funciones avanzadas dependen del plan.
- La experiencia del usuario requiere diseño del portal.

## 5. ServiceNow

ServiceNow es una plataforma empresarial de workflow. Su módulo ITSM cubre incidentes, solicitudes, problemas, cambios, catálogo, SLA, CMDB y reportes. Se integra con ITOM, ITAM, seguridad, RR. HH. y atención al cliente.

Ventajas:

- Escalabilidad y profundidad de procesos.
- CMDB y workflow maduros.
- Automatización e integraciones empresariales.
- Gobierno y auditoría.

Consideraciones:

- Costo total alto.
- Implementación larga y con socios especializados.
- Requiere equipo de plataforma y gobierno del cambio.
- La personalización excesiva dificulta las actualizaciones.

No es la primera opción para una mesa de ayuda pequeña sin equipo de plataforma. Es adecuada para organizaciones grandes con procesos complejos y presupuesto.

## 6. Zammad

Zammad es una mesa de ayuda de código abierto con enfoque multicanal: correo, chat, teléfono, redes sociales y portal. Gestiona tickets, SLA, roles, grupos y base de conocimiento.

Ventajas:

- Buena experiencia de agente.
- Multicanal y plantillas de respuesta.
- Autohospedaje o nube.
- Instalación y administración más simples que una plataforma empresarial.

Consideraciones:

- Menor profundidad de ITAM/CMDB.
- Requiere planificar integraciones con Active Directory y monitoreo.
- La personalización avanzada puede requerir desarrollo.
- Verificar límites de la edición y del soporte.

## 7. Freshservice

Freshservice es un SaaS de gestión de servicios con módulos de incidentes, solicitudes, problemas, cambios, activos, proyectos y automatización. Su propuesta es una implementación rápida y una interfaz amigable.

Ventajas:

- Puesta en marcha rápida.
- ITAM y catálogo integrados.
- Automatizaciones y flujos de aprobación.
- Analítica y reportes.

Consideraciones:

- Costo por agente y por módulos.
- Menor control sobre la infraestructura al ser SaaS.
- Personalización limitada frente a plataformas empresariales.
- Revisar residencia de datos e integraciones.

## 8. Atención al usuario

La atención no es “ser amable”. Es reducir la incertidumbre y permitir que el usuario vuelva a trabajar.

### Secuencia de atención

1. **Saludar e identificar**: nombre, área, equipo y canal.
2. **Escuchar sin interrumpir**: dejar que describa el problema.
3. **Reconocer el impacto**: “Entiendo que no puede facturar; eso bloquea su cierre”.
4. **Parafrasear**: “Para confirmar, desde las 08:00 no puede enviar correo, ¿correcto?”.
5. **Preguntar lo necesario**: desde cuándo, a quién afecta, qué cambió, qué ya intentó.
6. **Explicar el siguiente paso**: qué se hará, cuánto puede tardar y cuándo habrá noticias.
7. **Ejecutar o escalar**: con evidencia y sin promesas sin respaldo.
8. **Verificar**: pedir al usuario que pruebe la función.
9. **Cerrar**: resumir la solución y dejar el número de ticket.
10. **Hacer seguimiento** si el caso es crítico o el usuario quedó con dudas.

### Lenguaje

| Evitar | Preferir |
|---|---|
| “Eso es un error suyo” | “Vamos a revisar qué está pasando” |
| “No se puede” | “No está disponible por esta vía; podemos hacerlo así” |
| “Ya le dije” | “Le explico nuevamente para confirmar” |
| “Se cayó el servidor” | “El servicio de correo no está disponible” |
| “En un rato” | “Le actualizaré a las 10:30” |
| “Es que el sistema es lento” | “El equipo está procesando; estimo 10 minutos” |

No usar jerga innecesaria. Si se necesita un término técnico, explicarlo: “Voy a reiniciar el servicio de cola de impresión, que es el componente que administra los trabajos”.

### Situaciones difíciles

- **Usuario enojado**: escuchar, no defenderse, reconocer el impacto, ofrecer un siguiente paso concreto.
- **Usuario VIP**: prioridad según impacto real, no por jerarquía; comunicar de forma proactiva.
- **Caso fuera de alcance**: explicar el límite, ofrecer alternativas y registrar la solicitud.
- **Usuario que pide saltarse un control**: negarse con respeto, explicar el riesgo y escalar si insiste.
- **Sospecha de phishing**: no abrir adjuntos, preservar evidencia, escalar a seguridad.
- **Usuario que comparte contraseña**: no registrarla, pedir cambio y recordar la política.

## 9. Comunicación durante incidentes

La comunicación de incidentes debe ser:

- **Oportuna**: el primer aviso no espera a tener la causa.
- **Clara**: qué servicio, a quién afecta, qué se sabe y qué hacer.
- **Consistente**: una sola fuente y un mismo mensaje.
- **Periódica**: intervalo comprometido, aunque no haya novedades.
- **Sin especulación**: no atribuir causas sin evidencia.
- **Útil**: incluir workaround y próximo paso.

### Estructura de un aviso inicial

```text
Asunto: [P1] Correo corporativo no disponible — sede Lima

Estado: en investigación.
Impacto: usuarios de la sede Lima no pueden enviar ni recibir correo desde las 08:50.
Qué sabemos: el servicio de autenticación del correo presenta errores; el equipo de infraestructura está trabajando.
Workaround: use Teams o el teléfono para comunicaciones urgentes. Los mensajes recibidos se encolan.
Próxima actualización: 09:35.
Ticket: INC-2026-0142.
```

### Actualización

```text
Asunto: [P1] Correo corporativo — actualización 09:35

Estado: en mitigación.
Avance: se identificó el componente afectado y se aplicó un reinicio controlado.
Impacto actual: el envío sigue intermitente; la recepción está operativa.
Workaround: mantener Teams para comunicaciones urgentes.
Próxima actualización: 10:05 o antes si cambia el estado.
```

### Cierre

```text
Asunto: [P1] Correo corporativo — servicio restablecido

Estado: restablecido a las 10:12.
Verificación: envío y recepción probados con usuarios de Lima y monitoreo estable.
Causa inmediata: fallo en el componente de autenticación; se aplicó la corrección y se monitorea.
Pendiente: revisión posterior y acción preventiva. Ticket INC-2026-0142.
```

El comunicador no debe prometer una hora de solución si no la tiene. Es mejor decir “próxima actualización a las 10:05” que “estará listo en 20 minutos” y fallar.

## 10. Documentación y base de conocimiento

### Nota de ticket

Una nota útil responde:

- Qué se observó.
- Qué se probó.
- Qué resultado se obtuvo.
- Qué acción se tomó.
- Quién y cuándo.
- Qué falta.

Evitar notas como “se revisó”, “quedó OK”, “sin novedad”. No aportan evidencia ni permiten reabrir el caso con contexto.

### Artículo de conocimiento

| Sección | Contenido |
|---|---|
| Título | Síntoma y servicio, no nombre interno |
| Metadatos | Servicio, categoría, propietario, revisión |
| Síntomas | Lo que ve el usuario |
| Alcance | A quién aplica y qué no cubre |
| Causa | Explicación verificada |
| Solución | Pasos numerados y reproducibles |
| Verificación | Cómo confirmar que funcionó |
| Workaround | Qué hacer si no se puede aplicar la solución |
| Relacionados | Tickets, cambios, otros artículos |
| Seguridad | Datos que no deben incluirse |
| Revisión | Fecha y responsable |

Un artículo debe poder seguirlo alguien que no estuvo en el incidente. Si requiere conocimiento tácito, está incompleto.

### KCS

KCS (Knowledge-Centered Service) es un enfoque que integra la creación y mejora del conocimiento en el flujo de trabajo. Sus ideas centrales: capturar la solución mientras se resuelve, estructurarla, reutilizarla y mejorarla con el uso. No es una herramienta; es una práctica cultural.

## 11. Procedimiento paso a paso: crear un artículo de KB desde un ticket

**Objetivo**: convertir una solución recurrente en un artículo verificado.

**Requisitos**: ticket resuelto, confirmación del usuario, acceso a la KB y permisos de edición.

**Pasos**:

1. Verificar que el ticket tenga síntomas, causa y solución.
2. Buscar un artículo existente para no duplicar.
3. Elegir un título basado en el síntoma: “La impresora no imprime después de actualizar el controlador”.
4. Escribir síntomas observables por el usuario.
5. Documentar la causa con evidencia, no con suposiciones.
6. Numerar los pasos de solución, con comandos o rutas exactas.
7. Añadir verificación y workaround.
8. Revisar que no haya contraseñas, tokens ni datos personales.
9. Pedir revisión a un par o al propietario del servicio.
10. Publicar, vincular al ticket y programar revisión.

**Verificación**:

- Otra persona puede seguir el artículo sin ayuda.
- El artículo se encuentra buscando el síntoma.
- El ticket queda vinculado.
- La fecha y el propietario están visibles.
- No contiene datos sensibles.

**Errores esperados**: duplicar un artículo, escribir para expertos, omitir la verificación, publicar sin revisión y no actualizar cuando cambia el procedimiento.

## 12. Herramientas y salida esperada

| Herramienta | Salida | Uso |
|---|---|---|
| Portal de autoservicio | Solicitud o incidente | Entrada del usuario |
| Motor de SLA | Objetivos y alertas | Cumplimiento |
| Cola de trabajo | Tickets priorizados | Asignación |
| KB | Artículo publicado | Reutilización |
| Reportes | Tablero y exportación | Gestión |
| API | Integración | Automatización |
| Auditoría | Historial de cambios | Control y seguridad |

## 13. Diagnóstico de problemas de la herramienta y la atención

| Síntoma | Causa probable | Acción |
|---|---|---|
| Usuarios no usan el portal | Formulario complejo o lento | Simplificar y medir pasos |
| Tickets duplicados | Canales sin registro único | Integrar correo, chat y teléfono |
| SLA mal calculado | Calendario o prioridad incorrectos | Revisar configuración y datos |
| Agente no encuentra el ticket | Búsqueda o categorías deficientes | Mejorar taxonomía e índices |
| Usuario insatisfecho | Falta de comunicación | Aplicar actualizaciones y seguimiento |
| KB desactualizada | Sin propietario ni revisión | Asignar revisión periódica |
| Acceso indebido | Roles amplios | Aplicar mínimo privilegio y auditoría |
| Pérdida de datos | Sin respaldo o retención | Revisar respaldo y política |

## 14. Buenas prácticas y seguridad

- Verificar la identidad antes de actuar sobre cuentas o accesos.
- No pedir contraseñas por teléfono, correo ni chat.
- No registrar datos sensibles en el ticket; si es necesario, usar un campo seguro.
- Aplicar mínimo privilegio y revisar roles trimestralmente.
- Usar SSO y MFA en la herramienta.
- Proteger los tokens de API y rotarlos.
- Revisar enlaces y adjuntos sospechosos antes de abrirlos.
- Definir retención y eliminación de tickets.
- Exportar solo lo necesario y almacenar con permisos.
- Documentar en lenguaje claro y sin culpar al usuario.
- Medir la calidad del ticket, no solo la cantidad.

## 15. Errores que debe evitar un profesional

1. Elegir la herramienta antes de definir el proceso.
2. Comprar funciones que el equipo no va a administrar.
3. Migrar datos sucios y duplicados.
4. Configurar SLA sin calendario ni exclusiones.
5. Usar el ticket como chat personal.
6. Escribir notas que no permiten reconstruir el caso.
7. Compartir capturas con datos personales en canales informales.
8. Dar acceso de administrador a todos los agentes.
9. Ignorar la experiencia del usuario en el portal.
10. No medir la adopción ni la satisfacción.

## 16. Ejemplo práctico guiado: incidente de correo y artículo de KB

**Ticket**: INC-2026-0142, P1, correo corporativo no disponible en Lima.

**Línea de tiempo**:

- 08:50 Usuarios reportan fallo de envío y recepción.
- 08:55 Se registra el ticket y se declara incidente mayor.
- 09:05 Primer comunicado con impacto, workaround y próximo update.
- 09:20 Se identifica error en el componente de autenticación.
- 09:35 Se aplica mitigación y se actualiza a los usuarios.
- 10:12 Se restablece el servicio y se verifica con dos usuarios.
- 10:20 Comunicado de cierre.
- 11:00 Revisión posterior y apertura de problema preventivo.

**Artículo de KB**:

```text
Título: El correo no envía ni recibe después de un fallo de autenticación
Servicio: Correo corporativo
Síntomas: el cliente muestra error de conexión; el envío queda en bandeja de salida; la recepción se detiene.
Alcance: usuarios de la sede Lima con buzón en Microsoft 365.
Causa: fallo del componente de autenticación del servicio; confirmado por el equipo de infraestructura.
Solución:
1. Verificar el estado del servicio en el panel de administración.
2. Confirmar que el usuario tiene connectividad a Internet.
3. Reiniciar el cliente de correo y volver a autenticarse.
4. Si el fallo es masivo, no reiniciar el cliente: escalar a infraestructura y activar el protocolo de incidente mayor.
Verificación: enviar y recibir un correo de prueba con un usuario de otra área.
Workaround: usar Teams o teléfono para comunicaciones urgentes.
Revisión: 2026-12-11, propietario de Correo.
```

El artículo no reemplaza el incidente; lo complementa. El ticket conserva la evidencia y el artículo permite que el próximo caso se resuelva más rápido.

## 17. Preguntas de repaso

1. ¿Qué funciones mínimas debe tener una herramienta de ticketing?
2. ¿Qué diferencia a GLPI de ServiceNow en costo y operación?
3. ¿Cuándo conviene Jira Service Management?
4. ¿Qué riesgos tiene elegir una herramienta sin definir el proceso?
5. ¿Cómo se estructura un aviso inicial de incidente?
6. ¿Cada cuánto se actualiza un P1 y por qué?
7. ¿Qué debe contener una nota de ticket útil?
8. ¿Qué secciones mínimas tiene un artículo de KB?
9. ¿Qué es KCS y cómo se relaciona con la KB?
10. ¿Qué controles de seguridad aplican a la herramienta?

## 18. Referencias

- [GLPI](https://glpi-project.org/) — Proyecto oficial. Consultado: 2026-12-11.
- [GLPI documentation](https://glpi-project.org/documentation/) — Documentación oficial. Consultado: 2026-12-11.
- [Jira Service Management](https://www.atlassian.com/software/jira/service-management) — Atlassian. Consultado: 2026-12-11.
- [Jira Service Management pricing](https://www.atlassian.com/software/jira/service-management/pricing) — Tarifas de referencia. Consultado: 2026-12-11.
- [ServiceNow ITSM](https://www.servicenow.com/products/itsm.html) — ServiceNow. Consultado: 2026-12-11.
- [Zammad](https://zammad.org/) — Proyecto oficial. Consultado: 2026-12-11.
- [Zammad documentation](https://docs.zammad.org/) — Documentación oficial. Consultado: 2026-12-11.
- [Freshservice](https://www.freshworks.com/freshservice/) — Freshworks. Consultado: 2026-12-11.
- [ITIL 4](https://www.peoplecert.org/business/ITIL/itil-4) — PeopleCert. Consultado: 2026-12-11.
