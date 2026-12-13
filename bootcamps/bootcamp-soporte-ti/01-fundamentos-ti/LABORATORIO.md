# Laboratorio 01 — Mesa de ayuda y ciclo de incidencias en Andes Soluciones

## Objetivo del laboratorio

Simular una jornada de mesa de ayuda en Andes Soluciones S.A.C. con seis tickets, aplicar la matriz de prioridad, ejecutar comandos de diagnóstico de solo lectura, escalar un caso con evidencia y producir un informe con indicadores de servicio.

Al finalizar, el estudiante habrá demostrado que puede:

- Registrar y clasificar tickets con datos completos.
- Calcular prioridad y verificar cumplimiento de SLA.
- Diagnosticar un equipo Windows con PowerShell y comandos de red.
- Documentar un escalamiento útil para L2.
- Calcular indicadores básicos con `Import-Csv`, `Group-Object` y `Measure-Object`.
- Cerrar el laboratorio con evidencias y sin dejar configuraciones de prueba activas.

## Escenario empresarial

Es viernes 11 de diciembre de 2026, 08:30, en la sede Lima de Andes Soluciones. La mesa de ayuda recibe seis solicitudes: una cuenta bloqueada, un equipo sin dirección IP en Arequipa, un acceso a carpeta, un ERP lento, un buzón lleno y una impresora sin responder. El dominio es `andes.local`, la red principal es `192.168.10.0/24` y la sede secundaria usa `192.168.20.0/24`.

El equipo de TI tiene un jefe, dos analistas de infraestructura, tres técnicos de soporte y un asistente. El estudiante actúa como técnico L1 y debe decidir qué resuelve, qué escala y cómo comunica.

## Requisitos

### Hardware

- Equipo con Windows 11 Pro 24H2, 16 GB de RAM y 20 GB libres como mínimo.
- Opcional: máquina virtual con Windows Server 2022 o 2025 Evaluation y 4 GB de RAM para practicar Active Directory.
- Opcional: segundo equipo o máquina virtual para simular un usuario.
- Conexión a internet para consultar documentación.

### Software

- Windows PowerShell 5.1 o PowerShell 7.
- Módulo Active Directory de RSAT, solo si se usa el entorno de dominio.
- GLPI, Excel, LibreOffice Calc o un editor de texto para el registro.
- Navegador web actualizado.
- Mermaid disponible en el editor Markdown o en el visor del repositorio.

### Red

- Red de laboratorio aislada o máquina virtual con red NAT.
- No se debe ejecutar el laboratorio contra la red de producción de una empresa.
- Si se usa un dominio de prueba, controladores de dominio desechables y cuentas de prueba.

## Topología

```mermaid
flowchart LR
  U1[Usuario Lima] --> SW[Switch de laboratorio]
  U2[Usuario Arequipa simulado] --> SW
  SW --> WS[Estación Windows 11]
  SW --> SRV[Servidor de laboratorio opcional]
  WS --> PS[PowerShell y registro de tickets]
  SRV --> AD[AD DS / DNS / DHCP de prueba]
  WS --> DOC[Informe y evidencias]
  PS --> DOC
```

Si no se dispone de servidor, el laboratorio se ejecuta en un solo equipo y los servicios de dominio se simulan con registros y comandos de consulta. El objetivo es el proceso, no la infraestructura.

## Organización del trabajo

| Rol | Responsabilidad en el laboratorio |
|---|---|
| Técnico L1 | Registra, clasifica, diagnostica y resuelve los casos de su alcance |
| Analista L2 | Recibe el escalamiento y valida la evidencia |
| Usuario | Reporta síntomas y confirma la solución |
| Observador | Verifica tiempos, documentación y cumplimiento del procedimiento |

Si se trabaja de forma individual, los roles se rotan por ticket. El estudiante debe registrar qué rol asumió en cada caso.

## Desarrollo paso a paso

### Paso 1. Preparar el entorno de trabajo

Abrir PowerShell como usuario normal. Crear la carpeta del laboratorio:

```powershell
New-Item -ItemType Directory -Path C:\SoporteTI\Lab01 -Force
Set-Location C:\SoporteTI\Lab01
```

Verificar la versión y el contexto:

```powershell
$PSVersionTable.PSVersion
Get-ComputerInfo |
  Select-Object CsName, CsDomain, WindowsProductName, OsVersion,
                CsManufacturer, CsModel, CsTotalPhysicalMemory
```

