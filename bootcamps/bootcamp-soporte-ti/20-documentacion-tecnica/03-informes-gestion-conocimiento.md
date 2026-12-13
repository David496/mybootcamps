# Lección 03: Informes, gestión del conocimiento y comunicación

## Introducción y objetivos

Documentar no termina en guardar archivos. La documentación debe comunicar: un informe que la jefatura no entiende no cambia decisiones, y un artículo de conocimiento que nadie encuentra no evita el siguiente ticket. Esta lección conecta la documentación con la comunicación profesional y con la gestión del conocimiento.

Al finalizar, el estudiante podrá:

- Redactar informes de mantenimiento, incidencias y cambios con datos verificables.
- Distinguir hechos, hipótesis, opiniones y recomendaciones.
- Adaptar el mismo contenido a una audiencia técnica y a una jefatura.
- Aplicar un análisis de causa raíz sin buscar culpables.
- Convertir tickets recurrentes en artículos de base de conocimiento.
- Definir métricas útiles y evitar métricas decorativas.

## Por qué importan los informes

Un informe de TI tiene tres funciones:

1. **Informar**: qué pasó, qué se hizo y cuál es el estado.
2. **Demostrar**: evidenciar cumplimiento, control y uso de recursos.
3. **Decidir**: proponer acciones, prioridades o inversiones.

Cuando el informe se limita a listar tickets, la jefatura no puede decidir. Cuando exagera o inventa datos, pierde credibilidad. Un buen informe es breve, verificable y orientado a la acción.

## Tipos de informe

| Informe | Cuándo se usa | Audiencia | Extensión típica |
|---|---|---|---|
| Informe mensual de mantenimiento | Cierre de mes | Jefatura y operación | 1 a 4 páginas |
| Informe de incidencia | Después de un incidente relevante | Jefatura, seguridad, operación | 1 a 3 páginas |
| Análisis de causa raíz | Incidente mayor o recurrente | Técnicos y jefatura | 2 a 5 páginas |
| Informe de cambio | Cierre de un cambio significativo | Aprobador y operación | 1 página |
| Resumen ejecutivo | Reunión de dirección | Gerencia | Media página |
| Artículo de conocimiento | Reutilización de una solución | Mesa de ayuda | Variable |

No todos los incidentes requieren un RCA formal. Aplique criterio: impacto, duración, recurrencia, costo, riesgo de seguridad o exigencia contractual.

## Métricas que aportan

| Métrica | Fórmula | Qué mide | Cuidado |
|---|---|---|---|
| Volumen de tickets | Total del período | Demanda | No mide calidad por sí sola. |
| Cumplimiento de SLA | Tickets dentro de SLA / tickets elegibles × 100 | Oportunidad | Excluya pausas acordadas. |
| MTTR | Suma de tiempo de resolución / tickets resueltos | Velocidad de reparación | Un promedio puede ocultar casos extremos. |
| MTTA | Suma de tiempo de primera atención / tickets atendidos | Capacidad de reacción | Depende del horario de servicio. |
| Resolución en primer contacto | Resueltos en primer contacto / total | Eficiencia de N1 | Requiere definición clara. |
| Backlog | Tickets abiertos al cierre | Trabajo acumulado | Mida también antigüedad. |
| Recurrencia | Incidentes con misma causa / total | Calidad de la solución | Requiere clasificación. |
| Disponibilidad | Tiempo operativo / tiempo planificado × 100 | Continuidad | Defina ventana y exclusión. |

No invente cifras. Si un dato no se mide, indique "no disponible" y proponga cómo obtenerlo. Un informe con datos incompletos y una explicación honesta es más útil que uno con cifras inventadas.

## Estructura de un informe

1. **Encabezado**: título, período, autor, fecha, versión y clasificación.
2. **Resumen ejecutivo**: tres a cinco puntos con lo esencial y la decisión requerida.
3. **Alcance**: qué servicios, sedes o equipos cubre.
4. **Datos del período**: métricas, comparación con el período anterior.
5. **Incidentes relevantes**: impacto, causa, acción y estado.
6. **Cambios realizados**: qué se cambió, cuándo y con qué autorización.
7. **Riesgos y observaciones**: lo que puede fallar o requiere atención.
8. **Acciones propuestas**: responsable, fecha y prioridad.
9. **Anexos**: tablas, capturas, enlaces y evidencia.

