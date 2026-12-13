# Lección 04 — Escalamiento, informes y gestión del conocimiento

## Introducción

Un incidente bien diagnosticado puede perderse en una transferencia mal hecha. El escalamiento no es “pasar el ticket a otro”; es entregar un caso con contexto, evidencia y una pregunta concreta. Del mismo modo, un informe técnico no es una lista de comandos: es un documento que permite a otra persona entender qué pasó, qué se hizo y cómo se evita que vuelva a ocurrir.

Esta lección cubre los criterios de escalamiento, el handoff estructurado, la redacción de informes, las plantillas de base de conocimiento, la gestión de problemas recurrentes y las métricas de la mesa de ayuda. El objetivo es que el conocimiento generado en cada incidente se convierta en capacidad reutilizable para el equipo.

## Objetivos de aprendizaje

Al finalizar la lección, el estudiante podrá:

1. Decidir cuándo escalar y a qué nivel.
2. Preparar un paquete de evidencia completo.
3. Realizar un handoff claro y verificable.
4. Redactar un informe técnico con estructura profesional.
5. Escribir un resumen ejecutivo para audiencia no técnica.
6. Crear un artículo de base de conocimiento reutilizable.
7. Distinguir incidente, problema, known error y cambio.
8. Identificar problemas recurrentes y proponer acciones preventivas.
9. Medir la operación con métricas útiles.
10. Comunicar el estado y el cierre al usuario.

## 1. Niveles de soporte

| Nivel | Responsabilidad | Ejemplos |
|---|---|---|
| L1 | Primer contacto, diagnóstico básico, resolución de casos conocidos | Contraseña, cola de impresión, configuración de correo |
| L2 | Diagnóstico avanzado, administración de sistemas y red | Permisos, GPO, controladores, servidores |
| L3 | Especialistas, fabricantes, desarrollo, seguridad | Fallo de firmware, bug de aplicación, incidente de seguridad |
| Proveedor | Soporte del fabricante o servicio cloud | Garantía, actualización correctiva, configuración del servicio |

El escalamiento puede ser **funcional** (a un área con conocimiento específico), **jerárquico** (a un responsable con autoridad) o **técnico** (a un nivel superior). No siempre es vertical: un caso de permisos puede ir a Active Directory, no a “L3 genérico”.

## 2. Criterios para escalar

Escalar cuando:

- Se agotaron las comprobaciones de L1 y L2 sin causa raíz.
- Se requiere un acceso o una autorización que el técnico no tiene.
- El impacto es mayor de lo que se puede contener.
- Hay riesgo de pérdida de datos o de seguridad.
- El SLA está por vencer y no hay avance.
- El caso requiere un cambio en infraestructura, firewall, servidor o código.
- El usuario está bloqueado y el workaround no es suficiente.

No escalar cuando:

- Falta información básica que el técnico puede obtener.
- No se intentó reproducir el problema.
- Solo se quiere “pasar” el ticket sin hipótesis.
- La solución está documentada en la KB y no se aplicó.

## 3. Paquete de handoff

Un handoff profesional incluye:

1. **Identificación:** ticket, usuario, equipo, área, sede, fecha y prioridad.
2. **Síntoma:** descripción exacta, mensaje de error y hora.
3. **Alcance:** a quién afecta, qué funciona y qué no.
4. **Línea de tiempo:** eventos relevantes desde el inicio.
5. **Evidencia:** eventos, logs, capturas, salidas de comandos.
6. **Hipótesis probadas:** qué se descartó y por qué.
7. **Hipótesis abierta:** la pregunta concreta que debe responder el siguiente nivel.
8. **Cambios realizados:** qué se modificó, con hora y responsable.
9. **Riesgo y urgencia:** impacto actual y plazo.
10. **Contacto:** usuario, testigo y ventana para pruebas.

```mermaid
flowchart LR
  A[L1: diagnóstico y workaround] --> B{¿Causa raíz identificada?}
  B -->|Sí| C[Solución y cierre]
  B -->|No| D[Paquete de handoff]
  D --> E[L2/L3: análisis especializado]
  E --> F{¿Resuelto?}
  F -->|Sí| G[Verificación y KB]
  F -->|No| H[Proveedor / problema / cambio]
```

## 4. Comunicación durante el incidente

Buenas prácticas:

- Confirmar el entendimiento del problema.
- Informar el impacto y la prioridad, no solo el detalle técnico.
- Dar una expectativa realista y actualizarla.
- Evitar prometer horas que dependen de terceros.
- Informar si se requiere reiniciar, cerrar sesión o interrumpir el trabajo.
- No usar jerga innecesaria con el usuario.
- Registrar cada comunicación en el ticket.

Ejemplo de actualización:

> “Hemos confirmado que el acceso a la carpeta falla solo para el área de Contabilidad y no para el resto de la empresa. Estamos revisando la pertenencia al grupo de seguridad. Le informaremos en 30 minutos o antes si encontramos la causa.”

## 5. Informe técnico

Estructura recomendada:

| Sección | Contenido |
|---|---|
| Título | Descripción breve y específica |
| Resumen ejecutivo | Qué pasó, impacto, causa y estado en 5–8 líneas |
| Contexto | Empresa, sede, equipo, usuario, servicio |
| Impacto | Usuarios, procesos, horas, riesgos |
| Línea de tiempo | Hora, evento, responsable |
| Evidencia | Eventos, logs, capturas, comandos |
| Causa raíz | Condición y factores contribuyentes |
| Acciones | Cambios aplicados, workaround, reversión |
| Verificación | Pruebas y resultados |
| Prevención | Acciones para evitar recurrencia |
| Anexos | Salidas completas, rutas de archivos |

El resumen ejecutivo se escribe para alguien que no leerá el resto. Debe responder: qué pasó, a quién afectó, por qué, qué se hizo y qué sigue.

## 6. Ejemplo de informe técnico

**Título:** Desconexiones intermitentes de VPN en la sede secundaria.

**Resumen ejecutivo:** entre el 9 y el 11 de diciembre de 2026, usuarios de la sede de `192.168.20.0/24` reportaron cortes de VPN entre las 20:00 y las 22:00. Se identificó saturación del enlace WAN por el respaldo nocturno de archivos. Se reprogramó el respaldo y se aplicó QoS. La verificación de dos noches consecutivas no mostró cortes.

**Contexto:** Andes Soluciones S.A.C., sede secundaria, 18 usuarios, VPN hacia `SRV-DC01` en `192.168.10.10`.

**Impacto:** 12 usuarios sin acceso a archivos durante 40–90 minutos; no hubo pérdida de datos; el cierre contable se completó con workaround local.

**Línea de tiempo:**

| Hora | Evento |
|---|---|
| 2026-12-09 20:05 | Primer reporte de corte |
| 20:15 | Se confirma que la sede principal no está afectada |
| 20:30 | Se revisan métricas del enlace y logs de VPN |
| 21:00 | Se detecta tráfico de respaldo saturado |
| 21:20 | Se pausa el respaldo y se restablece la VPN |
| 2026-12-10 09:00 | Se reprograma el respaldo |
| 2026-12-10 18:00 | Se aplica QoS al tráfico de respaldo |
| 2026-12-11 08:00 | Verificación sin cortes |

**Evidencia:** contadores de interfaz WAN, eventos del firewall, logs del servidor de respaldo, captura `pktmon` de 15 minutos.

**Causa raíz:** ventana de respaldo coincidente con el pico de uso de VPN y ausencia de QoS para el tráfico de respaldo.

**Acciones:** respaldo movido a las 02:00, límite de ancho de banda, QoS, monitoreo del enlace.

**Verificación:** dos noches sin cortes, latencia estable, usuarios conectados durante la ventana.

**Prevención:** revisar ventanas de mantenimiento contra horarios de uso, alertar saturación al 80%, documentar el cambio.

## 7. Base de conocimiento

Un artículo de KB debe permitir que un técnico de L1 resuelva el caso sin escalar. Estructura:

| Campo | Contenido |
|---|---|
| Título | Síntoma + contexto |
| Identificador | KB-2026-0042 |
| Aplica a | Windows 11 24H2, impresora HP modelo X |
| Síntoma | Mensaje o comportamiento observable |
| Causa | Explicación verificada |
| Solución | Pasos numerados y comandos |
| Verificación | Cómo confirmar |
| Riesgos | Qué puede salir mal |
| Relacionados | Incidentes, cambios, otros artículos |
| Autor y revisor | Responsables |
| Fecha | Creación y última revisión |

Ejemplo resumido:

**KB-2026-0042 — Impresora HP de Ventas aparece sin conexión después de un cambio de IP.**

- **Síntoma:** la cola muestra “Sin conexión”; el resto de impresoras funciona.
- **Causa:** la impresora recibió una IP nueva por DHCP y el puerto TCP/IP apunta a la anterior.
- **Solución:** reservar la IP por MAC, actualizar el puerto en el servidor de impresión, reiniciar el spooler y probar.
- **Verificación:** `ping`, `Test-NetConnection -Port 9100`, página de prueba y cola vacía.
- **Riesgo:** cambiar el puerto de la impresora equivocada; confirmar modelo y serie.
- **Relacionados:** KB-2026-0017, cambio CHG-2026-0088.

Un artículo sin verificación no está listo. Uno que no se revisa envejece y se convierte en una fuente de errores.

## 8. Problemas recurrentes y gestión de problemas

Cuando el mismo incidente aparece varias veces, se abre un **problema**. El problema busca la causa común, no la solución individual.

Proceso:

1. Agrupar incidentes por síntoma, aplicación, equipo o causa.
2. Medir frecuencia e impacto.
3. Identificar la causa común con RCA.
4. Definir un known error con workaround.
5. Proponer un cambio correctivo.
6. Verificar que la recurrencia disminuyó.
7. Actualizar la KB y cerrar el problema.

Ejemplo: cinco usuarios reportan que la unidad de red se desconecta. La causa común es una IP duplicada en la impresora del área. El problema no se cierra al reconectar la unidad de cada usuario; se cierra al corregir la reserva DHCP y prevenir nuevos conflictos.

## 9. Métricas de la mesa de ayuda

| Métrica | Fórmula | Uso |
|---|---|---|
| FCR | Tickets resueltos en el primer contacto / total | Calidad de L1 |
| MTTR | Tiempo total de reparación / tickets resueltos | Eficiencia |
| Cumplimiento de SLA | Tickets dentro del plazo / total | Nivel de servicio |
| Tasa de reapertura | Tickets reabiertos / cerrados | Calidad del cierre |
| Backlog | Tickets abiertos al cierre del período | Capacidad |
| Recurrencia | Incidentes del mismo problema / total | Efectividad de la causa raíz |

Las métricas se usan para mejorar, no para castigar. Un MTTR bajo con reapertura alta indica cierres apresurados. Un FCR alto con SLA bajo puede indicar que se resuelven casos fáciles y se dejan los difíciles.

## 10. Caso empresarial — problema recurrente de VPN

**Contexto:** durante tres semanas, la sede secundaria reporta cortes de VPN entre las 20:00 y las 22:00. L1 reinicia el cliente y el servicio; el problema vuelve.

**Escalamiento:** L1 documenta 14 tickets, horario, usuarios, equipo y pruebas. Adjunta eventos del cliente y del firewall. L2 revisa el enlace y detecta saturación.

**Análisis:** el respaldo de archivos se ejecuta a las 20:00 y consume el 90% del enlace. No hay QoS ni alerta de saturación.

**Solución:** mover el respaldo a las 02:00, limitar su ancho de banda, aplicar QoS y crear una alerta al 80% de utilización.

**Verificación:** dos noches sin cortes, latencia estable, 18 usuarios conectados durante la ventana.

**Documentación:** informe técnico, actualización de la KB, cambio `CHG-2026-0121`, problema `PRB-2026-0007`.

**Prevención:** revisar ventanas de mantenimiento contra horarios de uso y monitorear el enlace.

## 11. Redacción: errores que se deben evitar

- Títulos genéricos: “Problema de red”.
- Frases sin evidencia: “Se reinició y funcionó”.
- Mezclar hechos con opiniones.
- Omitir la hora y el responsable.
- Copiar logs completos sin filtrar.
- Exponer contraseñas, tokens o datos personales.
- Cerrar sin verificación del usuario.
- No indicar la reversión de un cambio.
- Usar siglas sin explicarlas.
- Escribir para uno mismo y no para el siguiente técnico.

## 12. Seguridad y privacidad

Los informes pueden contener nombres de usuarios, rutas, direcciones IP y datos de negocio. Se almacenan en el repositorio corporativo con permisos restringidos. No se incluyen contraseñas, claves de recuperación ni tokens. Si se comparte con un proveedor, se anonimiza la información que no sea necesaria. Las capturas de tráfico y los volcados se eliminan al cerrar el caso salvo retención formal.

## 13. Preguntas de repaso

1. ¿Cuándo se debe escalar un incidente?
2. ¿Qué contiene un paquete de handoff?
3. ¿Qué diferencia hay entre resumen ejecutivo e informe técnico?
4. ¿Qué secciones mínimas tiene un artículo de KB?
5. ¿Qué es un known error?
6. ¿Cómo se detecta un problema recurrente?
7. ¿Qué mide el MTTR y qué no mide?
8. ¿Por qué la tasa de reapertura es importante?
9. ¿Qué datos no deben incluirse en un informe?
10. ¿Cómo se verifica el cierre de un incidente?

## Referencias

- [ITIL 4](https://www.axelos.com/best-practice-solutions/itil) — AXELOS/PeopleCert. Consultado: 2026-12-11.
- [Microsoft Troubleshooting](https://learn.microsoft.com/es-es/troubleshoot/) — Microsoft Learn. Consultado: 2026-12-11.
- [NIST SP 800-61 Rev. 2](https://csrc.nist.gov/pubs/sp/800/61/r2/final) — NIST. Consultado: 2026-12-11.
- [Guía de estilo del bootcamp](../GUIA-ESTILO.md)
- [Módulo 20 — Documentación técnica](../20-documentacion-tecnica/README.md)
- [Informes y gestión del conocimiento](../20-documentacion-tecnica/03-informes-gestion-conocimiento.md)
