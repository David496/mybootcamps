# Laboratorio 16 — Mesa de ayuda, SLA e indicadores

## 1. Objetivo

Diseñar y operar una mesa de ayuda para Andes Soluciones S.A.C., clasificar casos reales, priorizarlos con una matriz de impacto y urgencia, registrar el ciclo de vida de los tickets, calcular indicadores y producir comunicación profesional. El laboratorio se puede ejecutar con GLPI o con una hoja de cálculo y un formulario; el proceso es más importante que la herramienta.

**Duración estimada:** 5 horas.
**Nivel:** intermedio.
**Módulo base:** [ITIL, ITSM y mesa de ayuda](README.md).

---

## 2. Escenario

Andes Soluciones S.A.C. tiene 80 usuarios en Lima y Arequipa, cuatro técnicos (dos L1 y dos L2) y atención de lunes a viernes de 08:00 a 18:00 (GMT-5). Los pedidos llegan por teléfono, correo, chat y portal. La jefatura pide ordenar el servicio, medir tiempos y reducir las reaperturas.

```mermaid
flowchart LR
  U["Usuario"] -->|"Portal / correo / teléfono"| SD["Service Desk"]
  SD --> T["Ticket con categoría, impacto y urgencia"]
  T --> L1["L1: diagnóstico y solución"]
  L1 -->|"Resuelto"| V["Verificación con el usuario"]
  L1 -->|"Escalar"| L2["L2: especialista"]
  L2 -->|"Resuelto"| V
  V -->|"Confirmado"| C["Cierre + artículo KB"]
  V -->|"No resuelto"| R["Reapertura"]
  R --> L1
  C --> K["KPI y SLA"]
```

**Herramientas:**

- GLPI 10.x (recomendado) o una hoja de cálculo con las columnas indicadas.
- Reloj o registro de marcas de tiempo.
- Editor Markdown para la base de conocimiento.
- Calculadora o fórmulas de hoja de cálculo.

---

## 3. Parte A — Catálogo de servicios

Completar una ficha por cada servicio. Ejemplo base:

| Servicio | Descripción | Propietario | Usuarios | Horario | SLA | Canal |
|---|---|---|---|---|---|---|
| Soporte de estación de trabajo | Incidentes de hardware, SO y aplicaciones | Soporte L1 | Todos | 08:00–18:00 | Según prioridad | Portal/correo |
| Cuentas y accesos | Altas, bajas, reseteos y permisos | Soporte L1/L2 | Todos | 08:00–18:00 | 4 h hábiles | Portal |
| Correo y colaboración | Outlook, Exchange, Teams, OneDrive | Soporte L2 | Todos | 08:00–18:00 | 8 h hábiles | Portal |
| Impresión | Impresoras locales y de red | Soporte L1 | Todos | 08:00–18:00 | 8 h hábiles | Portal |
| Red e Internet | Conectividad, Wi-Fi, VPN | Redes/L2 | Todos | 08:00–18:00 | 4 h hábiles | Teléfono/portal |
| Servidores y servicios críticos | AD, archivos, ERP | Infraestructura/L3 | Áreas | 24×7 para P1 | 4 h P1 | Teléfono + escalamiento |

**Entregable A:** catálogo con al menos seis servicios, responsable, criticidad y procedimiento de solicitud.

---

## 4. Parte B — Clasificación y prioridad

### Matriz de impacto y urgencia

| Impacto \ Urgencia | Alta | Media | Baja |
|---|---|---|---|
| **Alto** (toda la empresa o servicio crítico) | P1 | P1 | P2 |
| **Medio** (un área o varios usuarios) | P1 | P2 | P3 |
| **Bajo** (un usuario) | P2 | P3 | P4 |

### Acuerdos de servicio de referencia

| Prioridad | Ejemplo | Primera respuesta | Resolución objetivo | Escalamiento |
|---|---|---|---|---|
| P1 | ERP caído, servidor de archivos inaccesible, ransomware | 10 min | 4 h | Inmediato a L2/L3 y jefatura |
| P2 | Un área sin correo, impresora de facturación | 30 min | 8 h | 30 min sin avance |
| P3 | Usuario sin acceso a una carpeta, Teams sin audio | 2 h | 24 h | 4 h sin avance |
| P4 | Solicitud de mouse, cambio de fondo, consulta | 8 h | 72 h | Según cola |

