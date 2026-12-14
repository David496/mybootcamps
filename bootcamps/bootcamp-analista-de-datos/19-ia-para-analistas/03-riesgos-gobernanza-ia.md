# Riesgos, privacidad y gobernanza de IA

> La IA generativa introduce riesgos nuevos sobre los datos y las decisiones. Un analista debe saber qué enviar, qué verificar y qué documentar.

---

## 1. Riesgos principales

| Riesgo | Ejemplo | Mitigación |
|---|---|---|
| Privacidad | Enviar datos de clientes a un chatbot público | Usar herramientas aprobadas; anonimizar |
| Confidencialidad | Pegar código propietario | Revisar políticas; usar entorno corporativo |
| Alucinación | Cifra o fuente inventada | Verificar con datos y fuentes |
| Sesgo | Recomendaciones discriminatorias | Auditoría y revisión humana |
| Propiedad intelectual | Generar contenido con material protegido | Revisar licencias y políticas |
| Seguridad | Código con vulnerabilidades | Revisar y probar |
| Dependencia | No saber explicar el resultado | Documentar y entender |
| Reputación | Publicar un error | Revisión antes de publicar |

---

## 2. Privacidad

### Qué no enviar

- Nombres, DNI, RUC de personas.
- Correos, teléfonos, direcciones.
- Datos de salud.
- Información financiera confidencial.
- Contratos.
- Credenciales.
- Código propietario.
- Bases de datos completas.

### Qué hacer

- Usar datos sintéticos.
- Anonimizar o agregar.
- Usar la herramienta corporativa aprobada.
- Revisar la política de retención del proveedor.
- No asumir que "no se guarda".
- Documentar el flujo.

### Ejemplo

En lugar de:

```text
Analiza este CSV con nombres y correos de clientes.
```

Usa:

```text
Analiza esta tabla agregada por segmento y mes, sin identificadores.
```

---

## 3. Propiedad intelectual y licencias

- Verifica los términos de la herramienta.
- Revisa si el contenido generado puede usarse comercialmente.
- No reproduzcas material protegido.
- Cita fuentes cuando corresponda.
- Respeta licencias de datos y software.
- Documenta el uso de contenido generado.

Las políticas varían por proveedor y plan. No asumas.

---

## 4. Sesgos y equidad

La IA puede reproducir sesgos de los datos con los que fue entrenada.

### Señales

- Resultados distintos para grupos similares.
- Recomendaciones que refuerzan estereotipos.
- Exclusión de segmentos pequeños.
- Justificaciones vagas.

### Mitigación

- Revisión por subgrupos.
- Variables sensibles auditadas.
- Revisión humana.
- Documentación.
- Mecanismo de apelación.

---

## 5. Seguridad del código generado

- Puede tener vulnerabilidades.
- Puede usar librerías obsoletas.
- Puede exponer credenciales.
- Puede no manejar errores.
- Puede tener dependencias innecesarias.

### Checklist

- [ ] Sin credenciales hardcodeadas.
- [ ] Dependencias verificadas.
- [ ] Manejo de errores.
- [ ] Validación de entradas.
- [ ] Permisos mínimos.
- [ ] Pruebas.
- [ ] Revisión de seguridad.

---

## 6. Gobernanza de IA en la empresa

### Política mínima

1. Herramientas aprobadas.
2. Datos permitidos y prohibidos.
3. Revisión humana obligatoria.
4. Documentación de uso.
5. Capacitación.
6. Canal de incidentes.
7. Auditoría.
8. Responsable.

### Inventario de casos de uso

| Caso | Herramienta | Datos | Riesgo | Control |
|---|---|---|---|---|
| Borrador SQL | Copiloto aprobado | Esquema sin datos | Medio | Revisión |
| Resumen de reunión | Asistente | Notas internas | Bajo | Revisión |
| Análisis de clientes | No permitido en público | Datos personales | Alto | Entorno seguro |

---

## 7. Regulación

- Perú: Ley 29733 y Reglamento D.S. 016-2024-JUS para datos personales.
- La IA puede involucrar tratamiento de datos personales; aplica la normativa.
- Nuevas normas pueden surgir. Verifica fuentes oficiales.
- No existe una ley integral de IA vigente en Perú al cierre de este material; el marco puede cambiar.
- En la Unión Europea, el AI Act establece obligaciones por nivel de riesgo (referencia internacional).

**Aviso:** orientación general, no asesoría legal.

---

## 8. Documentación y transparencia

### Registro de uso

- Fecha.
- Herramienta.
- Tarea.
- Datos enviados (categoría, no contenido).
- Resultado.
- Verificación.
- Responsable.

### Comunicación

- Informa al equipo cuando uses IA en un entregable.
- No ocultes errores.
- Corrige públicamente si publicaste algo incorrecto.

---

## 9. Incidentes

### Ejemplo

Un analista pega una muestra de clientes en un chatbot público.

### Respuesta

1. Detener el uso.
2. Evaluar qué datos se enviaron.
3. Notificar a seguridad/privacidad.
4. Documentar.
5. Evaluar obligaciones de notificación.
6. Corregir el proceso.
7. Capacitar.

No esperes a que se propague.

---

## 10. Caso: uso responsable en un proyecto

**Contexto:** analista prepara un informe de churn.

**Uso permitido:**

- Generar borrador de SQL con esquema sin datos.
- Resumir notas propias.
- Revisar redacción.

**Uso prohibido:**

- Enviar la base de clientes.
- Generar conclusiones sin revisar.
- Publicar cifras sin verificar.

**Documentación:** se registra el uso y la verificación.

---

## 11. Buenas prácticas

- Usa herramientas aprobadas.
- Minimiza datos.
- Verifica todo.
- Documenta.
- Revisa sesgos.
- Protege secretos.
- Capacita.
- Ten plan de incidentes.
- No delegues decisiones sensibles.
- Mantén el juicio humano.

---

## 12. Errores frecuentes

- Pegar datos reales en chatbots públicos.
- Asumir que la herramienta no guarda nada.
- Usar código sin revisar.
- Publicar texto sin verificar.
- Ignorar sesgos.
- No documentar.
- No tener política.
- No capacitar.
- Creer que la IA es neutral.
- Delegar decisiones de personas.

---

## 13. Ejercicio

1. Revisa la política de privacidad de una herramienta de IA.
2. Clasifica cinco tareas según riesgo.
3. Diseña una política de uso para un equipo de 5 analistas.
4. Redacta un registro de uso.
5. Simula un incidente y escribe la respuesta.
6. Identifica tres sesgos posibles en un caso.
7. Documenta limitaciones.

---

## 14. Referencias

- NIST. *AI Risk Management Framework*. <https://www.nist.gov/itl/ai-risk-management-framework>
- UNESCO. *Guidance for generative AI*. <https://www.unesco.org/en/articles/guidance-generative-ai-education-and-research>
- Microsoft Learn. *Responsible AI*. <https://learn.microsoft.com/en-us/azure/machine-learning/concept-responsible-ai>
- Autoridad Nacional de Protección de Datos Personales. <https://www.gob.pe/anpd>
- Congreso de la República del Perú. *Ley 29733*. <https://www.gob.pe/institucion/minjus/normas-legales/243470-29733>
- Unión Europea. *AI Act*. <https://artificialintelligenceact.eu/>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [02-prompting-verificacion.md](02-prompting-verificacion.md) · **Siguiente módulo:** [20-comunicacion-stakeholders](../20-comunicacion-stakeholders/README.md)
