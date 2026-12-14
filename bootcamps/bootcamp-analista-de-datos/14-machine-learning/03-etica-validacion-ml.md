# Ética, validación y monitoreo de modelos

> Un modelo no termina cuando alcanza una métrica. Termina cuando se entiende su impacto, se documentan sus límites y se monitorea su comportamiento en el mundo real.

---

## 1. Por qué la ética es parte del trabajo

Los modelos se usan para decidir a quién dar crédito, a quién llamar, qué precio ofrecer, qué cliente retener. Esas decisiones afectan personas. Un analista debe preguntarse:

- ¿El modelo usa variables sensibles o proxies?
- ¿Podría discriminar a un grupo?
- ¿La decisión es explicable?
- ¿Hay mecanismo de apelación?
- ¿Los datos tienen base legal?
- ¿El modelo se probó en poblaciones distintas?

No necesitas ser abogado, pero sí levantar la mano cuando algo no está bien.

---

## 2. Sesgos

### Origen

| Sesgo | Dónde aparece |
|---|---|
| Histórico | Datos que reflejan discriminación pasada |
| Selección | La muestra no representa a la población |
| Medición | La variable mide distinto según el grupo |
| Etiqueta | La etiqueta es un proxy imperfecto |
| Representación | Faltan grupos en el entrenamiento |
| Despliegue | El contexto cambia y el modelo no |

### Ejemplo

Un modelo de contratación entrenado con decisiones pasadas aprende los sesgos de quienes contrataban antes. Si el histórico favorecía a cierto perfil, el modelo lo reproduce y lo amplifica.

### Mitigación

- Auditoría de variables.
- Métricas por subgrupo.
- Datos representativos.
- Revisiones humanas.
- Restricciones de equidad.
- Documentación y transparencia.
- Participación de personas afectadas.

Las métricas de equidad no son neutrales: distintas definiciones (paridad demográfica, igualdad de oportunidades, calibración) pueden entrar en conflicto. Documenta cuál usas y por qué.

---

## 3. Privacidad

En Perú, la Ley 29733 y su Reglamento (D.S. 016-2024-JUS) establecen principios y obligaciones para el tratamiento de datos personales.

### Preguntas antes de usar una variable

1. ¿Tengo base legal o consentimiento?
2. ¿La finalidad es compatible con la recolección?
3. ¿Es necesaria o puedo usar datos agregados?
4. ¿Cuánto tiempo la conservaré?
5. ¿Quién tiene acceso?
6. ¿Puedo reidentificar a alguien?
7. ¿El proveedor cumple medidas de seguridad?

### Minimización

- Usa solo las columnas necesarias.
- Agrega antes de compartir.
- Enmascara identificadores.
- Evita cruzar datasets para reidentificar.
- Documenta el flujo de datos.

---

## 4. Documentación del modelo

### Ficha mínima

| Campo | Contenido |
|---|---|
| Nombre y versión | `churn_v1` |
| Objetivo | Predecir abandono a 90 días |
| Decisión | Campaña de retención |
| Datos | Ventas 2024-2026 |
| Unidad | Cliente-mes |
| Etiqueta | Sin compras en 90 días |
| Features | 12 variables, ventanas de 6 meses |
| Modelo | Regresión logística |
| Métricas | ROC-AUC 0.78, PR-AUC 0.41 |
| Subgrupos | Revisado por canal y segmento |
| Limitaciones | Sin datos de competencia |
| Responsable | Equipo de clientes |
| Monitoreo | Mensual |

### Model card

Una descripción estructurada para audiencia técnica y de negocio. Incluye uso previsto, fuera de alcance, datos, evaluación, sesgos y consideraciones éticas.

---

## 5. Validación antes de desplegar

- Revisar fuga de información.
- Evaluar en test no visto.
- Evaluar por segmentos.
- Revisar calibración.
- Simular el impacto de negocio.
- Revisar estabilidad temporal.
- Probar con datos incompletos.
- Definir umbral y proceso de revisión.
- Documentar supuestos.
- Aprobar con negocio, riesgo y legal cuando corresponda.

### Prueba de estrés

¿Qué pasa si:

- La distribución cambia?
- Falta una feature?
- Llega un cliente con valores extremos?
- El volumen se duplica?
- El modelo devuelve probabilidades fuera de rango?

