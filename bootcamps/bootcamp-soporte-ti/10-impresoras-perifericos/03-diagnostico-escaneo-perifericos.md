# Lección 03 — Diagnóstico, escaneo y periféricos

## Introducción y objetivos

Cuando un usuario dice “la impresora no funciona”, puede haber un atasco, un driver incorrecto, una cola bloqueada, una VLAN mal configurada o un documento con un formato que el equipo no interpreta. El diagnóstico eficaz consiste en aislar la capa afectada y comprobar una hipótesis a la vez. La misma lógica se aplica al escaneo y a los periféricos: monitor, dock, teclado, cámara, lector de códigos o UPS.

Al finalizar la lección, el estudiante podrá:

- Diagnosticar problemas de impresión por capas: física, red, driver, spooler y aplicación.
- Retirar atascos sin dañar el equipo y prevenir recurrencias.
- Relacionar defectos de calidad con tóner, tambor, fusor, papel o configuración.
- Resolver problemas de conectividad de impresoras de red.
- Configurar escaneo a carpeta y a correo con permisos seguros.
- Diagnosticar escáneres, docks, monitores y otros periféricos empresariales.
- Documentar la evidencia y decidir cuándo escalar al fabricante.

## 1. Método de diagnóstico por capas

```mermaid
flowchart TD
  A["No imprime"] --> B["Capa física: energía, papel, cables, atasco"]
  B --> C["Capa de red: IP, VLAN, puerto, firewall"]
  C --> D["Capa de driver: modelo, arquitectura, lenguaje"]
  D --> E["Capa de spooler: cola, servicio, disco"]
  E --> F["Capa de aplicación: documento, tamaño, formato"]
  F --> G["Capa de usuario: permisos, sesión, impresora predeterminada"]
```

Orden recomendado:

1. Confirmar que el equipo enciende y no muestra un error de hardware.
2. Revisar papel, tóner, atasco y bandejas.
3. Comprobar la conexión física o de red.
4. Revisar la cola y el servicio Spooler.
5. Confirmar driver y puerto.
6. Probar desde otra aplicación y otro usuario.
7. Revisar el documento y la configuración de la aplicación.
8. Escalar con evidencia si el fallo es del hardware.

## 2. Atascos de papel

### 2.1 Dónde se producen

| Zona | Causa habitual | Cuidado |
|---|---|---|
| Bandeja | Papel húmedo, guías flojas, sobrecarga | No forzar la pila |
| Alimentación | Rodillo sucio o gastado | Limpiar o sustituir |
| Registro | Hoja arrugada o mal alineada | Retirar en el sentido del recorrido |
| Fusor | Papel enrollado, alta temperatura | Esperar enfriamiento |
| Dúplex | Papel grueso o curvado | Revisar la unidad de dúplex |
| Salida | Bandeja llena o tope mal puesto | Retirar hojas con cuidado |
| ADF | Originales engrapados o rodillos sucios | Revisar una hoja a la vez |

### 2.2 Procedimiento para retirar un atasco

1. Detener la impresión desde el panel o la cola.
2. Apagar el equipo si el manual lo indica; en el fusor, esperar a que enfríe.
3. Abrir la cubierta indicada por el mensaje.
4. Localizar el papel y retirarlo **en la dirección del recorrido**, con las dos manos.
5. No tirar con fuerza ni usar objetos metálicos.
6. Revisar que no queden fragmentos, grapas o plástico.
7. Cerrar las cubiertas y encender.
8. Confirmar que el error desaparece.
9. Imprimir una página de prueba.
10. Registrar la ubicación y la frecuencia del atasco.

Un atasco que se repite en la misma zona indica un problema mecánico o de material, no mala suerte. Revisar rodillos, separador, guías, sensores y tipo de papel.

### 2.3 Prevención

- Usar el gramaje y tipo de papel admitidos.
- Airear y alinear la pila antes de cargarla.
- No llenar la bandeja por encima de la marca.
- Guardar el papel en lugar seco.
- Retirar grapas y clips antes de escanear o copiar.
- Limpiar rodillos y sensores según el plan.
- Sustituir rodillos gastados antes de que fallen.

