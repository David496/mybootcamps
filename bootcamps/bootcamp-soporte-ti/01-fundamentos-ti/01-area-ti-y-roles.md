# Lección 1 — El área de TI: funciones, organización y roles

## Introducción y objetivos

Toda empresa que depende de sistemas necesita una función de TI capaz de mantener servicios, atender usuarios y decidir qué tecnología habilita el negocio. Esa función no se limita a reparar equipos: incluye planificación, operación, soporte, seguridad, documentación y mejora continua.

Al terminar la lección, el estudiante podrá:

- Explicar qué es el área de TI y qué valor entrega a Andes Soluciones S.A.C.
- Describir tres modelos de organización de TI y sus ventajas.
- Diferenciar soporte técnico, asistencia de TI, administración de sistemas, infraestructura y desarrollo.
- Identificar funciones, límites y entregables de los roles de técnico de soporte, asistente de TI y analista de soporte.
- Usar comandos de consulta para obtener contexto de un equipo y una cuenta.
- Documentar una solicitud de incorporación de usuario con responsables y verificaciones.

## Definición y explicación conceptual

El **área de TI (Tecnologías de la Información)** es la función organizacional que planifica, implementa, opera y protege los servicios tecnológicos que sostienen los procesos del negocio. Su valor se mide por la continuidad de los servicios, la satisfacción del usuario, la reducción de riesgos y el uso eficiente de los recursos.

Un área de TI madura distingue tres planos:

| Plano | Pregunta que responde | Ejemplo en Andes Soluciones |
|---|---|---|
| Estratégico | ¿Qué tecnología necesita el negocio en los próximos años? | Renovar el ERP y mejorar la disponibilidad de la sede Arequipa |
| Táctico | ¿Cómo organizamos y mejoramos los servicios? | Definir SLA, catálogo de servicios y plan de respaldos |
| Operativo | ¿Cómo mantenemos el servicio hoy? | Restablecer una cuenta, cambiar un disco, atender un ticket |

El área de TI no es un centro de costos aislado. Cada incidente evita pérdidas, cada mejora reduce tiempos y cada control protege información. Esa relación con el negocio debe explicarse en lenguaje de negocio, no solo en términos técnicos.

## Funcionamiento interno y componentes

### Organización de un departamento de sistemas

Existen tres modelos habituales:

| Modelo | Descripción | Ventaja | Riesgo |
|---|---|---|---|
| Centralizado | Un solo equipo de TI atiende todas las sedes | Criterios uniformes y control central | Menor cercanía física y dependencia de la red |
| Descentralizado | Cada sede tiene personal y presupuesto propio | Respuesta local rápida | Duplicidad de criterios y herramientas |
| Híbrido | Gobierno central y presencia local | Equilibrio entre estándar y cercanía | Necesita roles y acuerdos bien definidos |

Andes Soluciones opera con un modelo **híbrido**: la jefatura de TI en Lima define estándares, mientras un técnico de soporte en Arequipa atiende la operación local y escala a infraestructura cuando se requiere un cambio central.

Una estructura posible para la empresa es:

```mermaid
flowchart TD
  GG[Gerencia General] --> GT[Gerencia de TI]
  GT --> INF[Infraestructura y Operaciones]
  GT --> SOP[Soporte al Usuario]
  GT --> DEV[Desarrollo de Sistemas]
  GT --> SEG[Seguridad de la Información]
  INF --> A1[Analista de infraestructura]
  INF --> A2[Administrador de servidores y respaldo]
  SOP --> T1[Técnico de soporte Lima]
  SOP --> T2[Técnico de soporte Arequipa]
  SOP --> AS[Asistente de TI]
  DEV --> D1[Desarrollador de integraciones]
  SEG --> S1[Responsable de seguridad, rol compartido]
```

En empresas pequeñas los roles se combinan. Lo importante no es tener todos los cargos, sino que las responsabilidades estén asignadas y que exista separación de funciones en tareas sensibles, como solicitar un acceso y aprobarlo.

### Componentes de un entorno informático empresarial

El área de TI administra un ecosistema con varias capas:

- **Usuarios y dispositivos**: estaciones de trabajo, laptops, teléfonos, impresoras y periféricos.
- **Red**: switches, access points, routers, firewall, cableado y enlaces entre sedes.
- **Servidores**: dominio, archivos, ERP, correo, respaldo y monitoreo.
- **Almacenamiento**: discos locales, arreglos RAID, NAS y almacenamiento en la nube.
- **Aplicaciones**: Microsoft 365, ERP, sistemas de facturación, herramientas de gestión.
- **Identidad y acceso**: Active Directory, grupos, políticas y autenticación multifactor.
- **Operación**: monitoreo, copias de seguridad, actualizaciones, documentación y mesa de ayuda.
- **Gobierno**: políticas, licenciamiento, riesgos, auditoría y continuidad.

Cada capa depende de las demás. Una aplicación puede fallar porque el servidor está bien pero el DNS no resuelve, o porque el usuario carece de un permiso. El soporte profesional investiga la cadena completa antes de reemplazar equipos.

## Diferencias entre disciplinas

| Disciplina | Enfoque principal | Ejemplo de trabajo | Límite típico |
|---|---|---|---|
| Soporte técnico | Restablecer el servicio al usuario | Desbloquear cuenta, corregir configuración, reemplazar cargador | No diseña la infraestructura ni cambia arquitecturas |
| Asistencia de TI | Apoyo operativo y logístico | Preparar equipos, inventario, entregar periféricos, registrar tickets | No administra servidores críticos sin supervisión |
| Administración de sistemas | Operar servidores y servicios | Active Directory, DNS, DHCP, actualizaciones, respaldos | No define la estrategia de negocio ni desarrolla aplicaciones |
| Infraestructura | Diseñar y sostener plataformas | Red, virtualización, almacenamiento, nube, capacidad | No atiende cada incidencia de usuario de forma directa |
| Desarrollo | Crear y mantener aplicaciones | Módulos del ERP, integraciones, reportes, APIs | No opera la red ni administra el dominio |

Las fronteras no son rígidas. Un técnico de soporte puede administrar un servidor de impresión y un analista de infraestructura puede atender un incidente crítico. Lo que debe existir es claridad sobre **quién decide**, **quién ejecuta** y **quién aprueba**.

### Roles principales

**Técnico de soporte.** Es el primer contacto técnico. Recibe solicitudes, valida identidad, registra el ticket, aplica soluciones conocidas, documenta y escala. Debe dominar Windows, ofimática, redes básicas, diagnóstico de hardware y comunicación con usuarios. No debe modificar servidores de producción sin autorización.

**Asistente de TI.** Apoya la operación: inventario, preparación de equipos, entrega de periféricos, cableado, documentación, seguimiento de tickets y tareas de mantenimiento. Es una excelente puerta de entrada al área y exige orden, trazabilidad y cuidado de los activos.

**Analista de soporte.** Resuelve casos de mayor complejidad, analiza recurrencias, propone mejoras, mantiene la base de conocimiento, coordina escalamientos y puede supervisar la calidad de los tickets. Trabaja con métricas y con causas raíz, no solo con síntomas.

**Administrador de sistemas.** Opera servidores, directorio activo, DNS, DHCP, correo, respaldos, actualizaciones y automatización. Responde por la disponibilidad y por la integridad de los servicios centrales.

**Analista de infraestructura.** Diseña y mantiene red, virtualización, almacenamiento, centros de datos y nube. Define estándares de capacidad, redundancia y monitoreo.

**Desarrollador.** Traduce requerimientos en software, mantiene integraciones y corrige defectos. Debe trabajar con control de versiones, pruebas y documentación técnica.

### Matriz de responsabilidades para una incidencia

| Actividad | Usuario | Técnico L1 | Analista L2 | Infraestructura L3 | Jefatura TI |
|---|---|---|---|---|---|
| Reportar el síntoma | R | C | I | I | I |
| Registrar y clasificar | C | R | C | I | I |
| Diagnosticar y resolver | I | R | R | C | I |
| Aprobar cambio en producción | I | I | C | R | A |
| Comunicar el estado | I | R | C | C | A |
| Cerrar y documentar | C | R | C | I | I |
| Revisar causa raíz | I | C | R | C | A |

