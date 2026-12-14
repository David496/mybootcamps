# Prompting y verificación

> Un buen prompt no es magia: es contexto claro, restricciones explícitas y formato definido. La verificación es la parte que separa al analista del usuario que copia y pega.

---

## 1. Anatomía de un prompt

| Elemento | Pregunta | Ejemplo |
|---|---|---|
| Rol | ¿Quién debe responder? | "Analista de datos senior" |
| Contexto | ¿Qué datos y herramientas? | PostgreSQL, tabla ventas |
| Tarea | ¿Qué debe hacer? | Calcular margen por canal |
| Restricciones | ¿Qué evitar? | No SELECT *, usar NULLIF |
| Formato | ¿Cómo entregar? | Solo SQL comentado |
| Criterio | ¿Cómo se evalúa? | Debe coincidir con totales |

### Plantilla

```text
Actúa como [rol].
Contexto: [motor, tablas, columnas, periodo].
Tarea: [resultado esperado].
Restricciones: [reglas, límites, cosas prohibidas].
Formato: [SQL, Python, tabla, bullets].
Criterio de éxito: [cómo verificar].
Si falta información, pregunta antes de inventar.
```

---

## 2. Contexto

### Qué incluir

- Motor y versión.
- Esquema de tablas.
- Tipos de columnas.
- Periodo.
- Definiciones de métricas.
- Audiencia.
- Restricciones de negocio.

### Ejemplo

```text
Motor: PostgreSQL 16.
Tabla ventas:
venta_id text, linea int, fecha date, cliente_id text,
producto_id text, canal text, cantidad int,
venta_neta_pen numeric(14,2), margen_bruto_pen numeric(14,2).
Periodo: 2024-01-01 a 2026-11-30.
Definición de margen: margen_bruto_pen / venta_neta_pen.
```

Sin contexto, la IA adivina. Y adivinar produce errores.

---

## 3. Restricciones

### Ejemplos

- "No uses `SELECT *`."
- "Usa `NULLIF` para evitar división por cero."
- "No inventes columnas."
- "Si falta un dato, indícalo."
- "No incluyas datos personales."
- "Devuelve solo el código."
- "Explica cada supuesto."

Las restricciones reducen el espacio de respuestas incorrectas.

---

## 4. Formato

| Necesidad | Formato |
|---|---|
| Código | Bloque de código |
| Comparación | Tabla |
| Resumen | Bullets |
| Informe | Markdown con secciones |
| Explicación | Pasos numerados |

Pide el formato exacto. Ahorra tiempo y facilita la revisión.

---

## 5. Iteración

### Si el resultado es incorrecto

1. Identifica el error.
2. Corrige el contexto o la restricción.
3. Vuelve a pedir.
4. No aceptes una explicación sin probar.

### Si el resultado es vago

Pide:

- Un ejemplo concreto.
- Supuestos explícitos.
- Alternativas.
- Criterios de validación.

### Si falta información

Un buen prompt permite decir "no sé". Agrega:

> "Si la información es insuficiente, no inventes; indica qué falta."

---

## 6. Alucinaciones

### Qué son

Afirmaciones plausibles pero falsas: columnas inexistentes, funciones que no existen, fuentes inventadas, cifras sin respaldo.

### Cómo detectarlas

- Ejecutar el código.
- Verificar columnas contra el esquema.
- Buscar la fuente citada.
- Comparar con documentación oficial.
- Revisar unidades y fechas.
- Pedir la lógica paso a paso.

### Ejemplos típicos

- "La tabla tiene columna `margen_pct`" (no existe).
- "Usa `PERCENTILE_CONT` en MySQL" (no aplica igual).
- "Según el INEI, el 73 %..." (cita inventada).
- "El R² de 0.98 demuestra causalidad" (falso).

---

## 7. Verificación de código

### Checklist

- [ ] ¿Compila/ejecuta?
- [ ] ¿Usa las columnas correctas?
- [ ] ¿Respeta el motor?
- [ ] ¿Maneja nulos?
- [ ] ¿Evita división por cero?
- [ ] ¿No duplica filas?
- [ ] ¿Los totales coinciden?
- [ ] ¿El rendimiento es aceptable?
- [ ] ¿Los casos límite funcionan?

### Prueba con datos controlados

```python
import pandas as pd

df = pd.DataFrame({
    "venta_id": ["F1", "F1"],
    "linea": [1, 1],
    "venta_neta_pen": [100.0, 100.0],
})

assert df.duplicated(subset=["venta_id", "linea"]).any()
```

Prueba el código con un caso pequeño donde conozcas la respuesta.

---

## 8. Verificación de texto

- Cada cifra debe tener fuente.
- Cada afirmación debe ser proporcional a la evidencia.
- Las recomendaciones deben ser accionables.
- Las limitaciones deben ser reales.
- El tono debe ser adecuado.
- No debe haber citas inventadas.

### Ejemplo

> "Las ventas crecieron 12 %." → Verifica: ¿contra qué periodo? ¿incluye devoluciones? ¿es nominal o real?

---

## 9. Prompt para revisar tu propio trabajo

```text
Actúa como revisor crítico de un análisis de datos.
Te entrego: [resumen].
Señala:
1. Afirmaciones sin evidencia.
2. Posibles sesgos.
3. Métricas mal definidas.
4. Conclusiones que exceden los datos.
5. Riesgos de privacidad.
No reescribas el análisis; solo crítica.
```

Úsalo antes de entregar. No para que te digan lo que quieres oír.

---

## 10. Documentación del uso de IA

```markdown
## Uso de IA
- Herramienta: [nombre]
- Tarea: borrador de consulta SQL
- Prompt: [resumen]
- Verificación: ejecución contra PostgreSQL, comparación de totales, revisión de 5 casos
- Ajustes: filtro de fecha corregido
- Limitaciones: la IA no conocía el esquema; se proporcionó manualmente
```

La transparencia protege al analista y al equipo.

---

## 11. Errores frecuentes

- Prompt sin contexto.
- Aceptar la primera respuesta.
- No ejecutar el código.
- No verificar fuentes.
- Pedir "que suene convincente".
- Ocultar el uso de IA.
- Enviar datos sensibles.
- No probar casos límite.
- Confundir fluidez con exactitud.
- Delegar decisiones.

---

## 12. Ejercicio

1. Escribe un prompt para calcular ticket promedio por canal.
2. Ejecuta y verifica contra SQL propio.
3. Pide a la IA que explique sus supuestos.
4. Detecta un error deliberado en el prompt.
5. Corrige y vuelve a probar.
6. Documenta el proceso.
7. Pide una crítica de tu análisis.

---

## 13. Referencias

- OpenAI. *Prompt engineering*. <https://platform.openai.com/docs/guides/prompt-engineering>
- Anthropic. *Prompt engineering*. <https://docs.anthropic.com/en/docs/build-with-claude/prompt-engineering/overview>
- Google. *Prompting strategies*. <https://ai.google.dev/gemini-api/docs/prompting-strategies>
- Microsoft Learn. *Copilot prompt guide*. <https://learn.microsoft.com/en-us/copilot/>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [01-ia-productividad-analista.md](01-ia-productividad-analista.md) · **Siguiente:** [03-riesgos-gobernanza-ia.md](03-riesgos-gobernanza-ia.md)
