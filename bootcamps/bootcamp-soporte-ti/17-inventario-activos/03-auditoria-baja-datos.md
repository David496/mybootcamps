# Lección 03 — Auditoría, baja y protección de datos

**Módulo:** 17 — Inventario de activos  
**Duración estimada:** 3 horas  
**Empresa de referencia:** Andes Soluciones S.A.C. (`andes.local`, `192.168.10.0/24`)

## Introducción y objetivos

Un inventario solo es confiable cuando se contrasta con la realidad. La auditoría revela equipos no registrados, registros sin equipo, licencias sin derecho de uso y datos que siguen en dispositivos que deberían estar retirados. La baja, por su parte, es el momento de mayor riesgo: un formateo apresurado puede destruir evidencia o dejar información personal en un disco que se dona.

Esta lección cubre la auditoría del parque, la conciliación de hardware y software, la decisión de baja, la sanitización de medios y la disposición final con evidencia. El enfoque es defensivo, documentado y alineado con NIST SP 800-88 y la normativa de protección de datos personales aplicable en Perú.

Al terminar, el estudiante podrá:

1. Planificar una auditoría de activos con alcance, muestreo y evidencia.
2. Conciliar el inventario con un conteo físico y clasificar las diferencias.
3. Auditar software instalado contra derechos de uso y detectar shadow IT.
4. Calcular indicadores y redactar un informe de auditoría con acciones.
5. Ejecutar el proceso de baja con autorización, retiro de accesos y recuperación de licencias.
6. Elegir el método de sanitización adecuado según el tipo de medio.
7. Documentar la destrucción o disposición con certificados y cadena de custodia.
8. Proteger datos personales antes de reutilizar, donar o reciclar un equipo.

## 1. Auditoría de activos: tipos y alcance

| Tipo | Pregunta | Frecuencia sugerida | Evidencia |
|---|---|---|---|
| Física | ¿El equipo existe y está donde dice? | Anual o semestral | Conteo, fotos, etiqueta, firma |
| Lógica | ¿Coinciden hardware y software con el registro? | Trimestral | Reporte de agente, CSV, captura |
| Licencias | ¿Lo instalado está cubierto por un derecho? | Semestral o por renovación | Contratos, portal, inventario |
| Seguridad | ¿Hay datos o accesos indebidos? | Anual y ante incidentes | Revisión de accesos, cifrado, logs |
| Proceso | ¿Se cumplen alta, entrega, devolución y baja? | Anual | Muestras de actas y tickets |

La auditoría puede ser **completa** (todos los activos) o **por muestreo** (una selección representativa). Para activos críticos, servidores y equipos con datos sensibles, se recomienda cobertura total. Para el resto, un muestreo estratificado por sede, área y tipo permite detectar patrones con menos esfuerzo.

## 2. Planificación y evidencia

Antes de empezar, defina:

- **Alcance:** sedes, áreas, tipos de activo y periodo.
- **Objetivo:** exactitud del inventario, cumplimiento de licencias, verificación de bajas.
- **Criterios:** qué se considera coincidencia, faltante, sobrante o dato incorrecto.
- **Responsables:** auditor líder, soporte, dueño del activo, seguridad, compras.
- **Cronograma:** fechas, ventanas y dependencias.
- **Herramientas:** lector de códigos, formulario, exportación de la CMDB, PowerShell.
- **Confidencialidad:** quién puede ver los datos y cómo se almacenan.

La evidencia debe ser verificable: foto de la etiqueta y del número de serie, exportación con fecha, firma del custodio, ticket asociado. No se acepta "me confirmaron por chat" como única evidencia.

### 2.1 Autorización

La auditoría física puede interrumpir el trabajo y tocar equipos de usuarios. Coordine con jefaturas, comunique el propósito y acuerde ventanas. Para revisar datos personales se requiere autorización expresa y base legal; el auditor no debe abrir archivos de usuarios sin motivo.

## 3. Conciliación de hardware

### 3.1 Conteo físico

1. Exporte la CMDB a CSV con Asset ID, serie, hostname, ubicación y custodio.
2. Recorra las ubicaciones con el listado y marque cada activo encontrado.
3. Registre los que no figuran en la lista (sobrantes).
4. Registre los que figuran y no se encontraron (faltantes).
5. Anote diferencias de ubicación, custodio, estado y accesorios.
6. Tome una fotografía de la etiqueta cuando haya duda.
7. Cierre el conteo con firma del responsable del área.

