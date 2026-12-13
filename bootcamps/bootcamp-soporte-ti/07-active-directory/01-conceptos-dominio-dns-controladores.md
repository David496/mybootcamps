# Lección 01 — Conceptos de dominio, DNS y controladores de dominio

## Introducción y objetivos

Active Directory Domain Services (AD DS) es el servicio de directorio de Microsoft. Almacena objetos —usuarios, equipos, grupos, unidades organizativas— y proporciona autenticación y autorización centralizadas para una red Windows. Sin AD, cada servidor y cada equipo administran sus propias cuentas; con AD, una sola identidad permite acceder a los recursos según los permisos concedidos.

Esta lección explica la estructura lógica y física de Active Directory, el papel del DNS, la instalación de un bosque y la verificación de un controlador de dominio. El resultado es el dominio **andes.local**, con **SRV-DC01** en `192.168.10.10` como primer controlador.

Al terminar, el estudiante podrá:

- Describir objetos, atributos, esquema y jerarquía de AD.
- Distinguir bosque, árbol, dominio, OU y sitio.
- Explicar el papel del controlador de dominio, el catálogo global y los roles FSMO.
- Instalar AD DS y promover un servidor a controlador de dominio.
- Configurar y verificar DNS integrado en AD.
- Comprobar replicación, servicios y salud del dominio.
- Diagnosticar los fallos de promoción, DNS y localización de DC más comunes.

## 1. Qué es Active Directory

Active Directory es una base de datos jerárquica y distribuida. Cada elemento es un **objeto** con un conjunto de **atributos**. Un usuario tiene atributos como nombre, cuenta, correo, departamento y contraseña; un equipo tiene nombre, sistema operativo y cuenta de equipo; un grupo tiene miembros y alcance.

El **esquema** define qué clases de objetos existen y qué atributos puede tener cada clase. El esquema se replica en todo el bosque y solo se modifica con planificación, normalmente mediante una actualización de producto o una extensión de aplicación certificada. Modificar el esquema sin control es una operación de alto riesgo.

AD cumple cuatro funciones principales:

1. **Almacén de identidades:** usuarios, equipos, grupos y servicios.
2. **Autenticación:** comprueba quién es el usuario, por defecto con Kerberos.
3. **Autorización:** determina a qué recursos puede acceder según grupos y ACL.
4. **Administración centralizada:** aplica políticas, delega tareas y distribuye configuración.

El **Global Catalog** (GC, catálogo global) es una copia parcial de todos los objetos del bosque. Contiene los atributos necesarios para búsquedas y la pertenencia a grupos universales. Un DC que es servidor de catálogo global escucha en el puerto 3268 (LDAP) y 3269 (LDAPS).

## 2. Estructura lógica

```mermaid
flowchart TB
  F["Bosque andes.local<br/>Límite de seguridad"] --> D1["Dominio andes.local"]
  F --> D2["Dominio sede.andes.local<br/>(opcional)"]
  D1 --> OU1["OU=Andes"]
  OU1 --> OU2["OU=Usuarios"]
  OU2 --> OU3["OU=Finanzas"]
  OU2 --> OU4["OU=Ventas"]
  OU1 --> OU5["OU=Grupos"]
  OU1 --> OU6["OU=Equipos"]
  OU1 --> OU7["OU=Servidores"]
```

### Bosque

El **bosque** es el límite de seguridad de AD. Todos los dominios del bosque comparten esquema, configuración y catálogo global, y confían entre sí de forma transitiva. Un administrador de dominio de un dominio no es automáticamente administrador de otro, pero los administradores de empresa del bosque sí tienen control sobre todos.

### Dominio

El **dominio** es una partición de la base de datos y un límite administrativo. Tiene un nombre DNS (`andes.local`), un nombre NetBIOS (`ANDES`) y un identificador de seguridad (SID). Los controladores de dominio de un dominio replican entre sí la partición del dominio.

### Árbol

Un **árbol** es un conjunto de dominios con un espacio de nombres contiguo. Si Andes tuviera `andes.local` y `sede.andes.local`, ambos formarían un árbol dentro del mismo bosque. Si adquiriera otra empresa con un nombre distinto, podría crear otro árbol o mantener un bosque separado con una confianza.

### Unidad organizativa

La **OU** (Organizational Unit, unidad organizativa) es un contenedor que se usa para:

- Organizar objetos por área, función o ubicación.
- Delegar administración sobre una rama del directorio.
- Enlazar GPO.
- Aplicar un modelo de permisos coherente.

Una OU no es un grupo de seguridad. No se usa para conceder permisos a recursos; para eso se usan grupos. Tampoco es una frontera de seguridad: un administrador de dominio puede administrar cualquier OU.

Los contenedores predeterminados `Users` y `Computers` no son OU. Se recomienda crear OU propias y ubicar allí usuarios y equipos, porque los contenedores integrados tienen menos granularidad para delegación y GPO.

### Nombres distinguidos

Cada objeto tiene un **DN** (Distinguished Name), por ejemplo:

```text
CN=Ana Torres,OU=Finanzas,OU=Usuarios,OU=Andes,DC=andes,DC=local
```

Se lee de derecha a izquierda: dominio `andes.local`, OU `Andes`, OU `Usuarios`, OU `Finanzas`, objeto `Ana Torres`. El `CN` es el nombre común; el `sAMAccountName` es la cuenta clásica (`atorres`); el `UPN` es el nombre de inicio de sesión con formato de correo (`atorres@andes.local`).

### Confianzas

Las confianzas permiten a los usuarios de un dominio o bosque acceder a recursos de otro. Las confianzas entre dominios de un mismo bosque son automáticas y transitivas. Las confianzas externas, de bosque o con organizaciones se diseñan con seguridad y se documentan. En este módulo no se crean confianzas.

## 3. Estructura física

### Controlador de dominio

Un **DC** (Domain Controller, controlador de dominio) es un servidor que:

- Ejecuta el servicio `NTDS` y mantiene una copia de la base de datos de AD.
- Autentica usuarios y equipos.
- Responde consultas LDAP.
- Replica cambios con otros DC.
- Comparte `SYSVOL` y `NETLOGON` para políticas y scripts.
- Registra registros DNS de servicio.

Un DC debe tener IP estática, DNS correcto, hora sincronizada y acceso restringido. No se recomienda instalar otros roles pesados (servidor de archivos, Exchange, aplicaciones) en un DC: aumentan la superficie de ataque y complican el mantenimiento.

### Sitios

Un **sitio** representa una ubicación física con buena conectividad, por ejemplo la sede de Lima y la sede secundaria. Los sitios controlan la replicación entre redes y ayudan a los clientes a encontrar el DC más cercano. Se definen subredes y se asocian a sitios en **Active Directory Sites and Services**.

### Replicación

AD usa replicación multipropósito: cualquier DC puede aceptar cambios y propagarlos. El **KCC** (Knowledge Consistency Checker) genera la topología de replicación.

- **Intrasitio:** entre DC de un mismo sitio; notificación rápida, tráfico sin comprimir.
- **Intersitio:** entre sitios; por defecto cada 180 minutos, comprimido, configurable con un mínimo de 15 minutos.
- **Urgente:** cambios sensibles como contraseñas se notifican al PDC Emulator de inmediato para evitar autenticaciones con datos obsoletos.

Un solo DC no replica con nadie, pero sigue siendo un punto único de fallo. En producción se despliegan al menos dos DC y se monitorea la replicación.

### Roles FSMO

Hay cinco roles de operaciones maestras:

| Rol | Ámbito | Función |
|---|---|---|
| Schema Master | Bosque | Controla cambios de esquema |
| Domain Naming Master | Bosque | Controla altas y bajas de dominios |
| RID Master | Dominio | Asigna bloques de RID para crear SID |
| PDC Emulator | Dominio | Referencia de contraseñas, hora y bloqueos |
| Infrastructure Master | Dominio | Resuelve referencias entre dominios |

Los roles FSMO se consultan con:

```powershell
netdom query fsmo
Get-ADDomain | Select-Object PDCEmulator, RIDMaster, InfrastructureMaster
Get-ADForest | Select-Object SchemaMaster, DomainNamingMaster
```

Transferir un rol es una operación planificada. **Arrebatar** (seize) un rol solo se hace cuando el titular anterior no volverá a estar en línea; si vuelve, puede causar inconsistencias. La recuperación de FSMO se documenta y se prueba.

## 4. DNS integrado en Active Directory

AD no funciona sin DNS. Los clientes localizan servicios mediante registros **SRV** publicados por Netlogon. Si DNS falla, el dominio puede estar sano pero los usuarios no encuentran el DC.

### Zonas

