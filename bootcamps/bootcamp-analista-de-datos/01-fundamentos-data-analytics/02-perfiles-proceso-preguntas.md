# Perfiles, proceso analítico y preguntas de negocio

> Un analista no empieza con una consulta: empieza con una conversación. Este archivo explica cómo se reparten las responsabilidades, cómo se convierte una necesidad en una pregunta analítica y cómo se piensa críticamente sobre la evidencia.

---

## 1. Responsabilidades por rol

### Data Analyst

- Entiende el problema y el contexto.
- Obtiene y valida datos.
- Limpia y transforma.
- Analiza tendencias, segmentos y desviaciones.
- Construye reportes y dashboards.
- Comunica hallazgos y recomendaciones.

**No es su responsabilidad principal:** administrar la base de datos, diseñar la arquitectura cloud, entrenar modelos complejos de producción o definir la estrategia corporativa.

### BI Analyst

- Traduce requisitos de información en reportes.
- Diseña el modelo semántico.
- Escribe medidas DAX.
- Publica, comparte y asegura.
- Monitorea actualización y rendimiento.

En empresas pequeñas, el analista y el BI analyst son la misma persona.

### Analytics Engineer

- Modela datos analíticos con SQL/dbt.
- Aplica tests y documentación.
- Diseña capas staging/intermediate/marts.
- Versiona y revisa cambios.
- Colabora con data engineers y analistas.

### Data Engineer

- Ingesta datos de fuentes.
- Construye pipelines y orquestación.
- Administra almacenamiento y cómputo.
- Monitorea, reintenta y optimiza.
- Garantiza disponibilidad y seguridad.

### Data Scientist

- Formula hipótesis y experimentos.
- Aplica estadística y machine learning.
- Valida modelos.
- Interpreta resultados y límites.

### Quién hace qué en un proyecto típico

| Actividad | Analyst | BI | Analytics Eng. | Data Eng. | Data Scientist |
|---|---|---|---|---|---|
| Entrevistar al negocio | ● | ● | ○ | ○ | ○ |
| Extraer datos | ● | ● | ● | ● | ● |
| Limpiar datos | ● | ● | ● | ● | ● |
| Modelar dimensiones | ○ | ● | ● | ○ | ○ |
| Construir dashboard | ● | ● | ○ | ○ | ○ |
| Entrenar modelo | ○ | ○ | ○ | ○ | ● |
| Orquestar pipeline | ○ | ○ | ○ | ● | ○ |
| Comunicar al negocio | ● | ● | ○ | ○ | ● |

● responsabilidad principal · ○ colaboración

---

## 2. Del problema de negocio a la pregunta analítica

### 2.1 Escuchar el síntoma

El negocio suele expresar un síntoma, no una pregunta:

- "Las ventas bajaron."
- "El gerente quiere un dashboard."
- "No confiamos en los números."
- "Se nos va el cliente."

Tu trabajo es traducir el síntoma en una pregunta respondible.

### 2.2 Marco de traducción

```text
Síntoma → Decisión → Pregunta → Métrica → Datos → Análisis → Recomendación
```

Ejemplo:

| Elemento | Ejemplo |
|---|---|
| Síntoma | "Las ventas de Lima bajaron en octubre." |
| Decisión | ¿Asignar más presupuesto a Lima o investigar la causa? |
| Pregunta | ¿La caída se debe a menos clientes, menos frecuencia o menor ticket? |
| Métricas | Clientes activos, compras por cliente, ticket promedio |
| Datos | Ventas, clientes, fechas, canal |
| Análisis | Descomposición de la variación |
| Recomendación | Acción sobre el componente que explica la mayor parte |

### 2.3 Criterios de una buena pregunta

- **Específica:** delimita población, periodo y métrica.
- **Respondible:** existe información suficiente.
- **Relevante:** cambia una decisión.
- **Medible:** se puede calcular y validar.
- **Acotada:** se puede responder en un tiempo razonable.

### 2.4 Preguntas malas y su corrección

| Mala | Problema | Mejor |
|---|---|---|
| "¿Cómo van las ventas?" | Sin periodo, segmento ni comparación | "¿Cómo variaron las ventas netas de Lima entre septiembre y octubre de 2026 frente al mismo periodo de 2025?" |
| "¿Por qué cayó el margen?" | Asume que cayó y no define margen | "¿Qué componentes (precio, costo, mix) explican la variación del margen bruto entre Q3 y Q4?" |
| "¿Qué dashboard necesito?" | Empieza por la solución | "¿Qué decisiones tomas hoy y qué información te falta para tomarlas?" |
| "¿Los clientes están contentos?" | Concepto vago | "¿Cómo cambió el NPS y la recompra a 90 días por segmento?" |

---

## 3. Pensamiento analítico y crítico

### 3.1 Pensamiento analítico

Descomponer un problema en partes, identificar variables, relaciones y datos necesarios. Ejemplo: descomponer ventas en clientes × frecuencia × ticket.

### 3.2 Pensamiento crítico

Cuestionar supuestos, buscar evidencia contradictoria y evaluar la calidad de las fuentes. Preguntas:

- ¿De dónde viene este dato?
- ¿Qué no se está midiendo?
- ¿Hay sesgo de selección?
- ¿La comparación es justa?
- ¿Qué explicación alternativa existe?
- ¿Qué evidencia refutaría mi conclusión?

### 3.3 Sesgos frecuentes

| Sesgo | Descripción | Ejemplo |
|---|---|---|
| Confirmación | Buscar solo datos que apoyan la hipótesis | Ignorar clientes que sí compraron |
| Supervivencia | Analizar solo los que quedaron | Estudiar solo clientes activos para entender churn |
| Selección | Muestra no representativa | Encuesta solo a clientes satisfechos |
| Anclaje | Depender del primer número | Aceptar el presupuesto inicial como verdad |
| Disponibilidad | Usar el dato más fácil | Medir clics porque es fácil, no ventas |
| Autoridad | Aceptar algo porque lo dijo un jefe | No validar una cifra |
| Costo hundido | Seguir invirtiendo por lo ya gastado | Mantener una campaña mala |

### 3.4 Cómo reducir sesgos

- Escribe la hipótesis antes de mirar los resultados.
- Busca datos que puedan contradecirla.
- Usa una muestra de validación.
- Pide revisión a otra persona.
- Documenta supuestos.
- Distingue hechos, inferencias y opiniones.

---

## 4. Análisis descriptivo, diagnóstico, predictivo y prescriptivo

### Descriptivo

Responde "qué pasó". Ejemplos: ventas por mes, distribución de edades, ticket promedio. Es la base, pero no explica causas.

### Diagnóstico

Responde "por qué pasó". Técnicas: segmentación, comparación, correlación, descomposición, cohortes. Cuidado: una correlación no prueba causalidad.

### Predictivo

Responde "qué podría pasar". Técnicas: regresión, series temporales, clasificación. Requiere validar el modelo fuera de la muestra y comunicar incertidumbre.

### Prescriptivo

Responde "qué hacer". Técnicas: optimización, experimentos, simulación, priorización. Requiere conocer restricciones y costos.

---

## 5. Comunicar resultados

### Estructura de una conclusión

1. **Hallazgo:** "El margen cayó 4.2 puntos."
2. **Evidencia:** "El 68 % de la caída se concentra en dos categorías."
3. **Interpretación:** "El principal impulsor es el aumento del descuento promedio, no el costo."
4. **Limitación:** "No tenemos datos de competencia; no podemos atribuir la causa a una acción externa."
5. **Recomendación:** "Probar un límite de descuento del 10 % en esas categorías durante cuatro semanas."

### Regla 3-30-3

- **3 segundos:** el título y el KPI principal deben decir lo importante.
- **30 segundos:** el gráfico y los filtros deben permitir entender el hallazgo.
- **3 minutos:** el detalle y la metodología deben estar disponibles para quien quiera profundizar.

### Para audiencias distintas

| Audiencia | Qué necesita | Qué evitar |
|---|---|---|
| Gerencia | Decisión, impacto, riesgo | Detalle técnico excesivo |
| Área operativa | Acción concreta, responsables | Abstracciones |
| Equipo técnico | Método, supuestos, código | Falta de reproducibilidad |
| Auditoría | Fuente, controles, trazabilidad | Cifras sin respaldo |

---

## 6. Caso: "necesitamos un dashboard"

Un gerente pide un dashboard de ventas. El analista pregunta:

1. ¿Qué decisión tomas con ese dashboard?
2. ¿Qué preguntas no puedes responder hoy?
3. ¿Con qué frecuencia lo usarás?
4. ¿Qué harías si el número baja?
5. ¿Quién más lo verá?

Descubre que el problema real es que las reuniones mensuales discuten cifras contradictorias entre áreas. El entregable no es un dashboard más grande, sino una **definición única de métricas** y un reporte conciso con fuente y responsables. El dashboard es un medio, no el objetivo.

---

## 7. Buenas prácticas

- Entrevista antes de consultar.
- Repite el problema con tus palabras y valida.
- Define el alcance por escrito.
- Documenta lo que queda fuera.
- Haz un prototipo rápido antes de construir.
- Revisa con el usuario.
- Mide adopción, no solo entregables.

## 8. Errores frecuentes

- Aceptar el pedido literal sin entender la necesidad.
- Prometer un dashboard para ayer sin datos.
- No definir el éxito.
- Entregar y desaparecer.
- Cambiar el alcance sin comunicarlo.
- Usar jerga con audiencias no técnicas.
- No distinguir hechos de opiniones.

## 9. Ejercicio de práctica (no examen)

Elige una noticia de negocio peruano y escribe:

1. El síntoma.
2. La decisión posible.
3. Tres preguntas analíticas.
4. Dos métricas por pregunta.
5. Una limitación de los datos disponibles.

No hay respuesta única; el objetivo es practicar el razonamiento.

## 10. Referencias

- Microsoft Learn. *Business intelligence* y *Data analytics*.
- Harvard Business Review. *Data science and the art of persuasion*.
- Kahneman, D. *Thinking, Fast and Slow* (sesgos).
- Kimball, R. y Ross, M. *The Data Warehouse Toolkit*.

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [03-kpis-casos-aplicacion.md](03-kpis-casos-aplicacion.md)
