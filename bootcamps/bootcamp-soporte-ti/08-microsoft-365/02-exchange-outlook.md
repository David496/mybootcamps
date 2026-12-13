# Lección 02 — Exchange Online y Outlook

## Introducción y objetivos

El correo sigue siendo el servicio más crítico de Microsoft 365 para una empresa. Cuando Outlook no recibe un mensaje, el usuario no distingue entre un problema de red, un buzón lleno, una regla mal configurada o un bloqueo del filtro antispam. El técnico debe separar esas capas y usar las herramientas correctas: el centro de administración de Exchange, Outlook, el rastreo de mensajes y Exchange Online PowerShell.

Al finalizar la lección, el estudiante podrá:

- Explicar el recorrido de un correo desde el remitente hasta el buzón y los registros DNS que intervienen.
- Diferenciar buzón de usuario, buzón compartido, lista de distribución, grupo de Microsoft 365 y buzón de recurso.
- Instalar y configurar Outlook en Windows, web y móvil.
- Delegar un buzón compartido con permisos FullAccess y SendAs.
- Crear listas de distribución y calendarios compartidos con permisos verificables.
- Diagnosticar problemas de envío, recepción, sincronización y cuota con comandos de Exchange Online.
- Documentar y escalar incidentes de correo con evidencia.

## 1. Correo empresarial: qué ocurre cuando se envía un mensaje

Un mensaje recorre varias etapas:

1. El usuario redacta en Outlook y pulsa **Enviar**.
2. Outlook entrega el mensaje al servidor de salida mediante SMTP autenticado o, si es Exchange Online, mediante MAPI/HTTPS.
3. Exchange Online aplica reglas de transporte, antispam, antimalware y directivas de cumplimiento.
4. El servidor busca el registro **MX (Mail Exchanger)** del dominio destinatario.
5. Se conecta al servidor receptor por SMTP y entrega el mensaje.
6. El servidor receptor vuelve a filtrar y deposita el mensaje en el buzón.
7. El cliente del destinatario lo sincroniza mediante Outlook, web o móvil.

DNS no transporta el correo, pero sin DNS correcto no se encuentra el servidor. Los registros que el soporte debe conocer:

| Registro | Función | Ejemplo orientativo |
|---|---|---|
| MX | Indica el servidor que recibe correo del dominio | `<tenant>.mail.protection.outlook.com` |
| SPF (TXT) | Autoriza las IP que pueden enviar en nombre del dominio | `v=spf1 include:spf.protection.outlook.com -all` |
| DKIM | Firma criptográfica los mensajes | Selectores publicados por el portal |
| DMARC | Política ante fallos de SPF/DKIM | `v=DMARC1; p=quarantine; rua=mailto:dmarc@andes.com.pe` |
| Autodiscover | Configura el cliente | `autodiscover.andes.com.pe` |
| CNAME | Alias de servicios | Valores entregados por Microsoft |

Los valores exactos de MX, DKIM y CNAME se obtienen en **Configuración → Dominios** del centro de administración. No se copian de un manual ni de otro tenant.

## 2. Exchange Online y tipos de destinatarios

Exchange Online es el servicio de correo hospedado en Microsoft 365. Alberga el buzón, el calendario, los contactos, las tareas y las reglas. No se administra con las herramientas de Exchange on-premises, aunque la consola tenga nombres parecidos: se usa Exchange admin center o Exchange Online PowerShell.

| Tipo | Tiene buzón | Inicia sesión | Licencia | Uso típico |
|---|---|---|---|---|
| Buzón de usuario | Sí | Sí | Sí | Correo personal de un empleado |
| Buzón compartido | Sí | No | Normalmente no | Área de soporte, facturación, ventas |
| Lista de distribución | No | No | No | Comunicados a un grupo |
| Grupo de Microsoft 365 | Sí, buzón de grupo | No propio | Sí para miembros | Equipo de proyecto con archivos y calendario |
| Buzón de recurso | Sí | No | Normalmente no | Sala de reuniones, proyector, vehículo |
| Contacto | No | No | No | Persona externa en la libreta |
| Buzón de equipo | Sí | No | Según plan | Atención compartida con reglas y enrutamiento |

Un usuario puede tener un buzón de usuario y, además, permisos sobre varios buzones compartidos. Outlook los muestra como cuentas adicionales si el automapeo está activo, o mediante **Archivo → Abrir y exportar → Otra cuenta**.

