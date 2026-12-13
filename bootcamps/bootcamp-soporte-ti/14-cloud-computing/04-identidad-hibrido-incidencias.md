# 04 — Identidad, integración híbrida e incidencias

## Introducción

En cloud, la identidad es el control de acceso principal. Si un usuario puede autenticarse, hereda permisos sobre correo, archivos, aplicaciones y recursos. Si la identidad se compromete, el atacante no necesita entrar a la oficina. Andes Soluciones S.A.C. mantiene Active Directory en `andes.local` y Microsoft 365 en la nube; integrar ambos mundos sin duplicar cuentas ni romper el acceso es la base de una operación híbrida confiable.

## Objetivos de la lección

Al terminar, el estudiante podrá:

1. Diferenciar Active Directory Domain Services de Microsoft Entra ID.
2. Explicar los métodos de autenticación híbrida: PHS, PTA y federación.
3. Describir el rol de Entra Connect y Cloud Sync.
4. Aplicar MFA, acceso condicional y mínimo privilegio.
5. Diagnosticar fallos de inicio de sesión y de sincronización.
6. Diagnosticar una VM cloud inaccesible y una VPN caída.
7. Ejecutar un runbook de cuenta comprometida.
8. Documentar identidades, roles y lecciones aprendidas.

## 1. Active Directory versus Entra ID

| Aspecto | AD DS (`andes.local`) | Microsoft Entra ID |
|---|---|---|
| Naturaleza | Directorio jerárquico LDAP | Directorio cloud basado en HTTP/API |
| Autenticación | Kerberos, NTLM | OAuth 2.0, SAML, WS-Federation, OpenID Connect |
| Unidad | Dominio, OU, sitio | Tenant, usuarios, grupos, aplicaciones |
| Políticas | GPO | Acceso condicional, políticas de identidad |
| Equipos | Unión al dominio | Registro/unión a Entra ID |
| Protocolo de consulta | LDAP 389/636 | Microsoft Graph/HTTPS 443 |
| Administración | RSAT, PowerShell AD | Portal, Graph PowerShell, CLI |

Entra ID **no es** un controlador de dominio en la nube. No reemplaza GPO ni Kerberos para servidores locales. Lo que hace es autenticar identidades y autorizar acceso a servicios cloud y aplicaciones integradas.

## 2. Identidades y licencias

En el tenant de Andes:

- **Usuarios cloud-only:** cuentas administrativas y de servicio que no existen en AD.
- **Usuarios sincronizados:** empleados creados en AD y replicados a Entra ID.
- **Grupos sincronizados:** grupos de seguridad de AD que se usan para licencias y acceso.
- **Grupos cloud-only:** grupos creados en Entra ID para aplicaciones o proyectos.
- **Invitados (B2B):** proveedores o colaboradores externos.

Las licencias se asignan por usuario o por grupo. Una cuenta sin licencia puede iniciar sesión pero no acceder a Microsoft 365. Antes de restablecer contraseñas o cambiar roles, verificar:

```powershell
Connect-MgGraph -Scopes "User.Read.All","Directory.Read.All"
Get-MgUser -UserId "usuario@andes.com.pe" |
  Select-Object DisplayName, UserPrincipalName, AccountEnabled, UserType
Get-MgUserLicenseDetail -UserId "usuario@andes.com.pe" |
  Select-Object ServicePlans
```

La consulta requiere Microsoft Graph PowerShell y permisos delegados. En producción se usa una cuenta de solo lectura para soporte y se registra cada consulta.

## 3. Autenticación híbrida

### Password Hash Synchronization (PHS)

Entra Connect sincroniza un hash del hash de la contraseña. La autenticación ocurre en Entra ID, no en la sede. Ventajas: simple, resistente a caídas de red local, permite filtrar cuentas. Consideración: el hash sincronizado debe tratarse como material sensible; se protege con controles del tenant.

### Pass-through Authentication (PTA)

Entra ID valida la contraseña contra AD mediante agentes instalados en la red local. No se sincronizan hashes de contraseña. Ventaja: la política de contraseñas local se aplica en tiempo real. Riesgo: si los agentes no tienen conectividad, la autenticación falla.

