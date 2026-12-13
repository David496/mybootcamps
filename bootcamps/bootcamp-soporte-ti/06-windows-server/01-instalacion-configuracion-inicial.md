# Lección 01 — Instalación y configuración inicial de Windows Server

## Introducción y objetivos

Esta lección construye la base de todo el módulo: un servidor instalado correctamente. Un error en esta etapa —elegir la edición equivocada, dejar el servidor con IP dinámica, no configurar la zona horaria o instalar roles antes de renombrar— se arrastra durante toda la vida útil del equipo. El resultado esperado es un servidor llamado **SRV-FS01**, con dirección `192.168.10.11`, hora correcta, actualizaciones aplicadas y acceso remoto habilitado.

Al terminar la lección, el estudiante podrá:

- Explicar qué es Windows Server y en qué se diferencia de Windows de escritorio.
- Seleccionar edición, versión y opción de instalación según un escenario.
- Instalar Windows Server 2022 o 2025 en una máquina virtual.
- Configurar nombre, red, DNS, zona horaria y actualizaciones con PowerShell.
- Administrar un servidor desde Server Manager y desde SConfig.
- Verificar la configuración y documentarla.
- Unir un servidor miembro a un dominio existente y comprobar la relación de confianza.

## 1. Qué es Windows Server

Windows Server es un sistema operativo de Microsoft diseñado para prestar servicios a otros equipos: archivos, impresión, autenticación, DNS, DHCP, virtualización, aplicaciones web y mensajería. Comparte núcleo y buena parte del código con Windows de escritorio, pero su ciclo de vida, licenciamiento, modelo de administración y superficie de ataque son distintos.

Un servidor no se define por el hardware sino por su función. Una máquina virtual con Windows Server puede ser un controlador de dominio; un equipo físico potente con Windows 11 puede ser una estación de trabajo. Lo que convierte al primero en servidor es el rol que cumple y la forma en que se administra.

En Andes Soluciones S.A.C., la infraestructura de referencia tiene dos servidores en la sede principal:

| Servidor | Dirección | Función |
|---|---|---|
| SRV-DC01 | `192.168.10.10` | Active Directory Domain Services y DNS |
| SRV-FS01 | `192.168.10.11` | Servidor de archivos, cuotas y respaldo local |

La sede secundaria utiliza la red `192.168.20.0/24` y se conecta por VPN o enlace dedicado. La numeración de servidores es estable y está documentada; no se cambia sin actualizar DNS, DHCP, monitoreo y respaldos.

## 2. Diferencias con Windows de escritorio

| Aspecto | Windows 11 | Windows Server 2022/2025 |
|---|---|---|
| Propósito | Puesto de trabajo de un usuario | Prestar servicios a múltiples usuarios |
| Licenciamiento | Licencia por dispositivo o suscripción | Por núcleos + CAL por usuario o dispositivo |
| Opciones de instalación | Una sola experiencia de escritorio | Server Core o Desktop Experience |
| Roles | Limitados (cliente) | AD DS, DNS, DHCP, Hyper-V, File Services, RDS, IIS |
| Administración | Local, Intune, cuenta Microsoft | Local, dominio, RSAT, WinRM, Windows Admin Center |
| Valores por defecto | Wi-Fi, Store, Cortana, consumo | Seguridad reforzada, sin aplicaciones de consumo |
| Actualizaciones | Windows Update, control de calidad | Windows Update, WSUS, ventanas de mantenimiento |
| Hardware máximo | Límites de edición cliente | Límites muy superiores, según edición |
| Apagado | Inmediato por el usuario | Requiere coordinación y ventana de servicio |

Una confusión habitual es tratar el servidor como un PC: instalar navegadores y utilidades de escritorio, dejarlo con DHCP, habilitar escritorio remoto sin restricciones o apagarlo cuando "va lento". Esas prácticas degradan la seguridad y la disponibilidad del servicio.

## 3. Versiones y ediciones

Microsoft mantiene una cadencia de versiones LTSC (Long-Term Servicing Channel, canal de servicio a largo plazo) para servidores. Las versiones que se encuentran con mayor frecuencia en operación son Windows Server 2016, 2019, 2022 y 2025. Para un despliegue nuevo se recomienda 2022 o 2025, salvo que una aplicación certificada exija una versión anterior.

