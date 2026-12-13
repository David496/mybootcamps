# Laboratorio 19: telefonía IP y sala de colaboración

## Objetivo

Montar una central IP de laboratorio con Asterisk, registrar dos softphones, realizar llamadas internas, capturar la señalización SIP y el audio RTP, validar marcas de QoS y ejecutar una lista de verificación de una sala de videoconferencia. El resultado debe demostrar que el estudiante sabe operar el servicio y explicar cada falla con evidencia.

## Escenario empresarial

Andes Soluciones S.A.C. necesita un piloto de telefonía IP antes de reemplazar su central analógica. La sede principal usa la red 192.168.10.0/24 y el dominio `andes.local`. Se habilitará una central Asterisk en `SRV-PBX01` (192.168.10.12), dos extensiones de prueba (2101 y 2102) y una sala de reuniones con cámara y micrófono USB. El piloto debe quedar documentado para que otra persona pueda repetirlo sin preguntar.

## Requisitos

| Recurso | Mínimo | Recomendado |
|---|---|---|
| Equipo anfitrión | 16 GB de RAM, CPU con virtualización | 16 GB o más, SSD |
| Virtualización | VirtualBox 7.x o VMware Workstation/Player vigente | VirtualBox con red puente |
| Máquina virtual | Ubuntu Server 24.04 LTS, 2 vCPU, 2 GB RAM, 20 GB disco | 4 vCPU, 4 GB RAM |
| Sistema cliente | Windows 10/11 con dos softphones o dos equipos | Un equipo por extensión |
| Softphone | MicroSIP o Linphone vigente | Cliente SIP con registro UDP |
| Red | Acceso a Internet para paquetes y NTP | Switch administrable para VLAN y QoS |
| Captura | Wireshark y tshark instalados | Puerto espejo en switch |
| AV | Cámara y micrófono USB | Sala con pantalla y altavoces |

Software y licencias: Ubuntu Server es software libre; Asterisk es GPLv2; Wireshark es GPLv2; MicroSIP es GPL; VirtualBox es GPLv3 con extensiones bajo licencia propia. Verifique la versión y la licencia vigente antes de instalar.

## Topología

```mermaid
flowchart LR
  W10[Windows 10/11<br/>Softphone 2101<br/>192.168.10.20] --> SW[Switch de laboratorio<br/>192.168.10.0/24]
  W11[Segundo equipo o VM<br/>Softphone 2102<br/>192.168.10.21] --> SW
  SW --> PBX[SRV-PBX01<br/>Asterisk<br/>192.168.10.12]
  PBX --> NTP[NTP andes.local<br/>192.168.10.10]
  SW --> GW[Gateway<br/>192.168.10.1]
  GW --> NET[Internet]
  AV[PC de sala<br/>cámara y micrófono USB] --> SW
```

En un entorno con switch administrable se puede agregar la VLAN de voz 20 con subred 192.168.30.0/24, pero este laboratorio funciona en una red plana para reducir dependencias. La VLAN y la QoS se documentan y se validan en la medida en que el hardware del laboratorio lo permita.

## Parte A: preparar la máquina virtual y la red

1. Cree una máquina virtual con Ubuntu Server 24.04 LTS, 2 vCPU, 2 GB de RAM y 20 GB de disco.
2. Configure la red de la VM en modo puente para que obtenga presencia en la red 192.168.10.0/24.
3. Instale el sistema con OpenSSH habilitado y un usuario administrador de laboratorio.
4. Inicie sesión y actualice:

```bash
sudo apt update
sudo apt upgrade -y
sudo reboot
```

5. Identifique la interfaz de red:

```bash
ip -brief link
ip -brief address
```

6. Configure una IP estática con netplan. Reemplace `ens33` por el nombre real de la interfaz:

```yaml
network:
  version: 2
  ethernets:
    ens33:
      dhcp4: no
      addresses:
        - 192.168.10.12/24
      routes:
        - to: default
          via: 192.168.10.1
      nameservers:
        addresses:
          - 192.168.10.10
          - 1.1.1.1
```

```bash
sudo nano /etc/netplan/50-cloud-init.yaml
sudo netplan try
sudo netplan apply
ip -brief address
ping -c 4 192.168.10.1
```

Si el archivo de netplan tiene otro nombre, edite el existente. No cree dos archivos con la misma interfaz: netplan puede aplicar una configuración inesperada.