En una instalación típica, `Install-ADDSForest -InstallDns` crea:

- Zona directa `andes.local`, integrada en AD y con actualizaciones dinámicas seguras.
- Zona `_msdcs.andes.local`, para registros de localización de DC.
- Registros SRV como `_ldap._tcp.dc._msdcs.andes.local` y `_kerberos._tcp.dc._msdcs.andes.local`.
- Registros de host del DC y, si existe zona inversa, registros PTR.

```powershell
Get-DnsServerZone
Get-DnsServerResourceRecord -ZoneName "andes.local" |
    Where-Object RecordType -in "A","SRV","CNAME" |
    Select-Object -First 20 HostName, RecordType
Resolve-DnsName "_ldap._tcp.dc._msdcs.andes.local" -Type SRV
Resolve-DnsName "_kerberos._tcp.dc._msdcs.andes.local" -Type SRV
```

Salida esperada de `Resolve-DnsName`:

```text
Name                                     Type TTL Section NameTarget
----                                     ---- --- ------- ----------
_ldap._tcp.dc._msdcs.andes.local         SRV  600 Answer  SRV 0 100 389 srv-dc01.andes.local
```

### DNS del controlador

El cliente DNS del DC debe apuntar a su propia IP o a otro DC, nunca a un DNS público. En un DC único:

```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" `
    -ServerAddresses "192.168.10.10"
Get-DnsClientServerAddress -InterfaceAlias "Ethernet"
```

Los reenviadores (forwarders) se configuran en el servidor DNS para resolver nombres de Internet:

```powershell
Get-DnsServerForwarder
Add-DnsServerForwarder -IPAddress "192.168.10.1"
```

Un reenviador no es lo mismo que el DNS del cliente. El DC consulta a su propia zona y, si no encuentra el nombre, reenvía la consulta al servidor configurado. Si no hay salida a Internet, no se configura reenviador o se usa el DNS corporativo correspondiente.

### Zona inversa

Una zona inversa permite resolver direcciones IP a nombres y registrar PTR. Es útil para diagnóstico y para algunos sistemas de auditoría.

```powershell
Add-DnsServerPrimaryZone -NetworkId "192.168.10.0/24" `
    -ReplicationScope "Domain"
ipconfig /registerdns
```

La zona `10.168.192.in-addr.arpa` se replica en AD. Verificar con:

```powershell
Get-DnsServerZone
Resolve-DnsName "192.168.10.10"
```

### Limpieza de registros obsoletos

Los registros dinámicos pueden quedar obsoletos cuando un equipo se retira sin desregistrarse. La limpieza (scavenging) elimina registros antiguos, pero debe configurarse con intervalos mayores que el ciclo de vida de los equipos. No se activa a ciegas en un dominio nuevo.

## 5. Requisitos para promover un DC

| Requisito | Detalle |
|---|---|
| IP estática | `192.168.10.10/24`, gateway `192.168.10.1` |
| DNS | Apunta a sí mismo o a un DC existente |
| Nombre | `SRV-DC01`, definido antes de promover |
| Hora | Zona UTC-5 y sincronización operativa |
| Sistema | Windows Server 2022/2025, actualizado |
| Espacio | Suficiente para `NTDS`, logs y `SYSVOL` |
| Credenciales | Administrador local; en bosque nuevo, la cuenta local |
| DSRM | Contraseña robusta y guardada en el gestor de secretos |
| Nombre de dominio | `andes.local` para el laboratorio |
| Conectividad | Sin dependencia de Internet para el bosque |

**Nota sobre el nombre:** `.local` es aceptable en un laboratorio aislado, pero no es recomendable para producción. Los dominios productivos usan un nombre de dominio registrado o un subdominio delegado, por ejemplo `corp.andes.com.pe`, para evitar conflictos con mDNS y facilitar la integración con Entra ID y certificados públicos.

## 6. Instalar AD DS y crear el bosque

### Instalar el rol

```powershell
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools
Get-WindowsFeature -Name AD-Domain-Services
```

### Validar el entorno

```powershell
$dsrm = Read-Host -AsSecureString "Contraseña de DSRM"
Test-ADDSForestInstallation `
    -DomainName "andes.local" `
    -DomainNetbiosName "ANDES" `
    -InstallDns `
    -SafeModeAdministratorPassword $dsrm
```

`Test-ADDSForestInstallation` revisa requisitos y muestra advertencias antes de crear el bosque. No reemplaza la revisión de IP, DNS, nombre y respaldo.