| Edición | Uso típico | Virtualización incluida |
|---|---|---|
| Standard | Servidores físicos o poca densidad de máquinas virtuales | Dos entornos de sistema operativo virtuales |
| Datacenter | Virtualización alta, nube privada, software-defined datacenter | Entornos virtuales ilimitados |
| Essentials | Pequeñas empresas, solo canal OEM | Un entorno virtual, límites de 25 usuarios y 50 dispositivos |

Windows Server 2025 se ofrece en Standard y Datacenter; Essentials se distribuye únicamente a través de fabricantes OEM. La edición Datacenter incluye derechos de virtualización ilimitados y características de centro de datos que Standard no cubre en la misma medida.

El licenciamiento por núcleos exige un mínimo de 16 licencias por servidor y 8 por procesador físico. Una máquina con dos procesadores de 8 núcleos necesita 16 licencias; una con dos de 12 núcleos necesita 24. Además, cada usuario o dispositivo que accede al servidor requiere una CAL. Las CAL de servicios de rol específicos, como Remote Desktop Services, se adquieren aparte.

Para estudiar se utiliza la imagen de evaluación oficial, válida 180 días. No se debe activar un laboratorio con claves de producción ni reutilizar licencias de la empresa.

## 4. Requisitos de hardware

Requisitos mínimos de Windows Server 2022/2025:

| Recurso | Mínimo oficial | Recomendado para laboratorio |
|---|---|---|
| Procesador | 1.4 GHz, 64 bits, compatible x64 | 2 vCPU |
| RAM | 512 MB (2 GB con Desktop Experience) | 4 GB |
| Disco | 32 GB | 60 GB |
| Red | Adaptador Ethernet | Red interna o host-only |
| Firmware | UEFI recomendado | UEFI, disco GPT |

Un servidor de archivos real necesita más recursos: disco de datos separado, RAM para caché SMB y una NIC de al menos 1 Gbps. El laboratorio prioriza que el procedimiento sea reproducible en un equipo con 16 GB de RAM, no el rendimiento de producción.

## 5. Server Core frente a Desktop Experience

Al iniciar el instalador se elige una de estas dos opciones:

- **Server Core:** sin escritorio, sin Explorador de archivos ni MMC local. Se administra por consola, PowerShell, SConfig, RSAT o Windows Admin Center. Menor consumo de disco y RAM, menos parches y menor superficie de ataque.
- **Server with Desktop Experience:** interfaz gráfica completa, Server Manager local, MMC y aplicaciones de escritorio. Útil para aprendizaje, aplicaciones heredadas o administración local puntual.

Desde Windows Server 2016 no se puede convertir una instalación Core en Desktop Experience ni al revés. La decisión se toma al instalar y solo se revierte con una reinstalación. Microsoft recomienda Core para la mayoría de cargas, especialmente servidores de archivos, DNS, DHCP e Hyper-V.

En este bootcamp se usa Desktop Experience para las primeras prácticas, porque facilita la observación de Server Manager y las herramientas gráficas. El estudiante debe saber que un despliegue empresarial probablemente use Core y que todos los procedimientos deben tener equivalente en PowerShell.

```mermaid
flowchart LR
  ISO["ISO de Windows Server"] --> SETUP["Instalador"]
  SETUP --> CORE["Server Core<br/>Consola + PowerShell + SConfig"]
  SETUP --> DESK["Desktop Experience<br/>GUI + Server Manager"]
  CORE --> REMOTE["Administración remota<br/>RSAT / WAC / WinRM"]
  DESK --> REMOTE
  CORE -.->|"No se convierte sin reinstalar"| DESK
```

## 6. Instalación paso a paso

### Objetivo

Crear la máquina virtual SRV-FS01 con Windows Server 2022/2025, nombre definitivo y configuración de red lista para los roles del módulo.

### Requisitos y preparación

- Hipervisor con virtualización habilitada: Hyper-V, VirtualBox o VMware.
- Imagen ISO de evaluación de Windows Server 2022 o 2025.
- 4 GB de RAM libres, 60 GB de disco y 2 vCPU.
- Red interna `192.168.10.0/24`; puerta de enlace `192.168.10.1` si existe.
- Credenciales de administrador del hipervisor.
- Registrar el nombre y la IP en la hoja de inventario antes de comenzar.

