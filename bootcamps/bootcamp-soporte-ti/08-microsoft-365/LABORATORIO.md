# Laboratorio 08 — Administración integral de Microsoft 365

## 1. Objetivo

Integrar en un solo escenario los contenidos del módulo: crear usuarios y asignar licencias, operar Exchange Online y Outlook, configurar un buzón compartido, una lista de distribución y un calendario, crear un equipo de Teams con su sitio de SharePoint, sincronizar OneDrive, revisar MFA e Intune y resolver tres incidentes documentados.

El laboratorio se ejecuta sobre un **tenant de prueba** proporcionado por el instructor. Nunca se usa el tenant productivo de una empresa ni datos personales reales.

## 2. Escenario empresarial

Andes Soluciones S.A.C. tiene 80 usuarios, dos sedes y un tenant de Microsoft 365 con dominio público `andes.com.pe`. El área de TI debe incorporar a una analista de Contabilidad, habilitar un buzón de soporte para tres técnicos, crear una lista de avisos internos y dejar un equipo de colaboración para el proyecto de migración.

Datos de referencia:

| Elemento | Valor |
|---|---|
| Empresa | Andes Soluciones S.A.C. |
| Dominio interno | `andes.local` |
| Dominio del tenant | `andes.com.pe` |
| Red principal | `192.168.10.0/24` |
| Red secundaria | `192.168.20.0/24` |
| Servidor de impresión | `192.168.10.50` |
| Tenant de práctica | Asignado por el instructor |
| Usuario administrador | Cuenta entregada por el instructor |

## 3. Requisitos

### 3.1 Hardware y software

- Equipo con 16 GB de RAM, Windows 11 24H2 o superior.
- Navegador Edge o Chrome actualizado.
- PowerShell 7.x.
- Módulos `Microsoft.Graph`, `ExchangeOnlineManagement`, `MicrosoftTeams` y `Microsoft.Online.SharePoint.PowerShell`.
- Cliente de Outlook clásico o nuevo Outlook, según disponibilidad.
- Una máquina virtual Windows 11 para la práctica de Intune (opcional si el tenant lo permite).

### 3.2 Accesos y licencias

- Cuenta con rol Global Administrator o combinación de User Administrator, License Administrator, Exchange Administrator, Teams Administrator, SharePoint Administrator e Intune Administrator.
- Al menos tres licencias disponibles para usuarios de práctica.
- Dominio del tenant verificado y capacidad de crear usuarios.
- Autorización del instructor para cambiar políticas del tenant de prueba.

### 3.3 Reglas de seguridad

- No usar contraseñas reales ni datos de clientes.
- No cambiar políticas globales sin autorización.
- No ejecutar acciones destructivas (`wipe`, eliminación de buzones) sin aprobación.
- Registrar cada comando y cada cambio en la bitácora.
- Al finalizar, limpiar usuarios, grupos, sitios y políticas creadas para el laboratorio.

## 4. Topología

```mermaid
flowchart TB
  subgraph Tenant["Tenant de prueba - andes.com.pe"]
    ADMIN["Cuenta administradora"]
    U1["ana.torres<br/>Contabilidad"]
    U2["luis.ramos<br/>Soporte"]
    EXO["Exchange Online"]
    TEAMS["Teams"]
    SPO["SharePoint"]
    OD["OneDrive"]
    INTUNE["Intune"]
  end
  subgraph Cliente["Equipo de laboratorio"]
    WIN["Windows 11"]
    OUT["Outlook"]
    EDGE["Navegador"]
    PS["PowerShell 7"]
  end
  ADMIN --> EXO
  ADMIN --> TEAMS
  ADMIN --> SPO
  ADMIN --> INTUNE
  U1 --> OUT
  U2 --> OUT
  WIN --> OD
  WIN --> INTUNE
  EDGE --> EXO
  PS --> EXO
  PS --> TEAMS
  PS --> SPO
  PS --> INTUNE
```

## 5. Preparación

1. Confirmar que el tenant es de prueba y anotar su nombre.
2. Verificar el dominio y el estado de los servicios en **Configuración → Dominios**.
3. Instalar los módulos en una sesión elevada de PowerShell 7:

```powershell
Install-Module Microsoft.Graph -Scope CurrentUser -Repository PSGallery -Force
Install-Module ExchangeOnlineManagement -Scope CurrentUser -Repository PSGallery -Force
Install-Module MicrosoftTeams -Scope CurrentUser -Repository PSGallery -Force
Install-Module Microsoft.Online.SharePoint.PowerShell -Scope CurrentUser -Repository PSGallery -Force
```

