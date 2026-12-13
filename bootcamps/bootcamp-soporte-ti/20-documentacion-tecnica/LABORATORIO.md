# Laboratorio 20: paquete de documentación técnica

## Objetivo

Construir un paquete de documentación reproducible para Andes Soluciones S.A.C.: repositorio Git, inventario de activos, tabla IPAM, diagramas de red, un SOP probado, un informe mensual y un artículo de base de conocimiento. El paquete debe poder publicarse, revisarse y mantenerse sin depender de la memoria de una persona.

## Escenario empresarial

Andes Soluciones S.A.C. tiene 80 usuarios, sede principal en Lima con red 192.168.10.0/24 y sede secundaria con red 192.168.20.0/24. El dominio interno es `andes.local`. La empresa necesita ordenar su documentación antes de una auditoría y de la renovación de garantías. El equipo de TI dispone de un repositorio local, un equipo Windows con PowerShell y acceso a los datos de laboratorio.

Los datos de este laboratorio son ficticios. No incluya información real de clientes, credenciales productivas ni capturas con datos personales.

## Requisitos

| Recurso | Mínimo | Nota |
|---|---|---|
| Equipo | 16 GB de RAM, Windows 10/11 | PowerShell 5.1 o 7.x |
| Editor | Visual Studio Code | Extensiones Markdown y Mermaid |
| Git | 2.30 o superior | Configurar nombre y correo |
| Node.js | 18 o superior, opcional | Para markdownlint y Mermaid CLI |
| Red | Acceso a Internet para paquetes | Puede usarse caché local |
| Datos | Exportación de inventario y tickets de laboratorio | Sin datos personales |
| Conocimiento | Módulos 16, 17 y lecciones 01 a 03 | Navegación y tablas |

Node.js y las herramientas npm son opcionales. Si no puede instalarlas, valide los diagramas en el editor de Mermaid y revise el Markdown manualmente; documente esa limitación.

## Topología de referencia

```mermaid
flowchart TB
  subgraph LIMA[Sede Lima]
    GW[Gateway 192.168.10.1]
    DC[SRV-DC01 192.168.10.10]
    FILE[SRV-FILE01 192.168.10.11]
    PBX[SRV-PBX01 192.168.10.12]
    SW[Switch core]
    USR[Usuarios 80]
    AV[Sala AV VLAN 50]
  end
  subgraph SEC[Sede secundaria]
    GW2[Gateway 192.168.20.1]
    USR2[Usuarios 15]
    SW2[Switch de sede]
  end
  USR --> SW
  SW --> DC
  SW --> FILE
  SW --> PBX
  SW --> AV
  SW --> GW
  SW2 --> GW2
  USR2 --> SW2
  GW <-->|WAN| GW2
  GW --> INET[Internet]
```

## Parte A: crear el repositorio

1. Abra PowerShell en `D:\PROYECTOS\Soporte TI`.
2. Cree la carpeta de trabajo y el repositorio:

```powershell
New-Item -ItemType Directory -Path ".\lab-documentacion" -Force
Set-Location ".\lab-documentacion"
git init
git config user.name "Estudiante Bootcamp"
git config user.email "estudiante@andes.local"
```

3. Cree la estructura:

```text
lab-documentacion/
  README.md
  inventario/
    activos.csv
    ipam.md
  diagramas/
    red-logica.mmd
    flujo-soporte.mmd
  procedimientos/
    SOP-001-restablecimiento-password.md
  informes/
    informe-mensual-2026-11.md
    INC-2026-011.md
  conocimiento/
    KB-001-teams-sin-audio.md
  plantillas/
    sop.md
    informe.md
```

```powershell
New-Item -ItemType Directory -Path inventario, diagramas, procedimientos, informes, conocimiento, plantillas -Force
New-Item -ItemType File -Path README.md -Force
```

4. Cree `.gitignore`:

```text
*.tmp
~$*
.vscode/
capturas/
*.pcapng
```

5. Haga el primer commit:

```powershell
git add .
git commit -m "chore: estructura inicial del paquete de documentacion"
git log --oneline
```

