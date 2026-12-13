# Lección 04 — Intune, Entra ID, MFA y seguridad

## Introducción y objetivos

En Microsoft 365 la seguridad empieza por la identidad. Una contraseña correcta ya no es suficiente: el acceso se decide combinando usuario, dispositivo, aplicación, ubicación, método de autenticación y nivel de riesgo. Entra ID es el servicio que autentica y aplica esas reglas; Intune se encarga de que el dispositivo que se conecta sea conocido, esté configurado y cumpla los requisitos; MFA y el acceso condicional reducen el impacto de una contraseña robada.

Al finalizar la lección, el estudiante podrá:

- Explicar la función de Entra ID, Intune, MFA y acceso condicional.
- Registrar y restablecer métodos de autenticación con verificación de identidad.
- Interpretar una política de acceso condicional y su estado.
- Inscribir un equipo Windows en Intune y revisar su cumplimiento.
- Aplicar acciones remotas controladas sobre un dispositivo.
- Investigar un inicio de sesión sospechoso y contener una cuenta comprometida.
- Ejecutar consultas de seguridad con Microsoft Graph PowerShell.

## 1. Entra ID: el plano de identidad

Microsoft Entra ID es el servicio de identidad en la nube. No es un controlador de dominio: no reemplaza a Active Directory on-premises, pero se integra con él. En Andes Soluciones S.A.C., AD DS sigue administrando equipos y recursos internos en `andes.local`; Entra ID autentica el acceso a Microsoft 365 y aplicaciones asociadas.

Modelos de identidad:

| Modelo | Descripción | Ventaja | Consideración |
|---|---|---|---|
| Solo en la nube | Usuarios creados en Entra ID | Simple, sin dependencia local | Dos identidades si hay AD |
| Híbrido con sincronización | Entra Connect sincroniza usuarios y hashes | Una identidad para usuario y nube | Requiere servidor de sincronización |
| Federado | La autenticación se delega a AD FS u otro proveedor | Control central de autenticación | Más componentes y puntos de falla |
| Híbrido con autenticación pass-through | Entra ID valida contra AD on-premises | Las contraseñas no se sincronizan | Depende de la conectividad local |

Objetos principales:

- **Usuario:** identidad con UPN, licencias, métodos de autenticación y pertenencia a grupos.
- **Grupo:** agrupa usuarios o dispositivos para licencias, acceso condicional y aplicaciones.
- **Aplicación empresarial:** representación de un servicio externo o interno.
- **Dispositivo:** registro de un equipo, teléfono o tableta, con estado de cumplimiento.
- **Rol administrativo:** permisos sobre el directorio o servicios.
- **Unidad administrativa:** delimita el alcance de un administrador a una sede o departamento.

El UPN de inicio de sesión debe usar un dominio verificado, por ejemplo `ana.torres@andes.com.pe`. El sufijo `andes.local` se conserva para recursos internos, pero no se usa como dominio de autenticación en la nube.

## 2. MFA: autenticación multifactor

MFA combina algo que el usuario sabe (contraseña), algo que tiene (teléfono, llave de seguridad) o algo que es (huella, rostro). Si la contraseña se filtra, el atacante todavía necesita el segundo factor.

### 2.1 Métodos de autenticación

| Método | Seguridad relativa | Uso recomendado | Limitación |
|---|---|---|---|
| Microsoft Authenticator (notificación) | Alta, con número coincidente | Método principal para la mayoría | Requiere smartphone |
| Microsoft Authenticator (código TOTP) | Alta | Respaldo o dispositivo sin notificaciones | Código temporal |
| Llave de seguridad FIDO2 | Muy alta | Administradores y usuarios de alto riesgo | Requiere hardware |
| Windows Hello for Business | Muy alta | Equipos Windows administrados | Ligado al dispositivo |
| Certificado | Alta | Escenarios regulados | Requiere infraestructura |
| SMS o llamada | Media-baja | Solo como respaldo temporal | Vulnerable a SIM swapping |
| Contraseña de aplicación | Baja | Compatibilidad heredada | Evitar; usar autenticación moderna |

La notificación con **número coincidente** evita aprobar un inicio de sesión que el usuario no solicitó. El usuario debe escribir el número que aparece en la pantalla, no pulsar “Aprobar” por reflejo.

### 2.2 Registro de MFA

