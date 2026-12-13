# Lección 03 — Teams, SharePoint y OneDrive

## Introducción y objetivos

Teams, SharePoint y OneDrive forman el núcleo de colaboración de Microsoft 365. Teams aporta la conversación y las reuniones; SharePoint, los sitios y bibliotecas donde vive el trabajo departamental; OneDrive, el espacio personal de cada usuario. Los tres comparten el mismo motor de archivos y los mismos permisos, lo que explica por qué un problema de acceso puede aparecer en varias aplicaciones a la vez.

Al finalizar la lección, el estudiante podrá:

- Crear equipos, canales y membresías con criterios de gobierno.
- Configurar reuniones, salas de espera, presentadores y grabaciones según la política.
- Administrar sitios, bibliotecas, versiones y permisos de SharePoint.
- Sincronizar OneDrive y SharePoint con Windows, y diagnosticar errores de sincronización.
- Explicar el uso de Word, Excel, PowerPoint, Forms, Planner, Lists, Bookings y Power Automate en el trabajo diario.
- Resolver problemas de acceso, archivos y reuniones con evidencia y mínimo privilegio.

## 1. Teams: equipos, canales y arquitectura

Un **equipo** es un espacio de colaboración con miembros, propietarios, conversaciones y archivos. Un **canal** es una subdivisión temática dentro del equipo. Cada canal estándar tiene una carpeta en la biblioteca de documentos del sitio de SharePoint asociado; los archivos no viven “dentro de Teams”, sino en SharePoint.

```mermaid
flowchart LR
  T["Equipo<br/>Soporte TI"] --> C1["Canal<br/>General"]
  T --> C2["Canal<br/>Incidentes"]
  T --> C3["Canal privado<br/>Coordinación"]
  T --> S["Sitio SharePoint<br/>del equipo"]
  C1 --> F1["Carpeta General"]
  C2 --> F2["Carpeta Incidentes"]
  C3 --> F3["Carpeta privada"]
  S --> L["Biblioteca de documentos"]
```

Tipos de canal:

| Tipo | Visibilidad | Uso | Consideración |
|---|---|---|---|
| Estándar | Todos los miembros del equipo | Trabajo habitual | Archivos en la biblioteca del equipo |
| Privado | Solo miembros invitados al canal | Temas confidenciales | Subconjunto de personas, sitio propio |
| Compartido | Personas de varios equipos | Proyectos entre áreas | Requiere gobierno de identidad y permisos |

Roles:

- **Propietario:** administra miembros, configuración y canales. Debe haber al menos dos por equipo crítico.
- **Miembro:** participa en conversaciones y archivos según permisos.
- **Invitado:** usuario externo con acceso limitado; se administra desde Entra ID y las políticas de acceso externo.

Reglas de gobierno:

1. Un equipo por área o proyecto, no un equipo por persona.
2. Nombre claro y descripción con propósito y responsable.
3. Propietarios identificados y revisados semestralmente.
4. Canales con nombres de tema, no “varios” ni “general 2”.
5. Archivos en la biblioteca del canal, no adjuntos repetidos en conversaciones.
6. Equipos temporales con fecha de archivo o eliminación.

## 2. Crear un equipo y sus canales

### 2.1 Desde Teams

1. Abrir Teams → **Equipos → Crear equipo**.
2. Elegir **Desde cero** o una plantilla.
3. Definir nombre, descripción y visibilidad (privado o público).
4. Agregar propietarios y miembros.
5. Crear canales estándar para los flujos de trabajo.
6. Publicar una guía breve en el canal General.

La visibilidad pública permite que cualquier usuario de la organización se una; la privada exige invitación. Para áreas con información sensible, usar privada y revisar la política de descubrimiento.

### 2.2 Con PowerShell

```powershell
Install-Module MicrosoftTeams -Scope CurrentUser -Repository PSGallery
Connect-MicrosoftTeams

$Equipo = New-Team -DisplayName "Soporte TI" `
    -Description "Operación diaria del área de soporte" `
    -Visibility Private `
    -Owner "ana.torres@andes.com.pe"

$Equipo.GroupId

New-TeamChannel -GroupId $Equipo.GroupId `
    -DisplayName "Incidentes" `
    -Description "Tickets y seguimiento diario" `
    -MembershipType Standard

Add-TeamUser -GroupId $Equipo.GroupId `
    -User "luis.ramos@andes.com.pe" `
    -Role Member
```

