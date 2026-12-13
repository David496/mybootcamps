# Lección 3 — Servicios críticos, continuidad y ética profesional

## Introducción y objetivos

Un área de TI se juzga por cómo sostiene los servicios que el negocio necesita, especialmente cuando algo falla. También se juzga por cómo protege la información y cómo se comunica. La competencia técnica sin ética produce accesos indebidos; la ética sin capacidad técnica produce buenas intenciones y servicios frágiles.

Al terminar la lección, el estudiante podrá:

- Identificar los servicios críticos de Andes Soluciones y sus dependencias.
- Explicar disponibilidad, rendimiento, confiabilidad y continuidad.
- Calcular disponibilidad y relacionar RTO, RPO, MTTR y MTBF.
- Diseñar un plan básico de respaldo y una prueba de restauración.
- Aplicar mínimo privilegio, confidencialidad y manejo responsable de datos.
- Comunicar una indisponibilidad con lenguaje claro y frecuencia definida.
- Analizar un caso de pérdida de información y un dilema de acceso.

## Definición y explicación conceptual

### Servicio crítico

Un **servicio crítico** es aquel cuya interrupción produce un impacto inaceptable en la operación, la seguridad, el cumplimiento o la reputación de la empresa. La criticidad no depende del costo del servidor, sino del proceso que sostiene.

Catálogo de referencia de Andes Soluciones:

| Servicio | Función | Usuarios | Criticidad | Dependencias |
|---|---|---|---|---|
| Active Directory | Autenticación y autorización | 80 | Alta | DNS, red, controladores de dominio |
| DNS interno | Resolución de nombres | 80 | Alta | AD, red |
| DHCP | Asignación de direcciones | 80 | Alta | Red, servidores |
| Archivos | Carpetas compartidas y contratos | 60 | Alta | AD, almacenamiento, red |
| ERP | Facturación y operación comercial | 45 | Crítica | Servidor, base de datos, red |
| Correo | Comunicación con clientes | 80 | Alta | Microsoft 365, internet, DNS |
| Respaldo | Recuperación de información | Toda la empresa | Crítica | Almacenamiento, red, credenciales |
| Red e internet | Conectividad entre sedes y servicios | 80 | Crítica | Enlaces, switches, firewall |
| Impresión | Documentos operativos | 50 | Media | Red, servidores de impresión |
| Telefonía | Atención a clientes | 30 | Media | Red, proveedor |

### Disponibilidad

La **disponibilidad** es la proporción del tiempo en que un servicio funciona según lo acordado.

```text
Disponibilidad (%) = ((Tiempo total - Tiempo indisponible) / Tiempo total) × 100
```

Ejemplo: un servicio debía operar 720 horas en un mes y estuvo caído 2 horas.

```text
((720 - 2) / 720) × 100 = 99,72 %
```

| Disponibilidad | Indisponibilidad aproximada al año | Uso típico |
|---|---|---|
| 99 % | 3,65 días | Servicios internos tolerantes |
| 99,9 % | 8,76 horas | Aplicaciones de negocio |
| 99,99 % | 52,6 minutos | Servicios críticos |
| 99,999 % | 5,26 minutos | Plataformas de alta disponibilidad |

Las cifras son referenciales: la disponibilidad debe medirse en la ventana de operación acordada. Un servicio que solo se usa de 08:00 a 18:00 no debería calcularse sobre 24 horas si el negocio acepta esa ventana.

### Rendimiento y confiabilidad

- **Rendimiento:** capacidad de responder dentro de tiempos aceptables. Se mide con latencia, tiempo de respuesta, throughput y uso de recursos.
- **Confiabilidad:** probabilidad de funcionar sin fallar durante un período. Se relaciona con MTBF.
- **Capacidad:** recursos disponibles para absorber la demanda actual y la proyectada.

Un servicio puede estar disponible pero ser inutilizable por lentitud. "Disponible" no significa "satisfactorio".

### MTTR y MTBF

```text
MTTR = Tiempo total de reparación / Número de reparaciones
MTBF = Tiempo total operativo / Número de fallas
```

Si un servidor falló 3 veces en 2.000 horas y acumuló 6 horas de reparación:

```text
MTTR = 6 / 3 = 2 horas
MTBF = (2.000 - 6) / 3 ≈ 664,7 horas
```

