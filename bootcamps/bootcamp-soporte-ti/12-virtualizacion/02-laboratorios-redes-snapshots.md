# Lección 02 — Laboratorios, redes, snapshots y administración

## Introducción

Esta lección convierte los conceptos en un laboratorio operativo. Se crean máquinas virtuales en Hyper-V y VirtualBox, se configuran redes aisladas y NAT, se instalan Windows Server y Ubuntu Server, se implementan AD DS, DNS y DHCP, y se practican snapshots, clones y administración remota.

El objetivo es que el estudiante pueda repetir el procedimiento sin depender de una interfaz gráfica específica y que sepa qué comando ejecutar cuando algo falla.

## Objetivos

Al terminar la lección, el estudiante podrá:

- Instalar y verificar Hyper-V en Windows 11 Pro/Enterprise.
- Crear VM, discos y switches virtuales con PowerShell.
- Crear y operar VM con `VBoxManage`.
- Usar `vmrun` para tareas básicas en VMware Workstation.
- Configurar redes NAT, interna, externa y host-only.
- Instalar Windows Server 2022/2025 y Ubuntu Server 24.04 en VM.
- Implementar AD DS, DNS y DHCP para `andes.local`.
- Crear, restaurar y eliminar checkpoints y snapshots.
- Clonar VM completas y vinculadas, y preparar Windows con Sysprep.
- Administrar servidores virtuales con PowerShell Remoting, SSH y RDP.

## 1. Hipervisores y requisitos

| Hipervisor | Host | Requisito clave | CLI |
|---|---|---|---|
| Hyper-V | Windows 11 Pro/Enterprise, Windows Server | VT-x/AMD-V, SLAT, 4 GB RAM | PowerShell |
| VirtualBox | Windows, Linux, macOS | VT-x/AMD-V; Extension Pack para USB 3.0 y VRDP | `VBoxManage` |
| VMware Workstation | Windows, Linux | VT-x/AMD-V; licencia | `vmrun` |

En un equipo con 16 GB de RAM se puede montar el laboratorio de este módulo, pero se debe cerrar software pesado. Un host de 32 GB ofrece margen para pruebas y contenedores.

## 2. Hyper-V: instalación y red

### Instalar el rol

```powershell
Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All -All
```

Reiniciar. Verificar:

```powershell
Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
Get-VMHost
```

Si el rol no aparece, confirmar que la edición es Pro/Enterprise y que la virtualización está habilitada en UEFI/BIOS. Un antivirus o una política de grupo pueden impedir la instalación.

### Crear switches

```powershell
New-VMSwitch -Name "LAN-10" -SwitchType Internal
New-VMSwitch -Name "LAN-20" -SwitchType Internal
Get-VMSwitch
```

- **Internal:** conecta VM entre sí y con el host mediante `vEthernet (LAN-10)`.
- **Private:** solo VM, sin host. Se crea con `-SwitchType Private`.
- **External:** se vincula a una NIC física. Solo con autorización.

### NAT de laboratorio

```powershell
New-VMSwitch -Name "NAT-LAB" -SwitchType Internal
New-NetIPAddress -InterfaceAlias "vEthernet (NAT-LAB)" -IPAddress 172.20.10.1 -PrefixLength 24
New-NetNat -Name "NAT-LAB" -InternalIPInterfaceAddressPrefix 172.20.10.0/24
Get-NetNat
```

Las VM en `NAT-LAB` usan `172.20.10.1` como gateway, una IP `172.20.10.x` y DNS público o interno. Para publicar un servicio, agregar reglas de reenvío de puertos en el host. `Remove-NetNat -Name "NAT-LAB"` elimina la configuración.

No usar un switch externo hacia la LAN corporativa para un servidor DHCP de laboratorio. El riesgo de entregar direcciones a equipos reales es alto.

## 3. Hyper-V: crear y operar VM

```powershell
$vm = "SRV-DC01"
New-VM -Name $vm -Generation 2 -MemoryStartupBytes 4GB `
  -NewVHDPath "D:\VMs\$vm\$vm.vhdx" -NewVHDSizeBytes 60GB -SwitchName "LAN-10"