## 3. Outlook: clientes, perfiles y caché

Outlook existe en varias formas:

- **Outlook clásico para Windows:** aplicación de escritorio, con perfiles, PST/OST, complementos y reglas locales.
- **Nuevo Outlook para Windows:** cliente basado en web empaquetado; la gestión de perfiles y caché es distinta.
- **Outlook en la web:** acceso desde el navegador, sin instalación. Útil para aislar fallas del cliente.
- **Outlook para iOS/Android:** aplicación móvil con sincronización propia.

La versión instalada determina el procedimiento. Antes de tocar un equipo, confirmar si el usuario usa Outlook clásico o el nuevo Outlook; las rutas y los archivos de caché no son iguales.

### 3.1 Perfil y archivo OST

Un perfil de Outlook agrupa cuentas, datos y configuración. En Outlook clásico, la cuenta de Exchange crea un archivo de caché **OST** en:

```text
%LOCALAPPDATA%\Microsoft\Outlook
```

El OST permite trabajar sin conexión y acelera la navegación. No es un respaldo: si se corrompe, se reconstruye desde el buzón. Un archivo **PST** es un almacén local independiente, habitual en cuentas POP/IMAP o archivos personales. En Microsoft 365 se desaconseja mover el buzón a PST; la retención y la búsqueda se gestionan en el servicio.

### 3.2 Autodiscover y configuración automática

Outlook descubre la configuración con Autodiscover. Si falla, el cliente pide servidor y credenciales o no conecta. Comprobaciones:

```powershell
Resolve-DnsName -Name autodiscover.andes.com.pe -Type CNAME
Resolve-DnsName -Name andes.com.pe -Type MX
Test-NetConnection -ComputerName outlook.office365.com -Port 443
```

`Resolve-DnsName` debe devolver el destino publicado por Microsoft. `Test-NetConnection` debe mostrar `TcpTestSucceeded : True`. Si hay proxy, se revisa la configuración de WinHTTP y del navegador; Outlook y Teams usan endpoints distintos.

### 3.3 Vista sin conexión y estado

En Outlook clásico, la barra inferior muestra **Conectado**, **Trabajando sin conexión** o **Desconectado**. Si el usuario está “sin conexión” por elección, **Enviar y recibir → Trabajar sin conexión** lo devuelve al estado normal. Una bandeja de salida con mensajes acumulados suele indicar falta de conexión, adjunto demasiado grande o un mensaje bloqueado.

## 4. Procedimiento: crear y delegar un buzón compartido

**Objetivo:** crear `soporte@andes.com.pe`, accesible por tres técnicos, con capacidad de responder como el buzón.

**Requisitos:** rol Exchange Administrator o Recipient Management; licencia de Exchange disponible para los usuarios que acceden; autorización del área.

### 4.1 Desde el portal

1. Entrar en **Exchange admin center → Destinatarios → Buzones**.
2. Seleccionar **Agregar un buzón → Buzón compartido**.
3. Escribir nombre, alias y dirección `soporte@andes.com.pe`.
4. Guardar y esperar la creación.
5. Abrir el buzón → **Delegación**.
6. Agregar a los técnicos con **FullAccess**; decidir si se habilita **SendAs** o **Send on Behalf**.
7. Guardar y pedir a los usuarios que reinicien Outlook.

### 4.2 Con Exchange Online PowerShell

```powershell
Connect-ExchangeOnline -UserPrincipalName admin@andes.com.pe

New-Mailbox -Shared `
    -Name "Soporte TI" `
    -DisplayName "Soporte TI" `
    -Alias "soporte" `
    -PrimarySmtpAddress "soporte@andes.com.pe"

Add-MailboxPermission -Identity "soporte@andes.com.pe" `
    -User "ana.torres@andes.com.pe" `
    -AccessRights FullAccess `
    -InheritanceType All `
    -AutoMapping $true

Add-MailboxPermission -Identity "soporte@andes.com.pe" `
    -User "luis.ramos@andes.com.pe" `
    -AccessRights FullAccess `
    -InheritanceType All `
    -AutoMapping $true

Add-RecipientPermission -Identity "soporte@andes.com.pe" `
    -Trustee "ana.torres@andes.com.pe" `
    -AccessRights SendAs `
    -Confirm:$false
