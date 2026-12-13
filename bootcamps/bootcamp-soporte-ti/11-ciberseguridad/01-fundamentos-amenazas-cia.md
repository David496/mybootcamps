# Lección 01 — Fundamentos, amenazas y tríada CIA

## Introducción

Antes de instalar una herramienta o aplicar una política, el técnico necesita un modelo mental común: qué protege, de quién, con qué probabilidad y con qué impacto. Esta lección define los conceptos base de ciberseguridad y los aplica a las amenazas más frecuentes en una pyme: malware, ransomware, phishing, fuerza bruta y robo de credenciales.

En Andes Soluciones S.A.C. la información crítica incluye facturación, contratos, datos de clientes y credenciales de acceso a Microsoft 365. Un incidente no se mide solo en horas de soporte: se mide en confianza, continuidad y obligaciones legales. El objetivo es que cada control tenga una razón y cada alerta una respuesta proporcionada.

## Objetivos de aprendizaje

- Explicar confidencialidad, integridad y disponibilidad con ejemplos de la empresa.
- Diferenciar amenaza, vulnerabilidad, riesgo, impacto y control.
- Describir la superficie de ataque de un endpoint y de una cuenta corporativa.
- Reconocer familias de malware y sus señales defensivas.
- Identificar correos de phishing y pasos seguros de reporte.
- Explicar fuerza bruta, password spraying y credential stuffing.
- Aplicar defensa en profundidad y verificación en capas.

## 1. La tríada CIA

| Propiedad | Definición | Ejemplo en Andes Soluciones | Control típico |
|---|---|---|---|
| Confidencialidad | Solo personas autorizadas acceden | Datos de clientes en SharePoint | Permisos, MFA, cifrado, DLP |
| Integridad | La información es exacta y no fue alterada | Facturas y asientos contables | Control de cambios, hashes, auditoría |
| Disponibilidad | El servicio está cuando se necesita | Correo y servidor de archivos | Respaldos, redundancia, antiransomware |

Los tres objetivos compiten. Cifrar un disco mejora la confidencialidad, pero si se pierde la clave se pierde la disponibilidad. Un respaldo mejora la disponibilidad, pero si está en un servidor comprometido puede propagar el daño. El análisis de riesgo consiste en equilibrar esas tensiones con evidencia.

### Propiedades adicionales

- **Autenticidad**: la identidad declarada es real; se apoya en MFA y firmas digitales.
- **Trazabilidad**: se puede reconstruir quién hizo qué y cuándo; depende de logs confiables.
- **Privacidad**: los datos personales se tratan conforme a su finalidad y base legal.
- **No repudio**: una acción firmada no puede negarse fácilmente; requiere PKI y custodia de claves.

## 2. Amenaza, vulnerabilidad, riesgo y control

| Concepto | Pregunta que responde | Ejemplo |
|---|---|---|
| Activo | ¿Qué protejo? | Servidor de archivos, cuenta de gerencia, base de clientes |
| Amenaza | ¿Quién o qué puede dañarlo? | Ransomware, empleado descuidado, falla eléctrica |
| Vulnerabilidad | ¿Qué debilidad permite el daño? | Windows sin parche, contraseña reutilizada, puerto RDP expuesto |
| Riesgo | ¿Qué probabilidad e impacto hay? | Alta probabilidad de phishing con impacto alto en facturación |
| Control | ¿Qué reduce el riesgo? | MFA, filtrado de correo, EDR, respaldo inmutable |
| Riesgo residual | ¿Qué queda después del control? | Phishing sofisticado que evade filtros |

El riesgo se evalúa cualitativamente con probabilidad e impacto:

| Probabilidad \ Impacto | Bajo | Medio | Alto |
|---|---|---|---|
| Alta | Medio | Alto | Crítico |
| Media | Bajo | Medio | Alto |
| Baja | Bajo | Bajo | Medio |

Un riesgo crítico exige acción inmediata o aceptación formal de la dirección. El técnico no decide solo qué riesgo aceptar: propone controles y documenta el residual.

## 3. Superficie de ataque

La superficie de ataque es todo punto por el que un atacante puede interactuar con el sistema. En un endpoint corporativo incluye:

