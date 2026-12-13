# Laboratorio 21: semana de operación y postulación

## Objetivo

Simular una semana de trabajo en el área de TI de Andes Soluciones S.A.C. y cerrar con una postulación profesional. El estudiante debe priorizar solicitudes, ejecutar un alta y una baja, gestionar un caso de garantía, comparar cotizaciones, preparar su CV y portafolio, y participar en una entrevista simulada.

## Escenario empresarial

Andes Soluciones S.A.C. tiene 80 usuarios, sede principal en Lima con red 192.168.10.0/24, sede secundaria con red 192.168.20.0/24 y dominio `andes.local`. El equipo de TI es pequeño: un coordinador, dos técnicos y un especialista. Es lunes y hay varias solicitudes acumuladas. Además, el estudiante busca su primer o siguiente empleo en el mercado de Lima y necesita demostrar sus competencias con evidencia.

Los datos de proveedores, equipos y personas son ficticios. No utilice información real de una empresa ni de un cliente.

## Requisitos

| Recurso | Mínimo | Nota |
|---|---|---|
| Equipo | 16 GB de RAM, Windows 10/11 | PowerShell 5.1 o 7.x |
| Entorno | VM con Active Directory del módulo 07, opcional | Para comandos de AD |
| Software | Editor de texto, hoja de cálculo, Git | Herramientas gratuitas |
| Cuentas | Correo profesional y perfil de LinkedIn | Sin datos sensibles |
| Portales | Bumeran, Computrabajo y LinkedIn | Verificar ofertas vigentes |
| Tiempo | 4 a 6 horas | Se puede dividir en dos sesiones |
| Documentación | Módulos 16, 17 y 20 | Plantillas y criterios |

Si no dispone de un entorno AD, realice los pasos de cuentas como simulación documentada y use comandos de solo lectura. No cree usuarios en un dominio de producción.

## Flujo de la práctica

```mermaid
flowchart LR
  A[Lunes: triage] --> B[Alta y baja]
  B --> C[Garantía y compra]
  C --> D[Informe de la semana]
  D --> E[CV y portafolio]
  E --> F[Ofertas y entrevista]
  F --> G[Entrega y retroalimentación]
```

## Parte A: organizar la semana

1. Cree una carpeta `lab-entorno-laboral` con esta estructura:

```text
lab-entorno-laboral/
  operacion/
    rutina.md
    prioridades.md
    acta-alta.md
    acta-baja.md
  proveedores/
    garantia.md
    comparativo.md
  empleo/
    cv.pdf
    portafolio.md
    ofertas.md
    entrevista.md
  informe-semanal.md
```

2. Defina la rutina diaria en `operacion/rutina.md` con bloques de inicio, atención, tareas planificadas y cierre. Use la lección 01 como base.
3. Cree una matriz de prioridad y clasifique estos casos:

| Caso | Descripción | Impacto | Urgencia | Prioridad |
|---|---|---|---|---|
| T1 | 40 usuarios no acceden a la carpeta de Contabilidad | Alto | Alta | Crítica |
| T2 | Gerencia general sin correo; reunión en 1 hora | Alto | Alta | Crítica |
| T3 | Nuevo practicante empieza mañana y no tiene laptop | Medio | Alta | Alta |
| T4 | Impresora de Contabilidad atascada | Bajo | Media | Baja |
| T5 | Solicitud de software no aprobado | Bajo | Baja | Baja |
| T6 | Wi-Fi intermitente en sala de reuniones | Medio | Media | Media |

4. Justifique cada prioridad y defina el orden de atención. No priorice solo por jerarquía.
5. Escriba el cambio de turno del lunes: casos abiertos, pendientes, riesgos y próximas acciones.

## Parte B: alta y baja de colaborador

### Alta

1. Reciba la solicitud ficticia: "Ingresa María Quispe al área de Contabilidad el 2026-12-14. Requiere laptop, correo, Teams, acceso a la carpeta Contabilidad y al ERP."
2. Complete la lista de verificación:

```text
[ ] Solicitud aprobada por Recursos Humanos
[ ] Equipo preparado y actualizado
[ ] Cuenta de dominio creada
[ ] Grupos y permisos asignados con mínimo privilegio
[ ] Licencia Microsoft 365 asignada
[ ] Buzón y Teams configurados
[ ] Acceso a carpeta y ERP aprobado por el dueño
[ ] Equipo registrado en inventario
[ ] Acta de entrega firmada
[ ] Inducción programada
```

3. Si tiene un entorno AD de laboratorio, consulte y cree la cuenta en una OU de pruebas. Ajuste nombres y rutas a su laboratorio:

```powershell
# Verificar que la cuenta no exista
Get-ADUser -Filter "SamAccountName -eq 'mquispe'" -ErrorAction SilentlyContinue

# Crear la cuenta en la OU de laboratorio (requiere autorización y RSAT)
$clave = Read-Host -AsSecureString "Clave temporal de laboratorio"
New-ADUser -Name "María Quispe" `
  -SamAccountName "mquispe" `
  -UserPrincipalName "mquispe@andes.local" `
  -Path "OU=Laboratorio,DC=andes,DC=local" `
  -AccountPassword $clave `
  -Enabled $true `
  -ChangePasswordAtLogon $true

# Agregar al grupo de laboratorio
Add-ADGroupMember -Identity "GG-Contabilidad-Lab" -Members "mquispe"

# Verificar pertenencia
Get-ADPrincipalGroupMembership -Identity "mquispe" | Select-Object Name
```

Advertencia: no ejecute estos comandos en producción ni en un dominio real sin autorización. Use una OU y grupos de laboratorio. La contraseña debe ser temporal y cambiarse en el primer inicio.

4. Documente el alta en `acta-alta.md` con fecha, responsable, equipo, serie, accesos y firma ficticia.
5. Verifique que los accesos asignados correspondan al rol y no a permisos de administrador.

### Baja

1. Reciba la solicitud ficticia: "José Ramírez, analista de Contabilidad, termina el 2026-12-18. Debe entregar laptop, cargador y token."
2. Complete la lista:

```text
[ ] Fecha y autorización de Recursos Humanos
[ ] Cuenta deshabilitada
[ ] Sesiones y tokens revocados
[ ] Licencias retiradas
[ ] Correo con respuesta automática y derivación
[ ] Equipo y accesorios recuperados
[ ] Información necesaria respaldada
[ ] Disco borrado o resguardado según política
[ ] Inventario actualizado
[ ] Acta de devolución firmada
```

3. En laboratorio, practique el desbloqueo y la deshabilitación con una cuenta de prueba:

```powershell
Unlock-ADAccount -Identity "usuario-prueba"
Disable-ADAccount -Identity "usuario-prueba"
Get-ADUser -Identity "usuario-prueba" -Properties Enabled | Select-Object Name, Enabled
```

4. Explique por qué no se debe borrar el buzón ni los archivos sin autorización y sin respaldo.
5. Documente la baja en `acta-baja.md` y actualice el inventario.

## Parte C: garantía y compra

### Garantía

**Situación**: el switch `SW-CORE-01`, serie ficticia `FDO1234ABCD`, comprado el 2024-03-15 con garantía de 3 años on-site, presenta reinicios. La red tiene 80 usuarios y no hay repuesto.

1. Recoja la información del equipo:

```powershell
Get-CimInstance Win32_ComputerSystem | Select-Object Name, Manufacturer, Model
Get-CimInstance Win32_BIOS | Select-Object SerialNumber, SMBIOSBIOSVersion
Get-NetAdapter | Select-Object Name, MacAddress, Status, LinkSpeed
```

2. Complete el expediente `proveedores/garantia.md`:

```text
Activo: SW-CORE-01
Marca / modelo: ficticio
Serie: FDO1234ABCD
Fecha de compra: 2024-03-15
Proveedor: Distribuidor Andino S.A.C. (ficticio)
Garantía: 3 años on-site, vence 2027-03-15
Falla: reinicios aleatorios, logs y temperatura adjuntos
Caso / RMA: por asignar
Contacto: mesa de soporte del proveedor
Evidencia: logs, capturas, número de serie, factura
Plan de contingencia: switch de respaldo configurado
```

3. Redacte el correo de apertura del caso con: identificación, serie, fecha de compra, falla, pruebas realizadas, impacto y solicitud de reemplazo on-site.
4. Defina el plan de contingencia mientras llega el reemplazo.
5. Documente la recepción del equipo reparado y la prueba de aceptación.

