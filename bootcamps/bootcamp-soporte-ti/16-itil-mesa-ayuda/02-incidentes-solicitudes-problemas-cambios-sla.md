# Lección 02 — Incidentes, solicitudes, problemas, cambios, SLA y KPI

## Introducción y objetivos

La mesa de ayuda recibe casos muy distintos: un usuario sin correo, una solicitud de acceso, un fallo que se repite cada semana y una actualización programada del servidor de archivos. Si todos se tratan igual, se mezclan prioridades, se pierden aprobaciones y se incumplen compromisos. Esta lección separa los flujos y define cómo se clasifican, priorizan, escalan, resuelven y miden.

Al terminar, el estudiante podrá:

1. Distinguir incidente, solicitud, problema y cambio con ejemplos.
2. Ejecutar el ciclo de vida de un incidente, incluido un incidente mayor.
3. Construir una matriz de impacto y urgencia y asignar prioridad.
4. Definir SLA, OLA y contrato de respaldo, con horarios y exclusiones.
5. Calcular MTTR, MTTA, cumplimiento de SLA, FCR, backlog y reapertura.
6. Escalar de forma funcional y jerárquica con evidencia.
7. Aprobar y ejecutar un cambio con riesgo, ventana y reversión.
8. Cerrar un ticket con verificación y documentación reutilizable.
9. Interpretar un tablero de KPI sin caer en métricas engañosas.

## 1. El ciclo del ticket

```mermaid
stateDiagram-v2
    [*] --> Nuevo
    Nuevo --> Asignado
    Asignado --> EnProgreso
    EnProgreso --> Pendiente
    Pendiente --> EnProgreso
    EnProgreso --> Resuelto
    Resuelto --> Cerrado
    Resuelto --> Reabierto
    Reabierto --> EnProgreso
    Cerrado --> [*]
```

Estados habituales:

| Estado | Significado | Regla |
|---|---|---|
| Nuevo | Registrado, sin responsable | Debe asignarse en el tiempo de respuesta |
| Asignado | Tiene responsable | Puede seguir en cola |
| En progreso | Se está trabajando | Requiere nota de avance |
| Pendiente | Espera al usuario o a un proveedor | Debe indicar motivo y próximo paso |
| Resuelto | Solución aplicada, falta confirmar | No es el estado final |
| Cerrado | Usuario confirmó o venció el plazo | Requiere notas y categoría |
| Reabierto | El problema volvió | Vuelve al flujo, no crea otro ticket sin motivo |

“Pendiente” no es un basurero. Un ticket pendiente sin fecha de seguimiento es un ticket olvidado.

## 2. Incidentes

Un incidente es una interrupción no planificada de un servicio o una reducción de su calidad. El propósito de la gestión de incidentes es minimizar el impacto negativo restaurando el servicio normal lo antes posible. No es encontrar la causa raíz; eso corresponde a problemas.

Ejemplos:

- El correo no está disponible para toda la sede.
- Un usuario no puede iniciar sesión porque su cuenta está bloqueada.
- La impresora de facturación no imprime.
- La VPN se desconecta cada cinco minutos.
- El ERP responde con lentitud.

### Incidente mayor

Un incidente mayor es un incidente con impacto crítico que requiere coordinación especial, comunicación frecuente y recursos dedicados. Los criterios los define la organización; por ejemplo:

- Servicio crítico caído para más de 30 usuarios.
- Afectación a facturación, pagos o atención al cliente.
- Pérdida o exposición de datos.
- Ataque de seguridad en curso.
- Caída de una sede completa.

No todo P1 es automáticamente un incidente mayor, pero en la práctica suelen coincidir. El incidente mayor activa:

- Un incident manager o coordinador.
- Una sala de crisis o puente de comunicación.
- Un registro único y una línea de tiempo.
- Actualizaciones a intervalos fijos.
- Escalamiento a proveedores y a la jefatura.
- Revisión posterior al incidente.

### Flujo de incidente

