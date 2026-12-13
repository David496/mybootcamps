# Lección 02 — Usuarios, grupos, OU y ciclo de vida

## Introducción y objetivos

Los objetos de Active Directory no son un fin en sí mismos: representan personas, equipos y permisos. Una cuenta mal creada genera accesos indebidos; una baja mal ejecutada deja una puerta abierta; un grupo mal diseñado obliga a asignar permisos usuario por usuario y vuelve imposible auditar quién puede ver qué.

Esta lección explica cómo se modelan usuarios, grupos, equipos y unidades organizativas en `andes.local`, cómo se aplica el modelo AGDLP, cómo se ejecuta el ciclo de vida de una cuenta y cómo se resuelven los incidentes diarios de soporte: contraseña olvidada, cuenta bloqueada, usuario que cambió de área y empleado que sale de la empresa.

Al terminar, el estudiante podrá:

- Diseñar una estructura de OU para Andes Soluciones.
- Crear usuarios con atributos completos y nombres coherentes.
- Distinguir grupos de seguridad y distribución, y sus alcances.
- Aplicar el modelo AGDLP para permisos de recursos.
- Crear y administrar grupos con PowerShell.
- Unir equipos al dominio y ubicarlos en la OU correcta.
- Ejecutar altas, cambios y bajas con evidencia documental.
- Restablecer contraseñas, desbloquear cuentas y diagnosticar fallos de inicio de sesión.
- Configurar políticas de contraseñas y bloqueo adecuadas.

## 1. Objetos, atributos y nombres

Un objeto de AD tiene una clase y un conjunto de atributos. Para un usuario, los más importantes son:

| Atributo | Ejemplo | Uso |
|---|---|---|
| `cn` | Ana Torres | Nombre común en el directorio |
| `sAMAccountName` | `atorres` | Inicio de sesión heredado, máximo 20 caracteres |
| `userPrincipalName` | `atorres@andes.local` | Inicio de sesión moderno |
| `distinguishedName` | `CN=Ana Torres,OU=Finanzas,...` | Ruta única del objeto |
| `objectSid` | `S-1-5-21-...` | Identificador de seguridad inmutable |
| `mail` | `atorres@andes.com.pe` | Correo |
| `department` | Finanzas | Área |
| `manager` | DN del jefe | Jerarquía |
| `userAccountControl` | 512 / 514 | Estado de la cuenta |

El `sAMAccountName` debe ser único en el dominio y no debe cambiarse después de crear la cuenta sin un análisis de impacto: scripts, perfiles, correo y permisos pueden depender de él. El UPN puede cambiar si se agrega un sufijo alternativo, pero también afecta el inicio de sesión.

### Convención de nombres para Andes

| Elemento | Convención | Ejemplo |
|---|---|---|
| Usuario | Primera letra del nombre + apellido | `atorres`, `jlopez` |
| Colisión | Agregar número o inicial | `atorres2`, `jatorres` |
| Grupo global | `GG-<Área>` | `GG-Finanzas` |
| Grupo local de dominio | `DL-<Recurso>-<Permiso>` | `DL-Finanzas-Modificar` |
| Grupo de soporte | `GG-Soporte-<Nivel>` | `GG-Soporte-TI` |
| Equipo | `CL<NN>-<Área>` | `CL01-FIN` |
| Servidor | `SRV-<Función><NN>` | `SRV-DC01`, `SRV-FS01` |

La convención se documenta y se aplica desde el primer usuario. Cambiar nombres después es costoso y confunde la auditoría.

## 2. Diseño de unidades organizativas

```mermaid
flowchart TB
  D["DC=andes,DC=local"] --> A["OU=Andes"]
  A --> U["OU=Usuarios"]
  U --> F["OU=Finanzas"]
  U --> V["OU=Ventas"]
  U --> T["OU=TI"]
  U --> DI["OU=Direccion"]
  A --> G["OU=Grupos"]
  A --> E["OU=Equipos"]
  A --> S["OU=Servidores"]
  A --> B["OU=Bajas"]
```

Criterios de diseño:

1. Una OU por función administrativa, no por capricho organizacional.
2. Los usuarios se separan por área para delegar y aplicar GPO.
3. Los grupos se concentran en una OU propia, con permisos delegados solo a soporte autorizado.
4. Los equipos y servidores se separan porque reciben políticas distintas.
5. Las bajas se mueven a una OU de retención, no se eliminan de inmediato.
6. La estructura no debe ser demasiado profunda: tres o cuatro niveles son suficientes.

Crear la estructura:

