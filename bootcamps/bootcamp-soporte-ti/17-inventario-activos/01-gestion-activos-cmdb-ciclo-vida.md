# Lección 01 — Gestión de activos, CMDB y ciclo de vida

**Módulo:** 17 — Inventario de activos  
**Duración estimada:** 3 horas  
**Empresa de referencia:** Andes Soluciones S.A.C. (`andes.local`, `192.168.10.0/24`)

## Introducción y objetivos

Un activo de TI sin registro es un gasto sin control y un riesgo sin dueño. Esta lección establece el modelo para saber qué tiene la empresa, quién lo usa, dónde está, cuánto cuesta mantenerlo y cuándo debe retirarse. El objetivo no es llenar una hoja de cálculo, sino construir una fuente de verdad que la mesa de ayuda, compras, seguridad y auditoría puedan usar a diario.

Al terminar la lección, el estudiante podrá:

1. Distinguir activo, elemento de configuración, CMDB e ITAM.
2. Describir las etapas del ciclo de vida y los documentos que genera cada una.
3. Diseñar una convención de identificación y etiquetado para una empresa como Andes Soluciones S.A.C.
4. Modelar una CMDB mínima con entidades, atributos y relaciones.
5. Registrar la entrega, devolución y transferencia de un equipo con custodia clara.
6. Asociar garantías, licencias e incidencias a cada activo.
7. Detectar y corregir problemas habituales de calidad de inventario.

## 1. Conceptos fundamentales

### 1.1 Activo de TI

Un **activo de TI** es cualquier elemento que la organización posee, alquila o administra y que tiene valor operativo, económico o legal. Incluye hardware (laptops, servidores, switches, monitores, impresoras), software (licencias, suscripciones), servicios (conectividad, soporte) y datos. No todo activo es un equipo físico: una licencia de Microsoft 365 es un activo, y también lo es un contrato de soporte con el proveedor de firewall.

### 1.2 Elemento de configuración (CI)

Un **CI (Configuration Item, elemento de configuración)** es un componente que debe controlarse para entregar un servicio. La diferencia con "activo" es el propósito: el activo se gestiona por valor y costo; el CI se gestiona por su relación con el servicio. Un servidor `SRV-FS01` es un activo y también un CI; una relación "SRV-FS01 depende del switch SW-LIMA-01" es un CI relacional.

### 1.3 CMDB e ITAM

La **CMDB (Configuration Management Database)** almacena CIs, atributos y relaciones. El **ITAM (IT Asset Management)** es la disciplina que gobierna el valor, el riesgo y el ciclo de vida de los activos. La CMDB es el repositorio; el ITAM es el proceso y las decisiones.

| Perspectiva | Pregunta que responde | Ejemplo |
|---|---|---|
| Inventario físico | ¿Existe y dónde está? | Laptop con etiqueta `AS-LT-0042` en el piso 3 |
| Inventario lógico | ¿Qué hardware y software tiene? | 16 GB RAM, Windows 11 24H2, Office 365 |
| Inventario financiero | ¿Cuánto costó y cuánto vale? | Compra 2025, garantía hasta 2028, costo 1.150 USD |
| CMDB | ¿De qué depende y a quién afecta? | `SRV-FS01` depende de `SW-LIMA-01` y del almacenamiento |
| ITAM | ¿Qué hacemos con él? | Renovar, reparar, transferir o dar de baja |

### 1.4 Por qué una empresa de 80 usuarios necesita esto

Andes Soluciones S.A.C. tiene 80 usuarios, dos sedes y un parque que crece por compras, donaciones y proyectos. Sin un modelo común aparecen los problemas clásicos: se compran equipos duplicados, se pierden accesorios, no se sabe qué licencias están activas y las auditorías consumen semanas. Un inventario confiable permite responder en minutos:

- ¿Cuántas laptops hay y cuántas están asignadas?
- ¿Qué equipos no tienen garantía?
- ¿Quién tiene instalado software no autorizado?
- ¿Qué servidores dependen de la red `192.168.10.0/24`?
- ¿Qué pasó con el equipo devuelto por un colaborador?