### Federación (AD FS)

Entra ID redirige la autenticación a un servicio de federación local. Permite políticas y escenarios avanzados, pero agrega infraestructura crítica y certificados que deben renovarse. Para muchas organizaciones es más complejo de operar que PHS o PTA.

| Método | Autenticación | Dependencia local | Complejidad | Recomendación |
|---|---|---|---|---|
| PHS | En Entra ID | Baja | Baja | Opción por defecto para PYME |
| PTA | En AD local vía agente | Alta | Media | Cuando no se permite sincronizar hashes |
| Federación | En AD FS | Muy alta | Alta | Requisito específico o legado |

### Entra Connect y Cloud Sync

**Entra Connect Sync** es el motor clásico: se instala en un servidor miembro, sincroniza objetos y admite escritura de contraseñas, dispositivos y Exchange híbrido. **Cloud Sync** es un agente más liviano, útil para bosques múltiples o escenarios simples; su soporte de características es menor.

En Andes se propone:

```text
SRV-SYNC01 (192.168.10.13, miembro del dominio)
  └── Entra Connect Sync en modo staging inicial
        ├── Conector AD DS: andes.local
        ├── Conector Entra ID: andes.onmicrosoft.com
        └── PHS + Seamless SSO
```

El servidor de sincronización no debe ser el único controlador de dominio ni exponerse a Internet. La cuenta de conector de AD debe tener permisos mínimos de replicación, no ser administrador de dominio. Se documenta el ancla de origen (`objectGUID`/`ms-DS-ConsistencyGuid`) y el filtrado por OU.

## 4. Sincronización: operación y diagnóstico

```powershell
# Estado del programador
Get-ADSyncScheduler |
  Format-List SyncCycleEnabled, CurrentlyEffectiveSyncCycleInterval,
  NextSyncCyclePolicyType, NextSyncCycleStartTimeInUTC, MaintenanceEnabled

# Forzar una sincronización delta (solo cambios)
Start-ADSyncSyncCycle -PolicyType Delta

# Sincronización completa (usar con autorización; puede tardar)
Start-ADSyncSyncCycle -PolicyType Initial

# Pausar el ciclo durante un mantenimiento
Set-ADSyncScheduler -SyncCycleEnabled $false
Set-ADSyncScheduler -SyncCycleEnabled $true
```

El ciclo delta por defecto es de 30 minutos. `Start-ADSyncSyncCycle` debe devolver `Success`; si devuelve un error, revisar el servicio `ADSync`, la conectividad y los eventos. Una sincronización completa no se ejecuta “para ver si arregla” sin entender el impacto: puede provocar cambios masivos y consumir tiempo.

### Causas frecuentes de fallo

| Síntoma | Causa probable | Comprobación |
|---|---|---|
| Los cambios de AD no llegan a la nube | Servicio detenido, credenciales expiradas | `Get-ADSyncScheduler`, servicios, eventos |
| Error de autenticación del conector | Contraseña de cuenta de servicio cambiada | Consola de Entra Connect y eventos del servicio |
| Objetos desaparecen o duplican | Filtrado, ancla de origen, coincidencia | Reglas de sincronización, `objectGUID` |
| Error de TLS/proxy | Firewall o proxy bloquea endpoints | `Test-NetConnection`, logs de conectividad |
| Sincronización lenta | Volumen, SQL, antivirus | Rendimiento del servidor, tamaño del conector |
| Contraseña writeback falla | Permisos o licencia | Configuración de SSPR, permisos de cuenta |

Los logs se revisan en el visor de eventos y en la consola de Entra Connect. Para soporte de primer nivel, se documenta la hora del último ciclo exitoso y el identificador del objeto afectado antes de escalar.

## 5. MFA, acceso condicional y mínimo privilegio

- **MFA (autenticación multifactor):** segundo factor además de la contraseña. Debe cubrir administradores y, idealmente, todos los usuarios.
- **Acceso condicional:** reglas “si pasa X, entonces exige Y”. Ejemplos: exigir MFA fuera de la red, bloquear protocolos legados, requerir dispositivo compatible.
- **SSPR (self-service password reset):** permite al usuario restablecer su contraseña; requiere configuración y licencia.
- **PIM (Privileged Identity Management):** roles elegibles y activación temporal con aprobación.
- **Identidades de emergencia:** dos cuentas cloud-only excluidas del acceso condicional, con contraseñas largas, MFA separada y monitoreo. No se usan para el trabajo diario.