### 3.2 Comparación automática

Suponga dos archivos: `cmdb.csv` (registro) y `conteo.csv` (verificación física). Ambos tienen una columna `Serie`.

```powershell
$cmdb   = Import-Csv .\cmdb.csv
$conteo = Import-Csv .\conteo.csv

Compare-Object -ReferenceObject $cmdb.Serie `
               -DifferenceObject $conteo.Serie `
               -IncludeEqual |
  Group-Object SideIndicator |
  Select-Object Name, Count
```

Interpretación:

| Indicador | Significado | Acción |
|---|---|---|
| `<=` | Solo está en la CMDB | Buscar el equipo; posible fantasma o préstamo |
| `=>` | Solo está en el conteo | Equipo no registrado; alta urgente |
| `==` | Coincide | Verificar atributos y estado |

Para ver los registros completos de los faltantes:

```powershell
$soloCmdb = Compare-Object $cmdb.Serie $conteo.Serie |
  Where-Object SideIndicator -eq '<=' |
  Select-Object -ExpandProperty InputObject

$cmdb | Where-Object Serie -in $soloCmdb |
  Select-Object AssetID, Hostname, Serie, Ubicacion, Custodio, Estado
```

### 3.3 Clasificación de diferencias

| Hallazgo | Causa típica | Tratamiento |
|---|---|---|
| Equipo no registrado | Compra directa, donación, ingreso sin alta | Registrar y regularizar |
| Registro sin equipo | Pérdida, robo, baja no procesada | Investigar, ajustar estado, denunciar si aplica |
| Ubicación distinta | Traslado sin actualización | Actualizar con evidencia |
| Custodio distinto | Cambio de usuario o área | Actualizar asignación y acta |
| Serie duplicada | Error de captura o clonación | Corregir y validar unicidad |
| Accesorio faltante | Devolución incompleta | Recuperar o registrar pérdida |
| Estado incorrecto | Reparación o préstamo no registrado | Corregir con ticket |

### 3.4 Equipos inactivos en Active Directory

Los equipos que no inician sesión pueden seguir existiendo físicamente o ser cuentas obsoletas. Consulte con RSAT:

```powershell
Get-ADComputer -Filter * -Properties LastLogonDate, OperatingSystem |
  Where-Object { $_.LastLogonDate -lt (Get-Date).AddDays(-90) } |
  Select-Object Name, LastLogonDate, OperatingSystem |
  Sort-Object LastLogonDate
```

Contraste el resultado con la CMDB y con el conteo físico. No elimine cuentas por inactividad sin confirmar que el equipo no existe o fue retirado.

## 4. Auditoría de software y licencias

### 4.1 Recolectar lo instalado

```powershell
$rutas = @(
  'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
  'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
)

$instalado = Get-ItemProperty -Path $rutas -ErrorAction SilentlyContinue |
  Where-Object DisplayName |
  Select-Object DisplayName, DisplayVersion, Publisher |
  Sort-Object DisplayName, DisplayVersion -Unique

$instalado | Export-Csv .\software_auditoria.csv -NoTypeInformation -Encoding UTF8
$instalado.Count
```

### 4.2 Comparar con derechos

El derecho de uso (`entitlement`) proviene de contratos, facturas, portal del proveedor o acuerdo de volumen. No siempre está en un CSV, pero puede normalizarse:

| Producto | Derecho | Instalado | Diferencia | Estado |
|---|---|---|---|---|
| Microsoft 365 E3 | 80 | 78 | 2 disponibles | Cubierto |
| Windows Server 2022 | 4 | 4 | 0 | Cubierto |
| Adobe Acrobat Pro | 10 | 13 | -3 | Déficit |
| AutoCAD | 5 | 4 | 1 | Disponible |
| Software de diseño no aprobado | 0 | 2 | -2 | Shadow IT |

**Advertencia:** comparar nombres de productos es propenso a errores. "Microsoft Office" puede corresponder a varias ediciones; "Acrobat" puede ser Reader o Pro. Normalice y valide con el contrato antes de concluir que existe un déficit.

### 4.3 Uso real y suscripciones

