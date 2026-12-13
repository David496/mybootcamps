# Laboratorio 03 — Estación de trabajo Windows para Andes Soluciones

## 1. Objetivo

Instalar, configurar, asegurar y documentar una estación de trabajo Windows 11 Pro para una nueva colaboradora de Contabilidad de Andes Soluciones S.A.C. El laboratorio integra particiones, controladores, usuarios, permisos NTFS, recurso compartido SMB, impresora, Escritorio remoto, diagnóstico de arranque y herramientas de eventos y políticas.

Al finalizar, el estudiante debe entregar una estación funcional y un informe técnico con evidencias verificables.

## 2. Escenario empresarial

Andes Soluciones S.A.C. tiene 80 usuarios, dominio `andes.local`, red principal `192.168.10.0/24` y controlador de dominio `SRV-DC01` en `192.168.10.10`. La analista `jperez` se incorpora al área de Contabilidad. La política corporativa exige:

- Windows 11 Pro actualizado.
- Disco de sistema GPT con particiones UEFI.
- Cuenta nominativa con contraseña temporal y cambio en el primer inicio.
- Acceso al recurso `Contabilidad` con permiso Modificar.
- Impresora del área instalada.
- Escritorio remoto habilitado solo para soporte y solo desde la red interna.
- Defender y Firewall activos.
- BitLocker habilitado en equipos portátiles, con clave custodiada fuera del equipo.

En el laboratorio se simula el dominio con un equipo standalone. Los grupos locales `Contabilidad` y `Soporte` representan los grupos de Active Directory. Si el estudiante dispone de un dominio de pruebas, puede usar `ANDES\Contabilidad` y `ANDES\soporte01`.

## 3. Requisitos

**Hardware del host:**

- CPU con virtualización habilitada (VT-x/AMD-V).
- 16 GB de RAM mínimo; 8 GB asignados a la VM y 8 GB al host.
- 100 GB libres en disco.
- Conexión a Internet para actualizaciones.

**Software:**

- Windows 11 Pro ISO oficial de 64 bits.
- Hyper-V, VMware Workstation o VirtualBox con soporte de TPM 2.0 y UEFI.
- Herramientas de integración del hipervisor.
- Navegador y cliente de correo para pruebas.

**Red:**

- Adaptador NAT o red interna del hipervisor.
- Salida a Internet para Windows Update.
- Opcional: segunda VM cliente para probar SMB y RDP.

## 4. Topología del laboratorio

```mermaid
flowchart LR
  HOST[Equipo anfitrión 16 GB] --> VM1[VM Windows 11 Pro<br/>WS-CONT-04<br/>192.168.10.104]
  HOST --> VM2[VM cliente opcional<br/>WS-CLIENTE<br/>192.168.10.105]
  VM1 -->|SMB 445| VM2
  VM2 -->|RDP 3389| VM1
  VM1 -->|Windows Update| NET[Internet]
  VM1 -.->|Simula dominio| SRV[SRV-DC01<br/>192.168.10.10]
```

Si solo se dispone de una VM, las pruebas SMB y RDP se realizan contra `localhost` y se documenta la limitación. La prueba RDP completa requiere una segunda VM o un equipo cliente.

## 5. Preparación y seguridad

1. Crear una carpeta `D:\Lab03` en el host para ISO, capturas e informes.
2. Verificar que el host tenga al menos 100 GB libres.
3. No usar datos personales ni cuentas reales dentro de la VM.
4. Anotar la clave de recuperación de BitLocker en un archivo fuera de la VM.
5. Realizar las pruebas destructivas solo sobre discos virtuales.
6. Al terminar, apagar y eliminar la VM o restaurar la instantánea inicial.

## 6. Procedimiento paso a paso

### Paso 1 — Crear la máquina virtual

En Hyper-V (PowerShell como administrador):