## 3. Defectos de calidad

| Defecto | Causa probable | Comprobación | Acción |
|---|---|---|---|
| Impresión tenue | Tóner bajo, modo ahorro, transferencia débil | Nivel y configuración | Cambiar tóner, desactivar ahorro |
| Fondo gris | Tambor desgastado, tóner incorrecto | Página de prueba | Mantenimiento o cambio de unidad |
| Líneas blancas verticales | Láser obstruido, tambor rayado | Página interna | Limpiar o sustituir |
| Líneas negras | Tambor, cuchilla de limpieza, fusor | Patrón y ubicación | Servicio técnico |
| Puntos repetidos | Rodillo o tambor con marca | Medir la separación | Sustituir el componente |
| Fantasma (ghosting) | Fusor o tambor | Segunda página | Revisar fusor |
| Tóner se borra | Fusor frío, papel inadecuado | Frotar la salida | Ajustar tipo de papel o fusor |
| Manchas | Derrame, rodillo sucio, papel húmedo | Inspección visual | Limpiar o cambiar papel |
| Arrugas | Humedad, fusor, guías | Probar papel nuevo | Corregir papel o mecánica |
| Curvatura | Papel, fusor, bandeja | Cambiar bandeja | Ajustar o sustituir |
| Colores incorrectos | Cartucho, calibración, configuración | Página de color | Calibrar o cambiar cartucho |
| Caracteres extraños | Driver o lenguaje incorrecto | Probar otro driver | Reinstalar driver correcto |
| Páginas en blanco | Precinto del cartucho, datos, driver | Página interna | Revisar cartucho y archivo |
| Impresión lenta | Red, resolución, dúplex, spooler | Medir y comparar | Ajustar configuración |

Para los defectos repetitivos, medir la distancia entre marcas ayuda a identificar el rodillo o el tambor. El manual del fabricante indica el diámetro de cada componente. No se cambia el fusor por una mancha sin descartar el tóner y el tambor.

## 4. Conectividad de impresoras de red

### 4.1 Comprobaciones básicas

```powershell
Test-NetConnection -ComputerName 192.168.10.50 -Port 9100
Test-NetConnection -ComputerName 192.168.10.50 -Port 443
Get-NetIPAddress -AddressFamily IPv4 | Select-Object InterfaceAlias, IPAddress, PrefixLength
Get-NetNeighbor -IPAddress 192.168.10.50
Get-PrinterPort | Where-Object Name -like "*192.168.10.50*"
```

Interpretación:

- **Ping responde, 9100 no:** el equipo está vivo, pero el servicio RAW está deshabilitado o hay firewall.
- **Ping no responde, 443 sí:** el equipo ignora ICMP; no es concluyente.
- **Ningún puerto responde:** IP incorrecta, VLAN, cable, Wi-Fi o equipo apagado.
- **Responde y no imprime:** revisar cola, driver y puerto.
- **Responde de forma intermitente:** IP duplicada, Wi-Fi inestable o switch saturado.

### 4.2 Causas frecuentes

| Causa | Síntoma | Solución |
|---|---|---|
| IP duplicada | Impresora intermitente o ajena | Reserva DHCP y IP única |
| VLAN incorrecta | No hay ruta al puerto | Corregir VLAN o routing |
| Firewall | Ping sí, impresión no | Abrir 9100/631 solo desde la red necesaria |
| WSD | La impresora aparece y desaparece | Crear puerto TCP/IP manual |
| DNS | El nombre no resuelve | Usar IP o corregir DNS |
| Driver | Cola avanza pero no imprime | Instalar driver correcto |
| Spooler | Trabajos en error | Reiniciar servicio y limpiar cola |
| Servidor de impresión | Varios usuarios afectados | Revisar servidor, RPC y permisos |

### 4.3 Impresión desde móviles

Opciones:

- **IPP/AirPrint:** el móvil descubre la impresora en la misma red; requiere que el equipo lo soporte.
- **Aplicación del fabricante:** configuración por Wi-Fi Direct o nube.
- **Correo a impresión:** algunos fabricantes ofrecen una dirección de correo; revisar seguridad.
- **Universal Print:** servicio de Microsoft 365 para imprimir desde clientes administrados; requiere configuración y licencia.