4. Crear la carpeta de evidencias `C:\Lab-M365` y una bitácora `bitacora.md`.
5. Anotar la hora de inicio y el estado inicial del tenant.

## 6. Tarea 1 — Inventario del tenant

**Objetivo:** conocer licencias, usuarios y dominios antes de cambiar nada.

```powershell
Connect-MgGraph -Scopes "User.Read.All","Organization.Read.All","LicenseAssignment.ReadWrite.All"
Get-MgOrganization | Select-Object DisplayName, Id, VerifiedDomains
Get-MgSubscribedSku |
    Select-Object SkuPartNumber, SkuId,
        @{n="Compradas";e={$_.PrepaidUnits.Enabled}}, ConsumedUnits,
        @{n="Disponibles";e={$_.PrepaidUnits.Enabled - $_.ConsumedUnits}}
```

**Evidencia:** captura o salida en `C:\Lab-M365\01-inventario.txt`. Identificar la SKU que se usará en el resto del laboratorio y confirmar que hay al menos tres puestos disponibles.

## 7. Tarea 2 — Crear usuarios y asignar licencias

**Objetivo:** crear `ana.torres@andes.com.pe` y `luis.ramos@andes.com.pe` con ubicación Perú y licencia.

```powershell
$SkuPartNumber = "M365_E3"   # Reemplazar por la SKU real del tenant
$Sku = Get-MgSubscribedSku | Where-Object SkuPartNumber -eq $SkuPartNumber
if (-not $Sku) { throw "La SKU $SkuPartNumber no existe en el tenant" }

$PasswordProfile = @{
    Password = Read-Host "Contraseña temporal para los usuarios de práctica"
    ForceChangePasswordNextSignIn = $true
}

$Usuarios = @(
    @{ DisplayName="Ana Torres"; GivenName="Ana"; Surname="Torres"; Upn="ana.torres@andes.com.pe"; Alias="ana.torres"; Dept="Contabilidad" },
    @{ DisplayName="Luis Ramos"; GivenName="Luis"; Surname="Ramos"; Upn="luis.ramos@andes.com.pe"; Alias="luis.ramos"; Dept="Soporte" }
)

foreach ($U in $Usuarios) {
    $Nuevo = New-MgUser -DisplayName $U.DisplayName `
        -GivenName $U.GivenName -Surname $U.Surname `
        -UserPrincipalName $U.Upn -MailNickname $U.Alias `
        -Department $U.Dept -UsageLocation "PE" `
        -AccountEnabled -PasswordProfile $PasswordProfile
    Set-MgUserLicense -UserId $Nuevo.Id -AddLicenses @(@{SkuId=$Sku.SkuId}) -RemoveLicenses @()
    Write-Host "Creado: $($U.Upn) / $($Nuevo.Id)"
}
```

**Verificación:**

```powershell
Get-MgUser -Filter "startswith(displayName,'Ana') or startswith(displayName,'Luis')" |
    Select-Object DisplayName, UserPrincipalName, AccountEnabled, UsageLocation
Get-MgUserLicenseDetail -UserId "ana.torres@andes.com.pe" | Select-Object SkuPartNumber
```

**Criterio de aceptación:** ambos usuarios existen, están habilitados, tienen ubicación `PE` y la licencia aparece. Si el buzón aún no existe, esperar unos minutos y continuar con la siguiente tarea.

## 8. Tarea 3 — Grupo de seguridad

**Objetivo:** crear `GG-Soporte` y agregar a Luis. Servirá para permisos y para una futura licencia por grupo.

```powershell
$Grupo = New-MgGroup -DisplayName "GG-Soporte" `
    -Description "Técnicos de soporte de Andes" `
    -MailEnabled:$false -SecurityEnabled:$true -MailNickname "gg-soporte"

$Luis = Get-MgUser -UserId "luis.ramos@andes.com.pe"
New-MgGroupMember -GroupId $Grupo.Id -DirectoryObjectId $Luis.Id
Get-MgGroupMember -GroupId $Grupo.Id | Select-Object Id
```

**Evidencia:** identificador del grupo y miembro agregado.

## 9. Tarea 4 — Buzón compartido de soporte

**Objetivo:** crear `soporte@andes.com.pe`, dar acceso a Ana y Luis y permitir responder como el área.

```powershell
Connect-ExchangeOnline -UserPrincipalName "admin@andes.com.pe"

New-Mailbox -Shared -Name "Soporte TI" -DisplayName "Soporte TI" `
    -Alias "soporte" -PrimarySmtpAddress "soporte@andes.com.pe"