```powershell
New-ADOrganizationalUnit -Name "Andes" `
    -Path "DC=andes,DC=local" `
    -ProtectedFromAccidentalDeletion $true

$root = "OU=Andes,DC=andes,DC=local"
foreach ($ou in "Usuarios", "Grupos", "Equipos", "Servidores", "Bajas") {
    New-ADOrganizationalUnit -Name $ou -Path $root `
        -ProtectedFromAccidentalDeletion $true
}
foreach ($dept in "Finanzas", "Ventas", "TI", "Direccion") {
    New-ADOrganizationalUnit -Name $dept `
        -Path "OU=Usuarios,$root" `
        -ProtectedFromAccidentalDeletion $true
}
Get-ADOrganizationalUnit -Filter * |
    Select-Object Name, DistinguishedName
```

`-ProtectedFromAccidentalDeletion $true` impide borrar la OU por accidente. Para eliminarla hay que quitar la protección de forma explícita, lo que obliga a una decisión consciente.

## 3. Usuarios

### Crear un usuario

```powershell
$pw = Read-Host -AsSecureString "Contraseña inicial para Ana Torres"
New-ADUser `
    -Name "Ana Torres" `
    -GivenName "Ana" `
    -Surname "Torres" `
    -DisplayName "Ana Torres" `
    -SamAccountName "atorres" `
    -UserPrincipalName "atorres@andes.local" `
    -Path "OU=Finanzas,OU=Usuarios,OU=Andes,DC=andes,DC=local" `
    -AccountPassword $pw `
    -Enabled $true `
    -ChangePasswordAtLogon $true `
    -Department "Finanzas" `
    -Title "Analista de Finanzas" `
    -Company "Andes Soluciones S.A.C." `
    -Office "Lima"
```

`-ChangePasswordAtLogon $true` obliga a cambiar la contraseña en el primer inicio. La contraseña inicial se entrega por un canal seguro, nunca por correo sin cifrar ni en un ticket visible.

Verificar:

```powershell
Get-ADUser -Identity atorres -Properties Enabled, Department, Title,
    PasswordLastSet, LastLogonDate, LockedOut |
    Format-List Name, SamAccountName, UserPrincipalName, Enabled,
                Department, Title, PasswordLastSet, LastLogonDate, LockedOut
```

### Crear varios usuarios desde CSV

Preparar `C:\Temp\usuarios.csv`:

```csv
Name,GivenName,Surname,SamAccountName,Department,OU
Ana Torres,Ana,Torres,atorres,Finanzas,OU=Finanzas,OU=Usuarios,OU=Andes,DC=andes,DC=local
Jorge Lopez,Jorge,Lopez,jlopez,Ventas,OU=Ventas,OU=Usuarios,OU=Andes,DC=andes,DC=local
Maria Salas,Maria,Salas,msalas,TI,OU=TI,OU=Usuarios,OU=Andes,DC=andes,DC=local
```

El CSV no debe contener contraseñas. Crear las cuentas deshabilitadas y asignar la contraseña después:

```powershell
$usuarios = Import-Csv "C:\Temp\usuarios.csv"
foreach ($u in $usuarios) {
    try {
        New-ADUser -Name $u.Name `
            -GivenName $u.GivenName `
            -Surname $u.Surname `
            -SamAccountName $u.SamAccountName `
            -UserPrincipalName "$($u.SamAccountName)@andes.local" `
            -Department $u.Department `
            -Path $u.OU `
            -Enabled $false `
            -ErrorAction Stop
        Write-Host "Creado: $($u.SamAccountName)"
    }
    catch {
        Write-Warning "No se creó $($u.SamAccountName): $($_.Exception.Message)"
    }
}
```

Después, para cada cuenta:

```powershell
$pw = Read-Host -AsSecureString "Contraseña inicial para atorres"
Set-ADAccountPassword -Identity atorres -Reset -NewPassword $pw
Enable-ADAccount -Identity atorres
Set-ADUser -Identity atorres -ChangePasswordAtLogon $true
```

Este patrón permite revisar el CSV antes de habilitar cuentas y evita contraseñas en texto plano.

### Modificar atributos

```powershell
Set-ADUser -Identity atorres `
    -Department "Ventas" `
    -Title "Ejecutiva de Ventas" `
    -Manager (Get-ADUser jlopez).DistinguishedName
```

`Set-ADUser -Clear` elimina un atributo:

```powershell
Set-ADUser -Identity atorres -Clear Description
```

### Habilitar, deshabilitar y expirar

```powershell
Disable-ADAccount -Identity atorres
Enable-ADAccount -Identity atorres
Set-ADAccountExpiration -Identity atorres -DateTime "2026-12-31"
Clear-ADAccountExpiration -Identity atorres
```

