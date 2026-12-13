# Módulo 10 — Impresoras y periféricos

**Duración estimada:** 20 horas (12 h de teoría y 8 h de laboratorio).
**Nivel:** Intermedio.
**Perfil objetivo:** Soporte TI N1/N2, técnico de campo, administrador de impresión.

## 1. Descripción del módulo

La impresión parece un servicio antiguo, pero sigue generando una parte desproporcionada de los tickets de soporte: atascos, tóner vacío, drivers incompatibles, colas bloqueadas, impresoras que desaparecen de la red y escaneos que no llegan al correo. En una oficina con 80 usuarios y una docena de equipos, una impresora mal instalada puede paralizar la facturación o la atención al cliente.

Este módulo enseña a conocer el hardware, mantenerlo, instalarlo en red, administrar el servidor y la cola de impresión, diagnosticar defectos de calidad y resolver la digitalización y los periféricos empresariales. El enfoque es práctico: comandos reales de Windows, procedimientos reproducibles y criterios para decidir entre reparar, sustituir o escalar.

## 2. Introducción: por qué importa en el trabajo real

Andes Soluciones S.A.C. tiene 80 usuarios, dos sedes y varios equipos de impresión: una multifuncional en recepción, dos láser en Contabilidad, una térmica en almacén, una de etiquetas en logística y una impresora de red en la sala de reuniones. La dirección de TI mantiene un servidor de impresión y una impresora de red con dirección `192.168.10.50`.

Casos que el área recibe cada semana:

- “No puedo imprimir la factura, dice que la impresora está desconectada”.
- “La impresora saca hojas con manchas negras”.
- “Se quedó atascado un papel y ahora no imprime nada”.
- “El escaneo a correo dejó de funcionar después del cambio de contraseña”.
- “Instalé la impresora y me pide un driver que no encuentro”.
- “La impresora de red no responde, pero el resto de la red funciona”.
- “El nuevo portátil no reconoce el monitor del dock”.
- “Quiero imprimir desde el celular en la sala de reuniones”.

La mayoría se resuelve con método: comprobar alimentación, papel, consumibles, conectividad, driver, cola y aplicación, en ese orden. Este módulo entrena ese orden y evita el “reinstalar todo” como única estrategia.

## 3. Objetivos de aprendizaje medibles

Al terminar el módulo, el estudiante podrá:

1. Diferenciar impresoras láser, de inyección, térmicas y multifuncionales, y explicar sus componentes.
2. Realizar mantenimiento preventivo y sustituir consumibles sin dañar el equipo.
3. Interpretar defectos de impresión y relacionarlos con una causa probable.
4. Instalar una impresora USB y una impresora de red en Windows 11.
5. Configurar puertos TCP/IP, colas, drivers y un servidor de impresión.
6. Administrar trabajos y el servicio Print Spooler con PowerShell y la interfaz de Windows.
7. Diagnosticar problemas de conectividad, atascos, colas bloqueadas y calidad.
8. Configurar escaneo a correo y a carpeta con permisos seguros.
9. Inventariar y diagnosticar periféricos empresariales: monitores, docks, teclados, escáneres y lectores.
10. Documentar una incidencia de impresión con evidencia y criterios de escalamiento.

## 4. Conocimientos previos necesarios

- Windows 10/11 y Windows Server 2022: servicios, controladores, administración de dispositivos.
- Redes: IPv4, máscara, puerta de enlace, DNS, DHCP, VLAN y puertos.
- Active Directory y permisos de archivos (SMB/NTFS).
- PowerShell básico: cmdlets, tuberías y salida formateada.
- Manejo seguro de hardware y electricidad.
- Conceptos de seguridad: firmware, contraseñas de administración y segmentación.

## 5. Alcance y límites del módulo

**Incluye:**

- Impresoras de oficina, multifuncionales, térmicas y de etiquetas.
- Instalación local y en red, servidor de impresión y cola.
- Mantenimiento preventivo y diagnóstico de defectos.
- Escaneo a correo, carpeta y nube.
- Periféricos empresariales comunes.

**No incluye:**

- Reparación electrónica a nivel de placa o sustitución de fusores fuera del procedimiento del fabricante.
- Impresión 3D, plotters de gran formato y prensas digitales.
- Contratos de impresión gestionada, tarifas por página y negociación con proveedores.
- Desarrollo de drivers o firmware propietario.
- Recuperación de datos de discos internos de impresoras.

## 6. Índice de lecciones

1. [Tecnologías, componentes y mantenimiento](01-tecnologias-componentes-mantenimiento.md)
2. [Instalación, red y spooler](02-instalacion-red-spooler.md)
3. [Diagnóstico, escaneo y periféricos](03-diagnostico-escaneo-perifericos.md)
4. [Laboratorio integrador](LABORATORIO.md)

