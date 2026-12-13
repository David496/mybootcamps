# 03 — Recuperación ante desastres, RPO/RTO y continuidad

## Introducción

Un respaldo sin plan es solo una esperanza. Cuando `SRV-FS01` deja de responder, la empresa no necesita saber qué herramienta se usó: necesita que alguien sepa qué hacer, en qué orden, con qué autoridad y en cuánto tiempo. Esta lección conecta los respaldos con la operación del negocio mediante objetivos medibles (RPO y RTO), planes de recuperación y pruebas reales.

## Objetivos de la lección

Al terminar, el estudiante podrá:

1. Distinguir incidente, emergencia y desastre.
2. Explicar la relación entre BCP, DRP y gestión de continuidad.
3. Definir RPO y RTO por servicio con criterios de negocio.
4. Diseñar una estrategia de recuperación según criticidad y presupuesto.
5. Estructurar un plan de recuperación con roles, runbooks y contactos.
6. Ejecutar y evaluar pruebas de restauración y simulacros.
7. Integrar la recuperación con la respuesta a ransomware.
8. Documentar lecciones aprendidas y mejorar los objetivos.

## 1. Conceptos: incidente, emergencia y desastre

| Nivel | Definición | Ejemplo en Andes | Respuesta |
|---|---|---|---|
| **Incidente** | Evento que afecta a un usuario o servicio limitado | Un archivo borrado, una carpeta sin acceso | Soporte normal, restauración puntual |
| **Emergencia** | Evento que afecta un servicio crítico por horas | `SRV-FS01` caído, volumen corrupto | Plan de continuidad parcial, escalamiento |
| **Desastre** | Evento que afecta la sede o la operación completa | Incendio, inundación, ransomware masivo | Plan de recuperación ante desastres y sitio alterno |

La frontera no la define el técnico solo: la define el impacto en el negocio. Un servidor de archivos caído puede ser una emergencia; un disco de un usuario que falla es un incidente.

## 2. BCP, DRP y continuidad

- **BCP (Business Continuity Plan, plan de continuidad del negocio):** cómo la empresa sigue operando durante y después de una interrupción. Incluye procesos manuales, personal, proveedores y comunicaciones.
- **DRP (Disaster Recovery Plan, plan de recuperación ante desastres):** cómo se restauran la tecnología y los datos. Es un subconjunto técnico del BCP.
- **Gestión de continuidad:** ciclo de análisis, diseño, implementación, pruebas y mejora.

```mermaid
flowchart TB
  BIA[Análisis de impacto en el negocio] --> Crit[Criticidad de servicios]
  Crit --> RPO[RPO / RTO]
  RPO --> Estrategia[Estrategia de recuperación]
  Estrategia --> DRP[Plan de recuperación]
  DRP --> Pruebas[Pruebas y simulacros]
  Pruebas --> Mejora[Lecciones aprendidas]
  Mejora --> BIA
```

El soporte técnico suele ser dueño de los runbooks y de la infraestructura; la jefatura y el negocio aprueban prioridades, presupuesto y aceptación del riesgo residual.

## 3. RPO y RTO

**RPO (Recovery Point Objective, objetivo de punto de recuperación):** cantidad máxima de datos que el negocio acepta perder, expresada en tiempo. Si el RPO es de 4 horas, la copia más reciente no puede tener más de 4 horas de antigüedad.

**RTO (Recovery Time Objective, objetivo de tiempo de recuperación):** tiempo máximo aceptable desde la interrupción hasta el restablecimiento del servicio. Incluye detección, decisión, recuperación y verificación.

```text
Última copia válida          Incidente                 Servicio restablecido
        |                        |                              |
        |<------- RPO ---------->|                              |
        |                        |<---------- RTO ------------->|
        |                        |<---- WRT ---->|
```

**WRT (Work Recovery Time)** es el tiempo necesario para validar datos y reanudar la operación después de restaurar la tecnología. Un RTO de 8 horas con 2 horas de validación implica restaurar la plataforma en 6 horas.

### Matriz de criticidad de Andes Soluciones S.A.C.

| Servicio | Criticidad | RPO | RTO | Estrategia |
|---|---|---|---|---|
| Active Directory, DNS, DHCP | Crítica | 1 h | 2 h | DC secundario, respaldo de system state |
| Servidor de archivos `SRV-FS01` | Alta | 4 h | 8 h | Backup + VM de recuperación |
| Aplicación contable | Crítica | 15 min | 4 h | Backup de base, réplica, proveedor |
| Correo Microsoft 365 | Alta | 1 h | 4 h | Retención del proveedor, backup de terceros |
| Impresión | Media | 24 h | 24 h | Cola alternativa, servidor de respaldo |
| Telefonía IP | Alta | 1 h | 4 h | Proveedor, configuración exportada |
| Página web | Media | 24 h | 8 h | Hosting con réplica |

