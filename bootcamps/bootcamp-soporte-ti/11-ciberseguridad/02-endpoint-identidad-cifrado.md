# Lección 02 — Endpoint, identidad y cifrado

## Introducción

El endpoint es el punto donde el usuario trabaja y donde ocurren la mayoría de los incidentes. Protegerlo exige algo más que un antivirus: identidad fuerte, sistema actualizado, firewall activo, disco cifrado, privilegios mínimos y controles sobre correo y dispositivos extraíbles. Esta lección convierte esos controles en verificaciones concretas con PowerShell y en decisiones operativas.

En Andes Soluciones S.A.C. las laptops salen de la oficina, los usuarios tienen correo en Microsoft 365 y algunos equipos comparten cuentas locales heredadas. El objetivo es que cada endpoint tenga una línea base medible: Defender activo, firewall en los tres perfiles, BitLocker con clave resguardada, parches al día y un solo administrador local controlado.

## Objetivos de aprendizaje

- Aplicar una política de contraseñas y MFA alineada con buenas prácticas.
- Diferenciar antivirus, EDR y XDR, y verificar Defender con comandos.
- Revisar el firewall de Windows por perfil y crear reglas mínimas.
- Evaluar parches, versiones y exposición de un equipo.
- Auditar privilegios locales, cuentas y permisos NTFS.
- Verificar BitLocker, TPM y resguardo de la clave de recuperación.
- Aplicar controles de USB, correo y protección de datos.

## 1. Identidad: contraseñas y MFA

### Contraseñas

Una contraseña robusta es larga, única y no predecible. NIST SP 800-63B recomienda priorizar longitud y verificación contra listas de contraseñas comprometidas, permitir frases largas, no imponer rotaciones periódicas sin evidencia de compromiso y no exigir composición artificial.

| Práctica | Recomendación | Motivo |
|---|---|---|
| Longitud | 12–16 caracteres o más; frase de paso | Aumenta el espacio de búsqueda |
| Unicidad | Una por servicio | Evita credential stuffing |
| Gestión | Gestor de contraseñas aprobado | Evita reutilización y memoria |
| Rotación | Solo ante sospecha o compromiso | La rotación forzada suele crear patrones débiles |
| Listas negras | Bloquear contraseñas comunes y filtradas | Reduce ataques automatizados |
| MFA | Obligatoria en cuentas críticas | Mitiga el robo de contraseña |
| Compartir | Prohibido | Elimina trazabilidad |

Un gestor de contraseñas debe tener MFA, cifrado local, bloqueo automático y respaldo seguro. No se guardan contraseñas en Excel, notas del teléfono, correo o repositorios Git.

### MFA

Los factores son algo que sabes (contraseña), algo que tienes (token, teléfono, llave FIDO2) y algo que eres (biometría). MFA combina al menos dos categorías.

| Método | Seguridad relativa | Consideraciones |
|---|---|---|
| SMS / voz | Baja-media | Vulnerable a SIM swapping e intercepción |
| Push en app | Media | Sujeto a fatiga de MFA; usar number matching |
| TOTP | Media-alta | Código temporal, no resistente a phishing en tiempo real |
| FIDO2 / passkey | Alta | Resistente a phishing, requiere hardware o plataforma |
| Certificado | Alta | Requiere PKI y gestión |

La fatiga de MFA ocurre cuando el atacante envía muchas solicitudes hasta que el usuario aprueba. Controles: number matching, límite de intentos, alertas, bloqueo de origen y educación. Si un usuario recibe una solicitud que no inició, debe rechazarla y reportarla.

### Cuentas y sesiones

- Una cuenta nominal por persona; sin cuentas compartidas.
- Cuenta estándar para trabajo diario y cuenta administrativa separada.
- MFA en correo, VPN, administración y aplicaciones críticas.
- Revisión trimestral de accesos y desactivación inmediata al egreso.
- Sesiones revocables ante sospecha: cerrar sesiones de Microsoft 365, VPN y equipo.
- Cuenta de emergencia documentada, con MFA física y custodia dual.

```powershell
whoami
whoami /groups
whoami /priv
Get-LocalUser | Select-Object Name, Enabled, LastLogon, PasswordRequired
```

## 2. Antivirus, EDR y Defender

