# Lección 02 — Usuarios, permisos, discos y dispositivos

## Introducción

La mayor parte de los incidentes de soporte relacionados con “no puedo entrar” o “no tengo acceso” se explica por tres capas: la identidad del usuario, la autorización sobre el objeto y el estado del equipo. Esta lección desarrolla esas capas en Windows cliente: cuentas locales frente a cuentas Microsoft, grupos, UAC (User Account Control, control de cuentas de usuario), permisos NTFS, administración de discos y Administrador de dispositivos.

El técnico debe poder responder con evidencia: ¿qué cuenta inició sesión?, ¿a qué grupos pertenece?, ¿qué permiso tiene sobre la carpeta?, ¿el disco está sano?, ¿el controlador funciona? Sin esa evidencia, cualquier cambio es una apuesta.

## Objetivos de aprendizaje

Al finalizar la lección, el estudiante podrá:

1. Diferenciar cuentas locales, cuentas Microsoft y cuentas de dominio.
2. Crear, modificar y auditar usuarios y grupos locales con herramientas gráficas y PowerShell.
3. Explicar el funcionamiento de UAC y del token de acceso.
4. Aplicar permisos NTFS con herencia, denegación explícita y mínimo privilegio.
5. Diagnosticar un acceso denegado con `icacls`, `takeown` y acceso efectivo.
6. Crear, formatear, extender y asignar letras a volúmenes con Administrador de discos.
7. Identificar discos básicos, volúmenes y espacio no asignado.
8. Resolver problemas de controladores desde el Administrador de dispositivos.
9. Reparar un perfil de usuario dañado sin perder datos.
10. Documentar la matriz de accesos de una estación de trabajo.

## 1. Identidad: cuentas locales, Microsoft y de dominio

| Tipo de cuenta | Dónde se valida | Ventajas | Limitaciones |
|---|---|---|---|
| Local | Base SAM (Security Account Manager) del equipo | Funciona sin red; control total del equipo | No centralizada; contraseña por equipo |
| Microsoft | Servicios en línea de Microsoft | Sincroniza configuración, Store y OneDrive | Depende de Internet; datos asociados a la cuenta personal |
| Dominio (Active Directory) | Controlador de dominio | Políticas centralizadas, SSO, auditoría | Requiere conectividad con el dominio |
| Entra ID | Nube de Microsoft | Gestión moderna, Conditional Access | Requiere licenciamiento y configuración |

En Windows 11, el asistente OOBE insiste en una cuenta Microsoft. En ediciones Pro y Enterprise se puede optar por “Configurar para trabajo o escuela” y unirse a un dominio, o crear una cuenta local mediante la opción correspondiente. En Home, la cuenta Microsoft es el camino soportado. Para laboratorio se puede crear una cuenta local con PowerShell después de la instalación, pero no se debe alterar el OOBE con métodos no soportados en producción.

La cuenta integrada `Administrator` está deshabilitada por defecto en Windows 10/11. No se debe habilitar para el trabajo diario. Cada técnico debe usar su propia cuenta nominativa y elevar privilegios solo cuando sea necesario.

## 2. Grupos locales y principio de mínimo privilegio

| Grupo | Permite | Uso recomendado |
|---|---|---|
| Administradores | Control total del equipo | Solo cuentas de soporte nominativas |
| Usuarios | Uso estándar de aplicaciones y archivos propios | Cuentas de empleados |
| Invitados | Acceso muy restringido | Deshabilitado por defecto |
| Usuarios de escritorio remoto | Iniciar sesión por RDP | Personal de soporte autorizado |
| Operadores de respaldo | Respaldar y restaurar archivos | Personal de respaldo |
| Lectores del registro de eventos | Leer eventos | Monitoreo y auditoría |
| Usuarios de configuración de red | Cambiar configuración de red | Casos excepcionales documentados |

Regla práctica: un usuario estándar no debe pertenecer a Administradores. Si una aplicación exige privilegios, se evaluá si existe una versión compatible, una directiva de aplicación o una tarea programada con credenciales administradas; no se eleva al usuario de forma permanente.

## 3. Administración de cuentas con comandos

