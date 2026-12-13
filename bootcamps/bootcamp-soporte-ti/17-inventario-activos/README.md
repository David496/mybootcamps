# Módulo 17 — Inventario de activos y gestión del ciclo de vida

**Nivel:** intermedio  
**Duración estimada:** 12 horas  
**Empresa de referencia:** Andes Soluciones S.A.C.  
**Dominio:** `andes.local` · **Red principal:** `192.168.10.0/24`

## 1. Descripción del módulo

Este módulo enseña a construir y operar un inventario de activos de TI confiable: qué equipos existen, quién los usa, dónde están, qué software tienen, cuándo vence su garantía, qué licencias los cubren y qué ocurre cuando se retiran. El inventario deja de ser una hoja de cálculo abandonada y se convierte en una base de datos operativa que alimenta a la mesa de ayuda, a compras, a seguridad y a la dirección.

El eje del módulo es la **CMDB (Configuration Management Database, base de datos de gestión de configuraciones)** y el **ITAM (IT Asset Management, gestión de activos de TI)**. Se practica con herramientas reales —GLPI Inventory, Snipe-IT e Intune— y con PowerShell para capturar datos desde Windows sin depender de una herramienta comercial.

## 2. Introducción: por qué importa en el trabajo real

En una empresa de 80 usuarios como Andes Soluciones S.A.C., con sede principal en Lima y una sede secundaria, es habitual encontrar estos problemas:

- Compras adquiere equipos que nadie registra hasta que fallan.
- La mesa de ayuda recibe un ticket con el nombre del usuario, pero sin modelo, serie ni garantía del equipo.
- Se renueva una suscripción de software cuando todavía quedan 30 licencias sin usar.
- Un colaborador se va y devuelve la laptop, pero nadie borra sus datos ni recupera la licencia.
- Auditoría pregunta cuántos equipos hay y la respuesta tarda dos semanas en Excel.

Un inventario actualizado reduce el tiempo de diagnóstico, evita compras duplicadas, demuestra cumplimiento de licencias y permite retirar equipos sin filtrar información personal. El soporte técnico que domina estas prácticas deja de apagar incendios y empieza a administrar el parque informático con evidencia.

## 3. Objetivos de aprendizaje

Al finalizar el módulo, el estudiante será capaz de:

1. Definir activo de TI, elemento de configuración (CI) y CMDB, y explicar la diferencia entre inventario físico, lógico y financiero.
2. Diseñar una convención de identificación y etiquetado de equipos para Andes Soluciones S.A.C.
3. Registrar un equipo desde su recepción hasta su disposición final, con responsables y documentación en cada etapa.
4. Capturar inventario de hardware y software en Windows con `Get-CimInstance`, `Get-ComputerInfo`, `Get-Package`, `Get-Volume` y `Get-NetAdapter`.
5. Exportar, normalizar y validar un inventario en CSV, y cargarlo en Snipe-IT o GLPI.
6. Configurar y consultar el inventario de dispositivos y aplicaciones en Microsoft Intune.
7. Ejecutar una auditoría de activos y software, conciliar diferencias y producir un informe con hallazgos y acciones.
8. Aplicar un procedimiento seguro de baja, borrado de datos y disposición de equipos, alineado con NIST SP 800-88.
9. Vincular incidencias, garantías y contratos a cada equipo para tomar decisiones de reparación o reemplazo.
10. Documentar el ciclo de vida y medir la calidad del inventario con indicadores concretos.

## 4. Conocimientos previos necesarios

- Uso de Windows 10/11 y Windows Server 2022/2025 a nivel de soporte.
- Fundamentos de Active Directory: usuarios, equipos, unidades organizativas y `Get-ADComputer`.
- PowerShell básico: cmdlets, tuberías (`|`), `Select-Object`, `Where-Object`, `Export-Csv` e `Import-Csv`.
- Manejo de CSV en Excel o LibreOffice Calc, sin alterar identificadores ni ceros iniciales.
- Conceptos de mesa de ayuda y tickets vistos en el módulo 16.
- Nociones de licenciamiento de software y de protección de datos personales.