## Parte B: inventario de activos

1. Recoja los datos del equipo de laboratorio:

```powershell
$equipo = [PSCustomObject]@{
  ID = "ACT-2026-001"
  Tipo = "Servidor"
  Hostname = "SRV-DC01"
  FQDN = "srv-dc01.andes.local"
  Marca = "Virtual"
  Modelo = "VM laboratorio"
  Serie = (Get-CimInstance Win32_BIOS).SerialNumber
  IP = "192.168.10.10"
  MAC = "00-15-5D-01-10-01"
  VLAN = 10
  Ubicacion = "Sede Lima, rack A, U10"
  SO = (Get-CimInstance Win32_OperatingSystem).Caption
  RAM_GB = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 1)
  Responsable = "Infraestructura"
  Criticidad = "Alta"
  Estado = "Produccion"
  FechaActualizacion = "2026-12-11"
}

$equipo | Export-Csv -Path ".\inventario\activos.csv" -NoTypeInformation -Encoding UTF8
Import-Csv ".\inventario\activos.csv" | Format-Table
```

2. Agregue al menos cinco activos ficticios coherentes: controlador de dominio, servidor de archivos, central IP, switch core y una laptop de usuario. Use el mismo esquema de columnas.
3. Verifique que no haya dos activos con la misma IP o el mismo número de serie.
4. Complete la tabla IPAM:

```markdown
| IP | Hostname | MAC | VLAN | Tipo | Servicio | Responsable | Fecha |
|---|---|---|---|---|---|---|---|
| 192.168.10.1 | GW-LIMA | 00-15-5D-01-10-00 | 10 | Estática | Gateway | Redes | 2026-01-15 |
| 192.168.10.10 | SRV-DC01 | 00-15-5D-01-10-01 | 10 | Estática | AD, DNS, DHCP | Infraestructura | 2026-01-15 |
| 192.168.10.11 | SRV-FILE01 | 00-15-5D-01-10-02 | 10 | Estática | Archivos | Infraestructura | 2026-01-15 |
| 192.168.10.12 | SRV-PBX01 | 00-15-5D-01-10-03 | 10 | Estática | Telefonía | TI | 2026-02-01 |
| 192.168.30.0/24 | VLAN-VOZ | No aplica | 20 | Subred | Teléfonos | Redes | 2026-02-01 |
```

5. Guarde `ipam.md` y haga un commit:

```powershell
git add inventario
git commit -m "docs: agrega inventario e IPAM de laboratorio"
```

## Parte C: diagramas en Mermaid

1. Cree `diagramas/red-logica.mmd` con el contenido del diagrama de topología de este laboratorio.
2. Cree `diagramas/flujo-soporte.mmd`:

```mermaid
flowchart TD
  A[Ticket recibido] --> B{¿Impacto alto?}
  B -- Sí --> C[Asignar a N2 y notificar]
  B -- No --> D[Diagnóstico N1]
  D --> E{¿Resuelto?}
  E -- Sí --> F[Documentar y cerrar]
  E -- No --> G[Escalar con evidencia]
  C --> G
  G --> H[Seguimiento y actualización]
```

3. Inserte los diagramas en `README.md` usando bloques Mermaid y enlaces relativos a los archivos `.mmd`.
4. Valide los diagramas:

```powershell
npx -y @mermaid-js/mermaid-cli -i .\diagramas\red-logica.mmd -o .\diagramas\red-logica.svg
npx -y @mermaid-js/mermaid-cli -i .\diagramas\flujo-soporte.mmd -o .\diagramas\flujo-soporte.svg
```

Si no dispone de Node.js, abra los archivos en el editor de Mermaid y documente que la validación fue visual.

5. Revise que el diagrama no tenga nodos duplicados, etiquetas ambiguas ni enlaces sin explicación.

## Parte D: SOP probado

