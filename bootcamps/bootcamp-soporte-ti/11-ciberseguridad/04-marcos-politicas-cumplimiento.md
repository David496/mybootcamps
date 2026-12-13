# Lección 04 — Marcos, políticas y cumplimiento

## Introducción

Los controles técnicos sin gobierno se vuelven inconsistentes: cada técnico configura a su manera, nadie sabe quién aprobó una excepción y la evidencia se pierde. Los marcos aportan estructura, las políticas establecen reglas y el cumplimiento demuestra que esas reglas se aplican. Esta lección conecta la operación diaria con NIST CSF 2.0, CIS Controls, ISO/IEC 27001 y la protección de datos personales.

En Andes Soluciones S.A.C. un cliente corporativo solicitó un cuestionario de seguridad y exige evidencia de controles. La empresa no necesita certificarse de inmediato para responder, pero sí ordenar riesgos, políticas, respaldos, accesos e incidentes. El técnico de soporte participa recolectando evidencia y aplicando procedimientos, no redactando contratos ni asumiendo responsabilidad legal.

## Objetivos de aprendizaje

- Explicar qué es un marco, una política, un estándar y un procedimiento.
- Comparar NIST CSF 2.0, CIS Controls, ISO/IEC 27001 y NIST SP 800-53.
- Construir un registro de riesgos con probabilidad, impacto y tratamiento.
- Redactar una política con alcance, roles, requisitos y excepciones.
- Describir la estructura de ISO/IEC 27001:2022 y su proceso de certificación.
- Aplicar principios de protección de datos personales y derechos de titulares.
- Definir métricas y evidencia para auditar controles.

## 1. Gobierno, riesgo y cumplimiento

| Concepto | Pregunta | Ejemplo |
|---|---|---|
| Gobierno | ¿Quién decide y rinde cuentas? | Comité de seguridad mensual |
| Riesgo | ¿Qué puede pasar y cuánto importa? | Ransomware en servidor de facturación |
| Cumplimiento | ¿Se cumple la norma o contrato? | Ley 29733, ISO 27001, PCI DSS |
| Auditoría | ¿Cómo se demuestra? | Evidencia, logs, muestras |
| Política | ¿Qué se exige? | MFA obligatoria |
| Estándar | ¿Cómo se cumple? | TOTP o FIDO2, no SMS |
| Procedimiento | ¿Quién lo hace paso a paso? | Alta de usuario y entrega de equipo |

La jerarquía documental evita contradicciones: la política define el "qué" y el "porqué"; el estándar define criterios técnicos; el procedimiento describe pasos y responsables; la guía recomienda buenas prácticas. Una política sin procedimiento no se ejecuta; un procedimiento sin política no tiene autoridad.

## 2. Marcos de referencia

| Marco | Naturaleza | Fortaleza | Uso en Andes Soluciones |
|---|---|---|---|
| NIST CSF 2.0 | Marco de gestión | Seis funciones, flexible | Organizar el programa y comunicar madurez |
| CIS Controls v8.1 | Controles prescriptivos | Priorización por grupos | Hoja de ruta técnica |
| ISO/IEC 27001:2022 | Norma certificable de SGSI | Reconocimiento internacional | Objetivo a 12–18 meses |
| ISO/IEC 27002:2022 | Guía de controles | Detalle de implementación | Apoyo para el anexo A |
| NIST SP 800-53 Rev. 5 | Catálogo de controles | Muy completo | Referencia para controles avanzados |
| PCI DSS | Norma de tarjetas | Obligatoria si se procesan pagos | Evaluar alcance con finanzas |
| SOC 2 | Informe de controles | Confianza de clientes | Si se ofrecen servicios en la nube |

### NIST CSF 2.0

