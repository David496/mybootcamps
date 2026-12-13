# Módulo 08 — Microsoft 365: administración y soporte

**Duración estimada:** 24 horas (16 h de teoría y 8 h de laboratorio).
**Nivel:** Intermedio.
**Perfil objetivo:** Soporte TI N1/N2, administrador junior de Microsoft 365, técnico de mesa de ayuda.

## 1. Descripción del módulo

Microsoft 365 es la plataforma de productividad y colaboración en la nube más extendida en empresas de tamaño mediano. Reúne identidad, correo, archivos, reuniones, mensajería, dispositivos y aplicaciones de oficina bajo una misma suscripción. Para el soporte TI, esto significa que una parte importante de los incidentes ya no ocurre en un servidor local, sino en un tenant al que se accede desde cualquier red y dispositivo.

Este módulo enseña a administrar ese entorno con criterio operativo: crear y licenciar usuarios, operar Exchange Online y Outlook, dar soporte a Teams, SharePoint y OneDrive, comprender Intune y Entra ID, aplicar autenticación multifactor y resolver las incidencias más frecuentes de una empresa como Andes Soluciones S.A.C.

## 2. Introducción: por qué importa en el trabajo real

En Andes Soluciones S.A.C. trabajan 80 personas distribuidas en dos sedes. La empresa mantiene Active Directory en `andes.local` y un tenant de Microsoft 365 con el dominio público `andes.com.pe`. Los usuarios inician sesión con su cuenta de Microsoft 365, reciben correo en Exchange Online y colaboran en Teams y SharePoint. El área de TI recibe a diario solicitudes como:

- Un usuario nuevo necesita cuenta, buzón, licencia y acceso a Teams.
- Un trabajador dejó la empresa y hay que preservar su correo y sus archivos.
- Outlook no sincroniza o no recibe mensajes de un remitente externo.
- Un equipo de 12 personas necesita un buzón compartido y un calendario común.
- Un usuario perdió el teléfono con el que aprobaba el MFA.
- SharePoint muestra “Acceso denegado” a quien antes sí podía entrar.
- OneDrive lleva tres días “Procesando cambios”.

Cada uno de esos casos exige conocer el portal de administración, el servicio correcto, el comando de PowerShell adecuado y el límite de lo que soporte puede cambiar sin autorización. Este módulo cubre ese recorrido completo.

## 3. Objetivos de aprendizaje medibles

Al finalizar el módulo, el estudiante será capaz de:

1. Explicar la diferencia entre Microsoft 365 y una instalación tradicional de Office, y ubicar cada servicio en su portal de administración.
2. Crear usuarios, asignar licencias y verificar el estado de los servicios de un usuario sin generar licencias duplicadas ni errores de uso.
3. Administrar buzones de usuario, buzones compartidos, listas de distribución y calendarios compartidos en Exchange Online.
4. Configurar Outlook en Windows, web y móvil, y diagnosticar problemas de sincronización, envío y recepción.
5. Crear equipos y canales en Teams, aplicar permisos de reunión y resolver problemas de acceso y audio.
6. Administrar bibliotecas, permisos y versiones en SharePoint, y sincronizar OneDrive con equipos Windows.
7. Explicar el rol de Entra ID, Intune, MFA y las políticas de acceso condicional en la seguridad de las cuentas.
8. Ejecutar comandos de Exchange Online PowerShell y Microsoft Graph PowerShell para consultar y modificar usuarios, buzones y licencias.
9. Resolver, documentar y escalar incidencias comunes de Microsoft 365 con un método reproducible.
10. Aplicar mínimo privilegio, protección de datos y trazabilidad en todas las operaciones administrativas.

## 4. Conocimientos previos necesarios

- Windows 10/11 y Windows Server 2022: usuarios, grupos, servicios y rutas del sistema.
- Active Directory: unidades organizativas, grupos, DNS y autenticación (módulo 07).
- Redes: IPv4, DNS, DHCP, puertos y resolución de nombres (módulo 04).
- Navegación web, correo electrónico y uso de archivos compartidos.
- PowerShell básico: variables, tuberías, `Get-Command`, `Get-Help` (módulo 15).
- Conceptos de seguridad: contraseña, MFA, mínimo privilegio (módulo 11).

## 5. Alcance y límites del módulo

**Incluye:**

- Administración diaria de usuarios, licencias, correo, colaboración, dispositivos e identidad.
- Procedimientos de soporte N1/N2 reproducibles y comandos de solo lectura o cambio controlado.
- Diagnóstico de incidentes comunes y criterios de escalamiento.