## 2. El ciclo de vida del activo

El ciclo de vida es el recorrido desde que se identifica la necesidad hasta que el activo se retira y se dispone. Cada etapa debe dejar un registro y un responsable.

```mermaid
flowchart LR
  P[Planificar y comprar] --> R[Recibir y verificar]
  R --> G[Registrar y etiquetar]
  G --> C[Configurar y preparar]
  C --> E[Entregar y asignar]
  E --> O[Operar y soportar]
  O --> M[Mantener y actualizar]
  M --> D[Devolver o transferir]
  D --> B[Darbaja]
  B --> X[Disponer y evidenciar]
```

| Etapa | Actividades clave | Evidencia | Responsable principal |
|---|---|---|---|
| Planificación | Requerimiento, presupuesto, aprobación, compra | Orden de compra, correo de aprobación | Jefatura de TI / Compras |
| Recepción | Verificar caja, serie, accesorios, estado y factura | Guía de remisión, factura, foto | Soporte / Almacén |
| Registro | Crear ID, etiquetar, cargar en CMDB | Ficha del activo, etiqueta | Soporte |
| Configuración | Imagen, dominio, agentes, cifrado, actualizaciones | Checklist de preparación | Soporte |
| Entrega | Asignar custodio, firmar acta, explicar políticas | Acta de entrega | Soporte / Usuario |
| Operación | Tickets, cambios, monitoreo, actualizaciones | Historial del activo | Mesa de ayuda |
| Mantenimiento | Limpieza, diagnóstico, garantía, upgrades | Orden de servicio | Soporte / Proveedor |
| Devolución | Recibir, revisar accesorios, borrar o reprovisionar | Acta de devolución | Soporte |
| Baja | Autorizar, sanitizar, retirar licencias, disponer | Acta de baja y certificado | TI / Seguridad / Compras |
| Disposición | Reutilizar, donar, reciclar o destruir | Certificado del proveedor | Compras / TI |

### 2.1 Planificación y compra

El requerimiento debe describir el uso: ofimática, diseño, desarrollo, atención al cliente o laboratorio. No se compra "una laptop genérica"; se define CPU, RAM, disco, puertos, garantía y sistema operativo. La compra debe incluir el número de serie previsto o, al menos, el modelo exacto para conciliar la recepción.

### 2.2 Recepción

Antes de encender el equipo:

1. Comparar la caja y el contenido con la orden de compra.
2. Verificar el número de serie en la etiqueta del fabricante y en la BIOS.
3. Revisar golpes, humedad, pantalla, teclado, bisagras y puertos.
4. Confirmar cargador, cable, dock y documentación.
5. Fotografiar el estado y archivar la factura.
6. No ingresar el equipo a producción hasta completar el registro.

### 2.3 Registro y configuración

El registro asigna un identificador único, una etiqueta y una ubicación. La configuración transforma el equipo en un endpoint corporativo: imagen base, nombre según convención, unión a `andes.local`, agente de inventario, antivirus, BitLocker, actualizaciones y aplicaciones autorizadas. Todo cambio relevante se anota en el historial del activo.

### 2.4 Operación y mantenimiento

Durante la operación, cada ticket debe vincularse al activo. Así se construye el historial de fallas, reparaciones y cambios. El mantenimiento puede ser preventivo (limpieza, actualizaciones, revisión de disco) o correctivo (garantía, reemplazo de piezas). La decisión de reparar o reemplazar se toma con datos: antigüedad, costo de reparación, garantía, criticidad y rendimiento.

### 2.5 Devolución, baja y disposición

La devolución no es el fin del activo: el equipo se revisa, se respalda lo autorizado, se borra la información y se decide si se reutiliza, transfiere o da de baja. La baja requiere autorización, retiro de licencias, sanitización y evidencia. La disposición final debe cumplir la política ambiental y de protección de datos de la empresa.

## 3. Identificación y etiquetado

### 3.1 Identificadores que no deben confundirse