| Capacidad | Antivirus tradicional | EDR |
|---|---|---|
| Detección por firma | Sí | Sí, complementaria |
| Comportamiento | Limitado | Sí, correlación de procesos |
| Visibilidad | Archivo y alerta | Proceso, red, registro, memoria |
| Respuesta | Cuarentena | Aislar equipo, matar proceso, investigar |
| Detección de técnicas | Baja | Alta, mapeada a ATT&CK |
| Operación | Autónoma | Requiere consola y analista |

Microsoft Defender Antivirus viene incluido en Windows 11. Defender for Endpoint agrega EDR, investigación y respuesta, pero requiere licencia. Tener Defender activo no reemplaza parches, MFA ni respaldo.

### Verificación de estado

```powershell
Get-MpComputerStatus |
  Select-Object AMServiceEnabled, AntivirusEnabled, RealTimeProtectionEnabled,
    BehaviorMonitorEnabled, IsTamperProtected, AntivirusSignatureVersion,
    AntivirusSignatureLastUpdated, QuickScanStartTime, FullScanStartTime

Get-MpPreference |
  Select-Object MAPSReporting, CloudBlockLevel, EnableControlledFolderAccess,
    ExclusionPath, ExclusionProcess

Get-MpThreatDetection | Select-Object -First 20
Get-MpThreat | Select-Object ThreatName, SeverityID, IsActive, DidThreatExecute
```

| Campo | Interpretación |
|---|---|
| `AMServiceEnabled` | Servicio antimalware en ejecución |
| `AntivirusEnabled` | Protección antivirus habilitada |
| `RealTimeProtectionEnabled` | Análisis en tiempo real |
| `IsTamperProtected` | Protección contra cambios no autorizados |
| `AntivirusSignatureLastUpdated` | Fecha de firmas; debe ser reciente |
| `QuickScanStartTime` | Último análisis rápido |
| `ExclusionPath` | Rutas excluidas; deben estar justificadas |

### Operaciones defensivas

```powershell
Update-MpSignature
Start-MpScan -ScanType QuickScan
Start-MpScan -ScanType FullScan
Get-WinEvent -LogName 'Microsoft-Windows-Windows Defender/Operational' -MaxEvents 50 |
  Where-Object Id -in 1116, 1117, 5001, 5007
```

| Evento | Significado |
|---|---|
| 1116 | Malware detectado |
| 1117 | Acción aplicada al malware |
| 5001 | Protección en tiempo real desactivada |
| 5007 | Configuración de Defender modificada |

Nunca se agregan exclusiones para "que funcione más rápido". Una exclusión reduce la protección y debe tener justificación, alcance limitado y revisión. Tampoco se desactiva la protección en tiempo real para instalar software; se usa una VM aislada o se solicita excepción formal.

### ASR y acceso controlado a carpetas

Las reglas ASR (Attack Surface Reduction, reducción de superficie de ataque) bloquean comportamientos típicos de malware, como macros que ejecutan procesos o scripts ofuscados. Se administran por GPO, Intune o PowerShell. El acceso controlado a carpetas protege documentos contra cambios no autorizados.

```powershell
Get-MpPreference |
  Select-Object AttackSurfaceReductionRules_Ids, AttackSurfaceReductionRules_Actions,
    EnableControlledFolderAccess, ControlledFolderAccessProtectedFolders
```

No se habilitan todas las reglas en modo bloqueo sin pruebas: pueden romper aplicaciones legítimas. Se despliega en auditoría, se revisan eventos y luego se pasa a bloqueo por fases.

## 3. Firewall de Windows

Windows Defender Firewall filtra por perfil de red: Dominio, Privada y Pública. La configuración debe denegar entrada por defecto y permitir solo lo necesario.

```powershell
Get-NetFirewallProfile |
  Select-Object Name, Enabled, DefaultInboundAction, DefaultOutboundAction,
    LogAllowed, LogBlocked, LogFileName

Get-NetFirewallRule -Enabled True -Direction Inbound |
  Select-Object DisplayName, Action, Profile | Sort-Object DisplayName

Get-NetFirewallRule -Enabled True -Direction Inbound -Action Allow |
  Where-Object Profile -eq 'Public' |
  Select-Object DisplayName, Profile
```