```mermaid
flowchart TD
    A[Usuario detecta o reporta] --> B[Registrar en el canal único]
    B --> C[Clasificar servicio y categoría]
    C --> D[Evaluar impacto y urgencia]
    D --> E[Asignar prioridad P1-P4]
    E --> F{¿Se resuelve en L1?}
    F -->|Sí| G[Aplicar solución y verificar]
    F -->|No| H[Escalar a L2/L3 con evidencia]
    H --> G
    E -->|P1 o mayor| I[Activar incidente mayor]
    I --> J[Coordinador, sala de crisis y comunicación]
    J --> H
    G --> K{¿Usuario confirma?}
    K -->|No| H
    K -->|Sí| L[Cerrar ticket y documentar]
    L --> M[Actualizar base de conocimiento]
    L --> N[Evaluar problema si se repite]
```

### Resolución, workaround y cierre

- **Workaround**: solución temporal que restaura el servicio sin eliminar la causa.
- **Resolución**: el servicio funciona y el usuario confirma.
- **Cierre**: se documenta, se clasifica y se confirma que no hay reapertura inmediata.

No se cierra un incidente solo porque el técnico reinició el servicio. Se verifica la función con el usuario, se revisa el monitoreo y se registra qué se hizo.

## 3. Solicitudes de servicio

Una solicitud es un pedido predefinido y habitual de un usuario, distinto de una falla. Forma parte del catálogo de servicios y suele tener aprobación y un procedimiento de cumplimiento.

Ejemplos:

- Crear un buzón compartido.
- Dar acceso a una carpeta o a Teams.
- Entregar un equipo para un nuevo empleado.
- Instalar software autorizado.
- Restablecer una contraseña tras verificar identidad.
- Solicitar una VPN.

| Criterio | Incidente | Solicitud |
|---|---|---|
| Origen | Algo se rompió o degradó | El usuario pide algo previsto |
| Objetivo | Restaurar el servicio | Entregar el servicio solicitado |
| Catálogo | Servicio afectado | Oferta concreta |
| Aprobación | Normalmente no | Según la oferta y el riesgo |
| SLA | Respuesta y restauración | Respuesta y cumplimiento |
| Ejemplo | “No puedo enviar correo” | “Necesito un buzón compartido” |

Una solicitud que requiere un cambio de infraestructura puede generar un cambio, pero no se convierte en incidente. Si el usuario no puede trabajar porque la solicitud está detenida, se evalúa el impacto, no se reclasifica automáticamente.

## 4. Problemas

Un problema es una causa real o potencial de uno o más incidentes. La gestión de problemas busca reducir la probabilidad y el impacto de los incidentes identificando causas y gestionando workarounds y errores conocidos.

- **Problema reactivo**: se abre después de varios incidentes o de un incidente mayor.
- **Problema proactivo**: se abre por análisis de tendencias, monitoreo o riesgo, antes de que ocurra el fallo.
- **Error conocido**: problema con causa identificada y workaround documentado.
- **KEDB**: base de errores conocidos, integrada o vinculada a la base de conocimiento.

Un ticket de problema debe responder:

1. ¿Qué incidentes lo originan?
2. ¿Cuál es el impacto y la frecuencia?
3. ¿Qué se sabe de la causa?
4. ¿Existe workaround?
5. ¿Qué cambio se necesita para eliminarlo?
6. ¿Quién es el responsable y cuál es la fecha objetivo?

No se abre un problema por cada incidente. Se abre cuando hay recurrencia, impacto alto, riesgo o una causa que merece investigación. El problema no reemplaza la resolución del incidente: el usuario necesita trabajar ahora.

## 5. Cambios y change enablement

Un cambio es una adición, modificación o eliminación de algo que puede afectar servicios. La práctica de change enablement busca maximizar los cambios exitosos evaluando riesgos, autorizando y gestionando la agenda.

Tipos:

| Tipo | Definición | Aprobación |
|---|---|---|
| Estándar | Bajo riesgo, repetible y preautorizado | Procedimiento definido; no requiere CAB cada vez |
| Normal | Riesgo evaluado caso a caso | Autoridad de cambio o CAB según impacto |
| Emergencia | Necesario para restaurar un servicio o contener un incidente | Aprobación expedita y registro posterior |

