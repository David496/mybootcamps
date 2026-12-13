# Lección 02: Proveedores, compras y garantías

## Introducción y objetivos

Un área de TI no trabaja sola. Depende de proveedores de Internet, hardware, software, nube, cableado, soporte especializado y servicios de telefonía. Una mala selección o un contrato mal revisado puede costar más que el ahorro inicial. Una garantía mal tramitada puede dejar un equipo crítico fuera de servicio durante semanas.

Esta lección explica cómo evaluar proveedores, definir requerimientos, comparar cotizaciones, formalizar compras y gestionar garantías con evidencia. Al finalizar, el estudiante podrá:

- Identificar los tipos de proveedor y los riesgos asociados.
- Evaluar proveedores con criterios técnicos y comerciales.
- Redactar un requerimiento claro y comparable.
- Preparar un cuadro comparativo de cotizaciones.
- Tramitar una garantía o RMA sin perder trazabilidad.
- Controlar el acceso de proveedores a sistemas y datos.

## Tipos de proveedor

| Tipo | Ejemplo | Riesgo principal |
|---|---|---|
| Operador de Internet | Enlace dedicado, fibra, backup | Caída, congestión, incumplimiento de SLA. |
| Hardware | Laptops, servidores, switches | Falla, demora de repuestos, garantía. |
| Software | Licencias, ERP, antivirus | Renovación, compatibilidad, soporte. |
| Nube | Microsoft 365, respaldo, hosting | Dependencia, costo, salida. |
| Cableado e instalación | Puntos de red, fibra, rack | Mala calidad, falta de certificación. |
| Soporte especializado | Firewall, telefonía, AV | Dependencia del experto, tiempos. |
| Mantenimiento | Limpieza, UPS, aire acondicionado | Falta de preventive, repuestos. |
| Servicios profesionales | Consultoría, implementación | Alcance difuso, entregables. |

No todos los proveedores son estratégicos. Clasifique según impacto: un proveedor de teclados no es igual que el operador del enlace principal. El nivel de control y documentación debe ser proporcional.

## Ciclo de vida de un proveedor

```mermaid
flowchart LR
  NEC[Necesidad] --> REQ[Requerimiento]
  REQ --> EVAL[Evaluación y selección]
  EVAL --> CON[Contrato y SLA]
  CON --> OPER[Operación]
  OPER --> REV[Revisión de desempeño]
  REV --> REN{Renovar}
  REN -- Sí --> CON
  REN -- No --> SAL[Salida y transición]
```

### Evaluación

Criterios habituales:

- **Técnico**: cumple especificaciones, compatibilidad, soporte de la versión.
- **Servicio**: horario, tiempo de respuesta, escalamiento, presencia local.
- **Garantía**: cobertura, duración, modalidad on-site o carry-in.
- **Costo total**: precio, implementación, licencias, repuestos, horas extra.
- **Plazo**: entrega, instalación, disponibilidad de stock.
- **Estabilidad**: tiempo en el mercado, referencias verificables.
- **Cumplimiento**: documentación, facturación, seguros, confidencialidad.
- **Salida**: posibilidad de migrar, exportar datos o continuar sin el proveedor.

No evalúe solo el precio. Un equipo más barato sin repuestos locales puede costar semanas de interrupción. Un contrato sin SLA puede parecer económico y fallar cuando más se necesita.

### Matriz de evaluación

| Criterio | Peso | Proveedor A | Proveedor B | Proveedor C |
|---|---:|---:|---:|---:|
| Cumplimiento técnico | 30 % | 4 | 5 | 4 |
| Soporte y SLA | 20 % | 3 | 4 | 5 |
| Garantía | 15 % | 4 | 4 | 3 |
| Plazo de entrega | 10 % | 5 | 3 | 4 |
| Costo total | 20 % | 3 | 4 | 5 |
| Referencias | 5 % | 4 | 4 | 3 |
| **Puntaje ponderado** | **100 %** | **3.65** | **4.05** | **4.10** |

La escala y los pesos son una herramienta de decisión, no una verdad absoluta. Documente quién evaluó, con qué evidencia y por qué se eligió. Si el proveedor elegido no es el de mayor puntaje, justifique la excepción.

## Procedimiento: evaluar y seleccionar un proveedor

