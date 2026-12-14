# Ética, sesgos y uso responsable de datos

> Un análisis puede ser técnicamente correcto y éticamente incorrecto. La diferencia está en preguntarse a quién afecta, qué se oculta y quién puede salir perjudicado.

---

## 1. Ética aplicada al análisis

No es un capítulo decorativo. Aparece en decisiones concretas:

- Qué datos recolectar.
- Qué variables usar.
- Qué conclusiones afirmar.
- Qué gráficos mostrar.
- A quién beneficiar.
- Cómo comunicar incertidumbre.

### Preguntas guía

1. ¿Quién toma la decisión con este análisis?
2. ¿A quién afecta positiva y negativamente?
3. ¿Hay grupos que podrían ser perjudicados?
4. ¿Los datos representan a todos?
5. ¿La conclusión es proporcional a la evidencia?
6. ¿Estoy ocultando algo?
7. ¿Puedo defender esto públicamente?

---

## 2. Sesgos en datos

| Sesgo | Descripción | Ejemplo |
|---|---|---|
| Selección | La muestra no representa | Encuesta solo a clientes activos |
| Supervivencia | Solo se ven los que quedaron | Analizar éxito de empresas que sobrevivieron |
| Histórico | Datos reflejan discriminación pasada | Contratación sesgada |
| Medición | La variable mide distinto según grupo | Ingresos informales subreportados |
| Cobertura | Faltan segmentos | Sin datos de zonas rurales |
| No respuesta | Los que no responden difieren | Satisfacción solo de clientes felices |

### Mitigación

- Documentar la población.
- Comparar con fuentes externas.
- Revisar faltantes por grupo.
- Usar ponderación cuando corresponda.
- Declarar limitaciones.

---

## 3. Sesgos en análisis y comunicación

### Cherry picking

Elegir el periodo o el segmento que muestra el resultado deseado.

**Antídoto:** definir el análisis antes de ver los datos y reportar todos los periodos relevantes.

### Eje truncado

Un gráfico de barras que empieza en 90 en lugar de 0 exagera diferencias.

**Antídoto:** ejes desde cero para magnitudes; si se trunca, justificarlo.

### Correlación como causalidad

**Antídoto:** lenguaje cuidadoso y diseño causal cuando se necesite.

### Promedio engañoso

Un promedio oculta distribuciones bimodales.

**Antídoto:** mostrar distribución y segmentos.

### Métrica vanidad

Un número que crece pero no refleja valor.

**Antídoto:** combinar con margen, retención y calidad.

### Falacia de Simpson

La relación se invierte al segmentar.

**Antídoto:** analizar por subgrupos relevantes.

---

## 4. Equidad y discriminación

### Variables sensibles

- Género.
- Edad.
- Origen étnico.
- Discapacidad.
- Religión.
- Estado civil.
- Ubicación.

### Proxies

Variables que correlacionan con las sensibles:

- Código postal como proxy de etnia o nivel socioeconómico.
- Universidad como proxy de clase.
- Historial de compras como proxy de género.

### Riesgos

- Un modelo de crédito que excluye a un grupo.
- Un modelo de contratación que perpetúa sesgos.
- Un precio personalizado que perjudica a vulnerables.

### Evaluación

- Métricas por subgrupo.
- Auditoría de variables.
- Revisión humana.
- Mecanismo de apelación.

---

## 5. Transparencia

### Qué comunicar

- Fuente de datos.
- Periodo.
- Método.
- Supuestos.
- Limitaciones.
- Incertidumbre.
- Conflictos de interés.

### Qué no hacer

- Presentar datos sintéticos como reales.
- Ocultar que un resultado es preliminar.
- Exagerar precisión.
- Usar visualizaciones manipuladoras.
- Cambiar la definición de una métrica sin avisar.

---

## 6. Privacidad y dignidad

- No usar datos de personas sin base legal.
- No reidentificar a alguien.
- No exponer grupos pequeños.
- No usar datos de salud para fines comerciales sin consentimiento.
- No compartir capturas con información personal.
- Respetar el contexto de la recolección.

### Ejemplo

Un reporte muestra "promedio salarial por área". Si un área tiene dos personas, el promedio puede revelar el salario individual. En ese caso, agrupa o suprime.

---

## 7. IA y responsabilidad

- La IA puede amplificar sesgos.
- Los resultados deben verificarse.
- No delegues decisiones de alto impacto sin revisión.
- Documenta el uso de IA.
- Protege los datos que envías a herramientas externas.
- Revisa términos y condiciones.

Un analista es responsable de lo que entrega, aunque haya usado IA.

---

## 8. Caso: scoring de clientes

**Situación:** se quiere priorizar llamadas según probabilidad de compra.

**Riesgos:**

- Excluir clientes pequeños que podrían crecer.
- Penalizar zonas con menos datos.
- Crear profecías autocumplidas.
- Reducir diversidad de la base.

**Mitigaciones:**

- Reservar un grupo de control.
- Medir resultados por segmento.
- Revisar variables.
- Documentar criterios.
- Permitir revisión humana.

---

## 9. Código de conducta del analista

1. Di la verdad con la evidencia disponible.
2. No inventes datos ni resultados.
3. Declara limitaciones.
4. Protege la privacidad.
5. No discrimines.
6. Documenta para que otros reproduzcan.
7. Escala dudas éticas.
8. Corrige errores promptly.
9. No uses el análisis para manipular.
10. Respeta a las personas detrás de los datos.

---

## 10. Ejercicio

1. Analiza un reporte propio y busca tres posibles sesgos.
2. Revisa si algún gráfico exagera diferencias.
3. Identifica un promedio que oculta distribución.
4. Propón una forma de comunicar incertidumbre.
5. Diseña una revisión de equidad para un modelo.
6. Escribe un párrafo de limitaciones.
7. Pide a alguien que cuestione tus conclusiones.

---

## 11. Referencias

- NIST. *AI Risk Management Framework*. <https://www.nist.gov/itl/ai-risk-management-framework>
- Microsoft Learn. *Responsible AI*. <https://learn.microsoft.com/en-us/azure/machine-learning/concept-responsible-ai>
- Google. *Responsible AI practices*. <https://ai.google/responsibility/responsible-ai-practices/>
- O'Neil, C. *Weapons of Math Destruction*.
- Cairo, A. *How Charts Lie*.
- Autoridad Nacional de Protección de Datos Personales. <https://www.gob.pe/anpd>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [02-seguridad-gobernanza.md](02-seguridad-gobernanza.md) · **Siguiente módulo:** [19-ia-para-analistas](../19-ia-para-analistas/README.md)