7. Confirme la hora y la zona horaria:

```bash
timedatectl
sudo timedatectl set-timezone America/Lima
timedatectl
```

8. Verifique la conectividad con el equipo Windows:

```powershell
ping 192.168.10.12
Test-NetConnection -ComputerName 192.168.10.12 -Port 22
```

No continúe si la VM no es alcanzable. Un problema de red puente o de firewall del anfitrión debe resolverse antes de instalar la central.

## Parte B: instalar y configurar Asterisk

1. Instale Asterisk desde los repositorios de Ubuntu:

```bash
sudo apt install -y asterisk
sudo systemctl enable --now asterisk
sudo systemctl status asterisk --no-pager
sudo asterisk -rx "core show version"
```

2. Guarde una copia de la configuración original:

```bash
sudo cp /etc/asterisk/pjsip.conf /etc/asterisk/pjsip.conf.bak
sudo cp /etc/asterisk/extensions.conf /etc/asterisk/extensions.conf.bak
```

3. Edite `/etc/asterisk/pjsip.conf` con la siguiente configuración mínima. Sustituya las contraseñas por valores propios del laboratorio y no los reutilice fuera de él:

```ini
[transport-udp]
type=transport
protocol=udp
bind=0.0.0.0:5060

[2101]
type=endpoint
context=internos
disallow=all
allow=ulaw
allow=alaw
auth=2101
aors=2101
callerid=Laboratorio 2101 <2101>
direct_media=no
force_rport=yes
rewrite_contact=yes
rtp_symmetric=yes

[2101]
type=auth
auth_type=userpass
username=2101
password=ClaveLab-2101

[2101]
type=aor
max_contacts=2
remove_existing=yes
qualify_frequency=30

[2102]
type=endpoint
context=internos
disallow=all
allow=ulaw
allow=alaw
auth=2102
aors=2102
callerid=Laboratorio 2102 <2102>
direct_media=no
force_rport=yes
rewrite_contact=yes
rtp_symmetric=yes

[2102]
type=auth
auth_type=userpass
username=2102
password=ClaveLab-2102

[2102]
type=aor
max_contacts=2
remove_existing=yes
qualify_frequency=30
```

4. Edite `/etc/asterisk/extensions.conf` y agregue el contexto `internos`:

```ini
[general]
static=yes
writeprotect=no
clearglobalvars=no

[internos]
exten => 2101,1,NoOp(Llamada interna a 2101)
 same => n,Dial(PJSIP/2101,20)
 same => n,Hangup()
exten => 2102,1,NoOp(Llamada interna a 2102)
 same => n,Dial(PJSIP/2102,20)
 same => n,Hangup()
```

5. Valide la configuración y recargue:

```bash
sudo asterisk -rx "pjsip show endpoints"
sudo asterisk -rx "pjsip reload"
sudo asterisk -rx "dialplan reload"
sudo asterisk -rx "dialplan show internos"
```

6. Abra los puertos en el firewall de la VM. En un laboratorio aislado es aceptable; en producción se limita a las redes de voz y a las IP del proveedor:

```bash
sudo ufw allow 22/tcp
sudo ufw allow 5060/udp
sudo ufw allow 10000:20000/udp
sudo ufw enable
sudo ufw status verbose
```

Advertencia: habilitar UFW por SSH puede cortar la sesión si el puerto 22 no está permitido. Ejecute la regla antes de `ufw enable` y tenga acceso a la consola de la VM.

7. Verifique que Asterisk escucha SIP:

```bash
sudo ss -lunp | grep 5060
sudo asterisk -rx "pjsip show transports"
```

## Parte C: registrar los softphones y llamar

1. Instale MicroSIP o Linphone en el equipo Windows.
2. Cree una cuenta SIP con estos datos:

| Campo | Valor |
|---|---|
| Usuario / extensión | 2101 |
| Contraseña | La definida en `pjsip.conf` |
| Dominio / servidor | 192.168.10.12 |
| Puerto | 5060 |
| Transporte | UDP |
| Nombre visible | Laboratorio 2101 |

3. Repita en el segundo equipo o VM con la extensión 2102.
4. Confirme en la central que ambos endpoints están registrados:

```bash
sudo asterisk -rx "pjsip show endpoints"
sudo asterisk -rx "pjsip show contacts"
```