1. Elija una tarea frecuente: restablecimiento de contraseña, alta de usuario, conexión a una impresora o acceso a Teams.
2. Copie la plantilla de la lección 02 en `procedimientos/SOP-001-restablecimiento-password.md`.
3. Complete todas las secciones. No deje marcadores ni textos genéricos.
4. Incluya un diagrama de decisión para la verificación de identidad.
5. Defina la reversión: qué hacer si el usuario no puede iniciar sesión después del cambio.
6. Pida a otra persona que ejecute el SOP en un entorno de laboratorio.
7. Registre los puntos ambiguos y corríjalos.
8. Agregue el historial de cambios y la aprobación.
9. Haga un commit:

```powershell
git add procedimientos
git commit -m "docs: agrega SOP de restablecimiento de password probado"
```

### Criterios de aceptación del SOP

| Criterio | Evidencia |
|---|---|
| Objetivo verificable | Una frase con resultado medible. |
| Alcance claro | Incluye y excluye explícitamente. |
| Pasos atómicos | Cada paso tiene una acción y un resultado. |
| Verificación | Cómo se comprueba el éxito. |
| Reversión | Cómo se vuelve atrás. |
| Escalamiento | Contactos y evidencia requerida. |
| Prueba | Registro de ejecución por otra persona. |
| Sin secretos | No hay contraseñas reales. |

## Parte E: informe y conocimiento

1. Cree `informes/informe-mensual-2026-11.md` con la plantilla de la lección 03.
2. Use datos ficticios coherentes: 142 tickets recibidos, 138 resueltos, 12 abiertos al cierre, 5 fuera de SLA por repuestos. Indique que son datos de laboratorio.
3. Redacte un resumen ejecutivo de cinco líneas con una decisión requerida.
4. Incluya un incidente de correo con impacto, cronología y acciones.
5. Cree `informes/INC-2026-011.md` con la plantilla de incidencia.
6. Convierta una solución recurrente en `conocimiento/KB-001-teams-sin-audio.md`:

```markdown
# KB-001: Teams no reproduce audio en la sala de reuniones

## Síntoma
Los participantes remotos no escuchan a la sala o la sala no escucha a los remotos.

## Alcance
Equipos Windows de sala con Teams y periféricos USB.

## Diagnóstico
1. Verificar el dispositivo de salida predeterminado.
2. Verificar el micrófono predeterminado y el estado de silencio.
3. Revisar el volumen y la ruta del DSP.
4. Probar una reunión de prueba.
5. Revisar el estado de los dispositivos en Windows.

## Solución
Seleccionar el dispositivo correcto, reactivar el micrófono y ajustar la ruta de audio.

## Escalamiento
Si el dispositivo no aparece, revisar USB y controladores; si persiste, escalar a AV.

## Prevención
Ejecutar la lista de verificación antes de reuniones críticas.

## Referencias
Enlace al SOP de sala y al inventario del equipo.
```

7. Enlace la KB desde el ticket ficticio y desde el README.
8. Haga commits separados para informe y conocimiento.

## Parte F: validación y publicación

1. Valide el Markdown:

```powershell
npx markdownlint-cli2 "**/*.md"
```

2. Si hay errores de longitud de línea, configure `.markdownlint.json`:

```json
{
  "MD013": false,
  "MD033": false
}
```

No desactive reglas de estructura como `MD001` o `MD040` sin justificarlo.

3. Verifique los enlaces relativos:

```powershell
Get-ChildItem -Recurse -Filter *.md | ForEach-Object {
  $archivo = $_
  $contenido = Get-Content $archivo.FullName -Raw
  $matches = [regex]::Matches($contenido, '\]\(([^)#]+\.md)(#[^)]*)?\)')
  foreach ($m in $matches) {
    $destino = Join-Path $archivo.DirectoryName $m.Groups[1].Value
    if (-not (Test-Path $destino)) {
      Write-Output "ROTO: $($archivo.FullName) -> $($m.Groups[1].Value)"
    }
  }
}
```

4. Revise que no haya secretos:

```powershell
git grep -n -i -E "password|contraseña|token|api[_-]?key|BEGIN .*PRIVATE KEY"
```

Los resultados deben ser ejemplos de laboratorio o referencias, no credenciales reales. Si encuentra una credencial, deténgase, rótela y limpie el historial antes de continuar.