## 7. Mapa de contenidos

| Tema | Archivo | Resultado esperado |
|---|---|---|
| Tipos de impresora, partes, tóner, mantenimiento | [01-tecnologias-componentes-mantenimiento.md](01-tecnologias-componentes-mantenimiento.md) | Equipo mantenido y consumibles correctos |
| Drivers, USB, IP, recurso compartido, servidor, cola, spooler | [02-instalacion-red-spooler.md](02-instalacion-red-spooler.md) | Impresora instalada y operativa |
| Atascos, calidad, conectividad, escaneo, periféricos | [03-diagnostico-escaneo-perifericos.md](03-diagnostico-escaneo-perifericos.md) | Incidencia diagnosticada y resuelta |
| Práctica integral con impresora de red y servidor | [LABORATORIO.md](LABORATORIO.md) | Evidencias de instalación y soporte |

## 8. Herramientas utilizadas y licenciamiento

| Herramienta | Uso | Requisito |
|---|---|---|
| Windows 11 | Cliente de impresión | Licencia de Windows |
| Windows Server 2022/2025 | Servidor de impresión | Licencia de servidor y CAL |
| PowerShell 7 / Windows PowerShell 5.1 | Administración de colas y puertos | Incluido en Windows |
| Print Management (`printmanagement.msc`) | Consola de impresoras y drivers | Incluido en Windows |
| Panel de control → Dispositivos e impresoras | Instalación y cola | Incluido |
| Navegador web | Página de configuración de la impresora (EWS) | Acceso a la IP del equipo |
| Herramientas del fabricante | Drivers, firmware, utilidades | Descarga oficial del fabricante |
| Escáner o multifuncional | Digitalización | Driver WIA/TWAIN o escaneo de red |

No se requiere licencia adicional para las herramientas incluidas en Windows. Los drivers y utilidades del fabricante se descargan del sitio oficial; no se usan sitios de terceros ni “drivers universales” no verificados.

## 9. Resumen de conceptos fundamentales

- **Impresora:** dispositivo que convierte datos digitales en una salida física.
- **Cola de impresión:** lista de trabajos pendientes de una impresora.
- **Spooler:** servicio de Windows que recibe, almacena y envía los trabajos.
- **Driver:** software que traduce el formato del documento al lenguaje de la impresora.
- **Puerto:** canal de comunicación, por ejemplo USB o TCP/IP `192.168.10.50`.
- **Servidor de impresión:** equipo que comparte impresoras y centraliza drivers y colas.
- **Multifuncional (MFP):** imprime, escanea, copia y a veces envía fax.
- **Tóner:** polvo de tóner cargado que forma la imagen en una impresora láser.
- **Fusor:** unidad que fija el tóner al papel mediante calor y presión.
- **Tambor (fotoconductor):** superficie que recibe la imagen electrostática.
- **ADF:** alimentador automático de documentos para escaneo o copia.
- **CIS/CCD:** sensores del escáner.
- **TWAIN/WIA/ISIS:** interfaces de comunicación con escáneres.
- **Escaneo a correo:** envío del documento digitalizado a una dirección.
- **Escaneo a carpeta:** guardado del archivo en un recurso SMB.
- **Periférico:** dispositivo externo conectado al equipo.
- **Dock:** estación de acoplamiento que amplía puertos y alimentación.
- **Firmware:** software interno del dispositivo; debe actualizarse con control.

## 10. Arquitectura y mapa conceptual

```mermaid
flowchart TB
  subgraph Usuarios["Usuarios - 192.168.10.0/24"]
    PC1["PC Contabilidad"]
    PC2["PC Recepción"]
    NB["Portátil con dock"]
  end
  subgraph Servidor["Servidor de impresión - SRV-PRINT01"]
    Q1["Cola Contabilidad"]
    Q2["Cola Recepción"]
    D["Drivers y puertos"]
  end
  subgraph Red["Equipos de red"]
    P1["Multifuncional<br/>192.168.10.50"]
    P2["Láser Contabilidad"]
    P3["Térmica Almacén"]
  end
  PC1 -->|"SMB / RPC"| Q1
  PC2 -->|"SMB / RPC"| Q2
  NB -->|"USB / Wi-Fi"| P1
  Q1 -->|"TCP 9100"| P2
  Q2 -->|"TCP 9100"| P1
  P1 -->|"SMTP / SMB"| Correo["Correo y archivos"]
```

El flujo de impresión tiene cuatro capas: aplicación, driver, spooler y dispositivo. Un fallo en cualquiera de ellas produce “no imprime”. El diagnóstico debe aislar la capa antes de reinstalar.

## 11. Procedimientos clave