```mermaid
flowchart LR
  U[Usuario] -->|Credenciales| E[Entra ID]
  E --> MFA{¿MFA requerida?}
  MFA -->|Sí| F[Segundo factor]
  MFA -->|No| C{¿Cumple política?}
  F --> C
  C -->|Sí| R[Acceso a aplicación]
  C -->|No| D[Bloqueo / registro]
```

Una política de acceso condicional mal probada puede bloquear a toda la empresa. Se implementa en modo reporte, se revisan los impactos y se excluye una cuenta de emergencia antes de activarla.

## 6. Integración híbrida de red

La identidad no basta si la sede no puede comunicarse con la nube. Opciones:

| Opción | Proveedor | Uso | Consideración |
|---|---|---|---|
| **VPN site-to-site** | Azure VPN Gateway | Conectar sede y VNet por Internet | Menor costo, latencia variable |
| **ExpressRoute** | Azure | Enlace privado dedicado | Mayor costo, SLA y ancho de banda |
| **Site-to-Site VPN** | AWS | Conectar sede con VPC | Configuración IPsec |
| **Direct Connect** | AWS | Enlace privado dedicado | Proveedor de telecomunicaciones |
| **Cloud VPN** | GCP | Conectar sede con VPC | IPsec |
| **Interconnect** | GCP | Enlace privado dedicado | Mayor costo |

Reglas de diseño:

1. No superponer rangos IP entre sede y nube.
2. Definir DNS para resolver nombres internos en ambos lados.
3. Usar subred `GatewaySubnet` en Azure para la puerta de enlace.
4. Documentar rutas, BGP y firewall.
5. Monitorear latencia, pérdida y estado del túnel.
6. Tener un plan de contingencia si la VPN cae (acceso por Internet con MFA, por ejemplo).

## 7. Respaldo híbrido

La copia local y la nube deben complementarse, no competir:

- **Azure Backup:** agente MARS para archivos, extensiones para VM, Recovery Services vault con soft delete e inmutabilidad.
- **AWS Backup:** planes centralizados, S3 Object Lock, copias entre regiones.
- **GCP Backup and DR:** políticas y almacenamiento de respaldo.
- **Regla 3-2-1-1-0:** tres copias, dos medios, una offsite, una inmutable, cero errores de restauración.

Un backup en la misma suscripción o región que el recurso no protege ante un borrado de la suscripción o un ataque con credenciales administrativas. Se usa una cuenta o suscripción separada, retención y bloqueo de objetos.

## 8. Runbook: usuario no puede iniciar sesión

**Síntomas:** el usuario recibe “contraseña incorrecta”, “cuenta bloqueada” o “no tiene acceso”.

**Preguntas:** ¿desde qué dispositivo y red? ¿Funcionaba antes? ¿Cambió la contraseña? ¿Perdió el teléfono? ¿La cuenta está bloqueada en AD?

**Hipótesis y comprobaciones:**

| Hipótesis | Comprobación | Solución |
|---|---|---|
| Contraseña incorrecta | Estado en AD, último cambio | Restablecer con autorización |
| Cuenta bloqueada | `Get-ADUser -Identity usuario -Properties LockedOut` | Desbloquear y corregir origen |
| Cuenta deshabilitada | `AccountEnabled` en Entra/AD | Habilitar si corresponde |
| Licencia ausente | `Get-MgUserLicenseDetail` | Asignar licencia autorizada |
| MFA perdido | Métodos registrados | Restablecer MFA con verificación de identidad |
| Acceso condicional | Sign-in logs, política aplicada | Ajustar política o dispositivo |
| Sincronización | `Get-ADSyncScheduler` | Forzar delta y corregir conector |

**Verificación:** el usuario inicia sesión, accede al correo y a la aplicación; se registra el cambio y se confirma que no se otorgaron permisos adicionales.

