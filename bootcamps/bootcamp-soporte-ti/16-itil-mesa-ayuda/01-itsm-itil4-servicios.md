# Lección 01 — ITSM, ITIL 4, servicios y Service Desk

## Introducción y objetivos

La mesa de ayuda no es un conjunto de personas que “arreglan cosas”. Es la puerta de entrada a un conjunto de servicios que TI entrega a la organización. Si no está claro qué servicios existen, quién es su propietario, qué incluye cada uno, cómo se solicita y qué nivel de servicio se compromete, cada ticket se convierte en una negociación improvisada.

Esta lección presenta ITSM, el marco ITIL 4 y la diferencia entre Help Desk y Service Desk. También explica cómo construir un catálogo de servicios útil y cómo se organiza la práctica de Service Desk para capturar demanda, clasificar y dirigir el trabajo.

Al terminar, el estudiante podrá:

1. Explicar qué es un servicio de TI y qué valor entrega.
2. Diferenciar administración de infraestructura de gestión de servicios.
3. Describir los componentes de ITIL 4 y su relación con la operación diaria.
4. Distinguir Help Desk, Service Desk y mesa de ayuda en un contexto real.
5. Diseñar una ficha de servicio con propietario, alcance, SLA y procedimiento de solicitud.
6. Identificar los canales y roles de un Service Desk.
7. Evaluar si un catálogo de servicios es claro, completo y utilizable.

## 1. Qué es un servicio de TI

Un servicio es un medio para entregar valor a un usuario sin que este tenga que asumir la propiedad y los riesgos de la infraestructura. El usuario no quiere “un servidor de correo”; quiere enviar y recibir correos de forma confiable. El servicio incluye la aplicación, el servidor, el almacenamiento, la seguridad, el soporte y las responsabilidades acordadas.

Dos conceptos clásicos ayudan a describirlo:

- **Utilidad**: el servicio hace lo que el usuario necesita. Por ejemplo, permite enviar correo a clientes.
- **Garantía**: el servicio se entrega de forma adecuada. Por ejemplo, está disponible en horario laboral, tiene capacidad, respaldo y soporte.

Un servicio sin utilidad no resuelve el problema; un servicio sin garantía genera desconfianza. La mesa de ayuda suele ver la garantía cuando el usuario reporta lentitud, caídas o pérdida de acceso.

### Administración de infraestructura versus ITSM

| Enfoque | Pregunta principal | Ejemplo |
|---|---|---|
| Administración de infraestructura | ¿El servidor, la red o el equipo funciona? | Revisar CPU, disco y servicios |
| ITSM | ¿El usuario recibe el servicio acordado y con qué calidad? | Restaurar el correo y comunicar el estado |
| Soporte reactivo | ¿Cómo apago el incendio? | Reiniciar el servicio caído |
| Gestión de servicios | ¿Cómo evito que se repita y cómo mido la entrega? | Problema, cambio, SLA y mejora |

ITSM no reemplaza las habilidades técnicas. Las ordena alrededor del usuario y del servicio.

## 2. Help Desk, Service Desk y mesa de ayuda

Los términos se usan de forma intercambiable en muchas empresas, pero conviene distinguir el alcance:

| Concepto | Alcance típico | Enfoque |
|---|---|---|
| Help Desk | Incidentes y soporte técnico | Resolver el problema reportado |
| Service Desk | Punto único de contacto para incidentes, solicitudes, comunicación y escalamiento | Gestionar la experiencia completa del usuario |
| Mesa de ayuda | Término general usado en la organización | Puede incluir uno o ambos enfoques |

Un Service Desk profesional:

- Recibe y registra todos los contactos.
- Clasifica y prioriza con criterios comunes.
- Resuelve lo que está en su nivel o escala con evidencia.
- Mantiene informado al usuario.
- Cierra solo con confirmación.
- Alimenta la base de conocimiento.
- Coordina con problemas, cambios, activos y proveedores.
- Mide su desempeño y mejora.