### Crear el bosque

```powershell
Install-ADDSForest `
    -DomainName "andes.local" `
    -DomainNetbiosName "ANDES" `
    -InstallDns `
    -SafeModeAdministratorPassword $dsrm `
    -Force
```

Parámetros importantes:

| Parámetro | Función |
|---|---|
| `-DomainName` | Nombre DNS del dominio raíz |
| `-DomainNetbiosName` | Nombre NetBIOS, máximo 15 caracteres |
| `-InstallDns` | Instala y configura DNS integrado |
| `-SafeModeAdministratorPassword` | Contraseña de DSRM |
| `-DatabasePath` | Ruta de `ntds.dit` (opcional) |
| `-LogPath` | Ruta de logs de AD (opcional) |
| `-SysvolPath` | Ruta de `SYSVOL` (opcional) |
| `-Force` | Evita la confirmación interactiva; usar con criterio |

El comando promueve el servidor, crea la base de datos, configura DNS, crea `SYSVOL` y reinicia. Después del reinicio, el inicio de sesión es `ANDES\Administrador`.

**Errores habituales:** DNS apuntando a un servidor externo, nombre de equipo distinto al previsto, contraseña de DSRM demasiado simple, conectividad intermitente o un dominio con el mismo nombre ya existente en la red. No se debe reintentar a ciegas: revisar los logs de promoción en `C:\Windows\Debug\dcpromo.log` y el registro de eventos.

## 7. Agregar un controlador de dominio adicional

Un segundo DC proporciona redundancia. Requisitos:

- DNS del nuevo servidor apuntando al DC existente.
- Conectividad a AD y a `SYSVOL`.
- Credenciales de administrador de dominio.
- Nombre e IP definidos y documentados.
- Sitio correcto si hay varias ubicaciones.

```powershell
$cred = Get-Credential "ANDES\Administrador"
$dsrm = Read-Host -AsSecureString "Contraseña de DSRM del nuevo DC"
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools
Install-ADDSDomainController `
    -DomainName "andes.local" `
    -Credential $cred `
    -InstallDns `
    -SiteName "Default-First-Site-Name" `
    -SafeModeAdministratorPassword $dsrm
```

`-SiteName` debe coincidir con un sitio existente. En una sede nueva se crea primero el sitio y la subred en AD Sites and Services, y luego se promueve el DC. Un RODC (Read-Only Domain Controller) se usa en ubicaciones con poca seguridad física; no almacena contraseñas por defecto y no puede tener roles FSMO.

## 8. Verificación del dominio

Después del reinicio:

```powershell
Get-ADDomain
Get-ADForest
Get-ADDomainController -Filter * |
    Select-Object Name, IPv4Address, Site, IsGlobalCatalog, OperationMasterRoles
Get-Service NTDS, DNS, Netlogon, KDC, W32Time |
    Select-Object Name, Status, StartType
```

Salida esperada (resumida):

```text
DNSRoot       : andes.local
NetBIOSName   : ANDES
DomainMode    : Windows2016Domain
PDCEmulator   : SRV-DC01.andes.local
RIDMaster     : SRV-DC01.andes.local
InfrastructureMaster : SRV-DC01.andes.local
```

Comprobar servicios:

- `NTDS`: base de datos de Active Directory.
- `DNS`: resolución de nombres.
- `Netlogon`: registro de servicios y autenticación.
- `KDC`: Centro de distribución de claves Kerberos.
- `W32Time`: sincronización horaria.

### Herramientas de diagnóstico

```powershell
dcdiag /v
dcdiag /test:dns /v
repadmin /replsummary
repadmin /showrepl
nltest /dsgetdc:andes.local /force
w32tm /query /status
```

`dcdiag /v` ejecuta pruebas de conectividad, DNS, roles, servicios y replicación. `repadmin /replsummary` resume el estado de replicación. Con un solo DC, la replicación está sana por definición, pero las pruebas de DNS y servicios siguen siendo necesarias.

### Registros DNS de servicio

```powershell
Resolve-DnsName "_ldap._tcp.dc._msdcs.andes.local" -Type SRV
Resolve-DnsName "_kerberos._tcp.dc._msdcs.andes.local" -Type SRV
Resolve-DnsName "_gc._tcp.andes.local" -Type SRV
```