| Función | Propósito | Ejemplo de actividad |
|---|---|---|
| Govern | Dirección, roles, riesgo y política | Aprobar política y presupuesto |
| Identify | Inventario, activos y riesgos | Registro de equipos y servicios |
| Protect | Controles preventivos | MFA, parches, cifrado, capacitación |
| Detect | Descubrir incidentes | EDR, logs, alertas, revisiones |
| Respond | Actuar ante incidentes | Contención, comunicación, análisis |
| Recover | Restaurar y aprender | Respaldos, continuidad, lecciones |

### CIS Controls

Los 18 controles de CIS cubren inventario de hardware y software, configuración segura, protección de datos, gestión de accesos, auditoría, respuesta, respaldos y concienciación. Los grupos de implementación IG1, IG2 e IG3 permiten priorizar: una pyme debe dominar IG1 antes de invertir en controles avanzados.

| Prioridad | Control | Evidencia |
|---|---|---|
| 1 | Inventario de activos | CMDB o hoja validada |
| 2 | Inventario de software | Agente o consulta de inventario |
| 3 | Configuración segura | Línea base y excepciones |
| 4 | Control administrativo | Roles y revisiones |
| 5 | Gestión de cuentas | Altas, cambios y bajas |
| 6 | Gestión de accesos | MFA y mínimo privilegio |
| 7 | Vulnerabilidades | Escaneo y parches |
| 8 | Auditoría de logs | Retención y revisión |
| 11 | Recuperación de datos | Restauración probada |
| 14 | Concienciación | Capacitación y simulaciones |
| 17 | Respuesta a incidentes | Runbook y simulacro |

## 3. Gestión de riesgos

El riesgo se gestiona con un proceso repetible: identificar activos, identificar amenazas y vulnerabilidades, estimar probabilidad e impacto, decidir tratamiento, asignar dueño y revisar.

| Tratamiento | Qué hace | Ejemplo |
|---|---|---|
| Mitigar | Reduce probabilidad o impacto | MFA y respaldo inmutable |
| Transferir | Comparte el riesgo | Seguro cibernético, contrato |
| Aceptar | Asume el riesgo con aprobación | Sistema legado sin parche |
| Evitar | Elimina la actividad | Retirar un servicio expuesto |

Un registro de riesgos mínimo:

| ID | Activo | Amenaza | Vulnerabilidad | Prob. | Impacto | Nivel | Control | Dueño | Estado |
|---|---|---|---|---|---|---|---|---|---|
| R-01 | Correo M365 | Phishing | Falta MFA en 20 % | Alta | Alto | Crítico | MFA y filtrado | TI | En curso |
| R-02 | Servidor archivos | Ransomware | Respaldo en línea | Media | Alto | Alto | Copia inmutable | Infra | Planificado |
| R-03 | Laptops | Robo | Disco sin cifrar | Media | Alto | Alto | BitLocker + escrow | Soporte | En curso |
| R-04 | ERP | Insider | Permisos excesivos | Media | Medio | Medio | Revisión trimestral | Finanzas | Cerrado |

El dueño del riesgo es quien tiene autoridad para aceptarlo, no siempre el técnico que lo mitiga. La aceptación se documenta con fecha, justificación y vigencia. Un riesgo crítico sin tratamiento no se "cierra" verbalmente.

## 4. Políticas de seguridad

### Catálogo mínimo para una pyme

| Política | Contenido mínimo | Dueño |
|---|---|---|
| Uso aceptable | Uso de equipos, correo, Internet y datos | Gerencia |
| Contraseñas y MFA | Longitud, gestor, MFA, excepciones | TI / Seguridad |
| Control de acceso | Altas, bajas, roles, revisión | TI |
| Trabajo remoto y BYOD | VPN, equipos, datos, soporte | TI / RR. HH. |
| Clasificación de datos | Niveles, manejo, retención | Seguridad |
| Respaldo y continuidad | Frecuencia, retención, pruebas, RTO/RPO | Infraestructura |
| Respuesta a incidentes | Roles, escalamiento, comunicación | Seguridad |
| Correo y phishing | Reporte, adjuntos, suplantación | TI |
| Dispositivos extraíbles | USB autorizados, cifrado | TI |
| Proveedores | Due diligence, contratos, accesos | Compras / Legal |
| Concienciación | Capacitación, simulaciones, métricas | RR. HH. / TI |
| Privacidad | Datos personales, derechos, brechas | Legal / DPO |

