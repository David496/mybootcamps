# 02 — Operación, SLA y base de conocimiento

Instalar GLPI es la parte sencilla. La mesa de ayuda empieza a funcionar cuando existe un catálogo claro, un flujo de tickets disciplinado, acuerdos de servicio medibles y una base de conocimiento que evita repetir el mismo diagnóstico. Este documento configura y opera esos elementos.

## 1. Objetivo

Dejar operativa la mesa de ayuda de Andes Soluciones S.A.C. para 80 usuarios y cuatro técnicos, con:

- Catálogo de servicios y categorías ITIL.
- Usuarios, perfiles, grupos y entidades.
- Inventario de activos vinculado a tickets.
- Flujo de incidencias y solicitudes.
- Matriz de impacto, urgencia y prioridad.
- SLA y OLA con horario laboral.
- Asignación, escalamiento y cierre.
- Base de conocimiento revisada.
- Indicadores para la mejora continua.

## 2. Catálogo de servicios

| Servicio | Descripción | Ejemplos de solicitud |
|---|---|---|
| Soporte de puesto de trabajo | Hardware, sistema operativo y aplicaciones | Instalación de software, equipo lento |
| Correo y colaboración | Correo, Teams, OneDrive y SharePoint | Buzón lleno, acceso a Teams |
| Red e Internet | Conectividad cableada, Wi-Fi y VPN | Sin Internet, VPN no conecta |
| Accesos e identidades | Altas, bajas, permisos y contraseñas | Restablecer contraseña, acceso a carpeta |
| Impresión | Impresoras locales y de red | Atasco, cola detenida, driver |
| Servidores y servicios | Disponibilidad de servicios internos | ERP lento, servidor de archivos inaccesible |
| Equipos y activos | Entrega, retiro y garantía | Nuevo equipo, cambio de monitor |
| Seguridad | Incidentes y consultas de seguridad | Correo sospechoso, equipo infectado |

## 3. Categorías ITIL

Se recomienda un árbol de dos o tres niveles, con nombres estables y sin ambigüedades.

```text
Soporte
├── Hardware
│   ├── Computadora
│   ├── Monitor
│   └── Periférico
├── Software
│   ├── Sistema operativo
│   ├── Ofimática
│   └── Aplicación corporativa
├── Red
│   ├── Cableada
│   ├── Wi-Fi
│   └── VPN
├── Accesos
│   ├── Contraseña
│   ├── Carpeta compartida
│   └── Aplicación
├── Correo y colaboración
├── Impresión
└── Seguridad
```

Cada categoría debe tener una descripción y un ejemplo. "Otros" se evita porque impide analizar la demanda. Si un ticket no encaja, se reasigna después del triage, no se deja en una categoría genérica para siempre.

## 4. Usuarios, perfiles y grupos

### 4.1 Perfiles

| Perfil | Uso | Permisos clave |
|---|---|---|
| Autoservicio | Usuario final | Crear tickets, ver los propios, consultar KB pública |
| Técnico | Soporte L1/L2 | Ver tickets de su grupo, asignar, resolver |
| Supervisor | Jefatura de soporte | Ver todos, reasignar, cambiar SLA, reportes |
| Administrador | TI | Configuración, usuarios, reglas, respaldo |
| Observador | Auditoría | Lectura sin cambios |

El perfil de administrador se limita a dos personas. Los técnicos no modifican SLA ni reglas de negocio.

### 4.2 Grupos

| Grupo | Miembros | Función |
|---|---|---|
| N1-Soporte | Técnicos L1 | Primer contacto, triage y resolución |
| N2-Infraestructura | Administradores de red y servidores | Escalamiento técnico |
| N3-Aplicaciones | Proveedor o especialista ERP | Casos de aplicación |
| Mesa-Ayuda | Supervisión | Coordinación y SLA |

La asignación se hace preferentemente a un grupo, no a una persona, para evitar tickets huérfanos en vacaciones o ausencias.

### 4.3 Altas y bajas

**Alta:**