```powershell
Get-LocalUser | Select-Object Name, Enabled, LastLogon, PasswordRequired
New-LocalUser -Name "jperez" -FullName "Jorge Pérez" -Description "Analista de contabilidad" -NoPassword
Add-LocalGroupMember -Group "Usuarios" -Member "jperez"
Get-LocalGroupMember -Group "Administradores"
```

Para asignar contraseña de forma interactiva:

```powershell
$clave = Read-Host -AsSecureString "Contraseña temporal"
Set-LocalUser -Name "jperez" -Password $clave
```

Comandos clásicos de `net`:

```cmd
net user jperez /add /fullname:"Jorge Pérez" /comment:"Contabilidad"
net localgroup Usuarios jperez /add
net localgroup Administradores
net accounts
```

`net accounts` muestra la política efectiva de contraseñas y bloqueo. Para modificarla en un equipo no unido a dominio se usa `secpol.msc` o `net accounts /minpwlen:12 /maxpwage:90 /lockoutthreshold:5`.

## 4. UAC y token de acceso

UAC (User Account Control) protege al sistema mediante dos tokens: uno estándar y otro elevado. Cuando un administrador inicia sesión, Explorer se ejecuta con el token estándar; al intentar una acción privilegiada, aparece el aviso de consentimiento o de credenciales. El escritorio seguro impide que malware simule el cuadro de diálogo.

Buenas prácticas:

- Mantener UAC en el nivel predeterminado o superior.
- No desactivar UAC para que “funcione” una aplicación.
- Usar cuentas estándar para el trabajo diario.
- Elevar solo la tarea necesaria, no toda la sesión.
- Auditar las solicitudes de elevación cuando la política lo requiera.

## 5. Permisos NTFS

NTFS (New Technology File System) aplica una ACL (Access Control List, lista de control de acceso) a cada archivo y carpeta. Cada entrada contiene un principal (usuario o grupo), un tipo (permitir o denegar) y un conjunto de permisos.

Permisos básicos:

| Permiso | Incluye |
|---|---|
| Control total | Cambiar permisos, tomar posesión, leer, escribir, ejecutar, eliminar |
| Modificar | Leer, escribir, ejecutar, eliminar |
| Leer y ejecutar | Ver archivos, atributos y ejecutar programas |
| Mostrar contenido de carpeta | Listar nombres |
| Leer | Ver datos, atributos y permisos |
| Escribir | Crear archivos y carpetas, escribir datos |

Reglas de evaluación:

1. Los permisos se acumulan entre grupos.
2. Una denegación explícita prevalece sobre cualquier permiso permitido.
3. Los permisos heredados se copian del contenedor padre salvo que se bloquee la herencia.
4. El propietario siempre puede cambiar los permisos, aunque no tenga acceso explícito.
5. El acceso efectivo es la combinación de todos los grupos y de la herencia.

La denegación explícita se usa poco porque es difícil de diagnosticar. Es preferible no conceder y documentar.

## 6. Herramientas de permisos

```powershell
icacls "D:\Contabilidad"
icacls "D:\Contabilidad" /grant "ANDES\jperez:(OI)(CI)M"
icacls "D:\Contabilidad" /grant:r "ANDES\jperez:(OI)(CI)M"
icacls "D:\Contabilidad" /remove "ANDES\jperez"
icacls "D:\Contabilidad" /inheritance:r
icacls "D:\Contabilidad" /inheritance:e
icacls "D:\Contabilidad" /reset /T
takeown /F "D:\Contabilidad" /R /D Y
```

Significado de los modificadores:

- `(OI)` object inherit: aplica a archivos.
- `(CI)` container inherit: aplica a carpetas.
- `M` modify; `F` full; `RX` read and execute; `W` write; `R` read.
- `/T` aplica a los objetos existentes de forma recursiva.
- `/inheritance:r` deshabilita la herencia y copia los permisos actuales como explícitos.
- `/reset /T` reemplaza los permisos por los heredados del padre.

Advertencia: `icacls /reset /T` puede quitar accesos legítimos. Antes de ejecutarlo, exportar la ACL:

```cmd
icacls "D:\Contabilidad" /save "C:\Temp\acl-contabilidad.txt" /T
icacls "D:\" /restore "C:\Temp\acl-contabilidad.txt"
```

El archivo de respaldo debe guardarse fuera de la carpeta afectada y con control de acceso restringido.

## 7. Acceso efectivo y auditoría

La pestaña “Acceso efectivo” del diálogo de seguridad permite seleccionar un usuario y ver qué permisos tiene realmente. También se puede consultar con PowerShell:

```powershell
$acl = Get-Acl "D:\Contabilidad"
$acl.Access | Select-Object IdentityReference, FileSystemRights, AccessControlType, IsInherited
```

Para revisar la pertenencia a grupos de un usuario de dominio:

```cmd
whoami /user
whoami /groups
gpresult /r
```

En un equipo unido a dominio, el acceso puede depender de grupos de Active Directory, no solo de grupos locales. Si el usuario cambió de área, se debe validar la pertenencia al grupo correcto antes de tocar permisos NTFS.

## 8. Administrador de discos

El Administrador de discos (`diskmgmt.msc`) permite inicializar discos, crear volúmenes, formatear, cambiar letras, extender, reducir y convertir discos. Los discos básicos usan particiones primarias o extendidas; los discos dinámicos usan volúmenes simples, seccionados o distribuidos. Para estaciones de trabajo se recomienda disco básico y, cuando se requiere redundancia, Storage Spaces o almacenamiento del servidor.

Tareas habituales:

1. Inicializar un disco nuevo en GPT.
2. Crear un volumen simple NTFS y asignar letra.
3. Reducir un volumen para crear una segunda partición.
4. Extender un volumen usando espacio no asignado contiguo.
5. Cambiar la letra de una unidad.
6. Montar un volumen en una carpeta vacía.
7. Convertir un disco MBR a GPT con respaldo previo.

```powershell
Get-Disk | Select-Object Number, FriendlyName, PartitionStyle, OperationalStatus, Size
Get-Partition | Select-Object DiskNumber, PartitionNumber, DriveLetter, Size, Type
Get-Volume | Select-Object DriveLetter, FileSystemLabel, FileSystem, HealthStatus, SizeRemaining
Initialize-Disk -Number 1 -PartitionStyle GPT
New-Partition -DiskNumber 1 -UseMaximumSize -DriveLetter D
Format-Volume -DriveLetter D -FileSystem NTFS -NewFileSystemLabel "Datos" -Confirm:$false
```

Advertencia: formatear o inicializar un disco destruye los datos. Verificar el número de disco con `Get-Disk` y confirmar que no contiene volúmenes con información.

## 9. Letras, rutas y puntos de montaje

Windows asigna letras a volúmenes locales, pero también permite montar un volumen en una carpeta vacía de otro volumen. Esto es útil cuando se agotan las letras o cuando se quiere una ruta estable para un volumen de datos.

```powershell
$ruta = "D:\DatosExtra"
New-Item -ItemType Directory -Path $ruta
Add-PartitionAccessPath -DiskNumber 1 -PartitionNumber 2 -AccessPath $ruta
```

Para cambiar una letra:

```powershell
Set-Partition -DriveLetter D -NewDriveLetter E
```

No se debe cambiar la letra de la unidad del sistema ni de una unidad usada por una aplicación sin revisar las dependencias. Una unidad de red mapeada puede fallar si la letra ya está ocupada por un disco local.

## 10. Cuotas, compresión y cifrado

- **Cuotas NTFS:** limitan el espacio por usuario en un volumen. Se configuran en Propiedades del volumen, pestaña Cuota.
- **Compresión NTFS:** reduce el tamaño de archivos y carpetas; no se aplica a archivos ya comprimidos sin beneficio.
- **EFS (Encrypting File System):** cifra archivos con una clave asociada al usuario. No sustituye a BitLocker, que cifra el volumen completo.
- **BitLocker:** cifra el disco y protege ante robo; requiere TPM o contraseña y un mecanismo de recuperación.

