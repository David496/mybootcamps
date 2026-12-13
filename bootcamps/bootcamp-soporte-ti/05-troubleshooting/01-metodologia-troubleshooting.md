# Lección 01 — Metodología profesional de troubleshooting

## Introducción

Resolver un incidente no es probar acciones hasta que algo funcione. Es un proceso controlado para transformar un reporte ambiguo (“no funciona”) en una causa verificable y una solución sostenible. La metodología que se presenta aquí se basa en prácticas de soporte y gestión de servicios: identificar, recopilar, formular hipótesis, comprobar, encontrar la causa raíz, aplicar la solución, verificar y documentar.

El método es deliberadamente repetitivo. Cuando una hipótesis se descarta, se vuelve a la etapa de recopilación con nueva información. Lo que no se hace es cambiar el sistema sin registrar qué se cambió, por qué y con qué resultado.

## Objetivos de aprendizaje

Al finalizar la lección, el estudiante podrá:

1. Definir síntoma, hipótesis, causa raíz, workaround y problema.
2. Aplicar las ocho etapas a un incidente de principio a fin.
3. Redactar preguntas de diagnóstico que delimiten alcance e impacto.
4. Formular hipótesis falsables y ordenarlas por probabilidad y costo.
5. Recolectar evidencia volátil antes de reiniciar o modificar el equipo.
6. Usar los cinco porqués, Ishikawa, Pareto y árbol de fallas.
7. Priorizar incidentes con una matriz de impacto y urgencia.
8. Comunicar el estado del caso al usuario y a la mesa de ayuda.
9. Verificar la solución con criterios objetivos.
10. Documentar el caso para que otra persona pueda reproducirlo.

## 1. Definiciones que ordenan el trabajo

| Concepto | Definición | Ejemplo |
|---|---|---|
| Síntoma | Manifestación observable del fallo | “Outlook muestra error de conexión” |
| Hipótesis | Explicación probable y comprobable | “El cliente no resuelve `outlook.office365.com`” |
| Causa raíz | Condición que origina el síntoma | “El DNS primario apunta a un servidor retirado” |
| Workaround | Solución temporal que restablece el servicio | “Cambiar DNS a 192.168.10.10 mientras se corrige la GPO” |
| Incidente | Interrupción o degradación del servicio | “El área de ventas no puede enviar correo” |
| Problema | Causa subyacente de varios incidentes | “Configuración DNS inconsistente en 12 equipos” |
| Known error | Problema documentado con workaround | “Equipos con DNS antiguo pierden correo” |
| Cambio | Modificación controlada del entorno | “Actualizar la GPO de DNS y validar en piloto” |

Un incidente se resuelve; un problema se investiga y se elimina. Confundirlos lleva a apagar incendios durante meses sin atacar la causa.

## 2. Las ocho etapas del método

```mermaid
flowchart LR
  I[1 Identificar] --> R[2 Recopilar]
  R --> H[3 Hipótesis]
  H --> T[4 Comprobar]
  T -->|No confirmada| R
  T -->|Confirmada| C[5 Causa raíz]
  C --> S[6 Solución]
  S --> V[7 Verificar]
  V --> D[8 Documentar]
  D --> K[Base de conocimiento]
```

### Etapa 1 — Identificar y delimitar

**Entradas:** reporte del usuario, ticket, hora, equipo, aplicación.

**Salidas:** descripción del síntoma en una frase, alcance, impacto, urgencia y reproducibilidad.

Preguntas mínimas:

- ¿Qué exactamente no funciona y qué mensaje aparece?
- ¿Desde cuándo y qué cambió en ese momento?
- ¿Ocurre siempre o de forma intermitente?
- ¿Afecta a un usuario, a un equipo, a un área o a una sede?
- ¿Funciona con otra cuenta, otro equipo u otra red?
- ¿Hay una fecha límite o una operación crítica bloqueada?

No se debe avanzar sin una descripción verificable. “No funciona el correo” no permite diagnosticar; “Outlook 365 no recibe correos desde las 09:00, el envío sí funciona y afecta a tres usuarios de Ventas” sí.

### Etapa 2 — Recopilar evidencia

**Entradas:** síntomas delimitados.

**Salidas:** hechos, mensajes de error, eventos, configuraciones, capturas y línea de tiempo.

Fuentes:

- Entrevista al usuario: pasos exactos, hora, mensaje, cambios recientes.
- Estado del equipo: `whoami`, `hostname`, `ipconfig /all`, `Get-ComputerInfo`.
- Visor de eventos: System, Application, Security.
- Aplicación: logs propios, versión, complementos, caché.
- Red: `ping`, `tracert`, `nslookup`, `Test-NetConnection`.
- Otros usuarios: comparar un caso sano con uno afectado.
- Documentación: inventario, cambios, mantenimiento, incidentes previos.

Regla de oro: la evidencia se recoge antes de reiniciar, desinstalar o cambiar configuración. Un reinicio puede borrar el estado que explicaba el fallo.

### Etapa 3 — Formular hipótesis

**Entradas:** evidencia inicial.

**Salidas:** lista de dos a cinco hipótesis, cada una con una prueba que pueda refutarla.

Una buena hipótesis tiene la forma: “Si la causa es X, entonces debería observar Y al hacer Z”. Ejemplo: “Si el equipo tiene una IP duplicada, `ipconfig /all` mostrará un conflicto y `arp -a` mostrará dos MAC para la misma IP”.

Priorización:

1. La más probable según los síntomas.
2. La más barata de comprobar.
3. La que, si se confirma, explica todo el alcance.
4. La que no requiere cambios destructivos.

### Etapa 4 — Comprobar hipótesis

**Entradas:** hipótesis priorizadas.

**Salidas:** hipótesis confirmada o descartada, con evidencia.

Se prueba una variable a la vez. Si se cambian DNS, firewall y permisos al mismo tiempo, no se sabe qué resolvió el caso ni qué puede haber roto algo. Las pruebas deben ser reversibles y, si no lo son, requieren respaldo y autorización.

### Etapa 5 — Identificar la causa raíz

**Entradas:** hipótesis confirmada.

**Salidas:** causa raíz, factores contribuyentes y alcance real.

Confirmar el síntoma no siempre es confirmar la causa. Un usuario accede después de reiniciar la sesión, pero la causa raíz puede ser una credencial antigua guardada que volverá a fallar. Se pregunta “¿por qué?” hasta llegar a una condición corregible y se distingue entre causa, factor contribuyente y coincidencia.

### Etapa 6 — Aplicar la solución

**Entradas:** causa raíz y opciones de solución.

**Salidas:** cambio aplicado, workaround documentado y plan de reversión.

Antes de cambiar:

- ¿La solución elimina la causa o solo el síntoma?
- ¿Afecta a otros usuarios o servicios?
- ¿Existe respaldo o instantánea?
- ¿Se puede revertir y en cuánto tiempo?
- ¿Requiere ventana de mantenimiento o aprobación?

### Etapa 7 — Verificar

**Entradas:** solución aplicada.

**Salidas:** evidencia de que el síntoma desapareció y de que no hay regresiones.

La verificación incluye:

- Reproducir el escenario original con el usuario.
- Probar el caso exitoso y al menos un caso límite.
- Revisar eventos después del cambio.
- Confirmar que otros servicios siguen funcionando.
- Obtener confirmación del usuario.

“Ya debería funcionar” no es una verificación. “El usuario envió y recibió un correo de prueba, el evento 4624 es correcto y no hay errores nuevos en Application” sí lo es.

### Etapa 8 — Documentar y cerrar

**Entradas:** evidencia y verificación.

**Salidas:** ticket cerrado, informe, artículo de KB y acción preventiva.

La documentación debe permitir que otra persona reproduzca el diagnóstico sin preguntar. Incluye síntoma, alcance, causa, acciones, comandos, resultados, verificación y recomendación.

## 3. Preguntas de diagnóstico por capa

| Capa | Preguntas |
|---|---|
| Usuario | ¿Qué hacía?, ¿qué esperaba?, ¿qué mensaje vio?, ¿desde cuándo?, ¿le pasa a alguien más? |
| Equipo | ¿Enciende?, ¿arranca?, ¿tiene recursos libres?, ¿se actualizó?, ¿hay dispositivos con error? |
| Sistema operativo | ¿Inicia sesión?, ¿el perfil carga?, ¿los servicios están activos?, ¿hay eventos críticos? |
| Red | ¿Tiene IP?, ¿resuelve DNS?, ¿hay gateway?, ¿el puerto está abierto?, ¿solo falla una aplicación? |
| Servicio | ¿Está disponible para otros?, ¿cambió la configuración?, ¿hay mantenimiento?, ¿el certificado es válido? |
| Aplicación | ¿Versión?, ¿complementos?, ¿caché?, ¿permisos?, ¿logs propios? |
| Datos | ¿Ruta correcta?, ¿archivo bloqueado?, ¿cuota?, ¿antivirus?, ¿permisos NTFS? |