### Resumen ejecutivo

El resumen debe poder leerse solo. Empiece por la conclusión:

- "El servicio de archivos tuvo dos interrupciones de 40 y 25 minutos; la causa fue el agotamiento de espacio en el volumen de datos. Se amplió el volumen y se configuró una alerta al 80 %."
- "El cumplimiento de SLA fue del 92 %; los cinco tickets fuera de plazo corresponden a compras de repuestos."
- "Se requiere aprobar la renovación de la garantía del switch core antes del 2027-03-31."

Evite empezar con "En el presente informe se detalla...". La jefatura necesita la conclusión primero.

## Procedimiento: redactar un informe mensual

**Objetivo**: producir un informe claro, verificable y accionable.

1. Defina el período y los servicios incluidos.
2. Exporte los datos del sistema de tickets y del monitoreo.
3. Limpie duplicados y tickets de prueba.
4. Calcule las métricas con la misma fórmula que el mes anterior.
5. Identifique los cinco incidentes más relevantes por impacto, no solo por volumen.
6. Revise los cambios ejecutados y su resultado.
7. Separe hechos de interpretaciones.
8. Escriba el resumen ejecutivo al final, cuando ya tenga claro el mensaje.
9. Proponga acciones con responsable y fecha.
10. Revise ortografía, cifras y enlaces.
11. Clasifique el documento y envíelo por el canal autorizado.
12. Archive la versión final y registre la distribución.

### Plantilla completa de informe mensual

```markdown
# Informe mensual de soporte e infraestructura

## Control
| Campo | Valor |
|---|---|
| Período | AAAA-MM-01 a AAAA-MM-DD |
| Autor | Nombre |
| Área | TI |
| Versión | 1.0 |
| Fecha | AAAA-MM-DD |
| Clasificación | Uso interno |

## 1. Resumen ejecutivo
- Estado general del servicio.
- Incidente principal y su impacto.
- Decisión o aprobación requerida.

## 2. Alcance
Servicios, sedes y usuarios incluidos. Indicar exclusiones.

## 3. Indicadores del período
| Indicador | Valor | Período anterior | Tendencia |
|---|---|---:|---|
| Tickets recibidos | 0 | 0 | Estable |
| Tickets resueltos | 0 | 0 | Estable |
| Cumplimiento de SLA | 0 % | 0 % | Estable |
| MTTR | 0 h | 0 h | Estable |
| Backlog al cierre | 0 | 0 | Estable |

## 4. Incidentes relevantes
| ID | Fecha | Servicio | Impacto | Duración | Causa | Estado |
|---|---|---|---|---|---|---|

## 5. Cambios ejecutados
| ID | Fecha | Cambio | Riesgo | Resultado | Evidencia |
|---|---|---|---|---|---|

## 6. Riesgos y observaciones
- Riesgo, probabilidad, impacto y mitigación.

## 7. Acciones propuestas
| Acción | Responsable | Fecha | Prioridad | Estado |
|---|---|---|---|---|

## 8. Anexos
- Enlaces a tableros, capturas y documentos.
```

## Informe de incidencia y causa raíz

Un informe de incidencia responde:

- ¿Qué ocurrió?
- ¿A quién afectó y durante cuánto tiempo?
- ¿Cómo se detectó?
- ¿Qué se hizo para contener y resolver?
- ¿Cuál fue la causa?
- ¿Qué se hará para evitar que se repita?

### Plantilla de informe de incidencia