```

`New-Mailbox -Shared` crea el buzón sin credenciales propias. `Add-MailboxPermission` con `FullAccess` permite abrir el buzón y ver su contenido. `Add-RecipientPermission` con `SendAs` permite enviar con la dirección del buzón sin que aparezca “en nombre de”. `AutoMapping` hace que Outlook agregue el buzón automáticamente; en organizaciones grandes con muchos buzones conviene desactivarlo y abrirlos manualmente.

### 4.3 Verificación

```powershell
Get-Mailbox -Identity "soporte@andes.com.pe" |
    Select-Object DisplayName, PrimarySmtpAddress, RecipientTypeDetails, HiddenFromAddressListsEnabled

Get-MailboxPermission -Identity "soporte@andes.com.pe" |
    Where-Object { $_.User -notlike "NT AUTHORITY*" } |
    Select-Object User, AccessRights, IsInherited

Get-RecipientPermission -Identity "soporte@andes.com.pe" |
    Select-Object Trustee, AccessRights
```

La salida debe mostrar el buzón como `SharedMailbox`, los técnicos con `FullAccess` y `SendAs` donde corresponda. Si el buzón no aparece en Outlook, revisar el automapeo, reiniciar el cliente y confirmar que la licencia del técnico incluye Exchange.

### 4.4 FullAccess, SendAs y Send on Behalf

| Permiso | Efecto | Cómo se ve | Cuándo usarlo |
|---|---|---|---|
| FullAccess | Abre el buzón y permite leer, mover y borrar | Buzón adicional en Outlook | Soporte y áreas compartidas |
| SendAs | Envía con la dirección del buzón | El destinatario ve solo `soporte@...` | Respuestas de soporte |
| Send on Behalf | Envía en nombre del buzón | “Ana en nombre de Soporte” | Casos donde se requiere identificar a la persona |
| Folder-level | Acceso a una carpeta concreta | Carpeta compartida | Delegación limitada |

Para habilitar la copia de los mensajes enviados en el buzón compartido:

```powershell
Set-Mailbox -Identity "soporte@andes.com.pe" `
    -MessageCopyForSentAsEnabled $true `
    -MessageCopyForSendOnBehalfEnabled $true
```

Sin esta configuración, el mensaje enviado puede quedar solo en la carpeta Enviados del técnico, lo que dificulta la trazabilidad del área.

## 5. Listas de distribución

Una lista de distribución tiene una dirección y miembros, pero no almacena correo. Es adecuada para comunicados, alertas y grupos estables.

```powershell
New-DistributionGroup -Name "Avisos TI" `
    -DisplayName "Avisos TI" `
    -Alias "avisos-ti" `
    -Type Distribution `
    -PrimarySmtpAddress "avisos-ti@andes.com.pe"

Add-DistributionGroupMember -Identity "avisos-ti@andes.com.pe" `
    -Member "ana.torres@andes.com.pe"

Add-DistributionGroupMember -Identity "avisos-ti@andes.com.pe" `
    -Member "luis.ramos@andes.com.pe"

Set-DistributionGroup -Identity "avisos-ti@andes.com.pe" `
    -ModeratedBy "soporte@andes.com.pe" `
    -ModerationEnabled $true `
    -SendModerationNotifications Always
```

Verificación:

```powershell
Get-DistributionGroup -Identity "avisos-ti@andes.com.pe" |
    Select-Object DisplayName, PrimarySmtpAddress, ManagedBy, ModerationEnabled

Get-DistributionGroupMember -Identity "avisos-ti@andes.com.pe" |
    Select-Object DisplayName, PrimarySmtpAddress
```

Buenas prácticas:

- Definir un propietario responsable de la lista.
- Evitar listas anidadas sin control; pueden generar bucles y entregas duplicadas.
- Ocultar de la libreta global las listas internas que no deben recibir correo externo.
- Restringir quién puede enviar a la lista: `-AcceptMessagesOnlyFromSendersOrMembers`.
- Revisar membersía trimestralmente.

## 6. Calendarios compartidos y buzones de recurso

Los calendarios de Outlook se respaldan en el buzón. Los permisos se asignan por carpeta.

```powershell
# Ver permisos del calendario de Ana
Get-MailboxFolderPermission -Identity "ana.torres@andes.com.pe:\Calendar" |
    Select-Object User, AccessRights, SharingPermissionFlags

# Dar permiso de edición a Luis
Set-MailboxFolderPermission -Identity "ana.torres@andes.com.pe:\Calendar" `
    -User "luis.ramos@andes.com.pe" `
    -AccessRights Editor

# Permiso de lectura para un grupo
Set-MailboxFolderPermission -Identity "ana.torres@andes.com.pe:\Calendar" `
    -User "GG-Comercial" `
    -AccessRights Reviewer
```