1. Verificar la solicitud aprobada por jefatura y Recursos Humanos.
2. Crear o importar el usuario desde LDAP.
3. Asignar perfil de autoservicio y entidad.
4. Registrar el activo y vincularlo al usuario.
5. Enviar credenciales por canal seguro.
6. Crear ticket de inducción si corresponde.

**Baja:**

1. Deshabilitar el usuario en GLPI y en AD.
2. Retirar accesos y grupos.
3. Recuperar el activo y registrar su estado.
4. Archivar tickets abiertos y reasignarlos.
5. Conservar el historial según la política de retención.

## 5. Activos e inventario

### 5.1 Registro manual

| Campo | Ejemplo |
|---|---|
| Nombre | `WS-VENTAS-01` |
| Tipo | Computadora portátil |
| Marca y modelo | HP ProBook 450 G10 |
| Número de serie | Lectura de BIOS |
| Usuario asignado | Lucía Ramírez |
| Ubicación | Sede Lima, piso 3 |
| Estado | En uso |
| Garantía | Fecha de vencimiento |
| Dirección IP | 192.168.10.150 |

### 5.2 Inventario automático con GLPI Agent

**Windows:**

```cmd
msiexec /i "GLPI-Agent-x64.msi" /qn ^
  SERVER="https://glpi.andes.local/front/inventory.php" ^
  RUNNOW=1
```

**Linux (Debian/Ubuntu):**

```bash
sudo apt install -y ./glpi-agent-latest.deb
sudo systemctl enable --now glpi-agent
sudo glpi-agent --server=https://glpi.andes.local/front/inventory.php
sudo journalctl -u glpi-agent -n 50 --no-pager
```

El agente envía hardware, sistema operativo, software instalado, discos, red y usuarios locales. En GLPI, revisar **Administración > Inventario > Inventario de agentes** y aprobar o rechazar los equipos pendientes.

### 5.3 Buenas prácticas de inventario

- Un activo, un nombre único y un responsable.
- Vincular el ticket al activo afectado.
- Actualizar ubicación y usuario en traslados.
- No duplicar equipos por reinstalaciones; fusionar o marcar el anterior como retirado.
- Revisar mensualmente los activos sin usuario y sin actualización.

## 6. Tickets: incidencias y solicitudes

### 6.1 Tipos

| Tipo | Definición | Ejemplo | Flujo |
|---|---|---|---|
| Incidencia | Interrupción o degradación no planificada | No imprime, no conecta | Resolver y restaurar |
| Solicitud | Petición de un servicio o acceso | Instalar software, crear usuario | Aprobar y ejecutar |
| Cambio | Modificación planificada de un servicio | Actualizar ERP | Aprobar, planificar, ejecutar |
| Problema | Causa raíz de varias incidencias | Fallo recurrente de red | Analizar causa raíz |

La solicitud no se disfraza de incidencia para saltarse la aprobación. El cambio no se ejecuta sin ventana y plan de reversión.

### 6.2 Estados

```mermaid
stateDiagram-v2
  [*] --> Nuevo
  Nuevo --> EnProceso: asignar y aceptar
  EnProceso --> Pendiente: esperar usuario/proveedor
  Pendiente --> EnProceso: recibir respuesta
  EnProceso --> Planificado: requiere cambio
  Planificado --> EnProceso: ejecutar cambio
  EnProceso --> Resuelto: solución aplicada
  Resuelto --> Cerrado: confirmación o cierre automático
  Resuelto --> EnProceso: reapertura
  Cerrado --> [*]
```

### 6.3 Campos obligatorios

- Título descriptivo, sin "urgente" ni "ayuda".
- Descripción con síntoma, inicio, alcance y mensaje de error.
- Solicitante y área.
- Categoría ITIL.
- Impacto y urgencia.
- Activo afectado, si aplica.
- Canal de origen.
- Adjuntos con capturas o logs.

Un ticket sin estos datos se devuelve al solicitante o se completa en el triage. La calidad del registro determina la calidad del reporte.

## 7. Impacto, urgencia y prioridad

