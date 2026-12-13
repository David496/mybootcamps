# Laboratorio 07 — Implementación de Active Directory en `andes.local`

## 1. Objetivo

Construir un dominio funcional de laboratorio con Windows Server, DNS integrado, unidades organizativas, usuarios, grupos, políticas de contraseñas, GPO, delegación y un cliente Windows unido al dominio. Al finalizar, el estudiante debe poder autenticar un usuario de dominio, aplicar una política y demostrar que el diseño de permisos funciona con pruebas positivas y negativas.

**Duración estimada:** 6 horas.
**Nivel:** intermedio.
**Módulo base:** [Active Directory](README.md).

---

## 2. Escenario empresarial

Andes Soluciones S.A.C. tiene 80 usuarios y necesita centralizar identidades. El dominio será `andes.local`. El servidor `SRV-DC01` (`192.168.10.10`) será el controlador de dominio y DNS. El servidor de archivos `SRV-FS01` (`192.168.10.11`) se unirá al dominio. Una estación `CL01` se usará para validar el inicio de sesión y las GPO.

```mermaid
flowchart TB
  subgraph LAB["Red de laboratorio 192.168.10.0/24"]
    DC["SRV-DC01<br/>AD DS + DNS<br/>192.168.10.10"]
    FS["SRV-FS01<br/>Archivos<br/>192.168.10.11"]
    CL["CL01<br/>Windows 11 Pro<br/>DHCP .100-.200"]
  end
  CL -->|"DNS 53 / Kerberos 88 / LDAP 389"| DC
  CL -->|"SMB 445"| FS
  FS -->|"Autenticación y DNS"| DC
```

---

## 3. Requisitos

| Recurso | Especificación |
|---|---|
| Hipervisor | Hyper-V, VirtualBox o VMware |
| VM DC | Windows Server 2022/2025, 2 vCPU, 3 GB RAM, 60 GB disco |
| VM cliente | Windows 11 Pro, 2 vCPU, 4 GB RAM, 60 GB disco |
| Red | Interna `LAB-NET`, sin exponer a Internet |
| IP del DC | `192.168.10.10/24` estática |
| DNS del DC | `127.0.0.1` o `192.168.10.10` |
| Credenciales | Cuenta administrador local del laboratorio; contraseña única |
| Snapshot | `BASE-LIMPIA` antes de comenzar |

**Herramientas:** PowerShell como administrador, Administrador del servidor, ADUC, DNS Manager, GPMC, RSAT en el cliente.

> No promuevas un servidor que tenga datos importantes ni uses un nombre de dominio real que pertenezca a otra organización. `andes.local` es ficticio y solo para laboratorio.

---

## 4. Procedimiento

### Paso 1 — Preparar la red del servidor

En `SRV-DC01`, abrir PowerShell como administrador:

```powershell
Rename-Computer -NewName "SRV-DC01" -Restart
```

Después del reinicio, configurar IP y DNS:

```powershell
$if = (Get-NetAdapter | Where-Object Status -eq "Up").Name
New-NetIPAddress -InterfaceAlias $if -IPAddress 192.168.10.10 -PrefixLength 24 -DefaultGateway 192.168.10.1
Set-DnsClientServerAddress -InterfaceAlias $if -ServerAddresses 192.168.10.10
Get-NetIPConfiguration
```

**Verificación:** `ping 192.168.10.10` responde y `Get-DnsClientServerAddress` muestra `192.168.10.10`.

Si no hay gateway en la red interna, omite `-DefaultGateway`; no es necesario para el dominio.

### Paso 2 — Instalar el rol AD DS

```powershell
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools
Get-WindowsFeature AD-Domain-Services
```

**Resultado esperado:** el rol aparece instalado y el módulo `ActiveDirectory` está disponible.

### Paso 3 — Promover el bosque `andes.local`

```powershell
$DSRM = Read-Host "Contraseña de DSRM" -AsSecureString
Install-ADDSForest `
  -DomainName "andes.local" `
  -DomainNetbiosName "ANDES" `
  -InstallDns `
  -SafeModeAdministratorPassword $DSRM `
  -Force