**Regla:** la prioridad la define el impacto en el negocio, no el cargo de quien reporta. Si un usuario insiste en una prioridad mayor, se registra la justificación y se valida con la jefatura.

**Entregable B:** matriz aprobada y justificación de los SLA.

---

## 5. Parte C — Registro de tickets

Registrar diez casos con marcas de tiempo. Se propone la siguiente tabla; el estudiante debe completarla con sus propios casos o usar estos datos para calcular.

| ID | Fecha | Solicitante | Área | Categoría | Descripción | Prioridad | Inicio | 1.ª respuesta | Resolución | Estado | Reabierto |
|---|---|---|---|---|---|---|---|---|---|---|---|
| T-001 | 2026-11-02 | Ana Torres | Finanzas | Servidores | Servidor de archivos inaccesible | P1 | 08:00 | 08:05 | 11:00 | Cerrado | No |
| T-002 | 2026-11-02 | Luis Ramos | Ventas | Correo | Outlook no recibe correos | P2 | 09:00 | 09:10 | 16:00 | Cerrado | Sí |
| T-003 | 2026-11-03 | Carla Mendoza | TI | Impresión | Impresora atascada | P3 | 10:00 | 10:15 | 12:00 (+1 día) | Cerrado | No |
| T-004 | 2026-11-03 | Jorge Salas | Gerencia | Cuentas | Cuenta bloqueada | P2 | 08:30 | 08:38 | 09:30 | Cerrado | No |
| T-005 | 2026-11-04 | María Quispe | Arequipa | Red | VPN de sede caída | P1 | 07:50 | 08:00 | 13:00 | Cerrado | No |
| T-006 | 2026-11-04 | Pedro Ruiz | Administración | Solicitud | Mouse defectuoso | P4 | 11:00 | 11:30 | 13:00 (+2 días) | Cerrado | No |
| T-007 | 2026-11-05 | Sofía Díaz | Ventas | Colaboración | Teams sin audio | P3 | 09:00 | 09:20 | 07:00 (+1 día) | Cerrado | No |
| T-008 | 2026-11-05 | Diego Flores | Finanzas | Colaboración | OneDrive no sincroniza | P2 | 14:00 | 14:12 | 20:00 | Cerrado | No |
| T-009 | 2026-11-06 | RR. HH. | RR. HH. | Solicitud | Alta de usuario nuevo | P4 | 08:00 | 08:25 | 14:00 (+3 días) | Cerrado | No |
| T-010 | 2026-11-06 | Gerencia | Gerencia | ERP | ERP lento | P2 | 10:00 | 10:15 | — | Abierto | No |

**Nota:** las fechas y horas son ficticias. Al calcular, usa horas hábiles si el SLA lo indica; para simplificar, este ejercicio usa horas corridas y lo declara en el informe.

---

## 6. Parte D — Cálculo de indicadores

### Fórmulas

```text
MTTA = suma(primera respuesta - inicio) / tickets con respuesta
MTTR = suma(resolución - inicio) / tickets resueltos
Cumplimiento SLA = tickets resueltos dentro del SLA / tickets resueltos × 100
FCR = tickets resueltos en el primer contacto / tickets resueltos × 100
Tasa de reapertura = tickets reabiertos / tickets resueltos × 100
Backlog = tickets abiertos al final del periodo
CSAT = suma de calificaciones / cantidad de respuestas
```

### Resultados del ejemplo

| Indicador | Cálculo | Resultado |
|---|---|---|
| Tickets recibidos | 10 | 10 |
| Tickets resueltos | 9 | 9 |
| Backlog | 1 (T-010) | 1 |
| MTTA | (5+10+15+8+10+30+20+12+25+15) / 10 = 150 / 10 | **15 min** |
| MTTR | (3+7+26+1+5+50+22+6+30) / 9 = 150 / 9 | **16,67 h** |
| SLA cumplido | 7 de 9 (T-003 y T-005 fuera) | **77,8 %** |
| FCR | 3 de 9 (T-004, T-006, T-007) | **33,3 %** |
| Reapertura | 1 de 9 (T-002) | **11,1 %** |
| CSAT | 35 / 8 respuestas (escala 1–5) | **4,38 / 5 (87,5 %)** |