1. Defina la necesidad y el resultado esperado.
2. Clasifique el riesgo y la criticidad.
3. Prepare el requerimiento con especificaciones mínimas.
4. Identifique al menos tres proveedores cuando sea posible.
5. Solicite cotización formal con vigencia, plazo, garantía e impuestos.
6. Verifique la existencia legal y tributaria del proveedor.
7. Evalúe la propuesta técnica contra el requerimiento.
8. Compare costos totales, no solo precio unitario.
9. Revise el contrato, SLA y condiciones de salida.
10. Documente la recomendación y obtenga aprobación.
11. Comunique la decisión y emita la orden de compra.
12. Registre el proveedor, el contrato y los contactos.

**Verificación**: la cotización coincide con la orden, el contrato está firmado, el requerimiento está cubierto y el proveedor conoce el canal de escalamiento.

## Requerimientos y compras

Un requerimiento mal escrito produce cotizaciones incomparables y compras que no sirven. Debe incluir:

- Descripción funcional y técnica.
- Cantidad y unidad.
- Compatibilidad con el entorno actual.
- Garantía mínima y modalidad.
- Plazo y lugar de entrega.
- Condiciones de instalación y configuración.
- Requisitos de seguridad y confidencialidad.
- Criterios de aceptación.
- Documentación exigida.
- Condiciones de pago y facturación.

### Ejemplo de especificación

| Campo | Requerimiento |
|---|---|
| Equipo | Laptop empresarial |
| Procesador | Arquitectura x86-64, generación vigente |
| Memoria | 16 GB o superior |
| Almacenamiento | SSD 512 GB o superior |
| Pantalla | 14 pulgadas, resolución Full HD |
| Conectividad | Wi-Fi 6, Bluetooth, USB-C, HDMI |
| Seguridad | TPM 2.0, lector de huella opcional |
| Sistema operativo | Windows 11 Pro compatible |
| Garantía | 3 años on-site |
| Entrega | Sede Lima, 15 días calendario |
| Servicio | Configuración inicial y registro de garantía |

No incluya marcas específicas salvo que exista una razón técnica justificada. Si la incluye, documente por qué y verifique que no esté limitando indebidamente la competencia, especialmente en el sector público.

### Cotización y cuadro comparativo

| Criterio | Proveedor A | Proveedor B | Proveedor C |
|---|---|---|---|
| Modelo ofrecido | | | |
| Cumple especificación | Sí / No | Sí / No | Sí / No |
| Precio unitario sin IGV | | | |
| IGV | | | |
| Total | | | |
| Garantía | | | |
| Plazo de entrega | | | |
| Soporte local | | | |
| Condiciones de pago | | | |
| Vigencia de la oferta | | | |
| Observaciones | | | |

Solicite que el precio incluya o excluya IGV de forma explícita. En Perú, la factura electrónica y los comprobantes de pago deben cumplir la normativa de SUNAT; coordine con Contabilidad o Administración. No asuma que una cotización verbal es vinculante.

### Orden de compra y recepción

1. Emita la orden de compra con el detalle aprobado.
2. Confirme el plazo y el contacto de entrega.
3. Reciba el bien y verifique cantidad, modelo, serie y estado.
4. Pruebe el equipo antes de firmar la conformidad.
5. Registre el activo con su número de serie y garantía.
6. Archive factura, guía de remisión y orden.
7. Informe al proveedor cualquier discrepancia por escrito.
8. Active la garantía en el portal del fabricante si corresponde.

| Documento | Quién lo emite | Dónde se archiva |
|---|---|---|
| Requerimiento | Área solicitante / TI | Repositorio de compras |
| Cotización | Proveedor | Expediente de compra |
| Orden de compra | Compras / Administración | Sistema de compras |
| Factura | Proveedor | Contabilidad |
| Guía de remisión | Proveedor | Expediente de recepción |
| Acta de conformidad | TI / solicitante | Expediente de compra |
| Registro de activo | TI | Inventario |

En el sector público, los procedimientos de contratación tienen reglas propias y pueden requerir participación de logística, asesoría legal y comité de evaluación. No improvise: consulte la normativa vigente y al área competente.

## Garantías y RMA

### Tipos de garantía