El CAB (Change Advisory Board) no es obligatorio en ITIL 4, pero muchas organizaciones lo mantienen. ITIL 4 prefiere hablar de autoridad de cambio y modelos de cambio proporcionados al riesgo.

### Flujo de cambio

```mermaid
flowchart TD
    A[Solicitud de cambio] --> B[Registrar y clasificar]
    B --> C{¿Es estándar?}
    C -->|Sí| D[Ejecutar procedimiento preaprobado]
    C -->|No| E[Evaluar riesgo, impacto y dependencias]
    E --> F{¿Es emergencia?}
    F -->|Sí| G[Aprobación expedita]
    F -->|No| H[Autoridad de cambio o CAB]
    H --> I{¿Aprobado?}
    I -->|No| J[Rechazar o devolver al solicitante]
    I -->|Sí| K[Programar ventana y plan de reversión]
    G --> K
    D --> K
    K --> L[Implementar]
    L --> M[Verificar servicio y actualizar CMDB]
    M --> N{¿Resultado correcto?}
    N -->|No| O[Ejecutar rollback y abrir incidente]
    N -->|Sí| P[Cerrar y realizar PIR]
    J --> P
    O --> P
```

Todo cambio normal debe tener:

- Descripción y justificación.
- Servicios y CI afectados.
- Riesgo e impacto.
- Plan de implementación.
- Plan de verificación.
- Plan de reversión probado.
- Ventana y responsable.
- Comunicación a usuarios.
- Criterio de éxito.

La revisión posterior a la implementación (PIR) compara lo planificado con lo ocurrido y deja lecciones. No se hace para culpar a nadie; se hace para mejorar el siguiente cambio.

## 6. Activos, configuración y conocimiento

| Concepto | Enfoque | Ejemplo |
|---|---|---|
| Activo | Valor financiero y ciclo de vida | Laptop asignada a un usuario |
| CI | Elemento que sostiene un servicio | Servidor, base de datos, aplicación, certificado |
| CMDB | Relación entre CI y servicios | ERP depende de servidor, base de datos y red |
| Base de conocimiento | Soluciones y diagnóstico | “Cómo restablecer una VPN” |

La CMDB no necesita registrar cada cable. Debe contener los CI que permiten evaluar impacto: si falla el servidor de base de datos, qué servicios se afectan y a quién avisar.

La base de conocimiento debe tener artículos verificados, con propietario, fecha de revisión y enlaces a los servicios. Un artículo duplicado o desactualizado es peor que no tener artículo, porque induce a errores.

## 7. SLA, OLA y contrato de respaldo

- **SLA**: acuerdo entre el proveedor de servicios y el cliente sobre el nivel de servicio.
- **OLA**: acuerdo interno entre áreas del proveedor para sostener el SLA.
- **UC**: contrato con un proveedor externo que respalda una parte del servicio.
- **SLR**: requisito de nivel de servicio del cliente, insumo para negociar el SLA.

Un SLA útil debe definir:

1. Servicio y alcance.
2. Usuarios o áreas cubiertas.
3. Horario de cobertura.
4. Tiempo de primera respuesta.
5. Tiempo de resolución o restauración.
6. Disponibilidad y ventana de medición.
7. Exclusiones: mantenimiento aprobado, fuerza mayor, red del cliente.
8. Fórmula de cálculo y fuente de datos.
9. Reporte y revisión.
10. Consecuencias del incumplimiento.

### Ejemplo de SLA de Andes Soluciones

| Prioridad | Criterio | Primera respuesta | Actualización | Resolución o restauración | Cobertura |
|---|---|---|---|---|---|
| P1 | Servicio crítico caído o impacto masivo | 15 min | Cada 30 min | 4 h | 24x7 |
| P2 | Impacto alto en un área o usuario clave | 30 min | Cada 2 h | 8 h hábiles | 8x5 |
| P3 | Impacto medio, workaround disponible | 4 h hábiles | Diaria | 3 días hábiles | 8x5 |
| P4 | Impacto bajo o consulta | 8 h hábiles | Cada 2 días | 5 días hábiles | 8x5 |

Disponibilidad:

| Servicio | Objetivo mensual | Tiempo no disponible permitido en 30 días |
|---|---|---|
| Correo y autenticación | 99.9 % | 43 min 12 s |
| ERP | 99.5 % | 3 h 36 min |
| Portal de soporte | 99.0 % | 7 h 12 min |

Fórmula:

```text
Disponibilidad % = (Tiempo acordado - Tiempo no disponible) / Tiempo acordado × 100
```

Si el SLA excluye mantenimiento planificado, la ventana se descuenta del tiempo acordado y se documenta. No se puede cambiar la fórmula después del incidente para que el número cierre.

## 8. Prioridad: impacto y urgencia

- **Impacto**: cuántos usuarios, servicios o procesos de negocio se afectan.
- **Urgencia**: cuánto puede esperar el usuario o el negocio.
- **Prioridad**: orden de atención que combina ambos.

| Impacto \ Urgencia | Crítica (4) | Alta (3) | Media (2) | Baja (1) |
|---|---|---|---|---|
| Crítico (4) | P1 | P1 | P2 | P3 |
| Alto (3) | P1 | P2 | P3 | P4 |
| Medio (2) | P2 | P3 | P3 | P4 |
| Bajo (1) | P3 | P4 | P4 | P4 |

La matriz debe estar aprobada por la organización. El agente puede ajustar la prioridad con justificación, pero no debe inventar una categoría para saltarse la cola.

Ejemplo:

- Toda la sede sin correo: impacto crítico, urgencia crítica → P1.
- Un usuario sin correo: impacto bajo, urgencia alta → P4 o P3 según el negocio.
- Facturación no puede emitir comprobantes: impacto alto, urgencia crítica → P1.
- Un usuario necesita un software no urgente: impacto bajo, urgencia baja → P4.

## 9. KPI y métricas

| Indicador | Fórmula | Qué mide |
|---|---|---|
| MTTA | Suma de (primera respuesta - creación) / tickets respondidos | Velocidad de reacción |
| MTTR | Suma de (resolución - creación) / tickets resueltos | Velocidad de resolución |
| Cumplimiento SLA | Tickets dentro de meta / tickets elegibles × 100 | Calidad del compromiso |
| FCR | Resueltos en el primer contacto / total × 100 | Eficiencia del primer nivel |
| Backlog | Tickets abiertos al final del periodo | Presión operativa |
| Reapertura | Tickets reabiertos / tickets cerrados × 100 | Calidad del cierre |
| CSAT | Respuestas satisfechas / respuestas × 100 | Percepción del usuario |
| Volumen | Tickets creados en el periodo | Demanda |
| Antigüedad | Días del ticket abierto más antiguo | Riesgo de olvido |
| Costo por ticket | Costo operativo / tickets atendidos | Eficiencia económica |

MTTR es ambiguo: puede significar tiempo medio de reparación o de resolución. La organización debe escribir cuál usa. En este módulo se usa “tiempo desde la creación hasta la resolución”.

Las métricas se interpretan juntas. Un MTTR bajo con reapertura alta indica cierres apresurados. Un SLA alto con CSAT bajo indica que se cumple el papel pero no se resuelve la experiencia.

## 10. Escalamiento y comunicación

**Escalamiento funcional**: se transfiere a alguien con más conocimiento o acceso. **Escalamiento jerárquico**: se informa a una jefatura para destrabar recursos, aprobar o gestionar el impacto.

Antes de escalar:

- Confirmar que el caso no se resuelve en el nivel actual.
- Adjuntar evidencia: mensajes, hora, usuario afectado, pruebas realizadas.
- Explicar la hipótesis y lo que ya se descartó.
- Indicar el impacto y el tiempo comprometido.
- Evitar “lo revisé y no funciona” sin detalle.

Durante un incidente mayor:

- Una persona coordina y otra comunica; no se mezclan.
- Se informa qué se sabe, qué no se sabe, el impacto, el workaround y el próximo update.
- No se especula con causas ni se prometen fechas sin respaldo.
- Se usa un único canal oficial.
- Se actualiza aunque no haya novedades: “seguimos investigando, próximo aviso a las 10:30”.

## 11. Cierre y documentación

Criterios de cierre:

1. El usuario confirma que puede trabajar.
2. El monitoreo muestra el servicio estable.
3. La causa inmediata o el workaround está documentado.
4. La categoría, el servicio y el CI son correctos.
5. Se registró el tiempo y las acciones.
6. Se actualizó o creó el artículo de conocimiento si aporta.
7. Se programó el problema o cambio si corresponde.

Nota de cierre deficiente: “Se reinició el servicio y quedó OK”.

Nota de cierre útil:

```text
08:12 Se confirma caída del servicio Spooler en SRV-PRINT01.
08:15 Se valida cola detenida y error 1053 en el visor de eventos.
08:20 Se reinicia el servicio; la cola procesa 12 trabajos retenidos.
08:25 Prueba de impresión desde PC-FACTURACION-02: correcta.
08:30 Usuario confirma impresión y se cierra. Se abre problema por recurrencia.
```

La nota debe permitir que otra persona reconstruya qué pasó sin preguntar.

## 12. Procedimiento paso a paso: incidente P1

**Objetivo**: restaurar un servicio crítico, comunicar con transparencia y dejar evidencia.

**Requisitos**: guardia, acceso a monitoreo, lista de contactos, plantilla de comunicación, autoridad para escalar y acceso a la herramienta.

**Pasos**:

1. Validar el reporte y confirmar el impacto real.
2. Registrar el ticket y declarar incidente mayor si corresponde.
3. Asignar un incident manager y un comunicador.
4. Abrir el puente o sala de crisis.
5. Reunir evidencia: hora, servicios, usuarios, cambios recientes, errores.
6. Aplicar diagnóstico y workaround; no esperar la causa raíz para restaurar.
7. Escalar a L2/L3 o al proveedor con evidencia.
8. Comunicar el primer estado en menos de 30 minutos.
9. Actualizar cada 30 minutos o cuando cambie el estado.
10. Verificar la restauración con el usuario y el monitoreo.
11. Cerrar el incidente y programar la revisión posterior.
12. Abrir problema o cambio si la causa no está resuelta.

**Verificación**:

- Servicio disponible y monitoreo en verde.
- Usuario o área confirma la operación.
- Ticket con línea de tiempo y comunicación.
- Responsable del problema o cambio asignado.
- Revisión posterior agendada.

**Errores esperados**: declarar P1 sin impacto real, no comunicar, cambiar la prioridad para cumplir el SLA, cerrar antes de estabilizar y no documentar el workaround.

## 13. Herramientas y campos del ticket

| Campo | Uso |
|---|---|
| ID | Identificador único |
| Servicio | Servicio del catálogo afectado |
| Categoría | Clasificación operativa |
| Impacto y urgencia | Base de la prioridad |
| Prioridad | P1 a P4 |
| Estado | Nuevo, asignado, en progreso, pendiente, resuelto, cerrado |
| Grupo asignado | Cola responsable |
| CI | Elemento de configuración afectado |
| SLA | Objetivos aplicables |
| Línea de tiempo | Notas con hora y autor |
| Adjuntos | Capturas, logs, evidencia |
| KB | Artículo relacionado |
| Problema/cambio | Vínculos |

La herramienta no arregla un proceso mal definido. Si los campos no se usan o se llenan con valores genéricos, los reportes no sirven.

## 14. Diagnóstico de problemas del proceso

| Síntoma | Causa probable | Acción |
|---|---|---|
| Prioridades en disputa | Matriz desconocida | Publicar criterios y capacitar |
| SLA incumplido | Capacidad o metas irreales | Analizar volumen, tiempos y dotación |
| Tickets estancados en pendiente | Sin seguimiento | Alertas y fecha de próximo paso |
| Incidentes repetidos | Sin gestión de problemas | Abrir problema y buscar causa |
| Cambios fallidos | Riesgo mal evaluado | Plan de reversión y PIR |
| Cierres reabiertos | Falta de verificación | Confirmar con el usuario |
| Comunicación caótica | Sin rol de comunicador | Asignar y usar plantilla |
| Métricas contradictorias | Definiciones distintas | Documentar fórmula y fuente |

## 15. Buenas prácticas y seguridad