## 9. Runbook: cambio de contraseña no llega a la nube

1. Confirmar que el cambio se hizo en AD y que el usuario esperó el ciclo delta.
2. Ejecutar `Get-ADSyncScheduler` y verificar el último ciclo.
3. Forzar `Start-ADSyncSyncCycle -PolicyType Delta`.
4. Revisar servicios `ADSync` y eventos de la consola.
5. Verificar que el conector de AD no esté en error por credenciales.
6. Confirmar que la cuenta no está filtrada por OU o regla.
7. Probar con una cuenta piloto antes de afectar a más usuarios.
8. Documentar la causa y el tiempo de resolución.

## 10. Runbook: VM de Azure inaccesible

```powershell
# Estado de energía y agente
az vm get-instance-view -g RG-Andes-Prod -n VM-APP01 \
  --query "instanceView.statuses[].displayStatus" -o table

# IP pública y NIC
az vm show -d -g RG-Andes-Prod -n VM-APP01 \
  --query "{IP:publicIps, Estado:powerState, NIC:networkProfile.networkInterfaces[].id}" -o table

# Reglas efectivas del NSG
az network nic list-effective-nsg -g RG-Andes-Prod -n VM-APP01VMNic -o table

# Diagnóstico de arranque
az vm boot-diagnostics get-boot-log -g RG-Andes-Prod -n VM-APP01
```

Checklist:

1. ¿La VM está encendida y aprovisionada?
2. ¿La IP pública existe y es la esperada?
3. ¿El NSG permite el puerto desde la IP de origen correcta?
4. ¿El firewall del sistema operativo permite el servicio?
5. ¿El servicio SSH/RDP está escuchando?
6. ¿El disco está lleno o la VM arrancó en modo de recuperación?
7. ¿Hay un cambio reciente de red, ruta o política?
8. ¿El problema es de un usuario o de todos?

Si la VM no arranca, revisar el log de diagnóstico y la consola serie. Reiniciar no es diagnóstico: primero se conserva evidencia y se entiende el estado.

## 11. Runbook: VPN híbrida caída

| Comprobación | Comando o acción |
|---|---|
| Estado del túnel | Portal de VPN Gateway / `az network vnet-gateway list` |
| Conectividad del ISP | `Test-NetConnection` a IP pública y puerto 443 |
| IP pública de la sede | Comparar con la configurada; puede haber cambiado |
| Rutas y BGP | Tabla de rutas efectivas |
| Firewall local | Reglas IPsec UDP 500/4500, ESP |
| DNS interno | `Resolve-DnsName` desde una VM cloud |
| Logs | Diagnóstico de VPN Gateway y firewall |

Solución típica: corregir la IP pública dinámica, actualizar la política IPsec, restablecer el túnel o conmutar a un enlace secundario. Verificación: una VM cloud resuelve y alcanza un recurso local; un usuario accede a la aplicación; se monitorea 30 minutos.

## 12. Runbook: cuenta comprometida

1. **Contener:** revocar sesiones y tokens, deshabilitar la cuenta si es necesario.
2. **Restablecer:** contraseña nueva y registro de MFA limpio, con verificación de identidad.
3. **Investigar:** sign-in logs, ubicaciones, dispositivos, reglas de reenvío de correo, aplicaciones OAuth.
4. **Revisar permisos:** roles asignados, accesos a archivos, buzones compartidos.
5. **Notificar:** seguridad, jefatura y, si hay datos personales, al responsable legal.
6. **Monitorear:** inicios de sesión y actividad durante 48–72 horas.
7. **Documentar:** causa, alcance, acciones y mejoras.
8. **Prevenir:** MFA, acceso condicional, PIM, revisiones de acceso y capacitación.

No se debe solo cambiar la contraseña: si el atacante conserva un token o una regla de reenvío, vuelve a entrar.

## 13. Diagnóstico y errores frecuentes