| Perfil | Cuándo se aplica | Política esperada |
|---|---|---|
| Dominio | Equipo unido al dominio y controlador accesible | Entrada bloqueada salvo servicios gestionados |
| Privada | Red doméstica u oficina de confianza | Entrada limitada a descubrimiento y compartición aprobados |
| Pública | Wi-Fi de aeropuerto, hotel, cafetería | Entrada bloqueada, sin descubrimiento |

Una regla de ejemplo, acotada al perfil de dominio y a un origen:

```powershell
New-NetFirewallRule -DisplayName "HTTPS interno solo dominio" `
  -Direction Inbound -Protocol TCP -LocalPort 443 -Action Allow `
  -Profile Domain -RemoteAddress 192.168.10.0/24
```

Advertencia: no se crean reglas `Allow` para `Any` en el perfil Público. Toda regla nueva se documenta con propósito, origen, puerto y fecha de revisión. Para diagnóstico se usa `Test-NetConnection`, no se apaga el firewall.

```powershell
Test-NetConnection -ComputerName 192.168.10.50 -Port 443
Get-NetTCPConnection -State Listen | Sort-Object LocalPort
```

## 4. Parches y actualizaciones

Un parche corrige una vulnerabilidad conocida. La prioridad se basa en explotación activa, exposición, criticidad del activo y facilidad de mitigación. El catálogo KEV de CISA y el CVSS ayudan a ordenar, pero no reemplazan el contexto.

| Fuente | Qué aporta | Uso |
|---|---|---|
| Windows Update | Parches de sistema | Todos los equipos |
| WSUS | Aprobación centralizada | Redes con dominio |
| Intune | Despliegue y reporte en la nube | Flotas híbridas |
| Catálogo Microsoft Update | Controladores y productos | Casos específicos |
| Fabricantes | BIOS, firmware, drivers | Modelos concretos |
| Navegadores y apps | Terceros | Actualización automática |

```powershell
Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 10
Get-CimInstance Win32_OperatingSystem |
  Select-Object Caption, Version, BuildNumber, LastBootUpTime
Get-CimInstance Win32_QuickFixEngineering |
  Where-Object InstalledOn -gt (Get-Date).AddDays(-30)
```

Estrategia recomendada: anillo piloto con 5–10 % de equipos, validación de aplicaciones críticas, despliegue general y reporte de cumplimiento. "Patch Tuesday" es el segundo martes de cada mes en Microsoft, pero los parches urgentes salen fuera de ciclo. Un equipo apagado no se actualiza: se monitorea el cumplimiento y se fuerza el reinicio en ventana.

No se reinicia el equipo de un usuario sin aviso. No se instala un parche de firmware sin respaldo y alimentación estable. No se asume que "Windows Update dice al día" cubre aplicaciones de terceros.

## 5. Mínimo privilegio y control de acceso

| Modelo | Base | Ejemplo |
|---|---|---|
| DAC | Dueño del recurso decide | Permisos NTFS |
| MAC | Política del sistema | Integridad de Windows, SELinux |
| RBAC | Rol del usuario | Grupo "Finanzas" con acceso a su carpeta |
| ABAC | Atributos y contexto | Acceso según dispositivo y ubicación |

AAA significa autenticación (quién eres), autorización (qué puedes hacer) y accounting (qué hiciste). Los tres deben existir: una cuenta sin registro es un punto ciego.

### Auditoría de privilegios

```powershell
$adminSID = 'S-1-5-32-544'
$grupoAdmin = Get-LocalGroup | Where-Object { $_.SID.Value -eq $adminSID }
Get-LocalGroupMember -Group $grupoAdmin.Name

Get-LocalGroup | ForEach-Object {
  $g = $_
  Get-LocalGroupMember -Group $g.Name -ErrorAction SilentlyContinue |
    Select-Object @{n='Grupo';e={$g.Name}}, Name, ObjectClass
}

Get-SmbShare | Select-Object Name, Path
Get-SmbShareAccess -Name 'Datos$'
Get-Acl 'C:\Datos\Finanzas' | Format-List
icacls 'C:\Datos\Finanzas'
```