Si falta alguno de estos conocimientos, conviene repasar los módulos 03, 07, 15 y 16 antes de continuar.

## 5. Alcance y límites del módulo

**Incluye:**

- Inventario de computadoras, servidores, monitores, impresoras, docks y periféricos.
- Inventario de software instalado y reconciliación con licencias.
- Registro, asignación, entrega, devolución, mantenimiento y baja.
- CMDB básica con relaciones entre activo, usuario, ubicación, contrato y ticket.
- Herramientas: PowerShell, GLPI con GLPI Inventory, Snipe-IT, Intune.
- Auditoría, indicadores y documentación de activos.

**No incluye:**

- Gestión completa de contratos de proveedores ni compras.
- Implementación avanzada de ITIL 4 o certificación.
- Descubrimiento profundo de red con escaneo agresivo.
- Borrado forense certificado por un laboratorio externo.
- Licenciamiento legal específico de cada fabricante; se dan criterios y se remite a la documentación oficial.

## 6. Índice de lecciones

1. [Gestión de activos, CMDB y ciclo de vida](./01-gestion-activos-cmdb-ciclo-vida.md)
2. [Inventario y herramientas: Intune, Snipe-IT y GLPI](./02-inventario-herramientas-intune-snipeit-glpi.md)
3. [Auditoría, baja y protección de datos](./03-auditoria-baja-datos.md)
4. [Laboratorio del módulo](./LABORATORIO.md)

## 7. Mapa de contenidos

| Tema | Archivo | Qué se aprende |
|---|---|---|
| Activo, CI, CMDB e ITAM | `01-gestion-activos-cmdb-ciclo-vida.md` | Fundamentos, ciclo de vida, etiquetado, asignación y garantías |
| Inventario con PowerShell | `02-inventario-herramientas-intune-snipeit-glpi.md` | Captura de hardware/software, CSV, Intune, Snipe-IT y GLPI |
| Auditoría y baja | `03-auditoria-baja-datos.md` | Conciliación, licencias, borrado seguro, disposición y evidencia |
| Práctica integral | `LABORATORIO.md` | Inventario de 10 equipos, CMDB, auditoría y acta de baja |

## 8. Herramientas utilizadas y licenciamiento

| Herramienta | Uso | Licenciamiento |
|---|---|---|
| PowerShell 5.1 / 7.x | Captura y normalización de inventario | Código abierto, licencia MIT |
| Microsoft Intune | Inventario y administración de endpoints | Suscripción por usuario o dispositivo, según plan |
| Snipe-IT | Inventario de activos y licencias autoalojado | AGPLv3 |
| GLPI + GLPI Inventory | ITSM, inventario y descubrimiento de red | GPLv3 |
| GLPI Agent | Agente de inventario para endpoints | GPLv3 |
| Excel / LibreOffice Calc | Revisión y validación de CSV | Licencia comercial / MPL 2.0 |
| Docker (opcional en laboratorio) | Despliegue de Snipe-IT o GLPI | Apache 2.0 |

Verifique siempre la edición y los requisitos del plan contratado antes de asumir que una función de Intune está disponible. Las funciones de inventario de software y las acciones remotas dependen de la licencia asignada al usuario o al dispositivo.

## 9. Resumen de los conceptos fundamentales

