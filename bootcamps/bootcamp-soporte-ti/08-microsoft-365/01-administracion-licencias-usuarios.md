# Lección 01 — Administración de licencias y usuarios

## Introducción y objetivos

El alta de un usuario es la operación más frecuente y una de las más delicadas del soporte de Microsoft 365. Una cuenta mal creada puede dejar a la persona sin correo, con acceso a servicios que no le corresponden o con una licencia que la empresa paga sin uso. Esta lección explica cómo se estructura una suscripción, cómo se administran usuarios y licencias desde el centro de administración y cómo automatizar las mismas tareas con Microsoft Graph PowerShell.

Al terminar la lección, el estudiante podrá:

- Distinguir Microsoft 365 de una instalación tradicional de Office.
- Identificar los componentes de una licencia y los planes comerciales habituales sin depender de precios.
- Crear, modificar, bloquear y dar de baja usuarios con criterios operativos.
- Asignar y retirar licencias de forma directa y mediante grupos.
- Diagnosticar errores de asignación de licencias y de aprovisionamiento de buzones.
- Ejecutar consultas y cambios controlados con Microsoft Graph PowerShell.

## 1. Qué es Microsoft 365

Microsoft 365 es un servicio de suscripción que combina aplicaciones de productividad con servicios en la nube. No es solo “Office en la nube”: integra identidad (Entra ID), correo (Exchange Online), colaboración (Teams, SharePoint, OneDrive), administración de dispositivos (Intune) y herramientas de cumplimiento y seguridad.

En una empresa como Andes Soluciones S.A.C., el tenant se identifica con un nombre, por ejemplo `andes`, y usa un dominio público verificado, `andes.com.pe`. El dominio interno de Active Directory es `andes.local`; no se usa para iniciar sesión en Microsoft 365 porque los dominios `.local` no se pueden verificar públicamente. Los usuarios conservan su cuenta de AD y, mediante identidad híbrida, la misma identidad se sincroniza con Entra ID. En un escenario solo en la nube, la cuenta se crea directamente en el tenant.

Elementos que conviven en el tenant:

| Elemento | Función | Portal habitual |
|---|---|---|
| Usuarios | Identidades que inician sesión | Centro de administración de Microsoft 365 / Entra ID |
| Grupos | Agrupan usuarios para licencias, acceso o correo | Entra ID / Exchange / Teams |
| Dominios | Direcciones de correo y UPN | Centro de administración de Microsoft 365 |
| Licencias | Derecho a usar servicios | Centro de administración de Microsoft 365 |
| Buzones | Correo y calendario | Exchange admin center |
| Sitios | Archivos y páginas | SharePoint admin center |
| Equipos | Chat, canales y reuniones | Teams admin center |
| Dispositivos | Equipos administrados y cumplimiento | Intune / Entra ID |

## 2. Diferencias con Office tradicional

| Aspecto | Office tradicional (licencia perpetua) | Microsoft 365 |
|---|---|---|
| Modelo de pago | Compra única; se usa la versión adquirida | Suscripción periódica por usuario |
| Actualizaciones | Solo parches de la versión; nueva versión se compra | Actualizaciones de características mientras la suscripción esté activa |
| Instalación | Local, asociada a un equipo | Local y web; límite de instalaciones según plan |
| Correo | Servidor propio o proveedor externo | Exchange Online incluido en la mayoría de planes |
| Colaboración | Archivos locales o recursos compartidos | SharePoint, OneDrive y Teams en la nube |
| Identidad | Cuenta local o de dominio | Entra ID, con MFA y acceso condicional |
| Administración | Inventario y actualizaciones manuales | Portal centralizado, Intune y directivas |
| Licenciamiento | Clave o activación por equipo | Asignación por usuario; se libera al retirarla |
| Continuidad | Depende de servidores y respaldos locales | Depende de Internet y del SLA del proveedor |

La diferencia práctica para soporte es el cambio de foco: en Office tradicional se repara una instalación; en Microsoft 365 se verifica identidad, licencia, servicio, dispositivo y red, en ese orden.

## 3. Planes y licenciamiento

Microsoft comercializa varios planes. Los nombres y el contenido cambian con el tiempo, por lo que siempre se confirma en el portal o con el partner. De forma orientativa:

| Familia | Orientación | Características generales |
|---|---|---|
| Microsoft 365 Business Basic | Pequeñas empresas | Aplicaciones web y móviles, Exchange, Teams, SharePoint, OneDrive |
| Microsoft 365 Business Standard | Pequeñas y medianas empresas | Añade aplicaciones de escritorio de Office |
| Microsoft 365 Business Premium | Pymes con necesidades de seguridad | Añade Intune, defensa avanzada y herramientas de seguridad |
| Microsoft 365 E3 | Empresas medianas y grandes | Suite empresarial, administración avanzada y cumplimiento |
| Microsoft 365 E5 | Organizaciones con altos requisitos | Añade analítica, seguridad avanzada y cumplimiento ampliado |
| Microsoft 365 F1/F3 | Personal de primera línea | Funciones de comunicación y turnos, con alcance limitado |
| Apps for enterprise | Solo aplicaciones | Office de escritorio sin los servicios en la nube principales |

**No se incluyen precios en este material.** El importe depende del país, la moneda, el plazo, el canal (directo o partner), los descuentos y los impuestos. Consultar la consola de licenciamiento evita citar cifras desactualizadas.

### 3.1 Componentes de una licencia

Una licencia es un SKU compuesto por *service plans*. Por ejemplo, un plan empresarial puede incluir Exchange Online, SharePoint Online, Teams, Intune y cumplimiento. En el centro de administración se puede ver el detalle y, en algunos casos, deshabilitar un servicio concreto. Deshabilitar Exchange en la licencia de un usuario elimina su buzón cuando se libera la licencia; es una acción que requiere autorización.

Conceptos que el soporte debe manejar:

- **Licencia base:** habilita los servicios principales. Las add-ons (archivo, telefonía, seguridad) se apoyan en una base compatible.
- **Ubicación de uso:** país o región obligatorio para asignar licencias. Si falta, la asignación falla.
- **Licencia directa:** se asigna a la persona.
- **Licencia por grupo:** se asigna a un grupo de seguridad y todos sus miembros la heredan. Es el método recomendado para plantillas de puesto.
- **Capacidad:** número de puestos comprados. Si no quedan disponibles, la asignación falla aunque el usuario exista.
- **Licencia compartida:** no existe como licencia de usuario. Un buzón compartido normalmente no consume licencia, pero puede requerir add-ons por archivo, retención o tamaño.
- **Licencia inactiva:** al retirar la licencia, el buzón puede conservarse como inactivo si tiene retención; deja de ser accesible como buzón activo.

### 3.2 Reglas prácticas de licenciamiento

1. Toda cuenta que inicia sesión necesita una licencia que cubra los servicios que usa.
2. Un buzón compartido estándar no requiere licencia; si supera el límite incluido o necesita archivo, retención legal o funciones avanzadas, se evalúa una licencia.
3. Una sala o recurso de Exchange suele no requerir licencia para reservas básicas; si se integra con Teams Rooms u otras cargas, se revisa el plan específico.
4. Un usuario de baja conserva su buzón como compartido o inactivo mientras exista una obligación de retención. No se elimina la cuenta sin autorización.
5. Las cuentas de servicio deben ser nominativas, con contraseña administrada, MFA cuando sea posible y permisos mínimos. Nunca se comparte una cuenta personal.
6. Las licencias se revisan mensualmente: usuarios sin uso, cuentas duplicadas, invitados y planes que ya no corresponden.

## 4. Centro de administración y roles

El centro de administración de Microsoft 365 (`https://admin.microsoft.com`) es el punto de entrada para usuarios, licencias, dominios, grupos y estado de servicios. Desde allí se accede a los centros específicos de Exchange, Teams, SharePoint, Entra e Intune.

Roles habituales y alcance:

| Rol | Permite | Riesgo si se asigna mal |
|---|---|---|
| Global Administrator | Todo el tenant | Muy alto; reservar para emergencias y cuentas dedicadas |
| User Administrator | Crear y modificar usuarios, grupos y contraseñas | Alto; puede cambiar identidades |
| License Administrator | Asignar y quitar licencias | Medio; afecta el acceso y el costo |
| Exchange Administrator | Buzones, listas y flujo de correo | Alto; acceso a correo |
| Teams Administrator | Equipos, políticas y reuniones | Medio |
| SharePoint Administrator | Sitios, almacenamiento y uso compartido | Alto; acceso a documentos |
| Security Administrator | Políticas de seguridad, alertas y riesgo | Alto |
| Helpdesk Administrator | Restablecer contraseñas y sesiones de usuarios no administradores | Medio |
| Reports Reader | Consultar informes de uso | Bajo |