No se habilita Wi-Fi Direct abierto en una red corporativa sin política de seguridad.

## 5. Spooler y cola bloqueada

```powershell
Get-Service -Name Spooler | Select-Object Name, Status, StartType
Get-PrintJob -PrinterName "PRN-RECEPCION" |
    Select-Object Id, DocumentName, UserName, JobStatus, Size
Get-WinEvent -LogName "Microsoft-Windows-PrintService/Admin" -MaxEvents 20 |
    Select-Object TimeCreated, Id, LevelDisplayName, Message
```

Secuencia de recuperación:

1. Identificar el trabajo bloqueado y el usuario.
2. Intentar eliminar solo ese trabajo con `Remove-PrintJob`.
3. Si la cola no responde, detener el spooler.
4. Respaldar o revisar los archivos de `C:\Windows\System32\spool\PRINTERS`.
5. Eliminar el contenido con autorización.
6. Iniciar el spooler y probar.
7. Revisar espacio en disco y permisos de la carpeta.
8. Documentar el documento y la causa.

Si el problema se repite con un tipo de archivo, revisar el driver o el procesador de impresión. No se cambia el print processor a uno de terceros sin indicación del fabricante.

## 6. Escáneres y digitalización

### 6.1 Tipos y componentes

| Tipo | Uso | Consideración |
|---|---|---|
| Escáner de mesa | Documentos sueltos, fotos | Cristal y tapa |
| ADF | Lotes de documentos | Rodillos y separador |
| Escáner de red | Digitalización directa a correo/carpeta | Configuración web y credenciales |
| Escáner de mano | Lectura de códigos o documentos | Menos estable |
| Cámara del móvil | Captura rápida | Calidad y encuadre variables |

Interfaces:

- **WIA:** interfaz nativa de Windows; buena para aplicaciones básicas.
- **TWAIN:** estándar de la industria; permite controlar el escáner desde la aplicación.
- **ISIS:** usado en digitalización de alto volumen.
- **Red:** el escáner envía por SMB, SMTP, FTP o conectores cloud.

### 6.2 Parámetros de escaneo

| Parámetro | Recomendación |
|---|---|
| Resolución | 200–300 dpi para texto; 300–600 para OCR; más para fotografías |
| Color | Blanco y negro o escala de grises para texto |
| Dúplex | Activar para ahorrar papel y tiempo |
| Formato | PDF para documentos; PDF/A para archivo; JPEG para imágenes |
| OCR | Activar si se necesita texto buscable |
| Compresión | Equilibrar calidad y tamaño |
| Nombre | `AAAAMMDD-area-consecutivo.pdf` |

El tamaño del archivo crece con resolución, color y cantidad de páginas. Un lote de 100 páginas a color y 600 dpi puede superar el límite de correo. Para lotes grandes, usar carpeta o almacenamiento en la nube.

### 6.3 Escaneo a carpeta (SMB)

Requisitos:

1. Recurso compartido en un servidor de archivos, por ejemplo `\\SRV-FS01\Escaneos`.
2. Cuenta de servicio dedicada, sin privilegios de administrador.
3. Permisos SMB y NTFS de escritura para esa cuenta.
4. Conectividad desde el escáner al puerto 445/TCP.
5. Configuración del escáner con servidor, ruta, usuario y contraseña.
6. SMB v2/v3 habilitado; SMBv1 deshabilitado salvo excepción documentada.

```powershell
# Crear la carpeta y el recurso compartido en el servidor de archivos
New-Item -Path "D:\Escaneos" -ItemType Directory -Force
New-SmbShare -Name "Escaneos" -Path "D:\Escaneos" `
    -FullAccess "ANDES\svc-escaneo"

# Permisos NTFS equivalentes
icacls "D:\Escaneos" /grant "ANDES\svc-escaneo:(OI)(CI)M"