### Pasos

1. Descargar la ISO desde el Centro de evaluación de Microsoft y verificar su integridad:

   ```powershell
   Get-FileHash .\WindowsServer2025-Eval.iso -Algorithm SHA256
   ```

   Comparar el hash con el publicado por Microsoft. Un hash distinto indica descarga corrupta o manipulación.

2. Crear una máquina virtual de generación 2, 2 vCPU, 4 GB de RAM, disco de 60 GB y adaptador de red conectado a la red interna. Montar la ISO y arrancar.

3. Seleccionar idioma, formato de hora y teclado. Elegir **Instalar ahora**.

4. Elegir la edición y la opción de instalación. Para el laboratorio: **Windows Server Standard (Desktop Experience)**. Aceptar los términos.

5. Elegir **Personalizada: instalar solo el sistema operativo Microsoft Server (avanzado)**. La opción de actualización solo aplica si se ejecuta el instalador desde un sistema existente.

6. Seleccionar el disco de 60 GB sin asignar y continuar. El instalador crea las particiones de sistema, recuperación y la unidad `C:`.

7. Esperar la copia de archivos y el reinicio. Establecer la contraseña del administrador local: mínimo 12 caracteres, con mayúsculas, minúsculas, números y símbolos. Guardarla en el gestor de secretos del laboratorio, nunca en un archivo de texto.

8. Iniciar sesión como `Administrador`. Server Manager se abre automáticamente.

9. Antes de instalar roles, renombrar el equipo y reiniciar:

   ```powershell
   Rename-Computer -NewName "SRV-FS01" -Restart
   ```

10. Configurar la red, la zona horaria y las actualizaciones. Verificar que el servidor responde en la red antes de continuar.

## 7. Configuración inicial con PowerShell

### 7.1 Verificar identidad y edición

```powershell
Get-ComputerInfo |
    Select-Object CsName, WindowsProductName, WindowsVersion,
                  OsHardwareAbstractionLayer, CsTotalPhysicalMemory
```

Salida esperada (los valores varían según la versión):

```text
CsName                     : SRV-FS01
WindowsProductName         : Windows Server 2025 Standard
WindowsVersion             : 2009
OsHardwareAbstractionLayer : 10.0.26100
CsTotalPhysicalMemory      : 4294967296
```

Para consultar la edición desde DISM:

```powershell
Get-WindowsEdition -Online
```

### 7.2 Configurar dirección IP estática

Primero se deshabilita DHCP en la interfaz y después se asigna la dirección. Si se asigna una IP sin deshabilitar DHCP, el cliente puede perderla en la próxima renovación.

```powershell
$if = "Ethernet"
Set-NetIPInterface -InterfaceAlias $if -Dhcp Disabled
New-NetIPAddress -InterfaceAlias $if `
    -IPAddress 192.168.10.11 `
    -PrefixLength 24 `
    -DefaultGateway 192.168.10.1
Set-DnsClientServerAddress -InterfaceAlias $if `
    -ServerAddresses 192.168.10.1
```

En el laboratorio de este módulo se usa `192.168.10.1` como DNS porque el dominio aún no existe. En el módulo 07 se cambiará a `192.168.10.10`, que corresponde a SRV-DC01. Un servidor miembro de dominio nunca debe apuntar su DNS a un servidor público: perdería la capacidad de localizar el dominio.

Verificar:

```powershell
Get-NetIPConfiguration -InterfaceAlias $if
Get-NetIPAddress -InterfaceAlias $if -AddressFamily IPv4
Resolve-DnsName SRV-FS01
Test-NetConnection 192.168.10.1 -Port 53
```

`Get-NetIPConfiguration` muestra interfaz, IPv4, puerta de enlace y servidores DNS. Si la IP aparece como `169.254.x.x`, DHCP sigue activo o el adaptador no está conectado.

### 7.3 Zona horaria

```powershell
Set-TimeZone -Id "SA Pacific Standard Time"
Get-TimeZone
Get-Date
```

