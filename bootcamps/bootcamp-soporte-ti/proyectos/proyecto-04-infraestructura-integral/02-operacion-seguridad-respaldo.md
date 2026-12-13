# 02 — Operación, seguridad y respaldo

Este documento define cómo se opera la infraestructura de Andes Soluciones S.A.C. después de implementada: rutinas diarias, administración de identidades, controles de seguridad, política de respaldo, restauración, mantenimiento y gestión de cambios. La arquitectura de referencia está en [01-arquitectura-red-servidores.md](01-arquitectura-red-servidores.md).

---

## 1. Objetivo y alcance

**Objetivo:** mantener los servicios de TI disponibles, seguros y recuperables, con responsabilidades claras y evidencia verificable.

**Incluye:**

- Rutinas de operación diaria, semanal y mensual.
- Ciclo de vida de identidades y accesos.
- Controles de seguridad en endpoints, identidad, red y datos.
- Respaldo 3-2-1, retención y pruebas de restauración.
- Mantenimiento preventivo y gestión de cambios.
- Respuesta inicial a incidentes de seguridad.

**No incluye:** negociación de contratos, compras, desarrollo de aplicaciones ni cumplimiento legal específico. Esas actividades se coordinan con las áreas responsables.

---

## 2. Modelo operativo

| Función | Responsable | Respaldo | Frecuencia |
|---|---|---|---|
| Mesa de ayuda L1 | Técnico de soporte | Analista L2 | Diaria |
| Administración de identidades | Analista L2 | Infraestructura | Diaria |
| Servidores y virtualización | Infraestructura | Proveedor | Diaria / semanal |
| Red y firewall | Infraestructura | Proveedor ISP | Semanal |
| Microsoft 365 | Analista L2 | Infraestructura | Diaria |
| Respaldos | Infraestructura | Analista L2 | Diaria |
| Seguridad | Responsable de seguridad | Infraestructura | Diaria / semanal |
| Documentación | Todo el equipo | Jefatura de TI | Continua |

**Regla de escalamiento:** ningún cambio en producción se ejecuta sin responsable identificado, ventana, respaldo y plan de reversión.

---

## 3. Rutinas de operación

### Diario (15–30 min)

- Revisar el tablero de Zabbix: hosts caídos, CPU/RAM/disco, servicios críticos.
- Revisar alertas de Defender y correo de phishing reportado.
- Verificar el resultado de los respaldos de la noche anterior.
- Revisar tickets P1/P2 abiertos y su próxima actualización.
- Comprobar espacio libre en servidores, NAS y repositorio de respaldo.
- Revisar eventos críticos de AD, DNS y DHCP.

### Semanal

- Revisar parches pendientes y aprobar el despliegue.
- Verificar replicación de AD y estado de los DC.
- Revisar cuentas bloqueadas, inactivas y privilegiadas.
- Probar la restauración de un archivo aleatorio.
- Revisar capacidad y tendencia de crecimiento.
- Actualizar inventario y documentación de cambios.

### Mensual

- Revisar accesos y licencias de Microsoft 365.
- Revisar grupos privilegiados y cuentas de servicio.
- Probar restauración de una VM o servicio crítico.
- Revisar firmas, agentes y cobertura de monitoreo.
- Analizar KPI de mesa de ayuda y reincidencias.
- Revisar UPS, climatización y alertas físicas.

### Trimestral / anual

- Simulacro de recuperación ante desastre.
- Revisión de políticas de contraseñas, MFA y acceso condicional.
- Auditoría de permisos de carpetas y SharePoint.
- Prueba de respuesta a ransomware y phishing.
- Revisión de contratos, garantías y licencias.

---

## 4. Administración de identidades

### Altas (joiner)

1. Recibir solicitud aprobada por el jefe del área y RR. HH.
2. Crear usuario en AD con UPN `@andes.com.pe`, OU correcta y grupos por rol.
3. Asignar licencia de Microsoft 365 y buzón.
4. Configurar MFA en el primer inicio.
5. Preparar equipo, correo, Teams, OneDrive e impresoras.
6. Entregar credenciales de forma segura y firmar acta.

```powershell
$Password = Read-Host "Contraseña temporal" -AsSecureString
New-ADUser -Name "Nuevo Usuario" -SamAccountName "nusuario" `
  -UserPrincipalName "nusuario@andes.com.pe" `
  -Path "OU=Usuarios,OU=Andes,DC=andes,DC=local" `
  -AccountPassword $Password -Enabled $true -ChangePasswordAtLogon $true