Controles: usuario estándar para el trabajo diario, administrador local solo cuando se justifica, LAPS (Local Administrator Password Solution) para contraseñas locales únicas, UAC activo, cuentas de servicio con permisos mínimos y revisión de membresías. `Get-LocalGroupMember` puede variar el nombre del grupo según el idioma; la búsqueda por SID evita depender de "Administrators" o "Administradores".

### NTFS y recursos compartidos

El permiso efectivo de un recurso de red combina el permiso compartido y el NTFS; gana el más restrictivo. Se recomienda:

- Permiso compartido amplio controlado por grupo.
- NTFS granular y auditable.
- Acceso por grupo, no por usuario.
- Retirar `Everyone` y `Users` de carpetas sensibles.
- Revisar herencia y permisos explícitos.

## 6. Cifrado y BitLocker

El cifrado protege datos en reposo si el equipo se pierde o el disco se extrae. No protege contra un usuario que ya inició sesión ni contra malware que opera con su cuenta.

| Estado | Protección | Uso |
|---|---|---|
| En tránsito | TLS, VPN, SSH | Red |
| En reposo | BitLocker, EFS, cifrado de base de datos | Disco y archivos |
| En uso | Control de acceso, DLP, memoria protegida | Sesión activa |
| En respaldo | Cifrado del repositorio | Copias |

BitLocker usa TPM para sellar la clave y permite factores adicionales. En Windows 11 Pro/Enterprise se gestiona con `manage-bde`, panel de control, Intune o GPO. La clave de recuperación debe resguardarse en Active Directory o Entra ID antes de habilitar el cifrado.

```powershell
Get-BitLockerVolume |
  Select-Object MountPoint, VolumeStatus, ProtectionStatus, EncryptionPercentage,
    EncryptionMethod, KeyProtector

manage-bde -status C:
Get-Tpm | Select-Object TpmPresent, TpmReady, TpmEnabled, TpmActivated, TpmOwned
```

Habilitación controlada en un equipo de laboratorio:

```powershell
# Requiere TPM y aprobación; respaldar la clave antes de cifrar
Add-BitLockerKeyProtector -MountPoint "C:" -RecoveryPasswordProtector
Get-BitLockerVolume -MountPoint "C:" | Select-Object -ExpandProperty KeyProtector
Enable-BitLocker -MountPoint "C:" -EncryptionMethod XtsAes256 -UsedSpaceOnly -TpmProtector
```

En entornos corporativos, la clave se respalda en Entra ID o AD DS. `BackupToAAD-BitLockerKeyProtector` se usa en equipos unidos a Entra; en dominio, la GPO de escrow. Sin clave de recuperación, un cambio de firmware o de placa puede dejar el disco inaccesible.

Advertencias: no se cifra un equipo sin respaldo; no se suspende BitLocker de forma permanente para "evitar problemas"; no se guarda la clave en el mismo equipo; no se comparte la clave por correo. Para actualizar BIOS o firmware se usa `Suspend-BitLocker` y se reanuda al terminar.

## 7. Protección de datos, USB y correo

### Clasificación y DLP

| Nivel | Ejemplo | Control |
|---|---|---|
| Público | Catálogo web | Sin restricción especial |
| Interno | Manuales, políticas | Acceso corporativo |
| Confidencial | Contratos, facturación | Grupo, cifrado, DLP |
| Restringido | Datos personales, nómina | Necesidad de saber, auditoría |

DLP (Data Loss Prevention, prevención de pérdida de datos) detecta y bloquea el envío de información sensible por correo, SharePoint, Teams o dispositivos. Requiere clasificación previa y reglas probadas; una DLP mal configurada bloquea negocio sin proteger nada.

### USB y dispositivos extraíbles

- Política: solo medios corporativos y cifrados.
- Bloqueo de instalación de dispositivos no autorizados por GPO/Intune.
- BitLocker To Go para USB corporativos.
- Análisis antimalware antes de abrir archivos.
- Prohibido conectar dispositivos encontrados.
- Registro y revisión de eventos de conexión.

```powershell
Get-Disk | Where-Object BusType -eq 'USB' |
  Select-Object Number, FriendlyName, Size, OperationalStatus
Get-PnpDevice -Class USB | Where-Object Status -eq 'OK' |
  Select-Object FriendlyName, InstanceId
```

### Correo