1. El usuario inicia sesión y recibe la solicitud de registro.
2. Instala Microsoft Authenticator desde la tienda oficial.
3. Escanea el código QR.
4. Acepta la prueba de notificación.
5. Registra un segundo método de respaldo (por ejemplo, TOTP o llave FIDO2).
6. Confirma que el método aparece en **Seguridad de la información → Métodos de autenticación**.

Un usuario sin segundo método puede quedar bloqueado si pierde el teléfono. El soporte debe verificar la identidad antes de restablecer métodos: llamada al número corporativo registrado, videollamada, confirmación de jefe inmediato o procedimiento definido por seguridad.

### 2.3 Autoservicio de restablecimiento de contraseña (SSPR)

SSPR permite que el usuario restablezca su contraseña sin llamar a soporte. Requiere registro previo de métodos y una política que lo habilite. En entornos híbridos, el writeback de contraseñas requiere configuración de Entra Connect y licencia compatible. SSPR no reemplaza el análisis de una cuenta comprometida: si hay señales de fraude, se revocan sesiones y se investiga.

### 2.4 Contraseñas y cuentas privilegiadas

- Usar frases de contraseña largas; no exigir cambios periódicos sin motivo, salvo política interna.
- Bloquear contraseñas comunes y prohibir variaciones del nombre de la empresa.
- No compartir contraseñas ni reutilizarlas entre servicios.
- Usar cuentas administrativas separadas y, si el plan lo permite, Privileged Identity Management (PIM) para activar roles por tiempo limitado.
- Mantener al menos dos cuentas de emergencia (“break-glass”) con MFA fuerte, excluidas de políticas que puedan bloquear su acceso, y probarlas periódicamente.

## 3. Acceso condicional

El acceso condicional es un motor de políticas: **si** se cumple una condición (usuario, grupo, aplicación, ubicación, dispositivo, riesgo), **entonces** se aplica un control (requerir MFA, exigir dispositivo compatible, bloquear, pedir cambio de contraseña).

```mermaid
flowchart TD
  U["Intento de acceso"] --> S["Señales: usuario, app, ubicación, dispositivo, riesgo"]
  S --> P{"Evaluar políticas"}
  P -->|"Cumple"| A["Acceso permitido"]
  P -->|"Requiere MFA"| M["Solicitar segundo factor"]
  P -->|"Dispositivo no compatible"| B["Bloquear o limitar"]
  P -->|"Riesgo alto"| R["Bloquear y alertar"]
  M --> A
```

Políticas mínimas recomendadas, adaptadas al plan:

1. Exigir MFA a todos los usuarios para todas las aplicaciones cloud.
2. Bloquear autenticación heredada (POP, IMAP, SMTP básico, ActiveSync básico).
3. Exigir dispositivo compatible o híbrido unido para acceso a correo y archivos desde Windows.
4. Bloquear países o ubicaciones no utilizadas, con excepciones documentadas.
5. Requerir MFA fuerte para administradores y acciones de alto riesgo.
6. Impedir el acceso desde dispositivos desconocidos a datos sensibles.
7. Evaluar en modo **solo informe** antes de activar; revisar el impacto.

Requisitos: el acceso condicional requiere una licencia que lo incluya (habitualmente Entra ID P1 o superior). Si el tenant no tiene esa licencia, se usan los valores predeterminados de seguridad, que aplican MFA y bloquean autenticación heredada con un alcance más simple. Verificar siempre la licencia antes de prometer una política.

Errores de política frecuentes:

- Excluir a un grupo grande y dejar sin protección a cientos de usuarios.
- Bloquear a los administradores sin cuentas de emergencia.
- Activar una política sin probarla en modo informe.
- Olvidar las cuentas de servicio y romper un proceso de negocio.
- Requerir dispositivo compatible sin que los equipos estén inscritos en Intune.
- No documentar excepciones ni fechas de revisión.

## 4. Intune: administración de dispositivos y aplicaciones

Intune es el servicio de administración de dispositivos (MDM) y aplicaciones (MAM). Permite inscribir equipos, aplicar configuraciones, desplegar aplicaciones, verificar cumplimiento y ejecutar acciones remotas.

