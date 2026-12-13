# Índice de laboratorios

Cada módulo incluye un laboratorio guiado con escenario, requisitos, pasos, comandos, verificación, errores frecuentes y entregables. Este índice permite planificar el tiempo y verificar que no falte ninguno.

> Todos los laboratorios se ejecutan en un entorno propio o autorizado. No uses datos reales de usuarios ni redes de terceros.

---

## 1. Tabla general

| # | Laboratorio | Objetivo | Tiempo estimado | Prerrequisitos | Entregable |
|---|---|---|---|---|---|
| 01 | [Fundamentos y mesa de ayuda](01-fundamentos-ti/LABORATORIO.md) | Clasificar incidentes y simular el flujo L1→L2 | 2 h | Lectura del módulo | Registro de 5 casos + diagrama de flujo |
| 02 | [Diagnóstico de hardware](02-hardware-mantenimiento/LABORATORIO.md) | Diagnosticar un equipo con fallas simuladas | 3 h | Módulo 02 | Informe técnico con evidencia |
| 03 | [Estación Windows](03-windows/LABORATORIO.md) | Instalar y configurar Windows en VM | 4 h | Virtualización básica | Checklist de configuración + capturas |
| 04 | [Red /24 y subnetting](04-redes/LABORATORIO.md) | Diseñar y probar una red pequeña | 4 h | Módulo 04 | Tabla de direccionamiento + pruebas |
| 05 | [Casos de troubleshooting](05-troubleshooting/LABORATORIO.md) | Resolver 3 incidentes con metodología | 4 h | Módulos 03–04 | 3 informes con causa raíz |
| 06 | [Servidor de archivos](06-windows-server/LABORATORIO.md) | Crear shares, permisos y cuotas | 3 h | Windows Server en VM | Matriz de permisos + pruebas |
| 07 | [Dominio y GPO](07-active-directory/LABORATORIO.md) | Implementar `andes.local` y políticas | 6 h | Módulos 06 y DNS | Diagrama + `gpresult` |
| 08 | [Soporte Microsoft 365](08-microsoft-365/LABORATORIO.md) | Administrar usuarios, buzones y Teams | 4 h | Tenant de prueba | Casos resueltos + evidencias |
| 09 | [Servidor Linux](09-linux/LABORATORIO.md) | Administrar Ubuntu Server por SSH | 4 h | Ubuntu Server en VM | Script de respaldo + checklist |
| 10 | [Impresora de red](10-impresoras-perifericos/LABORATORIO.md) | Instalar y diagnosticar impresión | 3 h | Windows + red | Ficha de impresora + pruebas |
| 11 | [Hardening y incidente](11-ciberseguridad/LABORATORIO.md) | Aplicar controles y responder a un incidente | 4 h | Módulos 03 y 08 | Checklist + informe de incidente |
| 12 | [Laboratorio virtualizado](12-virtualizacion/LABORATORIO.md) | Crear VMs, red interna y snapshots | 4 h | Host con 16 GB RAM | Inventario de VMs + topología |
| 13 | [Respaldo y restauración](13-servidores-respaldos/LABORATORIO.md) | Ejecutar backup 3-2-1 y restaurar | 4 h | Servidor de archivos | Plan + prueba de restauración |
| 14 | [Recursos en Azure](14-cloud-computing/LABORATORIO.md) | Crear VM, red y almacenamiento con control de costos | 4 h | Cuenta Azure de prueba | Diagrama + captura de costos |
| 15 | [Kit de scripts PowerShell](15-powershell-automatizacion/LABORATORIO.md) | Automatizar inventario y altas | 4 h | Módulos 03 y 07 | Scripts + CSV + README |
| 16 | [Mesa de ayuda GLPI](16-itil-mesa-ayuda/LABORATORIO.md) | Configurar GLPI con SLA y KB | 5 h | Docker o LAMP | Capturas + procedimiento |
| 17 | [Inventario y acta de baja](17-inventario-activos/LABORATORIO.md) | Inventariar equipos y documentar ciclo de vida | 3 h | Módulo 03 | CSV/CMDB + acta |
| 18 | [Monitoreo con Zabbix](18-monitoreo-infraestructura/LABORATORIO.md) | Monitorear un host por SNMP/agente | 4 h | Docker + VM | Host monitoreado + alerta |
| 19 | [Sala de reuniones y VoIP](19-telefonia-colaboracion/LABORATORIO.md) | Configurar una sala y diagnosticar audio | 3 h | Red local | Checklist de sala + pruebas |
| 20 | [Paquete documental](20-documentacion-tecnica/LABORATORIO.md) | Crear SOP, diagrama y registro de IP | 4 h | Módulos 04 y 07 | 4 documentos Markdown |
| 21 | [Portafolio y entrevista](21-entorno-laboral/LABORATORIO.md) | Preparar CV, portafolio y guion técnico | 4 h | Módulos 01–20 | CV + portafolio + guion |

