# Lección 03 — GPO, delegación, Kerberos y Entra ID

## Introducción y objetivos

Active Directory no solo autentica: también distribuye configuración y permite delegar tareas. Las GPO (Group Policy Objects, objetos de directiva de grupo) aplican ajustes de seguridad, restricciones y preferencias a usuarios y equipos. La delegación permite que soporte restablezca contraseñas sin convertirlo en administrador de dominio. Kerberos y LDAP son los protocolos que hacen posible la autenticación y las consultas. Microsoft Entra ID extiende la identidad hacia la nube.

Esta lección conecta esos componentes con el trabajo diario: mapear una unidad solo para Finanzas, bloquear el Panel de control a un grupo, delegar el reseteo de contraseñas en una OU, diagnosticar un ticket Kerberos vencido y entender qué cambia cuando la empresa adopta Microsoft 365.

Al terminar, el estudiante podrá:

- Explicar el procesamiento de GPO y sus filtros.
- Crear, enlazar, respaldar y verificar GPO con PowerShell.
- Configurar mapeo de unidades con preferencias y filtrado por grupo.
- Aplicar restricciones de seguridad sin afectar a toda la empresa.
- Delegar tareas administrativas en una OU con mínimo privilegio.
- Describir el flujo Kerberos y usar `klist` para diagnosticar.
- Ejecutar consultas LDAP con PowerShell.
- Diferenciar AD DS de Microsoft Entra ID y describir un escenario híbrido.

## 1. Qué es una GPO

Una GPO es un objeto deAD que contiene configuraciones de:

- **Configuración del equipo:** se aplica al arrancar y en intervalos de actualización.
- **Configuración del usuario:** se aplica al iniciar sesión y en intervalos de actualización.

Las GPO se enlazan a sitios, dominios u OU. El orden de procesamiento es **LSDOU**: Local, Site, Domain, Organizational Unit. La última política aplicada gana, salvo que una anterior esté marcada como **Enforced** (forzada). Una OU puede **bloquear la herencia**, pero una GPO forzada en un nivel superior se sigue aplicando.

| Concepto | Función |
|---|---|
| GPO | Contenedor de configuraciones |
| Enlace | Une una GPO a un sitio, dominio u OU |
| Herencia | Las GPO del padre se aplican al hijo |
| Block Inheritance | El hijo ignora las GPO no forzadas del padre |
| Enforced | La GPO se aplica aunque el hijo bloquee la herencia |
| Security Filtering | Solo los principales indicados aplican la GPO |
| WMI Filter | La GPO se aplica si el equipo cumple una consulta WMI |
| Loopback | Aplica configuración de usuario según el equipo |
| Preferences | Configuración no obligatoria, con item-level targeting |

### GPO y preferencias

Las **políticas** se aplican de forma obligatoria y se pueden auditar; las **preferencias** son configuraciones que el usuario puede cambiar y se aplican una vez. El mapeo de unidades se hace tradicionalmente con preferencias (Drive Maps), no con políticas de scripts.

### Filtrado de seguridad

Por defecto, una GPO se aplica a `Authenticated Users`. Si se quita ese grupo y se agrega solo `GG-Finanzas`, hay que conservar el permiso **Read** para `Authenticated Users` o `Domain Computers`; de lo contrario, el equipo no puede leer la GPO y la configuración de usuario no se aplica. Este detalle cambió con la actualización MS16-072 y sigue siendo una causa frecuente de fallos.

## 2. Administrar GPO con PowerShell

### Crear y enlazar

```powershell
New-GPO -Name "GPO-Mapeo-Finanzas" `
    -Comment "Mapea F: a \\SRV-FS01\Finanzas para GG-Finanzas"

New-GPLink -Name "GPO-Mapeo-Finanzas" `
    -Target "OU=Usuarios,OU=Andes,DC=andes,DC=local" `
    -LinkEnabled Yes `
    -Order 1
```

`New-GPO` crea el objeto en el dominio, pero no lo enlaza. `New-GPLink` lo enlaza a la OU indicada. El parámetro `-Order` define la precedencia cuando hay varias GPO en el mismo contenedor: 1 es la de mayor prioridad.