| Capacidad | Qué hace | Ejemplo |
|---|---|---|
| Inscripción | Registra el dispositivo | Windows Autopilot, Company Portal |
| Cumplimiento | Define requisitos y evalúa | BitLocker, antivirus, versión de Windows |
| Configuración | Aplica ajustes | Wi-Fi, VPN, certificados, restricciones |
| Seguridad de punto de conexión | Administra Defender y firewall | Antivirus, ASR, cifrado |
| Aplicaciones | Instala y protege apps | Microsoft 365, navegador, LOB |
| Actualizaciones | Controla anillos de Windows | Piloto, amplio, crítico |
| Acciones remotas | Administra el equipo | Sincronizar, reiniciar, retirar, borrar |

### 4.1 Inscripción de Windows

Requisitos habituales:

- Licencia de Intune (incluida en planes empresariales; verificar el plan).
- Dispositivo con Windows 10/11 compatible y actualizado.
- Conectividad a los endpoints de Intune y Entra ID.
- Usuario con permiso para inscribir; en Autopilot, el dispositivo debe estar registrado.
- Autoridad MDM configurada en el tenant.

Métodos:

1. **Autopilot:** el fabricante o el área de TI registra el hardware; el usuario enciende y el equipo se configura solo.
2. **Inscripción automática:** el equipo unido a Entra ID se inscribe al iniciar sesión con una cuenta licenciada.
3. **Company Portal:** el usuario instala la aplicación y sigue el asistente; útil para BYOD.
4. **Inscripción masiva:** paquete de aprovisionamiento para varios equipos.

Procedimiento de inscripción manual en Windows 11:

1. Abrir **Configuración → Cuentas → Acceso al trabajo o escuela**.
2. Seleccionar **Conectar**.
3. Iniciar sesión con la cuenta corporativa.
4. Confirmar la información de la organización.
5. Esperar la inscripción y la aplicación de perfiles.
6. Abrir Company Portal y verificar el estado.
7. Ejecutar **Sincronizar** y revisar cumplimiento.

### 4.2 Políticas de cumplimiento

Una política de cumplimiento no bloquea por sí sola: marca el dispositivo como compatible o no compatible. El acceso condicional usa ese estado para permitir o denegar.

Ejemplo de requisitos para Windows:

- BitLocker activado.
- Secure Boot habilitado.
- TPM presente y listo.
- Antivirus actualizado y protección en tiempo real.
- Versión mínima de Windows 11.
- Firewall activo.
- Contraseña o PIN configurado.

Diseño:

1. Crear una política para equipos corporativos y otra para BYOD.
2. Aplicar al grupo piloto de TI.
3. Revisar informes durante una semana.
4. Ajustar requisitos que generen falsos positivos.
5. Ampliar al resto de la organización.
6. Documentar excepciones y su vigencia.

### 4.3 Perfiles de configuración y aplicaciones

Los perfiles de configuración aplican ajustes sin intervención del usuario: Wi-Fi corporativo, VPN, certificados, restricciones de navegador, OneDrive Known Folder Move, defender y actualizaciones. Se asignan a grupos y se monitorean por estado.

El despliegue de aplicaciones puede hacerse con:

- Aplicaciones de Microsoft Store.
- Microsoft 365 Apps.
- Aplicaciones Win32 (`.intunewin`) para instaladores tradicionales.
- Aplicaciones web.
- Aplicaciones móviles protegidas con MAM.

Cada aplicación debe tener un propietario, una versión, un método de actualización y un plan de reversión. No se despliega software sin probarlo en el grupo piloto.

### 4.4 Acciones remotas

| Acción | Efecto | Riesgo |
|---|---|---|
| Sincronizar | Fuerza la consulta de políticas | Bajo |
| Reiniciar | Reinicia el equipo | Medio; puede perder trabajo |
| Retirar | Quita la administración y los datos corporativos | Medio |
| Borrar (wipe) | Restablece el dispositivo | Alto; destructivo |
| Fresh Start | Reinstala Windows conservando datos del usuario | Alto |
| Bloqueo remoto | Bloquea el equipo | Medio |
| Autopilot Reset | Devuelve el equipo a configuración inicial | Alto |

Toda acción destructiva requiere autorización, verificación del dispositivo correcto y registro en el ticket. Antes de borrar, confirmar que los datos están respaldados o que la política de la empresa lo permite.

## 5. PowerShell para identidad, MFA y dispositivos

### 5.1 Conexión

```powershell
Connect-MgGraph -Scopes "User.Read.All","AuditLog.Read.All","Policy.Read.All","Device.Read.All","DeviceManagementManagedDevices.Read.All"
Get-MgContext | Select-Object Account, TenantId, Scopes
```

