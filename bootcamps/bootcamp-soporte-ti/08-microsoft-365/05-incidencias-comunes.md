# Lección 05 — Incidencias comunes y escalamiento

## Introducción y objetivos

La mayor parte del trabajo diario de soporte de Microsoft 365 no consiste en configurar servicios nuevos, sino en resolver incidentes repetitivos: una cuenta bloqueada, un buzón lleno, un equipo que no cumple, un archivo que no sincroniza. La diferencia entre un técnico eficaz y uno que improvisa está en el método: delimitar el alcance, formular hipótesis, comprobar con evidencia y documentar la causa.

Al finalizar la lección, el estudiante podrá:

- Clasificar incidencias de Microsoft 365 por severidad y alcance.
- Aplicar un flujo de diagnóstico común antes de tocar configuraciones.
- Resolver los incidentes más frecuentes de identidad, correo, colaboración y dispositivos.
- Reconocer cuándo el caso debe escalar a L2, infraestructura o seguridad.
- Documentar síntomas, hipótesis, comprobaciones, solución y verificación.
- Evitar acciones destructivas o cambios globales sin autorización.

## 1. Triaje: las primeras cinco preguntas

Antes de abrir el portal, preguntar:

1. **¿A quién afecta?** ¿Un usuario, un área, una sede o toda la organización?
2. **¿Desde cuándo?** ¿Coincide con un cambio, actualización, alta o baja?
3. **¿Dónde ocurre?** ¿Solo en el equipo, en Outlook web, en el móvil, en la red corporativa o también fuera?
4. **¿Cuál es el mensaje exacto?** Una captura del error vale más que “no funciona”.
5. **¿Qué cambió?** Contraseña, equipo, licencia, permiso, teléfono, actualización o proveedor.

Con esas respuestas se decide si es un incidente individual, un problema de servicio o un incidente de seguridad. No se reinicia nada ni se cambian políticas antes de tener una hipótesis.

```mermaid
flowchart TD
  A["Reporte del usuario"] --> B["Registrar síntomas y alcance"]
  B --> C{"¿Afecta a varios usuarios?"}
  C -->|Sí| D["Revisar estado del servicio y cambios recientes"]
  C -->|No| E["Revisar cuenta, licencia, dispositivo y cliente"]
  D --> F{"¿Causa identificada?"}
  E --> F
  F -->|No| G["Recopilar evidencia y escalar a L2"]
  F -->|Sí| H["Aplicar corrección mínima"]
  H --> I["Verificar con el usuario"]
  I --> J["Documentar y cerrar"]
```

## 2. Severidad y tiempos de referencia

| Severidad | Alcance | Ejemplo | Respuesta objetivo |
|---|---|---|---|
| S1 Crítica | Toda la organización o servicio esencial | Exchange no entrega correo a nadie | Inmediata; puente con infraestructura |
| S2 Alta | Área completa o usuario clave | Gerencia sin acceso a SharePoint | Menos de 1 hora |
| S3 Media | Usuario individual con impacto laboral | Outlook no sincroniza | Mismo día hábil |
| S4 Baja | Molestia o solicitud | Cambio de firma o permiso de calendario | 1 a 3 días hábiles |

Los tiempos son referencias del bootcamp; cada empresa define su SLA. Un incidente de seguridad se trata como S1/S2 aunque afecte a una sola cuenta, porque puede escalar.

## 3. Catálogo de incidencias

### 3.1 El usuario no puede iniciar sesión

**Síntomas:** “Contraseña incorrecta”, “Cuenta bloqueada”, bucle de autenticación, error `AADSTS`.

**Preguntas:** ¿ocurre en todos los dispositivos?, ¿desde cuándo?, ¿cambió la contraseña?, ¿recibió un correo de phishing?

**Hipótesis:** contraseña vencida, cuenta bloqueada, MFA no registrado, licencia retirada, cuenta deshabilitada, dispositivo no compatible, error de tenant.

**Comprobaciones:**

```powershell
Get-MgUser -UserId "ana.torres@andes.com.pe" |
    Select-Object DisplayName, AccountEnabled, UserPrincipalName

Get-MgAuditLogSignIn -Filter "userPrincipalName eq 'ana.torres@andes.com.pe'" -Top 10 |
    Select-Object CreatedDateTime, AppDisplayName, IpAddress, Status, ConditionalAccessStatus
```