Set-VM -Name $vm -ProcessorCount 2 -StaticMemory
Set-VM -Name $vm -AutomaticStartAction Start -AutomaticStopAction ShutDown
Add-VMDvdDrive -VMName $vm -Path "D:\ISO\WindowsServer2022Eval.iso"
$dvd = Get-VMDvdDrive -VMName $vm
Set-VMFirmware -VMName $vm -FirstBootDevice $dvd
Set-VMFirmware -VMName $vm -EnableSecureBoot On -SecureBootTemplate "MicrosoftWindows"
Start-VM -Name $vm
vmconnect.exe localhost $vm
```

Operación diaria:

```powershell
Get-VM
Get-VM -Name "SRV-DC01" | Select-Object Name, State, CPUUsage, MemoryAssigned, Uptime
Start-VM -Name "SRV-DC01"
Save-VM -Name "SRV-DC01"
Stop-VM -Name "SRV-DC01" -Shutdown
Stop-VM -Name "SRV-DC01" -TurnOff -Confirm:$false
Get-VMNetworkAdapter -VMName "SRV-DC01"
```

`Stop-VM -Shutdown` solicita apagado ordenado mediante Integration Services. `-TurnOff` corta la energía y puede dañar el sistema de archivos; usarlo solo si la VM no responde.

### Agregar discos y red

```powershell
New-VHD -Path "D:\VMs\SRV-FS01\DATA.vhdx" -SizeBytes 100GB -Dynamic
Add-VMHardDiskDrive -VMName "SRV-FS01" -Path "D:\VMs\SRV-FS01\DATA.vhdx"
Add-VMNetworkAdapter -VMName "SRV-DC01" -Name "LAN-20" -SwitchName "LAN-20"
Get-VHD -Path "D:\VMs\SRV-FS01\DATA.vhdx"
```

El invitado debe inicializar y formatear el disco nuevo desde Administración de discos o `diskpart`. Agregar hardware virtual no crea una partición automáticamente.

## 4. VirtualBox: crear y operar VM

Ruta habitual en Windows: `C:\Program Files\Oracle\VirtualBox\VBoxManage.exe`. Agregar al PATH o usar la ruta completa.

```powershell
$vbox = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
& $vbox --version
& $vbox list ostypes
& $vbox createvm --name "SRV-DC01" --ostype Windows2022_64 --register
& $vbox modifyvm "SRV-DC01" --memory 4096 --cpus 2 --vram 128 `
  --nic1 intnet --intnet1 "LAN-10" --nictype1 82540EM `
  --graphicscontroller vmsvga --boot1 dvd
& $vbox createmedium disk --filename "D:\VMs\SRV-DC01\SRV-DC01.vdi" --size 61440 --format VDI
& $vbox storagectl "SRV-DC01" --name "SATA" --add sata --controller IntelAhci --portcount 2
& $vbox storageattach "SRV-DC01" --storagectl "SATA" --port 0 --device 0 `
  --type hdd --medium "D:\VMs\SRV-DC01\SRV-DC01.vdi"
& $vbox storageattach "SRV-DC01" --storagectl "SATA" --port 1 --device 0 `
  --type dvddrive --medium "D:\ISO\WindowsServer2022Eval.iso"