- **Activo de TI:** cualquier elemento con valor para la organización: laptop, servidor, monitor, licencia, contrato o servicio.
- **Elemento de configuración (CI):** componente que debe gestionarse para entregar un servicio; puede ser hardware, software, documentación o una relación.
- **CMDB:** repositorio que registra CIs, atributos y relaciones. No es solo una lista de equipos.
- **ITAM:** disciplina que gestiona el valor, el riesgo y el costo de los activos durante todo su ciclo de vida.
- **SAM (Software Asset Management):** gestión del software: derechos, despliegue, uso y retiro.
- **Inventario físico:** existencias verificables; **inventario lógico:** datos de hardware y software; **inventario financiero:** costo, depreciación y contrato.
- **Ciclo de vida:** adquisición, recepción, registro, despliegue, operación, mantenimiento, retiro y disposición.
- **Etiqueta de activo:** identificador visible y persistente; no debe confundirse con el nombre del equipo.
- **Custodia:** responsabilidad temporal de un usuario o área sobre un activo.
- **Conciliación:** comparación entre lo registrado, lo instalado y lo físicamente presente.
- **Licencia:** derecho de uso; no es lo mismo que el instalador ni que el equipo donde se instala.
- **Garantía:** cobertura del fabricante o proveedor; tiene vigencia, alcance y condiciones.
- **Baja:** retiro autorizado del activo del inventario activo; **disposición:** destino final (reutilización, donación, reciclaje o destrucción).
- **Sanitización:** eliminación segura de datos antes de reutilizar o retirar un dispositivo.
- **Exactitud del inventario:** porcentaje de registros que coinciden con la realidad verificada.

## 10. Arquitectura y mapa conceptual

```mermaid
flowchart LR
  subgraph Fuentes
    A[Compras y proveedores]
    B[Windows / PowerShell]
    C[Intune / Entra ID]
    D[Agente GLPI]
    E[Descubrimiento de red]
  end
  subgraph Núcleo
    F[(CMDB / Inventario)]
    G[Asignaciones y custodia]
    H[Licencias y garantías]
  end
  subgraph Consumo
    I[Mesa de ayuda]
    J[Seguridad]
    K[Compras y finanzas]
    L[Auditoría]
  end
  A --> F
  B --> F
  C --> F
  D --> F
  E --> F
  F --> G
  F --> H
  G --> I
  F --> J
  H --> K
  F --> L
```

Flujo operativo recomendado:

```mermaid
flowchart TD
  R[Recepción del equipo] --> I[Identificar y etiquetar]
  I --> C[Registrar en CMDB]
  C --> P[Preparar y asignar]
  P --> E[Entregar con acta]
  E --> O[Operar y dar soporte]
  O --> M[Mantener y actualizar]
  M --> D[Devolver o transferir]
  D --> B[Baja y borrado seguro]
  B --> X[Disposición y evidencia]
```

## 11. Procedimientos clave

| Procedimiento | Resultado | Lección |
|---|---|---|
| Registrar un equipo nuevo | Activo con ID, serie, modelo, ubicación y responsable | 01 |
| Capturar inventario con PowerShell | CSV normalizado y validado | 02 |
| Cargar activos en Snipe-IT o GLPI | Inventario consultable desde la web | 02 |
| Revisar dispositivos en Intune | Equipos, cumplimiento y aplicaciones detectadas | 02 |
| Auditar el parque | Diferencias documentadas y plan de corrección | 03 |
| Dar de baja un equipo | Acta, borrado seguro y evidencia de disposición | 03 |

## 12. Escenarios empresariales que cubre

1. **Nuevo empleado:** se prepara una laptop, se registra, se etiqueta y se entrega con acta.
2. **Equipo perdido o robado:** se identifica el activo, se bloquea en Intune, se revoca el acceso y se registra el incidente.
3. **Licencia observada:** auditoría detecta Microsoft 365 instalado sin suscripción activa; se corrige o se compra.
4. **Falla recurrente:** un equipo acumula tres reparaciones en seis meses; se evalúa reemplazo con datos de garantía e historial.
5. **Traslado entre sedes:** se actualiza ubicación y responsable, y se verifica que el equipo llegue con sus accesorios.
6. **Retiro de colaborador:** se recupera el equipo, se respalda lo autorizado, se borra el disco y se emite constancia.
7. **Auditoría interna:** se compara el inventario con el conteo físico y se explican las diferencias.
8. **Renovación tecnológica:** se identifican equipos fuera de garantía o con rendimiento insuficiente.

## 13. Diagnóstico y solución de problemas