### Anatomía de una política

1. **Propósito**: qué riesgo se gestiona.
2. **Alcance**: sedes, sistemas, usuarios y excepciones.
3. **Definiciones**: términos y acrónimos.
4. **Roles y responsabilidades**: quién aprueba, ejecuta y audita.
5. **Requisitos**: reglas verificables, no deseos.
6. **Excepciones**: solicitud, aprobación, vigencia y registro.
7. **Incumplimiento**: consecuencias y proceso.
8. **Revisión**: frecuencia y responsable.
9. **Referencias**: normas y documentos relacionados.
10. **Historial de cambios**: versión, fecha y autor.

Una política debe ser aprobada por la dirección, comunicada, comprensible y revisada. Si nadie la conoce o no se puede verificar, es un documento decorativo.

## 5. ISO/IEC 27001:2022

ISO/IEC 27001 es una norma internacional para establecer, implementar, mantener y mejorar un Sistema de Gestión de Seguridad de la Información (SGSI). No certifica un producto ni garantiza ausencia de incidentes: certifica que la organización gestiona el riesgo de forma sistemática.

### Estructura

| Bloque | Cláusulas | Contenido |
|---|---|---|
| Requisitos | 4–10 | Contexto, liderazgo, planificación, apoyo, operación, evaluación, mejora |
| Anexo A | 93 controles | Organizativos (37), personas (8), físicos (14), tecnológicos (34) |

Cláusulas clave:

- **4. Contexto**: partes interesadas, alcance y procesos.
- **5. Liderazgo**: política, roles y compromiso de la dirección.
- **6. Planificación**: riesgos, oportunidades y objetivos.
- **7. Apoyo**: recursos, competencia, concienciación y documentación.
- **8. Operación**: ejecutar lo planificado y controlar proveedores.
- **9. Evaluación**: seguimiento, auditoría interna y revisión por la dirección.
- **10. Mejora**: no conformidades, acciones correctivas y mejora continua.

El Anexo A es un catálogo de controles; la organización selecciona los aplicables en la Declaración de Aplicabilidad (SoA), justifica exclusiones y mantiene evidencia. No se implementan los 93 controles por obligación mecánica: se eligen según riesgo y contexto.

### Proceso de certificación

1. Definir alcance y límites del SGSI.
2. Realizar análisis de brechas contra la norma.
3. Identificar activos y evaluar riesgos.
4. Redactar políticas, SoA y plan de tratamiento.
5. Implementar controles y recolectar evidencia.
6. Ejecutar auditoría interna y revisión por la dirección.
7. Contratar auditoría de certificación: etapa 1 (documentación y preparación) y etapa 2 (eficacia).
8. Mantener auditorías de seguimiento anuales y recertificación cada tres años.

La certificación requiere compromiso de dirección, no solo trabajo de TI. Un consultor puede apoyar, pero no puede sustituir la operación ni la evidencia.

## 6. Protección de datos personales y privacidad

Dato personal es toda información que identifica o hace identificable a una persona natural. Incluye nombre, DNI, correo, teléfono, dirección, datos laborales, imágenes y, en ciertos casos, datos sensibles como salud o biometría.

| Principio | Qué exige | Ejemplo |
|---|---|---|
| Legalidad | Base legal y consentimiento cuando aplique | Formulario informado |
| Finalidad | Uso determinado y legítimo | Datos de clientes solo para facturar |
| Minimización | Solo lo necesario | No pedir fecha de nacimiento sin uso |
| Calidad | Datos exactos y actualizados | Corrección de dirección |
| Seguridad | Medidas técnicas y organizativas | Cifrado, accesos, logs |
| Retención | Plazo definido y eliminación | Borrar CV después del proceso |
| Transparencia | Informar el tratamiento | Política de privacidad |
| Responsabilidad | Demostrar cumplimiento | Registro de actividades |