& $vbox startvm "SRV-DC01" --type gui
```

Operación:

```powershell
& $vbox list vms
& $vbox list runningvms
& $vbox showvminfo "SRV-DC01" --machinereadable
& $vbox controlvm "SRV-DC01" acpipowerbutton
& $vbox unregistervm "SRV-DC01" --delete
```

`unregistervm --delete` borra la VM y sus discos; confirmar antes. Para solo quitar del inventario, usar `unregistervm` sin `--delete`.

### Redes en VirtualBox

| Modo | Comando | Comportamiento |
|---|---|---|
| NAT | `--nic1 nat` | Salida a Internet; entrada con `--natpf1` |
| Puente | `--nic1 bridged --bridgeadapter1 "Ethernet"` | La VM aparece en la LAN física |
| Interna | `--nic1 intnet --intnet1 "LAN-10"` | Solo VM de la misma red interna |
| Host-only | `--nic1 hostonly --hostonlyadapter1 "VirtualBox Host-Only Ethernet Adapter"` | Host y VM en red dedicada |

Reenvío de puertos NAT:

```powershell
& $vbox modifyvm "SRV-DC01" --natpf1 "rdp,tcp,127.0.0.1,13389,192.168.10.10,3389"
& $vbox showvminfo "SRV-DC01" --machinereadable | Select-String "Forwarding"
```

El ejemplo publica RDP solo en `127.0.0.1:13389` del host, no en toda la red. Es una práctica más segura que exponer el puerto en `0.0.0.0`.

## 5. VMware Workstation: tareas básicas

`vmrun` se instala con VMware Workstation. La ruta puede ser `C:\Program Files (x86)\VMware\VMware Workstation\vmrun.exe` o `C:\Program Files\VMware\VMware Workstation\vmrun.exe`; verificarla antes de automatizar.

```powershell
$vmrun = "C:\Program Files (x86)\VMware\VMware Workstation\vmrun.exe"
& $vmrun -T ws list
& $vmrun -T ws start "D:\VMs\SRV-DC01\SRV-DC01.vmx" nogui
& $vmrun -T ws snapshot "D:\VMs\SRV-DC01\SRV-DC01.vmx" "01-OS-limpio"
& $vmrun -T ws listSnapshots "D:\VMs\SRV-DC01\SRV-DC01.vmx"
& $vmrun -T ws revertToSnapshot "D:\VMs\SRV-DC01\SRV-DC01.vmx" "01-OS-limpio"
& $vmrun -T ws stop "D:\VMs\SRV-DC01\SRV-DC01.vmx" soft
```

`soft` solicita apagado ordenado; `hard` corta la energía. La VM debe estar registrada y la ruta `.vmx` debe existir. Para crear la VM, usar la interfaz gráfica o los asistentes; `vmrun` administra VM existentes.

## 6. Discos virtuales

```powershell
New-VHD -Path "D:\VMs\DATA\DATA.vhdx" -SizeBytes 100GB -Dynamic
Resize-VHD -Path "D:\VMs\DATA\DATA.vhdx" -SizeBytes 150GB
Optimize-VHD -Path "D:\VMs\DATA\DATA.vhdx" -Mode Full
```

`Resize-VHD` solo aumenta; el invitado debe extender la partición. `Optimize-VHD` requiere que la VM esté apagada y que no tenga checkpoints; compacta bloques no usados.

VirtualBox:

```powershell
& $vbox modifymedium disk "D:\VMs\SRV-FS01\DATA.vdi" --resize 81920
& $vbox modifymedium disk "D:\VMs\SRV-FS01\DATA.vdi" --compact
```

VMware:

```powershell
& "C:\Program Files (x86)\VMware\VMware Workstation\vmware-vdiskmanager.exe" `
  -x 100GB "D:\VMs\SRV-FS01\DATA.vmdk"
```

Antes de redimensionar, respaldar el disco. Un error de espacio o un snapshot activo puede dejar la VM sin arranque.

## 7. Instalar Windows Server en VM

1. Crear VM Generation 2 con 2 vCPU, 4 GB RAM y 60 GB.
2. Montar la ISO de Windows Server 2022/2025 Evaluation.
3. Configurar Secure Boot con template Microsoft Windows.
4. Iniciar y elegir **Desktop Experience** para el laboratorio.
5. Instalar en el disco virtual, crear la contraseña de Administrador.
6. Instalar Integration Services o Guest Additions.
7. Renombrar el equipo y configurar IP estática.

```powershell
Rename-Computer -NewName "SRV-DC01" -Restart
New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 192.168.10.10 `
  -PrefixLength 24 -DefaultGateway 192.168.10.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 127.0.0.1
Get-NetIPConfiguration
```

Si la VM no arranca desde la ISO, revisar el orden de arranque en `Set-VMFirmware` o la configuración de la VM. En VirtualBox, verificar `--boot1 dvd` y que la ISO esté montada.

## 8. Instalar Ubuntu Server en VM

1. Crear VM con 2 vCPU, 2–4 GB RAM y 20–25 GB.
2. Montar la ISO de Ubuntu Server 24.04 LTS.
3. Elegir instalación normal o mínima, sin entorno gráfico.
4. Configurar red temporal por DHCP; se ajusta después con Netplan.
5. Particionado guiado con LVM.
6. Crear usuario `soporte` y habilitar OpenSSH.
7. Reiniciar y actualizar.

```bash
sudo apt update
sudo apt upgrade -y
sudo apt install -y qemu-guest-agent
sudo systemctl status ssh
ip -br addr
```

En Hyper-V, instalar `linux-tools-virtual` y `hyperv-daemons` si la imagen no los incluye. En VirtualBox, instalar Guest Additions:

```bash
sudo apt install -y build-essential dkms linux-headers-$(uname -r)
sudo mount /dev/cdrom /mnt
sudo /mnt/VBoxLinuxAdditions.run
sudo reboot
```

Verificar el reloj y la red después de instalar las herramientas. Una hora desincronizada rompe Kerberos y certificados.

## 9. Laboratorio AD DS, DNS y DHCP

En `SRV-DC01`, con IP `192.168.10.10`:

```powershell
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools
Install-ADDSForest -DomainName "andes.local" -DomainNetbiosName "ANDES" -InstallDns `
  -SafeModeAdministratorPassword (Read-Host -AsSecureString "Contraseña DSRM")
```

