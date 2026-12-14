# Módulo 19 — IA para analistas de datos

> La IA generativa acelera el trabajo, pero no reemplaza el criterio. Un analista que sabe promptear, verificar y proteger datos es más productivo; uno que confía sin revisar es un riesgo.

---

## 1. Introducción

Los asistentes de IA ya escriben SQL, explican código, generan gráficos, redactan correos y resumen documentos. También inventan cifras, citan fuentes inexistentes y reproducen sesgos. La diferencia entre usarla bien y usarla mal está en el proceso: formular, verificar, documentar y proteger.

Este módulo enseña a usar IA como copiloto en tareas de analítica: explorar datos, escribir consultas, documentar, preparar presentaciones y aprender. No enseña a entrenar modelos ni a construir chatbots; eso corresponde a otros perfiles.

## 2. Objetivos de aprendizaje

1. Identificar tareas donde la IA aporta y donde no.
2. Escribir prompts claros con contexto, formato y restricciones.
3. Verificar resultados de IA con datos y lógica.
4. Detectar alucinaciones y sesgos.
5. Proteger información sensible al usar herramientas externas.
6. Documentar el uso de IA en un proyecto.
7. Usar IA para aprender sin depender de ella.
8. Automatizar tareas repetitivas con supervisión.
9. Evaluar riesgos legales y éticos.
10. Mantener la autoría y la responsabilidad.

## 3. Importancia profesional

En una entrevista pueden pedirte:

- "¿Cómo usas IA en tu trabajo?"
- "¿Cómo verificas lo que te devuelve?"
- "¿Qué datos no enviarías a ChatGPT?"
- "¿La IA puede reemplazar a un analista?"
- "¿Qué riesgo ves en generar SQL con IA?"

La respuesta madura: "la uso para acelerar tareas acotadas, verifico con datos, documento y no envío información confidencial".

## 4. Conocimientos previos

- Módulos 04, 08 y 18.
- Uso básico de asistentes de IA.

## 5. Mapa del módulo

| Archivo | Contenido |
|---|---|
| [01-ia-productividad-analista.md](01-ia-productividad-analista.md) | Casos de uso, límites, herramientas, flujo |
| [02-prompting-verificacion.md](02-prompting-verificacion.md) | Prompts, contexto, verificación, alucinaciones |
| [03-riesgos-gobernanza-ia.md](03-riesgos-gobernanza-ia.md) | Privacidad, sesgos, propiedad, políticas, documentación |

## 6. Desarrollo conceptual

### 6.1 Qué puede hacer

- Explicar conceptos.
- Generar borradores de SQL, Python o DAX.
- Traducir código entre lenguajes.
- Resumir documentos.
- Sugerir estructuras de presentación.
- Revisar ortografía y estilo.
- Generar datos de prueba (sintéticos).
- Ayudar a depurar errores.

### 6.2 Qué no debería hacer sin supervisión

- Decidir sobre personas.
- Inventar cifras.
- Afirmar causalidad.
- Acceder a datos confidenciales.
- Reemplazar la validación.
- Citar fuentes sin verificar.
- Producir conclusiones finales.

### 6.3 Modelo de uso

```text
Tarea → Prompt → Resultado → Verificación → Ajuste → Documentación
```

La verificación no es opcional. Es parte del trabajo.

### 6.4 Privacidad

No envíes a herramientas externas:

- Datos personales.
- Información financiera confidencial.
- Código propietario.
- Credenciales.
- Documentos internos.

Si la empresa tiene una herramienta aprobada, úsala. Si no, consulta antes.

### 6.5 Autoría

El analista es responsable del entregable. La IA no firma, no audita y no asume consecuencias.

## 7. Funcionamiento interno

Los modelos de lenguaje predicen texto probable a partir de patrones. No consultan una base de verdad a menos que tengan una herramienta de búsqueda. Por eso pueden:

- Inventar referencias.
- Confundir versiones.
- Omitir supuestos.
- Reproducir estereotipos.
- Ser convincentes y estar equivocados.

Entender esto ayuda a verificar.

## 8. Herramientas

- Asistentes conversacionales.
- Copilotos integrados en editores.
- Herramientas de BI con IA (verificar licencias).
- Librerías de ML.
- Herramientas de transcripción y resumen.

No todas son gratuitas. Verifica precios y condiciones.

## 9. Caso: generar una consulta SQL

**Tarea:** ventas por canal y mes en PostgreSQL.

**Prompt:**

```text
Actúa como analista de datos senior.
Contexto: PostgreSQL. Tabla ventas(venta_id, linea, fecha date, canal text, venta_neta_pen numeric).
Tarea: devuelve una consulta que calcule ventas por mes y canal, ordenadas por mes y ventas descendente.
Restricciones: usa DATE_TRUNC, no uses SELECT *, comenta la consulta.
Formato: solo SQL + una breve explicación.
```

**Verificación:**

1. Ejecutar en la base.
2. Comparar totales con la tabla original.
3. Revisar que el mes no pierda ventas.
4. Revisar nulos y canales.
5. Medir rendimiento.

**Documentación:**

> "Consulta generada con asistencia de IA y verificada contra la fuente. Se ajustó el alias de mes."

## 10. Procedimiento paso a paso

1. Define la tarea y el resultado esperado.
2. Decide si la IA es adecuada.
3. Prepara el contexto sin datos sensibles.
4. Escribe el prompt.
5. Revisa el resultado.
6. Verifica con datos.
7. Ajusta.
8. Documenta.
9. Asume la responsabilidad.

## 11. Buenas prácticas

- Usa IA para borradores, no para verdades.
- Verifica cifras y fuentes.
- No envíes datos confidenciales.
- Documenta el uso.
- Mantén el juicio humano.
- Aprende del proceso, no solo del resultado.
- Revisa licencias.
- Prueba con casos límite.
- Pide explicaciones.
- Corrige y registra.

## 12. Errores frecuentes

- Copiar SQL sin ejecutarlo.
- Confiar en cifras inventadas.
- Enviar datos de clientes.
- Citar fuentes no verificadas.
- Usar IA para decisiones sensibles.
- No documentar.
- Ignorar sesgos.
- Presentar texto generado como propio sin revisión.
- Depender de la herramienta.
- No revisar términos y condiciones.

## 13. Limitaciones

La IA no conoce tu empresa, tus datos ni tus restricciones legales. No garantiza exactitud. Los modelos cambian. Las políticas de privacidad varían. Este módulo no promociona ninguna herramienta de pago ni promete resultados.

## 14. Documentación

Incluye:

- Tarea.
- Herramienta.
- Prompt.
- Resultado.
- Verificación.
- Ajustes.
- Limitaciones.
- Responsable.

## 15. Glosario

**IA, IA generativa, modelo de lenguaje, prompt, contexto, alucinación, copiloto, verificación, sesgo, privacidad, propiedad intelectual, autoría, automatización, RAG, agente.**

## 16. Referencias

- OpenAI. *Prompt engineering guide*. <https://platform.openai.com/docs/guides/prompt-engineering>
- Microsoft Learn. *Copilot*. <https://learn.microsoft.com/en-us/copilot/>
- Google. *Prompting guide*. <https://ai.google.dev/gemini-api/docs/prompting-strategies>
- NIST. *AI Risk Management Framework*. <https://www.nist.gov/itl/ai-risk-management-framework>
- UNESCO. *Guidance for generative AI in education and research*. <https://www.unesco.org/en/articles/guidance-generative-ai-education-and-research>

**Consultado:** 2026-12-12.

---

**Siguiente:** [01-ia-productividad-analista.md](01-ia-productividad-analista.md) · **Volver:** [README](../README.md)