```powershell
New-VM -Name "WS-CONT-04" -MemoryStartupBytes 8GB -Generation 2 -NewVHDPath "D:\Lab03\WS-CONT-04.vhdx" -NewVHDSizeBytes 80GB
Set-VM -Name "WS-CONT-04" -ProcessorCount 4
Set-VM -Name "WS-CONT-04" -DynamicMemory -MemoryMinimumBytes 4GB -MemoryMaximumBytes 8GB
Set-VMKeyProtector -VMName "WS-CONT-04" -NewLocalKeyProtector
Enable-VMTPM -VMName "WS-CONT-04"
Set-VMFirmware -VMName "WS-CONT-04" -EnableSecureBoot On
Set-VMFirmware -VMName "WS-CONT-04" -SecureBootTemplate "MicrosoftWindows"
Add-VMDvdDrive -VMName "WS-CONT-04" -Path "D:\Lab03\Win11_24H2_Spanish_x64.iso"
Start-VM -Name "WS-CONT-04"
```

En VMware o VirtualBox, habilitar UEFI, TPM 2.0, 4 vCPU, 8 GB de RAM y disco de 80 GB. Conectar la ISO y arrancar.

**Verificación:** la VM muestra el logo de Windows y el instalador inicia en modo UEFI.

### Paso 2 — Instalar Windows 11 Pro

1. Elegir idioma `Español (España)` o `Español (Latinoamérica)`, formato de hora y teclado.
2. Seleccionar “Instalar ahora”.
3. Si no hay clave, elegir “No tengo clave de producto”.
4. Seleccionar Windows 11 Pro y aceptar los términos.
5. Elegir “Personalizada: instalar solo Windows (avanzado)”.
6. Eliminar todas las particiones hasta dejar espacio sin asignar.
7. Seleccionar el espacio sin asignar y continuar.
8. Esperar la instalación y el reinicio.

**Verificación:** el instalador crea cuatro particiones (EFI, MSR, Windows y Recovery) y Windows inicia el OOBE.

### Paso 3 — Configuración inicial

1. Región: Perú. Teclado: Español (Latinoamérica).
2. Configurar red. Si el hipervisor ofrece Internet, conectar.
3. En Pro, elegir “Configurar para trabajo o escuela” y la opción de dominio si está disponible; para el laboratorio se puede crear una cuenta local.
4. Crear la cuenta administrativa `soporte` con contraseña compleja temporal.
5. Denegar telemetría opcional y servicios no necesarios según la política de laboratorio.
6. Cambiar el nombre del equipo a `WS-CONT-04`.
7. Reiniciar.

```powershell
Rename-Computer -NewName "WS-CONT-04" -Restart
```

**Verificación:** `hostname` devuelve `WS-CONT-04` y `winver` muestra Windows 11 Pro.

### Paso 4 — Controladores y actualizaciones

1. Instalar las herramientas de integración del hipervisor.
2. Ejecutar Windows Update hasta que no queden actualizaciones por instalar.
3. Revisar actualizaciones opcionales de controladores.
4. Reiniciar las veces necesarias.
5. Registrar las versiones instaladas.

```powershell
Get-ComputerInfo | Select-Object CsName, WindowsProductName, WindowsVersion, OsBuildNumber
Get-PnpDevice | Where-Object Status -ne "OK" | Select-Object Status, Class, FriendlyName
Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 10
```

**Verificación:** no hay dispositivos con error y el historial de actualizaciones muestra las últimas instaladas.

### Paso 5 — Crear la partición de datos

Opción A: reducir la unidad C:.

```powershell
Get-Partition -DriveLetter C | Select-Object Size, SizeRemaining
Resize-Partition -DriveLetter C -Size 45GB
New-Partition -DiskNumber 0 -UseMaximumSize -DriveLetter D
Format-Volume -DriveLetter D -FileSystem NTFS -NewFileSystemLabel "Datos" -Confirm:$false
```

Opción B: agregar un segundo disco virtual de 20 GB e inicializarlo en GPT.