`New-Team` crea el equipo y su sitio de SharePoint; puede tardar varios minutos. `GroupId` es el identificador que se usa en los comandos siguientes. `New-TeamChannel` con `MembershipType Private` crea un canal privado; el usuario que lo crea queda como propietario y debe agregar miembros.

Verificación:

```powershell
Get-Team | Select-Object DisplayName, GroupId, Visibility, Archived
Get-TeamChannel -GroupId $Equipo.GroupId | Select-Object DisplayName, MembershipType
Get-TeamUser -GroupId $Equipo.GroupId | Select-Object User, Role
```

## 3. Reuniones y permisos

Una reunión de Teams combina audio, video, uso compartido, chat y grabación. La política determina qué puede hacer el organizador y qué ven los asistentes.

| Control | Opciones habituales | Efecto |
|---|---|---|
| Sala de espera | Todos, solo invitados, solo organizador | Quién entra sin aprobación |
| Presentadores | Todos, organización, personas específicas | Quién puede compartir pantalla |
| Grabación | Permitida o bloqueada | Guarda video en OneDrive/SharePoint del organizador |
| Transcripción | Permitida o bloqueada | Genera texto de la reunión |
| Participantes externos | Permitidos o bloqueados | Acceso de cuentas fuera del tenant |
| Chat | Permitido o limitado | Conversación antes, durante y después |
| Dial-in | Según plan y operador | Entrada por teléfono |

### 3.1 Configurar una reunión

1. Abrir el calendario de Teams y seleccionar **Nueva reunión**.
2. Escribir título, hora y asistentes.
3. En **Opciones de reunión**, definir quién evita la sala de espera y quién puede presentar.
4. Activar o desactivar grabación y transcripción según la política.
5. Guardar y enviar la invitación.
6. Probar audio y cámara antes de la reunión.
7. Compartir el enlace con los invitados externos solo si el acceso externo está habilitado.

### 3.2 Políticas con PowerShell

```powershell
Connect-MicrosoftTeams
Get-CsTeamsMeetingPolicy | Select-Object Identity, AutoAdmittedUsers, AllowCloudRecording

Set-CsTeamsMeetingPolicy -Identity Global `
    -AutoAdmittedUsers "EveryoneInCompanyExcludingGuests" `
    -AllowCloudRecording $true `
    -AllowTranscription $true
```

`AutoAdmittedUsers` controla la sala de espera: `Everyone`, `EveryoneInCompany`, `EveryoneInCompanyExcludingGuests`, `InvitedUsers` u `OrganizerOnly`. La política Global afecta a todo el tenant; para un grupo específico se crea una política y se asigna con `Grant-CsTeamsMeetingPolicy`. No se cambia Global para resolver el caso de una persona.

### 3.3 Grabaciones y transcripciones

La grabación se guarda en OneDrive del organizador (reuniones no de canal) o en SharePoint (reuniones de canal). Requiere que el organizador tenga almacenamiento disponible y que la política lo permita. La transcripción se genera después y puede tardar. Antes de grabar, informar a los participantes y respetar la política de privacidad; una reunión con datos sensibles puede requerir consentimiento.

## 4. SharePoint: sitios, bibliotecas y permisos

SharePoint organiza el contenido en **sitios**. Un sitio contiene bibliotecas, listas, páginas y permisos. La biblioteca **Documentos** es la más usada y ofrece versiones, metadatos, vistas y flujos de aprobación.

### 4.1 Estructura recomendada

| Nivel | Ejemplo | Responsable |
|---|---|---|
| Sitio de área | `https://andes.sharepoint.com/sites/TI` | Jefatura de TI |
| Biblioteca | Documentos, Procedimientos, Inventario | Propietario del sitio |
| Carpeta | Red, Servidores, Usuarios | Coordinador de área |
| Archivo | `PROC-001-Alta-Usuario.docx` | Autor y revisor |

Convención de nombres: sin espacios innecesarios, sin caracteres prohibidos (`" * : < > ? / \ |`), con prefijo de tipo y número. Ejemplo: `PROC-001-Alta-Usuario.docx`.

### 4.2 Permisos

SharePoint usa grupos de sitio:

- **Propietarios:** control total, incluida la administración de permisos.
- **Miembros:** editan contenido.
- **Visitantes:** leen contenido.
- **Grupos personalizados:** permisos específicos por biblioteca o carpeta.

La herencia permite que un elemento reciba los permisos del padre. Al romper la herencia se crean permisos únicos; hay que documentar por qué y revisar quién queda con acceso. Los enlaces de uso compartido (`Anyone`, `People in your organization`, `Specific people`) son otra vía de acceso y deben revisarse en la configuración del sitio.