Reglas de asignación:

- Usar cuentas administrativas separadas de la cuenta diaria.
- Asignar el rol más limitado que permita la tarea.
- Revisar mensualmente quién tiene roles privilegiados.
- Activar MFA para todas las cuentas administrativas, sin excepción.
- Documentar la aprobación de cada rol nuevo.

Para consultar roles con PowerShell:

```powershell
Connect-MgGraph -Scopes "RoleManagement.Read.Directory","User.Read.All"
Get-MgDirectoryRole | Select-Object DisplayName, Id
Get-MgDirectoryRoleMember -DirectoryRoleId (Get-MgDirectoryRole -Filter "displayName eq 'Global Administrator'").Id |
    Select-Object Id
```

La primera salida lista los roles activos del tenant. La segunda devuelve los identificadores de los miembros del rol Global Administrator; para ver nombres se consulta cada identificador con `Get-MgUser -UserId`.

## 5. Gestión de usuarios

### 5.1 Alta individual

Ruta en el portal: **Usuarios → Usuarios activos → Agregar un usuario**. Campos obligatorios y su efecto:

| Campo | Ejemplo | Efecto |
|---|---|---|
| Nombre | Ana | Aparece en el directorio |
| Apellido | Torres | Aparece en el directorio |
| Nombre para mostrar | Ana Torres | Nombre visible en correo y Teams |
| Nombre de usuario | `ana.torres` | Parte local del UPN |
| Dominio | `andes.com.pe` | Dominio verificado del tenant |
| Contraseña | Temporal robusta | Primer inicio de sesión |
| Requerir cambio | Activado | El usuario define su contraseña |
| Ubicación de uso | Perú | Requisito para licenciar |
| Licencia | Plan asignado | Habilita servicios |
| Roles | Sin roles | No otorgar administración por defecto |

Convención de Andes Soluciones: `nombre.apellido@andes.com.pe`. Si hay duplicados, se agrega una inicial o un número, por ejemplo `juan.perez2@andes.com.pe`. La convención se documenta antes de crear el primer usuario.

### 5.2 Alta masiva con CSV

Para varios ingresos se prepara un archivo con encabezados exactos. Ejemplo:

```csv
DisplayName,FirstName,LastName,UserName,UsageLocation,LicenseSku,Department,JobTitle
Ana Torres,Ana,Torres,ana.torres@andes.com.pe,PE,M365_E3,Contabilidad,Analista
Luis Ramos,Luis,Ramos,luis.ramos@andes.com.pe,PE,M365_E3,Operaciones,Supervisor
```

El portal permite importar el CSV y asignar licencias en el asistente. Antes de importar:

1. Validar que no existan UPN duplicados en el tenant ni en AD.
2. Confirmar que el dominio esté verificado.
3. Verificar puestos disponibles de la licencia.
4. Revisar la ubicación de uso de cada fila.
5. Importar primero dos filas de prueba y confirmar el resultado.
6. Guardar el CSV original como evidencia, sin contraseñas.

### 5.3 Cambios y bloqueo

- **Cambiar contraseña:** el portal permite restablecerla y forzar el cambio. No se comunica por correo en texto plano.
- **Bloquear inicio de sesión:** impide autenticarse, pero conserva buzón y licencia. Se usa en suspensión temporal o investigación.
- **Revocar sesiones:** invalida tokens activos. Necesario tras un incidente o cambio de contraseña.
- **Cambiar licencia:** se agrega o retira el SKU; el aprovisionamiento puede tardar minutos.
- **Actualizar puesto y departamento:** alimenta informes y grupos dinámicos.

### 5.4 Baja de usuario

La baja no es “eliminar y listo”. Secuencia recomendada:

1. Confirmar autorización de Recursos Humanos o jefatura.
2. Bloquear el inicio de sesión y revocar sesiones.
3. Transferir o preservar OneDrive y archivos de SharePoint.
4. Convertir el buzón en compartido o aplicar retención, según política.
5. Delegar el buzón al responsable durante el periodo definido.
6. Retirar licencias después de confirmar que no se necesita un buzón activo.
7. Retirar grupos, roles y dispositivos.
8. Registrar fecha, responsables y evidencia.