**No incluye:**

- Precios, promociones ni asesoría de compra. Los importes cambian por país, moneda, contrato y canal; se consultan en el portal de Microsoft 365 o con el partner.
- Migraciones masivas desde Exchange on-premises, Google Workspace u otras plataformas.
- Diseño avanzado de redes, telefonía PSTN, cumplimiento legal y eDiscovery.
- Configuración de servidores de Exchange on-premises. El módulo asume un tenant en la nube y, cuando corresponde, identidad híbrida con Entra Connect.
- Recuperación de datos fuera de las herramientas nativas de retención y papelera.

## 6. Índice de lecciones

1. [Administración de licencias y usuarios](01-administracion-licencias-usuarios.md)
2. [Exchange Online y Outlook](02-exchange-outlook.md)
3. [Teams, SharePoint y OneDrive](03-teams-sharepoint-onedrive.md)
4. [Intune, Entra ID, MFA y seguridad](04-intune-entra-mfa-seguridad.md)
5. [Incidencias comunes y escalamiento](05-incidencias-comunes.md)
6. [Laboratorio integrador](LABORATORIO.md)

## 7. Mapa de contenidos

| Tema | Archivo | Resultado esperado |
|---|---|---|
| Tenant, planes, centro de administración, usuarios y licencias | [01-administracion-licencias-usuarios.md](01-administracion-licencias-usuarios.md) | Alta, cambio y baja de usuarios con licencia correcta |
| Exchange Online, Outlook, buzones compartidos, listas y calendarios | [02-exchange-outlook.md](02-exchange-outlook.md) | Buzón operativo y correo diagnosticado |
| Teams, canales, reuniones, SharePoint, bibliotecas, OneDrive | [03-teams-sharepoint-onedrive.md](03-teams-sharepoint-onedrive.md) | Colaboración y archivos con permisos correctos |
| Entra ID, MFA, acceso condicional, Intune y dispositivos | [04-intune-entra-mfa-seguridad.md](04-intune-entra-mfa-seguridad.md) | Cuenta y dispositivo protegidos |
| Catálogo de incidentes y escalamiento | [05-incidencias-comunes.md](05-incidencias-comunes.md) | Resolución documentada y derivación oportuna |
| Práctica integral sobre el tenant de prueba | [LABORATORIO.md](LABORATORIO.md) | Evidencias verificables de extremo a extremo |

## 8. Herramientas utilizadas y licenciamiento

| Herramienta | Uso | Requisito |
|---|---|---|
| Centro de administración de Microsoft 365 | Usuarios, licencias, grupos, dominios, informes | Rol administrativo adecuado |
| Centro de administración de Exchange | Buzones, listas, flujo de correo, permisos | Exchange Administrator o Recipient Management |
| Centro de administración de Teams | Equipos, políticas de reunión y mensajería | Teams Administrator |
| Centro de administración de SharePoint | Sitios, almacenamiento, uso compartido | SharePoint Administrator |
| Portal de Entra ID | Usuarios, grupos, roles, MFA, acceso condicional | Global Administrator, User Administrator o Security Administrator |
| Portal de Intune | Dispositivos, cumplimiento, configuración, aplicaciones | Intune Administrator |
| Outlook de Microsoft 365 | Cliente de correo de escritorio | Licencia con Exchange Online |
| PowerShell 7.x | Automatización y consultas masivas | Módulos ExchangeOnlineManagement y Microsoft.Graph |
| Navegador actualizado | Acceso a portales y Outlook web | Sin requisito especial |

Los nombres de los planes y las características incluidas dependen de la suscripción contratada. No se publican precios en este material: el costo varía por país, plazo, canal de compra y descuentos. La fuente válida es el portal de administración de la organización o el partner de licenciamiento.

## 9. Resumen de conceptos fundamentales

