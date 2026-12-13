# Módulo 07 — Active Directory: identidad, dominio y políticas

Este módulo introduce Active Directory Domain Services (AD DS) y el modelo de identidad centralizada de Windows. Cubre dominios, bosques, unidades organizativas, controladores de dominio, DNS integrado, usuarios, grupos, ciclo de vida de cuentas, políticas de contraseñas, GPO, delegación, Kerberos, LDAP y una introducción a Microsoft Entra ID. El escenario es el dominio **andes.local** de Andes Soluciones S.A.C.

## 1. Introducción

En una empresa sin directorio, cada equipo tiene sus cuentas locales y cada usuario acumula contraseñas distintas. Cuando alguien cambia de área, nadie sabe con certeza a qué carpetas tiene acceso. Cuando un empleado sale de la empresa, su cuenta local sigue activa en algún servidor olvidado. Active Directory resuelve ese problema al centralizar identidades, autenticación y autorización.

Para el soporte técnico, AD es el corazón de la operación diaria: restablecer contraseñas, desbloquear cuentas, unir equipos al dominio, crear usuarios, asignar grupos, aplicar políticas y diagnosticar por qué un usuario no puede iniciar sesión. Un técnico que no entiende AD trabaja a ciegas.

Este módulo construye un dominio funcional de laboratorio: **SRV-DC01** (`192.168.10.10`) se promueve a controlador de dominio de `andes.local`, se integra DNS, se crean unidades organizativas, usuarios y grupos, se aplican GPO y se delega administración. El servidor de archivos **SRV-FS01** (`192.168.10.11`), construido en el módulo 06, se une al dominio y recibe permisos mediante grupos.

## 2. Objetivos de aprendizaje

Al terminar el módulo, el estudiante podrá:

1. Explicar qué es Active Directory y qué problemas resuelve en una empresa.
2. Distinguir bosque, árbol, dominio, unidad organizativa y sitio.
3. Instalar AD DS y promover un servidor a controlador de dominio con DNS integrado.
4. Verificar la salud del dominio con `dcdiag`, `repadmin` y consultas DNS.
5. Crear y administrar unidades organizativas, usuarios, grupos y equipos.
6. Aplicar el modelo de grupos global, universal y local de dominio.
7. Ejecutar el ciclo de vida de una cuenta: alta, cambio, baja, bloqueo y reseteo.
8. Configurar políticas de contraseñas y bloqueo de cuentas.
9. Crear, enlazar y verificar GPO, incluidas restricciones y mapeo de unidades.
10. Delegar administración sin conceder privilegios excesivos.
11. Explicar la autenticación Kerberos, la consulta LDAP y el uso de `klist`.
12. Reconocer el papel de Microsoft Entra ID en un escenario híbrido.

## 3. Conocimientos previos

- Módulo [`06-windows-server`](../06-windows-server/README.md) completo o equivalente.
- Configuración de IP, DNS, nombres y unión al dominio.
- PowerShell básico y manejo de objetos.
- Fundamentos de redes: puertos, resolución de nombres y hora.
- Nociones de permisos NTFS y SMB.
- Lectura de eventos de Windows.

No se requiere experiencia previa con Active Directory, pero sí disciplina para trabajar en un laboratorio aislado.

## 4. Alcance y límites

**Incluye:** conceptos de AD DS, instalación de un dominio, DNS integrado, controladores de dominio, OU, usuarios, grupos, equipos, políticas de contraseñas, GPO, delegación, Kerberos, LDAP, ciclo de vida y panorama de Entra ID.

**No incluye:** diseño multipropósito de bosques, confianzas entre organizaciones, AD FS, Certificate Services (PKI), Exchange Server, Microsoft 365 completo, implementación productiva de Entra Connect, Microsoft Entra Domain Services, recuperación de desastres avanzada de AD ni auditoría forense.