# Verificar desde el equipo cliente
Test-Path "\\SRV-FS01\Escaneos"
Get-SmbShareAccess -Name "Escaneos"
```

La cuenta `svc-escaneo` debe tener contraseña robusta, cambio controlado y prohibición de inicio de sesión interactivo. No se usa una cuenta de administrador de dominio: si el escáner se compromete, el atacante obtiene demasiado poder.

Si el escáner no admite credenciales, no se habilita el acceso invitado. Se actualiza el firmware, se usa otro método (correo o nube) o se aísla el equipo en una VLAN con un recurso dedicado.

### 6.4 Escaneo a correo

El escáner envía el archivo a un servidor SMTP. Opciones habituales:

| Opción | Funcionamiento | Riesgo |
|---|---|---|
| SMTP autenticado | Usa una cuenta y contraseña | Credenciales en el dispositivo |
| Relay interno | Un servidor autoriza por IP | Requiere segmentación y control |
| API/OAuth del fabricante | Autorización moderna | Depende del modelo |
| Servicio en la nube | El fabricante media el envío | Datos fuera de la red |

Para Microsoft 365, la autenticación SMTP básica está deshabilitada por defecto en muchos tenants. Si se habilita para un dispositivo, debe ser una cuenta dedicada y restringida:

```powershell
Connect-ExchangeOnline -UserPrincipalName admin@andes.com.pe
Get-CASMailbox -Identity "escaneo@andes.com.pe" |
    Select-Object DisplayName, SmtpClientAuthenticationDisabled

# Habilitar solo para la cuenta de escaneo, con aprobación de seguridad
Set-CASMailbox -Identity "escaneo@andes.com.pe" `
    -SmtpClientAuthenticationDisabled $false
```

Comprobaciones:

```powershell
Test-NetConnection -ComputerName smtp.office365.com -Port 587
```

Configuración típica del dispositivo:

- Servidor: `smtp.office365.com`.
- Puerto: `587`.
- Cifrado: STARTTLS.
- Autenticación: activada con la cuenta dedicada.
- Remitente: la misma cuenta o una dirección autorizada.
- Límite de tamaño: según el servicio y el dispositivo.

Buenas prácticas:

- Cuenta dedicada, licencia mínima y contraseña gestionada.
- Restringir el inicio de sesión y el envío.
- Monitorear rebotes y uso anómalo.
- No habilitar SMTP AUTH para toda la organización.
- Preferir OAuth o un relay interno si el equipo lo permite.
- Documentar la excepción y revisarla.

### 6.5 Escaneo a la nube

Muchos equipos permiten enviar a OneDrive, SharePoint, Google Drive o Dropbox mediante un conector. Requiere autorización moderna y una cuenta de servicio. Revisar:

- Permisos mínimos de la cuenta.
- Carpeta de destino y retención.
- Cifrado en tránsito.
- Aprobación de seguridad y protección de datos.
- Compatibilidad del firmware.

## 7. Periféricos empresariales

| Periférico | Problema típico | Comprobación |
|---|---|---|
| Monitor | Sin señal, resolución incorrecta | Cable, entrada, `Get-PnpDevice -Class Monitor` |
| Dock | No reconoce monitor o red | Firmware, alimentación, USB-C/Thunderbolt |
| Teclado/ratón | No responde, teclas pegadas | Otro puerto, pila, `Get-PnpDevice` |
| Webcam | No disponible en Teams | Privacidad, driver, aplicación |
| Auriculares | Audio en dispositivo equivocado | Dispositivo predeterminado, Teams |
| Lector de códigos | No lee o agrega caracteres | Modo teclado, configuración, cable |
| Impresora de etiquetas | Etiqueta en blanco o desalineada | Cinta, papel, calibración, densidad |
| Lector de tarjetas | No reconoce | Driver, puerto, aplicación |
| UPS | Batería baja o alerta | Carga, autonomía, software |

### 7.1 Diagnóstico de dispositivos

```powershell
Get-PnpDevice -Status Error |
    Select-Object Class, FriendlyName, Status, InstanceId

Get-PnpDevice -Class Monitor |
    Select-Object FriendlyName, Status, InstanceId

Get-CimInstance Win32_PnPEntity |
    Where-Object { $_.ConfigManagerErrorCode -ne 0 } |
    Select-Object Name, DeviceID, ConfigManagerErrorCode

Get-PnpDeviceProperty -InstanceId "<InstanceId>" `
    -KeyName "DEVPKEY_Device_DriverVersion"