## 4. Evidencia volátil y orden de recolección

Cuando el equipo aún conserva el estado del fallo, se recoge primero lo que se pierde al reiniciar:

1. Mensajes en pantalla y hora exacta.
2. Sesiones abiertas y procesos en ejecución.
3. Conexiones de red y tabla ARP.
4. Eventos recientes sin reiniciar.
5. Volcados de memoria y archivos temporales.
6. Configuración actual (DNS, IP, políticas, servicios).
7. Capturas de pantalla y exportación de logs.
8. Cambios recientes y software instalado.

```powershell
Get-Date
hostname
whoami /user
ipconfig /all
Get-NetTCPConnection | Where-Object State -eq "Established"
Get-Process | Sort-Object CPU -Descending | Select-Object -First 15
Get-WinEvent -LogName System -MaxEvents 50
Get-WinEvent -LogName Application -MaxEvents 50
```

## 5. Técnicas de causa raíz

### Cinco porqués

Se repite “¿por qué?” hasta llegar a una causa accionable, sin caer en culpar a personas.

- ¿Por qué no imprime? → La cola está detenida.
- ¿Por qué está detenida? → El servicio Spooler se detuvo.
- ¿Por qué se detuvo? → Un controlador de impresora provocó una excepción.
- ¿Por qué se instaló ese controlador? → Se desplegó sin prueba piloto.
- ¿Por qué no se probó? → No existe un procedimiento de validación de controladores.

Causa raíz: falta de un procedimiento de validación antes del despliegue. La solución no es solo reiniciar el spooler, sino establecer la prueba piloto y el rollback.

### Diagrama de Ishikawa

Categorías: personas, procesos, software, hardware, red, entorno, datos. Se usa para explorar causas en incidentes complejos o recurrentes.

```mermaid
flowchart LR
  P[Problema: impresión intermitente] --> M[Máquina/equipo]
  P --> S[Software/controlador]
  P --> N[Red]
  P --> U[Usuario/proceso]
  M --> M1[Impresora con firmware antiguo]
  S --> S1[Driver genérico]
  N --> N1[Wi-Fi inestable]
  U --> U1[Enviar trabajos duplicados]
```

### Pareto

El 80% de los incidentes suele concentrarse en un 20% de causas. Se agrupan los tickets por categoría y se ataca primero la que mayor volumen o impacto genera. No se inventan porcentajes: se usan los datos de la mesa de ayuda.

### Árbol de fallas

Se parte del evento no deseado y se descomponen las condiciones necesarias. Ejemplo: “el usuario no accede a la carpeta” requiere que falle la red, la autenticación, el permiso SMB, el permiso NTFS o el servidor. Cada rama se comprueba por separado.

## 6. Priorización

La prioridad combina impacto y urgencia. El impacto mide a cuántos usuarios y procesos afecta; la urgencia, cuánto puede esperar.

| Impacto \ Urgencia | Alta | Media | Baja |
|---|---|---|---|
| Alto (servicio crítico, toda un área) | P1 | P1 | P2 |
| Medio (varios usuarios, workaround disponible) | P2 | P3 | P3 |
| Bajo (un usuario, sin bloqueo) | P3 | P4 | P4 |

Valores de ejemplo para el ejercicio de Andes Soluciones:

| Prioridad | Respuesta | Resolución objetivo | Escalamiento |
|---|---|---|---|
| P1 | 15 minutos | 4 horas | Inmediato a L2/L3 |
| P2 | 30 minutos | 8 horas | L2 si no hay avance en 2 horas |
| P3 | 4 horas | 24 horas | L2 si se repite |
| P4 | 8 horas | 72 horas | Según capacidad |

Los valores reales dependen del SLA contractual. La prioridad no la define el tono del usuario, sino el impacto objective y la urgencia del negocio.

## 7. Comunicación con el usuario

- Confirmar el entendimiento del problema con sus palabras.
- Explicar qué se va a hacer y cuánto puede tardar.
- Dar actualizaciones en los plazos acordados, aunque no haya avance.
- Evitar jerga innecesaria; explicar el impacto, no el detalle técnico.
- No prometer una hora de solución que no se controla.
- Informar si se requiere reiniciar, cerrar sesión o interrumpir el trabajo.
- Al cerrar, confirmar que el usuario puede trabajar y preguntar si queda alguna duda.