Guardar la salida en un archivo de evidencia:

```powershell
Get-ComputerInfo |
  Select-Object CsName, CsDomain, WindowsProductName, OsVersion,
                CsManufacturer, CsModel, CsTotalPhysicalMemory |
  Format-List | Out-File .\01-contexto-equipo.txt -Encoding UTF8
```

**Resultado esperado:** un archivo con nombre del equipo, dominio o grupo de trabajo, edición de Windows y memoria instalada.

### Paso 2. Crear el registro de tickets

Crear seis tickets de ejemplo con un objeto de PowerShell. Los datos son ficticios y las fechas corresponden al escenario.

```powershell
$tickets = @(
  [pscustomobject]@{
    Id = 'INC-2026-0101'; Servicio = 'Inicio de sesion'; Solicitante = 'jperez'
    Sede = 'Lima'; Prioridad = 'P2'; Estado = 'Cerrado'
    Creado = '2026-12-11T08:42:00'; Limite = '2026-12-11T16:42:00'
    Resuelto = '2026-12-11T09:45:00'; Categoria = 'Cuenta bloqueada'
  },
  [pscustomobject]@{
    Id = 'INC-2026-0102'; Servicio = 'Red'; Solicitante = 'mquispe'
    Sede = 'Arequipa'; Prioridad = 'P3'; Estado = 'En progreso'
    Creado = '2026-12-11T09:10:00'; Limite = '2026-12-14T18:00:00'
    Resuelto = ''; Categoria = 'Sin direccion IP'
  },
  [pscustomobject]@{
    Id = 'INC-2026-0103'; Servicio = 'Archivos'; Solicitante = 'ltorres'
    Sede = 'Lima'; Prioridad = 'P2'; Estado = 'Cerrado'
    Creado = '2026-12-11T10:05:00'; Limite = '2026-12-11T18:05:00'
    Resuelto = '2026-12-11T10:50:00'; Categoria = 'Permiso de carpeta'
  },
  [pscustomobject]@{
    Id = 'INC-2026-0104'; Servicio = 'ERP'; Solicitante = 'vramos'
    Sede = 'Lima'; Prioridad = 'P1'; Estado = 'Cerrado'
    Creado = '2026-12-11T11:05:00'; Limite = '2026-12-11T15:05:00'
    Resuelto = '2026-12-11T12:20:00'; Categoria = 'ERP lento'
  },
  [pscustomobject]@{
    Id = 'INC-2026-0105'; Servicio = 'Correo'; Solicitante = 'cflores'
    Sede = 'Lima'; Prioridad = 'P3'; Estado = 'En espera'
    Creado = '2026-12-11T13:30:00'; Limite = '2026-12-15T18:00:00'
    Resuelto = ''; Categoria = 'Buzon lleno'
  },
  [pscustomobject]@{
    Id = 'INC-2026-0106'; Servicio = 'Impresion'; Solicitante = 'arojas'
    Sede = 'Arequipa'; Prioridad = 'P4'; Estado = 'Nuevo'
    Creado = '2026-12-11T14:15:00'; Limite = '2026-12-18T18:00:00'
    Resuelto = ''; Categoria = 'Impresora sin responder'
  }
)
$tickets | Export-Csv .\tickets.csv -NoTypeInformation -Encoding UTF8
```

Verificar la importación:

```powershell
Import-Csv .\tickets.csv | Format-Table Id, Servicio, Sede, Prioridad, Estado
```

**Resultado esperado:** seis filas y columnas legibles. Si aparecen caracteres extraños, revisar la codificación del archivo.

### Paso 3. Clasificar y contar por prioridad

```powershell
$tickets = Import-Csv .\tickets.csv
$tickets | Group-Object Prioridad |
  Select-Object Name, Count |
  Sort-Object Name
```

**Resultado esperado:** P1 = 1, P2 = 2, P3 = 2, P4 = 1.

Listar los tickets abiertos y ordenarlos por prioridad:

```powershell
$tickets |
  Where-Object { $_.Estado -ne 'Cerrado' } |
  Sort-Object Prioridad, Creado |
  Select-Object Id, Prioridad, Estado, Servicio, Solicitante
```

**Resultado esperado:** cinco tickets abiertos; P1 no aparece porque ya está cerrado. El orden muestra primero P2, luego P3 y al final P4.

