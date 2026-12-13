# Laboratorio 12 — Laboratorio virtual de Andes con AD, DNS, DHCP y Docker

## 1. Objetivo

Construir un laboratorio virtual con Hyper-V (o VirtualBox) que reproduzca la infraestructura básica de **Andes Soluciones S.A.C.**: un controlador de dominio `SRV-DC01` con DNS y DHCP, un servidor Linux `SRV-APP01` con Docker, un cliente Windows `CL01` unido al dominio y un clon `CL02`. Se practican creación de VM, redes virtuales, instalación de sistemas, snapshots, clonación y administración remota.

## 2. Escenario empresarial

Andes necesita un entorno aislado para probar el despliegue de su intranet y validar el dominio `andes.local` antes de tocar producción. La red del laboratorio es `192.168.10.0/24`; `SRV-DC01` usa `192.168.10.10`; `SRV-APP01`, `192.168.10.30`; `CL01` obtiene DHCP; `CL02` usa `192.168.10.51`. Un adaptador NAT opcional permite descargar Docker y actualizaciones.

```mermaid
flowchart TB
  subgraph HOST["Host Windows 11 - 16 GB"]
    SW["Switch interno LAN-10<br/>192.168.10.0/24"]
    NAT["Switch NAT-LAB<br/>172.20.10.0/24"]
  end
  SW --> DC["SRV-DC01<br/>192.168.10.10<br/>AD DS + DNS + DHCP"]
  SW --> APP["SRV-APP01<br/>192.168.10.30<br/>Ubuntu + Docker"]
  SW --> CL1["CL01<br/>DHCP .100-.199"]
  SW --> CL2["CL02<br/>192.168.10.51"]
  APP --> NAT
  NAT --> INTERNET["Internet"]
```

## 3. Requisitos

### Hardware y software

- Host con 16 GB de RAM mínimo y 200 GB libres; 24 GB recomendado.
- Windows 11 Pro/Enterprise con Hyper-V habilitado, o VirtualBox 7.x.
- ISO de Windows Server 2022/2025 Evaluation.
- ISO de Windows 11 Evaluation para `CL01`.
- ISO de Ubuntu Server 24.04 LTS para `SRV-APP01`.
- Conexión a Internet para descargar imágenes Docker; el resto del laboratorio funciona en LAN.

### Recursos

| VM | vCPU | RAM | Disco | Red |
|---|---|---|---|---|
| SRV-DC01 | 2 | 4 GB | 60 GB | LAN-10 |
| SRV-APP01 | 2 | 4 GB | 40 GB | LAN-10 + NAT-LAB |
| CL01 | 2 | 4 GB | 60 GB | LAN-10 |
| CL02 (clon) | 2 | 4 GB | 60 GB | LAN-10 |

La suma es 16 GB, justo el mínimo del host. Si el host tiene 16 GB, apagar `CL02` cuando no se use y cerrar aplicaciones pesadas. Con 24 GB el laboratorio es cómodo.

## 4. Preparar Hyper-V y las redes

```powershell
Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All -All
```

Reiniciar y crear switches:

```powershell
New-VMSwitch -Name "LAN-10" -SwitchType Internal
New-VMSwitch -Name "NAT-LAB" -SwitchType Internal
New-NetIPAddress -InterfaceAlias "vEthernet (NAT-LAB)" -IPAddress 172.20.10.1 -PrefixLength 24
New-NetNat -Name "NAT-LAB" -InternalIPInterfaceAddressPrefix 172.20.10.0/24
Get-VMSwitch
Get-NetNat
```

Opcional: dar IP al adaptador del host para administrar las VM por RDP/SSH:

```powershell
New-NetIPAddress -InterfaceAlias "vEthernet (LAN-10)" -IPAddress 192.168.10.250 -PrefixLength 24
```

El gateway `192.168.10.1` se reserva para el diseño; en este laboratorio no hay router entre subredes. El tráfico dentro de `192.168.10.0/24` no necesita gateway.

## 5. Crear las máquinas virtuales

### SRV-DC01

```powershell
$vm = "SRV-DC01"
New-VM -Name $vm -Generation 2 -MemoryStartupBytes 4GB `
  -NewVHDPath "D:\VMs\$vm\$vm.vhdx" -NewVHDSizeBytes 60GB -SwitchName "LAN-10"
