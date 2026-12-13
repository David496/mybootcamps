# Laboratorio 04 — Implementación y diagnóstico de la red de Andes Soluciones

## 1. Objetivo

Implementar en un entorno virtual la red de la sede principal de **Andes Soluciones S.A.C.**, con dos subredes enrutadas, un servidor DNS/DHCP, clientes Windows y Linux, y verificar la conectividad con comandos reales. El laboratorio integra direccionamiento, routing, DNS, DHCP, ARP y diagnóstico.

Al finalizar, el estudiante debe demostrar con capturas y salidas de comandos que:

- `SRV-DC01` entrega direcciones DHCP en `192.168.10.0/24`.
- `CL01` obtiene IP, gateway y DNS automáticamente.
- `CL02` en `192.168.20.0/24` alcanza `SRV-DC01` a través de `SRV-RT01`.
- El nombre `srv-dc01.andes.local` resuelve desde ambas subredes.
- `tracert` y `tcpdump` evidencian el recorrido y el reenvío.
- Un fallo inducido se diagnostica y se revierte.

## 2. Escenario empresarial

Andes Soluciones S.A.C. tiene 80 usuarios en Lima y una sede secundaria. La sede principal usa `192.168.10.0/24`; la sede secundaria, `192.168.20.0/24`. El servidor `SRV-DC01` (`192.168.10.10`) proporciona DNS y DHCP. Un router Linux `SRV-RT01` conecta ambas subredes. El laboratorio reproduce esa topología sin hardware físico.

```mermaid
flowchart LR
  subgraph LAN10["LAN-10 192.168.10.0/24"]
    DC["SRV-DC01<br/>192.168.10.10<br/>DNS + DHCP"]
    CL1["CL01<br/>DHCP 192.168.10.100-199"]
    RT10["SRV-RT01 eth0<br/>192.168.10.1"]
  end
  subgraph LAN20["LAN-20 192.168.20.0/24"]
    RT20["SRV-RT01 eth1<br/>192.168.20.1"]
    CL2["CL02<br/>192.168.20.50"]
  end
  CL1 --- DC
  CL1 --- RT10
  RT10 --- RT20
  RT20 --- CL2
  CL2 -. DNS .-> DC
```

## 3. Requisitos

### Hardware

- Equipo con 16 GB de RAM mínimo; 24 GB recomendado.
- Procesador de 64 bits con virtualización habilitada en firmware (VT-x/AMD-V) y SLAT.
- 200 GB libres en disco; SSD recomendado.
- Conexión a Internet solo para descargar ISO y actualizaciones; el laboratorio funciona sin Internet.

### Software

- Windows 11 Pro/Enterprise con Hyper-V, o VirtualBox 7.x, o VMware Workstation Pro.
- Windows Server 2022/2025 Evaluation (ISO oficial).
- Windows 11 Evaluation o Ubuntu Desktop 24.04 para `CL01`.
- Ubuntu Server 24.04 LTS para `SRV-RT01` y `CL02`.
- Cliente SSH y navegador.

### Red

- Dos redes internas aisladas: `LAN-10` y `LAN-20`.
- Sin conexión puente a la red corporativa; el laboratorio no debe exponer DHCP ni DNS a la red de la empresa.
- Direcciones del laboratorio: `192.168.10.0/24` y `192.168.20.0/24`.

### Distribución de recursos

| VM | Rol | vCPU | RAM | Disco | Red |
|---|---|---|---|---|---|
| SRV-DC01 | AD DS, DNS, DHCP | 2 | 4 GB | 60 GB | LAN-10 |
| SRV-RT01 | Router Linux | 2 | 2 GB | 20 GB | LAN-10 y LAN-20 |
| CL01 | Cliente Windows | 2 | 4 GB | 60 GB | LAN-10 |
| CL02 | Cliente Linux | 1 | 2 GB | 20 GB | LAN-20 |

La suma es 12 GB. En un host de 16 GB se debe cerrar el navegador y las aplicaciones pesadas durante la práctica. Si el host tiene 16 GB y no puede asignar 4 GB al cliente Windows, usar Ubuntu Desktop o reducir `CL01` a 3 GB.

## 4. Preparación del hipervisor

### Opción A: Hyper-V

Verificar que Hyper-V esté disponible:

```powershell
Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
Get-ComputerInfo -Property HyperVRequirement*
```

Habilitar si es necesario y reiniciar:

```powershell
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All -All
```

Crear las redes internas:

```powershell
New-VMSwitch -Name "LAN-10" -SwitchType Internal
New-VMSwitch -Name "LAN-20" -SwitchType Internal
Get-VMSwitch
```

Crear `SRV-DC01`:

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

Crear `SRV-RT01` con dos adaptadores:

```powershell
$vm = "SRV-RT01"
New-VM -Name $vm -Generation 2 -MemoryStartupBytes 2GB `
  -NewVHDPath "D:\VMs\$vm\$vm.vhdx" -NewVHDSizeBytes 20GB -SwitchName "LAN-10"
Set-VM -Name $vm -ProcessorCount 2 -StaticMemory
Add-VMNetworkAdapter -VMName $vm -Name "LAN-20" -SwitchName "LAN-20"
Add-VMDvdDrive -VMName $vm -Path "D:\ISO\ubuntu-24.04-live-server-amd64.iso"
$dvd = Get-VMDvdDrive -VMName $vm
Set-VMFirmware -VMName $vm -FirstBootDevice $dvd
Set-VMFirmware -VMName $vm -EnableSecureBoot On -SecureBootTemplate "MicrosoftUEFICertificateAuthority"
Start-VM -Name $vm
```

Crear `CL01` en `LAN-10` y `CL02` en `LAN-20` con el mismo patrón. Para `CL02`, usar `-SwitchName "LAN-20"` y 2 GB de RAM.

### Opción B: VirtualBox

```powershell
$vbox = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
& $vbox list ostypes
& $vbox createvm --name "SRV-DC01" --ostype Windows2022_64 --register
& $vbox modifyvm "SRV-DC01" --memory 4096 --cpus 2 --vram 128 `
  --nic1 intnet --intnet1 "LAN-10" --nictype1 82540EM --graphicscontroller vmsvga
& $vbox createmedium disk --filename "D:\VMs\SRV-DC01\SRV-DC01.vdi" --size 61440 --format VDI
& $vbox storagectl "SRV-DC01" --name "SATA" --add sata --controller IntelAhci --portcount 2
& $vbox storageattach "SRV-DC01" --storagectl "SATA" --port 0 --device 0 --type hdd `
  --medium "D:\VMs\SRV-DC01\SRV-DC01.vdi"
& $vbox storageattach "SRV-DC01" --storagectl "SATA" --port 1 --device 0 --type dvddrive `
  --medium "D:\ISO\WindowsServer2022Eval.iso"
& $vbox startvm "SRV-DC01" --type gui
```

Si `Windows2022_64` no aparece en `list ostypes`, elegir `Windows2019_64`; el tipo de invitado solo ajusta valores por defecto. Para `SRV-RT01`, agregar dos adaptadores:

```powershell
& $vbox modifyvm "SRV-RT01" --nic1 intnet --intnet1 "LAN-10" --nic2 intnet --intnet2 "LAN-20" `
  --nictype1 82540EM --nictype2 82540EM
```

El nombre de la red interna debe ser idéntico en todas las VM. En VirtualBox, `intnet` no conecta a la red física.

## 5. Instalación de sistemas operativos

### Windows Server

1. Iniciar `SRV-DC01` y montar la ISO.
2. Elegir idioma, teclado y "Instalar ahora".
3. Seleccionar **Windows Server 2022 Standard Evaluation (Desktop Experience)** o la edición equivalente de 2025.
4. Aceptar el contrato y elegir instalación personalizada.
5. Seleccionar el disco virtual de 60 GB y instalar.
6. Definir la contraseña del Administrador; guardarla en el gestor de secretos del laboratorio.
7. Iniciar sesión, abrir PowerShell como administrador y renombrar el equipo:

```powershell
Rename-Computer -NewName "SRV-DC01" -Restart
```

8. Instalar Integration Services desde el menú de Hyper-V o Guest Additions en VirtualBox. En Windows moderno, Hyper-V Integration Services ya está incluido; verificar que el reloj y la red funcionen.

### Ubuntu Server

1. Iniciar `SRV-RT01`, elegir "Try or Install Ubuntu Server".
2. Idioma, teclado y red; dejar DHCP temporal si aparece.
3. Instalación mínima, sin snaps innecesarios.
4. Particionado guiado con LVM; 20 GB es suficiente para el router.
5. Crear usuario `soporte` y una contraseña de laboratorio.
6. Instalar OpenSSH Server.
7. Reiniciar, iniciar sesión y actualizar:

```bash
sudo apt update
sudo apt upgrade -y
sudo reboot
```

Repetir el procedimiento para `CL02`; `CL01` puede ser Windows 11 o Ubuntu Desktop.

## 6. Configuración de SRV-DC01

### IP estática

Con la interfaz conectada a `LAN-10`, ejecutar PowerShell como administrador:

```powershell
Get-NetAdapter
New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 192.168.10.10 -PrefixLength 24 -DefaultGateway 192.168.10.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 127.0.0.1
Get-NetIPConfiguration
```

Si el adaptador se llama distinto, usar el nombre exacto que muestra `Get-NetAdapter`. `127.0.0.1` es válido después de instalar el rol DNS; antes de eso no hay servidor escuchando.

### AD DS y DNS

```powershell
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools
Install-ADDSForest -DomainName "andes.local" -DomainNetbiosName "ANDES" -InstallDns `
  -SafeModeAdministratorPassword (Read-Host -AsSecureString "Contraseña DSRM")
```