Add-MailboxPermission -Identity "soporte@andes.com.pe" `
    -User "ana.torres@andes.com.pe" -AccessRights FullAccess `
    -InheritanceType All -AutoMapping $true

Add-MailboxPermission -Identity "soporte@andes.com.pe" `
    -User "luis.ramos@andes.com.pe" -AccessRights FullAccess `
    -InheritanceType All -AutoMapping $true

Add-RecipientPermission -Identity "soporte@andes.com.pe" `
    -Trustee "ana.torres@andes.com.pe" -AccessRights SendAs -Confirm:$false

Set-Mailbox -Identity "soporte@andes.com.pe" `
    -MessageCopyForSentAsEnabled $true
```

**Verificación:**

```powershell
Get-Mailbox -Identity "soporte@andes.com.pe" |
    Select-Object DisplayName, PrimarySmtpAddress, RecipientTypeDetails
Get-MailboxPermission -Identity "soporte@andes.com.pe" |
    Where-Object { $_.User -notlike "NT AUTHORITY*" } |
    Select-Object User, AccessRights
```

**Prueba funcional:** iniciar sesión como Ana, abrir el buzón compartido en Outlook web, enviar un correo y confirmar que el destinatario ve `soporte@andes.com.pe` como remitente.

## 10. Tarea 5 — Lista de distribución y calendario

**Objetivo:** crear `avisos-ti@andes.com.pe` con moderación y compartir un calendario con permisos diferenciados.

```powershell
New-DistributionGroup -Name "Avisos TI" -DisplayName "Avisos TI" `
    -Alias "avisos-ti" -Type Distribution `
    -PrimarySmtpAddress "avisos-ti@andes.com.pe"

Add-DistributionGroupMember -Identity "avisos-ti@andes.com.pe" -Member "ana.torres@andes.com.pe"
Add-DistributionGroupMember -Identity "avisos-ti@andes.com.pe" -Member "luis.ramos@andes.com.pe"

Set-DistributionGroup -Identity "avisos-ti@andes.com.pe" `
    -ModeratedBy "soporte@andes.com.pe" -ModerationEnabled $true
```

Calendario:

```powershell
Set-MailboxFolderPermission -Identity "ana.torres@andes.com.pe:\Calendar" `
    -User "luis.ramos@andes.com.pe" -AccessRights Editor
Set-MailboxFolderPermission -Identity "ana.torres@andes.com.pe:\Calendar" `
    -User "soporte@andes.com.pe" -AccessRights Reviewer
Get-MailboxFolderPermission -Identity "ana.torres@andes.com.pe:\Calendar" |
    Select-Object User, AccessRights
```

**Prueba:** Luis crea una cita en el calendario de Ana; el buzón de soporte solo puede leer. Enviar un correo a la lista desde una cuenta no moderada y confirmar que llega a moderación.

## 11. Tarea 6 — Equipo de Teams y reunión

**Objetivo:** crear el equipo `Operaciones Andes`, dos canales y una reunión con sala de espera.

```powershell
Connect-MicrosoftTeams
$Equipo = New-Team -DisplayName "Operaciones Andes" `
    -Description "Proyecto de migración de sede" `
    -Visibility Private -Owner "ana.torres@andes.com.pe"

New-TeamChannel -GroupId $Equipo.GroupId -DisplayName "Cronograma" -MembershipType Standard
New-TeamChannel -GroupId $Equipo.GroupId -DisplayName "Documentos" -MembershipType Standard
Add-TeamUser -GroupId $Equipo.GroupId -User "luis.ramos@andes.com.pe" -Role Member
Get-Team -GroupId $Equipo.GroupId | Select-Object DisplayName, Visibility
```

**Reunión:** programar una reunión desde Teams con sala de espera para invitados, desactivar grabación y probar entrada con Ana y Luis. Verificar que un usuario externo de prueba quede en la sala de espera.

## 12. Tarea 7 — SharePoint y OneDrive

**Objetivo:** usar el sitio del equipo, crear una biblioteca, aplicar permisos y sincronizar.

1. Abrir el sitio del equipo `Operaciones Andes` desde Teams → **Archivos → Abrir en SharePoint**.
2. Crear la biblioteca `Entregables`.
3. Subir tres documentos de práctica y editar uno para generar versiones.
4. Activar el control de versiones si no está activo.
5. Dar permiso de lectura al grupo `GG-Soporte` solo en la biblioteca.
6. Crear un enlace para Ana con permiso de edición y expiración de 7 días.
7. Sincronizar `Entregables` en el equipo Windows.
8. Verificar **Archivos a petición** y liberar espacio de un archivo.
9. Abrir el historial de versiones y restaurar una versión anterior en un documento de prueba.