En Perú, la Ley N.° 29733, Ley de Protección de Datos Personales, y su reglamento vigente regulan el tratamiento; la Autoridad Nacional de Protección de Datos Personales (ANPD) supervisa. Si la empresa atiende personas en la Unión Europea, puede aplicar el GDPR (Reglamento General de Protección de Datos). La obligación concreta se valida con legal, no se improvisa desde soporte.

### Derechos de los titulares

| Derecho | Contenido | Canal |
|---|---|---|
| Acceso | Conocer qué datos se tratan | Solicitud formal |
| Rectificación | Corregir datos inexactos | Solicitud formal |
| Cancelación | Eliminar datos cuando corresponda | Solicitud formal |
| Oposición | Oponerse a un tratamiento | Solicitud formal |
| Portabilidad | Recibir datos en formato usable | Según normativa aplicable |

El área legal define plazos y procedimientos. Soporte no entrega bases de datos completas ni elimina registros sin validar la solicitud y la retención obligatoria.

### Ciclo de vida y brechas

```mermaid
flowchart LR
  C[Recolección] --> U[Uso]
  U --> A[Almacenamiento]
  A --> T[Transferencia]
  T --> R[Retención]
  R --> D[Eliminación]
  A --> B[Brecha]
  B --> N[Evaluación y notificación]
```

Ante una brecha: contener, evaluar datos y titulares afectados, documentar, notificar según obligación legal y política, y tomar acciones correctivas. No se comunica a los afectados sin validar el alcance con legal y dirección.

## 7. Métricas, evidencia y auditoría

| Métrica | Fórmula | Meta de ejemplo |
|---|---|---|
| Cobertura MFA | Cuentas con MFA / cuentas activas | 100 % críticas |
| Cumplimiento de parches | Equipos al día / equipos inventariados | ≥ 95 % |
| Cifrado | Laptops con BitLocker / laptops | 100 % |
| Respaldo exitoso | Tareas exitosas / tareas ejecutadas | ≥ 99 % |
| Restauración probada | Pruebas válidas / pruebas planificadas | 100 % |
| Tiempo de detección | Promedio alerta a ticket | ≤ 1 hora |
| Tiempo de contención | Promedio ticket a aislamiento | ≤ 4 horas |
| Phishing reportado | Reportes / correos simulados | ≥ 60 % |

La evidencia debe ser verificable, fechada y trazable: captura de consola, exportación de eventos, reporte de herramienta, ticket, acta de aprobación. Una captura sin fecha ni equipo no es evidencia fuerte. Se conserva según retención y se protege como información interna.

### Recolección de evidencia técnica

```powershell
$destino = "C:\Auditoria\2026-12"
New-Item -ItemType Directory -Path $destino -Force | Out-Null

Get-ComputerInfo | Select-Object CsName, WindowsProductName, OsVersion, OsBuildNumber |
  Format-List | Out-File "$destino\equipo.txt"

Get-MpComputerStatus |
  Select-Object AntivirusEnabled, RealTimeProtectionEnabled, IsTamperProtected,
    AntivirusSignatureVersion, AntivirusSignatureLastUpdated |
  Format-List | Out-File "$destino\defender.txt"

Get-NetFirewallProfile |
  Select-Object Name, Enabled, DefaultInboundAction, DefaultOutboundAction |
  Format-Table -AutoSize | Out-File "$destino\firewall.txt"

Get-BitLockerVolume |
  Select-Object MountPoint, VolumeStatus, ProtectionStatus, EncryptionMethod |
  Format-Table -AutoSize | Out-File "$destino\bitlocker.txt"

auditpol /get /category:* | Out-File "$destino\auditoria.txt"

Get-HotFix | Sort-Object InstalledOn -Descending |
  Select-Object -First 15 HotFixID, InstalledOn |
  Format-Table -AutoSize | Out-File "$destino\parches.txt"
```