Si no aparecen, revisar el servicio Netlogon, la zona `_msdcs`, las actualizaciones dinámicas y la IP del DC. Forzar el registro:

```powershell
Restart-Service Netlogon
nltest /dsregdns
ipconfig /registerdns
```

## 9. Hora y Kerberos

Kerberos tolera un desfase máximo de 5 minutos. Si la hora del DC y del cliente difiere más, la autenticación falla aunque la contraseña sea correcta.

```powershell
w32tm /query /status
w32tm /query /configuration
w32tm /resync
```

En un dominio, el PDC Emulator es la referencia horaria. Los demás DC y los equipos miembros sincronizan con la jerarquía de dominio. El PDC puede sincronizarse con una fuente externa confiable o con el reloj del hipervisor, según el entorno. No se configura un servidor de archivos como fuente de hora independiente.

## 10. Diagnóstico de problemas

| Problema | Comprobación | Causa probable | Solución |
|---|---|---|---|
| La promoción falla | `dcpromo.log`, eventos | DNS, credenciales, nombre o contraseña DSRM | Corregir requisito y reintentar |
| El cliente no encuentra el DC | `nltest /dsgetdc:andes.local`, `Resolve-DnsName` | DNS incorrecto o SRV ausente | Corregir DNS, reiniciar Netlogon, registrar |
| `dcdiag` falla en DNS | `dcdiag /test:dns /v` | Zona o reenviador mal configurado | Revisar zona y forwarders |
| No se puede iniciar sesión | Hora, cuenta, DC disponible | Desfase, cuenta bloqueada o DC caído | Verificar hora y estado del DC |
| Netlogon no inicia | Dependencias, DNS, SYSVOL | Base de datos o DNS inconsistente | Revisar eventos y `dcdiag` |
| SYSVOL no compartido | `net share`, eventos DFSR | Replicación o promoción incompleta | Revisar DFSR y `dcdiag` |
| FSMO no responde | `netdom query fsmo` | DC titular apagado | Transferir o recuperar con plan |
| La replicación falla | `repadmin /showrepl` | RPC, firewall, DNS o DC apagado | Corregir red y reintentar |
| El equipo no se une | `Test-ComputerSecureChannel` | DNS, credenciales u OU | Corregir y reintentar |

## 11. Buenas prácticas y seguridad

- Usar al menos dos DC en producción, con DNS en ambos.
- Mantener los DC dedicados; no instalar servidores de archivos ni aplicaciones de usuario.
- Configurar DNS del DC hacia sí mismo o hacia otro DC, nunca hacia Internet.
- Reenviar consultas externas desde el servicio DNS, no desde el cliente.
- Documentar y proteger la contraseña de DSRM.
- Habilitar la papelera de reciclaje de AD antes de una baja accidental.
- Respaldar el estado del sistema y probar la restauración en un entorno aislado.
- Supervisar replicación, servicios, espacio de `NTDS`, `SYSVOL` y registros DNS.
- Restringir el acceso físico y lógico a los DC; son objetivos de alto valor.
- Aplicar parches con ventana de cambio y plan de reversión.
- No usar el dominio `.local` en producción si se integrará con servicios públicos.

### Papelera de reciclaje de AD

```powershell
Get-ADOptionalFeature -Filter "Name -eq 'Recycle Bin Feature'"
Enable-ADOptionalFeature -Identity "Recycle Bin Feature" `
    -Scope ForestOrConfigurationSet `
    -Target "andes.local"
```

Habilitarla es una operación de bosque y no se puede deshabilitar después. Permite restaurar objetos eliminados sin restaurar todo el directorio. No reemplaza un respaldo.

## 12. Errores que debe evitar un profesional

1. Crear el bosque antes de definir IP, nombre y DNS.
2. Usar un dominio `.local` en producción sin analizar consecuencias.
3. Configurar el DNS del DC con un servidor público.
4. Promover un servidor que ya tiene roles críticos.
5. Elegir una contraseña DSRM débil o no documentarla.
6. Creer que un solo DC es suficiente para producción.
7. Arrebatar roles FSMO sin confirmar que el titular no volverá.
8. Ignorar advertencias de `dcdiag` porque "el dominio funciona".
9. No probar la restauración de AD.
10. Instalar aplicaciones de usuario en el DC.

## 13. Ejemplo práctico guiado: crear andes.local

**Situación:** Andes Soluciones necesita un dominio para 80 usuarios. SRV-DC01 tiene Windows Server 2025, IP `192.168.10.10`, gateway `192.168.10.1` y DNS temporal `192.168.10.1`.