### Paso 4. Calcular cumplimiento de SLA

```powershell
$cerrados = $tickets | Where-Object { $_.Estado -eq 'Cerrado' }
$resultado = $cerrados | ForEach-Object {
  [pscustomobject]@{
    Id = $_.Id
    Prioridad = $_.Prioridad
    Resuelto = [datetime]$_.Resuelto
    Limite = [datetime]$_.Limite
    CumpleSLA = ([datetime]$_.Resuelto -le [datetime]$_.Limite)
  }
}
$resultado | Format-Table
```

**Resultado esperado:** los tres tickets cerrados deben mostrar `CumpleSLA = True`. Si alguno es `False`, revisar la fecha límite y la fecha de resolución.

Calcular el tiempo medio de resolución de los cerrados:

```powershell
$horas = $cerrados | ForEach-Object {
  ([datetime]$_.Resuelto - [datetime]$_.Creado).TotalHours
}
$horas | Measure-Object -Average -Minimum -Maximum |
  Format-List
```

**Resultado esperado:** un promedio cercano a 1,7 horas, con mínimo y máximo coherentes con las fechas del escenario. El valor exacto depende de los datos.

Contar tickets por sede:

```powershell
$tickets | Group-Object Sede |
  Select-Object Name, Count
```

**Resultado esperado:** Lima = 4, Arequipa = 2.

### Paso 5. Diagnosticar el equipo local

Ejecutar las consultas y guardar la evidencia:

```powershell
Get-CimInstance Win32_Processor |
  Select-Object Name, NumberOfCores, NumberOfLogicalProcessors, MaxClockSpeed
Get-CimInstance Win32_PhysicalMemory |
  Select-Object BankLabel, Capacity, Speed, Manufacturer, PartNumber
Get-PhysicalDisk |
  Select-Object FriendlyName, MediaType, HealthStatus, OperationalStatus, Size
Get-Volume |
  Select-Object DriveLetter, FileSystemLabel, HealthStatus, SizeRemaining, Size
```

**Resultado esperado:** marca y modelo del procesador, cantidad de núcleos y hilos, módulos de memoria, discos y volúmenes. Si un disco muestra `Warning` o `Unhealthy`, registrarlo como hallazgo y no continuar con pruebas destructivas.

Consultar la red:

```powershell
Get-NetIPConfiguration
Get-NetAdapter | Select-Object Name, Status, LinkSpeed, MacAddress
Resolve-DnsName srv-dc01.andes.local -ErrorAction SilentlyContinue
Test-NetConnection srv-dc01.andes.local -Port 445 -ErrorAction SilentlyContinue
```

**Resultado esperado:** configuración IP del equipo. En una red sin dominio, la resolución de `srv-dc01.andes.local` puede fallar; se documenta como comportamiento esperado y no como falla del laboratorio.

Guardar el inventario:

```powershell
Get-CimInstance Win32_Processor |
  Select-Object Name, NumberOfCores, NumberOfLogicalProcessors, MaxClockSpeed |
  Out-File .\02-cpu.txt -Encoding UTF8
Get-CimInstance Win32_PhysicalMemory |
  Select-Object BankLabel, Capacity, Speed, Manufacturer, PartNumber |
  Out-File .\03-memoria.txt -Encoding UTF8
Get-PhysicalDisk |
  Select-Object FriendlyName, MediaType, HealthStatus, OperationalStatus, Size |
  Out-File .\04-discos.txt -Encoding UTF8
Get-NetIPConfiguration | Out-File .\05-red.txt -Encoding UTF8
```

### Paso 6. Revisar eventos recientes del sistema

```powershell
Get-WinEvent -FilterHashtable @{
  LogName = 'System'
  Id = 41, 6008, 1074
  StartTime = (Get-Date).AddDays(-7)
} -ErrorAction SilentlyContinue |
  Select-Object TimeCreated, Id, ProviderName, LevelDisplayName |
  Format-Table -AutoSize
```

- **41:** apagado inesperado del sistema.
- **6008:** el apagado anterior no fue planificado.
- **1074:** apagado o reinicio iniciado por un usuario o proceso.

**Resultado esperado:** puede no haber eventos en un equipo estable. Si aparecen, se registran en el informe y se correlacionan con los síntomas.

### Paso 7. Simular la atención del ticket de cuenta bloqueada