Tener una licencia asignada no significa que se use. Para suscripciones cloud, revise:

- Última fecha de inicio de sesión.
- Aplicaciones efectivamente utilizadas.
- Usuarios deshabilitados o que ya no pertenecen a la empresa.
- Licencias duplicadas o asignadas a cuentas de servicio.

En Microsoft 365, el centro de administración permite exportar usuarios y licencias; Intune muestra aplicaciones detectadas por dispositivo. Use esos reportes como evidencia y respete las políticas de privacidad al analizar actividad.

### 4.4 Señales de shadow IT

- Software instalado sin proveedor ni contrato conocido.
- Aplicaciones de almacenamiento o mensajería no aprobadas.
- Herramientas de acceso remoto no corporativas.
- Versiones de prueba vencidas en producción.
- Instaladores descargados en carpetas de usuario.

No acuse ni sancione a partir de un dato aislado. Verifique con el usuario, el área y la política interna; documente el hallazgo y aplique el procedimiento disciplinario o correctivo que corresponda.

## 5. Indicadores e informe de auditoría

### 5.1 Indicadores

| Indicador | Fórmula | Meta sugerida |
|---|---|---|
| Exactitud del inventario | Coincidencias / activos verificados × 100 | ≥ 98 % |
| Activos no registrados | Sobrantes / encontrados × 100 | ≤ 2 % |
| Registros fantasma | Faltantes / registrados × 100 | ≤ 2 % |
| Cobertura de garantía | Activos con garantía vigente / activos en uso × 100 | ≥ 90 % |
| Cumplimiento de licencias | Productos cubiertos / productos auditados × 100 | 100 % |
| Datos incompletos | Registros con campos obligatorios vacíos / total × 100 | ≤ 1 % |
| Actualidad | Registros verificados en los últimos 90 días / total × 100 | ≥ 95 % |

### 5.2 Estructura del informe

1. **Resumen ejecutivo:** alcance, fechas, resultado global y riesgos principales.
2. **Metodología:** muestreo, fuentes, criterios y limitaciones.
3. **Resultados de hardware:** faltantes, sobrantes, diferencias de ubicación y custodia.
4. **Resultados de software:** déficit, software no autorizado, licencias sin uso.
5. **Hallazgos de proceso:** actas incompletas, bajas sin evidencia, activos sin agente.
6. **Acciones correctivas:** responsable, fecha, prioridad y evidencia de cierre.
7. **Anexos:** listados, capturas, firmas y detalle por sede.

Cada hallazgo debe responder: qué se encontró, por qué importa, cuál es la causa, qué se hará y quién lo verificará.

## 6. Baja de activos

### 6.1 Cuándo dar de baja

- El equipo supera su vida útil y el costo de reparación no se justifica.
- El daño es irreparable o la garantía no cubre la reparación.
- El rendimiento impide el trabajo y no admite actualización.
- El equipo se pierde o se roba, tras el proceso de investigación.
- La empresa decide renovar el parque.
- El activo ya no cumple requisitos de seguridad.

La baja no es un evento aislado: es un proceso con autorización, evidencia y actualización de sistemas.

### 6.2 Roles y aprobaciones

| Rol | Responsabilidad |
|---|---|
| Custodio | Entrega el equipo y reporta el estado |
| Soporte | Verifica, respalda y sanitiza |
| Jefatura de TI | Autoriza la baja técnica |
| Compras / Finanzas | Actualiza el registro patrimonial y el valor |
| Seguridad | Valida el tratamiento de datos y el borrado |
| Proveedor | Destruye o recicla y emite certificado |

### 6.3 Flujo de baja

```mermaid
flowchart TD
  S[Solicitud de baja] --> V[Verificar activo y datos]
  V --> A[Autorización]
  A --> B[Respaldo y retiro de accesos]
  B --> W[Sanitización]
  W --> E[Evidencia y acta]
  E --> D[Disposición]
  D --> C[Certificado y cierre en CMDB]
```

### 6.4 Checklist de baja