Add-ADGroupMember -Identity "GG-Ventas" -Members "nusuario"
```

### Cambios (mover)

- Retirar los grupos del área anterior y agregar los del área nueva.
- Revisar acceso a carpetas, SharePoint, Teams y aplicaciones.
- Conservar el historial y la fecha efectiva del cambio.
- Verificar que no queden permisos heredados innecesarios.

### Bajas (leaver)

1. Deshabilitar la cuenta y bloquear el inicio de sesión.
2. Revocar sesiones, tokens y dispositivos.
3. Convertir el buzón en compartido o aplicar la política de retención.
4. Transferir OneDrive y archivos al jefe directo.
5. Retirar licencias después del periodo de retención.
6. Recuperar equipo, credenciales y activos.
7. Documentar el acta de baja.

```powershell
Disable-ADAccount -Identity "nusuario"
Revoke-AzureADUserAllRefreshToken -ObjectId "nusuario@andes.com.pe" # Microsoft Entra PowerShell
Get-ADUser "nusuario" -Properties MemberOf | Select-Object Name, Enabled, MemberOf
```

> En Microsoft Graph PowerShell se usa `Revoke-MgUserSignInSession`. Verifica el módulo y la licencia antes de ejecutar.

### Revisión de accesos

- Trimestral: cada jefe confirma la lista de usuarios de su área.
- Mensual: revisar `Domain Admins`, `Enterprise Admins`, `Schema Admins` y roles de Entra.
- Documentar excepciones con fecha de expiración.

---

## 5. Controles de seguridad

| Control | Implementación | Verificación |
|---|---|---|
| MFA | Obligatorio en Microsoft 365; acceso condicional por riesgo | `Get-MgUserAuthenticationMethod` |
| Antivirus/EDR | Defender for Business en endpoints y servidores | `Get-MpComputerStatus` |
| Firewall de host | Perfiles de dominio, privado y público | `Get-NetFirewallProfile` |
| Cifrado | BitLocker en estaciones y servidores portátiles | `Get-BitLockerVolume` |
| Administrador local | Windows LAPS, contraseña rotada y custodiada | `Get-LapsADPassword` |
| Parches | Anillo piloto y anillo general | Reporte de Intune/WSUS |
| Correo | Anti-phishing, SPF, DKIM, DMARC | Revisión de DNS y políticas |
| USB | Bloqueo o solo lectura para usuarios estándar | Política de grupo/Intune |
| Red | Segmentación, reglas mínimas, VPN | Revisión de firewall |
| Respaldo | 3-2-1, cifrado, copia inmutable | Prueba de restauración |
| Auditoría | Registro de accesos y cambios | Event Viewer / Purview |

### Comandos de verificación

```powershell
Get-MpComputerStatus | Select-Object AMServiceEnabled, RealTimeProtectionEnabled, AntivirusSignatureLastUpdated
Get-MpThreatDetection | Sort-Object InitialDetectionTime -Descending | Select-Object -First 10
Get-BitLockerVolume | Select-Object MountPoint, VolumeStatus, ProtectionStatus, EncryptionPercentage
Get-NetFirewallProfile | Select-Object Name, Enabled, DefaultInboundAction, DefaultOutboundAction
Get-LapsADPassword -Identity "CL01" -AsPlainText
```

### Microsoft 365

- MFA para todas las cuentas, con excepciones documentadas.
- Acceso condicional: ubicación, dispositivo compatible, riesgo de inicio de sesión.
- Defender for Business: políticas de antivirus, filtro de correo y respuesta.
- Revisión de reglas de reenvío y buzones compartidos.
- Registro de auditoría habilitado y retenido según política.

---

## 6. Política de respaldo

### Regla 3-2-1

- **3 copias** de los datos: producción, copia local y copia externa.
- **2 medios** distintos: disco del servidor y repositorio NAS/cinta/cloud.
- **1 copia fuera** de la sede o en almacenamiento inmutable.
- Complemento: **1 copia offline o inmutable** para ransomware y **0 errores** verificados en la prueba de restauración.

### Alcance y frecuencia

| Activo | Método | Frecuencia | Retención | RPO | RTO |
|---|---|---|---|---|---|
| VM de servidores | Imagen Veeam/Hyper-V | Diaria 22:00 | 30 días + mensual 12 meses | 24 h | 4 h |
| Archivos de `SRV-FS01` | Veeam file-level / agente | Cada 4 h | 30 días | 4 h | 4 h |
| AD y DNS | System State | Diaria | 30 días | 24 h | 4 h |
| ERP | Base de datos + VM | Diaria y log cada hora | 30 días | 1 h | 4 h |
| Microsoft 365 | Copia de terceros (Exchange, SharePoint, OneDrive, Teams) | Diaria | 12 meses | 24 h | 8 h |
| Configuración de red | Exportación de configuración | Antes y después de cada cambio | 12 versiones | Cambio | 2 h |
| Estaciones | OneDrive Known Folder Move | Continua | Según política | 1 h | 2 h |

### Reglas de retención

- No se elimina una copia sin aprobación de la jefatura y de seguridad.
- Las copias de datos personales se conservan solo el tiempo necesario.
- Las copias deben estar cifradas en reposo y en tránsito.
- El acceso al repositorio se limita a cuentas de servicio y administradores.
- Se prueba la restauración al menos una vez al mes y se registra la evidencia.

### Ejemplo de respaldo con Windows Server Backup

```powershell
Install-WindowsFeature Windows-Server-Backup
$Politica = New-WBPolicy
Add-WBSystemState -Policy $Politica
Add-WBFileSpec -Policy $Politica -FileSpec "D:\Datos"
$Disco = Get-WBDisk | Where-Object { $_.Label -eq "BACKUP" }
Add-WBBackupTarget -Policy $Politica -Disk $Disco
Set-WBSchedule -Policy $Politica -At "22:00"
Set-WBPolicy -Policy $Politica
Get-WBPolicy | Select-Object Schedule, BackupTargets
```

> Windows Server Backup no es la solución enterprise para todos los escenarios; se usa aquí como ejemplo verificable. Para VM y M365 se documenta la herramienta corporativa.

---

## 7. Restauración

### Archivo individual

1. Identificar la versión y la fecha del archivo.
2. Restaurar a una carpeta temporal, no sobre el original.
3. Comparar hash o contenido con la solicitud.
4. Mover a producción con aprobación del usuario.
5. Documentar la restauración y el tiempo real.

```powershell
# Ejemplo con Windows Server Backup (requiere catálogo)
wbadmin get versions
wbadmin start recovery -version:MM/DD/YYYY-HH:MM -itemType:File `
  -items:"D:\Datos\Finanzas\reporte.xlsx" -recoveryTarget:"E:\Restauracion" -quiet
```