| Identificador | Ejemplo | Cambia | Uso |
|---|---|---|---|
| Asset ID | `AS-LT-0042` | No | Clave principal de la CMDB |
| Etiqueta física | `AS-LT-0042` + QR | No | Conteo y auditoría |
| Hostname | `LIMA-LT-042` | Sí, si se renombra | Red y Active Directory |
| Número de serie | `PF3X1A2B` | No | Garantía y soporte del fabricante |
| UUID / SMBIOS | `4C4C4544-...` | No | Identificación técnica |
| MAC address | `00-1A-2B-3C-4D-5E` | Puede cambiar | Descubrimiento de red |
| Dirección IP | `192.168.10.142` | Sí | Soporte puntual, no inventario permanente |

El **Asset ID** es la clave que nunca debe cambiar. El hostname puede cambiar por una migración; el número de serie puede repetirse en equipos clonados por error; la MAC puede cambiar si se reemplaza la tarjeta de red. Por eso la CMDB debe tener una clave interna estable y validar el número de serie como campo único cuando sea posible.

### 3.2 Convención para Andes Soluciones S.A.C.

Propuesta de formato:

```text
AS-<TIPO>-<SECUENCIA>
```

| Código | Tipo | Ejemplo |
|---|---|---|
| LT | Laptop | `AS-LT-0042` |
| DT | Desktop | `AS-DT-0017` |
| SRV | Servidor | `AS-SRV-0003` |
| MON | Monitor | `AS-MON-0088` |
| PRN | Impresora | `AS-PRN-0005` |
| NET | Equipo de red | `AS-NET-0012` |
| PER | Periférico | `AS-PER-0031` |

El hostname puede seguir `SEDE-TIPO-NNN`: `LIMA-LT-042`, `LIM2-DT-007`, `SRV-FS01`. La relación entre hostname y Asset ID se guarda en la CMDB, no se deduce del nombre.

### 3.3 Etiqueta física

Una etiqueta útil debe:

- Ser legible a simple vista y resistente a limpieza y fricción.
- Incluir Asset ID, QR o código de barras y, si el espacio lo permite, hostname.
- Ubicarse en un lugar visible y consistente (base inferior o lateral, nunca sobre ranuras de ventilación).
- No cubrir el número de serie del fabricante.
- Registrarse con fecha de colocación y responsable.

**Advertencia:** una etiqueta impresa en papel y cinta adhesiva se degrada en semanas. Para equipos en campo, use etiquetas de poliéster o grabado láser. No pegue la etiqueta sobre la etiqueta de garantía del fabricante.

## 4. Registro, asignación y custodia

### 4.1 Campos mínimos de una ficha de activo

| Campo | Tipo | Obligatorio | Ejemplo |
|---|---|---|---|
| Asset ID | Texto único | Sí | `AS-LT-0042` |
| Tipo | Lista | Sí | Laptop |
| Marca / modelo | Texto | Sí | Lenovo ThinkPad T14 Gen 5 |
| Número de serie | Texto único | Sí | `PF3X1A2B` |
| Hostname | Texto | Sí | `LIMA-LT-042` |
| Estado | Lista | Sí | Asignado |
| Ubicación | Referencia | Sí | Lima / Piso 3 |
| Custodio | Referencia | Sí | `jperez` |
| Área / centro de costo | Referencia | Sí | Soporte / `CC-SOP-01` |
| Fecha de compra | Fecha | Sí | 2026-01-15 |
| Garantía hasta | Fecha | Sí | 2029-01-14 |
| Proveedor | Referencia | No | Proveedor Andes |
| Costo | Decimal | No | 1150.00 USD |
| SO y versión | Texto | Sí | Windows 11 24H2 |
| RAM / disco | Número | Sí | 16 GB / 512 GB |
| IP / MAC | Texto | No | `192.168.10.142` / `00-1A-...` |
| Licencia asociada | Referencia | No | `LIC-M365-E3-001` |
| Observaciones | Texto | No | Incluye dock y monitor |

### 4.2 Propiedad, custodia y uso