La zona `SA Pacific Standard Time` corresponde a UTC-5 y cubre Lima, Bogotá y Quito. Una hora desfasada rompe la autenticación Kerberos (tolerancia de 5 minutos) y desordena los registros de eventos.

### 7.4 Actualizaciones y activación

```powershell
Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 10
Get-CimInstance Win32_OperatingSystem |
    Select-Object Caption, Version, BuildNumber, LastBootUpTime
```

En Desktop Experience, usar **Configuración > Actualización y seguridad > Windows Update**. En Server Core, SConfig permite configurar y descargar actualizaciones. No reiniciar un servidor en horario productivo sin ventana de cambio.

Para consultar el estado de activación:

```powershell
slmgr /dlv
```

La evaluación muestra un periodo restante. Un servidor de producción se activa con clave MAK, KMS o activación basada en Active Directory, según el contrato de licenciamiento.

## 8. Server Manager

Server Manager es la consola de administración local y remota incluida en Desktop Experience. Sus áreas principales son:

- **Panel de control:** estado de roles, servicios y eventos recientes.
- **Servidor local:** nombre, dominio, red, zona horaria, activación, Windows Update y administración remota.
- **Todos los servidores:** inventario de servidores agregados para administración.
- **Roles y características:** instalación y estado de componentes.
- **Herramientas:** accesos a MMC, DNS, DHCP, usuarios y equipos de AD, entre otras.

Server Manager no es un requisito para que el servidor funcione. Es una consola que consume recursos y puede administrar equipos remotos. En Server Core se usa desde una estación con RSAT o Windows Admin Center.

## 9. Server Core y SConfig

SConfig es una herramienta de menú para tareas básicas en Server Core. Se ejecuta escribiendo `sconfig` en la consola. Permite cambiar nombre, dominio o grupo de trabajo, administrador local, administración remota, actualizaciones, escritorio remoto, red, fecha y hora, telemetría, activación y apagado.

Ejemplo de configuración de red en Core:

```powershell
Get-NetAdapter
New-NetIPAddress -InterfaceAlias "Ethernet" `
    -IPAddress 192.168.10.11 -PrefixLength 24 `
    -DefaultGateway 192.168.10.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" `
    -ServerAddresses 192.168.10.1
```

Para volver a la consola desde SConfig, elegir la opción de salir. Para administrar Core de forma remota, habilitar WinRM:

```powershell
Enable-PSRemoting -Force
winrm quickconfig
Get-NetFirewallRule -DisplayGroup "Windows Remote Management" |
    Select-Object DisplayName, Enabled
```

La administración remota se desarrolla en la lección 03.

## 10. Unión al dominio

Un servidor miembro se une a `andes.local` cuando el controlador de dominio es accesible y el DNS del servidor apunta a él. La unión crea una cuenta de equipo en Active Directory y establece una relación de confianza con el dominio.

Requisitos:

1. SRV-DC01 operativo y accesible en `192.168.10.10`.
2. DNS del servidor apuntando a `192.168.10.10`.
3. Hora sincronizada con el dominio.
4. Credenciales con permiso para unir equipos (por ejemplo, un administrador de dominio o una cuenta delegada).
5. Unidad organizativa de destino decidida y documentada.

Comando:

```powershell
$cred = Get-Credential "ANDES\administrador"
Add-Computer -DomainName "andes.local" `
    -Credential $cred `
    -OUPath "OU=Servidores,OU=Andes,DC=andes,DC=local" `
    -Restart
```

Verificación después del reinicio:

```powershell
Get-CimInstance Win32_ComputerSystem |
    Select-Object Name, Domain, PartOfDomain
Test-ComputerSecureChannel -Verbose
nltest /dsgetdc:andes.local
```

`Test-ComputerSecureChannel` devuelve `True` si el canal seguro con el dominio funciona. Si devuelve `False`, revisar DNS, hora, credenciales de la cuenta de equipo o si el equipo fue movido o eliminado del dominio. La reparación se realiza con una cuenta autorizada:

```powershell
Test-ComputerSecureChannel -Repair -Credential (Get-Credential "ANDES\administrador")
```

La unión al dominio se ejecuta en el laboratorio del módulo 07, porque requiere el dominio ya construido. En este módulo basta con comprender el procedimiento y sus requisitos.