Una cuenta deshabilitada conserva sus grupos y datos, pero no puede iniciar sesión. Es la acción correcta para una baja temporal o una investigación, antes de decidir si se elimina.

## 4. Grupos

### Seguridad y distribución

| Tipo | Uso | Puede asignar permisos |
|---|---|---|
| Seguridad | Control de acceso a recursos | Sí |
| Distribución | Listas de correo | No |

Un grupo de distribución no se puede usar en una ACL de NTFS. Si un grupo debe recibir permisos y también recibir correo, se crea como seguridad y se usa como lista de distribución si la plataforma lo permite, o se mantienen dos grupos separados.

### Alcances

| Alcance | Miembros | Uso típico |
|---|---|---|
| Global (G) | Cuentas y grupos globales del mismo dominio | Agrupar usuarios por función |
| Universal (U) | Cuentas y grupos de cualquier dominio del bosque | Roles que cruzan dominios |
| Local de dominio (DL) | Cuentas y grupos de cualquier dominio del bosque | Asignar permisos a recursos |

Reglas prácticas:

- **Global** para "quién es" (Finanzas, Ventas, TI).
- **Universal** cuando el grupo debe incluir usuarios de varios dominios y usarse en todo el bosque.
- **Local de dominio** para "qué puede hacer en este recurso".
- **Distribución** solo para correo.

### Modelo AGDLP

AGDLP significa:

```text
Accounts → Global groups → Domain Local groups → Permissions
```

1. Las cuentas se agregan a grupos globales por función.
2. Los grupos globales se agregan a grupos locales de dominio por recurso y permiso.
3. Los permisos se asignan a los grupos locales de dominio.

Ejemplo para Finanzas:

```text
atorres, jlopez  →  GG-Finanzas  →  DL-Finanzas-Modificar  →  Modificar en \\SRV-FS01\Finanzas
```

Ventaja: si Ana cambia de área, se la quita de `GG-Finanzas` y se la agrega a `GG-Ventas`; no se toca la ACL del recurso. Si se crea una nueva carpeta de Finanzas, se concede permiso a `DL-Finanzas-Modificar`, no a cada usuario.

### Crear grupos

```powershell
$groupsPath = "OU=Grupos,OU=Andes,DC=andes,DC=local"

New-ADGroup -Name "GG-Finanzas" -SamAccountName "GG-Finanzas" `
    -GroupScope Global -GroupCategory Security `
    -Path $groupsPath -Description "Usuarios del área de Finanzas"

New-ADGroup -Name "GG-Ventas" -SamAccountName "GG-Ventas" `
    -GroupScope Global -GroupCategory Security `
    -Path $groupsPath -Description "Usuarios del área de Ventas"

New-ADGroup -Name "GG-TI" -SamAccountName "GG-TI" `
    -GroupScope Global -GroupCategory Security `
    -Path $groupsPath -Description "Usuarios de TI"

New-ADGroup -Name "GG-Soporte-TI" -SamAccountName "GG-Soporte-TI" `
    -GroupScope Global -GroupCategory Security `
    -Path $groupsPath -Description "Equipo de soporte técnico"

New-ADGroup -Name "DL-Finanzas-Modificar" -SamAccountName "DL-Finanzas-Modificar" `
    -GroupScope DomainLocal -GroupCategory Security `
    -Path $groupsPath -Description "Permiso de modificación en Finanzas"

New-ADGroup -Name "DL-Ventas-Modificar" -SamAccountName "DL-Ventas-Modificar" `
    -GroupScope DomainLocal -GroupCategory Security `
    -Path $groupsPath -Description "Permiso de modificación en Ventas"

New-ADGroup -Name "DL-TI-Modificar" -SamAccountName "DL-TI-Modificar" `
    -GroupScope DomainLocal -GroupCategory Security `
    -Path $groupsPath -Description "Permiso de modificación en TI"

New-ADGroup -Name "DL-Publico-Lectura" -SamAccountName "DL-Publico-Lectura" `
    -GroupScope DomainLocal -GroupCategory Security `
    -Path $groupsPath -Description "Lectura del recurso Público"
```

### Agregar miembros

```powershell
Add-ADGroupMember -Identity "GG-Finanzas" -Members atorres
Add-ADGroupMember -Identity "GG-Ventas" -Members jlopez
Add-ADGroupMember -Identity "GG-TI" -Members msalas
Add-ADGroupMember -Identity "GG-Soporte-TI" -Members msalas

Add-ADGroupMember -Identity "DL-Finanzas-Modificar" -Members "GG-Finanzas"
Add-ADGroupMember -Identity "DL-Ventas-Modificar" -Members "GG-Ventas"
Add-ADGroupMember -Identity "DL-TI-Modificar" -Members "GG-TI"
Add-ADGroupMember -Identity "DL-Publico-Lectura" -Members "Domain Users"
```