SPF, DKIM y DMARC reducen la suplantación de dominio. SPF autoriza servidores de envío; DKIM firma el mensaje; DMARC alinea ambos con el dominio visible y define política. Se implementa en modo monitoreo, se revisan reportes y se avanza a cuarentena o rechazo.

| Registro | Función | Ejemplo |
|---|---|---|
| SPF | Autoriza IP de envío | `v=spf1 include:... -all` |
| DKIM | Firma criptográfica | Selector publicado por el proveedor |
| DMARC | Política y reporte | `v=DMARC1; p=quarantine; rua=mailto:...` |

En Microsoft 365 se suman Safe Links, Safe Attachments, anti-phishing, etiquetas de externo y botón de reporte. El filtrado no elimina el riesgo: el usuario sigue siendo el sensor más cercano.

## 8. Caso de uso empresarial

**Situación**: se pierde una laptop de la gerencia comercial con información de clientes. El usuario informa por teléfono.

**Diagnóstico y acciones**:

1. Registrar hora, usuario, modelo y último uso conocido.
2. Verificar en Entra/Intune si el equipo está cifrado con BitLocker y si la clave está resguardada.
3. Revocar sesiones y restablecer la contraseña de la cuenta.
4. Iniciar borrado remoto si el equipo está gestionado y conectado.
5. Revisar accesos recientes y reglas de buzón.
6. Evaluar si había datos personales y activar el protocolo de privacidad.
7. Documentar el incidente y notificar según política.

**Verificación**: `Get-BitLockerVolume` en el inventario muestra `ProtectionStatus: On`; la clave está en Entra/AD; las sesiones antiguas fueron revocadas; el acceso a datos confidenciales quedó restringido.

## 9. Diagnóstico de problemas

| Síntoma | Comprobación | Causa probable | Acción |
|---|---|---|---|
| Defender deshabilitado | `Get-MpComputerStatus` | GPO, malware o manipulación | Revisar política, EDR y eventos 5001 |
| Firewall apagado | `Get-NetFirewallProfile` | Configuración manual o GPO | Reactivar y auditar cambio |
| BitLocker sin protección | `Get-BitLockerVolume` | Cifrado pausado o TPM | Resolver TPM y reanudar |
| Clave de recuperación ausente | Consola de Entra/AD | Escrow no configurado | Configurar escrow antes de cifrar |
| Parches atrasados | `Get-HotFix` | Equipo apagado o WSUS | Forzar actualización y reportar |
| USB no permitido | Eventos de dispositivo | Política de control | Solicitar excepción o usar medio corporativo |
| Correo legítimo bloqueado | Cuarentena, SPF/DKIM | Regla agresiva o mala configuración | Ajustar y documentar |
| Usuario con admin local | Auditoría de grupos | Configuración heredada | Retirar y usar elevación controlada |

## 10. Buenas prácticas

- Línea base documentada por tipo de equipo.
- Defender activo, actualizado y con tamper protection.
- Firewall activo en Dominio, Privada y Pública.
- BitLocker con clave resguardada y prueba de recuperación.
- Parches en anillos, con reporte de cumplimiento.
- Cuenta estándar y administrador separado; LAPS donde aplique.
- Aplicaciones solo desde fuentes aprobadas.
- USB controlado y cifrado.
- Correo con SPF, DKIM, DMARC y botón de reporte.
- Revisión trimestral de privilegios y accesos.

## 11. Errores que debe evitar un profesional

- Desactivar Defender o firewall para resolver un problema de instalación.
- Agregar exclusiones amplias sin justificación.
- Cifrar un equipo sin verificar el respaldo de la clave.
- Guardar la clave de recuperación en el escritorio o en el correo.
- Usar la cuenta administrativa para navegar y leer correo.
- Creer que BitLocker protege datos mientras la sesión está abierta.
- Aplicar todas las reglas ASR en bloqueo sin piloto.
- Ignorar aplicaciones de terceros al medir parches.
- Compartir capturas con datos personales en tickets abiertos.

## 12. Ejemplo práctico guiado

**Objetivo**: generar una línea base de seguridad de un endpoint sin modificar su configuración.