```

El servidor reinicia automáticamente. La contraseña de DSRM debe guardarse en el gestor de contraseñas del laboratorio; sin ella no se puede recuperar AD en modo de restauración.

> `-Force` evita la confirmación interactiva. En producción se revisan antes las advertencias y se ejecuta sin `-Force`.

### Paso 4 — Verificar el dominio y DNS

```powershell
Get-ADDomain | Select-Object DNSRoot, NetBIOSName, DomainMode
Get-ADForest | Select-Object Name, ForestMode, GlobalCatalogs
Get-Service NTDS, DNS, Netlogon, KDC | Select-Object Name, Status
dcdiag /test:dns /v
nltest /dsgetdc:andes.local
```

Comprobar la zona DNS:

```powershell
Get-DnsServerZone
Resolve-DnsName andes.local
Resolve-DnsName _ldap._tcp.dc._msdcs.andes.local -Type SRV
```

**Criterio de aceptación:** `dcdiag` no reporta errores críticos y los registros SRV de LDAP y Kerberos existen.

### Paso 5 — Crear la estructura de unidades organizativas

```powershell
$Base  = "DC=andes,DC=local"
$Andes = "OU=Andes,$Base"

New-ADOrganizationalUnit -Name "Andes" -Path $Base -Description "Objetos de Andes Soluciones S.A.C."

foreach ($ou in "Usuarios","Grupos","Equipos","Servidores") {
    New-ADOrganizationalUnit -Name $ou -Path $Andes
}

foreach ($area in "Finanzas","Ventas","TI","Gerencia") {
    New-ADOrganizationalUnit -Name $area -Path "OU=Usuarios,$Andes"
}

Get-ADOrganizationalUnit -Filter * | Select-Object Name, DistinguishedName
```

**Diseño esperado:**

```text
DC=andes,DC=local
└── OU=Andes
    ├── OU=Usuarios
    │   ├── OU=Finanzas
    │   ├── OU=Ventas
    │   ├── OU=TI
    │   └── OU=Gerencia
    ├── OU=Grupos
    ├── OU=Equipos
    └── OU=Servidores
```

No crees usuarios en el contenedor `CN=Users`; usa las OU para poder delegar y aplicar GPO.

### Paso 6 — Crear grupos y usuarios

Crear grupos globales por área y grupos locales de dominio para permisos:

```powershell
$Grupos = "OU=Grupos,$Andes"

$globales = @(
    @{ Nombre="GG-Finanzas"; Desc="Usuarios de Finanzas" },
    @{ Nombre="GG-Ventas";   Desc="Usuarios de Ventas" },
    @{ Nombre="GG-TI";       Desc="Usuarios de TI" },
    @{ Nombre="GG-Gerencia"; Desc="Usuarios de Gerencia" }
)

foreach ($g in $globales) {
    New-ADGroup -Name $g.Nombre -SamAccountName $g.Nombre -GroupScope Global `
      -GroupCategory Security -Path $Grupos -Description $g.Desc
}

$locales = @(
    @{ Nombre="DL-Finanzas-Modificar"; Desc="Modificar carpeta de Finanzas" },
    @{ Nombre="DL-Ventas-Lectura";     Desc="Leer carpeta de Ventas" },
    @{ Nombre="DL-TI-Administrar";     Desc="Administrar recursos de TI" }
)

foreach ($g in $locales) {
    New-ADGroup -Name $g.Nombre -SamAccountName $g.Nombre -GroupScope DomainLocal `
      -GroupCategory Security -Path $Grupos -Description $g.Desc
}
```

Crear tres usuarios de prueba:

```powershell
$Password = Read-Host "Contraseña inicial de usuarios" -AsSecureString
$Usuarios = @(
    @{ Nombre="Ana Torres";   Sam="atorres"; Area="Finanzas" },
    @{ Nombre="Luis Ramos";   Sam="lramos";  Area="Ventas" },
    @{ Nombre="Carla Mendoza";Sam="cmendoza";Area="TI" }
)