```powershell
Get-Disk
Initialize-Disk -Number 1 -PartitionStyle GPT
New-Partition -DiskNumber 1 -UseMaximumSize -DriveLetter D
Format-Volume -DriveLetter D -FileSystem NTFS -NewFileSystemLabel "Datos" -Confirm:$false
```

**Verificación:** `Get-Volume` muestra C: y D: en NTFS y `Get-Disk` muestra GPT.

### Paso 6 — Usuarios y grupos

```powershell
New-LocalGroup -Name "Contabilidad" -Description "Acceso a recursos de contabilidad"
New-LocalGroup -Name "Soporte" -Description "Soporte técnico de Andes"
New-LocalUser -Name "jperez" -FullName "Jorge Pérez" -Description "Analista de contabilidad" -NoPassword
Add-LocalGroupMember -Group "Contabilidad" -Member "jperez"
Add-LocalGroupMember -Group "Usuarios" -Member "jperez"
Add-LocalGroupMember -Group "Soporte" -Member "soporte"
Get-LocalGroupMember -Group "Contabilidad"
```

Asignar contraseña temporal:

```powershell
$clave = Read-Host -AsSecureString "Contraseña temporal para jperez"
Set-LocalUser -Name "jperez" -Password $clave
```

Configurar cambio obligatorio en el siguiente inicio:

```powershell
Set-LocalUser -Name "jperez" -PasswordNeverExpires $false
net user jperez /logonpasswordchg:yes
```

**Verificación:** `Get-LocalUser` muestra `jperez` habilitado y `Get-LocalGroupMember` lo lista en `Contabilidad` y `Usuarios`.

### Paso 7 — Carpetas y permisos NTFS

```powershell
New-Item -ItemType Directory -Path "D:\Contabilidad" -Force
New-Item -ItemType Directory -Path "D:\Contabilidad\2026" -Force
New-Item -ItemType Directory -Path "D:\Contabilidad\Plantillas" -Force
icacls "D:\Contabilidad" /inheritance:r
icacls "D:\Contabilidad" /grant "Administradores:(OI)(CI)F"
icacls "D:\Contabilidad" /grant "SYSTEM:(OI)(CI)F"
icacls "D:\Contabilidad" /grant "Contabilidad:(OI)(CI)M"
icacls "D:\Contabilidad" /grant "Soporte:(OI)(CI)R"
```

Crear un archivo de prueba y validar:

```powershell
"Prueba de acceso" | Out-File "D:\Contabilidad\2026\prueba.txt"
icacls "D:\Contabilidad"
Get-Acl "D:\Contabilidad" | Select-Object Owner, AccessToString
```

**Verificación:** `Contabilidad` tiene Modificar, `Soporte` solo Lectura y no hay denegaciones explícitas. Probar con `jperez` creando un archivo y con `soporte` intentando modificarlo; el segundo debe fallar.

### Paso 8 — Recurso compartido SMB

```powershell
New-SmbShare -Name "Contabilidad" -Path "D:\Contabilidad" -ChangeAccess "Contabilidad" -ReadAccess "Soporte"
Get-SmbShare -Name "Contabilidad"
Get-SmbShareAccess -Name "Contabilidad"
```

Probar desde la misma VM o desde la VM cliente:

```cmd
net use Z: \\WS-CONT-04\Contabilidad /user:WS-CONT-04\jperez *
dir Z:\
echo Prueba > Z:\2026\smb.txt
net use Z: /delete
```

**Verificación:** la unidad Z: se mapea, el archivo se crea y `Get-SmbShareAccess` muestra los grupos correctos.

### Paso 9 — Impresora

1. Instalar la impresora local “Microsoft Print to PDF” si no está presente.
2. Compartirla como `PDF-Contabilidad`.
3. Conectarla desde el cliente o desde la misma VM.

```powershell
Add-Printer -Name "PDF-Contabilidad" -DriverName "Microsoft Print To PDF" -PortName "PORTPROMPT:"
Set-Printer -Name "PDF-Contabilidad" -Shared $true -ShareName "PDF-Contabilidad"
Get-Printer | Select-Object Name, DriverName, PortName, Shared, PrinterStatus
```