El servidor reinicia. Iniciar sesión como `ANDES\Administrador` y configurar DNS:

```powershell
Add-DnsServerResourceRecordA -Name "srv-dc01" -ZoneName "andes.local" -IPv4Address 192.168.10.10
Add-DnsServerResourceRecordA -Name "srv-fs01" -ZoneName "andes.local" -IPv4Address 192.168.10.20
Add-DnsServerPrimaryZone -NetworkId "192.168.10.0/24" -ReplicationScope "Domain"
Add-DnsServerResourceRecordPtr -Name "10" -ZoneName "10.168.192.in-addr.arpa" -PtrDomainName "srv-dc01.andes.local"
```

DHCP:

```powershell
Install-WindowsFeature -Name DHCP -IncludeManagementTools
Add-DhcpServerv4Scope -Name "VLAN10-Usuarios" -StartRange 192.168.10.100 `
  -EndRange 192.168.10.199 -SubnetMask 255.255.255.0 -State Active
Add-DhcpServerv4ExclusionRange -ScopeId 192.168.10.0 -StartRange 192.168.10.1 -EndRange 192.168.10.99
Set-DhcpServerv4OptionValue -ScopeId 192.168.10.0 -Router 192.168.10.1 `
  -DnsServer 192.168.10.10 -DnsDomain "andes.local"
Add-DhcpServerInDC -DnsName "srv-dc01.andes.local" -IPAddress 192.168.10.10
Get-DhcpServerv4Scope
```

Para una VLAN remota, el router debe tener `ip helper-address` apuntando a `192.168.10.10`; el DHCP no cruza routers por sí solo.

Unir un cliente de dominio:

```powershell
Add-Computer -DomainName "andes.local" -Credential (Get-Credential ANDES\Administrador) -Restart
whoami
nltest /dsgetdc:andes.local
```

## 10. Snapshots y checkpoints

Hyper-V:

```powershell
Checkpoint-VM -Name "SRV-DC01" -SnapshotName "01-OS-limpio"
Get-VMSnapshot -VMName "SRV-DC01"
Restore-VMSnapshot -VMName "SRV-DC01" -Name "01-OS-limpio" -Confirm:$false
Remove-VMSnapshot -VMName "SRV-DC01" -Name "01-OS-limpio"
```

`Checkpoint-VM` crea un checkpoint estándar con estado de memoria por defecto. Para producción, usar `-CheckpointType Production` si el invitado soporta VSS; no incluye memoria y es más consistente para servicios.

VirtualBox:

```powershell
& $vbox snapshot "SRV-DC01" take "01-OS-limpio" --description "Windows Server actualizado"
& $vbox snapshot "SRV-DC01" list
& $vbox snapshot "SRV-DC01" restore "01-OS-limpio"
& $vbox snapshot "SRV-DC01" delete "01-OS-limpio"
```

VMware:

```powershell
& $vmrun -T ws snapshot "D:\VMs\SRV-DC01\SRV-DC01.vmx" "01-OS-limpio"
& $vmrun -T ws listSnapshots "D:\VMs\SRV-DC01\SRV-DC01.vmx"
& $vmrun -T ws revertToSnapshot "D:\VMs\SRV-DC01\SRV-DC01.vmx" "01-OS-limpio"
```

### Límites de los snapshots

- No son respaldos: dependen del disco original y del hipervisor.
- Cada snapshot crea un disco diferencial; las escrituras se acumulan.
- Una cadena larga degrada el rendimiento y complica la recuperación.
- Un snapshot de memoria contiene credenciales y datos sensibles.
- En controladores de dominio, restaurar un snapshot antiguo puede provocar USN rollback. La VM Generation ID ayuda, pero no reemplaza un backup correcto.
- Eliminar el snapshot consolida los cambios; no borrar archivos a mano.

Regla de laboratorio: crear checkpoint antes de un cambio riesgoso, validar y eliminar el checkpoint el mismo día. Para producción, usar backup con VSS y probar la restauración.

## 11. Clonación

### Clon completo en Hyper-V

```powershell
Stop-VM -Name "CL01" -Shutdown
Export-VM -Name "CL01" -Path "D:\Export"
Import-VM -Path "D:\Export\CL01\Virtual Machines\*.vmcx" -Copy -GenerateNewId
```