### Consultar

```powershell
Get-GPO -All |
    Select-Object DisplayName, GpoStatus, ModificationTime,
                  UserVersion, ComputerVersion
Get-GPO -Name "GPO-Mapeo-Finanzas"
Get-GPInheritance -Target "OU=Usuarios,OU=Andes,DC=andes,DC=local"
```

`UserVersion` y `ComputerVersion` aumentan cada vez que se modifica la GPO. Si un cliente no ve el cambio, comparar versiones y revisar la replicación de SYSVOL.

### Informe y respaldo

```powershell
Get-GPOReport -Name "GPO-Mapeo-Finanzas" `
    -ReportType Html `
    -Path "C:\Temp\GPO-Mapeo-Finanzas.html"

Backup-GPO -All -Path "D:\GPOBackup"
Get-ChildItem "D:\GPOBackup" | Select-Object Name, LastWriteTime
```

Restaurar:

```powershell
Restore-GPO -Name "GPO-Mapeo-Finanzas" -Path "D:\GPOBackup"
```

El respaldo de GPO no respalda los datos de los usuarios, solo la configuración. Se guarda fuera del servidor y se prueba la restauración en un laboratorio.

### Filtrado de seguridad

```powershell
Set-GPPermissions -Name "GPO-Mapeo-Finanzas" `
    -PermissionLevel GpoApply `
    -TargetName "GG-Finanzas" `
    -TargetType Group

Set-GPPermissions -Name "GPO-Mapeo-Finanzas" `
    -PermissionLevel GpoRead `
    -TargetName "Authenticated Users" `
    -TargetType Group
```

Quitar `GpoApply` a `Authenticated Users` evita que la GPO se aplique a todos. Mantener `GpoRead` permite que el equipo lea la GPO. Verificar:

```powershell
Get-GPPermissions -Name "GPO-Mapeo-Finanzas" -All |
    Format-Table Trustee, Permission, Inherited
```

### Forzar actualización y verificar

```powershell
gpupdate /force
gpresult /r
gpresult /h "C:\Temp\gpresult.html" /f
```

`gpresult /r` muestra las GPO aplicadas al usuario y al equipo. `gpresult /h` genera un informe HTML con detalles, incluidos los filtros y errores. En un equipo remoto:

```powershell
Get-GPResultantSetOfPolicy -Computer "CL01" `
    -User "ANDES\atorres" `
    -ReportType Html `
    -Path "C:\Temp\rsop-cl01.html"