Set-VM -Name $vm -ProcessorCount 2 -StaticMemory
Add-VMDvdDrive -VMName $vm -Path "D:\ISO\WindowsServer2022Eval.iso"
$dvd = Get-VMDvdDrive -VMName $vm
Set-VMFirmware -VMName $vm -FirstBootDevice $dvd
Set-VMFirmware -VMName $vm -EnableSecureBoot On -SecureBootTemplate "MicrosoftWindows"
Start-VM -Name $vm
vmconnect.exe localhost $vm
```

### SRV-APP01

```powershell
$vm = "SRV-APP01"
New-VM -Name $vm -Generation 2 -MemoryStartupBytes 4GB `
  -NewVHDPath "D:\VMs\$vm\$vm.vhdx" -NewVHDSizeBytes 40GB -SwitchName "LAN-10"
Set-VM -Name $vm -ProcessorCount 2 -StaticMemory
Add-VMNetworkAdapter -VMName $vm -Name "NAT" -SwitchName "NAT-LAB"
Add-VMDvdDrive -VMName $vm -Path "D:\ISO\ubuntu-24.04-live-server-amd64.iso"
$dvd = Get-VMDvdDrive -VMName $vm
Set-VMFirmware -VMName $vm -FirstBootDevice $dvd
Set-VMFirmware -VMName $vm -EnableSecureBoot On -SecureBootTemplate "MicrosoftUEFICertificateAuthority"
Start-VM -Name $vm
```

### CL01

```powershell
$vm = "CL01"
New-VM -Name $vm -Generation 2 -MemoryStartupBytes 4GB `
  -NewVHDPath "D:\VMs\$vm\$vm.vhdx" -NewVHDSizeBytes 60GB -SwitchName "LAN-10"
Set-VM -Name $vm -ProcessorCount 2 -StaticMemory
Add-VMDvdDrive -VMName $vm -Path "D:\ISO\Windows11Eval.iso"
$dvd = Get-VMDvdDrive -VMName $vm
Set-VMFirmware -VMName $vm -FirstBootDevice $dvd
Set-VMFirmware -VMName $vm -EnableSecureBoot On -SecureBootTemplate "MicrosoftWindows"
Add-VMTPM -VMName $vm
Start-VM -Name $vm
```

`Add-VMTPM` requiere una clave de guardián si el host no está configurado para TPM virtual; si falla, crear la clave con `Initialize-VMHostGuardianKeyProtector` o desactivar el requisito de TPM en el laboratorio. Windows 11 puede instalarse sin TPM en una VM de prueba, pero no representa un equipo corporativo estándar.

## 6. Instalar Windows Server y configurar SRV-DC01

1. Instalar Windows Server 2022/2025 Evaluation con Desktop Experience.
2. Definir contraseña de Administrador y guardarla en el gestor de secretos.
3. Instalar Integration Services desde el menú de Hyper-V.
4. Renombrar y configurar IP:

```powershell
Rename-Computer -NewName "SRV-DC01" -Restart
New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 192.168.10.10 -PrefixLength 24
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 127.0.0.1
Get-NetIPConfiguration
```

5. Instalar AD DS y DNS:

```powershell
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools
Install-ADDSForest -DomainName "andes.local" -DomainNetbiosName "ANDES" -InstallDns `
  -SafeModeAdministratorPassword (Read-Host -AsSecureString "Contraseña DSRM")
```

6. Tras el reinicio, iniciar sesión como `ANDES\Administrador` y crear registros DNS:

```powershell
Add-DnsServerResourceRecordA -Name "srv-dc01" -ZoneName "andes.local" -IPv4Address 192.168.10.10
Add-DnsServerResourceRecordA -Name "srv-app01" -ZoneName "andes.local" -IPv4Address 192.168.10.30
Add-DnsServerPrimaryZone -NetworkId "192.168.10.0/24" -ReplicationScope "Domain"
Add-DnsServerResourceRecordPtr -Name "10" -ZoneName "10.168.192.in-addr.arpa" -PtrDomainName "srv-dc01.andes.local"
Get-DnsServerZone
```

7. Instalar y configurar DHCP:

```powershell
Install-WindowsFeature -Name DHCP -IncludeManagementTools
Add-DhcpServerv4Scope -Name "LAN-10-Usuarios" -StartRange 192.168.10.100 `
  -EndRange 192.168.10.199 -SubnetMask 255.255.255.0 -State Active