No es lo mismo **propietario** que **custodio**. El propietario es la empresa; el custodio es la persona que tiene el equipo y responde por su uso. La custodia se formaliza con un acta que indica:

- Datos del colaborador y del equipo (Asset ID, serie, modelo).
- Accesorios entregados (cargador, dock, monitor, audífonos).
- Estado estético y funcional al momento de la entrega.
- Política de uso aceptable y responsabilidades.
- Fecha, firma del colaborador y firma de TI.
- Procedimiento de devolución y consecuencias por pérdida.

### 4.3 Checklist de entrega

1. Confirmar identidad del colaborador y área.
2. Verificar que el equipo está registrado y etiquetado.
3. Encender, validar batería, red, cámara, audio y puertos.
4. Confirmar ingreso a dominio, Intune o agente de inventario.
5. Entregar accesorios y registrar sus series cuando aplique.
6. Firmar el acta y entregar una copia.
7. Explicar cómo abrir un ticket y cómo reportar pérdida o robo.
8. Actualizar estado, custodio, ubicación y fecha en la CMDB.

### 4.4 Checklist de devolución

1. Recibir el equipo y comparar el Asset ID con el acta original.
2. Revisar golpes, pantalla, teclado, bisagras, puertos y batería.
3. Confirmar cargador, dock y demás accesorios.
4. Respaldar solo la información autorizada por la política y el usuario.
5. Cerrar sesiones, revocar tokens y retirar el equipo de Intune/AD según corresponda.
6. Registrar la devolución y cambiar el estado a "En revisión" o "Disponible".
7. Sanitizar antes de reasignar; si se da de baja, seguir la lección 03.

## 5. CMDB: modelo, atributos y relaciones

Una CMDB mínima para Andes puede construirse con estas entidades:

```mermaid
erDiagram
  USUARIO ||--o{ ASIGNACION : recibe
  ACTIVO ||--o{ ASIGNACION : tiene
  ACTIVO }o--|| UBICACION : se_ubica
  ACTIVO }o--|| MODELO : es_de
  ACTIVO ||--o{ INCIDENCIA : sufre
  ACTIVO }o--o{ LICENCIA : usa
  ACTIVO ||--o{ CONTRATO : cubre
  ACTIVO }o--o{ ACTIVO : depende
```

| Entidad | Atributos principales | Relación |
|---|---|---|
| Activo | Asset ID, tipo, serie, estado, hostname | Se asigna, se ubica, sufre incidencias |
| Usuario | ID, nombre, correo, área, centro de costo | Recibe asignaciones |
| Ubicación | Sede, piso, oficina, rack | Contiene activos |
| Modelo | Marca, modelo, tipo, vida útil | Define activos |
| Asignación | Activo, usuario, fecha inicio/fin, acta | Une activo y usuario |
| Licencia | Producto, tipo, cantidad, vigencia, contrato | Cubre activos o usuarios |
| Contrato | Proveedor, tipo, inicio, fin, costo | Cubre activos |
| Incidencia | Ticket, activo, síntoma, causa, solución | Documenta fallas |
| Relación | Activo origen, activo destino, tipo | Dependencias |

### 5.1 Ejemplo de CSV de inventario

```csv
AssetID,Tipo,Marca,Modelo,Serie,Hostname,Estado,Ubicacion,Custodio,Area,CentroCosto,FechaCompra,GarantiaHasta,SO,RAM_GB,Disco_GB,IP,MAC,LicenciaRef,Observaciones
AS-LT-0042,Laptop,Lenovo,ThinkPad T14 Gen 5,PF3X1A2B,LIMA-LT-042,Asignado,Lima/Piso3/SN,jperez,Soporte,CC-SOP-01,2026-01-15,2029-01-14,Windows 11 24H2,16,512,192.168.10.142,00-1A-2B-3C-4D-5E,LIC-M365-E3-001,Incluye dock
AS-LT-0043,Laptop,Dell,Latitude 5450,5CD4X2C,LIMA-LT-043,Disponible,Lima/Piso2/Almacen,,,CC-TI-01,2025-11-02,2028-11-01,Windows 11 24H2,16,512,,,LIC-M365-E3-001,En revisión
AS-SRV-0003,Servidor,Dell,PowerEdge R650,7XK2M3,SRV-FS01,Produccion,Lima/Rack-A2,,Infraestructura,CC-TI-01,2024-06-10,2029-06-09,Windows Server 2022,64,2048,192.168.10.11,00-1A-2B-3C-4D-6F,LIC-WS2022-001,File server
```