Estos comandos son de solo lectura y producen evidencia para un control. No sustituyen una auditoría formal ni una revisión de configuración completa.

## 8. Caso de uso empresarial

**Situación**: un cliente corporativo exige a Andes Soluciones S.A.C. demostrar controles de seguridad y anuncia una evaluación de proveedor. La empresa no está certificada en ISO 27001.

**Diagnóstico de brechas**:

| Brecha | Riesgo | Acción | Plazo |
|---|---|---|---|
| Inventario incompleto | No se sabe qué proteger | CMDB y agente de inventario | 1 mes |
| MFA parcial en M365 | Robo de credenciales | Despliegue por fases | 2 meses |
| Respaldo sin prueba | Pérdida permanente | Restauración trimestral documentada | 1 mes |
| Sin política aprobada | Decisiones inconsistentes | Aprobar catálogo mínimo | 2 meses |
| Sin runbook de incidentes | Respuesta improvisada | Redactar y simular | 2 meses |
| BitLocker parcial | Fuga por robo | Cifrar flota y escrow | 3 meses |
| Sin registro de riesgos | Priorización arbitraria | Matriz y comité | 1 mes |

**Respuesta al cliente**: cuestionario con evidencia de controles existentes, plan de mejora con fechas y declaración honesta de lo que falta. No se afirma cumplimiento ISO sin certificación. La transparencia es preferible a una respuesta falsa que se caiga en la auditoría.

**Verificación**: el comité revisa avances mensuales; cada control tiene dueño, evidencia y fecha; el cliente recibe el plan y las limitaciones conocidas.

## 9. Diagnóstico de problemas

| Síntoma | Causa probable | Comprobación | Acción |
|---|---|---|---|
| Política no se cumple | Sin comunicación o sin procedimiento | Entrevistas, muestras | Capacitar y simplificar |
| Auditoría sin evidencia | Recolección tardía | Revisar repositorio | Definir evidencia por control |
| Excepciones infinitas | Sin vigencia ni aprobación | Registro de excepciones | Fecha y dueño obligatorios |
| Riesgos sin dueño | Matriz decorativa | Revisión del registro | Asignar y priorizar |
| Métricas contradictorias | Definiciones distintas | Ficha de indicador | Unificar fórmula y fuente |
| Proveedor sin evaluación | Proceso informal | Contratos y accesos | Due diligence y cláusulas |
| Incidente no notificado | Falta de procedimiento | Timeline y decisiones | Corregir y capacitar |

## 10. Buenas prácticas

- Empezar por inventario, identidad, respaldo y respuesta; son la base.
- Aprobar políticas breves, claras y verificables.
- Asignar dueño y fecha a cada riesgo y acción.
- Medir pocos indicadores, pero con definición estable.
- Recolectar evidencia durante la operación, no la noche antes de la auditoría.
- Revisar accesos y privilegios trimestralmente.
- Probar restauraciones y simulacros de incidente.
- Evaluar proveedores antes de dar acceso.
- Documentar excepciones con vigencia y aprobación.
- Tratar la privacidad desde el diseño, no como trámite final.

## 11. Errores que debe evitar un profesional

- Comprar herramientas antes de definir riesgos y procesos.
- Copiar políticas de Internet sin adaptarlas al negocio.
- Declarar cumplimiento ISO 27001 sin certificación.
- Mantener una matriz de riesgos que nadie revisa.
- Auditar solo documentos y no la eficacia real.
- Ignorar datos personales en correos, tickets y respaldos.
- Notificar una brecha sin evaluar alcance y obligaciones.
- Dar acceso a proveedores sin contrato ni fecha de expiración.
- Usar métricas que se pueden manipular fácilmente.

## 12. Ejemplo práctico guiado

**Objetivo**: construir un registro de riesgos y una política de contraseñas mínima para Andes Soluciones.

**Registro de riesgos (extracto)**:

| ID | Activo | Amenaza | Vulnerabilidad | Prob. | Impacto | Nivel | Tratamiento | Dueño | Fecha |
|---|---|---|---|---|---|---|---|---|---|
| R-01 | Correo M365 | Phishing | MFA incompleta | Alta | Alto | Crítico | Mitigar | TI | 2026-12-31 |
| R-02 | Servidor archivos | Ransomware | Respaldo conectado | Media | Alto | Alto | Mitigar | Infra | 2026-11-30 |
| R-03 | Laptop gerencia | Robo | Sin BitLocker | Media | Alto | Alto | Mitigar | Soporte | 2026-12-15 |
| R-04 | ERP | Error humano | Sin capacitación | Alta | Medio | Alto | Mitigar | RR. HH. | 2027-01-31 |

**Política de contraseñas y MFA (esquema)**:

```text
1. Propósito: proteger identidades y reducir el riesgo de acceso no autorizado.
2. Alcance: todas las cuentas corporativas, incluidos proveedores.
3. Requisitos:
   - Contraseña de al menos 14 caracteres o frase de paso.
   - Una contraseña distinta por servicio, gestionada con gestor aprobado.
   - MFA obligatoria en correo, VPN, administración y aplicaciones críticas.
   - Prohibido compartir contraseñas o almacenarlas en texto plano.
   - Rotación solo ante sospecha de compromiso o indicación de seguridad.
4. Excepciones: solicitud a seguridad, aprobación del dueño del riesgo, vigencia máxima de 90 días.
5. Incumplimiento: reporte a jefatura y acciones según política de RR. HH.
6. Revisión: anual o ante un incidente relevante.
```

**Verificación**: cada riesgo tiene dueño y fecha; la política tiene alcance, requisitos verificables y proceso de excepción; el comité la aprueba y se comunica. La evidencia se guarda en el repositorio documental con control de versiones.

## 13. Preguntas de repaso

1. ¿Qué diferencia hay entre política, estándar y procedimiento?
2. ¿Cuáles son las seis funciones de NIST CSF 2.0?
3. ¿Qué aportan los CIS Controls frente a ISO 27001?
4. ¿Qué es un registro de riesgos y quién es su dueño?
5. ¿Cuáles son los cuatro tratamientos del riesgo?
6. ¿Qué contiene la Declaración de Aplicabilidad?
7. ¿Qué significa que ISO 27001 certifica un SGSI y no un producto?
8. ¿Qué principios aplican al tratamiento de datos personales?
9. ¿Qué evidencia demuestra un control de parches?
10. ¿Por qué no se declara cumplimiento sin auditoría?

## Referencias

- [ISO/IEC 27001:2022](https://www.iso.org/standard/27001) — Documentación oficial. Consultado: 2026-12-11.
- [ISO/IEC 27002:2022](https://www.iso.org/standard/75652.html) — Documentación oficial. Consultado: 2026-12-11.
- [NIST Cybersecurity Framework 2.0](https://www.nist.gov/cyberframework) — Documentación oficial. Consultado: 2026-12-11.
- [NIST SP 800-53 Rev. 5](https://csrc.nist.gov/pubs/sp/800/53/r5/upd1/final) — Documentación oficial. Consultado: 2026-12-11.
- [CIS Critical Security Controls](https://www.cisecurity.org/controls) — Documentación oficial. Consultado: 2026-12-11.
- [PCI Security Standards Council](https://www.pcisecuritystandards.org/) — Documentación oficial. Consultado: 2026-12-11.
- [Autoridad Nacional de Protección de Datos Personales del Perú](https://www.gob.pe/anpd) — Entidad oficial. Consultado: 2026-12-11.
- [Reglamento General de Protección de Datos (UE) 2016/679](https://eur-lex.europa.eu/eli/reg/2016/679/oj) — Texto oficial. Consultado: 2026-12-11.
- [NIST Privacy Framework](https://www.nist.gov/privacy-framework) — Documentación oficial. Consultado: 2026-12-11.