## 11. Verificación final de la configuración

| Elemento | Comando | Resultado correcto |
|---|---|---|
| Nombre | `hostname` | `SRV-FS01` |
| Edición | `Get-WindowsEdition -Online` | Standard o Datacenter |
| IP | `Get-NetIPAddress -AddressFamily IPv4` | `192.168.10.11/24` |
| Puerta de enlace | `Get-NetRoute -DestinationPrefix 0.0.0.0/0` | `192.168.10.1` |
| DNS | `Get-DnsClientServerAddress` | `192.168.10.1` o `192.168.10.10` |
| Hora | `Get-TimeZone` | UTC-5 |
| Activación | `slmgr /dlv` | Estado autorizado o evaluación vigente |
| Actualizaciones | `Get-HotFix` | Parches recientes instalados |
| WinRM | `Test-WSMan localhost` | Respuesta con versión de protocolo |

## 12. Diagnóstico de problemas

| Problema | Causa probable | Comprobación | Solución |
|---|---|---|---|
| El servidor no obtiene IP | Adaptador desconectado o DHCP ausente | `Get-NetAdapter`, `ipconfig /all` | Conectar adaptador o configurar IP estática |
| IP duplicada | Dirección asignada a otro equipo | `arp -a`, revisar inventario | Asignar una dirección libre y documentar |
| No resuelve nombres | DNS incorrecto | `Resolve-DnsName`, `Get-DnsClientServerAddress` | Corregir servidor DNS |
| No hay salida a Internet | Puerta de enlace o NAT | `Test-NetConnection 8.8.8.8` | Corregir gateway o configuración del hipervisor |
| Hora incorrecta | Zona horaria o sincronización | `w32tm /query /status` | `Set-TimeZone`, `w32tm /resync` |
| Activación falla | Clave, red o KMS inaccesible | `slmgr /dlv` | Revisar clave y conectividad |
| Instalación no arranca | Orden de arranque o ISO corrupta | Firmware de la VM, hash | Corregir orden, volver a descargar |
| La unión al dominio falla | DNS, hora o credenciales | `nltest /dsgetdc:andes.local` | Corregir DNS/hora y reintentar |

## 13. Buenas prácticas y seguridad

- Instalar solo la opción Core o Desktop necesaria; no cambiar después sin reinstalar.
- Renombrar antes de instalar roles para evitar dependencias con el nombre anterior.
- Usar IP estática o reserva DHCP para servidores; documentar la dirección.
- Configurar DNS de dominio en servidores miembros; nunca DNS público directo.
- Sincronizar la hora con una fuente confiable.
- Aplicar actualizaciones antes de exponer el servidor a la red.
- No usar la cuenta `Administrador` local para tareas diarias; crear cuentas nominativas.
- Restringir RDP y WinRM a la red de administración.
- Guardar la contraseña de DSRM y las claves de activación en el gestor de secretos.
- Documentar edición, versión, licencia, IP, nombre, discos y responsable.

## 14. Errores que debe evitar un profesional

1. Instalar Desktop Experience sin justificarlo y luego descubrir que el estándar de la empresa es Core.
2. Dejar el servidor con IP dinámica y perder conectividad cuando cambia la reserva.
3. Configurar DNS público en un futuro servidor miembro.
4. Instalar roles antes de definir el nombre definitivo.
5. Omitir la zona horaria y culpar a Kerberos después.
6. Activar con una clave de otro equipo o de un contrato vencido.
7. No registrar la IP y provocar un conflicto con otro servidor.
8. Suponer que la unión al dominio funciona sin probar `Test-ComputerSecureChannel`.
9. Deshabilitar el firewall para "probar" y no restaurarlo.
10. No documentar la contraseña de recuperación ni el responsable del servidor.

## 15. Ejemplo práctico guiado: SRV-FS01

**Situación:** Andes Soluciones necesita un servidor de archivos para 80 usuarios. La máquina virtual ya está creada y Windows Server 2025 Desktop Experience está instalado.

**Objetivo:** dejar SRV-FS01 con nombre definitivo, IP `192.168.10.11/24`, gateway `192.168.10.1`, DNS temporal `192.168.10.1`, zona horaria de Lima y WinRM operativo.