**Carga total estimada:** 78 horas de laboratorio, además de lectura y proyectos.

---

## 2. Orden recomendado por ruta

### Soporte L1 / Help Desk

```text
01 → 02 → 03 → 04 → 05 → 08 → 10 → 16 → 17 → 21
```

### Soporte L2 / Analista

```text
01 → 02 → 03 → 04 → 05 → 12 → 06 → 07 → 09 → 11 → 15 → 16 → 20
```

### Administración junior

```text
01 → 02 → 03 → 04 → 05 → 12 → 06 → 07 → 09 → 08 → 10 → 11 → 13 → 14 → 15 → 16 → 17 → 18 → 19 → 20 → 21
```

---

## 3. Reglas de ejecución

1. **Snapshot primero:** antes de instalar, cambiar red o aplicar GPO, toma un snapshot de la VM.
2. **Una variable a la vez:** si algo falla, vuelve al último estado conocido y cambia solo un elemento.
3. **Registra la evidencia:** captura de pantalla, salida de comando, fecha y versión.
4. **Verifica, no supongas:** un comando sin error no garantiza que el resultado sea correcto; comprueba el efecto real.
5. **Limpia:** elimina recursos cloud, apaga VMs y documenta credenciales de laboratorio (sin publicarlas).
6. **No uses datos reales:** nombres, correos y documentos deben ser ficticios.
7. **Respeta la licencia:** las versiones de evaluación caducan; no las uses en producción.
8. **Documenta los errores:** cada fallo resuelto es material para tu base de conocimiento.

---

## 4. Entregables y portafolio

Cada laboratorio produce uno o más entregables. Para el portafolio:

- Guarda el documento en Markdown o PDF.
- Anonimiza usuarios, correos, IP públicas y nombres de empresas reales.
- Incluye el contexto, la decisión tomada, la evidencia y el resultado.
- No incluyas contraseñas, tokens ni capturas con datos sensibles.
- Añade una breve reflexión: qué funcionó, qué falló y qué harías diferente.

---

## 5. Plantilla de informe de laboratorio

```markdown
# Laboratorio NN — Título

## 1. Contexto
- Fecha:
- Entorno:
- Versión de software:
- Objetivo:

## 2. Topología o arquitectura
(diagrama Mermaid o enlace)

## 3. Procedimiento
1. ...
2. ...

## 4. Comandos ejecutados
```powershell
# comando
```

## 5. Resultados
- Salida relevante:
- Verificación:

## 6. Problemas encontrados
| Síntoma | Hipótesis | Comprobación | Solución |
|---|---|---|---|

## 7. Conclusión
- Qué se logró:
- Qué quedaría pendiente:
- Medidas de seguridad aplicadas:
```

---

## 6. Solución de problemas del laboratorio

| Problema | Causa probable | Solución |
|---|---|---|
| La VM no arranca la ISO | Orden de arranque o ISO corrupta | Revisar boot order, verificar hash, volver a montar |
| No hay red en la VM | Adaptador NAT/puente mal configurado | Revisar configuración del hipervisor y `ip a`/`ipconfig` |
| Hyper-V y VirtualBox fallan | Virtualización anidada o conflicto | Usar un solo hipervisor, habilitar VT-x/AMD-V en UEFI |
| El dominio no se crea | DNS mal configurado o IP estática ausente | Configurar IP fija y DNS apuntando al futuro DC |
| El cliente no se une al dominio | Horario desincronizado o DNS incorrecto | Sincronizar hora, verificar `nslookup andes.local` |
| No se puede acceder al share | Permisos NTFS/SMB o firewall | Revisar `Get-SmbShareAccess`, `icacls`, reglas de firewall |
| Zabbix no recibe datos | SNMP deshabilitado o comunidad incorrecta | Verificar servicio, comunidad, UDP 161 y firewall |
| GLPI no abre | Contenedor sin base de datos o puerto ocupado | Revisar `docker compose logs`, variables de entorno, puerto 8080 |
| Azure cobra más de lo esperado | Recursos encendidos o discos retenidos | Apagar VM, eliminar grupo de recursos, revisar presupuesto |