Niveles habituales: `Reviewer` (leer), `Editor` (crear y editar), `PublishingEditor` (además invita), `Owner` (control total). El valor `Default` aplica a todos los usuarios de la organización; nunca se deja en `Editor` sin justificación.

Para una sala de reuniones:

```powershell
New-Mailbox -Room -Name "Sala Lima" -PrimarySmtpAddress "sala.lima@andes.com.pe"
Set-CalendarProcessing -Identity "sala.lima@andes.com.pe" `
    -AutomateProcessing AutoAccept `
    -AllowConflicts $false `
    -BookingWindowInDays 180 `
    -MaximumDurationInMinutes 240
```

`AutoAccept` acepta o rechaza reservas automáticamente. `AllowConflicts $false` evita dobles reservas. Los límites se ajustan a la política de la empresa.

## 7. Sincronización, envío y recepción

### 7.1 Diagnóstico de un buzón

```powershell
Connect-ExchangeOnline -UserPrincipalName admin@andes.com.pe

Get-Mailbox -Identity "ana.torres@andes.com.pe" |
    Select-Object DisplayName, PrimarySmtpAddress, RecipientTypeDetails,
        ProhibitSendQuota, ProhibitSendReceiveQuota, IssueWarningQuota

Get-MailboxStatistics -Identity "ana.torres@andes.com.pe" |
    Select-Object DisplayName, TotalItemSize, ItemCount, LastLogonTime, StorageLimitStatus
```

`TotalItemSize` muestra el tamaño usado; `StorageLimitStatus` indica si está por debajo del límite, en advertencia o bloqueado. Si el estado es `MailboxFull`, el usuario no puede enviar o recibir hasta liberar espacio o ampliar la cuota. La ampliación debe respetar el límite del plan contratado.

### 7.2 Rastreo de mensajes

```powershell
Get-MessageTrace -SenderAddress "cliente@externa.com" `
    -RecipientAddress "ana.torres@andes.com.pe" `
    -StartDate (Get-Date).AddDays(-2) `
    -EndDate (Get-Date) |
    Select-Object Received, SenderAddress, RecipientAddress, Subject, Status, MessageTraceId
```

Estados frecuentes: `Delivered`, `Failed`, `Pending`, `FilteredAsSpam`, `Quarantined`, `Expanded` (lista de distribución). Para el detalle:

```powershell
Get-MessageTraceDetail -MessageTraceId "<GUID>" `
    -RecipientAddress "ana.torres@andes.com.pe"
```

El detalle muestra eventos como `Receive`, `Submit`, `Deliver`, `Fail` y el motivo. Si el mensaje nunca llegó a Exchange Online, el problema está antes del tenant: DNS, servidor del remitente o bloqueo de red.

### 7.3 Reglas, reenvíos y correo no deseado

```powershell
Get-InboxRule -Mailbox "ana.torres@andes.com.pe" |
    Select-Object Name, Enabled, Priority, RedirectTo, ForwardTo, DeleteMessage

Get-Mailbox -Identity "ana.torres@andes.com.pe" |
    Select-Object ForwardingAddress, ForwardingSmtpAddress, DeliverToMailboxAndForward

Get-MailboxJunkEmailConfiguration -Identity "ana.torres@andes.com.pe" |
    Select-Object Enabled, TrustedSendersAndDomains, BlockedSendersAndDomains
```

Una regla que mueve mensajes a una carpeta poco visible es una causa clásica de “no recibo correos”. También lo es un reenvío configurado por el usuario. El reenvío automático a dominios externos suele estar bloqueado por la política anti-spam; no se habilita sin aprobación de seguridad.

### 7.4 Cuarentena y filtros

```powershell
Get-QuarantineMessage -RecipientAddress "ana.torres@andes.com.pe" |
    Select-Object ReceivedTime, SenderAddress, Subject, QuarantineReason, Expires
```

Si el mensaje está en cuarentena, se revisa el motivo y se libera solo tras confirmar que es legítimo. No se agrega el remitente a la lista de permitidos de forma permanente por una sola solicitud; primero se valida el contexto.

## 8. Procedimiento: configurar Outlook en un equipo nuevo

**Objetivo:** dejar Outlook clásico conectado al buzón de Microsoft 365.