```powershell
$salida = "C:\Temp\baseline-$env:COMPUTERNAME.txt"
New-Item -ItemType Directory -Path C:\Temp -Force | Out-Null

"== Equipo ==" | Out-File $salida
Get-ComputerInfo | Select-Object CsName, WindowsProductName, OsVersion, OsBuildNumber |
  Format-List | Out-File $salida -Append

"== Defender ==" | Out-File $salida -Append
Get-MpComputerStatus |
  Select-Object AntivirusEnabled, RealTimeProtectionEnabled, IsTamperProtected,
    AntivirusSignatureVersion, AntivirusSignatureLastUpdated |
  Format-List | Out-File $salida -Append

"== Firewall ==" | Out-File $salida -Append
Get-NetFirewallProfile |
  Select-Object Name, Enabled, DefaultInboundAction, DefaultOutboundAction |
  Format-Table -AutoSize | Out-File $salida -Append

"== BitLocker ==" | Out-File $salida -Append
Get-BitLockerVolume |
  Select-Object MountPoint, VolumeStatus, ProtectionStatus, EncryptionMethod |
  Format-Table -AutoSize | Out-File $salida -Append

"== Parches ==" | Out-File $salida -Append
Get-HotFix | Sort-Object InstalledOn -Descending |
  Select-Object -First 10 HotFixID, InstalledOn |
  Format-Table -AutoSize | Out-File $salida -Append

"== Administradores locales ==" | Out-File $salida -Append
$adminSID = 'S-1-5-32-544'
$grupoAdmin = Get-LocalGroup | Where-Object { $_.SID.Value -eq $adminSID }
Get-LocalGroupMember -Group $grupoAdmin.Name |
  Format-Table -AutoSize | Out-File $salida -Append

Get-Content $salida
```

**Resultado esperado**: un archivo de texto con estado de Defender, firewall, BitLocker, parches y administradores. No se cambia nada; si falta un dato, se documenta como hallazgo, no se corrige sin ticket.

**Verificación**: comparar el resultado con la línea base de Andes Soluciones. Un `ProtectionStatus: Off`, un perfil de firewall deshabilitado o un administrador inesperado genera una tarea de remediación.

## 13. Preguntas de repaso

1. ¿Por qué no se recomienda rotar contraseñas sin evidencia de compromiso?
2. ¿Qué diferencia hay entre antivirus y EDR?
3. ¿Qué significa `IsTamperProtected` en Defender?
4. ¿Qué perfil de firewall se aplica en una red Wi-Fi pública?
5. ¿Cómo se prioriza un parche?
6. ¿Qué es LAPS y qué problema resuelve?
7. ¿Qué diferencia hay entre permiso compartido y NTFS?
8. ¿Dónde debe resguardarse la clave de recuperación de BitLocker?
9. ¿Qué protege BitLocker y qué no protege?
10. ¿Qué registros de correo reducen la suplantación de dominio?

## Referencias

- [Microsoft Defender Antivirus in Windows](https://learn.microsoft.com/en-us/defender-endpoint/microsoft-defender-antivirus-windows) — Documentación oficial. Consultado: 2026-12-11.
- [Get-MpComputerStatus](https://learn.microsoft.com/en-us/powershell/module/defender/get-mpcomputerstatus) — Documentación oficial. Consultado: 2026-12-11.
- [BitLocker overview](https://learn.microsoft.com/en-us/windows/security/operating-system-security/data-protection/bitlocker/) — Documentación oficial. Consultado: 2026-12-11.
- [Windows Defender Firewall documentation](https://learn.microsoft.com/en-us/windows/security/operating-system-security/network-security/windows-firewall/) — Documentación oficial. Consultado: 2026-12-11.
- [NIST SP 800-63B: Digital Identity Guidelines](https://pages.nist.gov/800-63-4/sp800-63b.html) — Documentación oficial. Consultado: 2026-12-11.
- [CISA Known Exploited Vulnerabilities Catalog](https://www.cisa.gov/known-exploited-vulnerabilities-catalog) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft LAPS overview](https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft 365 anti-phishing protection](https://learn.microsoft.com/en-us/microsoft-365/security/office-365-security/anti-phishing-protection) — Documentación oficial. Consultado: 2026-12-11.
- [NIST Privacy Framework](https://www.nist.gov/privacy-framework) — Documentación oficial. Consultado: 2026-12-11.