Conexión desde otro equipo:

```powershell
Add-Printer -ConnectionName "\\WS-CONT-04\PDF-Contabilidad"
```

Imprimir una página de prueba desde Bloc de notas. Guardar el PDF en `D:\Contabilidad\2026`.

**Verificación:** la cola muestra el trabajo completado y el PDF se genera.

### Paso 10 — Escritorio remoto

```powershell
Add-LocalGroupMember -Group "Usuarios de escritorio remoto" -Member "soporte"
Set-ItemProperty -Path "HKLM:\System\CurrentControlSet\Control\Terminal Server" -Name "fDenyTSConnections" -Value 0
Enable-NetFirewallRule -Name "RemoteDesktop-UserMode-In-TCP"
Get-NetFirewallRule -Name "RemoteDesktop-UserMode-In-TCP" | Select-Object DisplayName, Enabled
Test-NetConnection -ComputerName localhost -Port 3389
```

Desde la VM cliente:

```cmd
mstsc /v:192.168.10.104
```

Iniciar sesión con `soporte`. Verificar en el equipo destino:

```powershell
Get-WinEvent -LogName Security -FilterXPath "*[System[(EventID=4624)]]" -MaxEvents 5
```

**Verificación:** la sesión RDP se establece y el evento 4624 registra el inicio. Si solo hay una VM, documentar que la prueba se limitó al puerto y a la regla de firewall.

### Paso 11 — Diagnóstico del sistema

```cmd
sfc /scannow
DISM /Online /Cleanup-Image /CheckHealth
DISM /Online /Cleanup-Image /ScanHealth
chkdsk C: /scan
reagentc /info
bcdedit /enum
```

**Verificación:** SFC no reporta violaciones, DISM informa imagen saludable, `chkdsk /scan` no encuentra errores, WinRE está habilitado y BCD muestra una entrada válida.

### Paso 12 — Eventos, políticas y seguridad

```powershell
Get-WinEvent -LogName System -MaxEvents 20 | Select-Object TimeCreated, Id, LevelDisplayName, ProviderName
gpresult /r
gpresult /h C:\Lab03\gpresult.html /f
Get-MpComputerStatus | Select-Object AntivirusEnabled, RealTimeProtectionEnabled, AntivirusSignatureLastUpdated
Get-NetFirewallProfile | Select-Object Name, Enabled
powercfg /batteryreport /output "C:\Lab03\battery.html"
```

**Verificación:** el informe de políticas se genera, Defender está activo y los tres perfiles de firewall están habilitados. En una máquina virtual sin batería, `powercfg /batteryreport` puede indicar que no se detectó una batería; en ese caso se documenta la limitación y se ejecuta el comando en una laptop física.

### Paso 13 — Documentación y entrega

Crear `D:\Lab03\informe.md` con:

- Nombre del equipo, edición, versión y fecha.
- Tabla de particiones y volúmenes.
- Usuarios, grupos y permisos.
- Ruta UNC, permisos SMB y resultado de la prueba.
- Impresora instalada y prueba de impresión.
- Estado de RDP, firewall y Defender.
- Resultado de SFC, DISM, chkdsk y reagentc.
- Eventos relevantes y conclusión.
- Capturas de pantalla.

## 7. Resultados esperados y criterios de verificación