El equipo se reinicia. Iniciar sesión como `ANDES\Administrador`. Verificar DNS:

```powershell
Get-DnsServerZone
Resolve-DnsName srv-dc01.andes.local
```

Agregar registros y zona inversa:

```powershell
Add-DnsServerResourceRecordA -Name "srv-dc01" -ZoneName "andes.local" -IPv4Address 192.168.10.10
Add-DnsServerResourceRecordA -Name "srv-fs01" -ZoneName "andes.local" -IPv4Address 192.168.10.20
Add-DnsServerPrimaryZone -NetworkId "192.168.10.0/24" -ReplicationScope "Domain"
Add-DnsServerResourceRecordPtr -Name "10" -ZoneName "10.168.192.in-addr.arpa" -PtrDomainName "srv-dc01.andes.local"
```

Si el laboratorio tiene salida a Internet, configurar forwarders; si no, omitir:

```powershell
Add-DnsServerForwarder -IPAddress 1.1.1.1,8.8.8.8
```

### DHCP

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

La autorización en AD es necesaria porque el servidor es miembro del dominio. Si `Add-DhcpServerInDC` falla, verificar que el servicio DHCP esté iniciado y que el usuario sea administrador de dominio.

## 7. Configuración de SRV-RT01

Identificar interfaces:

```bash
ip -br link
ip -br addr
```

Suponiendo `eth0` para LAN-10 y `eth1` para LAN-20, crear `/etc/netplan/01-lab-router.yaml`:

```yaml
network:
  version: 2
  ethernets:
    eth0:
      dhcp4: false
      addresses: [192.168.10.1/24]
    eth1:
      dhcp4: false
      addresses: [192.168.20.1/24]
```

Aplicar:

```bash
sudo chmod 600 /etc/netplan/01-lab-router.yaml
sudo netplan try
sudo netplan apply
ip -br addr
```

Habilitar forwarding IPv4:

```bash
sudo sysctl -w net.ipv4.ip_forward=1
echo "net.ipv4.ip_forward=1" | sudo tee /etc/sysctl.d/99-router.conf
sudo sysctl --system
sysctl net.ipv4.ip_forward
```

Verificar rutas conectadas:

```bash
ip route
```

Debe mostrar `192.168.10.0/24 dev eth0` y `192.168.20.0/24 dev eth1`. No se configura NAT porque el laboratorio solo necesita routing interno. Si se desea salida a Internet, agregar un tercer adaptador NAT y una regla de masquerade; no es requisito.

## 8. Configuración de clientes

### CL01 con DHCP

```powershell
ipconfig /all
ipconfig /release
ipconfig /renew
ipconfig /all
```

Resultados esperados:

- IP en `192.168.10.100–199`.
- Máscara `255.255.255.0`.
- Gateway `192.168.10.1`.
- DNS `192.168.10.10`.
- Concesión obtenida y servidor DHCP `192.168.10.10`.

Si aparece `169.254.x.x`, revisar que la VM esté en `LAN-10`, que el scope esté activo y que el firewall de Windows Server permita DHCP.

### CL02 con IP estática

Editar `/etc/netplan/01-lab-client.yaml`:

```yaml
network:
  version: 2
  ethernets:
    eth0:
      dhcp4: false
      addresses: [192.168.20.50/24]
      routes:
        - to: default
          via: 192.168.20.1
      nameservers:
        addresses: [192.168.10.10]
```