Estos valores son un ejemplo de diseño, no una verdad universal. Se obtienen con el dueño de cada proceso y se aprueban por la jefatura. El técnico debe explicar el costo de cada objetivo: RPO de 15 minutos exige replicación frecuente; RTO de 2 horas exige infraestructura en espera, no solo un disco de backup.

### Costo versus recuperación

```mermaid
flowchart LR
  A[Backup y restauración<br/>RTO horas-días] --> B[Pilot light<br/>RTO horas]
  B --> C[Warm standby<br/>RTO minutos]
  C --> D[Activo-activo<br/>RTO casi cero]
  A -.-> CostoBajo[Costo bajo] 
  D -.-> CostoAlto[Costo alto]
```

A mayor disponibilidad, mayor costo. No se diseña para RTO cero si el negocio no lo necesita; tampoco se promete RTO de una hora con un solo servidor y copias diarias.

## 4. Estrategias de recuperación

| Estrategia | Qué mantiene listo | RTO típico | Costo | Cuándo usarla |
|---|---|---|---|---|
| **Backup y restauración** | Copias y medios | Horas a días | Bajo | Servicios no críticos |
| **Cold site** | Espacio, energía, red | Días | Bajo | Recuperación diferida |
| **Pilot light** | Datos replicados, infraestructura mínima | Horas | Medio | Aplicaciones importantes |
| **Warm standby** | Entorno secundario encendido y actualizado | Minutos a horas | Medio-alto | Servicios críticos |
| **Hot site / activo-activo** | Ambos sitios operando | Casi cero | Alto | Misión crítica |

En una PYME como Andes, una combinación realista es: backup local para archivos, réplica a la sede secundaria para AD y archivos, y nube para correo y copia inmutable. No se necesita un centro de datos espejo para cumplir objetivos razonables.

## 5. Estructura del plan de recuperación

Un DRP útil cabe en un documento operativo y responde:

1. **Alcance y servicios cubiertos.**
2. **Roles y suplentes:** líder de incidente, responsable de infraestructura, de aplicaciones, de comunicaciones, de seguridad y de negocio.
3. **Criterios de activación:** quién declara el desastre y con qué evidencia.
4. **Contactos:** teléfonos, correos, proveedores, arrendador, seguridad, seguros.
5. **Inventario:** servidores, IP, nombres DNS, licencias, dependencias.
6. **Ubicación de copias y claves:** repositorio, credenciales, procedimiento de acceso.
7. **Runbooks por servicio:** pasos, comandos, validaciones y tiempos.
8. **Orden de recuperación:** red → identidad → almacenamiento → aplicaciones → puestos de trabajo.
9. **Comunicación:** plantillas para usuarios, jefatura y clientes.
10. **Criterios de cierre y regreso a la normalidad.**

### Orden de recuperación recomendado

```mermaid
flowchart LR
  N[Red y conectividad] --> I[Identidad y DNS]
  I --> S[Almacenamiento y datos]
  S --> A[Aplicaciones]
  A --> V[Verificación y comunicación]
  V --> M[Monitoreo 48 h]
```

Sin DNS ni identidad, restaurar el servidor de archivos no devuelve el servicio: los usuarios no podrán autenticarse. Sin red, ninguna copia offsite se puede descargar. El orden importa.

## 6. Runbook: recuperación de `SRV-FS01`

**Objetivo:** restaurar el servicio de archivos en un máximo de 8 horas, con pérdida máxima de 4 horas de datos.

**Requisitos:** copia válida en `SRV-BK01` o nube, credenciales de recuperación, VM o servidor de recuperación, documentación de shares y ACL, ventana autorizada.

```text
T+0     Detectar y declarar la emergencia. Registrar hora y síntoma.
T+15m   Aislar el servidor afectado de la red si hay indicios de ransomware.
T+30m   Verificar la copia más reciente y su integridad. Elegir versión.
T+1h    Preparar el entorno de recuperación (VM aislada o servidor limpio).
T+2h    Restaurar sistema operativo/estado y datos según el orden definido.
T+4h    Validar SMB, DNS, permisos, cuotas y acceso con usuarios piloto.
T+6h    Cambiar el nombre/IP o publicar el recurso recuperado.
T+7h    Comunicar a usuarios y monitorear errores.
T+8h    Cerrar la emergencia y registrar el RTO real.
```

**Validaciones mínimas:**