Los permisos deben ser los mínimos necesarios. Para consultar inicios de sesión se requiere `AuditLog.Read.All` y una licencia que conserve esos registros. Para dispositivos administrados se requiere el permiso de Intune.

### 5.2 Usuarios y métodos de autenticación

```powershell
Get-MgUser -UserId "ana.torres@andes.com.pe" |
    Select-Object DisplayName, UserPrincipalName, AccountEnabled

Get-MgUserAuthenticationMethod -UserId "ana.torres@andes.com.pe" |
    Select-Object Id, AdditionalProperties
```

La segunda salida muestra los métodos registrados: contraseña, Authenticator, teléfono, FIDO2, Windows Hello. Para interpretar el tipo:

```powershell
Get-MgUserAuthenticationMethod -UserId "ana.torres@andes.com.pe" |
    ForEach-Object {
        [PSCustomObject]@{
            Usuario = "ana.torres@andes.com.pe"
            Tipo = $_.AdditionalProperties["@odata.type"]
            Id = $_.Id
        }
    }
```

No se eliminan métodos de un usuario sin verificar su identidad y sin un método alternativo de acceso. Un error deja la cuenta sin posibilidad de autenticarse.

### 5.3 Políticas de acceso condicional

```powershell
Get-MgIdentityConditionalAccessPolicy |
    Select-Object DisplayName, State, CreatedDateTime, ModifiedDateTime

Get-MgIdentityConditionalAccessPolicy -ConditionalAccessPolicyId "<ID>" |
    Format-List DisplayName, State, Conditions, GrantControls
```

`State` puede ser `enabled`, `disabled` o `enabledForReportingButNotEnforced`. Antes de activar una política, revisar el impacto en modo informe y validar las exclusiones.

### 5.4 Dispositivos

```powershell
Get-MgDevice -Filter "displayName eq 'PC-ANA-01'" |
    Select-Object DisplayName, DeviceId, OperatingSystem, TrustType, IsCompliant, IsManaged

Get-MgDeviceManagementManagedDevice -Filter "userPrincipalName eq 'ana.torres@andes.com.pe'" |
    Select-Object DeviceName, OperatingSystem, ComplianceState, LastSyncDateTime, ManagedDeviceOwnerType
```

`IsCompliant` y `ComplianceState` indican si el dispositivo cumple. `LastSyncDateTime` muestra la última comunicación; un equipo apagado o sin Internet no recibe políticas ni reporta estado.

Para acciones remotas se usa la API de Intune con `Invoke-MgGraphRequest`:

```powershell
$Dispositivo = Get-MgDeviceManagementManagedDevice -Filter "deviceName eq 'PC-ANA-01'"

# Sincronizar políticas
Invoke-MgGraphRequest -Method POST `
    -Uri "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices/$($Dispositivo.Id)/sync"

# Retirar el dispositivo (conserva datos personales, quita administración)
Invoke-MgGraphRequest -Method POST `
    -Uri "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices/$($Dispositivo.Id)/retire"
```

La acción `retire` no borra los datos del usuario, pero deja de administrar el equipo. Para un equipo perdido con información sensible se evalúa `wipe`, con aprobación de seguridad y jefatura.

### 5.5 Inicios de sesión y auditoría

```powershell
Get-MgAuditLogSignIn -Filter "userPrincipalName eq 'ana.torres@andes.com.pe'" -Top 20 |
    Select-Object CreatedDateTime, AppDisplayName, IpAddress, Location, Status, ConditionalAccessStatus

Get-MgAuditLogDirectoryAudit -Top 20 |
    Select-Object ActivityDateTime, ActivityDisplayName, InitiatedBy, TargetResources
```

`Status` muestra éxito o fallo; `ConditionalAccessStatus` indica si la política se aplicó. `Location` ayuda a detectar accesos desde países no habituales. Los registros tienen retención limitada según licencia; para investigación se exportan y se preservan.

## 6. Seguridad de cuentas: investigación y contención

### 6.1 Señales de compromiso

- Inicios de sesión desde ubicaciones o IP inusuales.
- Muchos intentos fallidos seguidos de un éxito.
- Reglas de bandeja que mueven o reenvían correo.
- Correos enviados a contactos con enlaces o adjuntos extraños.
- Cambios de métodos MFA no solicitados.
- Alertas de riesgo alto o medio en Identity Protection.
- Sesiones activas en dispositivos desconocidos.