| Síntoma | Causa probable | Verificación | Solución |
|---|---|---|---|
| El equipo no aparece en el inventario | Nunca se registró o el agente no reporta | Buscar por serie y hostname | Registrar manualmente y corregir el agente |
| Dos registros para el mismo equipo | Reingreso manual o cambio de hostname | Comparar serie y MAC | Fusionar y establecer regla de unicidad |
| El software detectado no coincide | Instalaciones por usuario, portable o MSIX | Revisar `Get-Package` y registro de desinstalación | Complementar con Intune o inventario de registro |
| La garantía figura vencida | Fecha mal capturada | Contrastar con factura o portal del fabricante | Corregir fecha y adjuntar evidencia |
| Hay equipos sin responsable | Falta el acta de entrega o traslado | Revisar asignaciones y correo | Regularizar custodia con el área usuaria |
| El agente GLPI no envía datos | URL, firewall, certificado o versión incompatible | Revisar log del agente | Corregir conectividad y reinstalar si hace falta |

## 14. Errores frecuentes

- Usar el nombre del equipo como identificador único; los hostnames cambian y se duplican.
- Guardar contraseñas, claves de producto o datos personales dentro del CSV de inventario.
- Etiquetar solo con marcador o cinta adhesiva; la etiqueta se borra y el activo se pierde.
- Registrar el equipo después de entregarlo, cuando ya no se conoce el estado inicial.
- Confundir "instalado" con "licenciado" y asumir que todo software detectado es legal.
- No registrar devoluciones ni accesorios; luego aparecen monitores y docks sin dueño.
- Borrar un registro de la CMDB en lugar de marcarlo como retirado, perdiendo el historial.
- Formatear un equipo sin respaldo verificado ni autorización del usuario y de la jefatura.
- Ejecutar un escaneo de red sin autorización o en horario productivo, afectando servicios.
- Medir el éxito por cantidad de filas y no por exactitud, uso y cumplimiento.

## 15. Seguridad y consideraciones profesionales

- Aplicar mínimo privilegio: el inventario se consulta según rol; solo el personal autorizado modifica asignaciones y bajas.
- Tratar el inventario como datos sensibles: incluye nombres, correos, ubicaciones y a veces datos de contacto.
- No almacenar credenciales, claves de producto ni imágenes de discos en la CMDB.
- Cifrar los archivos exportados y restringir su distribución; usar OneDrive/SharePoint con permisos, no correo personal.
- Antes de retirar un equipo, verificar respaldo, autorización, cuentas asociadas, certificados y licencias.
- Documentar la cadena de custodia cuando el equipo sale de las instalaciones.
- Para destructores o recicladores, exigir certificado de destrucción y verificar que los números de serie coincidan.
- Coordinar con seguridad y cumplimiento cuando se trate de datos personales o información regulada.
- Realizar los escaneos de red con ventana aprobada, credenciales de solo lectura y alcance documentado.

## 16. Documentación que debe producir el estudiante

1. Inventario CSV normalizado con al menos 10 equipos de laboratorio.
2. Diccionario de datos de la CMDB: campo, tipo, obligatorio, ejemplo y responsable.
3. Convención de nombres y etiquetado aprobada.
4. Acta de entrega de equipo con accesorios y estado.
5. Registro de devolución y checklist de baja.
6. Informe de auditoría con diferencias, causas y acciones.
7. Constancia de borrado seguro y disposición.
8. Panel de indicadores del inventario: exactitud, cobertura de garantía, cumplimiento de licencias.

## 17. Glosario del módulo

| Término | Definición |
|---|---|
| Activo | Elemento con valor económico u operativo para la organización. |
| CI | Elemento de configuración que contribuye a un servicio. |
| CMDB | Base de datos de CIs y sus relaciones. |
| ITAM | Gestión integral de activos de TI y su valor. |
| SAM | Gestión de derechos, despliegue y uso de software. |
| Inventario | Conjunto de datos sobre existencias y características. |
| Custodia | Responsabilidad asignada sobre un activo. |
| Etiqueta de activo | Identificador físico visible y único. |
| Hostname | Nombre lógico de un equipo en la red. |
| Número de serie | Identificador del fabricante; suele ser único. |
| Garantía | Cobertura de reparación o reemplazo con vigencia. |
| Entitlement | Derecho de uso de software adquirido. |
| Reconciliación | Comparación entre derecho, instalación y uso. |
| Baja | Retiro autorizado de un activo del inventario. |
| Disposición | Destino final de un activo retirado. |
| Sanitización | Eliminación segura de datos de un dispositivo. |
| Crypto erase | Destrucción de claves que hace ilegible el dato cifrado. |
| Exactitud | Grado de coincidencia entre registro y realidad. |
| Ciclo de vida | Etapas por las que pasa un activo. |
| Ghost asset | Activo registrado que ya no existe o no se encuentra. |
| Shadow IT | Software o servicios usados sin aprobación de TI. |