### Compra

**Situación**: se necesitan tres laptops para practicantes. El presupuesto debe aprobarse antes de fin de mes.

1. Escriba el requerimiento con especificaciones mínimas: 16 GB RAM, SSD 512 GB, Wi-Fi 6, TPM 2.0, Windows 11 Pro compatible, garantía 3 años on-site.
2. Solicite tres cotizaciones ficticias o usa proveedores de laboratorio.
3. Complete el comparativo:

| Criterio | Proveedor A | Proveedor B | Proveedor C |
|---|---|---|---|
| Modelo | | | |
| Cumple especificación | | | |
| Precio unitario sin IGV | | | |
| IGV | | | |
| Total | | | |
| Garantía | | | |
| Plazo | | | |
| Soporte local | | | |
| Pago | | | |
| Observaciones | | | |

4. Calcule el total con IGV y sin IGV. No mezcle monedas ni impuestos.
5. Recomiende una opción con justificación técnica y comercial. No elija solo por precio.
6. Redacte la solicitud de aprobación para la jefatura con: necesidad, opciones, recomendación, costo total y beneficio esperado.

## Parte D: informe semanal

1. Cree `informe-semanal.md` con:
   - Resumen de la semana.
   - Casos atendidos y prioridades.
   - Alta y baja realizadas.
   - Garantía y compra en curso.
   - Riesgos y acciones de la próxima semana.
2. Incluya una tabla de métricas de ejemplo: tickets recibidos, resueltos, pendientes y cumplimiento de SLA.
3. Redacte un resumen ejecutivo de cinco líneas con una decisión requerida.
4. Verifique que las cifras coincidan con los casos descritos.

## Parte E: CV, portafolio y ofertas

1. Seleccione tres ofertas vigentes en Bumeran, Computrabajo o LinkedIn. Registre fecha de consulta 2026-12-11, título, empresa o "confidencial", ubicación, modalidad y requisitos.
2. No invente salarios. Si la oferta no publica remuneración, escriba "no publicada". Si publica un rango, transcríbalo con la fecha.
3. Elabore un CV de una página adaptado a una de las ofertas. Use datos reales suyos en el archivo local; para la entrega, enmascare teléfono y correo si el repositorio será compartido.
4. Redacte un correo de presentación de máximo 150 palabras.
5. Cree `portafolio.md` con dos casos:
   - Alta de usuario y accesos.
   - Diagnóstico de conectividad o garantía de un equipo.
6. Cada caso debe incluir problema, objetivo, acciones, resultado, evidencia y limitaciones.
7. Verifique que no haya datos de empresas reales, credenciales ni capturas sensibles.

### Análisis de una oferta

| Campo | Oferta 1 | Oferta 2 | Oferta 3 |
|---|---|---|---|
| Título | | | |
| Empresa | | | |
| Ubicación | | | |
| Modalidad | | | |
| Funciones | | | |
| Excluyentes | | | |
| Deseables | | | |
| Contrato | | | |
| Remuneración publicada | | | |
| Fecha de consulta | 2026-12-11 | 2026-12-11 | 2026-12-11 |
| Ajuste a mi perfil | | | |

8. Elija la oferta más adecuada y explique por qué. Considere funciones, aprendizaje, ubicación y condiciones; no solo el sueldo.

## Parte F: entrevista simulada

1. Prepare respuestas STAR para:
   - Un error que cometió y cómo lo corrigió.
   - Un usuario molesto y cómo lo atendió.
   - Un incidente bajo presión.
   - Un caso que no sabía resolver y cómo escaló.
   - Un trabajo en equipo o conflicto.
2. Prepare respuestas técnicas para:
   - Equipo sin IP.
   - Outlook sin correo.
   - Usuario sin acceso a una carpeta.
   - Impresora de red offline.
   - Priorización de tres tickets.
3. Pida a un compañero que actúe como entrevistador durante 30 minutos.
4. Use esta rúbrica:

| Criterio | 1 | 2 | 3 | Observación |
|---|---|---|---|---|
| Claridad de la respuesta | | | | |
| Método técnico | | | | |
| Comunicación y empatía | | | | |
| Honestidad sobre límites | | | | |
| Preguntas al entrevistador | | | | |