**Solución:** si la cuenta está deshabilitada, confirmar con RR. HH. y reactivar solo si corresponde. Si la contraseña es el problema, restablecer por canal seguro. Si el error es de acceso condicional, revisar dispositivo y política antes de excluir al usuario. Si el error persiste en un solo equipo, probar Outlook web y revisar credenciales locales.

**Verificación:** el usuario inicia sesión en Outlook web, en el cliente y en Teams; no hay intentos fallidos nuevos.

**Documentación:** UPN, error exacto, estado de la cuenta, acción y hora.

### 3.2 El usuario perdió el teléfono con MFA

**Síntomas:** no puede aprobar la notificación; no tiene código de respaldo.

**Preguntas:** ¿tiene otro método registrado?, ¿el teléfono está perdido o solo sin batería?, ¿hay señales de acceso sospechoso?

**Hipótesis:** método único, dispositivo robado, número cambiado, aplicación desinstalada.

**Comprobaciones:**

```powershell
Get-MgUserAuthenticationMethod -UserId "ana.torres@andes.com.pe" |
    ForEach-Object {
        [PSCustomObject]@{
            Tipo = $_.AdditionalProperties["@odata.type"]
            Id = $_.Id
        }
    }
```

**Solución:** verificar identidad con el procedimiento oficial; si hay un método alternativo, usarlo. Si no, retirar el método perdido y emitir un pase de acceso temporal o restablecer el registro. Si el teléfono fue robado y hay riesgo, revocar sesiones y revisar inicios de sesión.

**Verificación:** el usuario registra un método nuevo, inicia sesión y el método anterior ya no aparece.

**Documentación:** verificación de identidad, métodos retirados, métodos nuevos y aprobación.

### 3.3 Outlook no abre o el perfil está dañado

**Síntomas:** “No se puede iniciar Outlook”, “No se puede abrir el conjunto de carpetas”, cierre inesperado.

**Preguntas:** ¿ocurre con un perfil nuevo?, ¿solo en un equipo?, ¿hay complementos recientes?

**Hipótesis:** OST corrupto, complemento incompatible, perfil dañado, actualización defectuosa, disco lleno.

**Comprobaciones:** abrir Outlook en modo seguro (`outlook.exe /safe`), probar Outlook web, revisar el tamaño del OST y el espacio libre, revisar el visor de eventos.

**Solución:** deshabilitar el complemento problemático; si el perfil está dañado, crear uno nuevo y dejar que se reconstruya el OST. No borrar el OST sin confirmar que el buzón está en Exchange Online y que no hay datos solo locales. Si hay PST personales, respaldarlos antes.

**Verificación:** Outlook abre, sincroniza y envía un correo de prueba.

**Documentación:** versión de Outlook, complemento o perfil afectado, acciones y resultado.

### 3.4 Outlook no recibe correos

**Síntomas:** mensajes que el remitente envió no aparecen; el usuario dice “no me llega nada”.

**Preguntas:** ¿todos los remitentes o uno?, ¿está en papelera o correo no deseado?, ¿hay reglas?, ¿el buzón está lleno?

**Hipótesis:** cuota, regla, reenvío, cuarentena, filtro, error del remitente, lista de distribución mal configurada.

**Comprobaciones:**

```powershell
Get-MailboxStatistics -Identity "ana.torres@andes.com.pe" |
    Select-Object TotalItemSize, StorageLimitStatus, LastLogonTime

Get-InboxRule -Mailbox "ana.torres@andes.com.pe" |
    Select-Object Name, Enabled, RedirectTo, ForwardTo, DeleteMessage

Get-MessageTrace -RecipientAddress "ana.torres@andes.com.pe" `
    -StartDate (Get-Date).AddDays(-2) -EndDate (Get-Date) |
    Select-Object Received, SenderAddress, Subject, Status, MessageTraceId