También se puede copiar el VHDX con la VM apagada y crear una VM nueva. El clon conserva IP, nombre y SID; hay que generalizar Windows con Sysprep y cambiar la configuración de red.

### Clon vinculado con disco diferencial

```powershell
New-VHD -Path "D:\VMs\CL02\CL02.vhdx" `
  -ParentPath "D:\VMs\CL01\CL01.vhdx" -Differencing
New-VM -Name "CL02" -MemoryStartupBytes 4GB -VHDPath "D:\VMs\CL02\CL02.vhdx" `
  -SwitchName "LAN-10"
```

El disco padre no debe modificarse ni eliminarse mientras exista el hijo. Un clon vinculado ahorra espacio, pero depende del original y no es adecuado para producción.

VirtualBox:

```powershell
& $vbox clonevm "CL01" --name "CL02" --register --mode all
& $vbox clonevm "CL01" --name "CL02-link" --register --mode link
```

`--mode all` crea un clon completo; `--mode link` crea uno vinculado. Antes de arrancar el clon, cambiar nombre, IP, MAC y credenciales.

### Sysprep y Linux

Windows:

```cmd
C:\Windows\System32\Sysprep\sysprep.exe /oobe /generalize /shutdown
```

Sysprep generaliza el equipo, elimina información específica y prepara OOBE. No ejecutarlo en un controlador de dominio. Para VM de laboratorio, una alternativa es cambiar nombre/IP a mano y aceptar el riesgo de SID duplicado en un entorno aislado.

Linux: cambiar hostname, limpiar `/etc/machine-id`, regenerar claves SSH y revisar `/etc/netplan`. En Ubuntu Cloud se usa `cloud-init` con `cloud-init clean`.

## 12. Administración remota

### PowerShell Remoting

En el servidor:

```powershell
Enable-PSRemoting -Force
Get-NetFirewallRule -DisplayGroup "Windows Remote Management"
```

Desde un cliente de dominio:

```powershell
Enter-PSSession -ComputerName SRV-DC01 -Credential ANDES\Administrador
Invoke-Command -ComputerName SRV-DC01 -ScriptBlock { Get-Service DHCP }
Exit-PSSession
```

En grupo de trabajo, `TrustedHosts` permite WinRM sin Kerberos, pero reduce la seguridad. Preferir dominio, certificados o VPN.

### RDP

```powershell
Set-ItemProperty -Path 'HKLM:\System\CurrentControlSet\Control\Terminal Server' `
  -Name "fDenyTSConnections" -Value 0
Enable-NetFirewallRule -DisplayGroup "Remote Desktop"
```

El nombre del grupo de firewall puede estar localizado. Verificar con `Get-NetFirewallRule -DisplayGroup *Remote*` o `*Escritorio*`. Conectar con `mstsc /v:192.168.10.10`. RDP debe limitarse a red de gestión o VPN, con NLA y MFA cuando sea posible.

### SSH

```bash
ssh soporte@192.168.10.30
sudo systemctl status ssh
sudo ss -tulpn | grep :22
```

Usar claves SSH, deshabilitar login de root y limitar usuarios. En producción, restringir el puerto 22 por firewall y usar un bastión.

### PowerShell Direct

```powershell
Enter-PSSession -VMName "SRV-DC01" -Credential (Get-Credential)
Copy-VMFile -Name "SRV-DC01" -SourcePath "C:\temp\script.ps1" `
  -DestinationPath "C:\temp\script.ps1" -FileSource Host
```

PowerShell Direct funciona desde el host Hyper-V sin red en la VM; requiere Integration Services y credenciales válidas.

## 13. Diagnóstico

| Síntoma | Comando | Causa probable |
|---|---|---|
| VM no enciende | `Get-VM`, `Get-VMHost` | RAM insuficiente, virtualización deshabilitada |
| VM sin red | `Get-VMNetworkAdapter`, `ip link` | Switch no conectado, NIC desconectada |
| IP APIPA | `ipconfig /all`, `ip addr` | DHCP inalcanzable en la red virtual |
| NAT sin Internet | `Get-NetNat`, `ip route` | NAT o gateway incorrecto |
| Disco lleno | `Get-VHD`, `df -h` | Disco dinámico o logs |
| Checkpoint lento | `Get-VMSnapshot` | Cadena de snapshots larga |
| Clon con conflicto | `ipconfig /all`, `hostname` | Misma IP, MAC o nombre |
| SSH rechazado | `ss -tulpn`, `systemctl status ssh` | Servicio, firewall o claves |
| RDP rechazado | `Test-NetConnection -Port 3389` | Firewall, NLA o servicio |
| Hora incorrecta | `w32tm /query /status`, `timedatectl` | Integration Services o NTP |