**Requisitos:** Windows 11 actualizado, licencia de Microsoft 365, cuenta con MFA registrado, conectividad a `outlook.office365.com:443`.

1. Instalar Office desde el portal de Microsoft 365 o desde el despliegue corporativo.
2. Abrir Outlook; si no hay perfil, elegir **Agregar cuenta**.
3. Escribir el UPN `ana.torres@andes.com.pe`.
4. Completar la autenticación y el MFA.
5. Aceptar la configuración automática; no escribir servidores manuales salvo indicación del administrador.
6. Esperar la sincronización inicial; puede tardar según el tamaño del buzón.
7. Enviar un correo de prueba a la propia cuenta y a `soporte@andes.com.pe`.
8. Verificar que el calendario y las carpetas aparezcan.
9. Documentar versión de Outlook, fecha y resultado.

Si la configuración automática falla:

```powershell
Test-NetConnection outlook.office365.com -Port 443
Resolve-DnsName autodiscover.andes.com.pe
```

Luego revisar credenciales en **Panel de control → Cuentas de usuario → Administrar credenciales de Windows**, eliminar entradas antiguas de Office y reintentar. No se debe crear un perfil nuevo sin antes confirmar que el problema no es de red o de cuenta.

## 9. Diagnóstico de problemas frecuentes

| Síntoma | Causa probable | Comprobación | Solución |
|---|---|---|---|
| Outlook pide contraseña en bucle | Credenciales en caché o MFA | Sign-in logs, Credential Manager | Borrar credenciales y volver a autenticar |
| “Trabajando sin conexión” | Modo offline o red | Barra de estado, `Test-NetConnection` | Desactivar modo offline, corregir red |
| No recibe correos | Regla, cuota, cuarentena, reenvío | `Get-InboxRule`, `Get-MailboxStatistics`, `Get-MessageTrace` | Corregir causa y probar |
| No puede enviar | Cuota llena, adjunto grande, dirección inválida | Rebote, `Get-MailboxStatistics` | Liberar espacio o ajustar mensaje |
| Buzón compartido no aparece | Automapeo, permiso, caché | `Get-MailboxPermission`, Outlook | Reiniciar Outlook o abrir manualmente |
| “No se puede expandir la carpeta” | OST dañado o sincronización | Tamaño de OST, event viewer | Recrear perfil o OST |
| Calendario sin permisos | `Set-MailboxFolderPermission` ausente | `Get-MailboxFolderPermission` | Asignar permiso correcto |
| Mensaje rebotado | SPF/DKIM/DMARC o destinatario inexistente | Cabeceras, message trace | Corregir DNS o dirección |
| Correo legítimo en cuarentena | Filtro antispam | `Get-QuarantineMessage` | Liberar y ajustar política |
| Outlook lento | Complemento, OST grande, red | Modo seguro, monitor de rendimiento | Deshabilitar complemento, recrear perfil |

## 10. Buenas prácticas y seguridad

- No usar PST para archivar correo corporativo; aplicar retención y etiquetas.
- Mantener el buzón por debajo del 85 % de la cuota.
- Revisar reglas y reenvíos cuando se investiga una fuga de información.
- No conceder `SendAs` a todo el equipo; limitar a quienes responden como el área.
- Auditar buzones compartidos y revisar quién tiene FullAccess.
- Aplicar MFA a todas las cuentas; el correo es el objetivo principal del phishing.
- No abrir adjuntos sospechosos ni habilitar macros.
- Usar message trace antes de reiniciar servicios o recrear perfiles.
- Documentar cada cambio de permisos con ticket y aprobación.
- Recordar que el correo contiene datos personales: aplicar mínimo privilegio y confidencialidad.

## 11. Errores que debe evitar un profesional

- Dar `FullAccess` cuando solo se necesita leer un calendario.
- Confundir `SendAs` con `SendOnBehalf` y prometer al usuario un resultado que no verá.
- Crear una lista de distribución y asignarle licencia; no la necesita.
- Eliminar un buzón compartido sin exportar o preservar su contenido.
- Aumentar la cuota por encima de lo que permite el plan y generar un error nuevo.
- Cambiar registros MX sin ventana de mantenimiento ni reversión.
- Reiniciar el equipo del usuario antes de revisar el message trace.
- Ignorar el correo en cuarentena y pedir al remitente que “vuelva a enviar” sin diagnosticar.
- Compartir credenciales de un buzón compartido: el buzón no tiene contraseña propia.