La salida debe mostrar `Available` o un contacto con estado `Avail`. Si aparece `Unavailable`, revise credenciales, transporte y conectividad.

5. Desde 2101 marque 2102. Conteste en 2102, hable durante 30 segundos y cuelgue.
6. Repita la llamada en sentido contrario.
7. Pruebe una llamada a una extensión inexistente, por ejemplo 2199, y observe el código de respuesta.
8. Revise los canales activos durante una llamada:

```bash
sudo asterisk -rx "core show channels"
```

9. Active el registro SIP solo durante una prueba acotada:

```text
sudo asterisk -rvvv
pjsip set logger on
```

10. Salga de la consola con `exit` y desactive el logger si ya no lo necesita.

## Parte D: capturar SIP y RTP, y validar QoS

1. Instale Wireshark en Windows. Ejecute como administrador solo si es necesario capturar en una interfaz específica.
2. Seleccione la interfaz de red del laboratorio y comience la captura.
3. Filtre la señalización:

```text
sip
```

4. Genere una llamada de 30 segundos entre 2101 y 2102. Debe observar `REGISTER`, `INVITE`, `100 Trying`, `180 Ringing`, `200 OK`, `ACK`, `BYE` y los `200 OK` correspondientes.
5. Abra `Telephony > SIP > Flow` para revisar la secuencia completa.
6. Cambie el filtro a `rtp` y abra `Telephony > RTP > Show All Streams`.
7. Anote codec, paquetes, pérdida, jitter y duración de la secuencia.
8. Guarde la captura como `evidencia-sip-rtp.pcapng` en la carpeta de entregables.
9. Verifique la marca DSCP en un paquete RTP. En Wireshark, revise `IP > Differentiated Services Field`.
10. En Windows, cree una política local de QoS para el softphone:

```powershell
New-NetQosPolicy -Name "Lab-Voz-EF" `
  -AppPathNameMatchCondition "MicroSIP.exe" `
  -DSCPAction 46 `
  -NetworkProfile All