foreach ($u in $Usuarios) {
    $partes = $u.Nombre -split " "
    New-ADUser -Name $u.Nombre -GivenName $partes[0] -Surname $partes[-1] `
      -SamAccountName $u.Sam -UserPrincipalName "$($u.Sam)@andes.local" `
      -Path "OU=$($u.Area),OU=Usuarios,$Andes" `
      -AccountPassword $Password -Enabled $true -ChangePasswordAtLogon $true
}
```

Agregar miembros y aplicar el modelo **AGDLP** (cuenta → grupo global → grupo local de dominio → permiso):

```powershell
Add-ADGroupMember -Identity "GG-Finanzas" -Members "atorres"
Add-ADGroupMember -Identity "GG-Ventas"   -Members "lramos"
Add-ADGroupMember -Identity "GG-TI"       -Members "cmendoza"

Add-ADGroupMember -Identity "DL-Finanzas-Modificar" -Members "GG-Finanzas"
Add-ADGroupMember -Identity "DL-Ventas-Lectura"     -Members "GG-Ventas"
Add-ADGroupMember -Identity "DL-TI-Administrar"     -Members "GG-TI"

Get-ADGroupMember "DL-Finanzas-Modificar" | Select-Object Name, objectClass
```

**Verificación:** `atorres` pertenece a `GG-Finanzas`; `GG-Finanzas` pertenece a `DL-Finanzas-Modificar`.

### Paso 7 — Revisar la política de contraseñas

```powershell
Get-ADDefaultDomainPasswordPolicy
```

En laboratorio se puede mantener la política predeterminada. Si se modifica, documentar la justificación y probar el efecto:

```powershell
Set-ADDefaultDomainPasswordPolicy -Identity andes.local `
  -MinPasswordLength 12 -PasswordHistoryCount 24 -MaxPasswordAge 60.00:00:00 `
  -LockoutThreshold 5 -LockoutDuration 00:30:00 -LockoutObservationWindow 00:30:00
```

> Una política más estricta debe acompañarse de comunicación y un proceso de reseteo. No la apliques en producción sin aprobación.

### Paso 8 — Crear y enlazar una GPO

```powershell
$NombreGPO = "GPO-Baseline-Usuarios"
New-GPO -Name $NombreGPO -Comment "Bloqueo de pantalla y políticas base"
New-GPLink -Name $NombreGPO -Target "OU=Usuarios,$Andes" -LinkEnabled Yes

# Protector de pantalla a los 10 minutos
Set-GPRegistryValue -Name $NombreGPO `
  -Key "HKCU\Software\Policies\Microsoft\Windows\Control Panel\Desktop" `
  -ValueName "ScreenSaveTimeOut" -Type String -Value "600"
Set-GPRegistryValue -Name $NombreGPO `
  -Key "HKCU\Software\Policies\Microsoft\Windows\Control Panel\Desktop" `
  -ValueName "ScreenSaveActive" -Type String -Value "1"

Get-GPO -Name $NombreGPO | Select-Object DisplayName, Status, GpoStatus
Get-GPInheritance -Target "OU=Usuarios,$Andes"
```

Para mapear una unidad `F:` solo a Finanzas, usar la consola **Group Policy Management**:

1. Editar `GPO-Baseline-Usuarios`.
2. `User Configuration → Preferences → Windows Settings → Drive Maps`.
3. New → Mapped Drive; Action `Create`, Location `\\SRV-FS01\Finanzas`, Drive Letter `F:`, Label `Finanzas`.
4. Pestaña `Common` → Item-level targeting → New → Security Group → `ANDES\GG-Finanzas`.
5. Aplicar y ejecutar `gpupdate /force` en el cliente.

### Paso 9 — Unir el cliente al dominio

En `CL01`, configurar DNS `192.168.10.10` y unirse:

```powershell
Add-Computer -DomainName "andes.local" -Credential "ANDES\Administrador" `
  -OUPath "OU=Equipos,OU=Andes,DC=andes,DC=local" -Restart
```

También se puede hacer desde `Configuración → Sistema → Información → Dominio o grupo de trabajo`.

Después del reinicio, iniciar sesión con `ANDES\atorres` y verificar:

```powershell
whoami
whoami /groups
gpresult /r /scope:user
gpresult /h C:\Temp\gpresult-atorres.html
klist
nltest /sc_query:andes.local
```

**Resultado esperado:** el usuario inicia sesión con credenciales del dominio, el equipo aparece en `OU=Equipos` y la GPO se aplica.

### Paso 10 — Delegar administración de soporte

En `SRV-DC01`, abrir **Active Directory Users and Computers**:

1. Crear el grupo `GRP-SoporteL1` en `OU=Grupos`.
2. Agregar a los técnicos de soporte.
3. Clic derecho en `OU=Usuarios` → `Delegate Control`.
4. Agregar `GRP-SoporteL1`.
5. Seleccionar tareas personalizadas:
   - `Reset user passwords and force password change at next logon`.
   - `Read all user information`.
   - `Modify the membership of a group` (solo si el proceso lo requiere).
6. Finalizar y probar con una cuenta de soporte.

Verificar permisos:

```powershell
dsacls "OU=Usuarios,OU=Andes,DC=andes,DC=local" | Select-String "GRP-SoporteL1"
```

**Prueba negativa:** la cuenta de soporte no debe poder crear OU ni modificar GPO. Si puede, la delegación es excesiva.

### Paso 11 — Probar bloqueo, reseteo y desbloqueo

```powershell
Lock-ADAccount -Identity "atorres"
Search-ADAccount -LockedOut | Select-Object Name, LockedOut
Unlock-ADAccount -Identity "atorres"

Set-ADAccountPassword -Identity "atorres" -Reset `
  -NewPassword (Read-Host "Nueva contraseña" -AsSecureString)
Set-ADUser -Identity "atorres" -ChangePasswordAtLogon $true
```

Documentar la evidencia y el tiempo de cada operación.

### Paso 12 — Habilitar la papelera de reciclaje de AD

```powershell
Enable-ADOptionalFeature -Identity "Recycle Bin Feature" `
  -Scope ForestOrConfigurationSet -Target "andes.local" -Confirm:$false
Get-ADOptionalFeature -Filter * | Select-Object Name, EnabledScopes
```

Probar con un usuario de prueba: eliminarlo, restaurarlo desde `Active Directory Administrative Center → Deleted Objects` y verificar que conserva grupos y atributos.

### Paso 13 — Respaldo del estado del sistema

```powershell
Install-WindowsFeature Windows-Server-Backup
wbadmin start systemstatebackup -backupTarget:"E:" -quiet
wbadmin get versions
```

Guardar la salida en el informe. Un respaldo sin prueba de restauración no es evidencia suficiente.

---

## 5. Matriz de verificación

| # | Prueba | Comando o acción | Resultado esperado |
|---|---|---|---|
| 1 | Dominio creado | `Get-ADDomain` | `DNSRoot = andes.local` |
| 2 | DNS integrado | `Resolve-DnsName _ldap._tcp.dc._msdcs.andes.local -Type SRV` | Registro SRV presente |
| 3 | OU creadas | `Get-ADOrganizationalUnit -Filter *` | Árbol `Andes/Usuarios/...` |
| 4 | Usuario creado | `Get-ADUser atorres` | Cuenta habilitada |
| 5 | Grupo y membresía | `Get-ADGroupMember DL-Finanzas-Modificar` | Incluye `GG-Finanzas` |
| 6 | Cliente unido | `Get-ADComputer CL01` | Equipo en OU=Equipos |
| 7 | GPO aplicada | `gpresult /r` | `GPO-Baseline-Usuarios` visible |
| 8 | Delegación | Prueba con cuenta de soporte | Puede resetear, no administrar GPO |
| 9 | Kerberos | `klist` | Ticket `krbtgt/ANDES.LOCAL` |
| 10 | Respaldo | `wbadmin get versions` | Versión de system state |
| 11 | Papelera | Restaurar usuario eliminado | Objeto recuperado |

---

## 6. Errores frecuentes y solución

| Síntoma | Causa probable | Solución |
|---|---|---|
| `Install-ADDSForest` falla por DNS | El servidor no tiene IP fija o el DNS apunta a Internet | Configurar IP estática y DNS local antes de promover |
| El cliente no encuentra el dominio | DNS del cliente incorrecto | Configurar `192.168.10.10` como DNS |
| `dcdiag` reporta error de hora | Desfase horario | Sincronizar con `w32tm /resync` y revisar zona horaria |
| La GPO no aparece | Enlace en OU incorrecta, filtrado o equipo en otra OU | `Get-GPInheritance`, `gpresult /r`, mover el equipo |
| El mapeo de unidad no aparece | Item-level targeting o GPP mal configurado | Revisar evento 4016/4098 y el grupo del usuario |
| No se puede unir el equipo | Nombre duplicado o credenciales insuficientes | Renombrar, verificar cuenta con permiso de unión |
| La delegación permite demasiado | Se otorgó Control total | Repetir el asistente con tareas específicas |
| `klist` no muestra ticket | Hora, DNS o autenticación fallida | Revisar `w32tm`, `nltest`, eventos de seguridad |
| La restauración de AD falla | DSRM no documentado o respaldo inválido | Recuperar contraseña DSRM y probar en laboratorio |

---

## 7. Entregables

1. Diagrama del bosque, dominio, OU y relaciones de grupos.
2. Tabla de usuarios, grupos y propósito.
3. Captura o salida de `dcdiag /test:dns /v`, `repadmin /replsummary` y `gpresult /r`.
4. Evidencia de `klist` y `nltest /sc_query:andes.local`.
5. Matriz de delegación con pruebas positivas y negativas.
6. Procedimiento de alta, baja, reseteo y desbloqueo.
7. Resultado de la restauración de un objeto y del respaldo de system state.
8. Informe de incidentes encontrados y cómo se resolvieron.

---

## 8. Limpieza y seguridad

- Apagar las VMs y guardar un snapshot `POST-AD`.
- No dejar el dominio accesible desde la red física.
- Eliminar usuarios y contraseñas de prueba antes de compartir capturas.
- Guardar la contraseña de DSRM en el gestor de contraseñas; no incluirla en el informe.
- No reutilizar este dominio para prácticas de producción.
- Documentar que el laboratorio tiene un solo DC y no representa alta disponibilidad.

---

## 9. Preguntas de consolidación

1. ¿Por qué el DNS del controlador de dominio debe apuntar a sí mismo y no a un DNS público?
2. ¿Qué diferencia hay entre un grupo global y un grupo local de dominio en el modelo AGDLP?
3. ¿Por qué es preferible delegar en una OU y no en la raíz del dominio?
4. ¿Qué evidencia demuestra que una GPO se aplicó correctamente?
5. ¿Qué ocurre con la autenticación si el único DC se apaga y no hay réplica?
6. ¿Por qué la papelera de reciclaje de AD debe habilitarse antes de un borrado accidental?

---

## 10. Referencias

- [Active Directory Domain Services](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/active-directory-domain-services) — Microsoft Learn. Consultado: 2026-12-11.
- [Install-ADDSForest](https://learn.microsoft.com/powershell/module/addsdeployment/install-addsforest) — Microsoft Learn. Consultado: 2026-12-11.
- [Group Policy overview](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/active-directory-domain-servicesmanage/group-policy/group-policy-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [Kerberos authentication](https://learn.microsoft.com/windows-server/security/kerberos/kerberos-authentication-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [Active Directory Recycle Bin](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/get-started/adac/active-directory-recycle-bin) — Microsoft Learn. Consultado: 2026-12-11.
- [Módulo 06 — Windows Server](../06-windows-server/README.md)
- [Módulo 08 — Microsoft 365](../08-microsoft-365/README.md)
- [Módulo 11 — Ciberseguridad](../11-ciberseguridad/README.md)