**Preparación:**

```powershell
Rename-Computer -NewName "SRV-DC01" -Restart
```

Después del reinicio:

```powershell
$if = "Ethernet"
Set-NetIPInterface -InterfaceAlias $if -Dhcp Disabled
New-NetIPAddress -InterfaceAlias $if `
    -IPAddress 192.168.10.10 -PrefixLength 24 `
    -DefaultGateway 192.168.10.1
Set-DnsClientServerAddress -InterfaceAlias $if `
    -ServerAddresses "192.168.10.10"
Set-TimeZone -Id "SA Pacific Standard Time"
```

**Instalación:**

```powershell
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools

$dsrm = Read-Host -AsSecureString "Contraseña DSRM"
Install-ADDSForest `
    -DomainName "andes.local" `
    -DomainNetbiosName "ANDES" `
    -InstallDns `
    -SafeModeAdministratorPassword $dsrm `
    -Force
```

El servidor reinicia. Iniciar sesión como `ANDES\Administrador` y verificar:

```powershell
Get-ADDomain | Select-Object DNSRoot, NetBIOSName, DomainMode
Get-ADForest | Select-Object RootDomain, ForestMode, GlobalCatalogs
Get-ADDomainController -Filter * | Select-Object Name, IPv4Address, Site
dcdiag /test:dns /v
repadmin /replsummary
Resolve-DnsName "_ldap._tcp.dc._msdcs.andes.local" -Type SRV
```

**Resultado esperado:** dominio `andes.local`, NetBIOS `ANDES`, DC `SRV-DC01`, DNS integrado y registros SRV resueltos. El dominio queda listo para crear OU, usuarios y grupos en la lección 02.

## 14. Preguntas de repaso

1. ¿Qué diferencia hay entre bosque, árbol y dominio?
2. ¿Por qué la OU no es una frontera de seguridad?
3. ¿Qué funciones cumple un controlador de dominio?
4. ¿Qué es el catálogo global y en qué puerto escucha?
5. ¿Cuáles son los cinco roles FSMO y a qué ámbito pertenecen?
6. ¿Qué registros DNS necesita un cliente para localizar un DC?
7. ¿Por qué el DNS del DC no debe apuntar a Internet?
8. ¿Qué diferencia hay entre replicación intrasitio e intersitio?
9. ¿Qué ocurre si la hora del cliente difiere más de 5 minutos de la del DC?
10. ¿Qué comprobaciones se hacen antes de promover un servidor?

## 15. Referencias

- [Active Directory Domain Services overview](https://learn.microsoft.com/es-es/windows-server/identity/ad-ds/get-started/virtual-dc/active-directory-domain-services-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Install Active Directory Domain Services](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/deploy/install-active-directory-domain-services--level-100-) — Documentación oficial. Consultado: 2026-12-11.
- [Install-ADDSForest](https://learn.microsoft.com/es-es/powershell/module/addsdeployment/install-addsforest) — Documentación oficial. Consultado: 2026-12-11.
- [Install-ADDSDomainController](https://learn.microsoft.com/es-es/powershell/module/addsdeployment/install-addsdomaincontroller) — Documentación oficial. Consultado: 2026-12-11.
- [DNS and AD DS](https://learn.microsoft.com/es-es/windows-server/identity/ad-ds/plan/dns-and-ad-ds) — Documentación oficial. Consultado: 2026-12-11.
- [Understand FSMO roles](https://learn.microsoft.com/es-es/windows-server/identity/ad-ds/manage/understand-fsmo-roles) — Documentación oficial. Consultado: 2026-12-11.
- [Active Directory replication concepts](https://learn.microsoft.com/en-us/troubleshoot/windows-server/active-directory/troubleshoot-adreplication-guidance) — Documentación oficial. Consultado: 2026-12-11.
- [dcdiag](https://learn.microsoft.com/es-es/windows-server/administration/windows-commands/dcdiag) — Documentación oficial. Consultado: 2026-12-11.
- [repadmin](https://learn.microsoft.com/es-es/windows-server/administration/windows-commands/repadmin) — Documentación oficial. Consultado: 2026-12-11.
- [Windows Time service](https://learn.microsoft.com/es-es/windows-server/networking/windows-time-service/windows-time-service-top) — Documentación oficial. Consultado: 2026-12-11.