- Aplicaciones instaladas y sus actualizaciones.
- Navegador, extensiones y documentos con macros.
- Puertos abiertos y servicios en escucha.
- Cuentas locales, credenciales guardadas y sesiones activas.
- Correo, Teams, SharePoint y enlaces.
- Dispositivos USB y Bluetooth.
- Red Wi-Fi y VPN.
- Proveedores y software de terceros.

Reducir la superficie es más efectivo que detectar cada ataque: menos servicios, menos privilegios, menos aplicaciones y menos datos innecesarios en el equipo.

## 4. Actores y motivaciones

| Actor | Motivación | Capacidad típica | Ejemplo de riesgo |
|---|---|---|---|
| Ciberdelincuente | Dinero | Media-alta, herramientas automatizadas | Ransomware, fraude de facturas |
| Insider negligente | Error | Baja | Enviar datos al destinatario equivocado |
| Insider malicioso | Venganza o lucro | Media | Copiar clientes antes de renunciar |
| Competencia | Información | Media | Robo de propuestas o precios |
| Hacktivista | Ideología | Variable | Defacement o filtración |
| Estado-nación | Espionaje | Muy alta | Intrusión persistente y sigilosa |
| Cadena de suministro | Acceso indirecto | Alta | Proveedor comprometido |

Para una pyme, el riesgo más probable no es un ataque sofisticado de Estado, sino phishing, credenciales débiles, RDP expuesto y respaldos no probados. Priorizar lo probable y de alto impacto es más útil que comprar la herramienta de moda.

## 5. Tácticas de ataque y mapped defensivo

MITRE ATT&CK es una base de conocimiento de tácticas y técnicas observadas. Se usa para organizar detecciones y controles, no para ejecutar ataques.

```mermaid
flowchart LR
  R[Reconocimiento] --> IA[Acceso inicial]
  IA --> EX[Ejecución]
  EX --> PE[Persistencia]
  PE --> PR[Escalada de privilegios]
  PR --> LM[Movimiento lateral]
  LM --> CO[Recolección]
  CO --> EF[Exfiltración]
  EF --> IM[Impacto]
```

| Fase | Qué busca el atacante | Control defensivo |
|---|---|---|
| Reconocimiento | Correos, nombres, tecnología | Minimizar información pública, concienciación |
| Acceso inicial | Phishing, credenciales, VPN | Filtrado, MFA, parches, restricción de RDP |
| Ejecución | Correr código | Application control, macros bloqueadas, EDR |
| Persistencia | Sobrevivir reinicios | Monitoreo de servicios, tareas y Run keys |
| Escalada | Obtener admin | Mínimo privilegio, LAPS, parches |
| Movimiento lateral | Llegar a servidores | Segmentación, credenciales distintas por nivel |
| Exfiltración | Sacar datos | Proxy, DLP, monitoreo de salida |
| Impacto | Cifrar o destruir | Respaldos inmutables, respuesta y recuperación |

## 6. Malware

Malware es software con intención maliciosa. Las familias se combinan: un troyano puede instalar un infostealer y luego un ransomware.

| Familia | Cómo actúa | Señal defensiva | Control principal |
|---|---|---|---|
| Virus | Se adjunta a archivos y se propaga al ejecutarlos | Archivos modificados, alertas de AV | Antivirus, parches, evitar ejecutables |
| Gusano | Se propaga solo por red o USB | Tráfico anómalo, propagación rápida | Segmentación, bloqueo de medios, parches |
| Troyano | Se disfraza de software legítimo | Proceso desconocido, conexión saliente | Firma, reputación, application control |
| Ransomware | Cifra datos y exige rescate | Archivos renombrados, nota de rescate | Respaldo, EDR, parches, segmentación |
| Spyware | Espía actividad y datos | Consumo, accesos, extensiones raras | EDR, revisión de software, privacidad |
| Adware | Muestra publicidad no deseada | Ventanas, redirecciones | Desinstalación, navegador gestionado |
| Rootkit | Oculta presencia y privilegios | Herramientas alteradas, comportamiento anómalo | Arranque seguro, EDR, reinstalación |
| Keylogger | Captura teclas y credenciales | Procesos ocultos, accesos anómalos | EDR, MFA, teclado seguro |
| Botnet | Integra el equipo a una red de bots | Conexiones a C2, lentitud | Firewall saliente, EDR, DNS filtering |
| Infostealer | Roba credenciales, cookies y wallets | Sesiones robadas, MFA cansada | MFA resistente a phishing, EDR |
| Fileless | Usa PowerShell/WMI legítimos | 4104, líneas codificadas | Script block logging, AMSI, ASR |