El Help Desk tradicional puede limitarse a “tomar el ticket y pasarlo”. Esa diferencia no es semántica: cambia la responsabilidad sobre la experiencia del usuario.

## 3. ITIL 4 en una página

ITIL (IT Infrastructure Library) es un marco de buenas prácticas para la gestión de servicios. ITIL 4, publicado en 2019, reemplaza el modelo de ciclo de vida de ITIL v3 por un sistema de valor de servicio (SVS, Service Value System).

### Componentes del SVS

```mermaid
flowchart TB
    GP[Principios guía] --> SVS[Sistema de valor de servicio]
    GOV[Gobernanza] --> SVS
    SVC[Cadena de valor de servicio] --> SVS
    PRA[Prácticas] --> SVS
    CI[Mejora continua] --> SVS
    SVS --> VAL[Valor para el usuario y la organización]
```

- **Principios guía**: siete criterios para tomar decisiones.
- **Gobernanza**: dirección, control y cumplimiento.
- **Cadena de valor**: seis actividades que transforman demanda en valor.
- **Prácticas**: 34 conjuntos de recursos organizativos.
- **Mejora continua**: actividad permanente en todos los niveles.

### Los siete principios guía

1. Enfocarse en el valor.
2. Empezar donde se está.
3. Progresar de forma iterativa con retroalimentación.
4. Colaborar y promover la visibilidad.
5. Pensar y trabajar de forma holística.
6. Mantenerlo simple y práctico.
7. Optimizar y automatizar.

No son eslóganes. “Empezar donde se está” evita comprar una herramienta antes de entender el proceso. “Mantenerlo simple” evita formularios de 30 campos. “Optimizar y automatizar” recuerda que automatizar un proceso malo solo lo hace más rápido y más difícil de corregir.

### Las cuatro dimensiones

| Dimensión | Preguntas |
|---|---|
| Organizaciones y personas | ¿Quién hace qué, con qué roles, habilidades y cultura? |
| Información y tecnología | ¿Qué datos, herramientas, integraciones y seguridad se necesitan? |
| Socios y proveedores | ¿Qué depende de un tercero y cómo se coordina? |
| Flujos de valor y procesos | ¿Cómo fluye el trabajo de la demanda al valor? |

Un cambio de herramienta que ignora a las personas o los procesos fracasa aunque la herramienta sea excelente.

### La cadena de valor

| Actividad | Propósito |
|---|---|
| Plan | Dirección, prioridades y portafolio |
| Improve | Mejora continua de productos, servicios y prácticas |
| Engage | Entender la demanda y las necesidades del usuario |
| Design and transition | Diseñar y poner en producción servicios y cambios |
| Obtain/build | Obtener o construir componentes y recursos |
| Deliver and support | Entregar y sostener el servicio en operación |

La mesa de ayuda participa sobre todo en `Engage` y `Deliver and support`, pero necesita conectarse con las otras actividades.

### Prácticas relevantes

ITIL 4 organiza 34 prácticas: 14 generales, 17 de gestión de servicios y 3 técnicas. Para este módulo son centrales:

- Incident management.
- Service request management.
- Problem management.
- Change enablement.
- Service desk.
- Service catalog management.
- Service level management.
- Knowledge management.
- IT asset management.
- Service configuration management.
- Service continuity management.
- Measurement and reporting.

Una práctica no es un documento: es un conjunto de roles, procesos, datos, herramientas y capacidades que producen un resultado.

## 4. Catálogo de servicios

El catálogo es la fuente única de información sobre los servicios y las ofertas disponibles para el usuario. No es un PDF olvidado ni una lista de servidores. Debe estar en el portal o en la herramienta de ticketing, actualizado y con un propietario.

### Qué debe contener una ficha