## 8. Caso empresarial resuelto

**Caso:** En Andes Soluciones, el área de Contabilidad reporta que la conexión a `\\SRV-DC01\Contabilidad` se cae de forma intermitente. Ocurre con cinco usuarios de la sede principal, principalmente por la tarde. Otros recursos del servidor funcionan.

**Etapa 1 — Identificar:** síntoma: la unidad Z: se desconecta y vuelve a conectar. Alcance: cinco usuarios de Contabilidad, un switch de área. Impacto: no pueden guardar facturas. Urgencia: alta por cierre contable. Reproducible: sí, con copias grandes.

**Etapa 2 — Recopilar:**

```powershell
Test-NetConnection -ComputerName SRV-DC01 -Port 445
Get-NetAdapter | Select-Object Name, LinkSpeed, Status
Get-NetIPConfiguration
Get-WinEvent -LogName System -MaxEvents 100 | Where-Object Id -in 27,50,51,41
```

Se observan eventos de red, errores de SMB y reintentos. El switch muestra incremento de errores en el puerto del área. La comparación con un equipo sano conectado a otro switch no reproduce el problema.

**Etapa 3 — Hipótesis:** (a) cable o puerto defectuoso; (b) duplicado de IP; (c) saturación del enlace; (d) problema del servidor. La evidencia apunta al segmento, no al servidor, porque otros equipos acceden sin problema.

**Etapa 4 — Comprobar:** se prueba otro cable y otro puerto; el problema desaparece en un equipo pero persiste en otro. Se revisa la tabla ARP y se detecta una IP duplicada entre un equipo de Contabilidad y una impresora configurada manualmente.

**Etapa 5 — Causa raíz:** una impresora con IP estática `192.168.10.45` coincide con la reserva DHCP de un equipo. El conflicto provoca reconexiones y errores SMB.

**Etapa 6 — Solución:** corregir la IP de la impresora a una reserva libre, actualizar el inventario y documentar la reserva. Se reinicia la interfaz de red de los equipos afectados.

**Etapa 7 — Verificación:** los cinco usuarios copian archivos grandes durante 30 minutos sin desconexión; el switch no muestra errores nuevos; el evento de conflicto desaparece.

**Etapa 8 — Documentación:** ticket con causa, evidencia, cambios y verificación. Acción preventiva: revisar el rango DHCP y el inventario de IP estáticas; crear una alerta de conflicto.

## 9. Errores que debe evitar un profesional

- Aplicar la primera solución que aparece en una búsqueda.
- Reiniciar sin capturar eventos ni estado.
- Cambiar varios parámetros a la vez.
- Ocultar al usuario que no se sabe la causa.
- Escalar sin evidencia ni pasos reproducidos.
- Cerrar sin verificar.
- Documentar “se reinició y funcionó” sin causa.
- Ignorar el impacto de una prueba en producción.
- Culpar al usuario o a un compañero sin datos.
- No actualizar la base de conocimiento.

## 10. Preguntas de repaso

1. ¿Qué diferencia hay entre síntoma, hipótesis y causa raíz?
2. ¿Por qué se recoge evidencia antes de reiniciar?
3. ¿Qué características debe tener una hipótesis?
4. ¿Cómo se prioriza un incidente?
5. ¿Qué es un workaround y cuándo se usa?
6. ¿Qué diferencia hay entre incidente y problema?
7. ¿Qué evidencia demuestra que la solución funcionó?
8. ¿Qué información debe contener un ticket para que otro técnico lo retome?
9. ¿Cómo se aplican los cinco porqués sin culpar a personas?
10. ¿Qué haría si la hipótesis más probable se descarta?

## Referencias

- [Microsoft Troubleshooting](https://learn.microsoft.com/es-es/troubleshoot/) — Microsoft Learn. Consultado: 2026-12-11.
- [ITIL 4](https://www.axelos.com/best-practice-solutions/itil) — AXELOS/PeopleCert. Consultado: 2026-12-11.
- [NIST SP 800-61 Rev. 2](https://csrc.nist.gov/pubs/sp/800/61/r2/final) — NIST. Consultado: 2026-12-11.
- [Monitor de confiabilidad](https://learn.microsoft.com/en-us/training/modules/explore-support-diagnostic-tools/6-explain-reliability-monitor) — Microsoft Learn. Consultado: 2026-12-11.
- [Sysinternals](https://learn.microsoft.com/es-es/sysinternals/) — Microsoft Learn. Consultado: 2026-12-11.