**Límite:** el laboratorio crea un dominio nuevo en una red aislada. No se debe promover un servidor de producción ni crear un dominio con el mismo nombre que uno existente. Un dominio mal eliminado deja dependencias en DNS, equipos y credenciales.

## 5. Índice de lecciones

1. [Conceptos de dominio, DNS y controladores de dominio](01-conceptos-dominio-dns-controladores.md)
2. [Usuarios, grupos, OU y ciclo de vida](02-usuarios-grupos-ou-ciclo-vida.md)
3. [GPO, delegación, Kerberos y Entra ID](03-gpo-delegacion-kerberos-entra.md)
4. [Laboratorio del módulo](LABORATORIO.md)

## 6. Mapa de contenidos

| Tema | Archivo | Resultado esperado |
|---|---|---|
| AD DS, bosque, dominio, OU, DC, DNS, replicación, FSMO | [01-conceptos-dominio-dns-controladores.md](01-conceptos-dominio-dns-controladores.md) | Dominio `andes.local` operativo y verificado |
| Usuarios, grupos, alcance, OU, alta/baja, contraseñas, bloqueo | [02-usuarios-grupos-ou-ciclo-vida.md](02-usuarios-grupos-ou-ciclo-vida.md) | Usuarios y grupos creados con ciclo de vida definido |
| GPO, mapeo de unidades, delegación, Kerberos, LDAP, Entra | [03-gpo-delegacion-kerberos-entra.md](03-gpo-delegacion-kerberos-entra.md) | Políticas aplicadas, delegación probada y autenticación verificada |
| Práctica integral de dominio | [LABORATORIO.md](LABORATORIO.md) | Dominio documentado, cliente unido y GPO funcionando |

## 7. Herramientas y licenciamiento

| Herramienta | Uso | Licenciamiento |
|---|---|---|
| Windows Server 2022/2025 Evaluation | Controlador de dominio de laboratorio | Evaluación de 180 días |
| AD DS y DNS Server | Roles de dominio | Incluidos en Windows Server |
| RSAT | Administración desde Windows 10/11 | Gratuito |
| Active Directory Users and Computers | Gestión de objetos | Incluido en RSAT |
| Active Directory Administrative Center | Administración gráfica moderna | Incluido en RSAT |
| GPMC | Gestión de directivas de grupo | Incluido en RSAT |
| PowerShell `ActiveDirectory` | Automatización | Incluido con RSAT/AD DS |
| `dsacls`, `dcdiag`, `repadmin`, `nltest` | Diagnóstico | Incluidos en Windows Server/RSAT |
| Microsoft Entra ID | Identidad en la nube | Planes gratuitos y de pago según función |

AD DS no requiere una licencia adicional por dominio; se licencia Windows Server por núcleos y CAL. Las funciones de Entra ID (Conditional Access, PIM, Identity Protection) requieren planes P1/P2. El laboratorio no necesita suscripción de Entra; el tema se trata de forma conceptual.

## 8. Resumen de conceptos fundamentales

- **Directorio:** base de datos jerárquica de objetos (usuarios, equipos, grupos, OU).
- **Dominio:** límite de autenticación y administración. En el curso: `andes.local`.
- **Bosque:** conjunto de dominios que comparten esquema y configuración; el límite de seguridad de AD.
- **Árbol:** dominios con un espacio de nombres contiguo, por ejemplo `andes.local` y `sede.andes.local`.
- **OU (Organizational Unit, unidad organizativa):** contenedor para organizar objetos y delegar administración o aplicar GPO.
- **Controlador de dominio (DC):** servidor que autentica y replica la base de datos de AD.
- **DNS integrado:** zona DNS almacenada en AD y replicada entre DC; imprescindible para localizar servicios.
- **FSMO:** cinco roles de operaciones maestras que evitan conflictos en AD.
- **GPO:** objeto de directiva de grupo que configura equipos y usuarios.
- **Kerberos:** protocolo de autenticación basado en tickets, usado por defecto en AD.
- **LDAP:** protocolo de consulta y modificación del directorio.
- **Entra ID:** servicio de identidad en la nube de Microsoft, distinto de AD DS pero integrable.