### Máquina virtual

1. Elegir el punto de restauración anterior al incidente.
2. Restaurar a un host o red aislada.
3. Validar arranque, servicios, dominio y datos.
4. Cambiar la VM a producción en ventana controlada.
5. Medir el RTO real y registrar desviaciones.

### Objeto de Active Directory

1. Abrir `Active Directory Administrative Center`.
2. Ir a `Deleted Objects` y restaurar el objeto.
3. Verificar grupos, atributos y acceso.
4. Si no existe la papelera, restaurar desde system state en un DC aislado.

### Microsoft 365

- Restaurar buzones o archivos desde la herramienta de respaldo de terceros.
- Para retención nativa, usar eDiscovery/Purview según licencia.
- Documentar el alcance, el usuario afectado y la retención aplicada.

### Prueba de restauración

| Elemento | Frecuencia | Responsable | Evidencia |
|---|---|---|---|
| Archivo aleatorio | Semanal | Soporte L2 | Captura y hora |
| VM completa | Mensual | Infraestructura | Informe de arranque |
| AD objeto | Trimestral | Infraestructura | Captura de restauración |
| M365 buzón | Trimestral | Analista L2 | Informe de la herramienta |
| DRP completo | Anual | Jefatura TI | Acta de simulacro |

---

## 8. Mantenimiento preventivo

| Actividad | Frecuencia | Ventana | Responsable |
|---|---|---|---|
| Actualizaciones de SO | Mensual | Sábado 22:00–02:00 | Infraestructura |
| Actualizaciones de firmware | Trimestral | Ventana aprobada | Infraestructura |
| Limpieza de logs y temporales | Mensual | Horario bajo | Soporte L2 |
| Revisión de discos y SMART | Semanal | — | Infraestructura |
| Revisión de UPS y baterías | Trimestral | — | Infraestructura |
| Limpieza física de equipos | Semestral | — | Soporte |
| Prueba de generador | Mensual | — | Facilidades |
| Revisión de certificados | Mensual | — | Infraestructura |
| Rotación de cuentas de servicio | Anual | Ventana | Seguridad |