Comandos de verificación:

```powershell
Connect-SPOService -Url "https://andes-admin.sharepoint.com"
Get-SPOSite -Identity "https://andes.sharepoint.com/sites/OperacionesAndes" |
    Select-Object Url, Owner, StorageQuota, StorageUsageCurrent
Get-SPOUser -Site "https://andes.sharepoint.com/sites/OperacionesAndes" |
    Select-Object LoginName, Groups
Get-SPOSiteGroup -Site "https://andes.sharepoint.com/sites/OperacionesAndes" |
    Select-Object Title, Users
```

**OneDrive:**

```powershell
Get-Process OneDrive -ErrorAction SilentlyContinue | Select-Object Id, Path
& "$env:LOCALAPPDATA\Microsoft\OneDrive\OneDrive.exe" /reset
Start-Process "$env:LOCALAPPDATA\Microsoft\OneDrive\OneDrive.exe"
```

**Prueba:** crear un archivo en OneDrive, esperar el check verde, abrirlo en la web y recuperar una versión anterior.

## 13. Tarea 8 — Intune y cumplimiento

**Objetivo:** inscribir la máquina virtual Windows 11 y revisar una política de cumplimiento.

Si el tenant lo permite:

1. Iniciar sesión en la VM con la cuenta de Ana.
2. Abrir **Configuración → Cuentas → Acceso al trabajo o escuela → Conectar**.
3. Inscribir el equipo y esperar la aplicación de perfiles.
4. En Intune, crear una política de cumplimiento para Windows con BitLocker, antivirus, firewall y versión mínima.
5. Asignarla al grupo de prueba.
6. Sincronizar desde Company Portal y revisar el estado.

```powershell
Get-MgDeviceManagementManagedDevice -Filter "userPrincipalName eq 'ana.torres@andes.com.pe'" |
    Select-Object DeviceName, OperatingSystem, ComplianceState, LastSyncDateTime
```

**Si el tenant no permite inscribir dispositivos:** documentar el procedimiento, capturar la política y usar datos de un dispositivo de ejemplo proporcionado por el instructor. No se falsea una inscripción real.

**Criterio de aceptación:** el dispositivo aparece en Intune, reporta cumplimiento y el acceso a correo y archivos funciona. Si no cumple, se documenta el requisito faltante y la corrección.

## 14. Tarea 9 — MFA y seguridad de la cuenta

**Objetivo:** revisar métodos, registrar un método de respaldo y simular la pérdida del teléfono.

```powershell
Get-MgUserAuthenticationMethod -UserId "ana.torres@andes.com.pe" |
    ForEach-Object {
        [PSCustomObject]@{
            Tipo = $_.AdditionalProperties["@odata.type"]
            Id = $_.Id
        }
    }
```

1. Registrar Authenticator en la cuenta de Ana y un método de respaldo.
2. Confirmar que hay al menos dos métodos.
3. En el portal, retirar el método del teléfono “perdido” solo si el respaldo funciona.
4. Iniciar sesión con el método de respaldo.
5. Revisar los inicios de sesión:

```powershell
Get-MgAuditLogSignIn -Filter "userPrincipalName eq 'ana.torres@andes.com.pe'" -Top 10 |
    Select-Object CreatedDateTime, AppDisplayName, IpAddress, Status, ConditionalAccessStatus
```

**Criterio de aceptación:** la cuenta conserva acceso, el método retirado ya no aparece y no hay sesiones desconocidas.

## 15. Tarea 10 — Baja controlada

**Objetivo:** dar de baja a Luis preservando correo y archivos.

```powershell
Update-MgUser -UserId "luis.ramos@andes.com.pe" -AccountEnabled:$false
Revoke-MgUserSignInSession -UserId "luis.ramos@andes.com.pe"

Set-Mailbox -Identity "luis.ramos@andes.com.pe" -Type Shared
Add-MailboxPermission -Identity "luis.ramos@andes.com.pe" `
    -User "ana.torres@andes.com.pe" -AccessRights FullAccess -AutoMapping $true