## 9. Arquitectura del escenario

```mermaid
flowchart TB
  subgraph FOREST["Bosque andes.local"]
    subgraph DOM["Dominio andes.local"]
      DC["SRV-DC01<br/>AD DS + DNS<br/>192.168.10.10"]
      FS["SRV-FS01<br/>Servidor de archivos<br/>192.168.10.11"]
      subgraph OU["OU=Andes"]
        U["OU=Usuarios<br/>Finanzas, Ventas, TI"]
        G["OU=Grupos<br/>Globales y locales de dominio"]
        C["OU=Equipos<br/>CL01, CL02"]
        S["OU=Servidores<br/>SRV-FS01"]
      end
    end
  end
  CL["CL01<br/>Windows 10/11<br/>192.168.10.50"] -->|"Kerberos 88 / LDAP 389"| DC
  CL -->|"SMB 445"| FS
  FS -->|"Autenticación y DNS"| DC
  DC -.->|"Sincronización opcional"| ENTRA["Microsoft Entra ID"]
```

Un solo DC es suficiente para el laboratorio, pero no para producción: sin un segundo DC, la pérdida del servidor deja el dominio sin autenticación. En un despliegue real se agregan al menos dos DC por sede o por sitio, se configuran sitios y se supervisa la replicación.

## 10. Procedimientos clave

| Procedimiento | Comando o herramienta | Lección |
|---|---|---|
| Instalar AD DS | `Install-WindowsFeature AD-Domain-Services` | [01](01-conceptos-dominio-dns-controladores.md) |
| Crear un bosque | `Install-ADDSForest -DomainName andes.local` | [01](01-conceptos-dominio-dns-controladores.md) |
| Agregar un DC | `Install-ADDSDomainController` | [01](01-conceptos-dominio-dns-controladores.md) |
| Verificar el dominio | `dcdiag`, `repadmin /replsummary` | [01](01-conceptos-dominio-dns-controladores.md) |
| Crear una OU | `New-ADOrganizationalUnit` | [02](02-usuarios-grupos-ou-ciclo-vida.md) |
| Crear un usuario | `New-ADUser` | [02](02-usuarios-grupos-ou-ciclo-vida.md) |
| Crear un grupo | `New-ADGroup` | [02](02-usuarios-grupos-ou-ciclo-vida.md) |
| Restablecer contraseña | `Set-ADAccountPassword` | [02](02-usuarios-grupos-ou-ciclo-vida.md) |
| Desbloquear cuenta | `Unlock-ADAccount` | [02](02-usuarios-grupos-ou-ciclo-vida.md) |
| Crear y enlazar GPO | `New-GPO`, `New-GPLink` | [03](03-gpo-delegacion-kerberos-entra.md) |
| Verificar políticas | `gpresult /r`, `gpresult /h` | [03](03-gpo-delegacion-kerberos-entra.md) |
| Revisar tickets Kerberos | `klist` | [03](03-gpo-delegacion-kerberos-entra.md) |
| Consultar LDAP | `Get-ADUser -LDAPFilter` | [03](03-gpo-delegacion-kerberos-entra.md) |

## 11. Escenarios empresariales que cubre

- Un usuario no puede iniciar sesión porque su cuenta está bloqueada.
- Un empleado nuevo necesita cuenta, correo, grupos y acceso a carpetas.
- Un usuario cambia de Finanzas a Ventas y debe perder el acceso anterior.
- Un empleado sale de la empresa y su cuenta debe deshabilitarse de inmediato.
- Un equipo nuevo debe unirse al dominio y ubicarse en la OU correcta.
- Una GPO debe mapear la unidad `F:` solo para Finanzas.
- Soporte N1 debe poder restablecer contraseñas sin ser administrador de dominio.
- Un usuario recibe "no puede acceder a este recurso" a pesar de estar en el grupo.
- El dominio presenta errores de replicación o de DNS.
- La empresa evalúa sincronizar usuarios con Microsoft 365.