```powershell
Get-SmbShare -Name "Datos"
Get-SmbShareAccess -Name "Datos"
Get-Volume -DriveLetter E
Get-FsrmQuota | Format-Table Path, Size, Usage
Test-NetConnection -ComputerName SRV-FS01 -Port 445
```

Además: iniciar sesión con un usuario de cada grupo, abrir un archivo real, verificar que las cuotas se aplican, confirmar que el antivirus está activo y que el servidor no está expuesto antes de la validación.

## 7. Pruebas de recuperación

| Tipo de prueba | Qué valida | Riesgo | Frecuencia |
|---|---|---|---|
| **Revisión documental** | El plan está completo y actualizado | Nulo | Trimestral |
| **Tabletop** | Roles, decisiones y comunicación | Nulo | Semestral |
| **Restauración de archivo** | Copia y procedimiento | Bajo | Mensual |
| **Restauración de sistema en aislado** | Runbook técnico completo | Medio | Trimestral |
| **Failover parcial** | Conmutación de un servicio | Medio | Semestral |
| **Simulacro completo** | Continuidad y sitio alterno | Alto | Anual |

### Criterios de éxito

- El servicio queda operativo y validado por el usuario.
- El RTO real es menor o igual al objetivo, o se documenta la desviación.
- El RPO real es menor o igual al objetivo.
- No se pierden datos más allá de lo aceptado.
- El equipo siguió el runbook sin depender de conocimiento informal.
- Se identificaron mejoras con responsable y fecha.

### Acta de prueba

| Campo | Contenido |
|---|---|
| Fecha y hora | Inicio y fin |
| Responsable | Nombre y rol |
| Servicio | `SRV-FS01` / carpeta / VM |
| Versión restaurada | Fecha y ID de la copia |
| RTO objetivo / real | 8 h / valor medido |
| RPO objetivo / real | 4 h / antigüedad de la copia |
| Resultado | Exitoso / parcial / fallido |
| Evidencias | Capturas, hashes, logs |
| Acciones | Correcciones y responsables |

## 8. Recuperación ante ransomware

El ransomware cambia las reglas: la copia conectada puede cifrarse y las credenciales pueden estar comprometidas.

1. **Aislar:** desconectar el equipo o segmento afectado; no apagar si se necesita preservar evidencia (coordinar con seguridad).
2. **Preservar evidencia:** no borrar archivos, notas de rescate ni logs.
3. **Activar el plan:** declarar incidente de seguridad, notificar a jefatura y al responsable de seguridad.
4. **Evaluar alcance:** identificar cuentas, servidores y copias afectadas.
5. **Restaurar desde una copia inmutable o desconectada**, en un entorno limpio y con credenciales nuevas.
6. **Escanear antes de reconectar:** antivirus/EDR actualizado, revisión de persistencia.
7. **Cambiar contraseñas** de cuentas privilegiadas y de servicio; revisar accesos.
8. **Validar y monitorear** durante al menos 48 horas.
9. **Documentar** el incidente y las lecciones aprendidas.

Nunca se debe pagar el rescate como primera opción ni restaurar sobre la infraestructura comprometida sin limpiar. La copia debe ser anterior al cifrado y estar verificada.

## 9. Continuidad del negocio: procesos manuales

Mientras la tecnología se recupera, el negocio debe operar:

- Lista de procesos críticos y su forma manual temporal.
- Formatos y plantillas en papel o en almacenamiento alterno.
- Personal suplente y cadena de mando.
- Proveedores alternos y contactos.
- Comunicación a clientes y autoridades cuando aplique.

El soporte técnico no define estos procesos, pero debe conocerlos para priorizar la recuperación de lo que realmente detiene la operación.

## 10. Diagnóstico de problemas en pruebas

| Síntoma | Causa probable | Acción |
|---|---|---|
| La copia no se puede montar | Repositorio corrupto, cadena incompleta | Probar otra versión, restaurar completo |
| La restauración tarda más que el RTO | Destino lento, red saturada, falta de personal | Medir, optimizar, ajustar objetivo o estrategia |
| Faltan permisos después de restaurar | ACL no incluidas o grupos inexistentes | Restaurar con ACL, validar grupos de AD |
| El servidor recuperado no resuelve DNS | Registro obsoleto o IP en conflicto | Actualizar DNS, verificar nombre/IP |
| La aplicación no arranca | Dependencia, licencia o base inconsistente | Validar orden de recuperación y dependencias |
| Usuarios no acceden al share | Firewall, SMB o credenciales | `Test-NetConnection`, revisar servicio y ACL |
| El simulacro no se completa | Runbook desactualizado | Actualizar contactos, pasos y responsables |