**Regla:** no incluya contraseñas, claves de producto ni datos personales innecesarios en el CSV. La referencia de licencia apunta a un registro separado con acceso restringido.

### 5.2 Diccionario de datos

Cada campo debe tener definición, tipo, longitud, obligatoriedad y regla de validación. Ejemplo:

| Campo | Tipo | Regla |
|---|---|---|
| `AssetID` | Texto(12) | Formato `AS-<TIPO>-<NNNN>`, único, inmutable |
| `Serie` | Texto(64) | Único cuando el fabricante lo garantiza |
| `Estado` | Lista | `Disponible`, `Asignado`, `En reparación`, `En revisión`, `Retirado`, `Perdido` |
| `GarantiaHasta` | Fecha | Formato ISO `AAAA-MM-DD` |
| `Custodio` | Texto | Usuario de dominio o vacío si está disponible |
| `IP` | Texto(15) | IPv4 válida o vacía; no se usa como clave |

### 5.3 Calidad de datos

Un inventario es útil solo si es confiable. Controle:

- **Unicidad:** una fila por activo; el Asset ID y la serie no se repiten.
- **Completitud:** los campos obligatorios no están vacíos.
- **Consistencia:** los estados y ubicaciones provienen de listas controladas.
- **Actualidad:** la fecha de última verificación no supera el ciclo definido (por ejemplo, 90 días).
- **Trazabilidad:** cada cambio tiene fecha, responsable y motivo.

## 6. Garantías, contratos y licencias

### 6.1 Garantías

La garantía es un derecho contractual, no un atributo decorativo. Regístrela con proveedor, número de contrato, fecha de inicio, fecha de fin, cobertura y canal de soporte. Programe alertas a 90, 60 y 30 días del vencimiento. Un equipo fuera de garantía puede seguir en uso, pero su reparación compite con la renovación.

| Equipo | Compra | Garantía | Cobertura | Acción al vencer |
|---|---|---|---|---|
| `AS-LT-0042` | 2026-01-15 | 2029-01-14 | 3 años onsite | Renovar soporte o planificar reemplazo |
| `AS-SRV-0003` | 2024-06-10 | 2029-06-09 | 5 años pro-support | Revisar contrato de soporte |
| `AS-PRN-0005` | 2023-03-01 | 2026-02-28 | 3 años carry-in | Evaluar reemplazo |

### 6.2 Tipos de licencia

| Tipo | Característica | Ejemplo | Riesgo si se gestiona mal |
|---|---|---|---|
| OEM | Vinculada al equipo | Windows preinstalado | No se transfiere a otro equipo |
| Retail | Compra individual, sujeta a términos | Office Home & Business | Reinstalación en varios equipos |
| Volumen | Contrato corporativo | Windows Server, CAL | Desconocer cantidad de activaciones |
| Suscripción | Pago periódico por usuario/dispositivo | Microsoft 365 E3, Intune | Pagar licencias sin uso o quedarse sin ellas |
| Código abierto | Licencia libre con obligaciones | GLPI, Snipe-IT | Incumplir atribución o soporte |

### 6.3 Reconciliación de licencias

El proceso mínimo es:

1. Obtener el **entitlement**: contratos, facturas, portal del proveedor, cantidad comprada.
2. Obtener el **deployment**: software instalado y usuarios activos.
3. Obtener el **usage**: accesos reales, última actividad y funciones usadas.
4. Comparar y clasificar: cubierto, sublicenciado, sobrelicenciado, sin uso.
5. Corregir: desinstalar, reasignar, comprar o renegociar.
6. Documentar el resultado y la fecha de la próxima revisión.