| Tipo | Cobertura | Ejemplo |
|---|---|---|
| Fabricante | Defectos de fabricación | 3 años limitada. |
| Extendida | Amplía el plazo o el servicio | 5 años on-site. |
| On-site | El técnico va al equipo | Servidor o laptop empresarial. |
| Carry-in | El cliente lleva el equipo | Equipos de consumo. |
| Accidental | Daños por accidente | Cobertura adicional. |
| Consumibles | Piezas de desgaste | Batería, lámpara de proyector. |

La garantía no cubre todo. Puede excluir daño físico, líquidos, uso indebido, reparación no autorizada, consumibles, desgaste o software. Lea las condiciones antes de prometer una reparación gratuita.

### Procedimiento: tramitar una garantía

**Objetivo**: obtener reparación o reemplazo con evidencia y sin perder el activo.

1. Confirme el fallo y descarte causas de configuración o software.
2. Registre síntomas, mensajes, fecha y condiciones.
3. Identifique marca, modelo y número de serie.
4. Verifique la fecha de compra y la cobertura vigente.
5. Consulte el portal del fabricante o al proveedor.
6. Abra el caso con el número de serie y la factura.
7. Guarde el número de caso y el contacto.
8. Realice el diagnóstico solicitado y documente.
9. Respalde y borre los datos del equipo antes de enviarlo.
10. Empaque y despache según instrucciones.
11. Siga el caso y registre cada actualización.
12. Reciba el equipo, pruébelo y cierre el caso.

### Datos que debe conservar

- Número de caso o RMA.
- Número de serie.
- Fecha de compra y proveedor.
- Factura o comprobante.
- Descripción del fallo y evidencia.
- Fecha de envío, courier y tracking.
- Fecha de retorno y resultado.
- Persona responsable del seguimiento.

### Antes de enviar un equipo

- Haga respaldo de la información necesaria.
- Cierre sesiones y elimine credenciales temporales.
- Retire discos adicionales, tarjetas y accesorios no cubiertos.
- Registre el estado físico y los accesorios incluidos.
- Fotografíe el equipo y el embalaje.
- Use el embalaje y la guía del fabricante.
- No envíe datos personales ni confidenciales.

### Después de recibir el equipo

1. Verifique el número de serie y el estado físico.
2. Encienda y pruebe el hardware y el sistema.
3. Restaure la configuración y los datos autorizados.
4. Actualice el inventario con la reparación o el reemplazo.
5. Cierre el caso y archive la evidencia.
6. Informe al usuario y a la jefatura si hubo impacto.

## Control de proveedores

Un proveedor con acceso remoto a sistemas es parte de la superficie de riesgo. Controle:

- Acuerdos de confidencialidad y tratamiento de datos.
- Acceso nominal, no compartido.
- Mínimo privilegio y cuentas temporales.
- Aprobación y supervisión de sesiones.
- Registro de actividad.
- Restricción de horarios y direcciones IP.
- Revocación al terminar el servicio.
- Escaneo y validación de entregables de software.

No permita que un proveedor instale herramientas sin revisión. No comparta credenciales de administrador. Si el proveedor necesita acceso, hágalo por un canal aprobado y con registro.

### Evaluación de desempeño

| Indicador | Cómo se mide | Frecuencia |
|---|---|---|
| Cumplimiento de SLA | Casos atendidos en plazo / total | Mensual |
| Tiempo de respuesta | Promedio y casos extremos | Mensual |
| Calidad de la solución | Reaperturas y recurrencia | Mensual |
| Entrega de informes | Informes recibidos / comprometidos | Mensual |
| Incidentes de seguridad | Eventos atribuibles | Por evento |
| Satisfacción | Encuesta o retroalimentación | Trimestral |

Un proveedor que no cumple debe recibir escalamiento formal, evidencia y un plan de mejora. Si el incumplimiento es reiterado, revise el contrato y la alternativa de salida.

## Seguridad y ética

- No acepte regalos o beneficios que comprometan la decisión de compra.
- Declare conflictos de interés.
- No comparta información de una cotización con otro proveedor.
- Proteja los datos de clientes y usuarios.
- Verifique la identidad del proveedor y la validez de sus documentos.
- No firme conformidad sin probar el bien o servicio.
- No permita acceso remoto sin autorización y registro.
- Rote credenciales cuando termine una relación con un proveedor.

