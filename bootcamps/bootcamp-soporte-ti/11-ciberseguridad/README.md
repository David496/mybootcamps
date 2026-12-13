# Módulo 11 — Ciberseguridad defensiva para soporte técnico

Este módulo enseña a proteger endpoints, identidades y datos en una empresa pequeña o mediana, detectar actividad sospechosa y responder a los primeros minutos de un incidente. El enfoque es defensivo: prevención, detección, contención y recuperación. No se incluyen técnicas ofensivas ni formas de evadir controles.

## 1. Introducción

Andes Soluciones S.A.C. tiene 80 usuarios, dos sedes y un dominio `andes.local`. Como muchas pymes, concentra el riesgo en correo, contraseñas reutilizadas, equipos sin cifrado y respaldos que nunca se probaron. Un solo usuario que abre un adjunto malicioso puede detener la facturación. El técnico de soporte es la primera línea de defensa: configura controles, reconoce señales, contiene el daño y documenta.

La ciberseguridad no es un producto ni un departamento aislado. Es un conjunto de decisiones diarias: aplicar parches, exigir MFA, retirar privilegios innecesarios, cifrar discos, verificar respaldos y enseñar a reportar correos sospechosos. Este módulo conecta esas decisiones con controles técnicos verificables.

## 2. Objetivos de aprendizaje

Al finalizar el módulo, el estudiante podrá:

- Explicar la tríada CIA y diferenciar amenaza, vulnerabilidad, riesgo e impacto.
- Reconocer familias de malware y tácticas de ingeniería social sin ejecutar código malicioso.
- Aplicar contraseñas robustas, gestores de contraseñas y MFA en cuentas críticas.
- Verificar el estado de Defender, firewall, BitLocker y auditoría con PowerShell.
- Aplicar mínimo privilegio, control de acceso y segmentación en endpoints.
- Detectar señales de compromiso en eventos de Windows y actividad de red.
- Ejecutar la respuesta inicial a un incidente: confirmar, contener, preservar y escalar.
- Explicar el rol de políticas, ISO/IEC 27001 y protección de datos personales.

## 3. Conocimientos previos

- Windows 11 y Windows Server: usuarios, grupos, servicios, Event Viewer y PowerShell básico.
- Redes: IP, DNS, puertos, HTTP/HTTPS y concepto de firewall.
- Active Directory: dominio, cuentas, grupos y GPO.
- Uso de Microsoft 365: correo, Teams y SharePoint.
- Lectura de documentación en inglés y manejo de tickets.

## 4. Alcance y límites

El módulo cubre controles defensivos en Windows 11 Pro/Enterprise, Microsoft 365 y redes TCP/IP. Incluye comandos de verificación, lectura de eventos, respuesta inicial y lineamientos de políticas. El laboratorio se ejecuta en una VM aislada con Windows 11 Pro y no requiere licencias adicionales.

No cubre: pruebas de penetración, desarrollo de exploits, análisis forense profundo, respuesta a incidentes mayores, cumplimiento legal formal ni auditoría certificada. Esos temas requieren especialistas y autorización expresa. Tampoco se enseña a eludir antivirus, firewall, EDR o controles de acceso.

## 5. Índice de lecciones

1. [Fundamentos, amenazas y tríada CIA](01-fundamentos-amenazas-cia.md)
2. [Endpoint, identidad y cifrado](02-endpoint-identidad-cifrado.md)
3. [Incidentes, ransomware y respuesta](03-incidentes-ransomware-respuesta.md)
4. [Marcos, políticas y cumplimiento](04-marcos-politicas-cumplimiento.md)
5. [Laboratorio integrador](LABORATORIO.md)

## 6. Mapa de contenidos