```bash
sudo chmod 600 /etc/netplan/01-lab-client.yaml
sudo netplan apply
ip -br addr
ip route
```

La ruta por defecto debe apuntar a `192.168.20.1`. El DNS `192.168.10.10` es alcanzable a través del router.

## 9. Verificación de conectividad

### Desde CL01

```powershell
ping -n 4 192.168.10.10
ping -n 4 192.168.20.50
tracert -d 192.168.20.50
pathping -n 192.168.20.50
nslookup srv-dc01.andes.local
Test-NetConnection -ComputerName 192.168.10.10 -Port 53
```

Resultados esperados:

- `ping` a `.10` y `.50` responde.
- `tracert` muestra `192.168.10.1` como primer salto y `192.168.20.50` como destino.
- `pathping` no muestra pérdida significativa.
- `nslookup` devuelve `192.168.10.10`.
- `Test-NetConnection` muestra `TcpTestSucceeded: True` en el puerto 53.

### Desde CL02

```bash
ping -c 4 192.168.10.10
ping -c 4 192.168.10.1
traceroute -n 192.168.10.10
dig @192.168.10.10 srv-dc01.andes.local
```

Resultados esperados: respuestas ICMP y registro A con `192.168.10.10`. `traceroute` muestra primero `192.168.20.1`.

### En SRV-RT01

```bash
ip route
cat /proc/sys/net/ipv4/ip_forward
sudo tcpdump -i any -nn -c 20 icmp
```

Mientras `tcpdump` captura, ejecutar un `ping` desde `CL01` a `CL02`. Se deben ver Echo Request y Echo Reply en ambas interfaces. `ip_forward` debe valer `1`.

### En SRV-DC01

```powershell
Get-DhcpServerv4Lease -ScopeId 192.168.10.0
Get-DnsServerResourceRecord -ZoneName "andes.local" -Name "srv-dc01"
Get-NetTCPConnection -LocalPort 53 -State Listen
```

La concesión de `CL01` debe aparecer con su MAC y IP. El registro DNS debe existir. El puerto 53 debe estar en `Listen`.

## 10. Pruebas de fallo controlado

### Fallo 1: deshabilitar forwarding

En `SRV-RT01`:

```bash
sudo sysctl -w net.ipv4.ip_forward=0
```

Desde `CL01`, `ping 192.168.20.50` debe fallar y `tracert` debe detenerse en `192.168.10.1`. Diagnosticar con `ip route` y `sysctl net.ipv4.ip_forward`, restaurar con `sudo sysctl -w net.ipv4.ip_forward=1` y verificar de nuevo.

### Fallo 2: gateway incorrecto en CL02

Cambiar temporalmente el gateway de `CL02` a `192.168.20.254`:

```bash
sudo ip route replace default via 192.168.20.254
ping -c 2 192.168.10.10
```

El ping debe fallar. Restaurar con `sudo netplan apply` o `sudo ip route replace default via 192.168.20.1`. Documentar cómo se detectó: `ip route`, `ping` al gateway correcto y `traceroute`.

### Fallo 3: DNS incorrecto

En `CL01`, consultar un servidor DNS inexistente:

```powershell
nslookup srv-dc01.andes.local 192.168.10.99
```

La consulta debe agotar tiempo. Verificar que el DNS correcto `192.168.10.10` sí responde. No cambiar la configuración permanentemente.

Registrar para cada fallo: síntoma, comando, salida, hipótesis, causa, acción y verificación.

## 11. Resultados esperados y criterios de verificación

| Criterio | Evidencia | Estado |
|---|---|---|
| SRV-DC01 tiene IP `.10/24` | `Get-NetIPConfiguration` | Cumple/No cumple |
| DHCP entrega IP a CL01 | `ipconfig /all` con lease | Cumple/No cumple |
| CL02 tiene `.50/24` y gateway `.1` | `ip -br addr`, `ip route` | Cumple/No cumple |
| Routing entre subredes | `ping` y `tracert` | Cumple/No cumple |
| DNS resuelve desde ambas subredes | `nslookup` y `dig` | Cumple/No cumple |
| ARP/ND visible | `arp -a` o `ip neigh` | Cumple/No cumple |
| Captura ICMP en router | `tcpdump` | Cumple/No cumple |
| Fallo inducido diagnosticado | informe con evidencia | Cumple/No cumple |