- **Tenant:** instancia dedicada de Microsoft 365 para una organización. Contiene usuarios, grupos, dominios, licencias y configuraciones.
- **Licencia (SKU):** derecho de uso de un conjunto de servicios. Se compone de *service plans* que pueden habilitarse o deshabilitarse individualmente.
- **Entra ID:** servicio de identidad en la nube. Autentica usuarios, registra dispositivos y aplica políticas de acceso.
- **Exchange Online:** servicio de correo. Alberga buzones, listas de distribución, contactos y flujo de correo.
- **Buzón compartido:** buzón sin contraseña propia; varios usuarios acceden mediante permisos. No consume licencia en el caso estándar, pero tiene límites.
- **Lista de distribución:** dirección que reenvía a varios destinatarios. No es un buzón y no guarda correo.
- **Grupo de Microsoft 365:** agrupa usuarios, buzón de grupo, sitio de SharePoint, calendario y archivos.
- **Teams:** plataforma de chat, reuniones y colaboración. Cada equipo respalda sus archivos en un sitio de SharePoint.
- **SharePoint:** repositorio de sitios y bibliotecas para el trabajo departamental.
- **OneDrive:** almacenamiento personal de cada usuario, sincronizable con Windows.
- **Intune:** administración de dispositivos y aplicaciones (MDM/MAM).
- **MFA:** segundo factor de autenticación. Reduce el impacto del robo de contraseñas.
- **Acceso condicional:** reglas que permiten o bloquean el acceso según usuario, dispositivo, ubicación, aplicación y riesgo.
- **Rol administrativo:** conjunto de permisos asignado a una cuenta. Debe otorgarse con mínimo privilegio.
- **UPN:** nombre principal de usuario, por ejemplo `ana.torres@andes.com.pe`.
- **SMTP:** protocolo de envío de correo. Los registros MX, SPF, DKIM y DMARC protegen la entrega.
- **Caché de Outlook (OST):** copia local del buzón para trabajar sin conexión y reducir latencia.

## 10. Arquitectura y mapa conceptual

```mermaid
flowchart TB
  subgraph Local["Red local - andes.local"]
    AD["AD DS<br/>SRV-DC01"]
    FS["Archivos<br/>SRV-FS01"]
    PRN["Impresión<br/>192.168.10.50"]
    PC["Equipos Windows 11"]
  end
  subgraph Cloud["Tenant Microsoft 365 - andes.com.pe"]
    ENTRA["Entra ID"]
    EXO["Exchange Online"]
    TEAMS["Teams"]
    SPO["SharePoint Online"]
    OD["OneDrive"]
    INTUNE["Intune"]
  end
  AD -->|"Entra Connect"| ENTRA
  ENTRA -->|"Autenticación"| EXO
  ENTRA --> TEAMS
  ENTRA --> SPO
  ENTRA --> OD
  ENTRA --> INTUNE
  PC -->|"HTTPS 443"| EXO
  PC -->|"HTTPS 443"| TEAMS
  PC -->|"HTTPS 443"| SPO
  PC -->|"HTTPS 443"| OD
  PC -->|"MDM"| INTUNE
  PC -->|"SMB"| FS
  PC -->|"TCP 9100 / IPP"| PRN
```

La identidad es el eje: si la cuenta o el dispositivo no cumplen la política, el acceso a los servicios se bloquea aunque la contraseña sea correcta. El soporte debe revisar primero identidad y licencia, después el servicio específico y por último el cliente o la red.

## 11. Procedimientos clave

| Procedimiento | Resultado | Lección |
|---|---|---|
| Crear usuario y asignar licencia | Cuenta operativa con buzón y servicios | [01](01-administracion-licencias-usuarios.md) |
| Convertir buzón en compartido al dar de baja | Correo preservado y accesible al equipo | [01](01-administracion-licencias-usuarios.md) |
| Crear buzón compartido y delegar FullAccess/SendAs | Buzón de área operativo | [02](02-exchange-outlook.md) |
| Recrear perfil de Outlook y verificar autodiscover | Cliente sincronizando | [02](02-exchange-outlook.md) |
| Crear equipo, canal y reunión con permisos | Colaboración lista | [03](03-teams-sharepoint-onedrive.md) |
| Corregir permisos de biblioteca SharePoint | Acceso restaurado con trazabilidad | [03](03-teams-sharepoint-onedrive.md) |
| Registrar usuario en MFA y revisar métodos | Cuenta protegida | [04](04-intune-entra-mfa-seguridad.md) |
| Revisar acceso condicional y dispositivo no compatible | Acceso restaurado o escalado | [04](04-intune-entra-mfa-seguridad.md) |
| Diagnosticar correo no recibido con message trace | Causa identificada | [05](05-incidencias-comunes.md) |

## 12. Escenarios empresariales que cubre

