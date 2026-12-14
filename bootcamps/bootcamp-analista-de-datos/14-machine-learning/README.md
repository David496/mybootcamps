# Módulo 14 — Machine Learning para analistas

> Un analista no necesita entrenar redes neuronales. Necesita entender qué hace un modelo, cuándo falla, cómo se evalúa y cómo traducir sus resultados a una decisión de negocio.

---

## 1. Introducción

Machine Learning (ML) aparece cada vez más en ofertas de analista: segmentación, propensión de compra, churn, detección de fraude, pronóstico de demanda. Muchas de esas tareas se resuelven con modelos simples bien validados, no con arquitecturas complejas.

Este módulo enseña los fundamentos que permiten colaborar con científicos de datos y, en muchos casos, resolver un problema tabular con regresión logística, árboles o gradient boosting. El foco está en la formulación, la validación, las métricas y la interpretación; no en la competencia de Kaggle.

## 2. Objetivos de aprendizaje

1. Distinguir ML supervisado, no supervisado y por refuerzo.
2. Formular un problema: unidad, objetivo, features, horizonte y métrica.
3. Separar train, validación y test; usar validación cruzada correctamente.
4. Detectar y evitar fuga de información.
5. Entrenar y evaluar modelos de clasificación y regresión.
6. Interpretar matriz de confusión, precisión, recall, F1, ROC-AUC y PR-AUC.
7. Interpretar MAE, RMSE y R².
8. Manejar desbalance de clases.
9. Explicar overfitting, underfitting y regularización.
10. Usar importancia de variables e interpretación con cautela.
11. Reconocer sesgos, equidad y límites éticos.
12. Documentar un modelo para que otro pueda reproducirlo.

## 3. Importancia profesional

En una entrevista pueden pedirte:

- "¿Qué métrica usarías para un modelo de churn y por qué?"
- "Tu modelo tiene 95 % de accuracy, ¿es bueno?"
- "¿Qué es fuga de información?"
- "¿Cómo validas un modelo temporal?"
- "¿Qué diferencia hay entre precisión y recall?"
- "¿Cómo explicas el modelo a un gerente?"

Responder bien estas preguntas diferencia a un analista que entiende el negocio de uno que solo ejecuta código.

## 4. Conocimientos previos

- Módulo 05: estadística e inferencia.
- Módulo 08: Python y pandas.
- Módulo 10: KPIs y métricas de negocio.
- Módulo 13: regresión, clustering y experimentación.

## 5. Mapa del módulo

| Archivo | Contenido |
|---|---|
| [01-fundamentos-ml.md](01-fundamentos-ml.md) | Tipos, formulación, features, train/test, overfitting, fuga |
| [02-clasificacion-regresion-metricas.md](02-clasificacion-regresion-metricas.md) | Modelos, métricas, desbalance, interpretación |
| [03-etica-validacion-ml.md](03-etica-validacion-ml.md) | Sesgos, equidad, documentación, monitoreo, límites |

## 6. Desarrollo conceptual

### 6.1 Qué es ML

Un modelo aprende patrones a partir de datos para hacer predicciones o clasificaciones. No "entiende" el negocio: optimiza una función sobre los datos que le das. Si los datos están sesgados, el modelo aprende el sesgo.

### 6.2 Tipos

- **Supervisado:** hay etiqueta. Clasificación (churn sí/no), regresión (ventas).
- **No supervisado:** no hay etiqueta. Clustering, reducción de dimensionalidad.
- **Por refuerzo:** un agente aprende por recompensa. Menos común en analítica de negocio.

### 6.3 Formulación

Antes de entrenar:

1. ¿Cuál es la unidad? Cliente, pedido, mes.
2. ¿Cuál es el objetivo? Churn a 90 días.
3. ¿Qué features están disponibles en el momento de predecir?
4. ¿Cuál es el horizonte?
5. ¿Qué decisión cambia?
6. ¿Cuál es el costo de un falso positivo y de un falso negativo?
7. ¿Cuál es la métrica de éxito?

### 6.4 Train, validación y test

- **Train:** ajustar.
- **Validación:** elegir hiperparámetros y modelo.
- **Test:** evaluar una sola vez al final.

En series temporales, usa cortes cronológicos. En datos tabulares con grupos (clientes), evita que el mismo cliente esté en train y test.

### 6.5 Overfitting y underfitting

- **Overfitting:** memoriza el train, falla en test.
- **Underfitting:** no captura el patrón.
- **Regularización:** penaliza complejidad (L1, L2).
- **Más datos:** suele ser la mejor solución.
- **Modelos más simples:** a menudo generalizan mejor.

### 6.6 Fuga de información