## 11. Buenas prácticas

1. Escribir los runbooks para alguien que no participó en el diseño.
2. Mantener copias del plan fuera de la red y en papel.
3. Probar con usuarios reales, no solo con el equipo de TI.
4. Medir tiempos por etapa, no solo el total.
5. Revisar el plan después de cada cambio importante de infraestructura.
6. Incluir proveedores y sus tiempos de respuesta en el diseño.
7. Documentar el riesgo residual que la empresa acepta.
8. Separar las credenciales de recuperación de las cuentas diarias.
9. Mantener un inventario actualizado de servidores, IP y dependencias.
10. Ensayar la comunicación: en un desastre, la información oportuna reduce el caos.

## 12. Errores que debe evitar un profesional

- Prometer RTO/RPO sin validar la capacidad real de restauración.
- Diseñar un plan que depende de una sola persona.
- Guardar el plan y las credenciales solo en el servidor que puede fallar.
- No incluir el tiempo de detección y decisión dentro del RTO.
- Probar solo la restauración de un archivo y llamarlo “simulacro de DR”.
- Restaurar en la red productiva sin aislar.
- Olvidar DNS, certificados, licencias y cuentas de servicio.
- No actualizar el plan tras migrar servidores o cambiar proveedores.
- Asumir que el proveedor cloud recupera todo; la responsabilidad es compartida.
- No documentar las desviaciones de las pruebas.

## 13. Ejemplo práctico: desastre en la sede principal

**Situación:** un martes a las 09:10, varios usuarios reportan que no pueden abrir `\\SRV-FS01\Datos`. El servidor no responde a ping. El proveedor de virtualización muestra el host con error de almacenamiento. La empresa tiene RTO de 8 horas y RPO de 4 horas para archivos.

**Desarrollo esperado:**

1. 09:15 — Se declara emergencia; se contacta al líder de incidente.
2. 09:30 — Se confirma que el host no volverá en el corto plazo; se activa el runbook.
3. 09:45 — Se verifica la copia de las 06:00 en `SRV-BK01` y la copia inmutable en nube.
4. 10:30 — Se prepara una VM de recuperación en el host secundario con IP temporal.
5. 12:00 — Se restauran datos y ACL; se validan shares y cuotas.
6. 13:30 — Usuarios piloto confirman acceso; se publica el recurso con el nombre `SRV-FS01`.
7. 14:00 — Se comunica a toda la empresa y se monitorea.
8. 14:30 — Cierre: RTO real 5 h 20 min; RPO real 3 h 10 min; ambos dentro del objetivo.

**Lecciones:** la copia funcionó, pero el DNS tardó 40 minutos en actualizarse; se agregó un paso de verificación y un TTL más bajo para el registro del servidor. Se programó una prueba de failover para el trimestre siguiente.

## 14. Preguntas de repaso

1. ¿Cuál es la diferencia entre BCP y DRP?
2. ¿Qué mide el RPO y qué mide el RTO?
3. ¿Por qué el RTO incluye la detección y la validación?
4. ¿Qué estrategia elegiría para un servicio con RTO de 30 minutos?
5. ¿Qué debe contener un runbook para que otra persona pueda ejecutarlo?
6. ¿Cuál es el orden recomendado de recuperación y por qué?
7. ¿Qué valida una prueba tabletop y qué no valida?
8. ¿Cómo se integra la respuesta a ransomware con el plan de DR?
9. ¿Qué hacer si la restauración supera el RTO?
10. ¿Cuándo se actualiza un plan de recuperación?

## Referencias

- [NIST SP 800-34 Rev. 1 — Contingency Planning Guide](https://csrc.nist.gov/pubs/sp/800/34/r1/upd1/final) — Documentación oficial. Consultado: 2026-12-11.
- [NIST Cybersecurity Framework](https://www.nist.gov/cyberframework) — Documentación oficial. Consultado: 2026-12-11.
- [CISA — StopRansomware Guide](https://www.cisa.gov/stopransomware/ransomware-guide) — Documentación oficial. Consultado: 2026-12-11.
- [ISO — ISO 22301 Business continuity](https://www.iso.org/standard/75106.html) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Windows Server Backup](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/windows-server-backup-command-reference) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Backup and recovery](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/windows-server-backup-command-reference) — Documentación oficial. Consultado: 2026-12-11.
- [CISA — Data backups](https://www.cisa.gov/stopransomware/ransomware-guide) — Documentación oficial. Consultado: 2026-12-11.
- [ITIL 4 — Service continuity management](https://www.peoplecert.org/) — Marco oficial. Consultado: 2026-12-11.