| Procedimiento | Resultado | Lección |
|---|---|---|
| Revisar contador y consumibles | Decide cambio de tóner o mantenimiento | [01](01-tecnologias-componentes-mantenimiento.md) |
| Limpiar cristal y ADF | Mejora copias y escaneos | [01](01-tecnologias-componentes-mantenimiento.md) |
| Instalar impresora de red por TCP/IP | Cola directa funcional | [02](02-instalacion-red-spooler.md) |
| Compartir una impresora desde servidor | Varios usuarios con un solo driver | [02](02-instalacion-red-spooler.md) |
| Reiniciar el spooler y limpiar la cola | Impresión desbloqueada | [02](02-instalacion-red-spooler.md) |
| Diagnosticar un atasco | Papel retirado sin dañar el equipo | [03](03-diagnostico-escaneo-perifericos.md) |
| Configurar escaneo a carpeta | Digitalización con permisos mínimos | [03](03-diagnostico-escaneo-perifericos.md) |
| Inventariar periféricos | Equipos y drivers identificados | [03](03-diagnostico-escaneo-perifericos.md) |

## 12. Escenarios empresariales que cubre

1. **Impresora de red no responde:** validar IP, VLAN, puerto 9100 y cola.
2. **Atasco recurrente:** revisar papel, rodillos, guías y sensor.
3. **Impresión con manchas o líneas:** tóner, tambor, fusor o limpieza.
4. **Cola bloqueada:** trabajo corrupto, spooler detenido o disco lleno.
5. **Driver incompatible:** arquitectura, versión de Windows o modelo.
6. **Instalación de una impresora para un usuario nuevo:** puerto, driver y prueba.
7. **Servidor de impresión caído:** continuidad con impresión directa o cola alternativa.
8. **Escaneo a correo rechazado:** SMTP, autenticación, TLS o tamaño.
9. **Escaneo a carpeta denegado:** permisos SMB/NTFS o credenciales vencidas.
10. **Dock que no reconoce el monitor:** USB-C, DisplayLink, alimentación o driver.
11. **Impresora térmica con etiquetas ilegibles:** densidad, velocidad, cabezal o calibración.
12. **Impresión desde móvil en sala de reuniones:** Wi-Fi, IPP/AirPrint o app del fabricante.

## 13. Diagnóstico y solución de problemas

```mermaid
flowchart TD
  A["No imprime"] --> B{"¿Enciende y muestra error?"}
  B -->|Sí| C["Leer código, papel, tóner, atasco"]
  B -->|No| D["Alimentación y cable"]
  C --> E{"¿La cola avanza?"}
  D --> E
  E -->|No| F["Spooler, puerto, driver, disco"]
  E -->|Sí| G{"¿Sale la hoja?"}
  G -->|No| H["Mecánica, fusor, sensor, bandeja"]
  G -->|Sí| I{"¿Calidad correcta?"}
  I -->|No| J["Tóner, tambor, fusor, limpieza"]
  I -->|Sí| K["Probar desde otra aplicación y usuario"]
```

Preguntas clave: ¿falla una impresora o todas?, ¿por USB o red?, ¿desde una aplicación o desde todas?, ¿hay un código de error?, ¿cambió el driver, la red o el papel?, ¿el trabajo llega a la cola?

## 14. Errores frecuentes

- Reinstalar el driver antes de comprobar papel, tóner y conexión.
- Asignar una IP fija dentro del DHCP sin reserva, generando conflicto.
- Instalar un driver de 32 bits en un equipo de 64 bits o uno genérico incorrecto.
- Compartir una impresora USB desde un PC que se apaga al final del día.
- Borrar trabajos de la cola sin identificar el documento que la bloquea.
- Sacar un papel atascado tirando con fuerza y dejar fragmentos.
- Usar tóner no compatible y luego culpar al equipo por la calidad.
- Configurar escaneo a carpeta con una cuenta administradora.
- Abrir el puerto 9100 a toda la red sin segmentación.
- Ignorar el firmware y las credenciales por defecto de la impresora.

## 15. Seguridad y consideraciones profesionales

- Cambiar la contraseña de administración de la impresora y deshabilitar servicios no usados.
- Mantener el firmware actualizado y verificar la firma del fabricante.
- Segmentar impresoras en una VLAN de dispositivos cuando la infraestructura lo permita.
- Restringir el acceso a la página web de administración.
- Usar cuentas de servicio de mínimo privilegio para escaneo a carpeta.
- Proteger los documentos en la cola y borrar datos de trabajos confidenciales.
- Aplicar retención y borrado seguro en discos de impresoras antes de desecharlas.
- No conectar impresoras desconocidas a la red corporativa sin revisión.
- Respetar la privacidad: un escaneo a correo puede contener datos personales.
- Documentar cambios de IP, drivers y firmware con plan de reversión.