| Impacto \ Urgencia | 1 Muy baja | 2 Baja | 3 Media | 4 Alta | 5 Muy alta |
|---|---|---|---|---|---|
| 1 Muy bajo | 1 | 1 | 2 | 2 | 3 |
| 2 Bajo | 1 | 2 | 3 | 3 | 4 |
| 3 Medio | 2 | 3 | 3 | 4 | 4 |
| 4 Alto | 2 | 3 | 4 | 4 | 5 |
| 5 Muy alto | 3 | 4 | 4 | 5 | 6 |

| Prioridad | Nombre | Ejemplo |
|---|---|---|
| 1 | Muy baja | Consulta de uso |
| 2 | Baja | Instalación programada |
| 3 | Media | Usuario sin acceso a una aplicación no crítica |
| 4 | Alta | Área completa sin impresión |
| 5 | Muy alta | Servidor de archivos inaccesible |
| 6 | Mayor | Caída del dominio o del ERP para toda la empresa |

GLPI permite configurar la matriz en **Configuración > Asistencia**. La prioridad no se elige manualmente si la matriz está bien definida; se calcula con impacto y urgencia.

## 8. SLA y OLA

### 8.1 Horario de servicio

| Elemento | Valor |
|---|---|
| Zona horaria | America/Lima (GMT-5) |
| Lunes a viernes | 08:00–18:00 |
| Sábado | 08:00–13:00 |
| Domingo y feriados | Fuera de servicio |
| Cobertura de guardia | Solo P1/P2, según contrato |

El calendario se configura en GLPI y se asocia al SLA. Un SLA sin calendario cuenta horas fuera de oficina y genera incumplimientos irreales.

### 8.2 Objetivos

| Prioridad | TTO (respuesta) | TTR (resolución) | Escalamiento |
|---|---|---|---|
| 1 Muy baja | 8 h | 5 días hábiles | N1 |
| 2 Baja | 4 h | 3 días hábiles | N1 |
| 3 Media | 1 h | 8 h | N1 → N2 |
| 4 Alta | 30 min | 4 h | N1 → N2 → supervisor |
| 5 Muy alta | 15 min | 2 h | N1 → N2 → jefatura TI |
| 6 Mayor | 15 min | 1 h | Comité de incidentes |

**TTO** (Time To Own) es el tiempo hasta que un técnico toma el ticket. **TTR** (Time To Resolve) es el tiempo hasta la solución. No confundir con el tiempo de cierre, que depende de la confirmación del usuario.

### 8.3 Configurar SLA en GLPI

1. Ir a **Configuración > Niveles de servicio**.
2. Crear un SLA para la entidad Andes.
3. Definir TTO y TTR por prioridad.
4. Asociar el calendario laboral.
5. Configurar la regla de negocio que asigna el SLA al ticket.
6. Probar con un ticket de cada prioridad.
7. Verificar el cronómetro y la fecha límite.

Las OLA se configuran de forma similar para los acuerdos internos entre N1 y N2. Un ticket puede tener SLA con el usuario y OLA con el equipo de infraestructura.

### 8.4 Reglas de asignación y escalamiento

| Condición | Acción |
|---|---|
| Categoría Impresión | Asignar a N1-Soporte |
| Categoría Red / VPN | Asignar a N2-Infraestructura |
| Prioridad 5 o 6 | Notificar a supervisión |
| Sin respuesta en 15 min (P5/P6) | Escalar a jefatura |
| Sin respuesta en 1 h (P3/P4) | Escalar a N2 |
| Ticket reabierto dos veces | Marcar para análisis de problema |
| Usuario de Gerencia | Asignar a técnico senior |

Las reglas se crean en **Reglas > Reglas para tickets** y se prueban con tickets de laboratorio antes de activarlas. Una regla mal escrita puede reasignar todos los tickets a una sola persona.

## 9. Operación diaria

### 9.1 Rutina de apertura

1. Revisar tickets nuevos y sin asignar.
2. Verificar P5/P6 y tickets vencidos.
3. Confirmar que el cron de GLPI está ejecutándose.
4. Revisar correos rebotados y colas de notificación.
5. Revisar activos pendientes de aprobación.

### 9.2 Triage