- [ ] Ticket o solicitud con motivo y aprobación.
- [ ] Activo identificado por Asset ID y serie.
- [ ] Datos respaldados o transferidos y respaldo verificado.
- [ ] Usuario notificado y cuentas/sesiones revocadas.
- [ ] Equipo retirado de Intune, AD, DNS, DHCP y monitoreo.
- [ ] Licencias reasignadas o liberadas.
- [ ] Certificados y tokens eliminados.
- [ ] Disco sanitizado según el tipo de medio.
- [ ] Estado cambiado a "Retirado" en la CMDB.
- [ ] Acta de baja firmada.
- [ ] Certificado de destrucción o reciclaje archivado.

## 7. Protección de datos antes de retirar un dispositivo

### 7.1 Qué datos pueden quedar

Un equipo corporativo puede contener:

- Documentos y correo local.
- Credenciales guardadas en el navegador.
- Tokens de aplicaciones y sesiones activas.
- Certificados digitales y claves privadas.
- Bases de datos locales y archivos temporales.
- Historial, caché, papelera y copias de seguridad locales.
- Datos personales de clientes o colaboradores.
- Configuración de red y credenciales Wi-Fi.

No basta con borrar la carpeta del usuario. Los archivos pueden estar en `%TEMP%`, en la papelera, en puntos de restauración, en cachés de aplicaciones o en sectores no asignados.

### 7.2 Niveles de sanitización de NIST SP 800-88

| Nivel | Objetivo | Método típico | Cuándo usar |
|---|---|---|---|
| Clear | Proteger contra recuperación casual con herramientas de usuario | Sobrescritura lógica, borrado seguro, restablecimiento | Reutilización dentro de la misma organización |
| Purge | Proteger contra técnicas de laboratorio | Secure erase ATA/NVMe, crypto erase, degauss | Donación, venta o salida de la organización |
| Destroy | Hacer imposible la recuperación | Trituración, incineración, desmagnetización | Datos de máxima sensibilidad o medio dañado |

La elección depende de la clasificación de la información, el tipo de medio y el destino. Para datos regulados o de clientes, aplique Purge o Destroy y obtenga evidencia.

### 7.3 Consideraciones por tipo de medio

| Medio | Riesgo | Método recomendado |
|---|---|---|
| HDD magnético | Datos recuperables tras formateo | Sobrescritura completa o destrucción física |
| SSD SATA | Desgaste y celdas de reserva impiden sobrescritura fiable | Secure erase del fabricante o destrucción |
| NVMe | Mapeo interno y over-provisioning | NVMe sanitize o crypto erase |
| USB / tarjeta SD | Fácil extracción | Sobrescritura o destrucción física |
| Smartphone / tablet | Almacenamiento cifrado y cuentas | Borrado de fábrica + cierre de sesión + cifrado |
| Impresora multifunción | Disco interno, trabajos y libreta de direcciones | Borrado de disco y restablecimiento de fábrica |
| Cinta / respaldo | Datos históricos | Destrucción o borrado certificado |

**Advertencia:** un formateo rápido no sanitiza. `Format-Volume` y `diskpart clean` eliminan la tabla de particiones, pero no garantizan que los datos sean irrecuperables. No use "formatear" como sinónimo de "borrar de forma segura".

## 8. Procedimiento de sanitización

### 8.1 Antes de borrar

**Objetivo:** retirar un equipo sin perder información necesaria ni dejar datos expuestos.

**Requisitos:** autorización firmada, respaldo verificado, acceso administrativo, inventario del medio, testigo si aplica.

1. Confirme el Asset ID, el usuario y el destino del equipo.
2. Identifique el tipo de disco:

```powershell
Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus, Size
Get-Disk | Select-Object Number, FriendlyName, SerialNumber, OperationalStatus
```

3. Verifique el cifrado y el estado de BitLocker:

```powershell
Get-BitLockerVolume -MountPoint 'C:' |
  Select-Object MountPoint, VolumeStatus, ProtectionStatus, EncryptionPercentage
manage-bde -status C:
```

4. Exporte la evidencia de respaldo y confirme que se puede restaurar.
5. Revise con el usuario si hay archivos locales que deban transferirse; documente la autorización.
6. Cierre sesiones, revoque tokens y retire el equipo de la administración.
7. Registre el número de serie del disco y el método elegido.

### 8.2 Sanitización lógica en Windows

Para un equipo que se **reutilizará** dentro de la empresa y no contiene datos regulados, un restablecimiento con eliminación de datos puede ser suficiente. En Windows 11:

1. Configuración > Sistema > Recuperación > Restablecer este equipo.
2. Elija "Quitar todo".
3. Seleccione "Limpiar los datos" si el equipo lo permite.
4. Espere el proceso y verifique la configuración inicial.

Para sobrescribir espacio libre en un volumen (no todo el disco):

```powershell
cipher /w:C:\
```

`cipher /w` escribe datos en el espacio no utilizado; no borra archivos existentes ni cubre celdas de reserva de un SSD. No es un método de purga para medios que saldrán de la empresa.

Para dejar un disco listo para reinstalar, se puede limpiar la tabla de particiones:

```powershell
Get-Disk
Clear-Disk -Number 1 -RemoveData -RemoveOEM -Confirm:$false
```

**Advertencia:** `Clear-Disk` es irreversible y destruye todas las particiones del disco seleccionado. Verifique dos veces el número de disco, tenga un respaldo y ejecute el comando solo con autorización. No hay rollback después de confirmar.

### 8.3 Sanitización de SSD y NVMe

Para SSD, el método recomendado por el fabricante suele ser **Secure Erase** o **Sanitize**. Herramientas como `nvme-cli` en Linux permiten sanitizar NVMe:

```bash
sudo nvme list
sudo nvme sanitize /dev/nvme0n1 -a 2
sudo nvme sanitize-log /dev/nvme0n1
```

El valor `-a 2` corresponde a "block erase" según la especificación NVMe; confirme el comando y el dispositivo antes de ejecutarlo. Para SATA, `hdparm --security-erase` requiere establecer primero una contraseña de seguridad y puede dejar el disco bloqueado si se interrumpe. Use la herramienta del fabricante y valide el resultado.

**Regla práctica:** si el SSD contiene datos sensibles y no se puede certificar el sanitizado, destruya físicamente el medio.

### 8.4 Verificación y evidencia

- Capture el número de serie del disco y del equipo.
- Guarde el log de la herramienta o el informe del proveedor.
- Registre método, fecha, operador y testigo.
- Verifique que el equipo arranca sin datos del usuario o que el medio fue destruido.
- Archive el acta y el certificado en el expediente del activo.
- Actualice la CMDB con estado "Retirado" y referencia al certificado.

### 8.5 Certificado de destrucción o disposición

Debe incluir:

| Campo | Ejemplo |
|---|---|
| Proveedor | Recicladora Autorizada S.A.C. |
| Fecha | 2026-12-11 |
| Activos | 12 laptops, 3 discos sueltos |
| Seriales | Lista adjunta con Asset ID y serie |
| Método | Trituración / sanitización certificada |
| Testigo | Nombre y cargo del representante de Andes |
| Destino del material | Reciclaje certificado |
| Observaciones | Dos equipos sin disco; discos destruidos aparte |

## 9. Reutilización, donación y reciclaje

### 9.1 Reutilización interna

Un equipo puede pasar a otro usuario si se sanitiza, se reprovisiona y se actualiza la CMDB. No reasigne un equipo con la cuenta del anterior, con su perfil o con software no autorizado. Verifique batería, disco y garantía antes de entregarlo.

### 9.2 Donación

La donación requiere autorización, baja patrimonial, sanitización nivel Purge, eliminación de cuentas y licencias, y un acta de entrega. No done equipos con datos de clientes, credenciales, certificados ni software licenciado que no sea transferible. Verifique los términos de las licencias OEM y de suscripción.

### 9.3 Reciclaje

El reciclaje de equipos electrónicos debe hacerse con un gestor autorizado. Retire baterías y componentes según la normativa ambiental, documente el peso y el destino, y exija certificado. El reciclaje no es excusa para omitir el borrado de datos.

## 10. Marco legal y protección de datos

En Perú, la **Ley N.° 29733, Ley de Protección de Datos Personales**, y su reglamento establecen obligaciones sobre tratamiento, seguridad, conservación y eliminación de datos personales. Si la empresa opera con clientes o usuarios de otras jurisdicciones, pueden aplicar normas adicionales, como el RGPD europeo.

Principios prácticos:

- Recopilar solo los datos necesarios para el inventario.
- Informar al colaborador qué datos se registran y con qué finalidad.
- Restringir el acceso al inventario y a las actas.
- Conservar la documentación durante el plazo legal o contractual.
- Eliminar datos personales de los equipos antes de reutilizarlos o disponerlos.
- Documentar el tratamiento y las autorizaciones.
- Reportar incidentes de seguridad conforme al procedimiento interno.

El área legal o de cumplimiento debe validar los plazos de conservación y las excepciones. El soporte técnico no decide por sí solo qué información se conserva.

## 11. Caso práctico: devolución de 12 laptops

**Situación:** Andes Soluciones renueva el parque de 12 laptops del área comercial. Los equipos se recibieron con actas incompletas y tres no encienden.

1. Soporte crea un ticket de baja por cada Asset ID y adjunta el acta de devolución.
2. Se identifican los discos y se separan los equipos que encienden de los que no.
3. De los 9 funcionales, se verifica respaldo autorizado y se confirma que no hay datos pendientes.
4. Dos equipos se reasignan a prácticas; se sanitizan y se reprovisionan.
5. Siete equipos se retiran: se deshabilitan en AD, se retiran de Intune y se eliminan sus registros DNS/DHCP.
6. Los discos de los 7 se sanitizan con la herramienta del fabricante; uno falla la verificación y se destruye físicamente.
7. Los 3 equipos que no encienden se inspeccionan; uno tiene falla de placa y dos tienen discos extraíbles. Se extraen los discos y se destruyen; las carcasas se reciclan.
8. Se archivan certificados, fotos y seriales; se actualiza la CMDB.
9. Se liberan 12 licencias de Microsoft 365 y se reasignan a los nuevos equipos.
10. Se informa a Finanzas y se cierra el expediente.

**Resultado:** 2 equipos reutilizados, 10 dados de baja, 12 licencias recuperadas, 0 datos personales expuestos.

## 12. Diagnóstico de problemas

| Síntoma | Causa probable | Comprobación | Solución |
|---|---|---|---|
| El equipo no enciende antes del borrado | Falla de hardware | Probar fuente, batería, diagnóstico del fabricante | Extraer disco y sanitizarlo por separado |
| BitLocker no permite acceder | Clave perdida o TPM alterado | Revisar escrow en Entra/AD | Recuperar clave autorizada o destruir el medio |
| El borrado se interrumpe | Corte de energía o disco dañado | Revisar log y estado del disco | Reintentar con UPS o destruir |
| Aparecen datos tras formatear | Formateo rápido, sectores defectuosos | Análisis con herramienta forense autorizada | Repetir purga o destruir |
| El proveedor no entrega certificado | Proceso incompleto | Revisar contrato y acta | Retener el pago o escalar |
| La CMDB sigue mostrando el activo | Baja no registrada | Buscar Asset ID | Actualizar estado y conservar historial |
| Se reasigna un equipo con cuenta anterior | Falta de sanitización | Revisar perfiles y cuentas | Reimagen y auditar accesos |
| Licencia sigue asignada a usuario retirado | Baja de usuario incompleta | Revisar portal del proveedor | Reasignar o liberar |

## 13. Buenas prácticas y seguridad

- Separe la baja lógica (sistemas) de la baja física (disposición); ambas deben completarse.
- Use un checklist firmado y un testigo para medios sensibles.
- Documente el método de sanitización y su verificación.
- Mantenga la cadena de custodia desde la recogida hasta la destrucción.
- No acumule equipos retirados en pasillos o almacenes sin control.
- No venda ni done equipos sin autorización y sin borrado certificado.
- Revise las licencias OEM: no se transfieren con el equipo en todos los casos.
- Archive la evidencia según la política de retención.
- Coordine con legal y seguridad ante datos regulados.
- Pruebe el proceso de baja una vez al año con un equipo de laboratorio.

## 14. Errores que debe evitar un profesional

- Formatear y entregar el equipo sin verificar el respaldo.
- Confundir "borrar la carpeta del usuario" con sanitizar.
- Usar `cipher /w` en un SSD y asumir que es purga certificada.
- Donar un equipo con la cuenta de Microsoft 365 aún activa.
- Dejar la clave de BitLocker en el equipo que se retira.
- Eliminar el registro de la CMDB y perder el historial.
- No retirar el equipo de AD, DNS, DHCP o monitoreo.
- Aceptar un certificado del proveedor sin verificar los seriales.
- Ejecutar comandos destructivos sin confirmar el número de disco.
- Ignorar la normativa de datos personales por tratarse de "equipos viejos".