## 14. Buenas prácticas y seguridad

- Usar redes internas para laboratorios y NAT solo cuando se necesite Internet.
- No exponer RDP/SSH a Internet sin VPN, MFA y restricción de origen.
- Mantener hipervisor, herramientas e invitados actualizados.
- Guardar ISO y discos en una carpeta con permisos restringidos.
- Cifrar el disco del host si contiene VM con datos sensibles.
- No incluir contraseñas en scripts, respuestas o repositorios.
- Probar la restauración de un backup, no solo su creación.
- Documentar IP, MAC, nombre, rol y responsable de cada VM.
- Eliminar snapshots temporales y consolidar discos.
- Revisar el espacio libre antes de crear una VM o un checkpoint.

## 15. Ejemplo práctico guiado

**Objetivo:** crear `SRV-DC01`, instalar Windows Server, configurar AD DS/DNS/DHCP y unir `CL01`.

1. Crear switch `LAN-10` y VM Generation 2 con 4 GB y 60 GB.
2. Instalar Windows Server Desktop Experience.
3. Renombrar a `SRV-DC01` y asignar `192.168.10.10/24`, gateway `.1`, DNS `127.0.0.1`.
4. Instalar AD DS con dominio `andes.local` y reiniciar.
5. Verificar `Get-DnsServerZone` y `Resolve-DnsName srv-dc01.andes.local`.
6. Crear scope DHCP `192.168.10.100–199` y opciones de gateway/DNS.
7. Autorizar DHCP en AD.
8. Crear `CL01` en `LAN-10`, instalar Windows 11 y ejecutar `ipconfig /renew`.
9. Verificar IP, gateway y DNS; unir al dominio con `Add-Computer`.
10. Crear checkpoint `01-OS-limpio`, reiniciar el cliente y comprobar el inicio de sesión con una cuenta de dominio.

Si `CL01` no obtiene IP, revisar el switch virtual, el scope y el firewall antes de reinstalar. La causa más común es una VM conectada a la red equivocada.

## 16. Preguntas de repaso

1. ¿Qué diferencia hay entre switch interno, privado y externo?
2. ¿Cómo se publica un puerto con NAT en Hyper-V y en VirtualBox?
3. ¿Qué comando crea una VM Generation 2 con PowerShell?
4. ¿Qué hace `VBoxManage clonevm --mode link`?
5. ¿Cuándo se usa `Stop-VM -Shutdown` y cuándo `-TurnOff`?
6. ¿Qué riesgos tiene un checkpoint en un controlador de dominio?
7. ¿Qué prepara Sysprep antes de clonar Windows?
8. ¿Cómo se habilita PowerShell Remoting?
9. ¿Qué diferencia hay entre RDP y PowerShell Direct?
10. ¿Qué evidencia confirma que DHCP entregó una dirección?

## 17. Referencias

- [Microsoft Learn — Hyper-V overview](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/hyper-v-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — New-VM](https://learn.microsoft.com/en-us/powershell/module/hyper-v/new-vm) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Checkpoint-VM](https://learn.microsoft.com/en-us/powershell/module/hyper-v/checkpoint-vm) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Manage checkpoints in Hyper-V](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/checkpoints) — Documentación oficial. Consultado: 2026-12-11.
- [Oracle VM VirtualBox — VBoxManage](https://www.virtualbox.org/manual/ch08.html) — Documentación oficial. Consultado: 2026-12-11.
- [Oracle VM VirtualBox — Networking](https://www.virtualbox.org/manual/ch06.html) — Documentación oficial. Consultado: 2026-12-11.
- [VMware Workstation Pro — Documentation](https://techdocs.broadcom.com/us/en/vmware-cis/desktop-hypervisors/workstation-pro.html) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Install AD DS](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/deploy/install-active-directory-domain-services--level-100-) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — PowerShell Remoting](https://learn.microsoft.com/en-us/powershell/scripting/learn/remoting/running-remote-commands) — Documentación oficial. Consultado: 2026-12-11.

## 18. Navegación

- [Lección anterior: conceptos e hipervisores](01-conceptos-hipervisores-vms.md)
- [README del módulo](README.md)
- [Siguiente lección: Docker y contenedores](03-docker-contenedores-buenas-practicas.md)
- [Laboratorio del módulo](LABORATORIO.md)