## 6. Asignación de licencias en el portal

Ruta: **Usuarios → Usuarios activos → seleccionar usuario → Licencias y aplicaciones**.

Pasos:

1. Abrir la ficha del usuario y verificar ubicación de uso.
2. Entrar en **Licencias y aplicaciones**.
3. Asignar el plan base.
4. Revisar los servicios incluidos; deshabilitar solo los que no correspondan y con justificación.
5. Guardar y esperar el aprovisionamiento.
6. Verificar que el buzón exista y que el usuario pueda iniciar sesión.

Para asignación por grupo: **Entra ID → Grupos → seleccionar grupo → Licencias**. El grupo debe ser de seguridad, no de distribución, y puede ser asignado o dinámico. Los cambios se aplican a todos los miembros; un usuario con licencia directa y por grupo puede duplicar servicios. Antes de migrar a licencias por grupo se auditan las asignaciones directas.

## 7. Administración con Microsoft Graph PowerShell

### 7.1 Instalación y conexión

```powershell
Set-PSRepository -Name PSGallery -InstallationPolicy Trusted
Install-Module Microsoft.Graph -Scope CurrentUser -Repository PSGallery
Connect-MgGraph -Scopes "User.ReadWrite.All","Organization.Read.All","LicenseAssignment.ReadWrite.All","Directory.Read.All"
Get-MgContext | Select-Object Account, TenantId, Scopes
```

`Get-MgContext` confirma la cuenta y los permisos delegados de la sesión. Si el tenant exige acceso condicional, la autenticación pedirá MFA. No se guardan credenciales en scripts.

### 7.2 Consultar licencias disponibles

```powershell
Get-MgSubscribedSku |
    Select-Object SkuPartNumber, SkuId,
        @{Name="Compradas";Expression={$_.PrepaidUnits.Enabled}},
        ConsumedUnits,
        @{Name="Disponibles";Expression={$_.PrepaidUnits.Enabled - $_.ConsumedUnits}}
```

La salida muestra el identificador del plan, las unidades compradas, las consumidas y las disponibles. Si “Disponibles” es cero, no se puede asignar esa SKU hasta comprar más o liberar puestos.

### 7.3 Crear un usuario

```powershell
$PasswordProfile = @{
    Password = "Temporal-Segura-2026!"
    ForceChangePasswordNextSignIn = $true
}

New-MgUser -DisplayName "Ana Torres" `
    -GivenName "Ana" -Surname "Torres" `
    -UserPrincipalName "ana.torres@andes.com.pe" `
    -MailNickname "ana.torres" `
    -UsageLocation "PE" `
    -AccountEnabled `
    -PasswordProfile $PasswordProfile
```

La contraseña del ejemplo es ficticia y debe reemplazarse por una generada y entregada por un canal seguro. En producción es preferible crear la cuenta con el portal o con un script que genere la contraseña aleatoria y la deposite en el gestor corporativo.

### 7.4 Asignar una licencia

```powershell
$Sku = Get-MgSubscribedSku | Where-Object SkuPartNumber -eq "M365_E3"
$Usuario = Get-MgUser -UserId "ana.torres@andes.com.pe"

Set-MgUserLicense -UserId $Usuario.Id `
    -AddLicenses @(@{SkuId = $Sku.SkuId}) `
    -RemoveLicenses @()
```

Verificación:

```powershell
Get-MgUserLicenseDetail -UserId "ana.torres@andes.com.pe" |
    Select-Object SkuPartNumber, ServicePlans
```

`ServicePlans` es una colección; para ver nombres y estado se expande:

```powershell
Get-MgUserLicenseDetail -UserId "ana.torres@andes.com.pe" |
    ForEach-Object {
        $_.ServicePlans | Select-Object ServicePlanName, ProvisioningStatus
    }
```

### 7.5 Bloquear, revocar sesiones y quitar licencia

```powershell
Update-MgUser -UserId "ana.torres@andes.com.pe" -AccountEnabled:$false
Revoke-MgUserSignInSession -UserId "ana.torres@andes.com.pe"

$Sku = Get-MgSubscribedSku | Where-Object SkuPartNumber -eq "M365_E3"
Set-MgUserLicense -UserId "ana.torres@andes.com.pe" `
    -AddLicenses @() `
    -RemoveLicenses @($Sku.SkuId)
```