Verificar:

```powershell
Get-ADGroup -Identity "GG-Finanzas" -Properties Members |
    Select-Object Name, GroupScope, GroupCategory, Members
Get-ADGroupMember -Identity "GG-Finanzas" |
    Select-Object Name, SamAccountName, objectClass
Get-ADPrincipalGroupMembership -Identity atorres |
    Select-Object Name, GroupScope, GroupCategory
```

### Grupos privilegiados

| Grupo | Riesgo | Control |
|---|---|---|
| Domain Admins | Control total del dominio | Mínima membresía, cuentas dedicadas, MFA |
| Enterprise Admins | Control total del bosque | Solo tareas de bosque, revisión estricta |
| Schema Admins | Cambios de esquema | Uso temporal y aprobación formal |
| Administrators | Administración local de DC y servidores | Revisar por servidor |
| Account Operators | Gestión de cuentas no privilegiadas | Delegación limitada, no usar para privilegiados |
| Backup Operators | Copia y restauración de archivos | Alto riesgo de lectura de datos |
| DnsAdmins | Administración de DNS | Riesgo de ejecución de código; restringir |
| Protected Users | Protección de cuentas sensibles | No apto para cuentas de servicio |

La pertenencia a estos grupos se revisa mensualmente y se documenta. Un usuario no debe tener dos cuentas con privilegios distintos en el mismo inicio de sesión; el modelo de niveles administrativos separa la cuenta de usuario de la cuenta de administración.

## 5. Equipos y unión al dominio

### Crear una cuenta de equipo

```powershell
New-ADComputer -Name "CL01" -SamAccountName "CL01$" `
    -Path "OU=Equipos,OU=Andes,DC=andes,DC=local" `
    -Description "Estación de Finanzas" `
    -Enabled $true
```

El signo `$` final es parte del nombre de la cuenta de equipo. No se debe omitir al crear objetos manualmente.

### Unir un equipo

En el equipo cliente, con una cuenta autorizada:

```powershell
$cred = Get-Credential "ANDES\administrador"
Add-Computer -DomainName "andes.local" `
    -Credential $cred `
    -OUPath "OU=Equipos,OU=Andes,DC=andes,DC=local" `
    -NewName "CL01" `
    -Restart
```

Verificar después del reinicio:

```powershell
Get-CimInstance Win32_ComputerSystem | Select-Object Name, Domain, PartOfDomain
Test-ComputerSecureChannel -Verbose
nltest /dsgetdc:andes.local
```

`Test-ComputerSecureChannel` devuelve `True` si la cuenta de equipo y la contraseña de máquina son válidas. Si falla, el equipo puede seguir funcionando con credenciales en caché hasta que el usuario necesite un recurso que requiera autenticación.

### Reparar el canal seguro

```powershell
$cred = Get-Credential "ANDES\administrador"
Test-ComputerSecureChannel -Repair -Credential $cred
Reset-ComputerMachinePassword -Server "SRV-DC01" -Credential $cred
```

La reparación restablece la contraseña de la cuenta de equipo. Si el objeto de equipo fue eliminado de AD, hay que volver a unir el equipo; la reparación no recrea el objeto.

### Redireccionar el contenedor predeterminado

Por defecto, los equipos unidos se crean en `CN=Computers`. Para que los nuevos equipos caigan en una OU:

```powershell
redircmp "OU=Equipos,OU=Andes,DC=andes,DC=local"
```

El cambio aplica a equipos nuevos, no mueve los existentes. Se ejecuta en el DC y se documenta. De forma similar, `redirusr` cambia el contenedor predeterminado de usuarios creados por herramientas heredadas, pero no de los creados con `New-ADUser -Path`.

### Unión sin conectividad: djoin

Para imágenes o equipos que se preparan sin red, se puede provisionar la unión:

```cmd
djoin /provision /domain andes.local /machine CL01 /savefile C:\Temp\CL01.txt
djoin /requestODJ /loadfile C:\Temp\CL01.txt /windowspath C:\Windows /localos
```

El archivo de provisión contiene secretos de la cuenta de equipo. Se protege y se elimina después de usarlo. La unión offline no reemplaza la verificación del canal seguro.

## 6. Ciclo de vida de la cuenta

### Alta

1. Ticket aprobado por jefatura y Recursos Humanos.
2. Verificar identidad y área del nuevo usuario.
3. Definir `sAMAccountName`, UPN y OU según convención.
4. Crear la cuenta con contraseña temporal y cambio obligatorio.
5. Agregar a grupos globales por función.
6. Asignar licencia, correo, equipo y accesos aprobados.
7. Entregar credenciales por canal seguro.
8. Documentar fecha, responsable y ticket.

```powershell
$pw = Read-Host -AsSecureString "Contraseña temporal"
New-ADUser -Name "Rosa Quispe" -GivenName "Rosa" -Surname "Quispe" `
    -SamAccountName "rquispe" -UserPrincipalName "rquispe@andes.local" `
    -Path "OU=Direccion,OU=Usuarios,OU=Andes,DC=andes,DC=local" `
    -AccountPassword $pw -Enabled $true -ChangePasswordAtLogon $true `
    -Department "Direccion" -Title "Gerente General"