### Ransomware

El ransomware moderno suele operar en dos fases: roba datos antes de cifrar (doble extorsión) y luego cifra los sistemas. Puede entrar por phishing, credenciales robadas, VPN vulnerable o RDP expuesto. Una vez dentro, busca privilegios, desactiva respaldos y se mueve lateralmente.

Señales tempranas: archivos con extensiones extrañas, notas `README.txt` o `HOW_TO_DECRYPT`, aumento de CPU y disco, procesos que recorren carpetas, servicios detenidos, cuentas de administrador creando tareas. La respuesta no es pagar: es contener, preservar evidencia, evaluar respaldos y escalar.

## 7. Phishing e ingeniería social

El phishing es un engaño para que la víctima revele credenciales, apruebe MFA, abra un adjunto o transfiera dinero. La ingeniería social explota urgencia, autoridad, miedo, curiosidad o beneficio.

| Tipo | Canal | Rasgo distintivo |
|---|---|---|
| Phishing masivo | Correo | Mensaje genérico, enlace falso, urgencia |
| Spear phishing | Correo dirigido | Conoce nombre, cargo y contexto |
| Whaling | Correo a directivos | Suplanta gerencia o proveedor |
| BEC | Correo | Fraude de facturación o cambio de cuenta bancaria |
| Vishing | Teléfono | Suplanta soporte, banco o gerencia |
| Smishing | SMS | Enlace corto, paquete o multa falsa |
| Clone phishing | Correo | Copia un mensaje legítimo y cambia el enlace |
| Pretexting | Cualquiera | Historia inventada para obtener datos |
| Baiting | USB o descarga | Ofrece algo atractivo |
| Tailgating | Físico | Entra detrás de una persona autorizada |

### Indicadores en un correo

| Indicador | Qué revisar | Acción |
|---|---|---|
| Remitente | Dominio parecido, `Reply-To` distinto | Verificar por otro canal |
| Urgencia | "En 10 minutos", amenaza de bloqueo | Desconfiar y reportar |
| Enlace | Texto visible distinto del destino | Pasar el cursor sin hacer clic |
| Adjunto | `.zip`, `.iso`, `.html`, macro | No abrir; reportar |
| Saludo | Genérico o incorrecto | Verificar identidad |
| Solicitud | Credenciales, pago, cambio de datos | Confirmar por teléfono conocido |
| Errores | Ortografía, logo deficiente | No es prueba definitiva |
| Cabeceras | SPF/DKIM/DMARC fallidos | Analizar con seguridad |

Un correo puede ser perfecto y aun así ser fraudulento. La regla de oro: ninguna solicitud de credenciales, pago o cambio bancario se ejecuta solo por correo. Se verifica por un canal independiente y con un número conocido, no con el que aparece en el mensaje.

### Procedimiento de reporte para el usuario

1. No hacer clic en enlaces ni abrir adjuntos.
2. No responder ni reenviar el correo a compañeros.
3. Usar el botón "Reportar phishing" de Outlook o enviarlo como adjunto al buzón de seguridad.
4. Si ya se ingresaron credenciales, cambiar la contraseña desde otro equipo y avisar de inmediato.
5. Si se abrió un archivo, desconectar la red del equipo y llamar a soporte.
6. Conservar el mensaje hasta que seguridad indique su eliminación.

El técnico no debe culpar al usuario: un reporte rápido reduce el impacto. La métrica útil es el tiempo hasta el reporte, no la cantidad de errores.

## 8. Fuerza bruta y robo de credenciales