```

## 3. Mapeo de unidades con preferencias

El mapeo de unidades se configura en **Configuración de usuario > Preferencias > Configuración de Windows > Asignaciones de unidades**. No existe un cmdlet nativo de Group Policy para crear el mapeo; se usa GPMC y luego se verifica con PowerShell.

### Procedimiento en GPMC

1. Abrir **Administración de directivas de grupo**.
2. Seleccionar la GPO `GPO-Mapeo-Finanzas` y elegir **Editar**.
3. Ir a **Configuración de usuario > Preferencias > Configuración de Windows > Asignaciones de unidades**.
4. Clic derecho > **Nuevo > Unidad asignada**.
5. Configurar:
   - Acción: **Actualizar**.
   - Ubicación: `\\SRV-FS01\Finanzas`.
   - Letra: `F:`.
   - Etiqueta: `Finanzas`.
   - Reconectar: marcado.
6. Abrir **Destino > Destinatarios** y agregar un destino de tipo **Grupo de seguridad**: `ANDES\GG-Finanzas`.
7. Aceptar y cerrar el editor.

**Actualizar** crea la unidad si no existe y actualiza sus propiedades si existe. **Reemplazar** elimina y vuelve a crear, lo que puede borrar una unidad personal del usuario. **Crear** falla si la unidad ya existe. Para este caso, usar **Actualizar**.

### Verificación

En el cliente, con un usuario de Finanzas:

```powershell
gpupdate /force
gpresult /r
Get-SmbMapping
net use
```

Salida esperada: `F:` apunta a `\\SRV-FS01\Finanzas`. Si no aparece, revisar el evento 4098 en el registro Application, la pertenencia al grupo, el filtrado de seguridad, la accesibilidad del share y si la GPO está enlazada a la OU del usuario.

### Restricciones habituales

| Necesidad | Ruta de la directiva |
|---|---|
| Bloquear Panel de control | Configuración de usuario > Plantillas administrativas > Panel de control > Prohibir acceso al Panel de control y a la configuración de PC |
| Protector de pantalla con contraseña | Configuración de usuario > Plantillas administrativas > Panel de control > Personalización |
| Bloquear unidades extraíbles | Configuración de equipo > Plantillas administrativas > Sistema > Acceso a almacenamiento extraíble |
| Limitar PowerShell | Configuración de equipo > Plantillas administrativas > Componentes de Windows > Windows PowerShell > Activar la ejecución de scripts |
| Bloquear programas | Configuración de equipo > Configuración de Windows > Configuración de seguridad > Directivas de control de aplicaciones |

Aplicar una restricción a toda la empresa porque un área la necesita es un error frecuente. Se crea una GPO específica, se enlaza a la OU correspondiente y se filtra por grupo. Se prueba en un grupo piloto antes de generalizar.

## 4. Delegación administrativa

Delegar es conceder permisos limitados sobre una rama del directorio. No es lo mismo que dar acceso a un recurso de archivos ni que la delegación Kerberos de un servicio.

### Necesidad de Andes

El equipo de soporte N1 debe poder:

- Restablecer contraseñas de usuarios.
- Desbloquear cuentas.
- Leer información de bloqueo.
- Actualizar datos de contacto básicos.

No debe poder:

- Crear administradores de dominio.
- Modificar GPO del dominio.
- Administrar controladores de dominio.
- Cambiar membresías de grupos privilegiados.

### Delegation of Control Wizard

1. Abrir **Usuarios y equipos de Active Directory**.
2. Clic derecho en la OU `Usuarios` > **Delegar control**.
3. Agregar el grupo `GG-Soporte-TI`.
4. Elegir **Crear una tarea personalizada**.
5. Seleccionar las tareas: **Restablecer contraseñas de usuario y forzar cambio**, **Leer información de bloqueo de cuenta**.
6. Finalizar y probar con una cuenta de soporte.

El asistente crea entradas en la ACL de la OU. Verificar:

```powershell
$ou = "OU=Usuarios,OU=Andes,DC=andes,DC=local"
(Get-Acl "AD:\$ou").Access |
    Where-Object IdentityReference -like "*Soporte*" |
    Format-Table IdentityReference, ActiveDirectoryRights,
                 AccessControlType, IsInherited
dsacls $ou
```

`dsacls` muestra la ACL en formato legible. No se debe conceder `GenericAll`, `WriteDacl` o `WriteOwner` a soporte sin una justificación excepcional: esos permisos permiten escalar privilegios.

### Probar la delegación

En una estación, iniciar PowerShell como la cuenta delegada:

```powershell
runas /user:ANDES\soporte01 powershell
```

Dentro:

```powershell
Unlock-ADAccount -Identity atorres
Set-ADAccountPassword -Identity atorres -Reset `
    -NewPassword (Read-Host -AsSecureString "Nueva contraseña")
```

Si funciona, la delegación está bien aplicada. Si falla, revisar la ACL, la pertenencia al grupo, la OU del usuario y si la cuenta tiene un token antiguo.

### Delegación Kerberos: no confundir

La delegación de AD es administrativa (permisos en el directorio). La **delegación Kerberos** permite que un servicio actúe en nombre de un usuario para acceder a otro servicio:

- **Unconstrained:** el servicio puede acceder a cualquier recurso en nombre del usuario. Es peligrosa y debe evitarse.
- **Constrained:** limita los servicios de destino.
- **Resource-Based Constrained Delegation (RBCD):** el recurso autoriza qué servicios pueden delegarle.

Se configura en las propiedades de la cuenta de servicio o equipo, no en el asistente de delegación de OU. Solo se implementa con una aplicación que lo requiera y con revisión de seguridad.

## 5. Autenticación y autorización