Add-ADGroupMember -Identity "GG-Direccion" -Members rquispe
```

### Cambio o traslado

1. Confirmar el cambio con Recursos Humanos y jefatura.
2. Actualizar departamento, puesto y jefe.
3. Mover el objeto a la OU del nuevo área.
4. Quitar grupos del área anterior y agregar los nuevos.
5. Revisar accesos a carpetas, aplicaciones y correo.
6. Revocar accesos que ya no correspondan.
7. Documentar el cambio.

```powershell
Set-ADUser -Identity atorres -Department "Ventas" -Title "Ejecutiva de Ventas"
Move-ADObject -Identity (Get-ADUser atorres).DistinguishedName `
    -TargetPath "OU=Ventas,OU=Usuarios,OU=Andes,DC=andes,DC=local"
Remove-ADGroupMember -Identity "GG-Finanzas" -Members atorres -Confirm:$false
Add-ADGroupMember -Identity "GG-Ventas" -Members atorres
```

El cambio de OU no cambia los permisos por sí solo. Los permisos provienen de los grupos y de las ACL de los recursos. Mover la cuenta sin ajustar grupos deja accesos residuales.

### Baja

1. Confirmar la baja y la fecha efectiva.
2. Deshabilitar la cuenta de inmediato.
3. Restablecer la contraseña y revocar sesiones o tokens.
4. Quitar grupos, conservando el mínimo necesario para retención.
5. Mover la cuenta a `OU=Bajas`.
6. Registrar la fecha y el motivo en la descripción.
7. Transferir datos, correo y archivos al responsable.
8. Recuperar equipos, móviles y credenciales físicas.
9. Eliminar la cuenta después del período de retención.

```powershell
Disable-ADAccount -Identity atorres
Set-ADUser -Identity atorres `
    -Description "Baja 2026-12-11 - Ticket TI-1042" `
    -EmailAddress $null
Move-ADObject -Identity (Get-ADUser atorres).DistinguishedName `
    -TargetPath "OU=Bajas,OU=Andes,DC=andes,DC=local"