**No confunda** "equipo con Office instalado" con "usuario con licencia de Microsoft 365". Una imagen base puede incluir el instalador, pero el derecho de uso se valida con la suscripción asignada.

## 7. Periféricos e incidencias por equipo

### 7.1 Periféricos

Monitores, docks, teclados, mouse, audífonos, cámaras e impresoras también se inventarían. Se vinculan al activo principal o al usuario, con número de serie cuando exista. Un monitor sin registro es un activo "fantasma" que aparece en el conteo físico y no en la CMDB.

Recomendaciones:

- Registrar el periférico con su propio Asset ID y asociarlo al custodio.
- Documentar accesorios en el acta de entrega.
- Revisar cables y adaptadores; su reposición tiene costo.
- No dar de baja un monitor sin verificar si está asignado a otra persona.

### 7.2 Incidencias por equipo

Cada ticket debe incluir el Asset ID. Con ese dato se puede calcular:

- Número de fallas por equipo y por modelo.
- Tiempo medio de reparación (MTTR).
- Costo acumulado de repuestos.
- Reincidencia después de una reparación.
- Relación entre antigüedad y fallas.

Criterios para reparar o reemplazar:

| Criterio | Reparar | Reemplazar |
|---|---|---|
| Garantía vigente | Sí, usar canal oficial | No aplica |
| Costo de reparación | Menor al 40 % del valor de reemplazo | Mayor al 60 % |
| Antigüedad | Dentro de vida útil | Fuera de vida útil |
| Fallas | Una falla aislada | Tres o más fallas graves en 12 meses |
| Criticidad | Equipo de reserva disponible | Sin reemplazo y afecta servicio |

## 8. Administración centralizada y políticas de uso

Active Directory, GPO e Intune permiten administrar el parque sin visitar cada equipo. El inventario se complementa con:

- **Active Directory:** equipos unidos al dominio, unidades organizativas, última fecha de inicio de sesión.
- **GPO:** políticas de seguridad, mapeo de unidades, restricciones de software.
- **Intune:** cumplimiento, cifrado, inventario de aplicaciones y acciones remotas.
- **Agente GLPI:** inventario detallado y descubrimiento de red.

La **política de uso aceptable** debe cubrir:

- Uso personal limitado y razonable, según la organización.
- Prohibición de instalar software sin aprobación.
- Protección de credenciales y bloqueo de pantalla.
- Reporte inmediato de pérdida, robo o incidente.
- Devolución de equipos y datos al terminar la relación laboral.
- Consecuencias del incumplimiento.

La política se entrega con el acta, se explica en la inducción y se acepta por escrito. No basta con publicarla en la intranet.

## 9. Procedimiento: alta de un equipo nuevo

**Objetivo:** incorporar un equipo al inventario y dejarlo listo para asignación.

**Requisitos:** orden de compra, factura, acceso a la CMDB, etiquetas, imagen corporativa, credenciales de administración.

**Preparación:** crear el registro provisional con el número de serie y el modelo. Verificar que el Asset ID no exista.

**Pasos:**

1. Recibir el equipo y comparar modelo, serie y accesorios con la orden de compra.
2. Inspeccionar el estado físico y documentar con fotografías.
3. Crear el registro en la CMDB con estado "En preparación".
4. Imprimir y colocar la etiqueta con el Asset ID.
5. Instalar la imagen corporativa y asignar el hostname según la convención.
6. Unir el equipo a `andes.local` y verificar la cuenta de equipo.
7. Instalar el agente de inventario, antivirus, BitLocker y las aplicaciones autorizadas.
8. Ejecutar actualizaciones y validar el arranque.
9. Capturar hardware y software con PowerShell y adjuntar el CSV.
10. Cambiar el estado a "Disponible" y registrar la ubicación.

**Verificación:**

- El equipo aparece en la CMDB una sola vez.
- El número de serie coincide con la BIOS y la etiqueta.
- El hostname resuelve en DNS y la cuenta de equipo existe en AD.
- El agente reporta en la herramienta de inventario.
- El disco está cifrado y el equipo cumple la línea base.