Ocurre cuando una feature contiene información del futuro o de la etiqueta.

Ejemplos:

- Usar `fecha_baja` para predecir churn antes de la baja.
- Incluir el monto de la compra en un modelo de propensión a comprar.
- Calcular la media con todo el dataset antes de dividir.
- Target encoding sin validación adecuada.

La fuga produce métricas excelentes en test y fracaso en producción.

## 7. Funcionamiento interno

Un modelo supervisado minimiza una función de pérdida sobre el train. La calidad se mide en datos no vistos. La elección del modelo depende de:

- Tamaño y naturaleza de los datos.
- Relaciones lineales o no lineales.
- Interpretabilidad requerida.
- Costo de entrenamiento e inferencia.
- Necesidad de explicar decisiones.

## 8. Herramientas

- scikit-learn.
- pandas, NumPy.
- matplotlib, seaborn.
- statsmodels (inferencia).
- XGBoost, LightGBM (tabular).
- SHAP (interpretabilidad).
- MLflow (experimentos).
- Jupyter.

## 9. Caso empresarial: propensión de compra

Comercial Andina quiere priorizar llamadas comerciales. Pregunta: ¿qué clientes tienen mayor probabilidad de comprar en los próximos 30 días?

**Diseño:**

- Unidad: cliente-mes.
- Etiqueta: compró o no en los 30 días siguientes.
- Features: compras previas, recencia, frecuencia, margen, categoría preferida, canal.
- Corte temporal: entrenar con 2024-2025, validar 2026.
- Métrica: PR-AUC y recall en el top 20 %.
- Decisión: llamar a los 100 clientes con mayor score.

**Cuidado:** no usar información posterior al corte. No evaluar con accuracy si la clase positiva es rara.

## 10. Procedimiento paso a paso

1. Define el problema y la decisión.
2. Explora y valida los datos.
3. Construye la etiqueta y las features.
4. Divide train/validación/test.
5. Entrena un baseline.
6. Prueba modelos simples.
7. Evalúa con la métrica adecuada.
8. Revisa errores por segmento.
9. Interpreta y documenta.
10. Monitorea en producción.

## 11. Buenas prácticas

- Empieza con un baseline.
- Documenta la etiqueta.
- Evita fuga.
- Valida temporalmente si corresponde.
- Reporta métricas e intervalos.
- Revisa el desempeño por subgrupos.
- Interpreta con cautela.
- Versiona datos y código.
- Fija semillas.
- Documenta limitaciones.

## 12. Errores frecuentes

- Usar accuracy con clases desbalanceadas.
- Optimizar una métrica que no se relaciona con la decisión.
- Validar con datos del futuro.
- Incluir la etiqueta como feature.
- No revisar errores por segmento.
- Confundir correlación con causalidad.
- Presentar un modelo como caja negra sin evaluación.
- No monitorear el deterioro.
- Ignorar el costo de los errores.
- Sobreajustar hiperparámetros al test.

## 13. Limitaciones

Los datasets sintéticos son pequeños y no representan un negocio real. Los modelos de este módulo son ejercicios metodológicos. En producción se requiere más volumen, gobierno, monitoreo y revisión legal. Un modelo no reemplaza la decisión humana en contextos de alto impacto.

## 14. Documentación

Incluye:

- Problema y decisión.
- Datos y periodo.
- Etiqueta.
- Features y disponibilidad temporal.
- División train/validación/test.
- Modelo y hiperparámetros.
- Métricas y baselines.
- Análisis por segmento.
- Limitaciones y sesgos.
- Monitoreo.

## 15. Glosario

**ML, supervisado, no supervisado, etiqueta, feature, target, train, validación, test, overfitting, underfitting, regularización, fuga de información, matriz de confusión, precisión, recall, F1, ROC-AUC, PR-AUC, MAE, RMSE, R², desbalance, SHAP, baseline, drift.**

## 16. Referencias

- scikit-learn. <https://scikit-learn.org/stable/>
- James et al. *An Introduction to Statistical Learning*. <https://www.statlearning.com/>
- Google. *Machine Learning Crash Course*. <https://developers.google.com/machine-learning/crash-course>
- Microsoft Learn. *Responsible AI*. <https://learn.microsoft.com/en-us/azure/machine-learning/concept-responsible-ai>
- SHAP. <https://shap.readthedocs.io/>
- Molnar, C. *Interpretable Machine Learning*. <https://christophm.github.io/interpretable-ml-book/>

**Consultado:** 2026-12-12.

---

**Siguiente:** [01-fundamentos-ml.md](01-fundamentos-ml.md) · **Volver:** [README](../README.md)
