# Módulo 05 — Troubleshooting profesional y resolución de incidentes

## 1. Descripción del módulo

Este módulo enseña a diagnosticar y resolver incidentes técnicos con un método reproducible, no con intuición. Cubre la metodología de ocho etapas, el diagnóstico por dominio (hardware, software, red, rendimiento, arranque, aplicaciones, impresoras, conectividad, cuentas, permisos, correo y fallas intermitentes), el análisis de registros, las herramientas de campo, la priorización, el escalamiento, los informes técnicos y la gestión del conocimiento.

El objetivo no es memorizar una lista de “cosas que probar”, sino aprender a formular hipótesis, obtener evidencia, descartar causas y demostrar que la solución funciona. Un técnico que resuelve rápido pero no documenta deja una deuda que el siguiente incidente cobrará.

## 2. Introducción: por qué importa en el trabajo real

En Andes Soluciones S.A.C., la mesa de ayuda recibe cada día solicitudes de 80 usuarios distribuidos en dos sedes. Los incidentes llegan con información incompleta: “no funciona”, “está lento”, “no me llegan los correos”. La diferencia entre un soporte profesional y uno improvisado está en la calidad de las preguntas, la capacidad de reproducir el fallo, el uso de evidencia y la comunicación con el usuario.

El troubleshooting también protege la operación: un cambio apresurado en permisos, firewall o registro puede resolver un síntoma y crear un incidente mayor. La metodología de este módulo obliga a medir el impacto, definir el alcance, respaldar, aplicar el cambio mínimo y verificar antes de cerrar.

## 3. Objetivos de aprendizaje medibles

Al finalizar el módulo, el estudiante será capaz de:

1. Aplicar las ocho etapas del troubleshooting a un incidente real.
2. Redactar preguntas de diagnóstico que delimiten síntoma, alcance e impacto.
3. Formular hipótesis falsables y priorizarlas por probabilidad y costo.
4. Diagnosticar fallas de hardware, software, red, rendimiento y arranque.
5. Resolver problemas de impresoras, conectividad, cuentas, permisos y correo.
6. Investigar fallas intermitentes con evidencia temporal y correlación.
7. Analizar registros de Windows, aplicaciones y red con herramientas nativas.
8. Priorizar incidentes por impacto y urgencia.
9. Escalar con un paquete de evidencia completo y una comunicación clara.
10. Redactar un informe técnico y un artículo de base de conocimiento.
11. Identificar problemas recurrentes y proponer acciones preventivas.
12. Verificar una solución con criterios objetivos y documentar el cierre.

## 4. Conocimientos previos necesarios

- Fundamentos de hardware, Windows cliente y redes TCP/IP.
- Uso de PowerShell y línea de comandos de Windows.
- Conceptos de Active Directory, DNS, DHCP, SMB y correo.
- Lectura de eventos y registros de aplicación.
- Modelo de atención de tickets y acuerdos de nivel de servicio.
- Redacción técnica clara en español.

## 5. Alcance y límites

**Incluye:** metodología, diagnóstico por dominio, análisis de logs, herramientas de Windows y red, priorización, escalamiento, informes, base de conocimiento y problemas recurrentes.

**No incluye:** respuesta a incidentes de ciberseguridad de nivel 3, análisis forense, desarrollo de software, administración avanzada de servidores, diseño de red ni ingeniería de confiabilidad. Estos temas se amplían en los módulos 06, 11, 13 y 18.

## 6. Índice de lecciones

1. [Metodología profesional de troubleshooting](01-metodologia-troubleshooting.md)
2. [Diagnóstico por dominio](02-diagnostico-por-dominio.md)
3. [Registros, herramientas y análisis](03-logs-herramientas-analisis.md)
4. [Escalamiento, informes y gestión del conocimiento](04-escalamiento-informes-conocimiento.md)
5. [Laboratorio integrador de incidentes](LABORATORIO.md)

## 7. Mapa de contenidos

| Tema | Archivo | Resultado esperado |
|---|---|---|
| Ocho etapas, hipótesis, causa raíz, verificación y documentación | `01-metodologia-troubleshooting.md` | Método aplicable a cualquier incidente |
| Hardware, software, red, rendimiento, arranque, aplicaciones, impresoras, cuentas, permisos, correo, intermitencias | `02-diagnostico-por-dominio.md` | Diagnóstico diferencial por síntoma |
| Visor de eventos, PowerShell, Sysinternals, red, capturas, volcados | `03-logs-herramientas-analisis.md` | Evidencia recolectada e interpretada |
| Priorización, escalamiento, informes, KB, problemas recurrentes | `04-escalamiento-informes-conocimiento.md` | Incidente cerrado y conocimiento reutilizable |
| Casos integradores | `LABORATORIO.md` | Cinco incidentes resueltos y documentados |

