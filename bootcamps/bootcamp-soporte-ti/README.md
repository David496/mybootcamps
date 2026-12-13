# Bootcamp Profesional de Soporte de TI, Asistencia de Sistemas y Administración de Infraestructura

**Repositorio de formación técnica · Versión 1.0 · Diciembre 2026**

Este repositorio contiene un programa intensivo y práctico para formar a un profesional capaz de incorporarse a un departamento de TI y desempeñarse en soporte de primer y segundo nivel, asistencia de sistemas y tareas iniciales de administración de infraestructura. No es una colección de definiciones: cada módulo incluye procedimientos reproducibles, comandos, laboratorios, escenarios empresariales, diagnóstico de fallas, seguridad y documentación.

El material está pensado para el contexto laboral hispanohablante, con especial atención al mercado peruano (Lima y provincias), sin inventar cifras salariales ni requisitos de empresas específicas. Las competencias descritas se basan en funciones habituales de puestos como soporte técnico, asistente de TI, asistente de sistemas, help desk, service desk, analista de soporte y administrador de sistemas junior.

---

## 1. Propósito

Formar un técnico versátil que pueda:

- Preparar, instalar y mantener estaciones de trabajo Windows.
- Diagnosticar y resolver fallas de hardware, software, red y periféricos.
- Administrar usuarios, grupos, permisos y recursos compartidos.
- Comprender y operar redes LAN pequeñas y medianas.
- Instalar y administrar servicios básicos de Windows Server y Linux.
- Trabajar con Active Directory, DNS, DHCP y políticas de grupo.
- Dar soporte a Microsoft 365: Outlook, Exchange Online, Teams, SharePoint y OneDrive.
- Gestionar impresoras, inventario, tickets, respaldos y monitoreo.
- Aplicar controles de ciberseguridad y responder a incidentes iniciales.
- Automatizar tareas con PowerShell, Bash y Python básico.
- Documentar infraestructura, procedimientos e incidentes con estándares profesionales.
- Atender usuarios con comunicación clara, ética y orientación a resultados.

El objetivo no es convertir al estudiante en especialista de cada tecnología, sino construir una base amplia, sólida y empleable, con la profundidad suficiente para resolver problemas reales y continuar especializándose.

---

## 2. Perfil del estudiante

- Bachiller en Ingeniería de Software o carrera afín.
- Conocimientos generales de informática, sistemas operativos y programación.
- Sin experiencia obligatoria en redes, servidores, hardware empresarial o administración de sistemas.
- Interés en trabajar en empresas privadas, entidades públicas, colegios, universidades, clínicas, empresas de servicios u organizaciones de tamaño pequeño y mediano.

## 3. Perfil profesional esperado al finalizar

Al completar los 21 módulos y los cinco proyectos, el estudiante debería poder postular a puestos de:

- Soporte técnico / Técnico de soporte TI.
- Asistente de TI / Asistente de sistemas / Auxiliar de sistemas.
- Help Desk / Service Desk.
- Analista de soporte técnico junior.
- Soporte de infraestructura junior.
- Administrador de sistemas junior (con supervisión).

Y desempeñar tareas como preparación de equipos, atención de incidencias, administración de cuentas, soporte de red, mantenimiento preventivo, inventario, respaldos, documentación y automatización básica.

---

## 4. Estructura del repositorio

```text
bootcamp-soporte-ti/
├── README.md                     ← este documento
├── ROADMAP.md                    ← ruta de aprendizaje y dependencias
├── GLOSARIO.md                   ← términos y acrónimos
├── REFERENCIAS.md                ← documentación oficial consultada
├── HERRAMIENTAS.md               ← software, licencias y descargas
├── LABORATORIOS.md               ← índice de laboratorios
├── ENTORNOS-DE-PRACTICA.md       ← laboratorio base y máquinas virtuales
├── GUIA-ESTILO.md                ← estándares de redacción del material
│
├── 01-fundamentos-ti/
├── 02-hardware-mantenimiento/
├── 03-windows/
├── 04-redes/
├── 05-troubleshooting/
├── 06-windows-server/
├── 07-active-directory/
├── 08-microsoft-365/
├── 09-linux/
├── 10-impresoras-perifericos/
├── 11-ciberseguridad/
├── 12-virtualizacion/
├── 13-servidores-respaldos/
├── 14-cloud-computing/
├── 15-powershell-automatizacion/
├── 16-itil-mesa-ayuda/
├── 17-inventario-activos/
├── 18-monitoreo-infraestructura/
├── 19-telefonia-colaboracion/
├── 20-documentacion-tecnica/
├── 21-entorno-laboral/
│
└── proyectos/
    ├── proyecto-01-estacion-trabajo/
    ├── proyecto-02-infraestructura-windows-server/
    ├── proyecto-03-mesa-ayuda/
    ├── proyecto-04-infraestructura-integral/
    └── proyecto-05-automatizacion/
```