Add-DhcpServerv4ExclusionRange -ScopeId 192.168.10.0 -StartRange 192.168.10.1 -EndRange 192.168.10.99
Set-DhcpServerv4OptionValue -ScopeId 192.168.10.0 -Router 192.168.10.1 `
  -DnsServer 192.168.10.10 -DnsDomain "andes.local"
Add-DhcpServerInDC -DnsName "srv-dc01.andes.local" -IPAddress 192.168.10.10
Get-DhcpServerv4Scope
```

## 7. Instalar Ubuntu Server y Docker en SRV-APP01

1. Instalar Ubuntu Server 24.04 LTS con LVM y OpenSSH.
2. Identificar interfaces: `ip -br link` (en Hyper-V suelen ser `eth0` y `eth1`).
3. Configurar `/etc/netplan/01-lab.yaml`:

```yaml
network:
  version: 2
  ethernets:
    eth0:
      dhcp4: false
      addresses: [192.168.10.30/24]
      nameservers:
        addresses: [192.168.10.10]
    eth1:
      dhcp4: false
      addresses: [172.20.10.30/24]
      routes:
        - to: default
          via: 172.20.10.1
      nameservers:
        addresses: [1.1.1.1, 8.8.8.8]
```

```bash
sudo chmod 600 /etc/netplan/01-lab.yaml
sudo netplan try
sudo netplan apply
ip -br addr
ip route
ping -c 2 1.1.1.1
getent hosts download.docker.com
```

4. Instalar Docker Engine:

```bash
sudo apt update
sudo apt install -y ca-certificates curl gnupg
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | \
  sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo $VERSION_CODENAME) stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
sudo docker run hello-world
sudo usermod -aG docker $USER
newgrp docker
docker version
```

5. Ejecutar Nginx y verificar:

```bash
docker pull nginx:1.27-alpine
docker run -d --name web -p 8080:80 nginx:1.27-alpine
docker ps
curl -I http://127.0.0.1:8080/
docker logs --tail 20 web
```

6. Crear una imagen propia:

```bash
mkdir -p ~/intranet
cat > ~/intranet/index.html <<'EOF'
<!doctype html>
<html lang="es">
<head><meta charset="utf-8"><title>Intranet Andes</title></head>
<body><h1>Intranet de Andes Soluciones S.A.C.</h1><p>Servidor SRV-APP01.</p></body>
</html>
EOF
cat > ~/intranet/Dockerfile <<'EOF'
FROM nginxinc/nginx-unprivileged:1.27-alpine
COPY index.html /usr/share/nginx/html/index.html
EXPOSE 8080
EOF
cd ~/intranet
docker build -t intranet-andes:1.0 .
docker run -d --name intranet -p 8081:8080 intranet-andes:1.0
curl -I http://127.0.0.1:8081/
```

7. Probar Docker Compose:

```bash
cat > ~/intranet/compose.yaml <<'EOF'
services:
  web:
    image: intranet-andes:1.0
    ports:
      - "8082:8080"
    restart: unless-stopped
EOF
cd ~/intranet
docker compose up -d
docker compose ps
docker compose logs --tail 20 web
curl -I http://127.0.0.1:8082/
docker compose down
```

## 8. Configurar CL01 y unirlo al dominio

1. Instalar Windows 11, crear cuenta local y renombrar:

```powershell
Rename-Computer -NewName "CL01" -Restart
```

2. Verificar DHCP:

```powershell
ipconfig /all
ipconfig /release
ipconfig /renew
ipconfig /all
```

Debe obtener IP `192.168.10.100–199`, gateway `192.168.10.1`, DNS `192.168.10.10` y sufijo `andes.local`. Si aparece `169.254.x.x`, revisar el switch `LAN-10`, el scope y el firewall de `SRV-DC01`.

3. Unir al dominio:

```powershell
Add-Computer -DomainName "andes.local" -Credential (Get-Credential ANDES\Administrador) -Restart
whoami
nltest /dsgetdc:andes.local
```

4. Iniciar sesión con una cuenta de dominio y probar:

```powershell
nslookup srv-dc01.andes.local
Test-NetConnection -ComputerName 192.168.10.10 -Port 53
Test-NetConnection -ComputerName 192.168.10.30 -Port 8080
```

## 9. Snapshots y clonación

### Checkpoint de SRV-APP01

```powershell
Stop-VM -Name "SRV-APP01" -Shutdown
Checkpoint-VM -Name "SRV-APP01" -SnapshotName "03-Docker-base"
Get-VMSnapshot -VMName "SRV-APP01"
Start-VM -Name "SRV-APP01"
```