| Paso | Acción | Criterio |
|---|---|---|
| 1 | Leer título y descripción | ¿Se entiende el problema? |
| 2 | Buscar en KB | ¿Existe solución documentada? |
| 3 | Clasificar | Categoría correcta |
| 4 | Evaluar impacto y urgencia | Prioridad calculada |
| 5 | Vincular activo | Equipo o servicio afectado |
| 6 | Asignar grupo | N1, N2 o N3 |
| 7 | Responder al usuario | Confirmar recepción y siguiente paso |

### 9.3 Seguimiento

- Actualizar el ticket con cada acción relevante.
- No usar el correo como único registro; la conversación se pega o se referencia.
- Si se espera al usuario o al proveedor, pasar a **Pendiente** con fecha de seguimiento.
- Si se requiere cambio, crear el cambio y vincularlo.
- Si se resuelve, escribir la solución en el ticket y en la KB si es reutilizable.

### 9.4 Cierre

| Código | Uso |
|---|---|
| Resuelto por KB | El usuario aplicó el artículo |
| Resuelto por soporte | Intervención técnica |
| Resuelto por proveedor | Escalamiento externo |
| Duplicado | Ya existía otro ticket |
| No reproducible | No se pudo confirmar |
| Cancelado por usuario | El usuario desiste |
| Cambio planificado | Se ejecutó un cambio |

El cierre requiere confirmación del usuario o cierre automático después de 3 días hábiles. Un ticket cerrado sin solución deja el conocimiento perdido.

## 10. Base de conocimiento

### 10.1 Estructura

| Sección | Contenido |
|---|---|
| Procedimientos | Cómo realizar una tarea |
| Soluciones | Cómo resolver un error concreto |
| Guías de usuario | Uso de correo, VPN, impresoras |
| Preguntas frecuentes | Dudas repetitivas |
| Seguridad | Qué hacer ante un incidente |

### 10.2 Ciclo de vida de un artículo

```mermaid
flowchart LR
  D["Detección<br/>ticket repetido"] --> B["Borrador"]
  B --> R["Revisión técnica"]
  R -->|"Aprobado"| P["Publicado"]
  R -->|"Corregir"| B
  P --> U["Uso y feedback"]
  U -->|"Desactualizado"| A["Revisión"]
  A --> P
  A -->|"Obsoleto"| X["Archivado"]
```

### 10.3 Artículo modelo

**Título:** La impresora de Ventas no imprime y la cola está detenida.

**Síntomas:** el documento queda en cola, la luz de la impresora parpadea, otros usuarios del área tampoco imprimen.

**Causas posibles:** cola bloqueada, driver corrupto, impresora sin red, spooler detenido, papel o tóner.

**Solución:**

1. Verificar la impresora y el cableado.
2. Abrir `services.msc` y reiniciar **Cola de impresión**.
3. Eliminar trabajos bloqueados.
4. Probar una página de prueba.
5. Si persiste, reinstalar la cola desde `\\SRV-FS01\PRN-Ventas`.
6. Escalar a infraestructura si la impresora no responde en red.

**Verificación:** la página de prueba se imprime y la cola queda vacía.

**Prevención:** mantener el driver actualizado y revisar el estado del tóner.

### 10.4 Buenas prácticas

- Un artículo resuelve un problema concreto, no varios.
- Incluir síntomas, causas, pasos, verificación y prevención.
- Usar capturas con datos ficticios; nunca credenciales reales.
- Revisar cada artículo cada seis meses o cuando cambie la versión del sistema.
- Medir visitas y utilidad; archivar lo que no se usa.
- No copiar artículos de Internet sin adaptarlos y verificarlos.

## 11. Casos operativos

### 11.1 Usuario sin acceso a la carpeta de Ventas

**Síntomas:** el usuario recibe "Acceso denegado" al abrir `\\SRV-FS01\Ventas`.

**Preguntas:** ¿funcionaba antes? ¿cambió de área? ¿puede acceder a otras carpetas? ¿es el único afectado?

**Hipótesis:** pertenencia a grupo incorrecta, permiso NTFS, cuenta bloqueada o equipo fuera del dominio.