1. **Alta de nuevo empleado:** cuenta, licencia, buzón, equipo, MFA y accesos a SharePoint.
2. **Baja de empleado:** bloqueo de inicio de sesión, conversión de buzón, transferencia de OneDrive y retiro de licencia.
3. **Buzón compartido para un área:** `soporte@andes.com.pe` con tres técnicos y permiso de envío como el buzón.
4. **Lista de distribución:** `avisos-ti@andes.com.pe` para comunicaciones internas.
5. **Calendario compartido:** agenda de reuniones del área comercial con permisos de lectura y edición.
6. **Outlook no recibe correos:** diagnóstico de cuota, reglas, correo no deseado, message trace y conectividad.
7. **Usuario sin acceso a Teams:** licencia, membresía, política, cliente y caché.
8. **Acceso denegado en SharePoint:** permisos directos, herencia, grupo, enlace de uso compartido o política de acceso.
9. **OneDrive no sincroniza:** estado del cliente, espacio, nombre de archivo inválido, conflicto o bloqueo de directiva.
10. **Pérdida de teléfono con MFA:** restablecimiento de métodos con verificación de identidad y registro de auditoría.
11. **Inicio de sesión sospechoso:** revisión de sign-in logs, revocación de sesiones, cambio de contraseña y escalamiento.
12. **Equipo no compatible con Intune:** cumplimiento, cifrado, antivirus, versión de sistema y acceso condicional.

## 13. Diagnóstico y solución de problemas

```mermaid
flowchart TD
  A["Usuario reporta falla"] --> B{"¿Puede iniciar sesión?"}
  B -->|No| C["Revisar cuenta, contraseña, bloqueo, licencia y MFA"]
  B -->|Sí| D{"¿Falla un solo servicio o todos?"}
  D -->|Uno| E["Revisar licencia, permisos, cliente y estado del servicio"]
  D -->|Todos| F["Revisar red, DNS, proxy, dispositivo y estado del tenant"]
  C --> G["Aplicar corrección y verificar con el usuario"]
  E --> G
  F --> G
  G --> H["Documentar causa, acción y evidencia"]
```

Preguntas iniciales obligatorias: ¿desde qué dispositivo y red ocurre?, ¿a todos los usuarios o a uno?, ¿desde cuándo?, ¿hay un mensaje de error exacto?, ¿cambió algo (contraseña, equipo, licencia, permiso)? La respuesta evita horas de prueba y error.

## 14. Errores frecuentes

- Asignar una licencia sin configurar el país/región del usuario; la asignación falla por ubicación de uso.
- Dar Global Administrator a cuentas de uso diario en lugar de roles específicos.
- Crear un buzón compartido y asignarle licencia innecesariamente, o al contrario, necesitar archivo legal y no tenerla.
- Confundir “Enviar como” (SendAs) con “Enviar en nombre de” (SendOnBehalf).
- Eliminar un usuario antes de respaldar o transferir su OneDrive y su buzón.
- Desactivar MFA a un usuario para “resolver rápido” un problema, debilitando la seguridad.
- Compartir un sitio de SharePoint con “Todo el mundo” en lugar de un grupo interno.
- Sincronizar una biblioteca completa con OneDrive cuando solo se necesitan unos archivos.
- Reiniciar el equipo del usuario sin revisar antes el estado del cliente y los registros.
- Cambiar políticas globales para resolver el caso de una persona.

## 15. Seguridad y consideraciones profesionales

- Aplicar **mínimo privilegio**: roles administrativos temporales y cuentas separadas para administración.
- Verificar la identidad del solicitante antes de restablecer MFA, contraseña o permisos, según el procedimiento interno.
- No desactivar MFA, acceso condicional ni antivirus como solución permanente.
- No enviar contraseñas por correo ni chat. Usar el restablecimiento seguro o un gestor de contraseñas corporativo.
- Revisar los registros de auditoría de Entra ID y del centro de cumplimiento ante cambios sensibles.
- Proteger la información personal y respetar la retención legal; no borrar buzones con conservación activa.
- Documentar toda excepción con aprobación, justificación y fecha de revisión.
- Mantener actualizado el inventario de licencias y dispositivos; las licencias sin uso cuestan dinero y las cuentas sin control son riesgo.

## 16. Documentación que debe producir el estudiante