**Interpretación:** el MTTR está dominado por T-006 (50 h) y T-003 (26 h). El incumplimiento de T-005 (P1, 5 h) exige revisar el escalamiento de red. La reapertura de T-002 sugiere que el cierre no verificó la recepción real de correos. El FCR bajo indica dependencia de escalamiento o falta de diagnóstico de primer nivel.

**Entregable C:** hoja de cálculo con fórmulas, resultados y un párrafo de interpretación por indicador.

---

## 7. Parte E — Flujo de incidente y cambio

### Incidente

```mermaid
flowchart TD
  A[Recibir y registrar] --> B[Clasificar categoría]
  B --> C[Evaluar impacto y urgencia]
  C --> D[Asignar prioridad y SLA]
  D --> E[Diagnosticar]
  E --> F{¿Resuelto en L1?}
  F -->|Sí| G[Verificar con el usuario]
  F -->|No| H[Escalar con evidencia]
  H --> I[L2/L3 resuelve]
  I --> G
  G --> J{¿Usuario confirma?}
  J -->|Sí| K[Cerrar y documentar]
  J -->|No| E
  K --> L[Publicar KB si es reutilizable]
```

### Cambio

```mermaid
flowchart LR
  S[Solicitud de cambio] --> R[Evaluar riesgo e impacto]
  R --> A{¿Aprobado?}
  A -->|No| N[Rechazar o replanificar]
  A -->|Sí| P[Plan de implementación y reversión]
  P --> V[Ventana de cambio]
  V --> E[Ejecutar y verificar]
  E --> C{¿Éxito?}
  C -->|Sí| D[Documentar y cerrar]
  C -->|No| RB[Rollback]
  RB --> PIR[Revisión posterior]
  D --> PIR
```

**Entregable D:** ambos flujos adaptados a Andes, con responsables y tiempos.

---

## 8. Parte F — Base de conocimiento

Crear un artículo con esta plantilla:

```markdown
# Outlook no recibe correos en Windows 11

## Síntomas
- El usuario envía correo, pero no recibe mensajes nuevos.
- La carpeta Bandeja de entrada no se actualiza.
- Outlook muestra "Desconectado" o "Trabajando sin conexión".

## Alcance
Aplica a Outlook para Microsoft 365 en Windows 10/11.

## Diagnóstico
1. Verificar estado del servicio en el centro de administración de Microsoft 365.
2. Comprobar conectividad: `Test-NetConnection outlook.office365.com -Port 443`.
3. Revisar si Outlook está en modo sin conexión.
4. Revisar reglas, correo no deseado y cuota del buzón.
5. Revisar la configuración del perfil y las credenciales.

## Solución
1. Desactivar "Trabajar sin conexión".
2. Reparar el perfil de Outlook o crear uno nuevo.
3. Limpiar la caché de credenciales de Windows.
4. Reiniciar Outlook y verificar la recepción.

## Verificación
- Enviar un correo de prueba desde otra cuenta.
- Confirmar que aparece en la Bandeja de entrada en menos de 5 minutos.
- Verificar que el usuario puede responder.

## Escalamiento
Si el problema afecta a varios usuarios del dominio, escalar a L2/Exchange Online.

## Referencias
- Documentación oficial de Outlook y Exchange Online.
```

**Entregable F:** tres artículos: uno de correo, uno de impresión y uno de cuentas.

---

## 9. Parte G — Comunicación

### Plantilla de primera respuesta

```text
Hola [nombre]:

Recibimos tu solicitud [ID] sobre [problema]. La clasificamos como [prioridad]
y el tiempo objetivo de respuesta es [tiempo]. Estamos revisando el caso y te
actualizaremos a más tardar [hora].

Si el problema empeora o afecta a más personas, responde a este mensaje.

Saludos,
[Nombre] — Mesa de ayuda de Andes Soluciones
```

### Plantilla de incidente P1

```text
Asunto: [P1] Interrupción del servicio [servicio] — actualización [hora]

Estado: en investigación / mitigado / resuelto.
Impacto: [usuarios/áreas afectadas].
Causa conocida: [causa o "en investigación"].
Acciones en curso: [acción].
Próxima actualización: [hora].
Workaround: [si existe].
```