Cada módulo contiene un `README.md`, lecciones temáticas y un `LABORATORIO.md`. Los proyectos contienen su propio README, documentos de implementación y validación.

---

## 5. Descripción de los módulos

| # | Módulo | Enfoque | Resultado principal |
|---|---|---|---|
| 01 | Fundamentos de TI | Organización, roles, niveles de soporte, ética | Mapa de un departamento de TI y flujo de incidencias |
| 02 | Hardware y mantenimiento | Componentes, diagnóstico, ensamble, ESD | Equipo diagnosticado y mantenido con informe |
| 03 | Windows | Instalación, usuarios, discos, red, recuperación | Estación Windows configurada y documentada |
| 04 | Redes | OSI/TCP-IP, subnetting, VLAN, Wi-Fi, cableado | Red pequeña diseñada y diagnosticada |
| 05 | Troubleshooting | Metodología, logs, causa raíz, escalamiento | Casos resueltos con informe técnico |
| 06 | Windows Server | Instalación, roles, SMB, administración remota | Servidor de archivos operativo |
| 07 | Active Directory | Dominio, OU, usuarios, GPO, Kerberos | Dominio `andes.local` funcional |
| 08 | Microsoft 365 | Licencias, Exchange, Teams, SharePoint, Intune | Tenant administrado y casos resueltos |
| 09 | Linux | Comandos, permisos, systemd, SSH, UFW | Servidor Linux administrado por SSH |
| 10 | Impresoras y periféricos | Tecnologías, spooler, escaneo | Impresora de red y escaneo a carpeta |
| 11 | Ciberseguridad | Amenazas, hardening, incidentes, marcos | Checklist de seguridad y respuesta inicial |
| 12 | Virtualización | Hipervisores, redes virtuales, Docker | Laboratorio virtualizado reutilizable |
| 13 | Servidores y respaldos | RAID, NAS/SAN, 3-2-1, RPO/RTO | Plan de respaldo y restauración probado |
| 14 | Cloud | IaaS/PaaS/SaaS, Azure, AWS, GCP, costos | Recursos cloud desplegados y controlados |
| 15 | PowerShell | Objetos, pipeline, scripts, remoting | Kit de scripts de soporte |
| 16 | ITIL y mesa de ayuda | Incidentes, SLA, cambios, GLPI | Mesa de ayuda operativa con métricas |
| 17 | Inventario y activos | CMDB, ciclo de vida, auditoría, bajas | Inventario y actas de entrega |
| 18 | Monitoreo | Métricas, SNMP, Zabbix, Grafana, logs | Panel de monitoreo y alertas |
| 19 | Telefonía y colaboración | VoIP, SIP, QoS, salas AV | Sala de reuniones y extensión IP funcional |
| 20 | Documentación técnica | Diagramas, SOP, Markdown, Mermaid | Paquete documental profesional |
| 21 | Entorno laboral | Rutinas, proveedores, CV, entrevistas | Portafolio y plan de inserción laboral |

---

## 6. Proyectos integradores

1. **Estación de trabajo empresarial:** preparar un equipo completo para un nuevo colaborador, con seguridad, correo, impresoras, inventario y acta de entrega.
2. **Infraestructura con Windows Server:** dominio, DNS, DHCP, OU, usuarios, GPO, carpetas compartidas y estaciones unidas al dominio.
3. **Mesa de ayuda empresarial:** GLPI con categorías, SLA, activos, base de conocimiento, reportes e indicadores.
4. **Infraestructura integral:** empresa de 80 usuarios y dos sedes, con red segmentada, servidores, Microsoft 365, respaldos, seguridad, monitoreo y automatización.
5. **Automatización y administración remota:** inventario, reportes CSV, administración de usuarios, tareas programadas y PowerShell Remoting.

Los proyectos se apoyan en los módulos, pero pueden ejecutarse en paralelo cuando el estudiante ya domina los prerrequisitos indicados en cada README.

---

## 7. Metodología

Cada tema se desarrolla en cinco capas:

1. **Concepto:** qué es, para qué sirve y cómo funciona.
2. **Práctica:** procedimiento paso a paso con comandos y verificación.
3. **Contexto:** escenario empresarial y decisiones profesionales.
4. **Diagnóstico:** síntomas, hipótesis, herramientas y causa raíz.
5. **Documentación:** qué registrar, cómo evidenciar y cómo comunicar.