---

## 6. Monitoreo

### Qué monitorear

| Tipo | Métrica |
|---|---|
| Datos | Nulos, rangos, distribución |
| Modelo | Score medio, tasa de positivos |
| Desempeño | Métricas cuando llega la etiqueta |
| Negocio | Conversión, margen, churn |
| Sesgo | Métricas por subgrupo |
| Operación | Latencia, errores, costo |

### Drift

- **Data drift:** cambia la distribución de las features.
- **Concept drift:** cambia la relación entre features y target.

```python
# Ejemplo simple: comparar medias entre train y producción
for col in features:
    print(col, train[col].mean(), produccion[col].mean())
```

Para detección formal: PSI (Population Stability Index), KS, pruebas de distribución.

### Alertas

- Caída de métricas.
- Cambio abrupto de score.
- Aumento de nulos.
- Cambio de mix de clientes.
- Resultado fuera de rango.

---

## 7. Gobierno del modelo

- Inventario de modelos.
- Versiones y repositorio.
- Datos de entrenamiento versionados.
- Aprobaciones.
- Registro de decisiones.
- Revisión periódica.
- Plan de retiro.
- Responsable claro.

Un modelo sin dueño es un riesgo.

---

## 8. Explicabilidad

### Según la audiencia

| Audiencia | Necesita |
|---|---|
| Usuario afectado | Razón comprensible de la decisión |
| Negocio | Variables principales y efecto |
| Auditoría | Documentación, datos, métricas |
| Técnica | Código, hiperparámetros, validación |

### Herramientas

- Coeficientes.
- SHAP.
- LIME.
- PDP.
- Reglas de decisión.

**Cuidado:** una explicación no es una justificación causal. SHAP explica el modelo, no el mundo.

---

## 9. Uso responsable

- No uses el modelo como única base en decisiones de alto impacto.
- Permite revisión humana.
- Ofrece canal de apelación.
- Comunica limitaciones.
- No uses variables prohibidas o proxies.
- Evalúa impacto diferencial.
- Documenta y audita.
- Detén el modelo si causa daño.

---

## 10. Caso: modelo de propensión

**Riesgo:** llamar solo a clientes con alto score puede excluir clientes pequeños que crecerían con atención.

**Mitigación:**

- Reservar un porcentaje de llamadas para clientes fuera del top.
- Medir el desempeño en ese grupo.
- Revisar si el modelo perpetúa desigualdades.
- Documentar el criterio.

**Conclusión:** el modelo optimiza una métrica, pero la estrategia comercial debe decidir qué valores prioriza.

---

## 11. Errores frecuentes

- Ignorar sesgos por prisa.
- Usar variables sensibles sin justificación.
- No documentar la etiqueta.
- Desplegar sin monitoreo.
- Confundir explicabilidad con causalidad.
- No revisar subgrupos.
- No tener plan de retiro.
- No involucrar a legal/riesgo.
- Presentar el modelo como objetivo.
- Ocultar limitaciones.

---

## 12. Ejercicio

1. Redacta una model card de una página para un modelo de churn.
2. Identifica tres variables sensibles o proxies.
3. Define métricas por subgrupo.
4. Diseña un plan de monitoreo mensual.
5. Escribe un plan de contingencia si el modelo falla.
6. Explica a un gerente qué significa drift.
7. Declara tres limitaciones éticas.

---

## 13. Referencias

- Microsoft Learn. *Responsible AI*. <https://learn.microsoft.com/en-us/azure/machine-learning/concept-responsible-ai>
- Google. *Responsible AI practices*. <https://ai.google/responsibility/responsible-ai-practices/>
- NIST. *AI Risk Management Framework*. <https://www.nist.gov/itl/ai-risk-management-framework>
- Molnar, C. *Interpretable Machine Learning*. <https://christophm.github.io/interpretable-ml-book/>
- Congreso de la República del Perú. *Ley 29733*. <https://www.gob.pe/institucion/minjus/normas-legales/243470-29733>
- Autoridad Nacional de Protección de Datos Personales. <https://www.gob.pe/anpd>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [02-clasificacion-regresion-metricas.md](02-clasificacion-regresion-metricas.md) · **Siguiente módulo:** [15-herramientas-bi](../15-herramientas-bi/README.md)