```mermaid
flowchart TD
  S["Sitio TI"] --> G1["Propietarios"]
  S --> G2["Miembros"]
  S --> G3["Visitantes"]
  S --> B["Biblioteca Procedimientos"]
  B -->|"Herencia"| G1
  B -->|"Herencia"| G2
  B -->|"Permiso único"| G4["Grupo Auditoría - solo lectura"]
```

Procedimiento para corregir un acceso denegado:

1. Confirmar el sitio y la biblioteca exactos donde ocurre.
2. Revisar si el usuario está en el grupo del sitio.
3. Revisar si el elemento tiene permisos únicos.
4. Revisar enlaces de uso compartido y expiraciones.
5. Revisar la política de acceso del tenant (externos, dispositivos, ubicación).
6. Conceder el permiso mínimo necesario y probar con la cuenta del usuario.
7. Documentar el cambio y su justificación.

### 4.3 PowerShell de SharePoint

```powershell
Install-Module Microsoft.Online.SharePoint.PowerShell -Scope CurrentUser
Connect-SPOService -Url "https://andes-admin.sharepoint.com"

Get-SPOSite -Identity "https://andes.sharepoint.com/sites/TI" |
    Select-Object Url, Owner, StorageQuota, StorageUsageCurrent, SharingCapability

Get-SPOUser -Site "https://andes.sharepoint.com/sites/TI" |
    Select-Object LoginName, DisplayName, Groups, IsSiteAdmin

Set-SPOUser -Site "https://andes.sharepoint.com/sites/TI" `
    -LoginName "ana.torres@andes.com.pe" `
    -IsSiteCollectionAdmin $true
```

`StorageQuota` se expresa en megabytes. `SharingCapability` indica el nivel de uso compartido externo. `Set-SPOUser` con `-IsSiteCollectionAdmin $true` da control total del sitio: se usa para administración, no como sustituto de un permiso de miembro.

Para revisar grupos:

```powershell
Get-SPOSiteGroup -Site "https://andes.sharepoint.com/sites/TI" |
    Select-Object Title, Owner, Users
```

### 4.4 Versiones, papelera y retención

SharePoint guarda versiones de los archivos y una papelera de primer nivel; el administrador puede restaurar desde la papelera de segundo nivel. La cantidad de versiones y el periodo de retención dependen de la configuración del sitio y de las etiquetas de retención. Antes de restaurar, identificar la versión correcta y comunicar al usuario que los cambios posteriores se conservan.

## 5. OneDrive: almacenamiento personal y sincronización

OneDrive es el espacio personal de cada usuario. Guarda archivos, los comparte con permisos y se sincroniza con Windows mediante el cliente de OneDrive. También es la ubicación de las grabaciones de reuniones no asociadas a canales.

### 5.1 Sincronizar una biblioteca

1. Abrir OneDrive o SharePoint en el navegador.
2. Seleccionar **Sincronizar** en la biblioteca.
3. Si el cliente lo pide, iniciar sesión con la cuenta corporativa.
4. Elegir la carpeta local y confirmar.
5. Verificar el icono de estado: nube, flechas o check.
6. Abrir un archivo y confirmar que se descarga o se abre en la web.

**Archivos a petición (Files On-Demand)** permite ver archivos sin descargarlos todos. El icono de nube indica que está disponible en línea; el check verde, que está descargado. Para liberar espacio: clic derecho → **Liberar espacio**.

### 5.2 Límites y buenas prácticas

- No sincronizar bibliotecas con cientos de miles de archivos; el cliente tiene límites documentados.
- Evitar rutas muy largas y nombres con caracteres prohibidos.
- No usar OneDrive como respaldo de servidores ni de bases de datos.
- Mantener la papelera y la restauración de archivos como primera línea de recuperación.
- Revisar el espacio asignado en el centro de administración; depende del plan.
- Usar **Known Folder Move** para mover Escritorio, Documentos e Imágenes al perfil corporativo, con aprobación y prueba piloto.

### 5.3 Diagnóstico del cliente

```powershell
Get-Process OneDrive -ErrorAction SilentlyContinue |
    Select-Object Id, StartTime, Path

# Reiniciar el cliente y restablecer la sincronización
& "$env:LOCALAPPDATA\Microsoft\OneDrive\OneDrive.exe" /reset
Start-Process "$env:LOCALAPPDATA\Microsoft\OneDrive\OneDrive.exe"
```

`/reset` reinicia la configuración de sincronización; no borra los archivos locales automáticamente. Antes de ejecutarlo, confirmar que no hay cambios pendientes. Si el cliente no inicia, revisar el visor de eventos y la versión instalada.