## 8. Herramientas utilizadas y licenciamiento

| Herramienta | Uso | Licenciamiento |
|---|---|---|
| Visor de eventos, Monitor de confiabilidad, Monitor de recursos | Diagnóstico local | Incluido en Windows |
| PowerShell 5.1/7.x | Consultas, automatización, evidencia | Incluido / código abierto |
| Sysinternals: Process Explorer, Procmon, Autoruns, TCPView | Procesos, archivos, inicio y red | Gratuito para uso interno |
| WinDbg Preview | Análisis de volcados | Gratuito |
| Wireshark | Captura y análisis de tráfico | GPL |
| `pktmon` | Captura de paquetes nativa | Incluido en Windows |
| Test-NetConnection, ping, tracert, pathping, nslookup | Conectividad y DNS | Incluido en Windows |
| GLPI u otra mesa de ayuda | Registro y seguimiento | Código abierto / comercial |
| Wiki o base de conocimiento | Documentación | Según plataforma |

## 9. Resumen de conceptos fundamentales

- **Síntoma:** lo que el usuario observa; no es la causa.
- **Hipótesis:** explicación probable y comprobable de la causa.
- **Causa raíz:** condición que, si se elimina, evita la recurrencia.
- **Alcance:** usuarios, equipos, sedes y servicios afectados.
- **Impacto:** efecto en el negocio; **urgencia:** velocidad requerida.
- **Evidencia:** datos objetivos (eventos, logs, capturas, comandos).
- **Línea base:** estado normal conocido contra el cual comparar.
- **Cambio:** modificación controlada con respaldo y reversión.
- **Verificación:** prueba de que el síntoma desapareció y nada más se rompió.
- **Cierre:** documentación, comunicación y aprendizaje.

## 10. Mapa del proceso de troubleshooting

```mermaid
flowchart TD
  A[Reporte del usuario] --> B[Identificar y delimitar]
  B --> C[Recopilar evidencia]
  C --> D[Formular hipótesis]
  D --> E[Comprobar la más probable]
  E -->|Descartada| D
  E -->|Confirmada| F[Identificar causa raíz]
  F --> G[Aplicar solución y reversión]
  G --> H[Verificar con el usuario]
  H --> I[Documentar y cerrar]
  I --> J[Actualizar base de conocimiento]
```

## 11. Procedimientos clave

| Procedimiento | Resumen | Lección |
|---|---|---|
| Delimitar un incidente | Preguntas de alcance, impacto y reproducibilidad | [01](01-metodologia-troubleshooting.md) |
| Diagnosticar conectividad | De la capa física al DNS y la aplicación | [02](02-diagnostico-por-dominio.md) |
| Analizar un evento | Filtrar, correlacionar y exportar | [03](03-logs-herramientas-analisis.md) |
| Escalar a nivel 3 | Paquete de evidencia y handoff | [04](04-escalamiento-informes-conocimiento.md) |
| Crear un artículo de KB | Síntoma, causa, solución, verificación | [04](04-escalamiento-informes-conocimiento.md) |
| Resolver cinco casos | Laboratorio con VM y usuario estándar | [LABORATORIO.md](LABORATORIO.md) |

## 12. Escenarios empresariales que cubre

1. Un usuario no puede iniciar sesión en `andes.local`.
2. Un equipo no obtiene dirección IP en la sede principal.
3. Una carpeta compartida deja de ser accesible para un área.
4. Una impresora de red aparece sin conexión.
5. Outlook no recibe correos y el usuario tiene una fecha límite.
6. Un equipo tarda varios minutos en iniciar sesión.
7. Un servidor de archivos responde de forma intermitente.
8. Una cuenta de dominio se bloquea repetidamente.
9. Una aplicación se cierra al abrir un archivo específico.
10. Un equipo presenta un BSOD después de una actualización.
11. Un usuario reporta lentitud solo por VPN.
12. Se detecta un acceso sospechoso en un endpoint.

## 13. Diagnóstico y solución de problemas

El módulo prioriza el diagnóstico diferencial: separar capas, comparar un usuario afectado con uno sano, revisar el factor temporal (“¿desde cuándo?”), identificar cambios recientes y usar la evidencia antes de tocar el sistema. Cada lección incluye tablas de síntoma, hipótesis, comprobación y acción, además de flujogramas para incidentes frecuentes.

## 14. Errores frecuentes