**Errores posibles:** serie duplicada, hostname ya usado, agente sin conectividad, BitLocker sin TPM, imagen con software no autorizado. Corrija antes de entregar.

## 10. Procedimiento: entrega, devolución y transferencia

### 10.1 Entrega

1. Confirmar que el equipo está "Disponible" y cumple la línea base.
2. Crear la asignación con usuario, área, centro de costo y fecha.
3. Revisar el acta: activos, accesorios, estado y políticas.
4. Firmar ambas partes y entregar copia.
5. Cambiar el estado a "Asignado".
6. Informar el canal de soporte y el procedimiento de devolución.

### 10.2 Devolución

1. Recibir el equipo con el acta original.
2. Verificar accesorios y estado; registrar daños.
3. Respaldar solo lo autorizado y confirmar el respaldo.
4. Cerrar sesión, revocar tokens y retirar el equipo de la administración.
5. Cambiar el estado a "En revisión".
6. Sanitizar o reprovisionar antes de reasignar.

### 10.3 Transferencia entre sedes

1. Registrar la salida con fecha, transportista y embalaje.
2. Actualizar la ubicación prevista.
3. Confirmar la recepción en destino con nombre y fecha.
4. Verificar que el equipo enciende y que los accesorios llegaron.
5. Actualizar la CMDB solo después de la confirmación.

## 11. Caso práctico guiado: nuevo analista en Andes Soluciones

**Situación:** Ingresa `mgarcia` al área de Soporte. Se le asigna una laptop Lenovo ThinkPad T14 Gen 5, monitor Dell P2422H y dock.

1. Compras entrega la laptop con factura y serie `PF3X1A2B`.
2. Soporte crea `AS-LT-0042`, hostname `LIMA-LT-042`, y coloca la etiqueta.
3. Se prepara la imagen, se une al dominio, se instala el agente GLPI y BitLocker.
4. Se captura el inventario:

```powershell
Get-CimInstance Win32_ComputerSystem |
  Select-Object Name, Manufacturer, Model, TotalPhysicalMemory
Get-CimInstance Win32_BIOS | Select-Object SerialNumber
Get-Volume | Select-Object DriveLetter, FileSystem, HealthStatus, SizeRemaining
```

5. Se crea la asignación a `mgarcia`, centro de costo `CC-SOP-01`, ubicación `Lima/Piso3/SN`.
6. Se entrega con acta: laptop, cargador, monitor `AS-MON-0088` y dock.
7. Se explica la política de uso y el canal de tickets.
8. Se actualiza el estado a "Asignado" y se adjunta el acta firmada.

**Verificación:** el inventario muestra un solo registro, el usuario figura como custodio, los tres activos están vinculados y la garantía vence el 2029-01-14. Si cualquiera de estos datos falta, el alta no está completa.

## 12. Diagnóstico de problemas de inventario

| Síntoma | Preguntas de diagnóstico | Comprobación | Corrección |
|---|---|---|---|
| Equipo no aparece | ¿Se registró? ¿El agente reporta? | Buscar serie, hostname y MAC | Registrar o reparar agente |
| Registro duplicado | ¿Se renombró? ¿Se reingresó a mano? | Comparar serie y UUID | Fusionar y aplicar restricción única |
| Datos incompletos | ¿Se completó el alta? | Revisar campos obligatorios | Completar con evidencia |
| Ubicación incorrecta | ¿Hubo traslado? | Comparar acta y CMDB | Actualizar ubicación y custodio |
| Licencia no coincide | ¿Es suscripción, OEM o volumen? | Contrastar portal y contrato | Reasignar o regularizar |
| Garantía vencida | ¿Fecha mal digitada? | Consultar factura y fabricante | Corregir y alertar |
| Activo perdido | ¿Se reportó robo? | Revisar ticket y denuncia | Bloquear, investigar y ajustar estado |

## 13. Buenas prácticas y seguridad