`Update-MgUser` con `-AccountEnabled:$false` bloquea el inicio de sesión. `Revoke-MgUserSignInSession` invalida los tokens; el usuario debe autenticarse de nuevo. Quitar la licencia no elimina de inmediato el buzón: Exchange lo conserva según la configuración de retención y el estado del usuario. Nunca se ejecuta una baja sin revisar antes la política de retención.

### 7.6 Consultas de control

```powershell
# Usuarios deshabilitados
Get-MgUser -Filter "accountEnabled eq false" -All |
    Select-Object DisplayName, UserPrincipalName, AccountEnabled

# Usuarios sin licencia
Get-MgUser -All |
    Where-Object { -not $_.AssignedLicenses } |
    Select-Object DisplayName, UserPrincipalName

# Detalle de una cuenta
Get-MgUser -UserId "ana.torres@andes.com.pe" |
    Select-Object DisplayName, UserPrincipalName, UsageLocation, AccountEnabled, CreatedDateTime
```

La consulta de usuarios sin licencia recorre todo el directorio y puede tardar en tenants grandes. Para informes programados se recomienda exportar a CSV y filtrar por fecha de creación.

## 8. Diagnóstico de problemas de licencias y cuentas

| Síntoma | Causa probable | Comprobación | Acción |
|---|---|---|---|
| “No se pudo asignar la licencia” | Falta ubicación de uso | Ficha del usuario | Definir país/región y reintentar |
| La licencia aparece pero no hay buzón | Servicio Exchange deshabilitado o aprovisionamiento pendiente | `Get-MgUserLicenseDetail` y Exchange admin | Esperar, revisar service plan y recrear si corresponde |
| “No hay licencias disponibles” | Puestos agotados | `Get-MgSubscribedSku` | Liberar licencias o solicitar compra |
| Usuario no aparece en la lista global | Sincronización o filtro | Entra ID y Exchange | Forzar sincronización o revisar atributos |
| Dos cuentas para la misma persona | Alta duplicada | Buscar por nombre y UPN | Deshabilitar la duplicada y consolidar datos |
| El usuario puede entrar pero no ve correo | Buzón no aprovisionado o licencia retirada | Exchange admin | Verificar buzón y licencia |
| La cuenta se bloquea repetidamente | Intentos fallidos o proceso con credenciales viejas | Sign-in logs | Corregir origen y restablecer contraseña |
| Un invitado consume licencia | Se asignó licencia a cuenta externa | Usuarios invitados | Retirar licencia; los invitados usan acceso externo |

## 9. Buenas prácticas

- Definir una convención de nombres y documentarla.
- Crear usuarios con plantilla por puesto: grupos, licencia, unidades y permisos.
- Usar grupos de seguridad para licencias cuando el plan lo permita.
- Revisar semanalmente cuentas sin licencia, bloqueadas y sin uso.
- No reutilizar cuentas de exempleados; se crea una nueva identidad.
- No asignar roles globales a cuentas de servicio.
- Mantener un registro de altas y bajas con fecha y autorización.
- Probar siempre con una cuenta de piloto antes de un cambio masivo.
- Exportar y conservar evidencia de los comandos ejecutados.

## 10. Errores que debe evitar un profesional

- Crear el usuario en el tenant cuando la identidad se sincroniza desde AD; se genera un objeto duplicado.
- Asignar una licencia sin verificar que el usuario tiene ubicación de uso.
- Eliminar el buzón de una persona que está en proceso disciplinario o con retención legal.
- Quitar la licencia antes de transferir OneDrive.
- Usar una cuenta compartida para administrar el tenant.
- Deshabilitar servicios de la licencia “para ahorrar” sin saber qué dependen de ellos.
- Ignorar el estado de aprovisionamiento y cerrar el ticket antes de que el buzón exista.
- Ejecutar comandos masivos sin `-WhatIf` cuando el cmdlet lo admite y sin probar con un usuario.

## 11. Ejemplo práctico guiado: alta de Ana Torres

**Objetivo:** dejar operativa a Ana Torres, analista de Contabilidad, con correo, Teams, SharePoint y MFA pendiente de registro.