El MTTR alto indica que la recuperación es lenta; el MTBF bajo indica que las fallas son frecuentes. Se mejoran con causas distintas: el primero con runbooks, repuestos y automatización; el segundo con calidad, mantenimiento y diseño.

### Continuidad y recuperación

| Concepto | Pregunta | Ejemplo |
|---|---|---|
| Continuidad del negocio | ¿Cómo seguimos operando durante la crisis? | Facturar en modo manual mientras vuelve el ERP |
| Recuperación ante desastres | ¿Cómo restauramos la tecnología? | Restaurar el ERP en la sede alterna |
| Respaldo | ¿Cómo recuperamos datos? | Restaurar una carpeta desde la copia nocturna |
| Alta disponibilidad | ¿Cómo evitamos una interrupción? | Dos controladores de dominio y RAID |
| Réplica | ¿Cómo mantenemos una copia cerca? | Replicación de archivos entre sedes |

**RTO (Recovery Time Objective)** es el tiempo máximo aceptable para restaurar el servicio. **RPO (Recovery Point Objective)** es la cantidad máxima de datos que se acepta perder, expresada en tiempo.

| Servicio | RTO ejemplo | RPO ejemplo | Estrategia |
|---|---|---|---|
| Active Directory | 2 horas | 0 | Dos controladores y respaldo de estado del sistema |
| DNS | 1 hora | 0 | Servidores redundantes |
| Archivos | 4 horas | 1 hora | Copia diaria e incremental cada hora |
| ERP | 4 horas | 15 minutos | Respaldo de base de datos y réplica |
| Correo | 4 horas | 1 hora | Plataforma en la nube y retención |
| Respaldo | 8 horas | 24 horas | Copia fuera del sitio y pruebas |

Los valores son ejemplos de diseño, no compromisos contractuales. Cada empresa debe validarlos con las áreas dueñas de los procesos.

### Respaldo 3-2-1

La regla **3-2-1** propone:

- **3** copias de los datos.
- **2** medios o plataformas distintas.
- **1** copia fuera del sitio.

Se agrega una recomendación frecuente: una copia inmutable o desconectada para protegerla de ransomware y borrados maliciosos. Una réplica no reemplaza un respaldo: si un usuario borra un archivo, la réplica reproduce el borrado.

### Responsabilidad de TI

| Responsabilidad | Qué implica | Evidencia |
|---|---|---|
| Custodia de la información | Proteger datos y accesos | Controles, registros, revisiones |
| Mínimo privilegio | Dar solo lo necesario | Grupos y aprobaciones |
| Cambios controlados | Evitar improvisaciones | Ticket, aprobación, reversión |
| Documentación | Permitir operación y auditoría | Runbooks, inventario, diagramas |
| Licenciamiento | Usar software legal | Registro de licencias |
| Gestión de proveedores | Exigir niveles de servicio | Contratos y reportes |
| Continuidad | Preparar y probar recuperación | Planes y simulacros |
| Comunicación | Informar con claridad y oportunidad | Avisos y bitácoras |

### Ética y confidencialidad

El acceso privilegiado permite ver información que no pertenece al técnico. La ética profesional exige:

- **Confidencialidad:** no divulgar datos, credenciales, incidentes ni conversaciones.
- **Integridad:** no modificar registros, archivos o evidencias sin autorización.
- **Disponibilidad:** no ejecutar acciones que pongan en riesgo el servicio.
- **Legalidad:** respetar leyes de protección de datos, contratos y licencias.
- **Imparcialidad:** no favorecer a un usuario por amistad ni perjudicar a otro por conflicto.
- **Transparencia:** reconocer errores y reportarlos a tiempo.
- **Competencia:** no aceptar tareas para las que no se está capacitado sin supervisión.

### Clasificación de la información

| Clase | Ejemplo | Manejo |
|---|---|---|
| Pública | Comunicados de prensa | Difusión controlada por comunicación |
| Interna | Manuales de procedimiento | Solo personal autorizado |
| Confidencial | Contratos, nómina, datos de clientes | Acceso por necesidad y registro |
| Restringida | Credenciales, claves, datos sensibles | Cifrado, acceso mínimo y auditoría |

### Comunicación con usuarios y áreas de negocio

Una comunicación profesional durante un incidente debe incluir:

1. Qué servicio está afectado.
2. A quién afecta y desde cuándo.
3. Impacto en el negocio, en lenguaje claro.
4. Acción que está tomando TI.
5. Qué puede hacer el usuario mientras tanto.
6. Próxima actualización y canal oficial.

Ejemplo: "El acceso a la carpeta de Contratos está interrumpido desde las 09:20 para el área Legal. Estamos restaurando la información desde el respaldo de las 08:00. Mientras tanto, solicite los documentos urgentes al correo del área. Enviaremos una actualización a las 10:00 o antes si se restablece el servicio."

No se debe especular con causas no confirmadas, culpar a personas ni prometer una hora que no se puede cumplir. Es mejor decir "a las 10:00 tendremos una actualización" que "en 20 minutos queda".

## Arquitectura y dependencias

```mermaid
flowchart TD
  U[Usuarios] --> RED[Red corporativa]
  RED --> AD[Active Directory / DNS]
  RED --> FS[Servidor de archivos]
  RED --> ERP[ERP y base de datos]
  RED --> MAIL[Correo en la nube]
  RED --> PRINT[Servidor de impresión]
  AD --> DNS[DNS interno]
  FS --> STO[Almacenamiento y RAID]
  ERP --> DB[Base de datos]
  ERP --> API[Integraciones]
  FS --> BK[Respaldo]
  ERP --> BK
  BK --> OFF[Copia fuera del sitio]
  RED --> FW[Firewall e internet]
  MAIL --> FW
```

La caída de DNS afecta el inicio de sesión, la resolución de archivos y el acceso al ERP, aunque los servidores de aplicación estén encendidos. Por eso el mapa de dependencias es una herramienta de diagnóstico y de continuidad.

## Caso realista: borrado accidental en el servidor de archivos

**09:20.** La asistente de Legal informa que no encuentra la carpeta `Contratos-2026` en `\\SRV-FS01\Legal`. Otros usuarios del área confirman que la carpeta desapareció. No es una caída del servidor, pero sí una pérdida de información crítica.

**09:22.** L1 registra el ticket `INC-2026-001302`, prioridad P1 por impacto en contratos y posible pérdida de datos. No intenta "recuperar" con herramientas no autorizadas ni permite que el usuario escriba en la unidad.

**09:25.** L1 confirma el alcance con `Get-SmbShare` y `Get-SmbSession` en el servidor, con permisos de solo lectura y autorización:

```powershell
Get-SmbShare -CimSession SRV-FS01 |
  Where-Object Name -eq 'Legal' |
  Select-Object Name, Path, Description
Get-SmbSession -CimSession SRV-FS01 |
  Select-Object ClientComputerName, ClientUserName, NumOpens
```

La carpeta compartida existe y hay sesiones abiertas. El problema no es la red ni el servicio SMB: la carpeta física fue eliminada o movida.

**09:30.** L2 revisa la papelera de reciclaje del volumen y los eventos de auditoría. Si la auditoría de acceso a objetos está habilitada, busca eventos 4663 o 4660. Si no hay evidencia suficiente, no acusa a nadie: la prioridad es recuperar.

**09:35.** L2 restaura desde el respaldo más reciente validado. Antes de sobrescribir, restaura en una ruta temporal `D:\Restauracion\Contratos-2026` y compara cantidad de archivos, fechas y tamaños. No restaura directamente sobre la carpeta de producción.

**09:50.** Se verifica que los archivos estén completos y que los permisos heredados sean los correctos. Se mueve la carpeta restaurada a su ubicación original con autorización del dueño del dato.

**10:05.** El usuario abre la carpeta y confirma que los documentos están completos. Se revisa el RPO: el respaldo era de las 08:00, por lo que se perdieron hasta 1 hora y 20 minutos de cambios. Se informa con transparencia.

**10:15.** Cierre. Se documenta causa probable (borrado accidental), solución, archivos recuperados, archivos no recuperables, RPO real y acciones preventivas. Se propone habilitar versiones anteriores, auditoría de objetos y una papelera de retención.

**Aprendizajes:**

- La copia debe probarse; un respaldo que nunca se restaura no es una garantía.
- Restaurar en una ruta temporal evita dañar la evidencia y permite comparar.
- El RPO debe comunicarse al negocio en tiempo, no en porcentajes.
- La auditoría ayuda a investigar, pero no reemplaza la recuperación.
- La causa raíz puede requerir un cambio de permisos o de cultura.