Dentro de la VM, crear un archivo de prueba:

```bash
echo "prueba de checkpoint" | sudo tee /tmp/marca.txt
ls -l /tmp/marca.txt
```

Apagar, restaurar y comprobar que el archivo desaparece:

```powershell
Stop-VM -Name "SRV-APP01" -Shutdown
Restore-VMSnapshot -VMName "SRV-APP01" -Name "03-Docker-base" -Confirm:$false
Start-VM -Name "SRV-APP01"
```

```bash
ls -l /tmp/marca.txt
```

El archivo no debe existir. Esto demuestra que el checkpoint revierte el estado, pero no reemplaza un respaldo: si el VHDX se corrompe, el checkpoint también puede perderse. Eliminar el checkpoint al terminar:

```powershell
Remove-VMSnapshot -VMName "SRV-APP01" -Name "03-Docker-base"
```

### Clonar CL01 en CL02

Con `CL01` apagada:

```powershell
Stop-VM -Name "CL01" -Shutdown
New-Item -ItemType Directory -Path "D:\VMs\CL02" -Force
Copy-Item "D:\VMs\CL01\CL01.vhdx" "D:\VMs\CL02\CL02.vhdx"
New-VM -Name "CL02" -Generation 2 -MemoryStartupBytes 4GB `
  -VHDPath "D:\VMs\CL02\CL02.vhdx" -SwitchName "LAN-10"