**Comprobaciones:** `whoami /groups`, `Get-ADGroupMember DL-Ventas-Modificar`, `Get-SmbShareAccess`, `icacls`.

**Solución:** agregar al grupo correspondiente, refrescar token con cierre de sesión y validar.

**Verificación:** el usuario crea y borra un archivo de prueba.

**Documentación:** ticket con grupo modificado, fecha, autorizador y evidencia.

### 11.2 Correo sospechoso

**Síntomas:** correo con remitente desconocido, enlace extraño o adjunto inesperado.

**Preguntas:** ¿abrió el enlace o el adjunto? ¿ingresó credenciales? ¿otros usuarios lo recibieron?

**Hipótesis:** phishing, malware o suplantación.

**Comprobaciones:** encabezados, reputación del dominio, análisis en sandbox, estado del endpoint.

**Solución:** aislar el equipo si hubo ejecución, bloquear remitente, restablecer credenciales y notificar a seguridad.

**Verificación:** Defender sin amenazas, cuenta sin accesos anómalos, correo bloqueado.

**Documentación:** ticket de seguridad con indicadores y acciones.

## 12. Seguridad y calidad

- Los usuarios solo ven sus propios tickets; los técnicos, los de su grupo.
- Las contraseñas se restablecen con verificación de identidad, nunca por correo sin validación.
- Los adjuntos se revisan antes de abrirlos; GLPI no es un antivirus.
- La base de conocimiento no contiene datos personales ni credenciales.
- Los cambios de SLA y reglas se auditan.
- Los tickets con datos sensibles se restringen al grupo responsable.
- Se revisan los accesos de los técnicos al dejar la empresa.

## 13. Indicadores operativos

| Indicador | Definición | Meta |
|---|---|---|
| Volumen | Tickets creados en el periodo | Tendencia estable |
| Backlog | Tickets abiertos al cierre del día | ≤ 15 % del volumen mensual |
| Cumplimiento TTO | Tickets respondidos dentro del SLA | ≥ 95 % |
| Cumplimiento TTR | Tickets resueltos dentro del SLA | ≥ 90 % |
| FCR | Resueltos en el primer contacto | ≥ 40 % |
| Reapertura | Tickets reabiertos / cerrados | ≤ 5 % |
| Satisfacción | Encuestas positivas / respuestas | ≥ 85 % |
| Uso de KB | Tickets resueltos con artículo | ≥ 20 % |

Los reportes y el plan de mejora se desarrollan en [03-reportes-mejora.md](03-reportes-mejora.md).

## 14. Checklist de operación

- [ ] Catálogo de servicios aprobado.
- [ ] Categorías ITIL creadas y documentadas.
- [ ] Perfiles y grupos configurados.
- [ ] Usuarios importados y con entidad.
- [ ] Activos registrados y vinculados.
- [ ] Prioridades y SLA configurados.
- [ ] Calendario laboral asociado.
- [ ] Reglas de asignación y escalamiento probadas.
- [ ] Base de conocimiento con artículos revisados.
- [ ] Notificaciones de correo funcionando.
- [ ] Encuesta de satisfacción activa.
- [ ] Reportes básicos disponibles.
- [ ] Respaldo y cron verificados.

## 15. Referencias

- [Documentación de GLPI](https://glpi-project.org/documentation/) — GLPI Project. Consultado: 2026-12-11.
- [GLPI Agent](https://glpi-agent.readthedocs.io/) — Documentación oficial. Consultado: 2026-12-11.
- [ITIL 4 Foundation](https://www.peoplecert.org/browse-certifications/it-governance-and-service-management/ITIL-1/itil-4-foundation-2565) — PeopleCert. Consultado: 2026-12-11.
- [Guía de instalación de GLPI](https://glpi-install.readthedocs.io/en/latest/) — GLPI Install. Consultado: 2026-12-11.
- [MariaDB Documentation](https://mariadb.org/documentation/) — MariaDB Foundation. Consultado: 2026-12-11.

## 16. Documentos relacionados

- [Instalación de GLPI](01-instalacion-glpi.md)
- [Reportes y mejora](03-reportes-mejora.md)
- [README del proyecto](README.md)