```

`ConfigManagerErrorCode` distinto de cero indica un problema de driver o hardware. El código 28 significa que faltan drivers; el 10, que el dispositivo no puede iniciar. Se documenta el código antes de reinstalar.

### 7.2 Docks y monitores

1. Confirmar que el dock recibe alimentación.
2. Revisar el cable USB-C/Thunderbolt y probar otro.
3. Verificar que el monitor está en la entrada correcta.
4. Actualizar el firmware del dock y el driver de video.
5. Probar el monitor directamente en el portátil.
6. Revisar la resolución y la frecuencia compatibles.
7. Si es DisplayLink, instalar el driver correspondiente.
8. Documentar modelo, firmware y resultado.

### 7.3 Escáneres y cámaras

- Probar con la aplicación nativa de Windows (Escáner y cámara).
- Revisar WIA/TWAIN y el driver del fabricante.
- Confirmar que el dispositivo no está en uso por otra aplicación.
- Revisar permisos de cámara en Windows y en Teams.
- Actualizar firmware y software del fabricante.

## 8. Procedimiento: diagnóstico de una impresión defectuosa

1. Imprimir la página de estado interna del equipo.
2. Comparar el defecto interno con el documento del usuario.
3. Si el defecto aparece en la página interna, revisar consumibles y mecánica.
4. Si no aparece, revisar driver, aplicación y configuración de color.
5. Revisar el tipo y gramaje del papel.
6. Limpiar cristal, rodillos y ruta según corresponda.
7. Sustituir tóner o tambor con consumible conocido.
8. Probar con otro driver o desde otro equipo.
9. Documentar la muestra y la causa.
10. Escalar al fabricante si el defecto persiste en la página interna.

## 9. Diagnóstico de problemas frecuentes

| Síntoma | Causa probable | Comprobación | Solución |
|---|---|---|---|
| Atasco recurrente | Rodillo, papel o sensor | Zona y frecuencia | Limpiar, cambiar papel o rodillo |
| No imprime y la cola avanza | Driver o puerto | `Get-PrintJob`, `Get-Printer` | Corregir driver/puerto |
| La cola no avanza | Spooler o trabajo corrupto | Servicio y eventos | Reiniciar y limpiar |
| Impresión lenta | Red, resolución, dúplex | Comparar ajustes | Reducir resolución o revisar red |
| No escanea a carpeta | Permisos o SMB | `Test-Path`, eventos | Corregir cuenta y permisos |
| No escanea a correo | SMTP, TLS o credenciales | Puerto 587, configuración | Corregir autenticación |
| El escáner no aparece | Driver o red | `Get-PnpDevice`, IP | Instalar driver o TCP/IP |
| Monitor sin señal | Cable, entrada o dock | Probar directo | Cambiar cable/entrada |
| Dock intermitente | Alimentación o firmware | Otro puerto/cable | Actualizar firmware |
| Lector de códigos falla | Modo o configuración | Bloc de notas | Reconfigurar modo teclado |

## 10. Buenas prácticas y seguridad

- Verificar la identidad del usuario y el equipo antes de cambiar configuración.
- No usar cuentas de administrador para escaneo.
- Deshabilitar SMBv1 y protocolos heredados.
- Segmentar impresoras y escáneres en VLAN de dispositivos.
- Mantener firmware y drivers actualizados.
- Revisar los permisos de la carpeta de escaneo trimestralmente.
- Limitar el tamaño y el tipo de archivo aceptado.
- Aplicar retención y borrado seguro a documentos escaneados.
- No habilitar Wi-Fi Direct abierto ni acceso invitado.
- Documentar excepciones de SMTP AUTH y revisarlas.
- Proteger los datos personales y médicos que puedan escanearse.

## 11. Errores que debe evitar un profesional

- Tirar del papel atascado en sentido contrario y romper el sensor.
- Tocar el fusor caliente.
- Reinstalar Windows por una cola bloqueada.
- Dar permisos de administrador a la cuenta de escaneo.
- Habilitar SMTP AUTH para todo el tenant por un solo equipo.
- Compartir una carpeta de escaneo con “Todos”.
- Ignorar un defecto repetitivo y seguir cambiando tóner.
- Usar un cable USB largo o defectuoso y culpar al driver.
- Probar solo desde la aplicación del usuario.
- Cerrar el ticket sin una página de prueba.

## 12. Ejemplo práctico guiado

**Caso:** el escaneo a carpeta de la multifuncional de recepción dejó de funcionar después de cambiar la contraseña de la cuenta de servicio.

1. Confirmar que la multifuncional imprime y copia.
2. Revisar la configuración de escaneo: `\\SRV-FS01\Escaneos`, usuario `svc-escaneo`.
3. Probar `Test-Path "\\SRV-FS01\Escaneos"` desde un equipo de la misma red.
4. Revisar el estado de la cuenta y la fecha de expiración de la contraseña.
5. Actualizar la contraseña en el escáner y en el gestor correspondiente.
6. Verificar permisos SMB/NTFS.
7. Escanear una hoja de prueba y confirmar el archivo en la carpeta.
8. Revisar el registro del escáner si falla.
9. Documentar la causa y la rotación de credenciales.

**Resultado esperado:** el archivo aparece en la carpeta con el nombre esperado y la cuenta de servicio sigue con permisos mínimos.

## 13. Preguntas de repaso

1. ¿Cuál es el orden de diagnóstico por capas?
2. ¿Cómo se retira un papel atascado en el fusor?
3. ¿Qué defecto produce un tambor rayado?
4. ¿Qué diferencia hay entre WIA, TWAIN e ISIS?
5. ¿Qué permisos necesita una cuenta de escaneo a carpeta?
6. ¿Por qué no se debe habilitar SMTP AUTH para toda la organización?
7. ¿Qué comando revisa el estado de un dispositivo PnP?
8. ¿Qué se comprueba en un dock que no reconoce el monitor?
9. ¿Qué evidencia se guarda de una impresión defectuosa?
10. ¿Cuándo se escala una impresora al fabricante?

## 14. Referencias

- [Solución de problemas de impresión en Windows Server](https://learn.microsoft.com/en-us/troubleshoot/windows-server/printing/troubleshoot-printing-and-best-practices) — Documentación oficial. Consultado: 2026-12-11.
- [Print Spooler](https://learn.microsoft.com/windows/win32/printdocs/print-spooler) — Documentación oficial. Consultado: 2026-12-11.
- [Get-PrintJob](https://learn.microsoft.com/powershell/module/printmanagement/get-printjob) — Documentación oficial. Consultado: 2026-12-11.
- [Remove-PrintJob](https://learn.microsoft.com/powershell/module/printmanagement/remove-printjob) — Documentación oficial. Consultado: 2026-12-11.
- [Windows Imaging Component y escaneo](https://learn.microsoft.com/windows/win32/wia/-wia-startpage) — Documentación oficial. Consultado: 2026-12-11.
- [SMB y uso compartido de archivos](https://learn.microsoft.com/windows-server/storage/file-server/file-server-smb-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Autenticación de clientes SMTP en Exchange Online](https://learn.microsoft.com/exchange/mail-flow-best-practices/how-to-set-up-a-multifunction-device-or-application-to-send-email-using-microsoft-365-or-office-365) — Documentación oficial. Consultado: 2026-12-11.
- [Habilitar SMTP AUTH en Exchange Online](https://learn.microsoft.com/exchange/clients-and-mobile-in-exchange-online/authenticated-client-smtp-submission) — Documentación oficial. Consultado: 2026-12-11.
- [Get-PnpDevice](https://learn.microsoft.com/powershell/module/pnpdevice/get-pnpdevice) — Documentación oficial. Consultado: 2026-12-11.
- [Solución de problemas de impresión y escaneo](https://learn.microsoft.com/en-us/troubleshoot/windows-server/printing/troubleshoot-printing-and-best-practices) — Documentación oficial. Consultado: 2026-12-11.