| Técnica | Cómo se manifiesta | Defensa |
|---|---|---|
| Fuerza bruta | Muchos intentos contra una cuenta | Bloqueo, MFA, contraseñas largas |
| Password spraying | Pocas contraseñas comunes contra muchas cuentas | Listas de prohibidas, MFA, detección distribuida |
| Credential stuffing | Credenciales filtradas de otros sitios | MFA, monitoreo, no reutilizar |
| Phishing de credenciales | Página falsa de login | MFA resistente a phishing, educación |
| Infostealer | Robo de cookies y sesiones | EDR, cierre de sesiones, MFA |
| Shoulder surfing | Observación física | Pantallas privadas, cultura de privacidad |
| Credenciales en repositorios | Claves en scripts o Git | Secret scanning, gestor de secretos |

En Windows, los eventos 4625 (inicio fallido) y 4740 (cuenta bloqueada) son evidencia. Un pico de 4625 desde una IP externa o contra muchas cuentas sugiere spraying. El bloqueo de cuenta es un control, pero también puede ser un ataque de denegación de servicio: se monitorea y se ajusta el umbral.

## 9. Defensa en profundidad y zero trust

Defensa en profundidad combina capas independientes. Zero trust agrega una idea: no confiar por estar dentro de la red; verificar identidad, dispositivo y contexto en cada acceso.

| Capa | Controles mínimos |
|---|---|
| Identidad | MFA, contraseñas gestionadas, mínimo privilegio, revisión de accesos |
| Endpoint | Defender activo, firewall, parches, BitLocker, application control |
| Red | Segmentación, firewall, DNS filtering, VPN, Wi-Fi corporativa |
| Correo | SPF, DKIM, DMARC, filtrado, sandbox, botón de reporte |
| Datos | Clasificación, ACL, cifrado, DLP, respaldo inmutable |
| Personas | Concienciación, simulaciones, canal de reporte |
| Detección | Centralización de logs, alertas, EDR, revisión periódica |
| Respuesta | Runbooks, roles, comunicación, pruebas de restauración |

## 10. Caso de uso empresarial

**Situación**: el área de finanzas recibe un correo del "proveedor" que informa un cambio de cuenta bancaria y solicita pagar una factura urgente. El dominio se parece al real y el logo es correcto.

**Síntomas**: urgencia, cambio de datos bancarios, remitente con dominio de un carácter distinto, `Reply-To` gratuito, SPF/DKIM/DMARC fallidos.

**Diagnóstico**:

1. No responder ni pagar.
2. Verificar el dominio y las cabeceras; comparar con correos previos del proveedor.
3. Llamar al proveedor usando el número del contrato, no el del correo.
4. Revisar reglas de buzón y reenvíos creados en la cuenta.
5. Reportar a seguridad y advertir a finanzas y compras.
6. Bloquear remitente y dominio en el filtro.
7. Documentar el intento y las cuentas contactadas.

**Verificación**: el pago no se ejecutó, el proveedor confirmó que su cuenta no cambió, la regla maliciosa se eliminó y el dominio quedó bloqueado. Si hubo pago, se escala de inmediato al banco y a la dirección.

## 11. Diagnóstico de problemas

| Síntoma | Hipótesis | Comprobación | Acción |
|---|---|---|---|
| Correo urgente con enlace | Phishing | Cabeceras, dominio, URL | Reportar y bloquear |
| Muchos 4625 | Fuerza bruta | Origen, cuentas, horario | Bloquear origen, MFA, revisar |
| Cuenta bloqueada | Ataque o error | 4740, usuario, origen | Desbloquear y monitorear |
| Archivos con nueva extensión | Ransomware | Nota de rescate, procesos | Aislar y escalar |
| Lentitud y red alta | Minería o exfiltración | Procesos, conexiones | Aislar, analizar, contener |
| USB desconocido | Baiting | Eventos de dispositivo | Bloquear, analizar, concienciar |
| Cambio de contraseña no solicitado | Cuenta comprometida | Historial de acceso | Revocar sesiones, MFA, investigar |

## 12. Buenas prácticas