**Autenticación** responde "¿quién eres?". **Autorización** responde "¿qué puedes hacer?". AD autentica con Kerberos y autoriza mediante grupos y ACL.

### Flujo Kerberos

```mermaid
sequenceDiagram
  participant U as Usuario
  participant K as KDC (DC)
  participant S as Servidor de archivos
  U->>K: AS-REQ (usuario, hora)
  K-->>U: AS-REP (TGT)
  U->>K: TGS-REQ (TGT + servicio)
  K-->>U: TGS-REP (ticket de servicio)
  U->>S: AP-REQ (ticket de servicio)
  S-->>U: Acceso concedido
```

1. El usuario se autentica contra el KDC y recibe un **TGT** (Ticket Granting Ticket).
2. Al acceder a un servicio, solicita un **ticket de servicio** (TGS) para ese SPN.
3. El cliente presenta el ticket al servidor; el servidor lo valida sin consultar la contraseña del usuario.
4. El ticket tiene vigencia y se renueva mientras la sesión esté activa.

Kerberos depende de:

- Hora sincronizada (máximo 5 minutos de diferencia).
- DNS correcto para localizar el KDC.
- SPN registrado para el servicio.
- Puerto 88 TCP/UDP abierto.
- Cuenta de equipo o servicio con contraseña válida.

### Comandos de diagnóstico

```powershell
klist
klist tgt
klist purge
whoami /user
whoami /groups
whoami /priv
nltest /dsgetdc:andes.local
nltest /sc_verify:andes.local
w32tm /query /status
```

`klist` muestra los tickets en caché. Si el ticket está vencido o corrupto, `klist purge` lo elimina y fuerza una nueva solicitud. `klist tgt` muestra el TGT actual. `whoami /groups` confirma los grupos del token; si falta el grupo, el usuario debe cerrar sesión.

### SPN

Un SPN (Service Principal Name) identifica un servicio para Kerberos. Si hay SPN duplicados, la autenticación puede fallar o usar la cuenta equivocada.

```powershell
setspn -L SRV-FS01
setspn -X
```

`setspn -X` busca duplicados en el bosque. Un SPN duplicado se corrige con `setspn -D` después de identificar la cuenta correcta. No se debe borrar un SPN sin confirmar qué servicio lo usa.

### Eventos útiles

| Evento | Significado |
|---|---|
| 4768 | Se emitió un TGT |
| 4769 | Se solicitó un ticket de servicio |
| 4771 | Error de autenticación Kerberos |
| 4776 | Validación NTLM |
| 4624 | Inicio de sesión correcto |
| 4625 | Inicio de sesión fallido |

## 6. LDAP

LDAP (Lightweight Directory Access Protocol) es el protocolo de consulta y modificación del directorio. AD lo expone en:

| Puerto | Uso |
|---|---|
| 389 | LDAP |
| 636 | LDAPS (TLS) |
| 3268 | Catálogo global |
| 3269 | Catálogo global sobre TLS |

Consultas con PowerShell:

```powershell
Get-ADUser -Filter "Department -eq 'Finanzas'" -Properties Department |
    Select-Object Name, SamAccountName, Department

Get-ADUser -LDAPFilter "(&(objectClass=user)(department=Finanzas))" |
    Select-Object Name, SamAccountName

Get-ADObject -SearchBase "OU=Usuarios,OU=Andes,DC=andes,DC=local" `
    -Filter { objectClass -eq "user" } |
    Select-Object Name, DistinguishedName