## 12. Diagnóstico y solución de problemas

| Síntoma | Comprobación inicial | Causa probable | Lección |
|---|---|---|---|
| No inicia sesión | `Get-ADUser`, `Search-ADAccount -LockedOut` | Cuenta bloqueada, deshabilitada o contraseña vencida | [02](02-usuarios-grupos-ou-ciclo-vida.md) |
| No encuentra el dominio | `nltest /dsgetdc:andes.local`, DNS | DNS mal configurado | [01](01-conceptos-dominio-dns-controladores.md) |
| GPO no se aplica | `gpresult /r`, `Get-GPLink` | Filtrado, herencia o enlace incorrecto | [03](03-gpo-delegacion-kerberos-entra.md) |
| Unidad mapeada no aparece | `gpresult`, evento 4016/4098 | GPP, targeting o sesión sin actualizar | [03](03-gpo-delegacion-kerberos-entra.md) |
| Error de Kerberos | `klist`, `w32tm /query /status` | Hora, SPN o contraseña de equipo | [03](03-gpo-delegacion-kerberos-entra.md) |
| La replicación falla | `repadmin /replsummary` | Red, DNS, firewall o DC apagado | [01](01-conceptos-dominio-dns-controladores.md) |
| El equipo no se une | `Test-ComputerSecureChannel`, DNS | Nombre duplicado, credenciales u OU | [02](02-usuarios-grupos-ou-ciclo-vida.md) |
| No puede restablecer contraseña | Delegación en OU, `Get-Acl` | Permiso insuficiente | [03](03-gpo-delegacion-kerberos-entra.md) |

## 13. Errores frecuentes

1. Crear el dominio con un nombre que no se controla o que ya existe en la red.
2. Configurar el DNS del DC apuntando a un servidor público.
3. Instalar AD DS en un DC sin IP estática.
4. Crear usuarios directamente en el contenedor `Users` en lugar de OU organizadas.
5. Asignar permisos a usuarios en lugar de grupos.
6. Usar grupos globales para permisos de recursos cuando corresponde un local de dominio.
7. Delegar "control total" en la raíz del dominio.
8. Aplicar políticas de contraseña a una OU esperando que afecten cuentas de dominio.
9. No documentar el ciclo de vida de bajas.
10. Olvidar la contraseña de DSRM o no probar la recuperación.
11. Deshabilitar la papelera de reciclaje de AD y no poder restaurar objetos.
12. Sincronizar con Entra ID sin revisar UPN, dominios verificados y licencias.

## 14. Seguridad y consideraciones profesionales

- El dominio es el límite de seguridad: comprometer una cuenta de administrador de dominio compromete toda la organización.
- Aplicar mínimo privilegio y separar cuentas: usuario diario, soporte, administrador de servidores y administrador de dominio.
- No delegar permisos en la raíz del dominio si basta una OU.
- Proteger las cuentas privilegiadas con contraseñas largas, MFA cuando aplique y estaciones de administración dedicadas.
- Auditar inicios de sesión fallidos, bloqueos, cambios de grupos y modificaciones de GPO.
- Mantener el DSRM documentado y protegido.
- Habilitar la papelera de reciclaje de AD antes de necesitarla.
- Revisar la pertenencia a Domain Admins, Enterprise Admins y Schema Admins.
- No incluir contraseñas en scripts, CSV, tickets ni documentación.
- Tratar Entra ID como un límite de seguridad distinto: un administrador global en la nube no es lo mismo que un administrador de dominio local.

## 15. Documentación que debe producir el estudiante