| Campo | Pregunta que responde |
|---|---|
| ID y nombre | ¿Cómo se identifica el servicio? |
| Descripción | ¿Qué recibe el usuario en lenguaje claro? |
| Audiencia | ¿Quién puede usarlo? |
| Propietario | ¿Quién responde por el servicio? |
| Criticidad | ¿Qué impacto tiene si falla? |
| Horario | ¿Cuándo está disponible el soporte? |
| Canales | ¿Cómo se solicita o reporta? |
| SLA | ¿Qué respuesta y resolución se comprometen? |
| Ofertas | ¿Qué variantes existen? |
| Requisitos | ¿Qué necesita el usuario para solicitarlo? |
| Aprobaciones | ¿Quién autoriza? |
| Procedimiento | ¿Cómo se entrega? |
| Dependencias | ¿Qué proveedores o sistemas intervienen? |
| Costo | ¿Se cobra al área? |
| Conocimiento | ¿Qué artículos de KB aplican? |
| Revisión | ¿Cuándo se actualizó? |

### Servicio, oferta y solicitud

- **Servicio**: “Correo corporativo”.
- **Oferta**: “Buzón compartido de hasta 50 GB”.
- **Solicitud**: “Crear buzón compartido para el área de Ventas”.

El catálogo debe separar el servicio de la oferta y de la solicitud concreta. Si todo se mezcla, el usuario no sabe qué pedir y el técnico no sabe qué aprobar.

### Catálogo de ejemplo de Andes Soluciones

| Servicio | Propietario | Horario | Ofertas habituales |
|---|---|---|---|
| Correo corporativo | Infraestructura | 24x7 para P1 | Buzón, cuota, buzón compartido |
| Acceso a red y VPN | Redes | 24x7 para P1 | Alta de VPN, acceso a recurso |
| Puesto de trabajo | Mesa de ayuda | 8x5 | Equipo, software autorizado, periférico |
| Identidades y accesos | Infraestructura | 8x5 | Alta, baja, grupo, desbloqueo |
| Impresión | Soporte | 8x5 | Impresora de red, tóner, cola |
| Colaboración y reuniones | Colaboración | 8x5 | Teams, sala, teléfono |
| Aplicaciones de negocio | Aplicaciones | 8x5 | ERP, CRM, reportes |
| Respaldo y recuperación | Infraestructura | 24x7 para P1 | Restauración de archivo o buzón |

El catálogo debe indicar qué servicios son críticos y cuáles tienen soporte fuera de horario. Un catálogo que promete 24x7 para todo suele ser una promesa que la organización no puede cumplir.

## 5. La práctica de Service Desk

El propósito de la práctica de Service Desk es capturar la demanda de resolución de incidentes y solicitudes, y ser el punto único de contacto entre el proveedor y los usuarios.

Funciones:

- **Recepción**: registrar el contacto por el canal autorizado.
- **Clasificación**: identificar servicio, categoría, impacto y urgencia.
- **Resolución de primer nivel**: aplicar soluciones conocidas.
- **Escalamiento**: transferir con evidencia, hipótesis y tiempo comprometido.
- **Comunicación**: informar estado, workaround y próximo update.
- **Cierre**: confirmar la solución y documentar.
- **Conocimiento**: crear o actualizar artículos.
- **Coordinación**: con problemas, cambios, proveedores y seguridad.

Canales típicos:

| Canal | Ventaja | Riesgo |
|---|---|---|
| Portal | Registro completo y autoservicio | Baja adopción si es difícil |
| Correo | Familiar para el usuario | Falta de contexto y duplicados |
| Teléfono | Rapidez y empatía | Sin registro si no se documenta |
| Chat | Inmediatez | Expectativa de respuesta instantánea |
| Presencial | Diagnóstico directo | Poca escalabilidad |
| Monitoreo | Detección proactiva | Requiere integración y alertas útiles |

El canal no define el proceso. Todos los contactos deben terminar en un ticket o en una solicitud registrada, con la misma clasificación y prioridad.

### Roles mínimos