```

`-Filter` usa la sintaxis de PowerShell para AD; `-LDAPFilter` usa la sintaxis LDAP nativa. `-LDAPFilter` es útil para consultas complejas y para atributos que el filtro de PowerShell no maneja bien.

Buenas prácticas LDAP:

- Usar LDAPS o StartTLS para credenciales.
- No permitir binds anónimos ni simples sin cifrar.
- Limitar el alcance de las consultas y usar paginación.
- No consultar todos los objetos del dominio sin filtro.
- Auditar las consultas y proteger las cuentas de servicio.

Herramientas gráficas: `ldp.exe`, `ADSI Edit` y **Usuarios y equipos de AD**. `ldp.exe` permite ver el DN, los atributos y el resultado de una búsqueda LDAP; es útil para diagnóstico, no para cambios masivos.

## 7. Microsoft Entra ID

Microsoft Entra ID (antes Azure AD) es el servicio de identidad en la nube de Microsoft. No es un controlador de dominio: no reemplaza AD DS para aplicaciones que requieren LDAP clásico, Kerberos o GPO. Se integra con AD DS en escenarios híbridos.

| Aspecto | AD DS | Microsoft Entra ID |
|---|---|---|
| Ubicación | Servidores locales | Nube de Microsoft |
| Protocolo principal | Kerberos, LDAP | OAuth 2.0, SAML, OpenID Connect |
| Autenticación | DC local | Servicio en la nube |
| Administración | GPO, RSAT | Portal, PowerShell, Intune |
| Límite | Bosque/dominio | Tenant |
| Licenciamiento | Windows Server + CAL | Planes Free/P1/P2 y licencias Microsoft 365 |

### Identidad híbrida

Opciones habituales:

- **Sincronización de hash de contraseña (PHS):** el hash se sincroniza y la autenticación ocurre en Entra.
- **Autenticación pass-through (PTA):** Entra valida contra un agente local.
- **Federación:** Entra redirige la autenticación a AD FS u otro proveedor.

Herramientas: **Microsoft Entra Connect Sync** (completa, permite filtrado y escritura de atributos) y **Entra Cloud Sync** (agente ligero para bosques y escenarios concretos). La sincronización requiere un dominio verificado en el tenant, UPN coherentes y una cuenta de servicio con permisos mínimos.

Buenas prácticas:

- Sincronizar solo las OU necesarias.
- Revisar UPN y dominios verificados antes del primer ciclo.
- Usar staging mode y un piloto.
- Monitorear errores de sincronización.
- Proteger las cuentas de administrador con MFA y PIM.
- Mantener una cuenta de emergencia (break-glass) excluida de controles automáticos.
- No sincronizar cuentas privilegiadas si el diseño no lo requiere.

### Comandos de consulta

Con el módulo Microsoft Graph PowerShell:

```powershell
Connect-MgGraph -Scopes "User.Read.All", "Group.Read.All"
Get-MgUser -UserId "atorres@andes.com.pe" |
    Select-Object DisplayName, UserPrincipalName, AccountEnabled
Get-MgUser -Filter "department eq 'Finanzas'" |
    Select-Object DisplayName, UserPrincipalName
Get-MgGroup -Filter "displayName eq 'GG-Finanzas'" |
    Select-Object DisplayName, Id