### 6.2 Procedimiento ante una cuenta comprometida

1. Confirmar el incidente con el usuario y el área de seguridad.
2. Bloquear el inicio de sesión si el riesgo es alto.
3. Revocar sesiones y tokens.
4. Restablecer la contraseña por un canal seguro.
5. Revisar y eliminar métodos MFA agregados por el atacante.
6. Revisar reglas de bandeja, reenvíos y delegaciones.
7. Revisar los inicios de sesión y las aplicaciones consentidas.
8. Notificar a los contactos si se enviaron mensajes maliciosos.
9. Preservar evidencia: capturas, registros, IDs de mensajes.
10. Restablecer el acceso con MFA y monitorear.
11. Documentar causa, alcance y acciones.

No se debe simplemente “cambiar la contraseña” y devolver el equipo: si el token o el método MFA quedaron comprometidos, el atacante puede volver a entrar.

### 6.3 Dispositivo perdido o robado

1. Confirmar identidad y propiedad del dispositivo.
2. Localizar el equipo en Intune/Entra ID.
3. Revisar si tiene cifrado y datos corporativos.
4. Bloquear el dispositivo o retirar el acceso.
5. Si hay riesgo de datos, ejecutar wipe con autorización.
6. Revocar sesiones de la cuenta.
7. Registrar el incidente y el número de serie.
8. Emitir un reemplazo y verificar la inscripción.

## 7. Diagnóstico de problemas frecuentes

| Síntoma | Causa probable | Comprobación | Solución |
|---|---|---|---|
| “Necesitas MFA” en bucle | Método no registrado o fallo de notificación | Métodos de autenticación, sign-in logs | Registrar método o restablecer con verificación |
| No recibe notificación | Teléfono sin red, app desactualizada | Prueba de notificación | Reinstalar app, usar TOTP |
| “Dispositivo no compatible” | Política de cumplimiento | Company Portal, `Get-MgDeviceManagementManagedDevice` | Corregir cifrado, antivirus o versión |
| No puede inscribir el equipo | Licencia o autoridad MDM | Licencia, estado de Intune | Asignar licencia y reintentar |
| Acceso bloqueado por ubicación | Política de acceso condicional | Sign-in log, política aplicada | Revisar excepción o viaje |
| Administrador bloqueado | Política sin cuenta de emergencia | Estado de políticas | Usar cuenta break-glass y corregir |
| Equipo no sincroniza | Sin Internet o servicio detenido | `LastSyncDateTime`, servicios | Conectar, reiniciar, sincronizar |
| Aplicación no se instala | Requisito o detección incorrecta | Informe de aplicación | Corregir paquete o detección |
| Usuario no puede cambiar contraseña | SSPR no habilitado o método faltante | Política SSPR, métodos | Habilitar y registrar métodos |
| Alerta de riesgo sin acción | Identity Protection no configurado | Portal de riesgo | Revisar y contener |

## 8. Buenas prácticas

- MFA para todos, sin excepciones permanentes; métodos resistentes a phishing para administradores.
- Roles con mínimo privilegio y activación temporal.
- Cuentas de emergencia documentadas, monitoreadas y probadas.
- Acceso condicional en modo informe antes de activar.
- Dispositivos corporativos inscritos y con cifrado obligatorio.
- Revisión semanal de dispositivos no compatibles y alertas de riesgo.
- Registros de auditoría exportados y conservados según política.
- Simulaciones de phishing y formación, no solo controles técnicos.
- Plan de respuesta a incidentes con roles, contactos y plazos.
- No usar SMS como único método para administradores.

## 9. Errores que debe evitar un profesional

- Desactivar MFA a un usuario para que “entre rápido”.
- Aprobar una notificación de MFA que el usuario no solicitó.
- Crear una política de acceso condicional global sin piloto.
- Excluir a todos los administradores de la política y dejar una sola cuenta.
- Dar Global Administrator a una cuenta de soporte diaria.
- Inscribir equipos sin política de cumplimiento ni cifrado.
- Ejecutar wipe en el dispositivo equivocado.
- Ignorar una alerta de riesgo porque el usuario “dice que fue él”.
- Restablecer MFA sin verificar identidad por el canal oficial.
- Compartir capturas con tokens, contraseñas o datos personales en el ticket.