Set-VM -Name "CL02" -ProcessorCount 2 -StaticMemory
Start-VM -Name "CL02"
```

En `CL02`, antes de unirlo al dominio, cambiar nombre e IP:

```powershell
Rename-Computer -NewName "CL02" -Restart
Remove-NetIPAddress -InterfaceAlias "Ethernet" -Confirm:$false
Remove-NetRoute -InterfaceAlias "Ethernet" -DestinationPrefix "0.0.0.0/0" -Confirm:$false
New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 192.168.10.51 -PrefixLength 24 -DefaultGateway 192.168.10.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 192.168.10.10
ipconfig /all
ping 192.168.10.10
```

`CL02` queda en grupo de trabajo para evitar duplicar la cuenta de equipo. En producción, un clon de Windows se generaliza con Sysprep y se une con un nombre nuevo. Nunca iniciar dos clones con la misma IP o el mismo nombre en la misma red.

## 10. Administración remota

### PowerShell Remoting desde CL01

```powershell
Enable-PSRemoting -Force
Enter-PSSession -ComputerName SRV-DC01 -Credential ANDES\Administrador
Get-DhcpServerv4Scope
Get-DnsServerZone
Exit-PSSession
```

Si falla, verificar que `CL01` esté unido al dominio, que la hora coincida y que WinRM esté permitido en el firewall.

### SSH al servidor Linux

Desde el host o `CL01`:

```bash
ssh soporte@192.168.10.30
docker ps
docker images
exit
```

Usar clave SSH en lugar de contraseña cuando sea posible. No habilitar login de root.

### RDP a SRV-DC01

Desde el host con IP `192.168.10.250`:

```powershell
mstsc /v:192.168.10.10
```

RDP debe estar habilitado y permitido en el firewall. En producción, limitar el acceso a la red de gestión o VPN.

## 11. Verificación

| Criterio | Comando | Resultado esperado |
|---|---|---|
| VM encendidas | `Get-VM` | `Running` |
| DC con IP correcta | `Get-NetIPConfiguration` | `192.168.10.10/24` |
| DNS activo | `Get-DnsServerZone` | `andes.local` y zona inversa |
| DHCP activo | `Get-DhcpServerv4Scope` | Scope `192.168.10.0` activo |
| CL01 con lease | `ipconfig /all` | IP `.100-.199`, DNS `.10` |
| CL01 en dominio | `whoami`, `nltest` | `ANDES\...`, DC localizado |
| APP con Docker | `docker ps` | Contenedores `web` e `intranet` |
| Web accesible | `curl -I` | `HTTP/1.1 200 OK` |
| Compose | `docker compose ps` | Servicio `web` arriba |
| Snapshot | `Get-VMSnapshot` | Checkpoint listado |
| Clon | `ping 192.168.10.51` | Responde |
| Remoting | `Enter-PSSession` | Sesión interactiva |

## 12. Errores frecuentes y solución

| Error | Causa | Solución |
|---|---|---|
| Hyper-V no se habilita | Virtualización deshabilitada o edición Home | UEFI/BIOS, Windows Pro/Enterprise |
| VM sin red | Switch incorrecto o NIC desconectada | `Get-VMNetworkAdapter`, conectar `LAN-10` |
| CL01 APIPA | DHCP inalcanzable | Revisar scope, firewall y switch |
| Unión a dominio falla | DNS o hora incorrectos | `nslookup`, `w32tm /query /status` |
| Docker no descarga | NAT o DNS mal configurado | `ip route`, `ping 1.1.1.1`, `getent hosts` |
| Docker permission denied | Usuario sin grupo docker | `sudo usermod -aG docker`, nuevo login |
| Compose no encuentra imagen | Imagen no construida | `docker build -t intranet-andes:1.0 .` |
| Checkpoint no restaura | VM encendida o snapshot corrupto | Apagar, revisar `Get-VMSnapshot` |
| Clon con conflicto | Misma IP/nombre | Cambiar IP, nombre y Sysprep en producción |
| RDP rechazado | Firewall o NLA | `Test-NetConnection -Port 3389`, regla y servicio |

## 13. Entregables

1. Diagrama de topología con switches, VM, IP y roles.
2. Inventario de VM con vCPU, RAM, disco, MAC y red.
3. Captura de `Get-VM` y `Get-VMSwitch`.
4. Evidencia de AD DS, DNS y DHCP (`Get-DnsServerZone`, `Get-DhcpServerv4Scope`, lease).
5. `ipconfig /all` de `CL01` y `whoami`/`nltest`.
6. Salida de `docker ps`, `docker images` y `curl -I`.
7. `compose.yaml` y Dockerfile documentados.
8. Evidencia de checkpoint creado, restaurado y eliminado.
9. Evidencia de clon `CL02` con IP `.51`.
10. Informe de administración remota y conclusiones.

## 14. Limpieza y seguridad

- Apagar las VM antes de eliminar discos o switches.
- Guardar las capturas fuera de las VM.
- Eliminar snapshots temporales; no dejarlos como respaldo.
- Si se elimina el laboratorio, borrar también `NAT-LAB` con `Remove-NetNat` y `Remove-VMSwitch`.
- No conectar `LAN-10` a la red corporativa ni ejecutar DHCP en un switch externo.
- No usar contraseñas reales; las cuentas del laboratorio son desechables.
- Las licencias de evaluación tienen fecha de expiración; no usar en producción.
- Documentar la configuración y conservar el `compose.yaml` en el repositorio del equipo, sin secretos.

## 15. Referencias

- [Microsoft Learn — Hyper-V overview](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/hyper-v-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — New-VM](https://learn.microsoft.com/en-us/powershell/module/hyper-v/new-vm) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Checkpoint-VM](https://learn.microsoft.com/en-us/powershell/module/hyper-v/checkpoint-vm) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Install AD DS](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/deploy/install-active-directory-domain-services--level-100-) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — DHCP Server PowerShell](https://learn.microsoft.com/en-us/powershell/module/dhcpserver/) — Documentación oficial. Consultado: 2026-12-11.
- [Oracle VM VirtualBox — VBoxManage](https://www.virtualbox.org/manual/ch08.html) — Documentación oficial. Consultado: 2026-12-11.
- [Docker — Install Docker Engine on Ubuntu](https://docs.docker.com/engine/install/ubuntu/) — Documentación oficial. Consultado: 2026-12-11.
- [Docker — Compose](https://docs.docker.com/compose/) — Documentación oficial. Consultado: 2026-12-11.
- [Ubuntu — Server documentation](https://ubuntu.com/server/docs) — Documentación oficial. Consultado: 2026-12-11.
- [NIST SP 800-125 — Virtualization Security](https://csrc.nist.gov/pubs/sp/800/125/final) — Documento oficial. Consultado: 2026-12-11.

## 16. Navegación

- [README del módulo](README.md)
- [Lección 01: conceptos e hipervisores](01-conceptos-hipervisores-vms.md)
- [Lección 02: laboratorios y snapshots](02-laboratorios-redes-snapshots.md)
- [Lección 03: Docker](03-docker-contenedores-buenas-practicas.md)
- [Módulo 04 — Redes](../04-redes/README.md)
- [Módulo 07 — Active Directory](../07-active-directory/)