| Tema | Qué resuelve | Archivo |
|---|---|---|
| Tríada CIA y riesgo | Vocabulario y modelo mental | [Lección 01](01-fundamentos-amenazas-cia.md) |
| Malware y ransomware | Reconocer familias y señales | [Lección 01](01-fundamentos-amenazas-cia.md) |
| Phishing e ingeniería social | Detectar y reportar engaños | [Lección 01](01-fundamentos-amenazas-cia.md) |
| Contraseñas y MFA | Proteger identidades | [Lección 02](02-endpoint-identidad-cifrado.md) |
| Defender, firewall y parches | Endpoint endurecido | [Lección 02](02-endpoint-identidad-cifrado.md) |
| BitLocker y datos | Confidencialidad en reposo | [Lección 02](02-endpoint-identidad-cifrado.md) |
| Detección y eventos | Identificar actividad anómala | [Lección 03](03-incidentes-ransomware-respuesta.md) |
| Respuesta a incidentes | Contener y recuperar | [Lección 03](03-incidentes-ransomware-respuesta.md) |
| Políticas e ISO 27001 | Gobierno y cumplimiento | [Lección 04](04-marcos-politicas-cumplimiento.md) |
| Datos personales | Privacidad y obligaciones | [Lección 04](04-marcos-politicas-cumplimiento.md) |

## 7. Herramientas y licenciamiento

| Herramienta | Uso defensivo | Licenciamiento |
|---|---|---|
| Microsoft Defender Antivirus | Antimalware integrado | Incluido en Windows 11 |
| Microsoft Defender for Endpoint | EDR y respuesta | Licencia adicional por usuario |
| Windows Security Center | Estado de protección | Incluido |
| BitLocker | Cifrado de volumen | Windows Pro, Enterprise y Education |
| Windows Defender Firewall | Filtrado local | Incluido |
| PowerShell 7 / Windows PowerShell 5.1 | Verificación y automatización | Incluido / MIT |
| Event Viewer y `Get-WinEvent` | Auditoría y detección | Incluido |
| Microsoft 365 Defender | Correo, identidad y endpoint | Según plan M365 |
| Wireshark | Análisis de tráfico autorizado | GPL 2.0 |
| Sysinternals | Diagnóstico y triage | Licencia Microsoft |
| KeePassXC o Bitwarden | Gestor de contraseñas | GPL / freemium |
| VirtualBox o Hyper-V | Laboratorio aislado | GPL / incluido en Windows Pro |

## 8. Conceptos fundamentales

La seguridad se apoya en la tríada CIA: confidencialidad, integridad y disponibilidad. Un ransomware ataca las tres: roba datos (confidencialidad), cifra archivos (integridad) y detiene operaciones (disponibilidad). Cada control debe mapearse a una o más propiedades.

Una **amenaza** es quien o qué puede causar daño; una **vulnerabilidad** es una debilidad explotable; el **riesgo** combina probabilidad e impacto; el **control** reduce probabilidad o impacto. No existe riesgo cero. La gestión consiste en priorizar y aceptar riesgos de forma documentada.

La defensa en profundidad suma capas: identidad, endpoint, red, correo, datos y personas. Ninguna capa es infalible. El objetivo es que el fallo de una no comprometa todo el entorno y que la detección llegue antes que el daño irreversible.

## 9. Arquitectura defensiva

```mermaid
flowchart TB
  U[Usuario] --> ID[Identidad: contraseña + MFA]
  ID --> EP[Endpoint: Defender, firewall, parches]
  EP --> RED[Red: segmentación, DNS, proxy]
  RED --> COR[Correo: SPF, DKIM, DMARC, filtrado]
  COR --> DAT[Datos: BitLocker, ACL, respaldo]
  DAT --> DET[Detección: eventos, EDR, alertas]
  DET --> RESP[Respuesta: aislar, erradicar, recuperar]
  RESP --> MEJ[Mejora: lecciones y controles]
  MEJ --> ID
```

## 10. Procedimientos clave