La pérdida de la clave de recuperación de BitLocker puede dejar el equipo inutilizable. La clave debe custodiarse en Active Directory, Entra ID o el sistema corporativo de gestión.

## 11. Administrador de dispositivos

`devmgmt.msc` muestra los dispositivos por categoría y permite actualizar, deshabilitar, desinstalar y revertir controladores. Los íconos de advertencia indican problemas.

| Código | Significado típico | Acción inicial |
|---|---|---|
| 10 | El dispositivo no puede iniciar | Reiniciar, revisar controlador y hardware |
| 28 | Faltan controladores | Instalar el paquete oficial del fabricante |
| 43 | El dispositivo reportó un error | Actualizar o revertir controlador; revisar hardware |
| 52 | Firma de controlador no válida | Instalar controlador firmado; revisar Secure Boot |
| 31 | No se puede cargar el controlador | Desinstalar y volver a detectar |
| 45 | Dispositivo no conectado actualmente | Mostrar dispositivos ocultos y verificar conexión |

```powershell
Get-PnpDevice | Where-Object Status -ne "OK" | Format-Table Status, Class, FriendlyName, InstanceId
Get-PnpDevice -PresentOnly | Where-Object Class -eq "Net"
pnputil /scan-devices
```

Para ver dispositivos ocultos: menú Ver → Mostrar dispositivos ocultos. Es útil para controladores fantasma que interfieren con la instalación de uno nuevo.

## 12. Perfiles de usuario

Cada usuario tiene un perfil en `C:\Users\<usuario>` con escritorio, documentos, descargas, `AppData` y configuración. Windows mantiene una lista de perfiles en el registro (`ProfileList`). Un perfil puede dañarse por apagones, malware, actualizaciones o errores de disco.

Síntomas de perfil dañado:

- El usuario inicia sesión con un perfil temporal.
- El escritorio aparece vacío o con configuración predeterminada.
- Aparece el mensaje “No se puede iniciar sesión en su cuenta”.
- Las aplicaciones pierden configuración.

Procedimiento seguro:

1. Iniciar sesión con una cuenta administradora distinta.
2. Respaldar `C:\Users\<usuario>`.
3. Renombrar la carpeta del perfil y la clave correspondiente en `ProfileList` solo con autorización y respaldo del registro.
4. Crear un perfil nuevo iniciando sesión con la cuenta.
5. Copiar documentos, escritorio, favoritos y datos necesarios.
6. Validar que las aplicaciones funcionen.
7. Documentar la causa y la pérdida de configuración.

Nunca se debe eliminar la carpeta del perfil mientras el usuario tiene la sesión abierta.

## 13. Diagnóstico de accesos denegados

Orden recomendado:

1. Confirmar la cuenta y el equipo: `whoami`, `hostname`.
2. Revisar si el usuario es local o de dominio y a qué grupos pertenece.
3. Comprobar la ruta exacta y si es local, compartida o redirigida.
4. Ejecutar `icacls` sobre la carpeta y revisar herencia y denegaciones.
5. Probar con otro usuario del mismo grupo para delimitar el alcance.
6. Revisar el visor de eventos de seguridad si la auditoría está activa.
7. Revisar si la carpeta es un recurso compartido y si el permiso SMB también lo permite.
8. Aplicar el cambio mínimo y volver a probar.
9. Documentar el antes y el después.

| Síntoma | Hipótesis | Comprobación |
|---|---|---|
| “Acceso denegado” solo a un usuario | Pertenencia a grupo incorrecta | `whoami /groups`, `gpresult /r` |
| Todos los usuarios pierden acceso | Herencia rota o ACL modificada | `icacls` en la raíz |
| Acceso local sí, por red no | Permiso de recurso compartido insuficiente | Revisar pestaña Compartir |
| Acceso intermitente | Credenciales en caché o sesión SMB antigua | `net use`, Credential Manager |
| No puede eliminar archivos | Permiso Modificar sin Borrar o archivo en uso | Revisar ACL y procesos abiertos |

## 14. Caso práctico guiado

**Caso:** En Andes Soluciones, la analista `jperez` no puede abrir la carpeta `\\SRV-DC01\Contabilidad` después de cambiar desde el área de ventas. Otros usuarios de contabilidad sí acceden.