## Caso realista: solicitud indebida de acceso

**Situación:** el jefe de un área solicita por chat el acceso a la carpeta de Recursos Humanos para "revisar unos documentos de un colaborador". No adjunta aprobación, no indica el expediente y pide que no se registre el ticket "para no hacer ruido".

**Análisis:**

- La carpeta contiene datos personales y está clasificada como confidencial.
- El jefe no es el dueño de la información ni tiene aprobación de la gerencia correspondiente.
- La solicitud pide evitar el registro, lo que impide auditoría.
- El técnico no debe juzgar la intención, pero sí aplicar el procedimiento.

**Respuesta profesional:** "Para otorgar acceso a información de Recursos Humanos necesito la aprobación del gerente de RR. HH. y el detalle del expediente. El acceso quedará registrado en el ticket y con vigencia limitada. Puedo ayudarte a solicitar la aprobación ahora mismo."

**Acción:** se crea un requerimiento, se solicita aprobación, se otorga acceso temporal si corresponde y se retira al finalizar. Si el jefe insiste, se escala a la jefatura de TI y a seguridad de la información. La negativa no es una confrontación: es cumplimiento.

## Procedimientos paso a paso

### Procedimiento 1: revisar el catálogo de servicios críticos

**Objetivo:** mantener actualizada la lista de servicios, dueños y dependencias.

1. Reunirse con cada área dueña de proceso.
2. Identificar los servicios que sostienen ingresos, cumplimiento y atención.
3. Documentar usuarios, horario, criticidad y dependencias.
4. Definir RTO y RPO con el negocio, no solo con TI.
5. Validar la existencia de respaldo, monitoreo y documentación.
6. Revisar el catálogo cada seis meses o después de un cambio mayor.

**Verificación:** cada servicio crítico tiene dueño, RTO, RPO, plan de recuperación y responsable técnico.

### Procedimiento 2: probar una restauración

**Objetivo:** demostrar que el respaldo sirve antes de necesitarlo.

1. Seleccionar un archivo o carpeta de prueba, no datos de producción.
2. Verificar la fecha y el alcance del respaldo.
3. Restaurar en un entorno aislado o en una ruta temporal.
4. Comparar cantidad, tamaño y contenido.
5. Medir el tiempo de restauración y compararlo con el RTO.
6. Registrar el resultado, los errores y las mejoras.
7. Destruir la copia temporal de forma segura al finalizar.

**Verificación:** el archivo restaurado abre correctamente y el tiempo medido cumple el RTO acordado.

### Procedimiento 3: comunicar una indisponibilidad

1. Confirmar el impacto con evidencia, no con suposiciones.
2. Designar un responsable de comunicación.
3. Emitir el primer aviso con servicio, impacto, hora y próxima actualización.
4. Usar el canal oficial: correo, portal o cartelera corporativa.
5. Actualizar aunque no haya solución; la ausencia de información genera más tickets.
6. Evitar detalles técnicos innecesarios y datos personales.
7. Emitir el aviso de restablecimiento con verificación y próximo paso.
8. Documentar la línea de tiempo para la revisión posterior.

### Procedimiento 4: atender una solicitud de acceso sensible

1. Verificar identidad y rol del solicitante.
2. Identificar el dueño de la información.
3. Solicitar aprobación por escrito.
4. Definir alcance y vigencia del acceso.
5. Otorgar mediante grupo, no con permiso directo.
6. Registrar en el ticket.
7. Verificar y comunicar.
8. Retirar el acceso al vencer y dejar evidencia.

## Comandos y herramientas

```powershell
Get-Service -Name ADWS, DNS, DHCPServer, LanmanServer |
  Select-Object Name, Status, StartType
```

Muestra el estado de servicios clave. `Running` indica que el servicio está iniciado; no garantiza que la función responda correctamente. Un servicio puede estar en ejecución y aun así tener un error de configuración.

```powershell
Get-SmbShare -CimSession SRV-FS01 |
  Select-Object Name, Path, Description
Get-SmbSession -CimSession SRV-FS01 |
  Select-Object ClientComputerName, ClientUserName, NumOpens
```