R = responsable de ejecutar; A = aprueba; C = consultado; I = informado. La matriz evita dos extremos: que todos decidan y que nadie responda.

## Procedimientos paso a paso

### Procedimiento 1: incorporación de un usuario nuevo

**Objetivo:** entregar a un nuevo colaborador un equipo, identidad y accesos mínimos el primer día.

**Requisitos:** solicitud aprobada por el jefe del área, fecha de ingreso, cargo, sede, tipo de equipo y lista de aplicaciones.

**Preparación:** verificar que exista la aprobación, el activo disponible y la licencia necesaria. No crear accesos antes de la aprobación.

**Pasos:**

1. Crear el ticket de requerimiento con el nombre del colaborador, cargo, área y fecha de ingreso.
2. Crear la cuenta de dominio con convención `inicial + apellido`, por ejemplo `mquispe`.
3. Asignar el grupo global del área y los grupos de aplicaciones aprobados.
4. Configurar el equipo con nombre `WS-LIM-###` o `WS-AQP-###`, unirlo al dominio y aplicar políticas.
5. Instalar el paquete base: navegador, Microsoft 365, antivirus, cliente de VPN si aplica.
6. Configurar correo, Teams, impresoras y acceso a la carpeta compartida del área.
7. Entregar el equipo con acta, registrar número de serie y activo fijo.
8. Explicar al usuario cómo iniciar sesión, cómo crear un ticket y las reglas de seguridad.
9. Verificar con el usuario el acceso a correo, archivos y ERP.
10. Cerrar el requerimiento con evidencias y actualizar el inventario.

**Verificación:** el usuario inicia sesión, recibe correo, accede a su carpeta y abre la aplicación principal. El inventario muestra el equipo asignado y la cuenta habilitada.

**Errores posibles:** grupo incorrecto, licencia sin asignar, equipo con nombre duplicado, política que bloquea la aplicación. Cada error se corrige con evidencia y se registra en el ticket.

### Procedimiento 2: entrega de acceso a una carpeta compartida

**Objetivo:** otorgar acceso a una carpeta de red según el rol del usuario.

**Pasos:**

1. Confirmar la aprobación del dueño de la carpeta o del jefe del área.
2. Identificar el grupo de seguridad existente; evitar permisos directos por usuario.
3. Agregar al usuario al grupo aprobado.
4. Solicitar al usuario cerrar sesión y volver a entrar para actualizar el token de acceso.
5. Verificar el acceso desde el equipo del usuario.
6. Documentar grupo, carpeta, aprobador y fecha.

**Verificación:** el usuario puede abrir la carpeta y crear o editar según el permiso otorgado, sin acceso a carpetas no autorizadas.

## Comandos y herramientas

Los siguientes comandos son de consulta. Algunos requieren PowerShell como administrador o el módulo de Active Directory.

```powershell
Get-ComputerInfo |
  Select-Object CsName, CsDomain, WindowsProductName, OsVersion,
                CsManufacturer, CsModel, CsTotalPhysicalMemory
```

Muestra nombre del equipo, dominio, versión de Windows, fabricante, modelo y memoria total. Es útil para confirmar el contexto antes de diagnosticar.

```powershell
Get-CimInstance Win32_ComputerSystem |
  Select-Object Name, Domain, Manufacturer, Model, TotalPhysicalMemory
```

Consulta el mismo contexto mediante CIM. `TotalPhysicalMemory` se expresa en bytes; dividir entre 1 GB para leerlo en gigabytes.

```powershell
whoami /user
whoami /groups
```

`whoami /user` confirma la identidad efectiva. `whoami /groups` muestra los grupos del token actual; si el usuario acaba de ser agregado a un grupo, el cambio puede no aparecer hasta renovar la sesión.

```powershell
Get-ADUser -Identity mquispe -Properties DisplayName, Enabled, LockedOut,
  LastLogonDate, MemberOf |
  Select-Object DisplayName, Enabled, LockedOut, LastLogonDate, MemberOf
```

Requiere el módulo Active Directory. `LockedOut` indica bloqueo por intentos fallidos; `MemberOf` lista grupos directos. Los grupos anidados se consultan con `Get-ADPrincipalGroupMembership`.