## 10. Ejemplo práctico guiado

**Caso:** Ana Torres perdió el teléfono y no puede aprobar MFA. Además, su equipo portátil aparece como no compatible.

1. Verificar la identidad de Ana mediante el procedimiento corporativo.
2. Consultar sus métodos con `Get-MgUserAuthenticationMethod`.
3. Eliminar el método del teléfono perdido solo después de confirmar que hay un método alternativo.
4. Emitir una contraseña temporal o un pase de acceso temporal, según el plan.
5. Pedir a Ana que registre Authenticator en el teléfono nuevo y un método de respaldo.
6. Revocar sesiones si hubo riesgo de acceso.
7. Revisar el equipo `PC-ANA-01` en Intune: cifrado, antivirus y versión.
8. Aplicar la corrección (activar BitLocker, actualizar Windows) y sincronizar.
9. Confirmar que el estado cambia a `Compliant` y que el acceso funciona.
10. Documentar métodos retirados, verificaciones y fecha.

**Resultado esperado:** Ana accede con un método nuevo, el método perdido ya no existe, el equipo cumple y no hay sesiones sospechosas. Si el equipo no puede cumplir, se escala a infraestructura o se entrega un reemplazo.

## 11. Preguntas de repaso

1. ¿Qué diferencia hay entre Entra ID y Active Directory?
2. ¿Qué métodos MFA son más resistentes a phishing?
3. ¿Qué evalúa una política de acceso condicional?
4. ¿Para qué sirve el modo “solo informe”?
5. ¿Qué diferencia hay entre retirar y borrar un dispositivo?
6. ¿Qué debe verificarse antes de restablecer los métodos MFA de un usuario?
7. ¿Qué señal indica un posible robo de sesión?
8. ¿Por qué se necesitan cuentas de emergencia?
9. ¿Qué licencia se requiere para acceso condicional e Identity Protection?
10. ¿Qué comando consulta el estado de cumplimiento de un dispositivo?

## 12. Referencias

- [Microsoft Entra ID](https://learn.microsoft.com/entra/identity/) — Documentación oficial. Consultado: 2026-12-11.
- [¿Cómo funciona la autenticación multifactor?](https://learn.microsoft.com/entra/identity/authentication/concept-mfa-howitworks) — Documentación oficial. Consultado: 2026-12-11.
- [Métodos de autenticación de Microsoft Entra](https://learn.microsoft.com/entra/identity/authentication/concept-authentication-methods) — Documentación oficial. Consultado: 2026-12-11.
- [Acceso condicional](https://learn.microsoft.com/entra/identity/conditional-access/overview) — Documentación oficial. Consultado: 2026-12-11.
- [Valores predeterminados de seguridad](https://learn.microsoft.com/entra/fundamentals/security-defaults) — Documentación oficial. Consultado: 2026-12-11.
- [¿Qué es Microsoft Intune?](https://learn.microsoft.com/mem/intune/fundamentals/what-is-intune) — Documentación oficial. Consultado: 2026-12-11.
- [Inscripción de dispositivos Windows en Intune](https://learn.microsoft.com/mem/intune/enrollment/windows-enrollment-methods) — Documentación oficial. Consultado: 2026-12-11.
- [Políticas de cumplimiento de Intune](https://learn.microsoft.com/mem/intune/protect/device-compliance-get-started) — Documentación oficial. Consultado: 2026-12-11.
- [Acciones remotas de Intune](https://learn.microsoft.com/mem/intune/remote-actions/device-management) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Graph PowerShell](https://learn.microsoft.com/powershell/microsoftgraph/overview) — Documentación oficial. Consultado: 2026-12-11.
- [Get-MgUserAuthenticationMethod](https://learn.microsoft.com/powershell/module/microsoft.graph.identity.signins/get-mguserauthenticationmethod) — Documentación oficial. Consultado: 2026-12-11.
- [Get-MgIdentityConditionalAccessPolicy](https://learn.microsoft.com/powershell/module/microsoft.graph.identity.signins/get-mgidentityconditionalaccesspolicy) — Documentación oficial. Consultado: 2026-12-11.
- [Get-MgAuditLogSignIn](https://learn.microsoft.com/powershell/module/microsoft.graph.reports/get-mgauditlogsignin) — Documentación oficial. Consultado: 2026-12-11.