La carga sugerida es de **16 semanas, 20 horas semanales (320 horas)**, incluyendo lectura, laboratorios y proyectos. El estudiante puede ajustar el ritmo; el `ROADMAP.md` propone una secuencia y rutas alternativas.

No hay exámenes ni cuestionarios. El avance se demuestra con laboratorios entregables, configuraciones verificables y documentación. Las preguntas de repaso de las lecciones son conceptuales y no se califican.

---

## 8. Herramientas principales

- **Sistemas operativos:** Windows 10/11, Windows Server 2022/2025 (evaluación), Ubuntu Server 24.04 LTS, Debian 12/13, Linux Mint.
- **Virtualización:** VirtualBox, Hyper-V, VMware Workstation Player/Pro.
- **Redes:** Cisco Packet Tracer, Wireshark, Nmap, PuTTY/OpenSSH.
- **Administración:** PowerShell, Windows Admin Center, RSAT, Active Directory, Microsoft Entra ID.
- **Productividad:** Microsoft 365 (Outlook, Teams, SharePoint, OneDrive, Excel).
- **Mesa de ayuda:** GLPI, Zammad, Jira Service Management, ServiceNow, Freshservice.
- **Inventario:** GLPI Inventory, Snipe-IT, Microsoft Intune.
- **Monitoreo:** Zabbix, PRTG, Grafana.
- **Seguridad:** Microsoft Defender, Windows Firewall, BitLocker, Wireshark.
- **Automatización:** PowerShell, Bash, Python básico.
- **Cloud:** Microsoft Azure, AWS, Google Cloud (capas gratuitas o créditos de prueba, según disponibilidad).

En `HERRAMIENTAS.md` se detalla propósito, licenciamiento, requisitos y enlaces oficiales. No se incluyen claves de licencia ni se promueve el uso de software pirata.

---

## 9. Cómo usar este repositorio

1. Lee `ROADMAP.md` y elige una ruta (soporte L1, soporte L2 o administración junior).
2. Prepara el laboratorio según `ENTORNOS-DE-PRACTICA.md`.
3. Estudia el README del módulo y sigue las lecciones en orden.
4. Ejecuta el laboratorio y guarda evidencias en una carpeta personal.
5. Aplica lo aprendido en el proyecto integrador correspondiente.
6. Documenta cada práctica con el formato de `20-documentacion-tecnica/`.
7. Al terminar, actualiza tu CV y portafolio con los entregables reales.

Los enlaces internos usan rutas relativas. Si mueves archivos, actualiza las referencias.

---

## 10. Caso empresarial de referencia

Para dar coherencia a los ejercicios se utiliza una empresa ficticia:

- **Andes Soluciones S.A.C.**, sede principal en Lima y sede secundaria en Arequipa.
- 80 usuarios, 60 en Lima y 20 en Arequipa.
- Dominio `andes.local`.
- Red principal `192.168.10.0/24`; sede secundaria `192.168.20.0/24`.
- Servidores: `SRV-DC01` (192.168.10.10), `SRV-FS01` (192.168.10.11), `SRV-APP01` (192.168.10.12).
- Impresora de red `IMP-LIMA01` (192.168.10.50).
- Microsoft 365 con Exchange Online, Teams, SharePoint y OneDrive.
- Mesa de ayuda con GLPI y SLA definidos.

Cualquier parecido con una empresa real es coincidencia. No se utilizan datos personales reales.

---

## 11. Seguridad, ética y uso responsable

- Ejecuta las prácticas solo en equipos y redes propios o con autorización expresa.
- No uses técnicas de reconocimiento, explotación o evasión contra sistemas de terceros.
- No publiques credenciales, tokens, datos de usuarios ni información confidencial.
- Anonimiza capturas y registros antes de incluirlos en un portafolio.
- Respeta las licencias de software y las políticas de la organización.
- En un entorno laboral, solicita aprobación antes de cambiar configuraciones críticas, aplicar GPO, reiniciar servidores o borrar datos.

---

## 12. Estado y mantenimiento

- Versión 1.0: estructura completa de 21 módulos y 5 proyectos.
- Fecha de elaboración: diciembre de 2026.
- Las tecnologías evolucionan: verifica siempre la documentación oficial vigente antes de aplicar un procedimiento en producción.
- Las referencias y fechas de consulta están en `REFERENCIAS.md`.

---

## 13. Licencia de uso

Material educativo de uso libre para estudio y formación interna, siempre que se conserve la atribución y no se presenten datos inventados como oficiales. Las marcas mencionadas pertenecen a sus respectivos propietarios.