El laboratorio no se considera terminado si solo "hay ping". Debe existir evidencia de DHCP, DNS, routing y reversión de fallos.

## 12. Errores frecuentes y solución

| Error | Causa | Solución |
|---|---|---|
| CL01 obtiene `169.254.x.x` | DHCP no responde o VLAN incorrecta | Revisar switch virtual, scope y firewall |
| CL02 no alcanza LAN-10 | Forwarding deshabilitado o gateway mal | `sysctl net.ipv4.ip_forward`, `ip route` |
| DNS no resuelve desde CL02 | DNS inalcanzable o firewall | Probar `dig @192.168.10.10` y ruta |
| `netplan apply` deja sin red | YAML mal indentado o interfaz incorrecta | Acceso por consola, corregir YAML, `netplan try` |
| DHCP no autorizado en AD | Falta `Add-DhcpServerInDC` | Autorizar y reiniciar servicio DHCP |
| Hipervisor sin red | Nombre de red interna distinto | Igualar `LAN-10`/`LAN-20` en todas las VM |
| Windows Server sin Internet | Falta NAT o gateway | Configurar NAT del host o usar solo LAN |
| `tracert` se detiene en `.1` | Ruta o forwarding | Revisar `ip route` y `ip_forward` |

## 13. Entregables

1. Diagrama de topología con subredes, IP y roles.
2. Tabla de direccionamiento y recursos de cada VM.
3. Captura de `ipconfig /all` de `CL01` con lease DHCP.
4. Captura de `ip -br addr` y `ip route` de `CL02`.
5. Salida de `ping`, `tracert` y `pathping` entre subredes.
6. Salida de `nslookup` y `dig` para `srv-dc01.andes.local`.
7. Captura de `tcpdump` con ICMP request/reply.
8. Informe de los tres fallos inducidos con causa y reversión.
9. Conclusión sobre el diseño y una mejora recomendada.

## 14. Limpieza y seguridad

- Detener las VM antes de borrar discos o switches virtuales.
- Guardar capturas y salidas en la carpeta de entregables, no dentro de las VM.
- Eliminar checkpoints temporales después de validar; un checkpoint no es un respaldo.
- Si se crearon switches internos solo para el laboratorio, eliminarlos con `Remove-VMSwitch` cuando ya no se usen.
- No conectar `LAN-10` o `LAN-20` a la red corporativa.
- No usar contraseñas reales de Andes ni de la empresa del estudiante.
- Las ISO de evaluación tienen vigencia limitada; no usar el laboratorio en producción.
- Documentar la configuración antes de desmontar el entorno.

## 15. Referencias

- [Microsoft Learn — Hyper-V overview](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/hyper-v-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — New-VM](https://learn.microsoft.com/en-us/powershell/module/hyper-v/new-vm) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Add-DhcpServerv4Scope](https://learn.microsoft.com/en-us/powershell/module/dhcpserver/add-dhcpserverv4scope) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Add-DnsServerResourceRecordA](https://learn.microsoft.com/en-us/powershell/module/dnsserver/add-dnsserverresourcerecorda) — Documentación oficial. Consultado: 2026-12-11.
- [Ubuntu — Network Configuration](https://ubuntu.com/server/docs/network-configuration) — Documentación oficial. Consultado: 2026-12-11.
- [Netplan — Documentation](https://netplan.readthedocs.io/en/stable/) — Documentación oficial. Consultado: 2026-12-11.
- [Linux man-pages — ip(8)](https://man7.org/linux/man-pages/man8/ip.8.html) — Documentación oficial. Consultado: 2026-12-11.
- [Wireshark — User's Guide](https://www.wireshark.org/docs/wsug_html_chunked/) — Documentación oficial. Consultado: 2026-12-11.

## 16. Navegación

- [README del módulo](README.md)
- [Lección 01: fundamentos](01-fundamentos-osi-tcpip-ethernet.md)
- [Lección 02: IPv4, IPv6 y subnetting](02-ipv4-ipv6-subnetting.md)
- [Lección 03: switches, VLAN y routing](03-switches-vlan-routing-nat.md)
- [Lección 04: Wi-Fi y cableado](04-wifi-cableado-seguridad.md)
- [Lección 05: diagnóstico](05-diagnostico-conectividad.md)
- [Módulo 12 — Virtualización](../12-virtualizacion/README.md)