`Get-SmbShare` lista los recursos compartidos y su ruta física. `Get-SmbSession` muestra qué equipos y usuarios tienen sesiones abiertas. Ayudan a separar un problema de red de un problema de permisos o de carpeta.

```powershell
Get-Volume -CimSession SRV-FS01 |
  Select-Object DriveLetter, FileSystemLabel, HealthStatus,
                SizeRemaining, Size
```

Muestra espacio libre y estado de los volúmenes. Un volumen con poco espacio puede impedir guardar archivos y afectar aplicaciones.

```powershell
Get-PhysicalDisk -CimSession SRV-FS01 |
  Select-Object DeviceId, FriendlyName, MediaType, HealthStatus,
                OperationalStatus, Size
```

Muestra el estado de los discos físicos. `HealthStatus` con valor `Warning` o `Unhealthy` requiere revisión; no se debe reemplazar un disco sin confirmar el estado del arreglo y la política del fabricante.

```powershell
dcdiag /test:dns /v
repadmin /showrepl
```

`dcdiag` ejecuta pruebas de estado del controlador de dominio; `repadmin /showrepl` muestra el estado de replicación. Requieren herramientas de Active Directory y permisos adecuados. Se usan para diagnosticar problemas de autenticación y DNS, no para "probar" cambios sin autorización.

```powershell
nslookup srv-dc01.andes.local
Resolve-DnsName srv-dc01.andes.local -Type A
Test-NetConnection srv-dc01.andes.local -Port 53
```

Confirman resolución y conectividad con DNS. Si el nombre no resuelve pero la IP responde, el problema está en la resolución, no en la red física.

```powershell
Get-WinEvent -LogName 'Microsoft-Windows-Backup' -MaxEvents 20 |
  Select-Object TimeCreated, Id, LevelDisplayName, Message
```

Consulta eventos de Windows Server Backup si la función está instalada y el registro existe. Un respaldo "exitoso" debe verificarse con una restauración de prueba; el evento solo confirma que el trabajo terminó.

## Diagnóstico de problemas

| Síntoma | Hipótesis | Comprobación | Acción |
|---|---|---|---|
| Nadie inicia sesión | AD o DNS caído | `dcdiag`, `nslookup`, servicios | Restaurar servicio y comunicación |
| Carpeta desapareció | Borrado o cambio de ruta | `Get-SmbShare`, papelera, auditoría | Restaurar en ruta temporal |
| ERP lento | Base de datos, red o servidor | Latencia, recursos, logs | Escalar a L3 y comunicar |
| Respaldo falla | Credenciales, espacio o agente | Evento de respaldo, volumen | Corregir y reprogramar |
| Usuarios sin IP | DHCP detenido o ámbito lleno | `Get-DhcpServerv4Scope` | Ampliar ámbito o reiniciar con aprobación |
| Acceso denegado a carpeta | Grupo o credencial | `whoami /groups`, `cmdkey /list` | Corregir permiso o credencial |
| Correo no llega | Nube, DNS o filtro | Estado del servicio, `Resolve-DnsName` | Escalar al proveedor |
| Usuario pide datos de otro | Solicitud indebida | Aprobación y dueño del dato | Negar y escalar |

## Buenas prácticas y seguridad

- Documentar los servicios críticos con dueño, RTO y RPO.
- Probar restauraciones al menos una vez por trimestre.
- Mantener una copia fuera del sitio y protegida contra borrado.
- No usar la cuenta de administrador para correo ni navegación.
- Verificar la identidad antes de otorgar accesos.
- Aplicar mínimo privilegio y revisar permisos periódicamente.
- Registrar los cambios y mantener un plan de reversión.
- Comunicar con transparencia, sin culpar a personas.
- No compartir información de un área con otra sin autorización.
- Reportar conflictos de interés y solicitudes sospechosas.
- Capacitar a los usuarios en phishing, contraseñas y manejo de datos.
- Conservar evidencia ante un incidente de seguridad.

## Errores que debe evitar un profesional

- Llamar "crítico" a todo para justificar urgencia.
- Prometer RTO sin haber probado la restauración.
- Guardar el respaldo solo en el mismo servidor.
- Restaurar directamente sobre producción sin comparar.
- Otorgar acceso "temporal" y olvidar retirarlo.
- Revisar información personal por curiosidad.
- Compartir capturas con datos de clientes en grupos informales.
- Ocultar un error de cambio para evitar consecuencias.
- Comunicar una causa antes de confirmarla.
- Culpar al usuario en el ticket o en el correo.
- Ignorar una solicitud de acceso indebida por "no ser mi tema".