```powershell
Get-ADPrincipalGroupMembership -Identity mquispe |
  Select-Object Name, GroupScope
```

Muestra la pertenencia efectiva directa e indirecta. Es la comprobación adecuada antes de concluir que falta un permiso.

```powershell
Get-NetIPConfiguration
Resolve-DnsName srv-fs01.andes.local
Test-NetConnection srv-fs01.andes.local -Port 445
```

`Get-NetIPConfiguration` muestra IP, gateway y DNS. `Resolve-DnsName` confirma la resolución del servidor de archivos. `Test-NetConnection` verifica conectividad TCP al puerto SMB. Si el nombre no resuelve, el problema puede ser DNS y no la carpeta.

```powershell
gpresult /r /scope:user
```

Muestra las políticas de usuario aplicadas y los grupos de seguridad. Se ejecuta en `cmd` o PowerShell. Si el usuario no ve una unidad mapeada, primero se confirma si la política llegó al equipo.

## Casos de uso empresariales

**Caso A: nuevo ingreso en ventas.** El jefe de ventas solicita el ingreso de una vendedora para el lunes. El asistente de TI prepara el equipo, el técnico crea la cuenta y el analista valida accesos al ERP. La jefatura aprueba el requerimiento. El lunes se verifica el acceso y se firma el acta.

**Caso B: usuario cambiado de área.** Una analista pasa de contabilidad a logística. No se crea una cuenta nueva: se actualiza el grupo del área, se retiran accesos anteriores y se conserva el historial. El cambio se aprueba y se documenta.

**Caso C: técnico de sede remota.** El técnico de Arequipa detecta un problema de red que afecta a toda la sede. Confirma alcance, reúne evidencia y escala a infraestructura. No reinicia el enlace ni cambia el firewall por iniciativa propia.

**Caso D: conflicto de funciones.** Un administrador de sistemas recibe una solicitud para crear una cuenta con privilegios de dominio. Como también podría aprobarla, se aplica separación de funciones: la jefatura aprueba y otro administrador ejecuta.

## Diagnóstico de problemas organizacionales

Los problemas del área de TI no siempre son técnicos. Algunos síntomas y sus causas:

| Síntoma | Causa probable | Acción |
|---|---|---|
| Tickets duplicados | Falta de punto único de contacto | Centralizar el registro y comunicar el canal oficial |
| Usuarios saltan al jefe para pedir soporte | Proceso poco claro o desconfianza | Definir catálogo, SLA y comunicación de estados |
| Técnicos apagan incendios todo el día | Falta de causa raíz y automatización | Analizar recurrencias y crear artículos de conocimiento |
| Accesos excesivos | Grupos mal diseñados y sin revisión | Revisión trimestral de accesos y mínimo privilegio |
| Documentación desactualizada | Nadie es dueño del conocimiento | Asignar responsable y revisar en cada cambio |
| Rotación alta en soporte | Sobrecarga, falta de formación o maltrato | Medir carga, definir turnos y plan de desarrollo |

El diagnóstico organizacional usa entrevistas, revisión de tickets, observación del flujo y métricas. No se resuelve contratando más personal si el problema es un proceso roto.

## Buenas prácticas y seguridad

- Definir por escrito qué decide cada rol y qué requiere aprobación.
- Documentar todo cambio de acceso con aprobador, fecha y justificación.
- Usar grupos en lugar de permisos individuales.
- Mantener un inventario actualizado con responsable y ubicación.
- Revisar permisos al menos una vez por trimestre y al cambiar de puesto.
- No compartir cuentas ni contraseñas, aunque sea para "resolver rápido".
- Separar la cuenta administrativa de la cuenta de correo y navegación.
- Registrar las lecciones aprendidas después de un incidente relevante.
- Proteger la información del usuario y no comentar casos fuera del trabajo.
- Respetar las licencias de software y los acuerdos con proveedores.

## Errores que debe evitar un profesional