- Reiniciar el equipo antes de guardar evidencia.
- Cambiar varios parámetros a la vez y no saber cuál funcionó.
- Culpar al usuario sin reproducir el problema.
- Confundir correlación con causalidad.
- Cerrar el ticket sin verificar con el usuario.
- Escalar sin pasos reproducidos ni evidencia.
- Documentar solo “se solucionó”.
- Aplicar una solución de Internet sin entender el contexto.
- Ignorar el impacto en otros usuarios o servicios.
- No registrar el cambio ni su reversión.

## 15. Seguridad y consideraciones profesionales

El acceso a equipos y datos debe estar autorizado. Las capturas de tráfico pueden contener credenciales y datos personales: se almacenan en ubicaciones controladas y se eliminan al terminar. No se deben usar herramientas ofensivas ni eludir controles. Ante un posible compromiso, se sigue el procedimiento de respuesta a incidentes y se escala al área de seguridad; no se investiga por cuenta propia más allá del alcance autorizado.

## 16. Documentación que debe producir el estudiante

- Bitácora de incidente con hora, usuario, equipo, síntoma y acciones.
- Paquete de evidencia con eventos y capturas.
- Informe técnico con causa raíz y verificación.
- Artículo de base de conocimiento reutilizable.
- Registro de escalamiento con responsable y expectativa.
- Propuesta preventiva para problemas recurrentes.

## 17. Glosario del módulo

| Término | Definición |
|---|---|
| Causa raíz | Condición fundamental que origina el incidente. |
| Escalamiento | Transferencia o ampliación del caso a un nivel con más capacidad. |
| Handoff | Transferencia estructurada de un caso entre técnicos o niveles. |
| Incidente | Interrupción o degradación no planificada de un servicio. |
| KB | Knowledge Base: base de conocimiento con soluciones reutilizables. |
| MTTR | Mean Time To Repair: tiempo medio de reparación. |
| Problema | Causa subyacente de uno o más incidentes. |
| RCA | Root Cause Analysis: análisis de causa raíz. |
| SLA | Service Level Agreement: acuerdo de nivel de servicio. |
| Ticket | Registro de una solicitud o incidente en la mesa de ayuda. |
| Workaround | Solución temporal que restablece el servicio sin eliminar la causa. |
| FCR | First Contact Resolution: resolución en el primer contacto. |
| Línea base | Estado de referencia considerado normal. |
| Evidencia | Dato objetivo que sustenta una conclusión. |
| Regresión | Reaparición de un fallo o aparición de uno nuevo tras un cambio. |
| Correlación | Relación temporal o causal entre eventos distintos. |

## 18. Referencias oficiales

- [Microsoft Troubleshooting](https://learn.microsoft.com/es-es/troubleshoot/) — Microsoft Learn. Consultado: 2026-12-11.
- [Sysinternals](https://learn.microsoft.com/es-es/sysinternals/) — Microsoft Learn. Consultado: 2026-12-11.
- [Windows Performance Toolkit](https://learn.microsoft.com/es-es/windows-hardware/test/wpt/) — Microsoft Learn. Consultado: 2026-12-11.
- [Visor de eventos](https://learn.microsoft.com/es-es/shows/inside/event-viewer) — Microsoft Learn. Consultado: 2026-12-11.
- [Wireshark User's Guide](https://www.wireshark.org/docs/) — Documentación oficial. Consultado: 2026-12-11.
- [ITIL 4](https://www.axelos.com/best-practice-solutions/itil) — AXELOS/PeopleCert. Consultado: 2026-12-11.
- [NIST SP 800-61 Rev. 2](https://csrc.nist.gov/pubs/sp/800/61/r2/final) — NIST. Consultado: 2026-12-11.

## 19. Enlaces a módulos relacionados

- [Módulo 03 — Windows](../03-windows/README.md)
- [Módulo 04 — Redes](../04-redes/README.md)
- [Módulo 06 — Windows Server](../06-windows-server/README.md)
- [Módulo 07 — Active Directory](../07-active-directory/README.md)
- [Módulo 08 — Microsoft 365](../08-microsoft-365/README.md)
- [Módulo 11 — Ciberseguridad](../11-ciberseguridad/README.md)
- [Módulo 20 — Documentación técnica](../20-documentacion-tecnica/README.md)
- [Módulo 18 — Monitoreo de infraestructura](../18-monitoreo-infraestructura/README.md)

---

**Tiempo estimado del módulo:** 28 horas (16 teóricas, 12 de laboratorio).
**Requisito de laboratorio:** equipo con 16 GB de RAM y una VM Windows 11, o un equipo de pruebas con instantáneas.