5. Verifique el historial:

```powershell
git log --oneline --graph --decorate
git status
```

6. Etiquete la entrega:

```powershell
git tag -a v1.0-documentacion -m "Paquete de documentacion del laboratorio"
git show --stat v1.0-documentacion
```

7. Exporte el paquete a PDF o HTML si la herramienta está disponible. Si no, entregue el repositorio y una captura del historial.

## Resultados esperados y criterios de verificación

| Resultado | Criterio | Evidencia |
|---|---|---|
| Repositorio | Historial con commits claros | `git log` |
| Inventario | Al menos 5 activos coherentes | `activos.csv` |
| IPAM | Sin duplicados ni rangos inventados | `ipam.md` |
| Diagramas | Renderizan sin errores | SVG o captura |
| SOP | Probado por otra persona | Registro de prueba |
| Informe | Resumen ejecutivo y acciones | Documento final |
| KB | Artículo enlazado y sin datos personales | Enlace en README |
| Enlaces | Sin rutas rotas | Script de verificación |
| Seguridad | Sin secretos reales | Revisión y `git grep` |

## Errores frecuentes y solución

| Error | Causa | Solución |
|---|---|---|
| Git no reconoce el autor | Falta configuración | Configurar `user.name` y `user.email`. |
| El CSV se abre con caracteres extraños | Codificación incorrecta | Guardar UTF-8 y abrir con Excel desde Datos. |
| El diagrama no renderiza | Sintaxis Mermaid | Revisar comillas, `end` y etiquetas. |
| El enlace relativo falla | Ruta desde otro directorio | Corregir respecto al archivo que enlaza. |
| markdownlint falla por tablas | Separador incompleto | Completar encabezado y separador. |
| El SOP no se entiende | Pasos demasiado generales | Reescribir con acciones observables. |
| El informe no tiene conclusión | Falta resumen ejecutivo | Escribirlo al final, con decisión concreta. |
| Se filtró un dato personal | Falta de revisión | Retirar, anonimizar y documentar. |

## Entregables

1. Repositorio `lab-documentacion` con historial Git.
2. `inventario/activos.csv` con al menos cinco activos.
3. `inventario/ipam.md` con VLAN y direcciones.
4. `diagramas/red-logica.mmd` y `diagramas/flujo-soporte.mmd` validados.
5. `procedimientos/SOP-001-restablecimiento-password.md` probado.
6. `informes/informe-mensual-2026-11.md` con resumen ejecutivo.
7. `informes/INC-2026-011.md` con cronología y acciones.
8. `conocimiento/KB-001-teams-sin-audio.md` enlazado.
9. Captura de `git log` y del resultado de markdownlint.
10. Breve reflexión sobre qué documentación falta y cómo se mantendría.

## Limpieza del entorno

1. Cierre el editor y los procesos de Node.js.
2. Elimine archivos temporales y capturas que no formen parte de los entregables.
3. No borre el repositorio si es la evidencia de la práctica; archívelo o entréguelo.
4. Retire datos ficticios que puedan confundirse con información real.
5. Restaure la configuración de Git si usó una identidad de prueba en un equipo compartido.
6. Verifique que no queden credenciales en el historial.

## Seguridad y consideraciones finales

- Use datos ficticios coherentes; no copie nombres, correos o IP de una empresa real.
- No publique el repositorio en Internet sin autorización.
- No incluya contraseñas, tokens ni claves privadas.
- Revise los permisos de la carpeta y del repositorio.
- Trate los informes de incidentes como información confidencial.
- Documente las limitaciones del laboratorio y las decisiones tomadas.
- Un paquete de documentación sin revisión es solo un conjunto de archivos; la revisión y el mantenimiento son parte del entregable.

## Navegación

- [Volver al README del módulo](README.md)
- [Lección 01: Documentación, diagramas e inventarios](01-documentacion-diagramas-inventarios.md)
- [Lección 02: SOP, Markdown y Mermaid](02-sop-markdown-mermaid.md)
- [Lección 03: Informes, gestión del conocimiento y comunicación](03-informes-gestion-conocimiento.md)