- Creer que el área de TI es solo soporte y que el soporte es solo "reinstalar Windows".
- Asignar permisos directamente al usuario porque es más rápido que crear un grupo.
- Crear cuentas antes de recibir la aprobación del jefe del área.
- Mantener accesos de un empleado que cambió de puesto.
- Ocultar un error de configuración para evitar una conversación difícil.
- Prometer una solución sin conocer la dependencia del proveedor.
- Confundir la urgencia del usuario con la prioridad del negocio.
- Cambiar un servidor de producción sin ventana de cambio ni reversión.
- Documentar solo "se reinició el servicio" sin causa ni evidencia.

## Ejemplo práctico guiado

**Solicitud:** "Necesito el acceso a la carpeta de contratos para revisar el expediente del cliente Minera del Sur. Es urgente".

**Paso 1. Validar identidad y contexto.** El solicitante es `mvargas`, analista legal de la sede Lima. Se confirma por teléfono interno y se revisa su jefe inmediato.

**Paso 2. Clasificar.** No es un incidente: es un requerimiento de acceso. La urgencia del usuario no implica prioridad P1.

**Paso 3. Verificar autorización.** La dueña de la carpeta es la gerencia legal. Se solicita aprobación por correo y se adjunta al ticket.

**Paso 4. Revisar el grupo existente.** La carpeta `\\SRV-FS01\Legal\Contratos` está publicada para el grupo `GG-Legal-Contratos-Lectura`. No se otorgan permisos directos.

**Paso 5. Ejecutar.** Se agrega `mvargas` al grupo con PowerShell o la consola de Active Directory, según el procedimiento aprobado.

```powershell
Add-ADGroupMember -Identity "GG-Legal-Contratos-Lectura" -Members "mvargas"
Get-ADGroupMember -Identity "GG-Legal-Contratos-Lectura" |
  Select-Object Name, SamAccountName
```

**Paso 6. Verificar.** El usuario cierra sesión, vuelve a entrar y abre la carpeta. Se comprueba que puede leer los contratos y que no puede modificar ni eliminar.

**Paso 7. Documentar.** El ticket se cierra con la aprobación adjunta, el grupo utilizado, la fecha, la verificación y la recomendación de revisar el acceso en la próxima recertificación.

**Paso 8. Prevenir.** Si la solicitud se repite, se propone una membresía automática basada en el puesto, aprobada por el dueño del dato.

## Preguntas de repaso conceptual

1. ¿Qué diferencia hay entre el plano estratégico, táctico y operativo de TI?
2. ¿Por qué un modelo híbrido puede ser adecuado para una empresa con dos sedes?
3. ¿Qué hace un asistente de TI que no debería hacer sin supervisión?
4. ¿Cuál es la diferencia entre soporte técnico y administración de sistemas?
5. ¿Por qué se usan grupos de seguridad en lugar de permisos por usuario?
6. ¿Qué evidencia debe acompañar una solicitud de acceso aprobada?
7. ¿Qué riesgo existe cuando la misma persona solicita y aprueba un acceso privilegiado?
8. ¿Cómo se demuestra el valor del área de TI con indicadores de negocio?

## Referencias

- [ITIL 4 Foundation](https://www.peoplecert.org/browse-certifications/it-governance-and-service-management/ITIL-1/itil-4-foundation) — PeopleCert. Consultado: 2026-12-11.
- [ISO/IEC 20000-1:2018](https://www.iso.org/standard/70636.html) — ISO. Consultado: 2026-12-11.
- [Active Directory Domain Services overview](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/get-started/virtual-dc/active-directory-domain-services-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-ADUser](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-aduser) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-ADPrincipalGroupMembership](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adprincipalgroupmembership) — Microsoft Learn. Consultado: 2026-12-11.
- [Get-NetIPConfiguration](https://learn.microsoft.com/en-us/powershell/module/nettcpip/get-netipconfiguration) — Microsoft Learn. Consultado: 2026-12-11.
- [Test-NetConnection](https://learn.microsoft.com/en-us/powershell/module/nettcpip/test-netconnection) — Microsoft Learn. Consultado: 2026-12-11.
- [gpresult](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/gpresult) — Microsoft Learn. Consultado: 2026-12-11.
- [NIST SP 800-53 Rev. 5](https://csrc.nist.gov/pubs/sp/800/53/r5/upd1/final) — NIST. Consultado: 2026-12-11.