```markdown
# Informe de incidencia INC-XXXX

## 1. Resumen
Descripción en tres líneas: servicio, impacto, duración y estado.

## 2. Datos del incidente
| Campo | Valor |
|---|---|
| ID | INC-XXXX |
| Fecha y hora de inicio | AAAA-MM-DD HH:MM |
| Fecha y hora de detección | AAAA-MM-DD HH:MM |
| Fecha y hora de resolución | AAAA-MM-DD HH:MM |
| Servicios afectados | |
| Usuarios afectados | |
| Criticidad | Alta / Media / Baja |

## 3. Cronología
| Hora | Evento | Responsable |
|---|---|---|

## 4. Impacto
Descripción del impacto en usuarios, negocio, seguridad y cumplimiento.

## 5. Detección y respuesta
Cómo se detectó, quién respondió y qué acciones se tomaron.

## 6. Causa raíz
Hechos verificados. Separar causa raíz de factores contribuyentes.

## 7. Acciones correctivas y preventivas
| Acción | Responsable | Fecha | Estado |
|---|---|---|---|

## 8. Lecciones aprendidas
Qué funcionó, qué falló y qué se cambiará.

## 9. Evidencia
Logs, capturas, tickets y enlaces. Sin datos sensibles innecesarios.
```

### Análisis de causa raíz

El análisis de causa raíz busca condiciones del sistema, no culpables. Técnicas útiles:

- **Cinco porqués**: preguntar "¿por qué?" hasta llegar a una causa accionable.
- **Diagrama de Ishikawa**: agrupar causas en personas, procesos, tecnología, entorno.
- **Línea de tiempo**: ordenar eventos y detectar el detonante.
- **Árbol de fallos**: relacionar causas necesarias y suficientes.

Ejemplo:

1. ¿Por qué se cayó el servicio de archivos? Porque el volumen se llenó.
2. ¿Por qué se llenó? Porque los respaldos locales se acumularon.
3. ¿Por qué se acumularon? Porque la tarea de limpieza falló y nadie revisó el resultado.
4. ¿Por qué nadie lo revisó? Porque no había alerta ni verificación posterior.
5. ¿Por qué no había alerta? Porque el monitoreo solo cubría el servicio, no la capacidad.

Causa raíz: ausencia de monitoreo de capacidad y de verificación de la tarea de limpieza. La persona que ejecutó el cambio no es la causa; el sistema permitió que el fallo pasara inadvertido.

## Comunicación técnica y no técnica

| Audiencia | Le interesa | Lenguaje | Formato |
|---|---|---|---|
| Técnico | Cómo reproducir y corregir | Preciso, con comandos y evidencia | Detalle y enlaces |
| Mesa de ayuda | Cómo detectar y resolver | Síntomas, pasos, escalamiento | Runbook |
| Jefatura | Impacto, riesgo, costo y decisión | Claro, sin jerga innecesaria | Una página y anexos |
| Usuario | Qué hacer y a quién contactar | Simple y directo | Guía breve |
| Auditor | Evidencia y cumplimiento | Trazable y fechado | Registros y políticas |

### Traducir sin perder precisión

- "El servidor tiene un uso de disco del 98 %" se entiende.
- "El volumen está lleno y el servicio puede dejar de escribir" explica el impacto.
- "Se requiere ampliar el volumen en 200 GB o archivar datos" propone una acción.
- "El problema fue la red" es demasiado vago; "el enlace WAN perdió paquetes durante 12 minutos" es verificable.

Evite siglas sin explicar la primera vez. No use "caída" para un servicio degradado ni "todo bien" para un sistema sin monitoreo. Precise el alcance.

### Comunicación en crisis

Durante un incidente:

1. Informe el impacto antes que el detalle técnico.
2. Dé una hora de próxima actualización.
3. No especule sobre la causa.
4. Informe qué se está haciendo y qué necesita el usuario.
5. Cierre con un resumen y un informe posterior.

Un mensaje útil: "El acceso a la carpeta de Contabilidad está interrumpido desde las 09:10. Estamos trabajando en la restauración; la próxima actualización será a las 10:00. Mientras tanto, use la copia de solo lectura en SharePoint."

## Gestión del conocimiento

La base de conocimiento (KB) es un conjunto de artículos que permiten resolver problemas o ejecutar tareas sin volver a investigar. No es un archivo de documentos: es un servicio con búsqueda, dueño, revisión y métricas.

### Tipos de artículo