| Procedimiento | Comando o acción | Lección |
|---|---|---|
| Verificar antivirus | `Get-MpComputerStatus` | [Lección 02](02-endpoint-identidad-cifrado.md) |
| Verificar firewall | `Get-NetFirewallProfile` | [Lección 02](02-endpoint-identidad-cifrado.md) |
| Verificar cifrado | `Get-BitLockerVolume` | [Lección 02](02-endpoint-identidad-cifrado.md) |
| Revisar auditoría | `auditpol /get /category:*` | [Lección 03](03-incidentes-ransomware-respuesta.md) |
| Revisar inicios fallidos | `Get-WinEvent` filtro 4625 | [Lección 03](03-incidentes-ransomware-respuesta.md) |
| Aislar un equipo | Desconectar red o aislamiento EDR | [Lección 03](03-incidentes-ransomware-respuesta.md) |
| Reportar phishing | Botón Reportar o correo de seguridad | [Lección 01](01-fundamentos-amenazas-cia.md) |
| Revisar respaldo | Restauración de prueba | [Lección 03](03-incidentes-ransomware-respuesta.md) |

## 11. Escenarios empresariales que cubre

- Un usuario recibe un correo que suplanta a la gerencia y solicita transferencia urgente.
- Un equipo muestra archivos con extensión cambiada y una nota de rescate.
- La cuenta de un usuario se bloquea por múltiples intentos fallidos.
- Se detecta PowerShell ejecutado desde una macro de Excel.
- Un usuario conecta un USB desconocido y el antivirus alerta.
- Se pierde una laptop con información de clientes y se debe evaluar el impacto.
- Un servidor de archivos comparte datos con permisos excesivos.
- Se requiere demostrar controles para una auditoría o cliente corporativo.

## 12. Diagnóstico y detección

| Señal | Qué revisar | Herramienta |
|---|---|---|
| Lentitud y disco al 100 % | Procesos, cifrado en curso, minería | Task Manager, `Get-Process` |
| Archivos renombrados | Extensiones, notas de rescate, accesos | Explorador, `Get-ChildItem` |
| Cuenta bloqueada | 4625, 4740, origen | Event Viewer, `Get-WinEvent` |
| PowerShell sospechoso | 4104, línea de comandos, padre | PowerShell Operational |
| Servicio nuevo | 7045, ruta y firma | System log |
| Firewall desactivado | 5001, 5007, GPO | Defender Operational |
| USB conectado | 2003, 2100, 2102 | DriverFrameworks |
| Exfiltración | Conexiones salientes, volumen | Firewall, proxy, EDR |

## 13. Errores frecuentes

- Confiar solo en el antivirus y no aplicar parches ni MFA.
- Desactivar Defender o firewall para instalar software dudoso.
- Usar la misma contraseña en sistemas personales y corporativos.
- Dar permisos de administrador local a todos los usuarios.
- Guardar contraseñas en archivos Excel o en el navegador sin protección.
- Conectar discos USB encontrados o de origen desconocido.
- Creer que un respaldo existe porque la tarea terminó sin error.
- Pagar un rescate sin evaluar alternativas ni autoridades.
- Ocultar un incidente por miedo a represalias.
- Documentar una sospecha sin preservar evidencia.

## 14. Seguridad y ética profesional

Todo el contenido es defensivo. No se ejecutan pruebas sobre sistemas sin autorización escrita del propietario. No se accede a datos de usuarios sin justificación y aprobación. Las credenciales, claves y datos personales se tratan como información sensible. Los incidentes se reportan por los canales definidos y se preserva la cadena de custodia.

El técnico debe conocer los límites de su rol: contiene y documenta, pero no realiza análisis forense profundo ni negocia con atacantes. Escala a seguridad, jefatura y, cuando corresponda, a las autoridades.

## 15. Documentación que debe producir el estudiante

- Inventario de activos críticos y su clasificación.
- Matriz de riesgos con probabilidad, impacto y control.
- Checklist de endpoint: Defender, firewall, BitLocker, parches y auditoría.
- Procedimiento de reporte de phishing.
- Runbook de respuesta inicial a ransomware.
- Registro de eventos y evidencia de una simulación.
- Política de contraseñas y MFA propuesta.
- Informe de lecciones aprendidas del laboratorio.

## 16. Glosario