```

**Solución:** liberar cuota, desactivar la regla indebida, liberar la cuarentena si es legítimo, corregir el reenvío. Si el trace no muestra el mensaje, el problema está antes de Exchange Online: revisar MX, SPF/DKIM/DMARC y el servidor del remitente.

**Verificación:** el remitente envía una prueba y el mensaje aparece en la bandeja; el trace muestra `Delivered`.

### 3.5 El buzón está lleno

**Síntomas:** no puede enviar o recibir; aviso de cuota; `MailboxFull`.

**Comprobaciones:**

```powershell
Get-Mailbox -Identity "ana.torres@andes.com.pe" |
    Select-Object ProhibitSendQuota, ProhibitSendReceiveQuota, IssueWarningQuota

Get-MailboxStatistics -Identity "ana.torres@andes.com.pe" |
    Select-Object TotalItemSize, ItemCount, StorageLimitStatus
```

**Solución:** identificar carpetas grandes, archivar con retención, vaciar elementos eliminados, mover adjuntos a SharePoint. Ampliar la cuota solo si el plan lo permite y con aprobación. No borrar correo del usuario sin autorización.

**Verificación:** el tamaño baja del umbral y el estado deja de ser `MailboxFull`; enviar y recibir funciona.

### 3.6 El buzón compartido no aparece

**Síntomas:** el usuario tiene permiso pero no ve el buzón en Outlook.

**Hipótesis:** automapeo desactivado, permiso no aplicado, Outlook en caché, licencia del usuario sin Exchange, cliente nuevo.

**Comprobaciones:**

```powershell
Get-MailboxPermission -Identity "soporte@andes.com.pe" |
    Where-Object { $_.User -notlike "NT AUTHORITY*" } |
    Select-Object User, AccessRights, IsInherited
```

**Solución:** confirmar el permiso `FullAccess`; si el automapeo está desactivado, abrir el buzón manualmente en Outlook o agregarlo como cuenta. Reiniciar Outlook. En el nuevo Outlook, la forma de agregar el buzón puede variar; probar Outlook web.

**Verificación:** el buzón aparece, se puede leer y enviar como el área.

### 3.7 La lista de distribución no entrega

**Síntomas:** un comunicado no llega a los miembros; rebote o silencio.

**Hipótesis:** miembro mal agregado, lista anidada, moderación, restricción de remitentes, regla de transporte, cuarentena.

**Comprobaciones:**

```powershell
Get-DistributionGroup -Identity "avisos-ti@andes.com.pe" |
    Select-Object DisplayName, ModerationEnabled, ModeratedBy, HiddenFromAddressListsEnabled

Get-DistributionGroupMember -Identity "avisos-ti@andes.com.pe" |
    Select-Object DisplayName, PrimarySmtpAddress

Get-MessageTrace -RecipientAddress "avisos-ti@andes.com.pe" `
    -StartDate (Get-Date).AddDays(-1) -EndDate (Get-Date)
```

**Solución:** agregar miembros faltantes, revisar moderación y remitentes permitidos, corregir reglas de transporte. Si el mensaje fue bloqueado, revisar cuarentena y política antispam.

**Verificación:** enviar una prueba desde una cuenta autorizada y confirmar la entrega a todos los miembros.

### 3.8 El calendario compartido no permite editar

**Síntomas:** el usuario ve el calendario pero no puede crear ni modificar reuniones.

**Comprobaciones:**

```powershell
Get-MailboxFolderPermission -Identity "ana.torres@andes.com.pe:\Calendar" |
    Select-Object User, AccessRights
```

**Solución:** asignar `Editor` o el nivel adecuado con `Set-MailboxFolderPermission`. Si el calendario es de un buzón compartido, revisar el permiso del buzón y la carpeta. No dar `Owner` si solo se necesita editar.

**Verificación:** el usuario crea una cita de prueba y el propietario la ve.

### 3.9 Teams no inicia o no hay audio

**Síntomas:** pantalla en blanco, error de inicio de sesión, audio en dispositivo equivocado, no se puede compartir pantalla.

**Hipótesis:** caché corrupta, cliente desactualizado, política de reunión, dispositivo de audio, permisos de Windows, red.

**Comprobaciones:** abrir Teams web, revisar la versión, probar otro dispositivo de audio, revisar la política de reunión y el estado del servicio.

**Solución:** cerrar Teams, limpiar la caché del cliente, reiniciar, actualizar. Para audio, seleccionar el dispositivo correcto y probar la llamada de prueba. Para presentación, verificar el rol de presentador.