**Síntomas:** “No tiene permisos para acceder a esta carpeta”. El acceso a otras carpetas compartidas funciona.

**Preguntas de diagnóstico:** ¿La cuenta es de dominio? ¿Pertenece al grupo `Contabilidad`? ¿El problema ocurre en un equipo o en todos? ¿Se cambió la ACL recientemente?

**Hipótesis:** la cuenta no pertenece al grupo de seguridad que concede acceso NTFS, o conserva una denegación explícita.

**Comprobaciones:**

```cmd
whoami /user
whoami /groups | findstr /I "Contabilidad"
gpresult /r
icacls "\\SRV-DC01\Contabilidad"
```

Resultado: el usuario no aparece en el grupo `Contabilidad`. La ACL del recurso concede Modificar a `ANDES\Contabilidad` y no tiene denegaciones.

**Solución:** agregar la cuenta al grupo `ANDES\Contabilidad` con autorización del jefe del área, cerrar la sesión y volver a iniciarla para regenerar el token.

**Verificación:** el usuario accede, puede crear y modificar un archivo de prueba, y `whoami /groups` muestra el grupo. Se documenta el cambio, la fecha, la aprobación y el ticket.

## 15. Buenas prácticas y seguridad

- Una cuenta nominativa por persona; nada de cuentas compartidas.
- Contraseñas temporales entregadas por canal seguro y cambio obligatorio en el primer inicio.
- Bloqueo de pantalla por inactividad y política de contraseñas.
- Revisión trimestral de miembros de Administradores y de escritorio remoto.
- Permisos por grupo, no por usuario individual, salvo excepciones documentadas.
- Herencia documentada antes de bloquearla.
- Respaldar ACL antes de cambios masivos.
- No usar `takeown` sin autorización: cambia la propiedad y puede ocultar un problema de permisos.
- Cifrado de disco en laptops con información sensible.
- Registro de cambios en la herramienta de tickets.

## 16. Preguntas de repaso

1. ¿Dónde se almacenan las cuentas locales y por qué no se comparten con otros equipos?
2. ¿Qué diferencia hay entre una cuenta Microsoft y una cuenta de dominio?
3. ¿Qué hace UAC y por qué no debe desactivarse?
4. ¿Cómo se evalúan permisos permitidos, heredados y denegados?
5. ¿Qué significa `(OI)(CI)M` en `icacls`?
6. ¿Cuándo se debe bloquear la herencia?
7. ¿Qué diferencia hay entre disco básico y dinámico?
8. ¿Por qué no se puede extender un volumen si el espacio no asignado no es contiguo?
9. ¿Qué indica el código 28 en el Administrador de dispositivos?
10. ¿Cómo se repara un perfil dañado sin perder los documentos del usuario?

## Referencias

- [Cuentas locales en Windows](https://learn.microsoft.com/es-es/windows/security/identity-protection/access-control/local-accounts) — Microsoft Learn. Consultado: 2026-12-11.
- [Control de cuentas de usuario](https://learn.microsoft.com/es-es/windows/security/identity-protection/user-account-control/how-user-account-control-works) — Microsoft Learn. Consultado: 2026-12-11.
- [Permisos de archivos y carpetas](https://learn.microsoft.com/en-us/windows-server/storage/file-server/ntfs-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [icacls](https://learn.microsoft.com/es-es/windows-server/administration/windows-commands/icacls) — Microsoft Learn. Consultado: 2026-12-11.
- [Administración de discos](https://learn.microsoft.com/es-es/windows-server/storage/disk-management/overview-of-disk-management) — Microsoft Learn. Consultado: 2026-12-11.
- [Administrador de dispositivos](https://learn.microsoft.com/es-es/windows-hardware/drivers/install/using-device-manager) — Microsoft Learn. Consultado: 2026-12-11.
- [Perfiles de usuario](https://learn.microsoft.com/en-us/troubleshoot/windows-server/group-policy/set-roaming-profile-path-all-users-applies-all-acccounts) — Microsoft Learn. Consultado: 2026-12-11.