```powershell
# 1. Identidad del equipo
Rename-Computer -NewName "SRV-FS01" -Restart
# Después del reinicio:
hostname

# 2. Red
$if = "Ethernet"
Set-NetIPInterface -InterfaceAlias $if -Dhcp Disabled
New-NetIPAddress -InterfaceAlias $if `
    -IPAddress 192.168.10.11 -PrefixLength 24 `
    -DefaultGateway 192.168.10.1
Set-DnsClientServerAddress -InterfaceAlias $if `
    -ServerAddresses 192.168.10.1

# 3. Hora
Set-TimeZone -Id "SA Pacific Standard Time"

# 4. Administración remota
Enable-PSRemoting -Force

# 5. Comprobaciones
Get-NetIPConfiguration -InterfaceAlias $if
Get-TimeZone
Test-WSMan localhost
Get-HotFix | Sort-Object InstalledOn -Descending |
    Select-Object -First 5
```

**Resultado esperado:** `Get-NetIPConfiguration` muestra `192.168.10.11`, máscara `255.255.255.0`, gateway `192.168.10.1` y DNS `192.168.10.1`. `Test-WSMan` responde con `ProtocolVersion`. El equipo aparece en el inventario con el nombre SRV-FS01.

**Verificación adicional:** desde otro equipo de la red interna:

```powershell
Test-NetConnection 192.168.10.11 -Port 445
Test-NetConnection 192.168.10.11 -Port 5985
```

El puerto 445 debe estar abierto para SMB y el 5985 para WinRM. Si el 445 no responde, todavía no se ha instalado el rol de archivos o el firewall lo bloquea; se resolverá en la lección 02.

**Documentación:** registrar en la ficha del servidor la fecha, la edición, la versión, la IP, el gateway, el DNS, la zona horaria y el nombre del responsable. Adjuntar la salida de `Get-NetIPConfiguration` y `Get-ComputerInfo`.

## 16. Preguntas de repaso

1. ¿Por qué Windows Server no se debe administrar como un PC de escritorio?
2. ¿Qué diferencia hay entre Standard y Datacenter en materia de virtualización?
3. ¿Cuántas licencias mínimas por núcleo requiere un servidor con dos procesadores de 10 núcleos?
4. ¿Qué opción de instalación ofrece menor superficie de ataque y por qué?
5. ¿Por qué no se puede convertir Server Core en Desktop Experience después de instalar?
6. ¿Qué debe comprobarse antes de unir un servidor a un dominio?
7. ¿Qué comando verifica la relación de confianza del equipo con el dominio?
8. ¿Qué riesgo tiene configurar un DNS público en un servidor miembro?
9. ¿Cómo se comprueba que la dirección IP quedó aplicada y no hay DHCP activo?
10. ¿Qué evidencia se debe archivar al terminar la configuración inicial?

## 17. Referencias

- [Windows Server release information](https://learn.microsoft.com/es-es/windows-server/get-started/windows-server-release-info) — Documentación oficial. Consultado: 2026-12-11.
- [Editions of Windows Server](https://learn.microsoft.com/en-us/windows-server/get-started/editions-comparison) — Documentación oficial. Consultado: 2026-12-11.
- [Install Windows Server](https://learn.microsoft.com/es-es/windows-server/get-started/install-windows-server) — Documentación oficial. Consultado: 2026-12-11.
- [Server Core vs. Server with Desktop Experience](https://learn.microsoft.com/es-es/windows-server/get-started/install-options-server-core-desktop-experience) — Documentación oficial. Consultado: 2026-12-11.
- [SConfig](https://learn.microsoft.com/es-es/windows-server/administration/server-core/server-core-sconfig) — Documentación oficial. Consultado: 2026-12-11.
- [Add-Computer](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.management/add-computer) — Documentación oficial. Consultado: 2026-12-11.
- [Test-ComputerSecureChannel](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.management/test-computersecurechannel) — Documentación oficial. Consultado: 2026-12-11.
- [Windows Server licensing](https://www.microsoft.com/licensing/guidance/Windows-Server-2025) — Documentación oficial. Consultado: 2026-12-11.