```

Requiere consentimiento de administrador y permisos delegados o de aplicación. En producción se usa una identidad administrada o una app registrada con permisos mínimos, no una cuenta personal.

### Estado de unión del dispositivo

```cmd
dsregcmd /status
```

La salida muestra `AzureAdJoined`, `DomainJoined`, `WorkplaceJoined` y `SSO State`. Un equipo híbrido tiene `DomainJoined: YES` y `AzureAdJoined: YES`. Si el dispositivo no aparece en Entra, revisar la configuración de unión híbrida, la sincronización y las licencias.

### Entra Domain Services

Microsoft Entra Domain Services ofrece un dominio administrado en Azure con LDAP, Kerberos y NTLM para aplicaciones heredadas. No entrega acceso de administrador a los controladores de dominio ni reemplaza AD DS on-premises. Es una opción para lift-and-shift de aplicaciones, no un sustituto del dominio corporativo.

## 8. Diagnóstico de GPO, Kerberos y delegación

| Problema | Comprobación | Causa probable | Solución |
|---|---|---|---|
| GPO no aplica | `gpresult /r`, `Get-GPInheritance` | Enlace, filtro, herencia o WMI | Corregir enlace/filtro, `gpupdate /force` |
| GPO de usuario no aplica | `Get-GPPermissions`, evento 4016 | Falta permisos Read al equipo | Devolver Read a Authenticated Users |
| Unidad no aparece | `gpresult`, evento 4098 | Targeting, share o acción incorrecta | Revisar grupo, ruta y acción Update |
| GPO tarda en aplicar | Versiones, SYSVOL, replicación | Replicación o caché | Verificar DC y `gpupdate` |
| Error de Kerberos | `klist`, `w32tm`, `setspn -X` | Hora, SPN o contraseña | Sincronizar, corregir SPN |
| Acceso denegado tras delegar | `Get-Acl`, `dsacls` | Permiso faltante o denegación | Ajustar ACL en la OU correcta |
| Delegado puede demasiado | `dsacls`, revisar GenericAll | Delegación excesiva | Reducir permisos y auditar |
| LDAP falla | Puerto, TLS, bind | Firewall, certificado o credenciales | Probar 389/636 con `Test-NetConnection` |
| Entra no sincroniza | Herramienta de sincronización, UPN | Dominio, licencia o filtro | Revisar conector y piloto |
| Dispositivo no híbrido | `dsregcmd /status` | Configuración o GPO | Revisar unión híbrida y sync |

## 9. Buenas prácticas y seguridad

- Una GPO por propósito, con nombre, comentario y responsable.
- Probar en OU piloto y con un grupo reducido.
- Respadlar antes de modificar y documentar el cambio.
- No editar la Default Domain Policy para todo; usarla solo para políticas de dominio.
- Mantener `Authenticated Users` con Read si se usa security filtering.
- No usar `Enforced` sin necesidad; complica el diagnóstico.
- Delegar en OU, nunca en la raíz del dominio.
- Revisar permisos delegados y grupos privilegiados.
- Sincronizar la hora y mantener limpios los SPN.
- Usar LDAPS para credenciales.
- En Entra, aplicar MFA, Conditional Access y PIM; revisar licencias y sincronización.
- Auditar cambios de GPO, cuentas y grupos.

## 10. Errores que debe evitar un profesional

1. Enlazar una GPO al dominio cuando solo debía afectar a una OU.
2. Quitar `Authenticated Users` y romper la lectura de la GPO.
3. Usar `Replace` para mapear unidades y borrar asignaciones personales.
4. Aplicar restricciones globales por un caso departamental.
5. Delegar control total en la raíz del dominio.
6. Confundir delegación administrativa con delegación Kerberos.
7. Ignorar la hora al diagnosticar Kerberos.
8. Borrar un SPN sin saber qué servicio lo usa.
9. Usar LDAP simple sin TLS.
10. Sincronizar todos los usuarios a Entra sin piloto ni revisión de UPN.

## 11. Ejemplo práctico guiado

**Objetivo:** mapear `F:` a Finanzas, restringir el Panel de control al grupo de Finanzas, delegar reseteo de contraseñas a soporte y verificar Kerberos.

```powershell
# 1. Crear y enlazar la GPO de mapeo
New-GPO -Name "GPO-Mapeo-Finanzas" `
    -Comment "Unidad F: para GG-Finanzas"
New-GPLink -Name "GPO-Mapeo-Finanzas" `
    -Target "OU=Usuarios,OU=Andes,DC=andes,DC=local" `
    -LinkEnabled Yes

# 2. Filtrar a Finanzas conservando lectura
Set-GPPermissions -Name "GPO-Mapeo-Finanzas" `
    -PermissionLevel GpoApply -TargetName "GG-Finanzas" -TargetType Group
Set-GPPermissions -Name "GPO-Mapeo-Finanzas" `
    -PermissionLevel GpoRead -TargetName "Authenticated Users" -TargetType Group

# 3. Crear GPO de restricción
New-GPO -Name "GPO-Restriccion-Finanzas" `
    -Comment "Bloquea Panel de control para Finanzas"
New-GPLink -Name "GPO-Restriccion-Finanzas" `
    -Target "OU=Usuarios,OU=Andes,DC=andes,DC=local" `
    -LinkEnabled Yes
Set-GPPermissions -Name "GPO-Restriccion-Finanzas" `
    -PermissionLevel GpoApply -TargetName "GG-Finanzas" -TargetType Group
Set-GPPermissions -Name "GPO-Restriccion-Finanzas" `
    -PermissionLevel GpoRead -TargetName "Authenticated Users" -TargetType Group