**Verificación:** el usuario entra a una reunión de prueba, escucha, habla y comparte pantalla.

### 3.10 Acceso denegado en SharePoint

**Síntomas:** “Acceso denegado” o “No tiene permiso para abrir este sitio”.

**Preguntas:** ¿el usuario tuvo acceso antes?, ¿es un sitio, una biblioteca o un archivo?, ¿usa un enlace externo?

**Hipótesis:** no pertenece al grupo, herencia rota, enlace expirado, acceso externo bloqueado, dispositivo no compatible, cuenta invitada sin aceptar.

**Comprobaciones:**

```powershell
Get-SPOUser -Site "https://andes.sharepoint.com/sites/TI" |
    Where-Object { $_.LoginName -like "*ana.torres*" }

Get-SPOSite -Identity "https://andes.sharepoint.com/sites/TI" |
    Select-Object SharingCapability, ConditionalAccessPolicy
```

**Solución:** agregar al grupo mínimo, revisar permisos únicos del elemento, regenerar el enlace, aceptar la invitación del externo. Si la política de acceso condicional bloquea, no se desactiva la política: se corrige el dispositivo o se escala.

**Verificación:** el usuario abre el recurso con su propia cuenta y confirma que ve lo esperado.

### 3.11 OneDrive no sincroniza

**Síntomas:** “Procesando cambios”, “No se puede sincronizar”, icono de error, archivos duplicados.

**Hipótesis:** cuota, nombre inválido, ruta larga, archivo bloqueado, conflicto, cliente desactualizado, política de retención.

**Comprobaciones:** estado del cliente, espacio libre, nombre y ruta del archivo, procesos que bloquean, versión de OneDrive.

**Solución:** cerrar el archivo, acortar la ruta, liberar espacio, resolver el conflicto desde el historial, reiniciar el cliente con `/reset` si es necesario. No borrar la carpeta local sin confirmar que todo está en la nube.

**Verificación:** el icono pasa a check y el archivo aparece en OneDrive web.

### 3.12 Licencia no asignada o servicio no aprovisionado

**Síntomas:** “No se pudo asignar la licencia”, el usuario no tiene buzón, Teams no aparece.

**Hipótesis:** falta ubicación de uso, puestos agotados, service plan deshabilitado, error de grupo, aprovisionamiento pendiente.

**Comprobaciones:**

```powershell
Get-MgUser -UserId "ana.torres@andes.com.pe" |
    Select-Object UsageLocation, AssignedLicenses

Get-MgSubscribedSku |
    Select-Object SkuPartNumber,
        @{n="Disponibles";e={$_.PrepaidUnits.Enabled - $_.ConsumedUnits}}

Get-MgUserLicenseDetail -UserId "ana.torres@andes.com.pe" |
    Select-Object SkuPartNumber
```

**Solución:** definir ubicación, liberar o comprar puestos, habilitar Exchange/Teams en el service plan, esperar el aprovisionamiento. Si el usuario está sincronizado desde AD, revisar el estado de sincronización.

**Verificación:** la licencia aparece, el buzón existe y el servicio responde.

### 3.13 Dispositivo no compatible con Intune

**Síntomas:** “Tu dispositivo no cumple los requisitos”; acceso bloqueado a correo o archivos.

**Hipótesis:** BitLocker desactivado, antivirus vencido, versión de Windows antigua, TPM o Secure Boot, equipo no inscrito.

**Comprobaciones:**

```powershell
Get-MgDeviceManagementManagedDevice -Filter "userPrincipalName eq 'ana.torres@andes.com.pe'" |
    Select-Object DeviceName, ComplianceState, LastSyncDateTime, OperatingSystem

Get-MgDevice -Filter "displayName eq 'PC-ANA-01'" |
    Select-Object DisplayName, IsCompliant, IsManaged, TrustType
```

**Solución:** corregir el requisito en el equipo, sincronizar desde Company Portal y esperar la evaluación. Si el equipo no puede cumplir, evaluar reemplazo o excepción aprobada.

**Verificación:** `ComplianceState` cambia a `compliant` y el acceso se restablece.

### 3.14 Cuenta comprometida o inicio sospechoso