## 6. Aplicaciones de productividad

| Aplicación | Uso | Integración con el resto |
|---|---|---|
| Word | Documentos con control de cambios y comentarios | Coautoría en SharePoint/OneDrive |
| Excel | Hojas de cálculo, tablas y análisis | Datos vinculados, Power Query |
| PowerPoint | Presentaciones y reuniones | Presentar en Teams, guardar en biblioteca |
| Forms | Encuestas, cuestionarios y solicitudes | Resultados en Excel, flujos de Power Automate |
| Planner | Tareas y tableros por equipo | Planes vinculados a grupos de Microsoft 365 |
| Lists | Listas estructuradas y formularios | Datos de inventario, seguimiento y aprobaciones |
| Bookings | Reserva de citas con clientes | Calendario, correo y página pública |
| Power Automate | Automatización de tareas y aprobaciones | Conectores de correo, SharePoint, Teams, Forms |

La disponibilidad de cada aplicación depende del plan. Forms, Planner, Lists y Bookings pueden requerir licencia o configuración del tenant. Power Automate tiene conectores estándar incluidos y conectores premium que requieren licencia adicional; no se promete una automatización sin verificar el plan.

### 6.1 Ejemplo de Power Automate

Flujo: cuando se crea un elemento en la lista **Solicitudes de soporte**, enviar un correo al responsable y publicar un mensaje en el canal **Incidentes** de Teams. El flujo se prueba con un elemento de prueba, se revisan las ejecuciones y se documenta el propietario. No se conectan cuentas personales ni se guardan secretos en el flujo.

## 7. Procedimiento: compartir un archivo con un externo

**Objetivo:** dar acceso de solo lectura a un proveedor durante 30 días.

1. Confirmar que la política del tenant permite compartir con externos.
2. Abrir el archivo o carpeta en SharePoint/OneDrive.
3. Seleccionar **Compartir**.
4. Elegir **Personas específicas**, no “Cualquiera con el vínculo”.
5. Escribir el correo del proveedor y asignar **Solo lectura**.
6. Definir fecha de expiración y, si corresponde, contraseña.
7. Enviar la invitación y verificar que el externo pueda abrir el recurso.
8. Registrar el recurso, el destinatario, el motivo y la fecha de expiración.
9. Revocar el acceso al finalizar el contrato.

Los invitados se crean en Entra ID. Un invitado sin aceptar la invitación no aparece como miembro activo; revisar el estado en **Entra ID → Usuarios → Usuarios invitados**.

## 8. Diagnóstico de problemas frecuentes

| Síntoma | Causa probable | Comprobación | Solución |
|---|---|---|---|
| “Acceso denegado” en SharePoint | Falta de permiso o herencia rota | `Get-SPOUser`, permisos de biblioteca | Agregar al grupo mínimo y probar |
| Archivo no aparece en Teams | Se subió a otro canal o biblioteca | Abrir pestaña Archivos y SharePoint | Mover a la carpeta correcta |
| OneDrive “Procesando cambios” | Archivo bloqueado, ruta inválida o cuota | Estado del cliente, nombre y espacio | Cerrar archivo, acortar ruta, liberar espacio |
| Conflicto de sincronización | Dos copias editadas | Historial de versiones | Elegir versión y consolidar |
| Enlace compartido no funciona | Expirado, revocado o política externa | Configuración de vínculo | Crear uno nuevo con permiso mínimo |
| Invitado no puede entrar | Invitación pendiente o acceso externo bloqueado | Entra ID, política de SharePoint | Aceptar invitación o habilitar política |
| Reunión sin audio | Dispositivo equivocado o permiso del sistema | Configuración de Teams, Windows | Elegir dispositivo correcto y probar |
| No puede compartir pantalla | Política de presentador | Política de reunión | Asignar rol de presentador |
| Teams no inicia | Caché o cliente desactualizado | Teams web, versión instalada | Limpiar caché o reinstalar |
| Grabación no disponible | Política o almacenamiento | `Get-CsTeamsMeetingPolicy`, OneDrive | Habilitar política o liberar espacio |

## 9. Buenas prácticas y seguridad

- Compartir con el mínimo privilegio y con expiración cuando sea posible.
- Revisar enlaces “Cualquiera” y deshabilitarlos si la política lo permite.
- No sincronizar bibliotecas completas en equipos con poco disco.
- Mantener los equipos actualizados y el cliente de OneDrive en versión soportada.
- Separar sitios de áreas de sitios personales; no usar OneDrive para información departamental.
- Revisar propietarios de equipos y sitios cada semestre.
- Aplicar etiquetas de confidencialidad cuando la organización las tenga.
- No publicar datos personales en canales públicos ni en formularios abiertos.
- Documentar la creación y el archivo de equipos temporales.