| Rol | Responsabilidad |
|---|---|
| Agente de Service Desk | Recepción, clasificación, resolución L1 y comunicación |
| Especialista L2/L3 | Diagnóstico profundo y cambios técnicos |
| Service owner | Calidad y evolución de un servicio |
| Incident manager | Coordinación de incidentes mayores |
| Problem manager | Causa raíz y errores conocidos |
| Change manager o autoridad | Evaluación y aprobación de cambios |
| Knowledge manager | Calidad y ciclo de vida del conocimiento |
| Service level manager | SLA, medición y relación con el cliente |

En equipos pequeños una persona puede cubrir varios roles, pero las responsabilidades deben estar escritas. “Todos hacemos de todo” sin acuerdos termina en tickets sin dueño.

## 6. Procedimiento paso a paso: crear una ficha de servicio

**Objetivo**: documentar el servicio “Acceso a VPN” para publicarlo en el catálogo de Andes Soluciones.

**Requisitos**: propietario del servicio, política de acceso remoto, SLA aprobado, procedimiento de alta y responsable de seguridad.

**Pasos**:

1. Entrevistar al propietario y a un usuario habitual.
2. Definir el alcance: qué incluye y qué no incluye.
3. Identificar la audiencia y los requisitos de elegibilidad.
4. Documentar las ofertas: alta, renovación, baja, soporte.
5. Acordar horario y SLA con el service level manager.
6. Definir aprobaciones: jefe del usuario y seguridad para accesos privilegiados.
7. Describir el procedimiento de alta y verificación.
8. Identificar dependencias: firewall, autenticación, proveedor de Internet.
9. Publicar en el portal con lenguaje para el usuario.
10. Validar con dos usuarios y con el agente de Service Desk.

**Verificación**:

- Un usuario puede encontrar el servicio en menos de un minuto.
- La solicitud genera un ticket con la categoría correcta.
- El SLA se aplica automáticamente.
- El propietario reconoce la ficha como propia.
- El procedimiento incluye verificación y reversión.

**Errores esperados**: ficha demasiado técnica, SLA sin horario, aprobación no definida, dependencia de un proveedor no documentada y ausencia de propietario.

## 7. Herramientas y campos de salida

| Elemento | Dónde se registra | Salida esperada |
|---|---|---|
| Servicio | Catálogo | Ficha publicada |
| Oferta | Catálogo | Opción seleccionable |
| Solicitud | Ticketing | Ticket con categoría y aprobación |
| SLA | Motor de SLA | Objetivos de respuesta y resolución |
| Propietario | Catálogo y directorio | Persona accountable |
| Dependencia | CMDB | CI relacionado |
| Conocimiento | KB | Artículo vinculado |

El catálogo debe ser legible por el usuario y consistente con la herramienta. Si el portal muestra “Soporte general” y el catálogo tiene ocho servicios, la clasificación se pierde.

## 8. Diagnóstico de problemas del catálogo y del Service Desk

| Síntoma | Causa probable | Acción |
|---|---|---|
| El usuario no encuentra el servicio | Nombres técnicos o búsqueda deficiente | Usar lenguaje del usuario y sinónimos |
| Muchas solicitudes “otros” | Catálogo incompleto | Revisar los tickets y agregar ofertas |
| El SLA no se aplica | Servicio no vinculado al motor de SLA | Corregir la configuración |
| El ticket se pierde | Sin propietario o cola | Asignar responsable y alerta |
| El agente reclasifica todo | Formulario ambiguo | Simplificar y agregar guía |
| Duplicados | Canales sin registro único | Integrar correo, chat y teléfono |
| Usuarios evitan el portal | Experiencia lenta | Medir pasos y mejorar |
| Conocimiento desactualizado | Sin revisión | Asignar propietario y fecha |

## 9. Buenas prácticas y seguridad

- Escribir para el usuario, no para el administrador.
- Un servicio debe tener un propietario identificable.
- No prometer 24x7 si no hay guardia.
- Separar incidente, solicitud, problema y cambio.
- Publicar solo servicios que TI puede sostener.
- Revisar el catálogo al menos cada seis meses o cuando cambie el servicio.
- Incluir requisitos de seguridad y aprobaciones desde el diseño.
- No exponer información interna, credenciales ni rutas en el catálogo.
- Medir adopción y calidad, no solo cantidad de fichas.
- Alinear el catálogo con la CMDB y con los contratos de proveedores.