**Síntomas:** alerta de riesgo, correos enviados sin conocimiento del usuario, reglas desconocidas, MFA agregado, acceso desde otro país.

**Acciones inmediatas:** no cerrar el ticket; tratar como incidente de seguridad. Bloquear la cuenta si corresponde, revocar sesiones, restablecer contraseña, retirar métodos MFA no reconocidos, revisar reglas y reenvíos, revisar aplicaciones consentidas, preservar evidencia y notificar a seguridad.

**Comprobaciones:**

```powershell
Get-MgAuditLogSignIn -Filter "userPrincipalName eq 'ana.torres@andes.com.pe'" -Top 50 |
    Select-Object CreatedDateTime, IpAddress, Location, AppDisplayName, Status

Get-InboxRule -Mailbox "ana.torres@andes.com.pe" |
    Select-Object Name, RedirectTo, ForwardTo, DeleteMessage

Get-Mailbox -Identity "ana.torres@andes.com.pe" |
    Select-Object ForwardingAddress, ForwardingSmtpAddress
```

**Verificación:** no hay sesiones activas del atacante, no quedan reglas ni métodos desconocidos y el usuario confirma que recuperó el control.

### 3.15 Invitado externo no entra a una reunión

**Síntomas:** el enlace no abre, “No tiene permiso para unirse”, espera indefinida en la sala.

**Hipótesis:** acceso externo bloqueado, invitación a un canal privado, política de reunión, cuenta invitada sin aceptar, navegador incompatible.

**Comprobaciones:** revisar la política de acceso externo de Teams, el tipo de reunión, la sala de espera y el estado del invitado en Entra ID.

**Solución:** habilitar el acceso externo si la política lo permite, admitir al invitado desde la sala, enviar la invitación correcta o usar un enlace de reunión. No se comparte una cuenta interna con un externo.

### 3.16 Correo legítimo en cuarentena

**Síntomas:** el remitente confirma el envío, pero el usuario no lo ve; el message trace muestra `Quarantined` o `FilteredAsSpam`.

**Comprobaciones:**

```powershell
Get-QuarantineMessage -RecipientAddress "ana.torres@andes.com.pe" |
    Select-Object ReceivedTime, SenderAddress, Subject, QuarantineReason, Expires
```

**Solución:** revisar el contenido y el contexto; liberar solo si es legítimo. Si se repite, ajustar la política antispam o agregar el dominio a la lista permitida con aprobación de seguridad.

## 4. Escalamiento

| Nivel | Resuelve | Escala cuando |
|---|---|---|
| L1 | Contraseña, MFA, cliente, caché, permisos básicos | Requiere cambio global o acceso a datos sensibles |
| L2 | Exchange, SharePoint, Teams, Intune, licencias | Requiere infraestructura, red o seguridad |
| L3 / Infraestructura | Servidores, red, identidad híbrida, migraciones | Requiere cambio de arquitectura o proveedor |
| Seguridad | Cuenta comprometida, fuga, malware | Siempre que haya indicios de incidente |

Al escalar, entregar: resumen, impacto, horas, acciones realizadas, comandos y salidas, capturas, hipótesis y lo que se necesita. No se escala “no funciona” sin evidencia.

## 5. Plantilla de ticket

```text
Título: [S3] Outlook no recibe correos - ana.torres@andes.com.pe
Usuario / área: Ana Torres / Contabilidad
Inicio: 2026-12-11 09:15
Impacto: no recibe correos de clientes; puede enviar
Síntoma exacto: "los mensajes no aparecen en la bandeja de entrada"
Alcance: solo Ana; Outlook web y móvil también afectados
Comprobaciones:
  - Get-MailboxStatistics: 49.8 GB, StorageLimitStatus MailboxFull
  - Get-InboxRule: sin reglas activas
  - Get-MessageTrace: mensajes FilteredAsSpam
Hipótesis: cuota llena + filtro antispam
Acción: archivar correo, liberar cuota, revisar cuarentena
Verificación: prueba recibida y enviada; trace Delivered
Evidencia: capturas y GUID de trace
Próximo paso: seguimiento en 24 h
```

## 6. Buenas prácticas y seguridad