- Clasificar antes de priorizar; priorizar antes de asignar.
- Verificar la identidad antes de cambiar accesos.
- No incluir contraseñas, tokens ni datos sensibles en el ticket.
- Documentar con hora y resultado, no con opiniones.
- No prometer fechas sin confirmar con el equipo técnico.
- Usar el workaround cuando el usuario necesita operar, aunque la causa siga abierta.
- Revisar la lista de cambios antes de implementar.
- Hacer PIR de cambios fallidos y de incidentes mayores.
- Medir la calidad del cierre, no solo el volumen.
- Proteger la información del usuario y respetar la retención.

## 16. Errores que debe evitar un profesional

1. Convertir toda solicitud en incidente para saltarse aprobaciones.
2. Cambiar la prioridad sin justificación.
3. Cerrar sin confirmación del usuario.
4. Reiniciar un servicio crítico sin evaluar dependencias.
5. Aprobar un cambio sin plan de reversión.
6. Usar un cambio de emergencia para evitar el proceso normal.
7. Documentar “se solucionó” sin decir qué se hizo.
8. No comunicar durante un P1.
9. Medir SLA solo con tickets que se cerraron a tiempo.
10. Abrir un problema y dejarlo sin dueño ni fecha.

## 17. Ejemplo práctico: cálculo de KPI

| Ticket | Prioridad | Creación | Primera respuesta | Resolución | ¿Cumple? |
|---|---|---|---|---|---|
| T1 | P1 | 08:00 | 08:10 | 11:30 | Sí |
| T2 | P2 | 09:00 | 09:25 | 16:00 | Sí |
| T3 | P3 | 10:00 | 13:30 | Día siguiente 12:00 | Sí |
| T4 | P1 | 14:00 | 14:30 | 19:30 | No |
| T5 | P4 | 15:00 | Día siguiente 09:00 | Día siguiente 11:00 | Sí |
| T6 | P2 | 16:00 | 16:20 | 18:00 | Sí |

Cálculos en minutos:

```text
MTTA = (10 + 25 + 210 + 30 + 1080 + 20) / 6 = 229,17 min = 3,82 h
MTTR = (210 + 420 + 1560 + 330 + 1200 + 120) / 6 = 640 min = 10,67 h
Cumplimiento SLA = 5 / 6 × 100 = 83,3 %
```

T4 incumple respuesta y resolución de P1. T5 tiene una primera respuesta de 18 horas calendario, pero cae dentro de las 8 horas hábiles si el horario termina a las 17:00 y se reanuda a las 08:00. Por eso el SLA debe declarar si mide horas calendario u horas hábiles.

## 18. Preguntas de repaso

1. ¿Cuál es la diferencia entre incidente y problema?
2. ¿Cuándo una solicitud genera un cambio?
3. ¿Qué caracteriza a un cambio estándar?
4. ¿Qué debe contener un plan de reversión?
5. ¿Qué diferencia hay entre SLA, OLA y UC?
6. ¿Cómo se calcula la disponibilidad mensual?
7. ¿Qué significa MTTR y por qué es ambiguo?
8. ¿Qué indica un SLA alto con reapertura alta?
9. ¿Cuándo se escala de forma jerárquica?
10. ¿Qué debe tener una nota de cierre útil?

## 19. Referencias

- [ITIL 4](https://www.peoplecert.org/business/ITIL/itil-4) — PeopleCert. Consultado: 2026-12-11.
- [ISO/IEC 20000-1:2018](https://www.iso.org/standard/70636.html) — Norma de gestión de servicios. Consultado: 2026-12-11.
- [GLPI documentation](https://glpi-project.org/documentation/) — Documentación oficial. Consultado: 2026-12-11.
- [Jira Service Management](https://www.atlassian.com/software/jira/service-management) — Atlassian. Consultado: 2026-12-11.
- [ServiceNow ITSM](https://www.servicenow.com/products/itsm.html) — ServiceNow. Consultado: 2026-12-11.
- [Zammad documentation](https://docs.zammad.org/) — Documentación oficial. Consultado: 2026-12-11.
- [Freshservice](https://www.freshworks.com/freshservice/) — Freshworks. Consultado: 2026-12-11.