| Término | Definición |
|---|---|
| CIA | Confidencialidad, integridad y disponibilidad. |
| Amenaza | Agente o evento con potencial de causar daño. |
| Vulnerabilidad | Debilidad que puede ser explotada. |
| Riesgo | Combinación de probabilidad e impacto. |
| Malware | Software diseñado para dañar o tomar control. |
| Ransomware | Malware que cifra datos y exige rescate. |
| Spyware | Software que recopila información sin consentimiento. |
| Troyano | Programa aparentemente legítimo con función maliciosa. |
| Phishing | Engaño por correo para obtener credenciales o ejecutar acciones. |
| Ingeniería social | Manipulación psicológica para obtener acceso o información. |
| MFA | Autenticación multifactor. |
| EDR | Detección y respuesta en endpoint. |
| BitLocker | Cifrado de volumen de Windows. |
| Firewall | Control de tráfico por reglas. |
| Parche | Actualización que corrige una vulnerabilidad. |
| Mínimo privilegio | Acceso limitado a lo necesario. |
| IOC | Indicador de compromiso. |
| Incidente | Evento confirmado con impacto en seguridad. |
| ISO 27001 | Norma de sistemas de gestión de seguridad de la información. |
| DLP | Prevención de pérdida de datos. |
| RTO | Tiempo objetivo de recuperación. |
| RPO | Punto objetivo de recuperación. |

## 17. Referencias oficiales

- [CISA Cybersecurity Best Practices](https://www.cisa.gov/topics/cybersecurity-best-practices) — Documentación oficial. Consultado: 2026-12-11.
- [NIST Cybersecurity Framework 2.0](https://www.nist.gov/cyberframework) — Documentación oficial. Consultado: 2026-12-11.
- [NIST SP 800-61r3: Incident Response Recommendations](https://csrc.nist.gov/pubs/sp/800/61/r3/final) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Defender for Endpoint documentation](https://learn.microsoft.com/en-us/defender-endpoint/) — Documentación oficial. Consultado: 2026-12-11.
- [BitLocker overview](https://learn.microsoft.com/en-us/windows/security/operating-system-security/data-protection/bitlocker/) — Documentación oficial. Consultado: 2026-12-11.
- [Advanced security audit policy settings](https://learn.microsoft.com/en-us/windows/security/threat-protection/auditing/advanced-security-audit-policy-settings) — Documentación oficial. Consultado: 2026-12-11.
- [ISO/IEC 27001:2022](https://www.iso.org/standard/27001) — Documentación oficial. Consultado: 2026-12-11.
- [No More Ransom Project](https://www.nomoreransom.org/) — Iniciativa oficial de Europol y socios. Consultado: 2026-12-11.
- [CISA Known Exploited Vulnerabilities Catalog](https://www.cisa.gov/known-exploited-vulnerabilities-catalog) — Documentación oficial. Consultado: 2026-12-11.
- [Autoridad Nacional de Protección de Datos Personales del Perú](https://www.gob.pe/anpd) — Entidad oficial. Consultado: 2026-12-11.

## 18. Enlaces a módulos relacionados

- Módulo 09 — Linux: [README](../09-linux/README.md), para hardening de servidores y revisión de logs.
- Módulo 03 — Windows: administración de usuarios, permisos y actualizaciones.
- Módulo 06 — Windows Server: directivas, auditoría y servicios de dominio.
- Módulo 08 — Microsoft 365: correo, identidad y controles en la nube.
- Módulo 13 — Servidores y respaldos: estrategia 3-2-1 y pruebas de restauración.
- Módulo 16 — ITIL y mesa de ayuda: gestión de incidentes y comunicación.

## 19. Criterio de avance

El estudiante avanza cuando puede revisar un endpoint con comandos, explicar el riesgo de cada hallazgo, proponer un control proporcional y ejecutar una contención inicial sin destruir evidencia. También debe saber cuándo detenerse y escalar. La seguridad se demuestra con evidencia verificable, no con afirmaciones.