**Requisitos:** rol User Administrator y License Administrator; licencia disponible; dominio verificado; ubicación de uso Perú.

1. Confirmar que `ana.torres@andes.com.pe` no existe en Entra ID ni en AD.
2. Crear la cuenta en el portal con nombre, apellido, UPN, ubicación `PE` y contraseña temporal.
3. Asignar la licencia corporativa y verificar que Exchange y Teams estén habilitados.
4. Agregar a los grupos `GG-Contabilidad` y `GG-M365-Usuarios`.
5. Esperar el aprovisionamiento y comprobar el buzón en Exchange admin.
6. Iniciar sesión en Outlook web con la cuenta de prueba y enviar un correo a `soporte@andes.com.pe`.
7. Verificar el registro de MFA en la primera sesión.
8. Documentar en el ticket: UPN, licencia, grupos, fecha, verificaciones y evidencias.

**Verificación con PowerShell:**

```powershell
Get-MgUser -UserId "ana.torres@andes.com.pe" |
    Select-Object DisplayName, UserPrincipalName, AccountEnabled, UsageLocation
Get-MgUserLicenseDetail -UserId "ana.torres@andes.com.pe" |
    Select-Object SkuPartNumber
Connect-ExchangeOnline -UserPrincipalName admin@andes.com.pe
Get-Mailbox -Identity "ana.torres@andes.com.pe" |
    Select-Object DisplayName, PrimarySmtpAddress, RecipientTypeDetails
```

**Resultado esperado:** cuenta habilitada, ubicación `PE`, licencia visible, buzón de usuario con la dirección correcta y acceso a Outlook web. Si el buzón no aparece, no se cierra el ticket: se revisa el service plan de Exchange y el estado del aprovisionamiento.

## 12. Preguntas de repaso

1. ¿Qué diferencia hay entre una licencia y un service plan?
2. ¿Por qué falla una asignación de licencia cuando falta la ubicación de uso?
3. ¿Cuándo un buzón compartido necesita licencia?
4. ¿Qué ocurre con el buzón cuando se retira la licencia a un usuario?
5. ¿Por qué no se debe crear en la nube un usuario que ya existe en AD sincronizado?
6. ¿Qué rol mínimo se necesita para restablecer la contraseña de un usuario no administrador?
7. ¿Cómo se verifica que una licencia quedó asignada con Graph PowerShell?
8. ¿Qué evidencia se guarda al dar de baja a un empleado?

## 13. Referencias

- [Centro de administración de Microsoft 365](https://learn.microsoft.com/microsoft-365/admin/admin-overview/admin-center-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Agregar usuarios y asignar licencias](https://learn.microsoft.com/microsoft-365/admin/add-users/add-users) — Documentación oficial. Consultado: 2026-12-11.
- [Asignar licencias a usuarios](https://learn.microsoft.com/microsoft-365/admin/manage/assign-licenses-to-users) — Documentación oficial. Consultado: 2026-12-11.
- [Suscripciones y licencias de Microsoft 365](https://learn.microsoft.com/microsoft-365/commerce/licenses/subscriptions-and-licenses) — Documentación oficial. Consultado: 2026-12-11.
- [Roles integrados de Microsoft Entra](https://learn.microsoft.com/entra/identity/role-based-access-control/permissions-reference) — Documentación oficial. Consultado: 2026-12-11.
- [Licencias basadas en grupos](https://learn.microsoft.com/entra/identity/users/licensing-groups-assign) — Documentación oficial. Consultado: 2026-12-11.
- [Instalar Microsoft Graph PowerShell](https://learn.microsoft.com/powershell/microsoftgraph/installation) — Documentación oficial. Consultado: 2026-12-11.
- [Set-MgUserLicense](https://learn.microsoft.com/en-us/powershell/module/microsoft.graph.users.actions/set-mguserlicense) — Documentación oficial. Consultado: 2026-12-11.
- [Get-MgSubscribedSku](https://learn.microsoft.com/powershell/module/microsoft.graph.identity.directorymanagement/get-mgsubscribedsku) — Documentación oficial. Consultado: 2026-12-11.
- [Nuevo-MgUser](https://learn.microsoft.com/powershell/module/microsoft.graph.users/new-mguser) — Documentación oficial. Consultado: 2026-12-11.