## 18. Referencias oficiales

- [Microsoft Intune: introducción](https://learn.microsoft.com/es-es/mem/intune/fundamentals/what-is-intune) — Documentación oficial. Consultado: 2026-12-11.
- [Inventario de dispositivos en Intune](https://learn.microsoft.com/es-es/mem/intune/remote-actions/device-inventory) — Documentación oficial. Consultado: 2026-12-11.
- [Aplicaciones detectadas en Intune](https://learn.microsoft.com/es-es/mem/intune/apps/apps-discovered-apps) — Documentación oficial. Consultado: 2026-12-11.
- [Get-CimInstance](https://learn.microsoft.com/es-es/powershell/module/cimcmdlets/get-ciminstance) — Documentación oficial. Consultado: 2026-12-11.
- [Get-ComputerInfo](https://learn.microsoft.com/es-es/powershell/module/microsoft.powershell.management/get-computerinfo) — Documentación oficial. Consultado: 2026-12-11.
- [Get-Package](https://learn.microsoft.com/es-es/powershell/module/packagemanagement/get-package) — Documentación oficial. Consultado: 2026-12-11.
- [Get-Volume](https://learn.microsoft.com/es-es/powershell/module/storage/get-volume) — Documentación oficial. Consultado: 2026-12-11.
- [Get-NetAdapter](https://learn.microsoft.com/es-es/powershell/module/netadapter/get-netadapter) — Documentación oficial. Consultado: 2026-12-11.
- [Snipe-IT: documentación](https://snipe-it.readme.io/docs) — Documentación oficial. Consultado: 2026-12-11.
- [GLPI: documentación](https://glpi-project.org/documentation/) — Documentación oficial. Consultado: 2026-12-11.
- [GLPI Inventory plugin](https://github.com/glpi-project/glpi-inventory-plugin) — Repositorio oficial. Consultado: 2026-12-11.
- [NIST SP 800-88 Rev. 1: Guidelines for Media Sanitization](https://csrc.nist.gov/publications/detail/sp/800-88/rev-1/final) — Documentación oficial. Consultado: 2026-12-11.
- [ISO/IEC 19770-1: IT asset management systems](https://www.iso.org/standard/74368.html) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Licensing: documentación](https://www.microsoft.com/licensing/docs) — Documentación oficial. Consultado: 2026-12-11.
- [Ley N.° 29733 de Protección de Datos Personales](https://www.gob.pe/institucion/minjus/normas-legales/2434706-29733) — Norma oficial. Consultado: 2026-12-11.

## 19. Enlaces a módulos relacionados

- [01 — Fundamentos de TI](../01-fundamentos-ti/README.md): conceptos de hardware, software y roles.
- [03 — Windows](../03-windows/README.md): administración del sistema operativo y cuentas.
- [05 — Troubleshooting](../05-troubleshooting/README.md): diagnóstico de fallas por equipo.
- [06 — Windows Server](../06-windows-server/README.md): servidores, roles y administración.
- [07 — Active Directory](../07-active-directory/README.md): equipos, usuarios y cuentas de computadora.
- [11 — Ciberseguridad](../11-ciberseguridad/README.md): protección de datos y respuesta a incidentes.
- [15 — PowerShell y automatización](../15-powershell-automatizacion/README.md): scripts de inventario y reportes.
- [16 — ITIL y mesa de ayuda](../16-itil-mesa-ayuda/README.md): tickets, activos y gestión de servicios.
- [20 — Documentación técnica](../20-documentacion-tecnica/README.md): actas, informes y procedimientos.