5. Registre tres mejoras concretas para la siguiente entrevista.
6. Formule al menos cuatro preguntas para el entrevistador sobre equipo, herramientas, guardias y expectativas.

## Resultados esperados y criterios de verificación

| Entregable | Criterio | Evidencia |
|---|---|---|
| Rutina | Inicio, atención y cierre definidos | `rutina.md` |
| Prioridades | Matriz justificada | `prioridades.md` |
| Alta | Checklist y acta completas | `acta-alta.md` |
| Baja | Accesos revocados y activo recuperado | `acta-baja.md` |
| Garantía | Caso con serie, evidencia y seguimiento | `garantia.md` |
| Compra | Requerimiento y comparativo | `comparativo.md` |
| Informe | Resumen ejecutivo y métricas | `informe-semanal.md` |
| CV | Una página, adaptado, sin datos falsos | `cv.pdf` |
| Portafolio | Dos casos con evidencia sanitizada | `portafolio.md` |
| Ofertas | Tres ofertas vigentes verificadas | `ofertas.md` |
| Entrevista | Respuestas STAR y mejoras | `entrevista.md` |

## Errores frecuentes y solución

| Error | Causa | Solución |
|---|---|---|
| Prioriza por jerarquía | Falta de matriz | Evaluar impacto y urgencia. |
| El alta queda incompleta | Checklist no usada | Recorrer todos los ítems y firmar. |
| La baja deja accesos activos | Prisa o falta de verificación | Revisar cuenta, sesiones, licencias y grupos. |
| El RMA se pierde | Sin número de caso | Registrar y seguir semanalmente. |
| La compra no es comparable | Requerimiento ambiguo | Estandarizar especificaciones e impuestos. |
| El CV es genérico | No se adaptó | Usar palabras clave de la oferta. |
| El portafolio expone datos | Falta de sanitización | Anonimizar y revisar el historial. |
| La entrevista es vaga | Falta de práctica | Ensayar STAR y recibir retroalimentación. |
| Se inventa un salario | No se investigó | Usar ofertas vigentes y decir "no publicado". |

## Entregables

1. Carpeta `lab-entorno-laboral` con la estructura solicitada.
2. Rutina, matriz de prioridades y cambio de turno.
3. Actas de alta y baja con checklists.
4. Expediente de garantía y comparativo de compra.
5. Informe semanal con resumen ejecutivo.
6. CV adaptado y correo de presentación.
7. Portafolio con dos casos sanitizados.
8. Análisis de tres ofertas vigentes.
9. Registro de entrevista simulada y plan de mejora.
10. Reflexión final: qué fortalezas debe demostrar y qué debe aprender.

## Limpieza del entorno

1. Elimine cuentas de prueba creadas en el laboratorio AD.
2. Restaure la configuración de red si se modificó.
3. Borre capturas o archivos con datos personales.
4. No borre el CV y el portafolio si son sus entregables; guárdelos en una carpeta privada.
5. Cierre sesiones en portales de empleo y no deje contraseñas guardadas en equipos compartidos.
6. Verifique que el repositorio no contenga secretos ni información de terceros.

## Seguridad y consideraciones finales

- Use datos ficticios para la empresa y anonimice su información personal en lo que comparte.
- No publique su número de documento, dirección exacta ni datos bancarios en un portafolio.
- Verifique la legitimidad de las ofertas y de los reclutadores.
- No pague por postular ni por "reservar" una vacante.
- Lea el contrato y las condiciones antes de firmar.
- No comparta información confidencial de empleadores anteriores.
- La empleabilidad se construye con evidencia, práctica y honestidad; un portafolio pequeño pero real es mejor que uno inflado.

## Navegación

- [Volver al README del módulo](README.md)
- [Lección 01: Organización de TI, rutinas y sectores](01-organizacion-ti-rutinas-sectores.md)
- [Lección 02: Proveedores, compras y garantías](02-proveedores-compras-garantias.md)
- [Lección 03: Empleabilidad, CV, entrevistas y portafolio](03-empleabilidad-cv-entrevistas-portafolio.md)