En un entorno sin dominio, este paso se realiza con el registro de tickets y una cuenta local de prueba. En un entorno con Active Directory, usar una cuenta de prueba y las instrucciones del instructor.

```powershell
Get-LocalUser |
  Select-Object Name, Enabled, LastLogon, Description
net user
```

**Resultado esperado:** lista de cuentas locales y su estado. No se debe cambiar la contraseña de la cuenta del estudiante ni de una cuenta real.

Si se dispone de un dominio de prueba con RSAT:

```powershell
Import-Module ActiveDirectory
Get-ADUser -Identity labuser -Properties LockedOut, LastBadPasswordAttempt,
  PasswordLastSet, PasswordExpired |
  Select-Object SamAccountName, LockedOut, LastBadPasswordAttempt,
                PasswordLastSet, PasswordExpired
```

Solo si el instructor lo autoriza y la cuenta es desechable:

```powershell
Unlock-ADAccount -Identity labuser
```

**Resultado esperado:** `LockedOut` pasa de `True` a `False`. En el registro se anota la hora, la validación de identidad y la verificación con el usuario simulado.

### Paso 8. Simular el ticket sin dirección IP

```powershell
ipconfig /all | Out-File .\06-ipconfig.txt -Encoding UTF8
Get-NetIPConfiguration | Out-File .\07-netipconfiguration.txt -Encoding UTF8
Test-NetConnection 127.0.0.1 -Port 135
```

**Resultado esperado:** `ipconfig` muestra la configuración actual; `Test-NetConnection` devuelve `TcpTestSucceeded : True` si el servicio RPC local está disponible. Si el equipo tiene una dirección `169.254.x.x`, se documenta como ausencia de DHCP y se escala según el procedimiento.

No ejecutar `ipconfig /release` ni `ipconfig /renew` en un equipo de producción. En el laboratorio, solo si la red es aislada y el instructor lo autoriza.

### Paso 9. Atender el requerimiento de acceso a carpeta

Crear un registro separado con el tipo `Requerimiento`, el aprobador, la carpeta y la vigencia. Verificar que la solicitud tenga aprobación antes de simular el acceso.

```powershell
$requerimiento = [pscustomobject]@{
  Id = 'REQ-2026-0021'
  Tipo = 'Requerimiento'
  Solicitante = 'ltorres'
  Area = 'Legal'
  Recurso = '\\SRV-FS01\Legal\Contratos'
  Grupo = 'GG-Legal-Contratos-Lectura'
  Aprobador = 'Gerencia Legal'
  Vigencia = '2026-12-31'
  Estado = 'Aprobado'
}
$requerimiento | Format-List
```

**Resultado esperado:** el requerimiento muestra aprobador y vigencia. Sin aprobación, el estado debe ser `Rechazado` o `Pendiente`, nunca `Aprobado`.

### Paso 10. Redactar el escalamiento

Elegir el ticket `INC-2026-0102` y escribir una nota de escalamiento con este formato:

```text
Servicio afectado: Red / DHCP
Usuario y equipo: mquispe, WS-AQP-014
Sede: Arequipa
Síntoma: el equipo obtiene 169.254.x.x y no accede al ERP
Alcance: un usuario; se verificó que otros equipos del área navegan
Pruebas realizadas:
- Get-NetIPConfiguration: sin gateway, IP 169.254.x.x
- Test-NetConnection 192.168.20.10 -Port 445: falla
- ipconfig /renew: no renueva
Hipótesis: puerto de switch o ámbito DHCP sin direcciones
Acción requerida: revisar puerto y ámbito DHCP de la sede Arequipa
Evidencia: 06-ipconfig.txt y 07-netipconfiguration.txt
```

**Resultado esperado:** el escalamiento permite que L2 continúe sin repetir las pruebas de L1.

### Paso 11. Calcular indicadores del día

```powershell
$total = $tickets.Count
$cerradosCount = ($tickets | Where-Object Estado -eq 'Cerrado').Count
$abiertos = ($tickets | Where-Object Estado -ne 'Cerrado').Count
[pscustomobject]@{
  Total = $total
  Cerrados = $cerradosCount
  Abiertos = $abiertos
  PorcentajeCierre = [math]::Round(($cerradosCount / $total) * 100, 1)
}
```

**Resultado esperado:** total 6, cerrados 3, abiertos 3, porcentaje de cierre 50 %.

### Paso 12. Crear el informe del laboratorio

Crear `informe-lab01.md` con estas secciones:

1. Contexto del equipo y fecha.
2. Tabla de tickets con prioridad y estado.
3. Indicadores calculados.
4. Diagnóstico del equipo y hallazgos.
5. Escalamiento redactado.
6. Decisión sobre el requerimiento de acceso.
7. Acciones de mejora.
8. Evidencias adjuntas.

El informe debe ser comprensible para un jefe de área que no domina PowerShell. Explicar qué se hizo, qué se encontró y qué se recomienda.

## Resultados esperados y criterios de verificación

| Criterio | Evidencia | Peso |
|---|---|---|
| Registro completo de seis tickets | `tickets.csv` con campos completos | 15 % |
| Clasificación y prioridad correctas | Tabla y conteo por prioridad | 15 % |
| Diagnóstico técnico con comandos | Archivos `01` a `07` | 20 % |
| Escalamiento útil | Nota con pruebas, hipótesis y acción | 15 % |
| Requerimiento con aprobación | Registro con aprobador y vigencia | 10 % |
| Informe claro y verificable | `informe-lab01.md` | 15 % |
| Seguridad y limpieza | Sin cuentas ni configuraciones de prueba activas | 10 % |

La calificación es cualitativa. Un entregable sin evidencia no se considera completo, aunque el resultado final sea correcto.

## Errores frecuentes y solución

| Error | Causa | Solución |
|---|---|---|
| `Import-Csv` muestra columnas vacías | Codificación o delimitador incorrecto | Guardar en UTF-8 y usar `-Delimiter ';'` si corresponde |
| `[datetime]` falla al convertir | Formato de fecha local | Usar formato ISO `AAAA-MM-DDTHH:MM:SS` |
| `Get-ADUser` no se reconoce | Módulo RSAT no instalado | Instalar RSAT o usar el entorno local |
| `Access denied` en eventos | Falta ejecutar como administrador | Abrir PowerShell elevado en la VM de laboratorio |
| `Test-NetConnection` falla | Servicio o puerto no disponible | Verificar que la prueba sea pertinente y documentar |
| No se puede crear usuario local | Falta privilegio | Usar una VM desechable con cuenta administrativa |
| El ticket se cierra sin verificar | Prisa o falta de proceso | Aplicar la lista de cierre y confirmar con el usuario |
| Se modifica producción | Entorno mal delimitado | Detener, reportar y restaurar según el plan de reversión |

## Entregables

- `tickets.csv` con los seis tickets.
- `01-contexto-equipo.txt`.
- `02-cpu.txt`.
- `03-memoria.txt`.
- `04-discos.txt`.
- `05-red.txt`.
- `06-ipconfig.txt`.
- `07-netipconfiguration.txt`.
- `informe-lab01.md`.
- Diagrama de escalamiento en Mermaid incluido en el informe.
- Nota de escalamiento del ticket `INC-2026-0102`.

Los archivos deben estar en `C:\SoporteTI\Lab01` y adjuntarse al portafolio del estudiante. No incluir contraseñas, tokens ni datos personales reales.

## Limpieza del entorno y seguridad

1. Cerrar las sesiones de prueba y bloquear el equipo.
2. Eliminar la cuenta local de prueba si se creó:

```powershell
Remove-LocalUser -Name "labuser"
Get-LocalUser | Select-Object Name, Enabled
```

3. Eliminar recursos compartidos de prueba si se crearon:

```powershell
Get-SmbShare -Name "Lab01-*" -ErrorAction SilentlyContinue |
  Remove-SmbShare -Force
```

4. Detener y eliminar las máquinas virtuales desechables según el procedimiento del instructor.
5. Conservar las evidencias del laboratorio en una carpeta cifrada o protegida.
6. No publicar capturas con nombres de usuarios, correos o rutas internas reales.
7. Reportar cualquier cambio accidental en la configuración del equipo.

La seguridad eléctrica y el manejo de hardware se practican en el Módulo 02. En este laboratorio no se abre el gabinete ni se manipulan componentes internos.

## Preguntas de cierre

1. ¿Qué ticket fue el más urgente y por qué?
2. ¿Qué evidencia faltó en algún ticket y cómo la habrías obtenido?
3. ¿Qué caso no debía resolver L1 y por qué?
4. ¿Qué indicador mejoraría con un artículo de conocimiento?
5. ¿Qué harías si el usuario pidiera que no se registre el ticket?