| Criterio | Comando o evidencia | Resultado esperado |
|---|---|---|
| Windows 11 Pro instalado | `winver`, `Get-ComputerInfo` | Edición Pro, compilación actual |
| Disco GPT y cuatro particiones | `Get-Disk`, `Get-Partition` | GPT, ESP/MSR/Windows/Recovery |
| Volumen D: NTFS | `Get-Volume` | D: con etiqueta Datos |
| Usuario y grupos | `Get-LocalUser`, `Get-LocalGroupMember` | `jperez` en Contabilidad |
| Permisos NTFS | `icacls` | Contabilidad Modificar, Soporte Lectura |
| Recurso SMB | `Get-SmbShare`, `net use` | Z: mapeada y escritura correcta |
| Impresora | `Get-Printer`, PDF generado | Cola completada |
| RDP | `Test-NetConnection`, `mstsc` | Puerto 3389 y sesión válida |
| Integridad | `sfc`, `DISM`, `chkdsk` | Sin errores |
| Seguridad | `Get-MpComputerStatus`, firewall | Defender y firewall activos |
| Documentación | `C:\Lab03\informe.md` | Informe completo |

## 8. Errores frecuentes y solución

| Error | Causa | Solución |
|---|---|---|
| La VM no arranca la ISO | Orden de arranque o Secure Boot | Revisar firmware de la VM y el DVD |
| TPM no disponible | VM sin TPM o sin clave | `Enable-VMTPM` y protector local |
| No se puede crear D: | No hay espacio no asignado contiguo | Reducir C: o agregar disco |
| `icacls` deniega acceso | Grupo o nombre mal escrito | Usar `whoami /groups` y validar nombre |
| `net use` error 53 | Nombre no resuelve o SMB no accesible | Probar IP y puerto 445 |
| Error 5 al compartir | Falta elevación | Ejecutar PowerShell como administrador |
| RDP rechaza la conexión | Usuario no autorizado o firewall | Agregar a grupo y habilitar regla |
| SFC no repara | Imagen dañada | Ejecutar DISM y revisar CBS.log |
| chkdsk no puede bloquear C: | Volumen en uso | Programar al reiniciar o usar `/scan` |

## 9. Entregables

1. Informe técnico `informe.md` con todas las secciones.
2. Captura de `Get-Disk` y `Get-Volume`.
3. Salida de `icacls` y `Get-SmbShareAccess`.
4. PDF de prueba de impresión.
5. Captura de la sesión RDP o del puerto 3389.
6. Informe HTML de `gpresult`.
7. Salida de SFC, DISM y chkdsk.
8. Reflexión de tres párrafos: qué funcionó, qué falló y qué cambiaría en una instalación real.

## 10. Limpieza y consideraciones de seguridad

- Apagar y eliminar la VM o restaurar la instantánea.
- Borrar las contraseñas temporales de archivos locales.
- No conservar la clave de recuperación de BitLocker dentro de la VM.
- Eliminar los recursos compartidos de prueba si la VM se conserva.
- Documentar cualquier desviación respecto del procedimiento.
- No reutilizar la ISO ni las claves en equipos de producción sin autorización.

## Referencias

- [Windows 11 requisitos](https://learn.microsoft.com/es-es/windows/whats-new/windows-11-requirements) — Microsoft Learn. Consultado: 2026-12-11.
- [Hyper-V: TPM para máquinas virtuales](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/generation-2-virtual-machine-security-features) — Microsoft Learn. Consultado: 2026-12-11.
- [Particiones UEFI/GPT](https://learn.microsoft.com/es-es/windows-hardware/manufacture/desktop/configure-uefigpt-based-hard-drive-partitions) — Microsoft Learn. Consultado: 2026-12-11.
- [Compartir archivos con SMB](https://learn.microsoft.com/es-es/windows-server/storage/file-server/file-server-smb-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [Escritorio remoto](https://learn.microsoft.com/es-es/windows-server/remote/remote-desktop-services/welcome-to-rds) — Microsoft Learn. Consultado: 2026-12-11.
- [Reparar imagen de Windows](https://learn.microsoft.com/es-es/windows-hardware/manufacture/desktop/repair-a-windows-image) — Microsoft Learn. Consultado: 2026-12-11.
- [Microsoft Defender](https://learn.microsoft.com/es-es/defender-endpoint/microsoft-defender-antivirus-windows) — Microsoft Learn. Consultado: 2026-12-11.