```

En GPMC, editar `GPO-Mapeo-Finanzas` y crear la unidad `F:` con acción **Actualizar**, ruta `\\SRV-FS01\Finanzas`, reconexión y destino `GG-Finanzas`. En `GPO-Restriccion-Finanzas`, activar **Prohibir acceso al Panel de control y a la configuración de PC** en Configuración de usuario.

Delegar en la OU `Usuarios` al grupo `GG-Soporte-TI` las tareas **Restablecer contraseñas** y **Leer información de bloqueo**.

Verificar en el cliente:

```powershell
gpupdate /force
gpresult /r
gpresult /h C:\Temp\gpresult.html /f
Get-SmbMapping
klist
klist tgt
```

**Resultado esperado:** `gpresult` muestra ambas GPO aplicadas al usuario `atorres`; `F:` apunta a `\\SRV-FS01\Finanzas`; el Panel de control está bloqueado; `klist` muestra un TGT de `krbtgt/ANDES.LOCAL`; la cuenta de soporte puede desbloquear y resetear sin ser Domain Admin.

**Verificación de la delegación:** ejecutar `runas /user:ANDES\soporte01 powershell` y probar `Unlock-ADAccount -Identity atorres`. Si falla, revisar `Get-Acl` de la OU y el token del grupo.

## 12. Preguntas de repaso

1. ¿Cuál es el orden de procesamiento de GPO y qué lo altera?
2. ¿Qué diferencia hay entre bloquear la herencia y marcar una GPO como forzada?
3. ¿Por qué debe conservarse el permiso Read para Authenticated Users?
4. ¿Qué diferencia hay entre una política y una preferencia?
5. ¿Cómo se filtra una GPO a un grupo sin afectar a toda la OU?
6. ¿Qué tareas se delegan habitualmente a soporte N1?
7. ¿Por qué no se debe delegar control total en la raíz del dominio?
8. ¿Qué es un TGT y qué comando permite verlo?
9. ¿Qué ocurre si hay un SPN duplicado?
10. ¿Qué diferencia hay entre AD DS y Microsoft Entra ID?

## 13. Referencias

- [Group Policy overview](https://learn.microsoft.com/es-es/previous-versions/windows/it-pro/windows-server-2012-r2-and-2012/hh831791(v=ws.11)) — Documentación oficial. Consultado: 2026-12-11.
- [New-GPO](https://learn.microsoft.com/es-es/powershell/module/grouppolicy/new-gpo) — Documentación oficial. Consultado: 2026-12-11.
- [New-GPLink](https://learn.microsoft.com/es-es/powershell/module/grouppolicy/new-gplink) — Documentación oficial. Consultado: 2026-12-11.
- [Set-GPPermissions](https://learn.microsoft.com/es-es/powershell/module/grouppolicy/set-gppermissions) — Documentación oficial. Consultado: 2026-12-11.
- [Group Policy Preferences](https://learn.microsoft.com/es-es/previous-versions/windows/it-pro/windows-server-2012-r2-and-2012/dn581922(v=ws.11)) — Documentación oficial. Consultado: 2026-12-11.
- [Delegation of Control Wizard](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/delegation-control-wizard) — Documentación oficial. Consultado: 2026-12-11.
- [Kerberos authentication overview](https://learn.microsoft.com/es-es/windows-server/security/kerberos/kerberos-authentication-overview) — Documentación oficial. Consultado: 2026-12-11.
- [klist](https://learn.microsoft.com/es-es/windows-server/administration/windows-commands/klist) — Documentación oficial. Consultado: 2026-12-11.
- [LDAP signing and channel binding](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/ldap-signing) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Entra ID overview](https://learn.microsoft.com/es-es/entra/fundamentals/whatis) — Documentación oficial. Consultado: 2026-12-11.
- [Hybrid identity](https://learn.microsoft.com/es-es/entra/identity/hybrid/connect/whatis-hybrid-identity) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Graph PowerShell](https://learn.microsoft.com/es-es/powershell/microsoftgraph/overview) — Documentación oficial. Consultado: 2026-12-11.