**Antes de una ventana:** comunicar, respaldar, verificar acceso de emergencia y definir rollback. **Después:** verificar servicios, actualizar documentación y cerrar el cambio.

---

## 9. Gestión de cambios

| Tipo | Ejemplo | Aprobación |
|---|---|---|
| Estándar | Alta de usuario, instalación de app aprobada | Procedimiento preaprobado |
| Normal | Cambio de GPO, nueva VLAN, parche | Jefe de TI + revisión técnica |
| Emergencia | Falla P1, parche crítico | Responsable de guardia + revisión posterior |

Todo cambio debe tener: descripción, motivo, riesgo, impacto, plan de implementación, plan de reversión, ventana, responsable, evidencia y revisión posterior.

---

## 10. Respuesta inicial a incidentes de seguridad

1. **Contener:** aislar el equipo de la red sin apagarlo, si es posible.
2. **Preservar:** no borrar archivos, correos ni logs; tomar capturas y hash.
3. **Comunicar:** avisar a seguridad y jefatura según el protocolo.
4. **Erradicar:** eliminar la causa con herramientas aprobadas.
5. **Recuperar:** restaurar desde una copia limpia y verificar.
6. **Documentar:** línea de tiempo, alcance, impacto y acciones.
7. **Aprender:** revisar controles y actualizar el plan.

Para ransomware: no pagar, no reiniciar si se está cifrando, desconectar la red, preservar evidencia y restaurar desde una copia inmutable.

---

## 11. Diagnóstico operativo

| Síntoma | Comprobación | Solución |
|---|---|---|
| Respaldo falla | Consola Veeam, espacio, credenciales | Corregir y relanzar; probar restauración |
| DC no autentica | `dcdiag`, `repadmin`, DNS, hora | Reparar DNS/hora; restaurar si es crítico |
| Usuario sin acceso | `whoami /groups`, `icacls`, grupos AD | Corregir grupo o permiso; forzar inicio |
| M365 sin correo | Estado del servicio, headers, reglas | Revisar conectividad, licencia y reglas |
| Endpoint lento | Defender, disco, RAM, procesos | Analizar, limpiar, ampliar o reemplazar |
| Alerta de seguridad | Defender, logs, usuario | Aislar, investigar y documentar |
| VPN intermitente | Latencia, MTU, ISP | Ajustar MTU, QoS o enlace |
| Espacio en NAS | Reporte de capacidad | Limpiar, ampliar o mover retención |

---

## 12. Evidencia y documentación

- Registro de respaldos con fecha, resultado, tamaño y responsable.
- Informe de restauración con hora de inicio, fin y RTO real.
- Bitácora de cambios con aprobación y rollback.
- Revisión de accesos firmada por los jefes de área.
- Inventario actualizado de servidores, licencias y certificados.
- Procedimiento de operación y contactos de escalamiento.

---

## 13. Referencias

- [Veeam Backup & Replication](https://helpcenter.veeam.com/docs/vbr/qsg/about_vbr.html) — Veeam. Consultado: 2026-12-11.
- [Windows Server Backup](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/windows-server-backup-command-reference) — Microsoft Learn. Consultado: 2026-12-11.
- [BitLocker](https://learn.microsoft.com/windows/security/operating-system-security/data-protection/bitlocker/) — Microsoft Learn. Consultado: 2026-12-11.
- [Windows LAPS](https://learn.microsoft.com/windows-server/identity/laps/laps-overview) — Microsoft Learn. Consultado: 2026-12-11.
- [Defender for Business](https://learn.microsoft.com/defender-business/) — Microsoft Learn. Consultado: 2026-12-11.
- [NIST Cybersecurity Framework](https://www.nist.gov/cyberframework) — NIST. Consultado: 2026-12-11.
- [CIS Benchmarks](https://www.cisecurity.org/cis-benchmarks) — CIS. Consultado: 2026-12-11.

---

## 14. Documento siguiente

Continuar con [Monitoreo, automatización y documentación](03-monitoreo-automatizacion-documentacion.md).