```

1. Transferir el OneDrive de Luis desde el centro de administración a Ana, o dar acceso temporal según el procedimiento del instructor.
2. Confirmar que el buzón es compartido y que Ana puede abrirlo.
3. Retirar la licencia solo después de la transferencia y con autorización.
4. Verificar que el buzón permanece accesible como compartido.
5. Documentar la baja.

No se elimina el usuario en este laboratorio hasta que el instructor revise las evidencias.

## 16. Tarea 11 — Tres incidentes documentados

Resolver y documentar:

1. **Correo no recibido:** enviar un mensaje a Ana, simular cuarentena o regla, usar `Get-MessageTrace` y corregir.
2. **Permiso de SharePoint:** quitar temporalmente a Luis del grupo de la biblioteca, reproducir “Acceso denegado”, restaurar el permiso y verificar.
3. **OneDrive:** crear un archivo con nombre problemático o bloquearlo, reproducir el error, corregir y sincronizar.

Cada incidente debe incluir: síntomas, alcance, hipótesis, comandos, salida, solución, verificación y evidencia.

## 17. Resultados esperados

| Tarea | Evidencia | Criterio |
|---|---|---|
| Inventario | Salida de `Get-MgSubscribedSku` | SKU y puestos identificados |
| Usuarios | `Get-MgUser`, `Get-MgUserLicenseDetail` | Dos cuentas habilitadas con licencia |
| Buzón compartido | `Get-Mailbox`, `Get-MailboxPermission` | FullAccess y SendAs correctos |
| Lista | `Get-DistributionGroupMember` | Miembros y moderación |
| Calendario | `Get-MailboxFolderPermission` | Editor y Reviewer correctos |
| Teams | `Get-Team`, `Get-TeamChannel` | Equipo y canales creados |
| SharePoint | `Get-SPOSite`, `Get-SPOUser` | Biblioteca y permisos |
| OneDrive | Estado del cliente | Sincronización y versión |
| Intune | `Get-MgDeviceManagementManagedDevice` | Estado de cumplimiento |
| MFA | `Get-MgUserAuthenticationMethod` | Dos métodos y acceso |
| Baja | `Get-Mailbox` | Buzón compartido preservado |
| Incidentes | Tickets | Causa y verificación |

## 18. Entregables

- `bitacora.md` con fecha, tarea, comando, resultado y responsable.
- Capturas de cada portal y de las salidas de PowerShell.
- Script `lab-m365.ps1` con las tareas 1 a 5, parametrizado y sin contraseñas.
- Ficha de alta de Ana y ficha de baja de Luis.
- Tres tickets de incidente con evidencia.
- Informe final de una página con hallazgos y recomendaciones.

## 19. Limpieza del entorno

1. Confirmar que las evidencias están guardadas.
2. Eliminar los usuarios de práctica solo con autorización del instructor.
3. Eliminar el equipo y el sitio de práctica si el tenant es compartido.
4. Retirar licencias asignadas a las cuentas de prueba.
5. Revertir políticas de reunión, compartición o cumplimiento modificadas.
6. Cerrar sesiones de PowerShell con `Disconnect-MgGraph`, `Disconnect-ExchangeOnline` y `Disconnect-SPOService`.
7. Registrar la limpieza en la bitácora.

## 20. Seguridad y consideraciones finales

- No usar datos reales de clientes ni de empleados.
- No publicar capturas con tokens, contraseñas o direcciones personales.
- No desactivar MFA ni acceso condicional para completar una tarea.
- No ejecutar `wipe` ni eliminar buzones sin aprobación.
- Verificar dos veces el usuario objetivo antes de un cambio masivo.
- Si el tenant es productivo, detenerse y solicitar un entorno de prueba.
- Documentar toda limitación real del entorno; no simular resultados que no ocurrieron.

## 21. Referencias

- [Centro de administración de Microsoft 365](https://learn.microsoft.com/microsoft-365/admin/admin-overview/admin-center-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Buzones compartidos](https://learn.microsoft.com/exchange/collaboration-exo/shared-mailboxes) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Teams PowerShell](https://learn.microsoft.com/microsoftteams/teams-powershell-overview) — Documentación oficial. Consultado: 2026-12-11.
- [SharePoint Online Management Shell](https://learn.microsoft.com/powershell/sharepoint/sharepoint-online/introduction-sharepoint-online-management-shell) — Documentación oficial. Consultado: 2026-12-11.
- [OneDrive: solución de problemas de sincronización](https://support.microsoft.com/en-us/onedrive/fix-onedrive-sync-problems) — Documentación oficial. Consultado: 2026-12-11.
- [Inscripción de dispositivos Windows en Intune](https://learn.microsoft.com/mem/intune/enrollment/windows-enrollment-methods) — Documentación oficial. Consultado: 2026-12-11.
- [Métodos de autenticación de Microsoft Entra](https://learn.microsoft.com/entra/identity/authentication/concept-authentication-methods) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Graph PowerShell](https://learn.microsoft.com/powershell/microsoftgraph/overview) — Documentación oficial. Consultado: 2026-12-11.