Get-NetQosPolicy | Format-Table Name, AppPathNameMatchCondition, DSCPAction
```

11. Repita la captura y compare la marca. La política local marca el tráfico saliente del equipo, pero no garantiza que el switch o el router respeten la prioridad. Documente esa limitación.
12. Elimine la política al terminar:

```powershell
Remove-NetQosPolicy -Name "Lab-Voz-EF" -Confirm:$false
```

### Análisis mínimo esperado

| Métrica | Dónde se obtiene | Interpretación |
|---|---|---|
| Registro | `REGISTER` y `200 OK` | El endpoint está autenticado. |
| Ruta de llamada | `INVITE` y `200 OK` | La central enruta al destino correcto. |
| Codec | SDP y RTP | Debe coincidir con lo permitido. |
| Puertos RTP | SDP y flujo RTP | Deben estar dentro del rango permitido. |
| Pérdida | Estadísticas RTP | Cercana a cero en red local. |
| Jitter | Estadísticas RTP | Bajo y estable en red local. |
| DSCP | Cabecera IP | Debe reflejar la política aplicada. |

## Parte E: sala de colaboración

1. Conecte una cámara y un micrófono USB al equipo de sala o al equipo de laboratorio.
2. Verifique que Windows los detecta:

```powershell
Get-PnpDevice -Class Camera | Format-Table FriendlyName, Status
Get-PnpDevice -Class AudioEndpoint | Format-Table FriendlyName, Status
Get-CimInstance Win32_SoundDevice | Format-Table Name, Status
```

3. Abra la aplicación de cámara y confirme imagen. Revise el obturador y la lente.
4. Abra la configuración de sonido y confirme el micrófono y el altavoz predeterminados.
5. Grabe diez segundos de voz y escuche la reproducción. Verifique volumen, ruido y eco.
6. Ejecute una reunión de prueba de Teams con un compañero o una segunda cuenta.
7. Confirme video, audio y uso compartido.
8. Complete la ficha de sala:

```text
Sala: Directorio
Ubicación: Sede Lima, piso 3
Cuenta de sala: sala-directorio (cuenta de recurso de laboratorio)
Pantalla: marca y modelo
Cámara: marca, modelo y número de serie
Micrófono: marca, modelo y tipo de conexión
Altavoces: marca y modelo
Computadora de sala: nombre, IP y versión de la aplicación
Entradas: HDMI 1, HDMI 2, USB-C
Contacto de soporte: mesa de ayuda de Andes Soluciones
Fecha de verificación: 2026-12-11
```

9. Documente el estado inicial y cualquier limitación del laboratorio, por ejemplo ausencia de switch administrable o de licencia de Teams Rooms.

## Resultados esperados y criterios de verificación

| Criterio | Evidencia | Aprobado si |
|---|---|---|
| Central operativa | `core show version` | Asterisk responde y el servicio está activo. |
| Endpoints registrados | `pjsip show endpoints` | 2101 y 2102 aparecen disponibles. |
| Llamada interna | Captura SIP | Hay `INVITE`, `200 OK`, `ACK` y `BYE`. |
| Audio bidireccional | Captura RTP | Se observan paquetes en ambos sentidos. |
| QoS | Captura y `Get-NetQosPolicy` | La marca DSCP se aplica y se documenta su alcance. |
| Sala AV | Ficha y prueba de reunión | Cámara, micrófono, altavoz y pantalla funcionan. |
| Documentación | Entregables | Otro estudiante puede repetir el procedimiento. |

## Errores frecuentes y solución

| Error | Causa probable | Solución |
|---|---|---|
| La VM no responde | Red puente mal configurada | Revisar adaptador, IP y firewall del anfitrión. |
| Asterisk no inicia | Error de sintaxis en la configuración | `asterisk -rx "core show settings"` y revisar logs. |
| Softphone no registra | Contraseña, usuario o puerto incorrecto | Revisar `pjsip.conf`, transporte y credenciales. |
| Registra pero no llama | Contexto o dialplan ausente | Verificar `context=internos` y `dialplan show internos`. |
| Llamada sin audio | RTP bloqueado, NAT o `direct_media` | Revisar firewall, SDP y `rtp_symmetric`. |
| Wireshark no ve RTP | Captura en interfaz equivocada | Elegir la interfaz correcta y filtrar `rtp`. |
| No se aplica DSCP | Política mal escrita o tráfico no coincidente | Revisar nombre del ejecutable y `Get-NetQosPolicy`. |
| Cámara no aparece | USB, obturador o controlador | Probar otro cable, puerto y equipo. |
| Micrófono con eco | Altavoz cerca del micrófono | Bajar volumen, separar dispositivos y activar cancelación. |

## Entregables

1. `evidencia-sip-rtp.pcapng` con una llamada completa.
2. Captura de pantalla de `pjsip show endpoints` y de la llamada establecida.
3. Archivo `pjsip.conf` y `extensions.conf` del laboratorio, sin contraseñas reales.
4. Tabla de puertos y reglas de firewall usadas.
5. Resultado de `Get-NetQosPolicy` y explicación de su alcance.
6. Ficha de la sala AV con inventario y prueba realizada.
7. Informe breve de incidentes encontrados y cómo se resolvieron.
8. Diagrama de topología actualizado en Mermaid.

## Limpieza del entorno

1. Cierre las llamadas y detenga los softphones.
2. Elimine la política de QoS de laboratorio si ya no se usa.
3. Detenga y apague la VM, o restaure la instantánea inicial.
4. Elimine capturas que contengan audio o datos personales.
5. Retire cables y dispositivos USB de prueba.
6. Restaure la configuración de red del equipo si se modificó.
7. Registre en el informe qué se eliminó y qué se conserva como evidencia.

## Seguridad y consideraciones finales

- Use contraseñas de laboratorio distintas de cualquier contraseña real.
- No exponga Asterisk a Internet sin SBC, firewall y reglas de seguridad.
- No capture tráfico de usuarios reales; use cuentas y llamadas de prueba.
- Trate el audio como dato personal y elimine las capturas al terminar.
- No habilite servicios de administración innecesarios.
- Documente las limitaciones del laboratorio y no las presente como diseño de producción.
- Si el laboratorio se ejecuta en una red corporativa, solicite autorización antes de abrir puertos o ejecutar capturas.

## Navegación

- [Volver al README del módulo](README.md)
- [Lección 01: VoIP, SIP y QoS](01-voip-sip-qos.md)
- [Lección 02: Videoconferencia, salas y equipos AV](02-videoconferencia-salas-av.md)