| Tipo | Ejemplo | Audiencia |
|---|---|---|
| Cómo hacer | Configurar el correo en el móvil | Usuario |
| Solución de error | Error 0x80070005 al abrir una carpeta | Mesa de ayuda |
| Referencia | Puertos y protocolos de telefonía | Técnicos |
| Diagnóstico | Pasos para aislar un problema de red | N1 y N2 |
| Política o proceso | Solicitud de acceso a un sistema | Usuarios |

### Principios de KCS

KCS (Knowledge-Centered Service) propone capturar el conocimiento durante el trabajo, no después:

- **Capturar**: convertir la solución del ticket en un artículo.
- **Estructurar**: usar un formato común y un título basado en el problema.
- **Reutilizar**: buscar antes de resolver y enlazar el artículo.
- **Mejorar**: actualizar el artículo cada vez que se usa.
- **Medir**: evaluar uso, reutilización y calidad.

No es necesario implementar KCS formalmente para aplicar la idea: cada solución repetible debe dejar un artículo y cada artículo debe enlazarse desde el ticket.

### Ciclo de vida de un artículo

```mermaid
flowchart LR
  A[Detección en ticket] --> B[Buscar artículo existente]
  B --> C{¿Existe?}
  C -- Sí --> D[Usar y mejorar]
  C -- No --> E[Crear borrador]
  E --> F[Revisión técnica]
  F --> G[Publicar]
  G --> D
  D --> H{¿Sigue vigente?}
  H -- No --> I[Actualizar o retirar]
  H -- Sí --> J[Mantener]
```

### Procedimiento: convertir un ticket en artículo

1. Confirme que el problema se resolvió y que la solución es reproducible.
2. Busque un artículo existente para no duplicar.
3. Defina el título como el síntoma del usuario: "No puedo iniciar sesión en Teams".
4. Incluya entorno, requisitos y alcance.
5. Describa los pasos con resultados esperados.
6. Agregue diagnóstico y escalamiento.
7. Elimine datos personales y credenciales.
8. Enlace el ticket de origen.
9. Revise con un técnico senior.
10. Publique, etiquete y enlace desde la plantilla de tickets.
11. Revise la vigencia cada seis meses o cuando cambie el servicio.

### Métricas de conocimiento

- Búsquedas y visitas por artículo.
- Artículos enlazados desde tickets resueltos.
- Reutilización: tickets resueltos usando un artículo.
- Deflection: consultas resueltas sin ticket, si el canal lo permite.
- Artículos obsoletos o sin dueño.
- Calidad percibida por el equipo.

No convierta las métricas en una competencia por cantidad de artículos. Un artículo excelente vale más que veinte copias desactualizadas.

## Comunicación con jefaturas

La jefatura no necesita todos los detalles; necesita entender el estado, el riesgo y la decisión. Use el formato:

- **Estado**: verde, ámbar o rojo, con criterio acordado.
- **Qué pasó**: una o dos frases.
- **Impacto**: usuarios, servicio, dinero o cumplimiento.
- **Qué se hizo**: acciones concretas.
- **Qué se necesita**: aprobación, recurso o decisión.
- **Cuándo**: fecha de próxima revisión.

Ejemplo de correo:

```text
Asunto: Estado del servicio de archivos - 2026-12-11

Estado: ámbar.
El servicio opera con normalidad desde las 11:20, tras una interrupción de 35 minutos por espacio insuficiente en el volumen de datos.
Se amplió el volumen y se activó una alerta al 80 %. Hoy se revisará la tarea de limpieza.
Se solicita aprobar la compra de 2 TB adicionales antes del 2027-01-15 para evitar recurrencia.
Responsable: Infraestructura. Próxima actualización: 2026-12-12.
```

Este formato es más útil que un hilo de veinte mensajes técnicos. Guarde el detalle en el informe o en el ticket.

## Seguridad y confidencialidad

- Clasifique el informe antes de distribuirlo.
- Enmascare nombres de usuarios, correos, teléfonos y datos de salud.
- No incluya capturas con credenciales, tokens o información de clientes.
- Envíe solo a quienes necesitan saberlo.
- Use enlaces con permisos en lugar de adjuntos masivos.
- Conserve la evidencia el tiempo definido por la política.
- No atribuya fallas a personas en informes públicos.
- Revise la información antes de publicarla en una wiki abierta.