Get-ADPrincipalGroupMembership -Identity atorres |
    Where-Object Name -ne "Domain Users" |
    ForEach-Object {
        Remove-ADGroupMember -Identity $_.DistinguishedName `
            -Members atorres -Confirm:$false
    }
```

`Remove-ADUser` se ejecuta solo después de la retención y con autorización. Si se elimina por error, la papelera de reciclaje de AD permite restaurar el objeto si estaba habilitada.

```powershell
Get-ADObject -Filter { SamAccountName -eq "atorres" } -IncludeDeletedObjects
Restore-ADObject -Identity "<GUID del objeto eliminado>"
```

## 7. Contraseñas, bloqueo y desbloqueo

### Restablecer una contraseña

```powershell
$newPassword = Read-Host -AsSecureString "Nueva contraseña para atorres"
Set-ADAccountPassword -Identity atorres -Reset -NewPassword $newPassword
Set-ADUser -Identity atorres -ChangePasswordAtLogon $true
Unlock-ADAccount -Identity atorres
```

`-Reset` permite al administrador establecer una contraseña sin conocer la anterior. Es una operación sensible: se verifica la identidad del solicitante, se registra el ticket y no se comunica la contraseña por canales inseguros.

### Desbloquear una cuenta

```powershell
Search-ADAccount -LockedOut -UsersOnly |
    Select-Object Name, SamAccountName, LockedOut
Unlock-ADAccount -Identity atorres
```

Para encontrar el origen del bloqueo, revisar el evento **4740** en los DC, comenzando por el PDC Emulator:

```powershell
Get-ADDomain | Select-Object PDCEmulator
Get-WinEvent -FilterHashtable @{
    LogName = "Security"; Id = 4740
} -MaxEvents 20 |
    Format-Table TimeCreated, Id, Message -Wrap
```

Causas frecuentes: contraseña antigua en un móvil, unidad de red mapeada, servicio, tarea programada, aplicación de correo o usuario que sigue escribiendo la contraseña anterior. Desbloquear sin corregir la causa produce un nuevo bloqueo en minutos.

### Consultar estado

```powershell
Get-ADUser -Identity atorres -Properties Enabled, LockedOut, PasswordExpired,
    PasswordLastSet, LastBadPasswordAttempt, LastLogonDate |
    Format-List Name, Enabled, LockedOut, PasswordExpired,
                PasswordLastSet, LastBadPasswordAttempt, LastLogonDate
```

`LastLogonDate` es una aproximación replicada; `LastLogon` exacto vive en cada DC y no se replica. Para auditorías precisas se consulta cada DC o se usa una herramienta de inventario.

### Política de contraseñas del dominio

```powershell
Get-ADDefaultDomainPasswordPolicy
Set-ADDefaultDomainPasswordPolicy -Identity "andes.local" `
    -MinPasswordLength 12 `
    -ComplexityEnabled $true `
    -ReversibleEncryptionEnabled $false `
    -PasswordHistoryCount 24 `
    -MaxPasswordAge "90.00:00:00" `
    -MinPasswordAge "1.00:00:00" `
    -LockoutThreshold 5 `
    -LockoutDuration "00:30:00" `
    -LockoutObservationWindow "00:30:00"
```

La política de contraseñas de dominio se aplica a las cuentas de dominio cuando está vinculada a la raíz del dominio. Si se configura en una GPO vinculada a una OU, afecta a las cuentas locales de los equipos de esa OU, no a los usuarios del dominio. Este es uno de los errores más comunes en soporte.

### Políticas específicas (PSO)

Para administradores se usa una política más estricta:

```powershell
New-ADFineGrainedPasswordPolicy -Name "PSO-Administradores" `
    -Precedence 10 `
    -MinPasswordLength 16 `
    -ComplexityEnabled $true `
    -PasswordHistoryCount 24 `
    -MaxPasswordAge "60.00:00:00" `
    -MinPasswordAge "1.00:00:00" `
    -LockoutThreshold 5 `
    -LockoutDuration "00:30:00" `
    -LockoutObservationWindow "00:30:00" `
    -ReversibleEncryptionEnabled $false

Add-ADFineGrainedPasswordPolicySubject -Identity "PSO-Administradores" `
    -Subjects "GG-Administradores-TI"
```

Verificar la política resultante de un usuario:

```powershell
Get-ADUserResultantPasswordPolicy -Identity atorres
Get-ADFineGrainedPasswordPolicy -Filter *
```

Si un usuario coincide con varias PSO, gana la de menor valor de precedencia. Las PSO se aplican a usuarios o grupos de seguridad, no a OU.

### Cuentas de servicio

Las cuentas de servicio no deben usar `PasswordNeverExpires` sin control. Se prefieren gMSA (group Managed Service Account), que administran la contraseña automáticamente y no requieren intervención humana. Si se usa una cuenta de usuario como servicio, se documenta, se limita a los permisos mínimos y se rota la contraseña con un procedimiento que no rompa el servicio.

## 8. Auditoría de cuentas y grupos

| Evento | Significado |
|---|---|
| 4720 | Se creó una cuenta de usuario |
| 4722 | Se habilitó una cuenta |
| 4723 | El usuario cambió su contraseña |
| 4724 | Se restableció una contraseña |
| 4725 | Se deshabilitó una cuenta |
| 4726 | Se eliminó una cuenta |
| 4728/4732/4756 | Se agregó un miembro a un grupo |
| 4740 | Cuenta bloqueada |
| 4767 | Cuenta desbloqueada |
| 4624/4625 | Inicio de sesión correcto/fallido |

```powershell
Get-WinEvent -FilterHashtable @{
    LogName = "Security"; Id = 4720, 4724, 4726, 4740
} -MaxEvents 50 |
    Format-Table TimeCreated, Id, Message -Wrap
```

La auditoría debe complementarse con revisión periódica. Un evento que nadie lee no protege nada.

## 9. Diagnóstico de problemas

| Síntoma | Comprobación | Causa probable | Solución |
|---|---|---|---|
| No puede iniciar sesión | `Get-ADUser`, `Search-ADAccount -LockedOut` | Bloqueo, baja, contraseña vencida | Desbloquear, habilitar o restablecer |
| "La contraseña no cumple los requisitos" | `Get-ADDefaultDomainPasswordPolicy` | Longitud, complejidad o historial | Explicar requisitos y elegir otra |
| No puede cambiar contraseña | `PasswordLastSet`, política | `MinPasswordAge` o cuenta deshabilitada | Esperar o corregir política |
| No aparece el grupo nuevo | `Get-ADPrincipalGroupMembership`, `whoami /groups` | Token de sesión antiguo | Cerrar sesión y volver a entrar |
| No encuentra la cuenta | `Get-ADUser -Filter`, `-Server` | Typo, DC diferente o cuenta eliminada | Buscar en todos los DC |
| El equipo no se une | DNS, hora, credenciales, nombre duplicado | Requisito incumplido | Corregir y reintentar |
| Canal seguro roto | `Test-ComputerSecureChannel` | Contraseña de equipo o objeto eliminado | Reparar o reunir |
| Grupo no da acceso | `Get-ADGroupMember`, ACL, token | Miembro, alcance o permiso mal aplicado | Revisar grupo y recurso |
| Baja con accesos activos | Grupos, sesiones, servicios | Deshabilitar no revoca tokens | Deshabilitar, resetear y revocar sesiones |
| PSO no aplica | `Get-ADUserResultantPasswordPolicy` | Usuario no en el grupo o precedencia | Corregir asignación |

## 10. Buenas prácticas y seguridad

- Crear cuentas con identidad verificada y ticket aprobado.
- Usar convenciones de nombre y OU documentadas.
- Asignar permisos a grupos, nunca a usuarios.
- Aplicar AGDLP y revisar los grupos locales de dominio.
- Deshabilitar antes de eliminar; usar OU de bajas y retención.
- Restablecer contraseñas solo después de verificar identidad.
- No enviar contraseñas por correo sin cifrar ni por mensajería informal.
- Revisar membresías privilegiadas y cuentas inactivas.
- Usar gMSA para servicios y LAPS para administradores locales.
- Auditar altas, bajas, cambios de grupo y bloqueos.
- Documentar cada cambio con ticket, fecha y responsable.

## 11. Errores que debe evitar un profesional

1. Crear usuarios en el contenedor `Users` por rapidez.
2. Asignar permisos directamente a una persona.
3. Usar grupos de distribución para permisos de archivos.
4. Poner usuarios de un dominio en un grupo global de otro dominio sin analizar el alcance.
5. Eliminar una cuenta el mismo día de la baja.
6. Desbloquear sin buscar la causa del bloqueo.
7. Restablecer una contraseña sin verificar la identidad del solicitante.
8. Configurar la política de contraseñas en una OU y esperar que afecte al dominio.
9. Dejar cuentas de servicio con contraseña que nunca expira y sin documentación.
10. Mover un usuario de área sin quitar los grupos anteriores.

## 12. Ejemplo práctico guiado

**Objetivo:** crear la estructura de OU, tres usuarios, grupos AGDLP y un equipo, y ejecutar un reseteo y una baja controlada.

```powershell
# 1. OU
$root = "OU=Andes,DC=andes,DC=local"
New-ADOrganizationalUnit -Name "Andes" -Path "DC=andes,DC=local" `
    -ProtectedFromAccidentalDeletion $true
foreach ($ou in "Usuarios", "Grupos", "Equipos", "Servidores", "Bajas") {
    New-ADOrganizationalUnit -Name $ou -Path $root `
        -ProtectedFromAccidentalDeletion $true
}
foreach ($dept in "Finanzas", "Ventas", "TI", "Direccion") {
    New-ADOrganizationalUnit -Name $dept -Path "OU=Usuarios,$root" `
        -ProtectedFromAccidentalDeletion $true
}

# 2. Grupos
$gp = "OU=Grupos,$root"
New-ADGroup -Name "GG-Finanzas" -GroupScope Global -GroupCategory Security -Path $gp
New-ADGroup -Name "GG-Ventas" -GroupScope Global -GroupCategory Security -Path $gp
New-ADGroup -Name "GG-TI" -GroupScope Global -GroupCategory Security -Path $gp
New-ADGroup -Name "GG-Soporte-TI" -GroupScope Global -GroupCategory Security -Path $gp
New-ADGroup -Name "DL-Finanzas-Modificar" -GroupScope DomainLocal -GroupCategory Security -Path $gp

# 3. Usuarios
$pw = Read-Host -AsSecureString "Contraseña temporal"
New-ADUser -Name "Ana Torres" -SamAccountName "atorres" `
    -UserPrincipalName "atorres@andes.local" `
    -Path "OU=Finanzas,OU=Usuarios,$root" `
    -AccountPassword $pw -Enabled $true -ChangePasswordAtLogon $true
New-ADUser -Name "Jorge Lopez" -SamAccountName "jlopez" `
    -UserPrincipalName "jlopez@andes.local" `
    -Path "OU=Ventas,OU=Usuarios,$root" `
    -AccountPassword $pw -Enabled $true -ChangePasswordAtLogon $true
New-ADUser -Name "Maria Salas" -SamAccountName "msalas" `
    -UserPrincipalName "msalas@andes.local" `
    -Path "OU=TI,OU=Usuarios,$root" `
    -AccountPassword $pw -Enabled $true -ChangePasswordAtLogon $true

# 4. Membresías AGDLP
Add-ADGroupMember -Identity "GG-Finanzas" -Members atorres
Add-ADGroupMember -Identity "GG-Ventas" -Members jlopez
Add-ADGroupMember -Identity "GG-TI" -Members msalas
Add-ADGroupMember -Identity "DL-Finanzas-Modificar" -Members "GG-Finanzas"

# 5. Equipo
New-ADComputer -Name "CL01" -SamAccountName "CL01$" `
    -Path "OU=Equipos,$root" -Description "Estación de Finanzas"

# 6. Reseteo y baja
$new = Read-Host -AsSecureString "Nueva contraseña para atorres"
Set-ADAccountPassword -Identity atorres -Reset -NewPassword $new
Unlock-ADAccount -Identity atorres
Disable-ADAccount -Identity jlopez
Move-ADObject -Identity (Get-ADUser jlopez).DistinguishedName `
    -TargetPath "OU=Bajas,$root"

# 7. Verificación
Get-ADUser -Filter * -SearchBase "OU=Usuarios,$root" |
    Select-Object Name, SamAccountName, Enabled
Get-ADGroupMember -Identity "GG-Finanzas"
Get-ADPrincipalGroupMembership -Identity atorres | Select-Object Name
```

**Resultado esperado:** tres usuarios en sus OU, grupos globales y local de dominio, Ana en Finanzas, Jorge en Ventas y luego en Bajas, y CL01 en Equipos. La cuenta de Jorge queda deshabilitada y no puede iniciar sesión.

## 13. Preguntas de repaso

1. ¿Qué diferencia hay entre `sAMAccountName`, UPN y DN?
2. ¿Por qué se crean OU propias en lugar de usar el contenedor `Users`?
3. ¿Qué diferencia hay entre grupo de seguridad y de distribución?
4. ¿Cuándo se usa un grupo global, uno universal y uno local de dominio?
5. Explique el modelo AGDLP con un ejemplo.
6. ¿Qué ocurre si se agrega un usuario a un grupo y no cierra sesión?
7. ¿Por qué no se debe eliminar una cuenta el mismo día de la baja?
8. ¿Dónde se busca el origen de un bloqueo de cuenta?
9. ¿Por qué una política de contraseñas aplicada a una OU no afecta a los usuarios del dominio?
10. ¿Qué diferencia hay entre deshabilitar una cuenta y eliminarla?

## 14. Referencias

- [New-ADUser](https://learn.microsoft.com/es-es/powershell/module/activedirectory/new-aduser) — Documentación oficial. Consultado: 2026-12-11.
- [New-ADGroup](https://learn.microsoft.com/es-es/powershell/module/activedirectory/new-adgroup) — Documentación oficial. Consultado: 2026-12-11.
- [Add-ADGroupMember](https://learn.microsoft.com/es-es/powershell/module/activedirectory/add-adgroupmember) — Documentación oficial. Consultado: 2026-12-11.
- [New-ADOrganizationalUnit](https://learn.microsoft.com/es-es/powershell/module/activedirectory/new-adorganizationalunit) — Documentación oficial. Consultado: 2026-12-11.
- [Set-ADAccountPassword](https://learn.microsoft.com/es-es/powershell/module/activedirectory/set-adaccountpassword) — Documentación oficial. Consultado: 2026-12-11.
- [Unlock-ADAccount](https://learn.microsoft.com/es-es/powershell/module/activedirectory/unlock-adaccount) — Documentación oficial. Consultado: 2026-12-11.
- [Active Directory security groups](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/understand-security-groups) - Documentación oficial. Consultado: 2026-12-11.
- [Fine-grained password policies](https://learn.microsoft.com/es-es/windows-server/identity/ad-ds/get-started/adac/advanced-ad-ds-management-using-active-directory-administrative-center--level-200-) — Documentación oficial. Consultado: 2026-12-11.
- [Add-Computer](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.management/add-computer) — Documentación oficial. Consultado: 2026-12-11.
- [Reset-ComputerMachinePassword](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.management/reset-computermachinepassword) — Documentación oficial. Consultado: 2026-12-11.