### Plantilla de cierre

```text
Hola [nombre]:

El caso [ID] quedó resuelto. Se realizó [solución] y se verificó [prueba].
Si el problema reaparece, responde a este correo indicando la hora y lo que estabas haciendo.

Gracias por reportarlo.
```

**Entregable G:** tres comunicaciones aplicadas a T-001, T-003 y T-006.

---

## 10. Parte H — Configuración en GLPI (opcional)

Si se usa GLPI, mapear el ejercicio así:

| Elemento del proceso | Configuración en GLPI |
|---|---|
| Entidad | Andes Soluciones S.A.C. |
| Categorías | Servicios → Estación de trabajo, Correo, Red, Impresión, Cuentas, ERP |
| Prioridades | Muy baja, Baja, Media, Alta, Muy alta |
| SLA | Crear uno por prioridad con calendario 08:00–18:00 |
| Perfiles | Self-Service, Technician, Supervisor |
| Grupos | Soporte L1, Soporte L2, Infraestructura |
| Activos | Computadoras, impresoras, switches |
| Base de conocimiento | Categoría “Correo” con artículos revisados |
| Reglas | Asignación automática por categoría y prioridad |

**Verificación:** crear un ticket de prueba y comprobar que toma la prioridad, el SLA y el grupo correctos.

---

## 11. Validación

| Prueba | Criterio |
|---|---|
| Catálogo | Al menos 6 servicios con propietario y SLA |
| Clasificación | 10 tickets con categoría, impacto, urgencia y prioridad |
| Registro | Marcas de tiempo completas y estado coherente |
| Cálculos | Fórmulas verificables; resultados coinciden con el ejemplo |
| Flujos | Incidente y cambio con responsables |
| KB | 3 artículos con síntomas, diagnóstico, solución y verificación |
| Comunicación | Mensajes claros, sin tecnicismos innecesarios y con próximo paso |
| Seguridad | Sin contraseñas ni datos personales reales |

---

## 12. Errores frecuentes

1. Asignar P1 a todo para “asegurar” atención.
2. Medir el SLA desde que el técnico toma el ticket y no desde que el usuario reporta.
3. Cerrar sin confirmación del usuario.
4. No registrar la hora de primera respuesta.
5. Mezclar solicitudes e incidentes en la misma categoría.
6. Crear artículos de KB sin verificación.
7. No documentar el workaround de un problema recurrente.
8. Calcular MTTR incluyendo tickets abiertos.
9. Comparar indicadores de periodos con distinta cantidad de días hábiles.
10. Presentar un tablero sin explicar qué decisión habilita.

---

## 13. Entregables finales

- Catálogo de servicios.
- Matriz de prioridad y tabla de SLA.
- Registro de 10 tickets.
- Hoja de cálculo con MTTA, MTTR, SLA, FCR, reapertura, backlog y CSAT.
- Flujos Mermaid de incidente y cambio.
- Tres artículos de base de conocimiento.
- Tres comunicaciones profesionales.
- Conclusiones y tres acciones de mejora con responsable y fecha.

---

## 14. Seguridad y ética

- Anonimizar nombres, correos y teléfonos en las evidencias.
- No registrar contraseñas, tokens ni datos sensibles en el ticket.
- Verificar la identidad antes de cambiar accesos.
- No usar datos reales de usuarios en el laboratorio.
- Respetar la retención y eliminación de datos definida por la organización.

---

## 15. Referencias

- [ITIL 4](https://www.peoplecert.org/business/ITIL/itil-4) — PeopleCert. Consultado: 2026-12-11.
- [GLPI Documentation](https://glpi-project.org/documentation/) — GLPI Project. Consultado: 2026-12-11.
- [GLPI Installation](https://glpi-install.readthedocs.io/en/latest/) — Guía oficial. Consultado: 2026-12-11.
- [ISO/IEC 20000-1](https://www.iso.org/standard/70636.html) — Gestión de servicios. Consultado: 2026-12-11.
- [Módulo 05 — Troubleshooting](../05-troubleshooting/README.md)
- [Módulo 17 — Inventario de activos](../17-inventario-activos/README.md)
- [Proyecto 03 — Mesa de ayuda con GLPI](../proyectos/proyecto-03-mesa-ayuda/README.md)