## 15. Ejemplo guiado: auditar y dar de baja un equipo

**Escenario:** `AS-LT-0031`, asignado a un colaborador que termina contrato.

1. Exporte la ficha de la CMDB y confirme Asset ID, serie, custodio y garantía.
2. Reciba el equipo con acta y verifique accesorios.
3. Ejecute el respaldo autorizado y confirme la restauración en un equipo de prueba.
4. Revise datos locales y cuentas guardadas; documente lo encontrado.
5. Deshabilite la cuenta de equipo:

```powershell
Disable-ADAccount -Identity 'LIMA-LT-031$'
Get-ADComputer 'LIMA-LT-031$' | Select-Object Name, Enabled, LastLogonDate
```

6. Retire el dispositivo de Intune (retirar o borrar según el caso) y espere la confirmación.
7. Elimine la reserva DHCP y el registro DNS si corresponde.
8. Sanitice el disco con la herramienta adecuada y registre el resultado.
9. Actualice la CMDB a "Retirado" y adjunte acta, evidencia y certificado.
10. Reasigne la licencia de Microsoft 365 y confirme que el usuario ya no tiene acceso.

**Verificación:** el equipo no aparece activo en AD, Intune ni monitoreo; el disco no contiene datos recuperables; la licencia está reasignada; el expediente está completo.

## 16. Preguntas de repaso

1. ¿Qué diferencia hay entre un faltante y un sobrante en la conciliación?
2. ¿Qué significa `SideIndicator` en `Compare-Object`?
3. ¿Por qué el inventario de software no demuestra cumplimiento por sí solo?
4. ¿Qué es shadow IT y cómo se investiga sin acusar?
5. ¿Qué indicadores resumen la calidad del inventario?
6. ¿Qué autorizaciones se requieren para dar de baja un activo?
7. ¿Qué diferencia hay entre Clear, Purge y Destroy?
8. ¿Por qué un formateo rápido no es sanitización?
9. ¿Qué método se recomienda para un SSD que sale de la empresa?
10. ¿Qué debe contener un certificado de destrucción?

## 17. Referencias

- [NIST SP 800-88 Rev. 1: Guidelines for Media Sanitization](https://csrc.nist.gov/publications/detail/sp/800-88/rev-1/final) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft: BitLocker](https://learn.microsoft.com/es-es/windows/security/operating-system-security/data-protection/bitlocker/) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft: Clear-Disk](https://learn.microsoft.com/es-es/powershell/module/storage/clear-disk) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft: Get-BitLockerVolume](https://learn.microsoft.com/es-es/powershell/module/bitlocker/get-bitlockervolume) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft: Get-ADComputer](https://learn.microsoft.com/es-es/powershell/module/activedirectory/get-adcomputer) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft: Compare-Object](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.utility/compare-object) — Documentación oficial. Consultado: 2026-12-11.
- [NIST SP 800-88 Rev. 1: Guidelines for Media Sanitization](https://csrc.nist.gov/pubs/sp/800/88/r1/final) - Documentación oficial. Consultado: 2026-12-11.
- [Ley N.° 29733 de Protección de Datos Personales](https://www.gob.pe/institucion/minjus/normas-legales/2434706-29733) — Norma oficial. Consultado: 2026-12-11.
- [Autoridad Nacional de Protección de Datos Personales](https://www.gob.pe/minjus) — Entidad oficial. Consultado: 2026-12-11.
- [NVMe: sanitize command](https://nvme.ca/) — Especificación y recursos oficiales. Consultado: 2026-12-11.

## 18. Enlaces relacionados

- [README del módulo 17](./README.md)
- [Lección 01 — Gestión de activos y ciclo de vida](./01-gestion-activos-cmdb-ciclo-vida.md)
- [Lección 02 — Inventario y herramientas](./02-inventario-herramientas-intune-snipeit-glpi.md)
- [Laboratorio del módulo](./LABORATORIO.md)
- [Módulo 11 — Ciberseguridad](../11-ciberseguridad/README.md)
- [Módulo 20 — Documentación técnica](../20-documentacion-tecnica/README.md)