## Errores que debe evitar un profesional

1. Presentar una lista de tickets sin interpretación.
2. Inventar métricas o comparar períodos con criterios distintos.
3. Mezclar hechos, hipótesis y opiniones sin etiquetarlos.
4. Escribir un RCA que termina en "error humano" sin analizar el sistema.
5. Enviar un informe de 20 páginas a una jefatura que necesita una página.
6. Publicar un artículo con datos del cliente o contraseñas.
7. Crear artículos duplicados que compiten en la búsqueda.
8. No enlazar la KB desde el ticket.
9. Comunicar una causa antes de confirmarla.
10. Prometer una fecha sin validar con el proveedor.

## Ejemplo práctico guiado

**Situación**: en noviembre, Andes Soluciones S.A.C. recibió 142 tickets, resolvió 138 y cerró con 12 abiertos. Cinco tickets incumplieron el SLA por compra de repuestos. Hubo dos incidentes de red y uno de correo. La jefatura pide un informe de una página.

**Desarrollo**:

1. Se exportan los tickets y se excluyen 4 pruebas.
2. Se calcula el cumplimiento de SLA con la definición acordada.
3. Se identifican los incidentes por impacto: correo (2 horas, 40 usuarios), red de sede secundaria (45 minutos, 18 usuarios), impresión (sin impacto crítico).
4. Se revisan los cambios: actualización de firmware del firewall y ampliación de disco del servidor de archivos.
5. Se escribe el resumen ejecutivo con la decisión requerida: aprobar repuestos para reducir incumplimientos.
6. Se anexa la tabla de tickets y el detalle de los incidentes.
7. Se envía a la jefatura y se archiva la versión final.

**Resultado**: el informe explica qué pasó, qué se hizo y qué se necesita. Las cifras son de ejemplo y deben reemplazarse por datos reales del sistema.

## Preguntas de repaso

1. ¿Cuál es la diferencia entre un informe mensual y un informe de incidencia?
2. ¿Qué debe contener un resumen ejecutivo?
3. ¿Cómo se calcula el cumplimiento de SLA y qué exclusiones deben definirse?
4. ¿Por qué el MTTR promedio puede ocultar un problema?
5. ¿Qué diferencia hay entre causa raíz y factor contribuyente?
6. ¿Cómo se adapta un mismo incidente a una audiencia técnica y a una jefatura?
7. ¿Qué hace que un artículo de KB sea reutilizable?
8. ¿Cómo se evita duplicar artículos?
9. ¿Qué métricas de conocimiento son útiles y cuáles pueden distorsionar?
10. ¿Qué información no debe incluirse en un informe distribuido?

## Referencias

- [ITIL 4 Foundation](https://www.peoplecert.org/browse-certifications/it-governance-and-service-management/ITIL-1) — Documentación oficial. Consultado: 2026-12-11.
- [NIST SP 800-61 Rev. 2: Computer Security Incident Handling Guide](https://csrc.nist.gov/pubs/sp/800/61/r2/final) — Documentación oficial. Consultado: 2026-12-11.
- [NIST SP 800-53 Rev. 5](https://csrc.nist.gov/pubs/sp/800/53/r5/final) — Documentación oficial. Consultado: 2026-12-11.
- [Google SRE Book](https://sre.google/sre-book/table-of-contents/) — Documentación oficial. Consultado: 2026-12-11.
- [Diátaxis Documentation Framework](https://diataxis.fr/) — Marco de documentación. Consultado: 2026-12-11.
- [Microsoft Writing Style Guide](https://learn.microsoft.com/en-us/style-guide/welcome/) — Documentación oficial. Consultado: 2026-12-11.
- [Autoridad Nacional de Protección de Datos Personales](https://www.gob.pe/anpd) — Entidad oficial. Consultado: 2026-12-11.

## Navegación

- [Volver al README del módulo](README.md)
- [Lección 02: SOP, Markdown y Mermaid](02-sop-markdown-mermaid.md)
- [Laboratorio del módulo](LABORATORIO.md)