- MFA en correo, VPN, administración y banca corporativa.
- Contraseñas largas, únicas y gestionadas; nunca reutilizadas.
- Verificación fuera de banda para pagos y cambios de datos.
- Filtrado de correo con SPF, DKIM y DMARC en aplicación gradual.
- Parches dentro de un plazo definido y seguimiento de exposición.
- Respaldo 3-2-1 con una copia inmutable o desconectada.
- Mínimo privilegio y cuentas administrativas separadas.
- Canal claro y sin represalias para reportar incidentes.
- Simulaciones de phishing educativas, no punitivas.
- Documentar controles y revisar su eficacia.

## 13. Errores que debe evitar un profesional

- Abrir un adjunto o enlace sospechoso "para ver qué pasa".
- Reenviar el correo sospechoso a toda la empresa.
- Cambiar la contraseña desde el mismo equipo posiblemente comprometido.
- Desactivar MFA porque "tarda mucho".
- Confiar en el número de teléfono que aparece en el correo.
- Pagar un rescate sin evaluar respaldos ni reportar.
- Borrar archivos o logs antes de preservar evidencia.
- Compartir capturas con datos personales en canales informales.
- Suponer que un usuario es culpable por caer en phishing.

## 14. Ejemplo práctico guiado

**Objetivo**: verificar los registros de correo de `andes.local` y documentar una sospecha sin interactuar con el mensaje.

```powershell
# 1. Registros MX y SPF del dominio
Resolve-DnsName -Name andes.local -Type MX
Resolve-DnsName -Name andes.local -Type TXT |
  Where-Object { $_.Strings -match 'v=spf1' }

# 2. Política DMARC
Resolve-DnsName -Name _dmarc.andes.local -Type TXT

# 3. Selector DKIM publicado por el proveedor
Resolve-DnsName -Name selector1._domainkey.andes.local -Type TXT

# 4. Registro del dominio sospechoso de ejemplo
Resolve-DnsName -Name andes-proveedores.example -Type A
Resolve-DnsName -Name andes-proveedores.example -Type MX
```

**Resultado esperado**: el dominio legítimo tiene MX, SPF, DMARC y DKIM publicados; un dominio parecido puede no tenerlos o resolver a infraestructura distinta. Un registro faltante no prueba fraude por sí solo; se combina con cabeceras, contenido y verificación con el proveedor.

**Documentación**: guardar el correo original como `.eml`, registrar remitente, asunto, fecha, dominios y conclusión. No reenviar el contenido a personas ajenas al análisis.

## 15. Preguntas de repaso

1. ¿Qué significa cada letra de CIA y cómo se relaciona con un ransomware?
2. ¿Diferencia entre amenaza, vulnerabilidad y riesgo?
3. ¿Qué es la superficie de ataque de un endpoint?
4. ¿Por qué el phishing sigue siendo eficaz aunque exista filtrado?
5. ¿Qué diferencia hay entre fuerza bruta y password spraying?
6. ¿Qué eventos de Windows evidencian intentos fallidos y bloqueos?
7. ¿Por qué no se debe pagar un rescate sin evaluar alternativas?
8. ¿Qué controles reducen el riesgo de robo de credenciales?
9. ¿Qué es un IOC y para qué sirve?
10. ¿Por qué se verifica un pago por un canal independiente?

## Referencias

- [CISA Cybersecurity Best Practices](https://www.cisa.gov/topics/cybersecurity-best-practices) — Documentación oficial. Consultado: 2026-12-11.
- [NIST Cybersecurity Framework 2.0](https://www.nist.gov/cyberframework) — Documentación oficial. Consultado: 2026-12-11.
- [MITRE ATT&CK](https://attack.mitre.org/) — Base de conocimiento oficial. Consultado: 2026-12-11.
- [CISA StopRansomware](https://www.cisa.gov/stopransomware) — Documentación oficial. Consultado: 2026-12-11.
- [No More Ransom Project](https://www.nomoreransom.org/) — Iniciativa oficial de Europol y socios. Consultado: 2026-12-11.
- [Microsoft: Protect against phishing](https://learn.microsoft.com/en-us/microsoft-365/security/office-365-security/anti-phishing-protection) — Documentación oficial. Consultado: 2026-12-11.
- [NIST SP 800-63B: Digital Identity Guidelines](https://pages.nist.gov/800-63-4/sp800-63b.html) — Documentación oficial. Consultado: 2026-12-11.