| Error | Causa | Solución |
|---|---|---|
| `AADSTS50034` | Usuario no existe en el tenant | Verificar UPN y sincronización |
| `AADSTS50053` | Cuenta bloqueada por intentos | Desbloquear en AD/Entra |
| `AADSTS50076` | Se requiere MFA | Completar registro o restablecer métodos |
| `AADSTS50126` | Contraseña inválida | Restablecer con autorización |
| `AADSTS700016` | Aplicación mal configurada | Revisar registro de app |
| Sync error 6003 | Credenciales del conector | Actualizar cuenta de servicio |
| Sync error 6004 | Permisos insuficientes | Corregir permisos de replicación |
| VPN sin tráfico | Ruta o firewall | Revisar tablas y reglas |
| VM sin SSH | NSG, IP o servicio | Aplicar checklist de VM |

## 14. Buenas prácticas y seguridad

1. MFA para todos los administradores y, preferiblemente, para todos los usuarios.
2. Cuentas de emergencia documentadas, monitoreadas y excluidas de cambios masivos.
3. Roles con PIM y aprobación para tareas privilegiadas.
4. Revisión trimestral de accesos y grupos.
5. Cuenta de sincronización con permisos mínimos y contraseña rotada.
6. Registrar y auditar restablecimientos de MFA y contraseñas.
7. Separar identidades de administración cloud de las cuentas de correo diarias.
8. No reutilizar contraseñas ni compartirlas por ticket.
9. Mantener el servidor de Entra Connect parcheado y monitoreado.
10. Documentar dependencias y planes de contingencia para VPN y AD.

## 15. Caso integral: Andes habilita trabajo remoto

**Situación:** 80 usuarios deben acceder a Microsoft 365 y a la aplicación contable desde casa. La sede mantiene AD y archivos locales.

**Diseño:**

| Componente | Implementación |
|---|---|
| Identidad | Entra Connect con PHS, UPN `andes.com.pe`, MFA |
| Acceso | Acceso condicional: MFA y dispositivo administrado |
| Administración | Cuentas cloud-only, PIM, dos cuentas de emergencia |
| Red | VPN site-to-site para la aplicación; sin RDP directo a Internet |
| Datos | SharePoint/OneDrive para documentos; archivos locales por VPN |
| Respaldo | Copia local + Azure Backup con retención |
| Monitoreo | Alertas de inicio de sesión anómalo y estado de VPN |

**Incidente simulado:** un usuario no puede entrar después de cambiar su contraseña. Se revisa el scheduler, se fuerza delta, se valida el conector y se confirma el acceso. Se documenta que el ciclo estaba pausado por mantenimiento y se agrega una alerta.

## 16. Preguntas de repaso

1. ¿En qué se diferencia Entra ID de un controlador de dominio?
2. ¿Qué ventaja y qué riesgo tiene PHS?
3. ¿Cuándo se elige PTA o federación?
4. ¿Qué hace Entra Connect y qué no hace?
5. ¿Cómo se comprueba el estado de la sincronización?
6. ¿Qué es el acceso condicional y cómo se prueba sin bloquear a todos?
7. ¿Qué pasos sigue ante una cuenta comprometida?
8. ¿Qué revisar cuando una VM de Azure no responde?
9. ¿Qué componentes intervienen en una VPN site-to-site?
10. ¿Por qué una copia en la misma suscripción no es suficiente?

## Referencias

- [Microsoft Learn — What is Microsoft Entra ID](https://learn.microsoft.com/en-us/entra/fundamentals/whatis) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — What is Microsoft Entra Connect](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/whatis-azure-ad-connect) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Microsoft Entra Cloud Sync](https://learn.microsoft.com/en-us/entra/identity/hybrid/cloud-sync/what-is-cloud-sync) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Password hash synchronization](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-password-hash-synchronization) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Pass-through authentication](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-pta) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Entra Connect scheduler](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-sync-feature-scheduler) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Conditional Access](https://learn.microsoft.com/en-us/entra/identity/conditional-access/overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Microsoft Graph PowerShell](https://learn.microsoft.com/en-us/powershell/microsoftgraph/overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Azure VPN Gateway](https://learn.microsoft.com/en-us/azure/vpn-gateway/vpn-gateway-about-vpngateways) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Azure Backup overview](https://learn.microsoft.com/en-us/azure/backup/backup-overview) — Documentación oficial. Consultado: 2026-12-11.