## 10. Errores que debe evitar un profesional

1. Crear un catálogo de tecnologías en lugar de servicios.
2. Copiar un catálogo de Internet sin adaptarlo a Andes Soluciones.
3. Publicar un SLA sin horario, exclusiones ni medición.
4. Dejar un servicio sin propietario.
5. Usar el catálogo como inventario de servidores.
6. Prometer tiempos que el equipo no puede cumplir.
7. Ocultar el procedimiento de solicitud en un documento interno.
8. No capacitar al Service Desk en los servicios nuevos.
9. Cambiar el catálogo sin actualizar el portal y la herramienta.
10. Confundir “Service Desk” con “Help Desk” y perder el alcance de solicitudes.

## 11. Ejemplo práctico guiado: ficha de “Acceso a VPN”

| Campo | Contenido |
|---|---|
| ID | SRV-RED-002 |
| Servicio | Acceso remoto seguro a la red corporativa |
| Descripción | Permite acceder a los recursos autorizados de Andes Soluciones desde fuera de la oficina mediante VPN aprobada |
| Audiencia | Colaboradores con equipo corporativo y autorización del jefe |
| Propietario | Jefatura de Redes |
| Criticidad | Alta |
| Horario | Soporte 8x5; incidentes P1 24x7 |
| Canales | Portal de autoservicio y teléfono |
| Ofertas | Alta de VPN, renovación, baja, soporte de conexión |
| Requisitos | Equipo corporativo, MFA activo, aprobación del jefe |
| Aprobaciones | Jefe directo; seguridad para accesos privilegiados |
| Procedimiento | Validar identidad, crear perfil, entregar instructivo, probar conexión |
| Dependencias | Firewall, autenticación, proveedor de Internet |
| SLA | P1 15 min de respuesta y 4 h de restauración; solicitud 8 h hábiles |
| Conocimiento | KB-VPN-001, KB-VPN-002 |
| Revisión | 2026-12-11 |

La ficha es útil porque un agente nuevo puede responder qué es, quién lo autoriza, cuánto tarda y dónde está el instructivo. Si no puede responder esas preguntas, la ficha no está terminada.

## 12. Preguntas de repaso

1. ¿Qué diferencia hay entre utilidad y garantía de un servicio?
2. ¿Qué aporta ITSM que no aporta la administración de infraestructura?
3. ¿Cuál es la diferencia práctica entre Help Desk y Service Desk?
4. ¿Cuáles son los componentes del SVS de ITIL 4?
5. ¿Qué significan las cuatro dimensiones?
6. ¿Por qué un catálogo no debe ser una lista de servidores?
7. ¿Qué campos mínimos debe tener una ficha de servicio?
8. ¿Qué roles intervienen en un incidente mayor?
9. ¿Por qué el canal no debe cambiar el proceso?
10. ¿Cómo se verifica que una ficha de servicio es usable?

## 13. Referencias

- [ITIL 4](https://www.peoplecert.org/business/ITIL/itil-4) — PeopleCert. Consultado: 2026-12-11.
- [ITIL 4 Foundation](https://www.peoplecert.org/business/ITIL/itil-4) — Certificación y marco. Consultado: 2026-12-11.
- [ISO/IEC 20000-1:2018](https://www.iso.org/standard/70636.html) — Norma de gestión de servicios. Consultado: 2026-12-11.
- [GLPI documentation](https://glpi-project.org/documentation/) — Documentación oficial. Consultado: 2026-12-11.
- [Jira Service Management](https://www.atlassian.com/software/jira/service-management) — Atlassian. Consultado: 2026-12-11.
- [Zammad documentation](https://docs.zammad.org/) — Documentación oficial. Consultado: 2026-12-11.