## 12. Ejemplo práctico guiado

**Caso:** el área de soporte necesita un buzón compartido, una lista para avisos y un calendario común. Ana y Luis deben leer y responder como Soporte TI.

1. Crear el buzón compartido con `New-Mailbox -Shared`.
2. Otorgar `FullAccess` a Ana y Luis con automapeo.
3. Otorgar `SendAs` a ambos y habilitar la copia en Enviados.
4. Crear la lista `avisos-ti@andes.com.pe` y agregar a los técnicos.
5. Configurar moderación para evitar avisos no autorizados.
6. Crear el calendario compartido en Outlook o usar el del buzón de soporte.
7. Asignar `Reviewer` al grupo comercial y `Editor` a los técnicos.
8. Enviar un correo de prueba desde una cuenta externa al buzón y a la lista.
9. Verificar con `Get-Mailbox`, `Get-MailboxPermission`, `Get-RecipientPermission` y `Get-MessageTrace`.
10. Documentar direcciones, propietarios, permisos y fecha de revisión.

**Resultado esperado:** el buzón recibe correo, los técnicos lo ven en Outlook, pueden responder como `soporte@andes.com.pe`, la lista entrega a sus miembros y el calendario respeta los permisos definidos.

## 13. Preguntas de repaso

1. ¿Qué diferencia hay entre FullAccess y SendAs?
2. ¿Por qué un buzón compartido no necesita contraseña?
3. ¿Qué indica el estado `FilteredAsSpam` en un message trace?
4. ¿Dónde se almacena la caché de Outlook clásico y por qué no es un respaldo?
5. ¿Qué registros DNS intervienen en la entrega y autenticación del correo?
6. ¿Cuándo se usa una lista de distribución y cuándo un grupo de Microsoft 365?
7. ¿Cómo se comprueba la cuota de un buzón?
8. ¿Qué se revisa antes de recrear un perfil de Outlook?

## 14. Referencias

- [Exchange Online](https://learn.microsoft.com/exchange/exchange-online) — Documentación oficial. Consultado: 2026-12-11.
- [Buzones compartidos en Exchange Online](https://learn.microsoft.com/exchange/collaboration-exo/shared-mailboxes) — Documentación oficial. Consultado: 2026-12-11.
- [Crear un buzón compartido](https://learn.microsoft.com/microsoft-365/admin/email/create-a-shared-mailbox) — Documentación oficial. Consultado: 2026-12-11.
- [Permisos de buzón en Exchange Online](https://learn.microsoft.com/en-us/exchange/recipients-in-exchange-online/manage-permissions-for-recipients) — Documentación oficial. Consultado: 2026-12-11.
- [Listas de distribución](https://learn.microsoft.com/exchange/recipients-in-exchange-online/manage-distribution-groups/manage-distribution-groups) — Documentación oficial. Consultado: 2026-12-11.
- [Permisos de calendario](https://learn.microsoft.com/exchange/shared-calendars) — Documentación oficial. Consultado: 2026-12-11.
- [Rastreo de mensajes](https://learn.microsoft.com/exchange/monitoring/trace-an-email-message/message-trace-modern-eac) — Documentación oficial. Consultado: 2026-12-11.
- [Exchange Online PowerShell](https://learn.microsoft.com/powershell/exchange/exchange-online-powershell) — Documentación oficial. Consultado: 2026-12-11.
- [Connect-ExchangeOnline](https://learn.microsoft.com/powershell/module/exchange/connect-exchangeonline) — Documentación oficial. Consultado: 2026-12-11.
- [Get-Mailbox](https://learn.microsoft.com/powershell/module/exchange/get-mailbox) — Documentación oficial. Consultado: 2026-12-11.
- [Get-MailboxStatistics](https://learn.microsoft.com/powershell/module/exchange/get-mailboxstatistics) — Documentación oficial. Consultado: 2026-12-11.
- [Set-Mailbox](https://learn.microsoft.com/powershell/module/exchange/set-mailbox) — Documentación oficial. Consultado: 2026-12-11.
- [New-Mailbox](https://learn.microsoft.com/powershell/module/exchange/new-mailbox) — Documentación oficial. Consultado: 2026-12-11.
- [Add-MailboxPermission](https://learn.microsoft.com/powershell/module/exchange/add-mailboxpermission) — Documentación oficial. Consultado: 2026-12-11.