- Verificar identidad antes de cambios de contraseña o MFA.
- No desactivar controles de seguridad para cerrar un ticket.
- Probar siempre con la cuenta del usuario, no solo con la del técnico.
- Documentar la causa raíz, no solo la acción.
- Guardar capturas sin contraseñas, tokens ni datos personales innecesarios.
- Revisar el estado del servicio antes de asumir un fallo local.
- Ante duda de seguridad, escalar; no investigar solo por curiosidad.
- Respetar la retención y no borrar buzones o archivos con conservación.
- Cerrar el ticket solo con confirmación del usuario y evidencia.

## 7. Errores que debe evitar un profesional

- Reiniciar el equipo del usuario como primera acción.
- Cambiar una política global para un caso individual.
- Eliminar el perfil de Outlook sin respaldar PST.
- Liberar correo de cuarentena sin revisar el remitente.
- Aprobar MFA por teléfono sin verificar identidad.
- Ignorar un inicio de sesión desde otro país.
- Escalar sin comandos ni evidencias.
- Cerrar un ticket porque “ya debería funcionar”.

## 8. Ejemplo práctico guiado

**Caso:** Ana reporta que no recibe correos de un cliente y que Outlook muestra “sin conexión” de forma intermitente.

1. Registrar hora, alcance y mensaje exacto.
2. Comprobar Outlook web: si recibe, el problema es del cliente; si no, del servicio.
3. Ejecutar `Get-MailboxStatistics` y `Get-Mailbox`.
4. Ejecutar `Get-MessageTrace` para el remitente y la destinataria.
5. Revisar reglas, reenvíos y cuarentena.
6. Revisar `Test-NetConnection outlook.office365.com -Port 443`.
7. Si el buzón está lleno, archivar y verificar; si hay cuarentena, liberar solo lo legítimo.
8. Enviar una prueba desde el cliente y confirmar recepción.
9. Documentar causa, acciones y evidencia.
10. Programar seguimiento si el problema se repite.

## 9. Preguntas de repaso

1. ¿Cuáles son las cinco preguntas iniciales de triaje?
2. ¿Qué diferencia hay entre un problema de servicio y uno de usuario?
3. ¿Qué comando muestra el estado de la cuota de un buzón?
4. ¿Cuándo se escala un caso a seguridad?
5. ¿Por qué no se debe desactivar MFA para resolver un acceso?
6. ¿Qué evidencia se adjunta al escalar a L2?
7. ¿Qué se verifica antes de liberar un correo en cuarentena?
8. ¿Qué significa `ComplianceState` en Intune?
9. ¿Qué hacer si el usuario perdió el único método MFA?
10. ¿Qué datos no deben aparecer en un ticket?

## 10. Referencias

- [Solución de problemas de inicio de sesión](https://learn.microsoft.com/entra/identity/monitoring-health/concept-sign-ins) — Documentación oficial. Consultado: 2026-12-11.
- [Rastreo de mensajes en Exchange Online](https://learn.microsoft.com/exchange/monitoring/trace-an-email-message/message-trace-modern-eac) — Documentación oficial. Consultado: 2026-12-11.
- [Cuarentena de correo](https://learn.microsoft.com/defender-office-365/quarantine-about) — Documentación oficial. Consultado: 2026-12-11.
- [Buzones compartidos](https://learn.microsoft.com/exchange/collaboration-exo/shared-mailboxes) — Documentación oficial. Consultado: 2026-12-11.
- [Solución de problemas de sincronización de OneDrive](https://support.microsoft.com/en-us/onedrive/fix-onedrive-sync-problems) — Documentación oficial. Consultado: 2026-12-11.
- [Solución de problemas de Teams](https://learn.microsoft.com/microsoftteams/troubleshoot/teams) — Documentación oficial. Consultado: 2026-12-11.
- [Solución de problemas de Intune](https://learn.microsoft.com/en-us/troubleshoot/mem/intune/device-enrollment/troubleshoot-device-enrollment-in-intune) — Documentación oficial. Consultado: 2026-12-11.
- [Acceso condicional](https://learn.microsoft.com/entra/identity/conditional-access/overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Graph PowerShell](https://learn.microsoft.com/powershell/microsoftgraph/overview) — Documentación oficial. Consultado: 2026-12-11.