- Defina un **dueño del inventario** y un **proceso de cambio**; sin responsables, la CMDB se degrada.
- Automatice la captura, pero valide con conteo físico periódico.
- Use listas controladas para estado, tipo, ubicación y área.
- No borre registros: márquelos como retirados y conserve el historial.
- Separe el inventario de licencias del inventario de hardware; relaciónelos por referencias.
- Restrinja la exportación de datos personales y cifre los archivos.
- Documente la cadena de custodia cuando un equipo salga de la empresa.
- Verifique el respaldo antes de cualquier borrado o formateo.
- Coordine con seguridad ante pérdida, robo o sospecha de exfiltración.
- Revise mensualmente las garantías y licencias próximas a vencer.

## 14. Errores que debe evitar un profesional

- Crear el activo después de entregarlo, sin evidencia del estado inicial.
- Usar el hostname o la IP como clave principal.
- Guardar claves de producto y contraseñas en el CSV.
- Etiquetar sin registrar quién colocó la etiqueta ni cuándo.
- Asignar un equipo sin acta o sin verificar accesorios.
- Reasignar un equipo sin borrar los datos del usuario anterior.
- Confundir inventario con CMDB: una lista no muestra dependencias.
- Medir el inventario por cantidad de filas y no por exactitud.
- Dar de baja un equipo sin retirar la licencia OEM o la suscripción asociada.
- Ejecutar escaneos de red sin autorización ni ventana de mantenimiento.

## 15. Preguntas de repaso

1. ¿Cuál es la diferencia entre activo, CI y CMDB?
2. ¿Por qué el Asset ID debe ser inmutable y distinto del hostname?
3. ¿Qué documentos se generan en la recepción y en la entrega de un equipo?
4. ¿Qué campos mínimos debe tener una ficha de activo?
5. ¿Cómo se relaciona una licencia con un equipo y con un usuario?
6. ¿Qué diferencia hay entre propiedad y custodia?
7. ¿Qué evidencia se necesita para dar de baja un equipo?
8. ¿Cómo se detecta un activo fantasma?
9. ¿Qué indicadores demuestran que el inventario es confiable?
10. ¿Por qué no se debe borrar un registro retirado de la CMDB?

## 16. Referencias

- [Microsoft Intune: introducción](https://learn.microsoft.com/es-es/mem/intune/fundamentals/what-is-intune) — Documentación oficial. Consultado: 2026-12-11.
- [Inventario de dispositivos en Intune](https://learn.microsoft.com/es-es/mem/intune/remote-actions/device-inventory) — Documentación oficial. Consultado: 2026-12-11.
- [Get-CimInstance](https://learn.microsoft.com/es-es/powershell/module/cimcmdlets/get-ciminstance) — Documentación oficial. Consultado: 2026-12-11.
- [Get-ComputerInfo](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.management/get-computerinfo) — Documentación oficial. Consultado: 2026-12-11.
- [Snipe-IT: documentación](https://snipe-it.readme.io/docs) — Documentación oficial. Consultado: 2026-12-11.
- [GLPI: documentación](https://glpi-project.org/documentation/) — Documentación oficial. Consultado: 2026-12-11.
- [NIST SP 800-88 Rev. 1](https://csrc.nist.gov/publications/detail/sp/800-88/rev-1/final) — Documentación oficial. Consultado: 2026-12-11.
- [ISO/IEC 19770-1](https://www.iso.org/standard/74368.html) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Licensing](https://www.microsoft.com/licensing/docs) — Documentación oficial. Consultado: 2026-12-11.

## 17. Enlaces relacionados

- [README del módulo 17](./README.md)
- [Lección 02 — Inventario y herramientas](./02-inventario-herramientas-intune-snipeit-glpi.md)
- [Lección 03 — Auditoría, baja y protección de datos](./03-auditoria-baja-datos.md)
- [Laboratorio del módulo](./LABORATORIO.md)
- [Módulo 07 — Active Directory](../07-active-directory/README.md)
- [Módulo 16 — ITIL y mesa de ayuda](../16-itil-mesa-ayuda/README.md)