## 16. Documentación que debe producir el estudiante

- Inventario de impresoras con modelo, serie, IP, ubicación y responsable.
- Ficha de instalación con driver, puerto, cola y prueba.
- Registro de mantenimiento con contador y consumibles.
- Diagrama de flujo de impresión y ubicación de colas.
- Procedimiento de escaneo a carpeta con permisos.
- Plantilla de ticket para incidencias de impresión.
- Inventario de periféricos y docks.
- Informe de laboratorio con comandos y evidencias.

## 17. Glosario del módulo

| Término | Definición |
|---|---|
| Spooler | Servicio que administra la cola de impresión. |
| Cola | Lista de trabajos pendientes de una impresora. |
| Driver | Software que traduce el documento al lenguaje del dispositivo. |
| Puerto TCP/IP | Conexión de red a una impresora por dirección IP. |
| RAW 9100 | Protocolo habitual de impresión directa. |
| IPP | Internet Printing Protocol, normalmente puerto 631. |
| LPD | Line Printer Daemon, puerto 515. |
| MFP | Multifunctional Printer, equipo que imprime, escanea y copia. |
| ADF | Alimentador automático de documentos. |
| Tóner | Consumible en polvo de las impresoras láser. |
| Fusor | Unidad que fija el tóner con calor y presión. |
| Tambor | Fotoconductor que forma la imagen. |
| Mantenimiento preventivo | Tareas programadas para evitar fallas. |
| WIA | Windows Image Acquisition, interfaz de escaneo. |
| TWAIN | Interfaz estándar para escáneres. |
| SMB | Protocolo de compartición de archivos. |
| Escaneo a carpeta | Guardado directo en un recurso de red. |
| Firmware | Software interno del dispositivo. |
| Dock | Estación que amplía puertos y carga el portátil. |
| Periférico | Dispositivo externo conectado al equipo. |

## 18. Referencias oficiales

- [Administración de impresión en Windows](https://learn.microsoft.com/en-us/troubleshoot/windows-server/printing/printing-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Print Management PowerShell](https://learn.microsoft.com/powershell/module/printmanagement/) — Documentación oficial. Consultado: 2026-12-11.
- [Get-Printer](https://learn.microsoft.com/powershell/module/printmanagement/get-printer) — Documentación oficial. Consultado: 2026-12-11.
- [Add-Printer](https://learn.microsoft.com/powershell/module/printmanagement/add-printer) — Documentación oficial. Consultado: 2026-12-11.
- [Add-PrinterPort](https://learn.microsoft.com/powershell/module/printmanagement/add-printerport) — Documentación oficial. Consultado: 2026-12-11.
- [Print Spooler](https://learn.microsoft.com/windows/win32/printdocs/print-spooler) — Documentación oficial. Consultado: 2026-12-11.
- [Print Spooler](https://learn.microsoft.com/en-us/windows/win32/printdocs/print-spooler) — Documentación oficial. Consultado: 2026-12-11.
- [Windows Imaging Component y escaneo](https://learn.microsoft.com/windows/win32/wia/-wia-startpage) — Documentación oficial. Consultado: 2026-12-11.
- [Protección contra PrintNightmare (CVE-2021-34527)](https://msrc.microsoft.com/update-guide/vulnerability/CVE-2021-34527) — Documentación oficial. Consultado: 2026-12-11.
- [Solución de problemas de impresión en Windows Server](https://learn.microsoft.com/en-us/troubleshoot/windows-server/printing/troubleshoot-printing-and-best-practices) — Documentación oficial. Consultado: 2026-12-11.

## 19. Enlaces a módulos relacionados

- [Módulo 02 — Hardware y mantenimiento](../02-hardware-mantenimiento/README.md): componentes, limpieza y seguridad eléctrica.
- [Módulo 03 — Windows](../03-windows/README.md): servicios, drivers y administración del cliente.
- [Módulo 04 — Redes](../04-redes/README.md): IP, VLAN, puertos y diagnóstico.
- [Módulo 05 — Troubleshooting](../05-troubleshooting/README.md): método general de resolución.
- [Módulo 06 — Windows Server](../06-windows-server/README.md): roles, recursos compartidos y permisos.
- [Módulo 07 — Active Directory](../07-active-directory/README.md): cuentas de servicio y grupos.
- [Módulo 11 — Ciberseguridad](../11-ciberseguridad/README.md): firmware, segmentación e incidentes.
- [Módulo 15 — PowerShell y automatización](../15-powershell-automatizacion/README.md): scripts de inventario y colas.
- [Módulo 17 — Inventario de activos](../17-inventario-activos/README.md): registro de equipos y consumibles.