## Errores que debe evitar un profesional

1. Comprar por precio sin evaluar garantía y soporte.
2. Pedir cotizaciones sin especificación técnica.
3. Comparar precios con y sin IGV sin normalizar.
4. Aceptar una entrega sin probar el equipo.
5. Perder la factura o el número de serie.
6. Prometer una garantía sin leer la cobertura.
7. Enviar un equipo con datos sin respaldar ni borrar.
8. No hacer seguimiento al RMA.
9. Permitir acceso remoto permanente a un proveedor.
10. Elegir un proveedor sin verificar referencias y situación legal.

## Ejemplo práctico guiado

**Situación**: el switch core de Andes Soluciones S.A.C. presenta reinicios aleatorios. Tiene 2 años y 8 meses de una garantía de 3 años on-site. La red tiene 80 usuarios y el switch no tiene repuesto.

**Desarrollo**:

1. Se confirma la falla con logs, temperatura y pruebas de energía.
2. Se descarta un problema de configuración o de ups.
3. Se identifica el número de serie y la factura de compra.
4. Se verifica la cobertura en el portal del fabricante.
5. Se abre el caso con prioridad alta y se solicita reemplazo on-site.
6. Se adjuntan logs, capturas y diagnóstico.
7. Se coordina la ventana de reemplazo fuera del horario laboral.
8. Se respalda la configuración y se documenta el plan de reversión.
9. Se recibe el equipo, se actualiza el firmware y se restaura la configuración.
10. Se prueba la red, se actualiza el inventario y se cierra el caso.
11. Se registra el tiempo de indisponibilidad y la lección aprendida.
12. Se propone un equipo de repuesto para el próximo ciclo.

**Resultado**: el servicio se restableció con cobertura de garantía, el activo quedó actualizado y la jefatura recibió evidencia del impacto y de la mejora.

## Preguntas de repaso

1. ¿Qué criterios debe incluir una evaluación de proveedores?
2. ¿Por qué el precio más bajo no siempre es la mejor opción?
3. ¿Qué debe contener un requerimiento técnico?
4. ¿Cómo se compara una cotización con y sin IGV?
5. ¿Qué diferencia hay entre garantía del fabricante y garantía extendida?
6. ¿Qué documentos se necesitan para abrir un RMA?
7. ¿Qué debe hacer antes de enviar un equipo a garantía?
8. ¿Cómo se controla el acceso remoto de un proveedor?
9. ¿Qué indicadores permiten evaluar el desempeño de un proveedor?
10. ¿Qué señales de alerta indican un posible conflicto de interés en una compra?

## Referencias

- [SUNAT](https://www.sunat.gob.pe/) — Entidad oficial. Consultado: 2026-12-11.
- [INDECOPI](https://www.gob.pe/indecopi) — Entidad oficial. Consultado: 2026-12-11.
- [Ministerio de Trabajo y Promoción del Empleo](https://www.gob.pe/mtpe) — Entidad oficial. Consultado: 2026-12-11.
- [NIST SP 800-53 Rev. 5](https://csrc.nist.gov/pubs/sp/800/53/r5/final) — Documentación oficial. Consultado: 2026-12-11.
- [NIST SP 800-161 Rev. 1: Cybersecurity Supply Chain Risk Management](https://csrc.nist.gov/pubs/sp/800/161/r1/final) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Supplier Security and Privacy Assurance](https://learn.microsoft.com/en-us/compliance/) — Documentación oficial. Consultado: 2026-12-11.
- [Dell Support](https://www.dell.com/support/) — Portal oficial de garantía. Consultado: 2026-12-11.
- [HP Support](https://support.hp.com/) — Portal oficial de garantía. Consultado: 2026-12-11.
- [Lenovo Support](https://support.lenovo.com/) — Portal oficial de garantía. Consultado: 2026-12-11.

## Navegación

- [Volver al README del módulo](README.md)
- [Lección 01: Organización de TI, rutinas y sectores](01-organizacion-ti-rutinas-sectores.md)
- [Lección 03: Empleabilidad, CV, entrevistas y portafolio](03-empleabilidad-cv-entrevistas-portafolio.md)
- [Laboratorio del módulo](LABORATORIO.md)