- Diagrama del bosque, dominio, sitios y OU.
- Ficha de SRV-DC01 con IP, DNS, DSRM y roles FSMO.
- Inventario de usuarios, grupos y OU con propósito.
- Matriz de delegación: quién puede hacer qué y sobre qué OU.
- Política de contraseñas y bloqueo, con justificación.
- Catálogo de GPO con enlace, filtro y responsable.
- Procedimiento de alta, cambio y baja de usuario.
- Evidencia de `dcdiag`, `repadmin`, `gpresult` y `klist`.
- Plan de recuperación de AD y prueba de restauración de un objeto.

## 16. Glosario del módulo

| Término | Definición |
|---|---|
| AD DS | Active Directory Domain Services, servicio de directorio de Windows Server. |
| Árbol | Conjunto de dominios con espacio de nombres contiguo. |
| Bosque | Límite de seguridad y conjunto de dominios que comparten esquema. |
| DC | Domain Controller, controlador de dominio. |
| DN | Distinguished Name, ruta completa de un objeto en el directorio. |
| DSRM | Directory Services Restore Mode, modo de restauración de AD. |
| FSMO | Flexible Single Master Operations, roles de operaciones maestras. |
| GC | Global Catalog, catálogo global de AD. |
| GPO | Group Policy Object, objeto de directiva de grupo. |
| Kerberos | Protocolo de autenticación por tickets. |
| LDAP | Lightweight Directory Access Protocol, protocolo de consulta al directorio. |
| OU | Organizational Unit, unidad organizativa. |
| PSO | Password Settings Object, política de contraseña específica. |
| SID | Security Identifier, identificador único de seguridad. |
| SPN | Service Principal Name, nombre de servicio para Kerberos. |
| UPN | User Principal Name, nombre de inicio de sesión con formato correo. |
| Entra ID | Servicio de identidad en la nube de Microsoft. |

## 17. Referencias oficiales

- [Active Directory Domain Services overview](https://learn.microsoft.com/es-es/windows-server/identity/ad-ds/get-started/virtual-dc/active-directory-domain-services-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Install Active Directory Domain Services](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/deploy/install-active-directory-domain-services--level-100-) — Documentación oficial. Consultado: 2026-12-11.
- [DNS and AD DS](https://learn.microsoft.com/es-es/windows-server/identity/ad-ds/plan/dns-and-ad-ds) — Documentación oficial. Consultado: 2026-12-11.
- [Understand FSMO roles](https://learn.microsoft.com/es-es/windows-server/identity/ad-ds/manage/understand-fsmo-roles) — Documentación oficial. Consultado: 2026-12-11.
- [New-ADUser](https://learn.microsoft.com/es-es/powershell/module/activedirectory/new-aduser) — Documentación oficial. Consultado: 2026-12-11.
- [New-ADGroup](https://learn.microsoft.com/es-es/powershell/module/activedirectory/new-adgroup) — Documentación oficial. Consultado: 2026-12-11.
- [New-GPO](https://learn.microsoft.com/es-es/powershell/module/grouppolicy/new-gpo) — Documentación oficial. Consultado: 2026-12-11.
- [Kerberos authentication overview](https://learn.microsoft.com/es-es/windows-server/security/kerberos/kerberos-authentication-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Entra ID overview](https://learn.microsoft.com/es-es/entra/fundamentals/whatis) — Documentación oficial. Consultado: 2026-12-11.
- [Hybrid identity](https://learn.microsoft.com/es-es/entra/identity/hybrid/connect/whatis-hybrid-identity) — Documentación oficial. Consultado: 2026-12-11.

## 18. Enlaces a módulos relacionados

- [Módulo 06 — Windows Server](../06-windows-server/README.md)
- [Módulo 04 — Redes](../04-redes/README.md)
- [Módulo 08 — Microsoft 365](../08-microsoft-365/README.md)
- [Módulo 11 — Ciberseguridad](../11-ciberseguridad/README.md)
- [Módulo 13 — Servidores y respaldos](../13-servidores-respaldos/README.md)
- [Módulo 15 — PowerShell y automatización](../15-powershell-automatizacion/README.md)