- Ficha de alta de usuario con rol, licencia, grupos, buzón y fecha de inicio.
- Checklist de baja con evidencia de bloqueo, conversión de buzón y transferencia de archivos.
- Inventario de buzones compartidos y listas de distribución con responsables.
- Matriz de permisos de SharePoint por sitio y grupo.
- Registro de dispositivos Intune con estado de cumplimiento.
- Plantilla de ticket para incidentes de Microsoft 365.
- Diagrama del tenant y del flujo de identidad.
- Informe final del laboratorio con comandos, salidas y conclusiones.

## 17. Glosario del módulo

| Término | Definición |
|---|---|
| Tenant | Instancia de Microsoft 365 de una organización. |
| SKU | Identificador de una licencia o plan comercial. |
| Service plan | Servicio individual incluido en una licencia. |
| UPN | Nombre principal de usuario para iniciar sesión. |
| Alias | Dirección adicional que entrega en el mismo buzón. |
| Buzón compartido | Buzón de área sin credenciales propias. |
| Lista de distribución | Dirección que distribuye correo a varios destinatarios. |
| Grupo de Microsoft 365 | Grupo con buzón, sitio, archivos y calendario. |
| Equipo de Teams | Espacio de colaboración con canales y archivos. |
| Canal | Subespacio dentro de un equipo para un tema o proyecto. |
| Sitio de SharePoint | Colección de bibliotecas, listas y páginas. |
| Biblioteca | Contenedor de archivos con versiones y permisos. |
| OneDrive | Almacenamiento personal del usuario en la nube. |
| Entra ID | Servicio de identidad y autenticación en la nube. |
| MFA | Autenticación multifactor. |
| Acceso condicional | Política que evalúa señales para permitir o bloquear acceso. |
| Intune | Administración de dispositivos y aplicaciones. |
| MDM | Mobile Device Management, gestión de dispositivos. |
| MAM | Mobile Application Management, gestión de aplicaciones. |
| Autodiscover | Servicio que configura automáticamente el cliente de correo. |
| OST | Archivo de caché local de Outlook. |
| Message trace | Rastreo del recorrido de un mensaje en Exchange Online. |
| Licencia de uso | Derecho a usar un servicio mientras la suscripción esté activa. |

## 18. Referencias oficiales

- [Microsoft 365: documentación para administradores](https://learn.microsoft.com/microsoft-365/) — Documentación oficial. Consultado: 2026-12-11.
- [Centro de administración de Microsoft 365](https://learn.microsoft.com/microsoft-365/admin/admin-overview/admin-center-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Suscripciones y licencias](https://learn.microsoft.com/microsoft-365/commerce/licenses/subscriptions-and-licenses) — Documentación oficial. Consultado: 2026-12-11.
- [Exchange Online](https://learn.microsoft.com/exchange/exchange-online) — Documentación oficial. Consultado: 2026-12-11.
- [Información general de Microsoft Teams](https://learn.microsoft.com/microsoftteams/teams-overview) — Documentación oficial. Consultado: 2026-12-11.
- [SharePoint Online](https://learn.microsoft.com/sharepoint/sharepoint-online) — Documentación oficial. Consultado: 2026-12-11.
- [OneDrive](https://learn.microsoft.com/onedrive/onedrive) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Entra ID](https://learn.microsoft.com/entra/identity/) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Intune](https://learn.microsoft.com/mem/intune/) — Documentación oficial. Consultado: 2026-12-11.
- [Exchange Online PowerShell](https://learn.microsoft.com/powershell/exchange/exchange-online-powershell) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Graph PowerShell](https://learn.microsoft.com/powershell/microsoftgraph/overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Graph REST API](https://learn.microsoft.com/graph/overview) — Documentación oficial. Consultado: 2026-12-11.

## 19. Enlaces a módulos relacionados

- [Módulo 03 — Windows](../03-windows/README.md): cliente, perfiles y solución de problemas del sistema operativo.
- [Módulo 04 — Redes](../04-redes/README.md): DNS, DHCP, puertos y conectividad.
- [Módulo 06 — Windows Server](../06-windows-server/README.md): servidores, roles y administración.
- [Módulo 07 — Active Directory](../07-active-directory/README.md): identidad on-premises y sincronización.
- [Módulo 09 — Linux](../09-linux/README.md): alternativas de correo y colaboración.
- [Módulo 11 — Ciberseguridad](../11-ciberseguridad/README.md): phishing, incidentes y respuesta.
- [Módulo 15 — PowerShell y automatización](../15-powershell-automatizacion/README.md): scripting aplicado.
- [Módulo 19 — Telefonía y colaboración](../19-telefonia-colaboracion/README.md): voz, reuniones y PSTN.