## Ejemplo práctico guiado

**Solicitud:** el área de Facturación reporta que el ERP no responde desde las 11:05. Hay 12 usuarios afectados y se acerca el cierre diario.

**Paso 1. Clasificar.** Servicio crítico, impacto alto, urgencia alta → P1. Se activa el protocolo de comunicación.

**Paso 2. Confirmar alcance.** ¿Todos los usuarios o solo la sede Lima? ¿El portal del ERP responde? ¿La base de datos está en línea? Se ejecutan pruebas desde dos equipos y desde la sede Arequipa.

**Paso 3. Revisar dependencias.** Se comprueba red, DNS, servidor de aplicación y base de datos. Un `Test-NetConnection` al puerto del ERP confirma si hay respuesta TCP. Los logs de la aplicación muestran errores de conexión a la base de datos.

**Paso 4. Comunicar.** Se envía el primer aviso: servicio afectado, impacto, hora, acción en curso y próxima actualización a las 11:30. No se afirma la causa todavía.

**Paso 5. Escalar.** L2 confirma que la base de datos está en línea pero rechaza conexiones por límite de sesiones. L3 revisa el parámetro y el crecimiento anormal. Se aplica un cambio aprobado y con reversión.

**Paso 6. Verificar.** Los usuarios de prueba acceden, se confirma con Facturación y se monitorea durante 30 minutos.

**Paso 7. Cerrar y aprender.** Se documenta la línea de tiempo, la causa, el cambio, el impacto y la acción preventiva (alerta de sesiones y revisión de la aplicación). Se actualiza el runbook y se programa una prueba de carga.

## Preguntas de repaso conceptual

1. ¿Qué hace crítico a un servicio y quién debe validar esa criticidad?
2. ¿Cómo se calcula la disponibilidad de un servicio con ventana de operación definida?
3. ¿Qué diferencia hay entre RTO y RPO?
4. ¿Por qué una réplica no es un respaldo?
5. ¿Qué significa la regla 3-2-1 y qué copia adicional se recomienda?
6. ¿Qué responsabilidades tiene TI sobre la información del usuario?
7. ¿Cómo se responde a una solicitud de acceso sin aprobación?
8. ¿Qué debe incluir un mensaje de indisponibilidad?
9. ¿Por qué no se debe restaurar directamente sobre la carpeta de producción?
10. ¿Qué evidencia demuestra que un plan de continuidad funciona?

## Referencias

- [ITIL 4 Foundation](https://www.peoplecert.org/browse-certifications/it-governance-and-service-management/ITIL-1/itil-4-foundation) — PeopleCert. Consultado: 2026-12-11.
- [ISO 22301:2019](https://www.iso.org/standard/75106.html) — ISO, sistemas de gestión de continuidad del negocio. Consultado: 2026-12-11.
- [ISO/IEC 27001:2022](https://www.iso.org/standard/27001) — ISO, sistemas de gestión de seguridad de la información. Consultado: 2026-12-11.
- [NIST SP 800-34 Rev. 1](https://csrc.nist.gov/pubs/sp/800/34/r1/upd1/final) — NIST, planificación de contingencia. Consultado: 2026-12-11.
- [NIST SP 800-88 Rev. 1](https://csrc.nist.gov/pubs/sp/800/88/r1/final) — NIST, sanitización de medios. Consultado: 2026-12-11.
- [Windows Server Backup command reference](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/windows-server-backup-command-reference) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-SmbShare](https://learn.microsoft.com/en-us/powershell/module/smbshare/get-smbshare) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-SmbSession](https://learn.microsoft.com/en-us/powershell/module/smbshare/get-smbsession) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-Volume](https://learn.microsoft.com/en-us/powershell/module/storage/get-volume) — Microsoft Learn. Consultado: 2026-12-11.
- [dcdiag](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/dcdiag) — Microsoft Learn. Consultado: 2026-12-11.
- [repadmin](https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-server-2012-r2-and-2012/cc770963(v=ws.11)) — Microsoft Learn. Consultado: 2026-12-11.