## 10. Errores que debe evitar un profesional

- Crear un equipo por cada solicitud y dejar cientos de equipos sin propietario.
- Dar control total a todo el sitio para “que funcione”.
- Compartir una carpeta con “Cualquiera” porque el externo no tiene cuenta.
- Sincronizar la biblioteca raíz de un sitio enorme en un portátil.
- Borrar la caché de Teams sin avisar que se pierden borradores locales.
- Confundir el chat de Teams con el correo: no todo mensaje requiere ticket.
- Usar OneDrive para archivos compartidos por un área.
- Ignorar las versiones y restaurar un archivo sin revisar el historial.
- Cambiar la política global de reuniones por una queja individual.

## 11. Ejemplo práctico guiado

**Caso:** el área de Soporte TI necesita un equipo privado con dos canales, un sitio de procedimientos y una biblioteca sincronizada en dos portátiles.

1. Crear el equipo `Soporte TI` con dos propietarios.
2. Crear los canales `Incidentes` y `Procedimientos`.
3. Agregar a los técnicos como miembros y a la jefatura como propietario.
4. Crear la biblioteca `Procedimientos` con versiones activas.
5. Subir tres documentos y asignar metadatos de área y revisión.
6. Dar permiso de lectura al grupo `GG-Auditoria` solo en esa biblioteca.
7. Sincronizar `Procedimientos` en dos equipos y verificar el estado.
8. Programar una reunión con sala de espera para invitados y grabación desactivada.
9. Probar un enlace externo con expiración de 7 días.
10. Documentar URL, propietarios, grupos y fecha de revisión.

**Verificación:** `Get-Team`, `Get-SPOSite`, `Get-SPOUser` y la prueba real con una cuenta de miembro y otra externa. No se considera terminado hasta que el usuario confirma el acceso y el archivo se abre correctamente.

## 12. Preguntas de repaso

1. ¿Dónde se almacenan los archivos de un canal estándar de Teams?
2. ¿Qué diferencia hay entre un canal privado y uno compartido?
3. ¿Quién puede evitar la sala de espera de una reunión?
4. ¿Qué ocurre cuando se rompe la herencia de permisos en una biblioteca?
5. ¿Cómo se restaura una versión anterior de un archivo?
6. ¿Qué significa el icono de nube en OneDrive?
7. ¿Por qué no se debe usar OneDrive como repositorio departamental?
8. ¿Qué revisar antes de compartir con un invitado externo?
9. ¿Qué aplicación usaría para una solicitud con aprobación y notificación?
10. ¿Qué comando lista los grupos de un sitio de SharePoint?

## 13. Referencias

- [Información general de Microsoft Teams](https://learn.microsoft.com/microsoftteams/teams-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Descripción general de los equipos y canales](https://learn.microsoft.com/microsoftteams/teams-channels-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Administrar políticas de reunión en Teams](https://learn.microsoft.com/microsoftteams/meeting-policies-overview) — Documentación oficial. Consultado: 2026-12-11.
- [SharePoint Online](https://learn.microsoft.com/sharepoint/sharepoint-online) — Documentación oficial. Consultado: 2026-12-11.
- [Introducción a los permisos de SharePoint](https://learn.microsoft.com/sharepoint/understanding-permission-levels) — Documentación oficial. Consultado: 2026-12-11.
- [OneDrive](https://learn.microsoft.com/onedrive/onedrive) — Documentación oficial. Consultado: 2026-12-11.
- [Sincronizar archivos con OneDrive](https://support.microsoft.com/en-us/onedrive/sync-your-computer-s-files-and-folders-with-onedrive) — Documentación oficial. Consultado: 2026-12-11.
- [Archivos a petición](https://learn.microsoft.com/en-us/sharepoint/files-on-demand-windows) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Teams PowerShell](https://learn.microsoft.com/microsoftteams/teams-powershell-overview) — Documentación oficial. Consultado: 2026-12-11.
- [SharePoint Online Management Shell](https://learn.microsoft.com/powershell/sharepoint/sharepoint-online/introduction-sharepoint-online-management-shell) — Documentación oficial. Consultado: 2026-12-11.
- [Power Automate](https://learn.microsoft.com/power-automate/) — Documentación oficial. Consultado: 2026-12-11.
