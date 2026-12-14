# Guion de presentación — Caso final Andes Retail

**Objetivo:** explicar el diagnóstico y las recomendaciones en 10 minutos, con versiones de 5 y 15 minutos.
**Público primario:** gerencia comercial y financiera.
**Público secundario:** entrevistador técnico.
**Autor:** Analista de datos / BI · **Fecha:** 2026-12-12.

---

## 1. Regla de oro

Cada diapositiva responde una pregunta. Si no responde una pregunta, se elimina.

La narrativa es:

```text
Contexto → pregunta → evidencia → interpretación → decisión → límite
```

No empieces con "hice un dashboard". Empieza con la decisión que habilita.

---

## 2. Versión de 5 minutos (5 diapositivas)

### Diapositiva 1 — Portada y tesis (30 s)

**Título:** *Vender menos no es perder margen: el caso Andes Retail 2026*

**Guion:**

> "Andes Retail vende un 4,92 % menos que el año pasado, pero su margen porcentual sigue en 34,67 %. La pregunta no es si el margen aguanta, sino dónde se está perdiendo el volumen y qué valor está en riesgo. Mi conclusión: el problema es de mix y retención, no de precio unitario."

### Diapositiva 2 — Qué pasó (60 s)

**Visual:** línea de ventas mensual + tarjetas de ventas, margen y órdenes.

**Datos:**

- Ventas acumuladas: S/ 40 550 916,45.
- Margen: S/ 14 007 125,30 (34,54 %).
- YTD 2026 vs. 2025: ventas -4,92 %, margen -5,12 %, órdenes -2,47 %.
- Ticket: -2,52 %.

**Guion:**

> "La caída es real y es de volumen: menos órdenes, menos unidades y ticket más bajo. El margen porcentual cae apenas 0,07 puntos. No estamos regalando margen; estamos vendiendo menos."

### Diapositiva 3 — Por qué (90 s)

**Visual:** barras por categoría con variación y margen.

**Datos:**

- Servicios: -9,66 %, margen 45,29 %.
- Mobiliario: -5,55 %, margen 38,96 %.
- Tecnología: -1,94 %, margen 26,38 %; 43,56 % del ingreso.
- Insumos: -0,85 %, margen 23,65 %.

**Guion:**

> "Las tres categorías principales cayeron. Lo peligroso es que Servicios y Mobiliario, las de mayor margen, cayeron más que Tecnología. El mix se movió hacia la categoría de menor margen. Cada S/ 100 000 que se muevan de Tecnología a Servicios mejoran el margen en unos S/ 18 900."

### Diapositiva 4 — Riesgo y dinero (90 s)

**Visual:** tabla de clientes en riesgo + ROAS por canal.

**Datos:**

- 17 clientes en riesgo: S/ 3 035 132,60 (22,67 % del ingreso 12M).
- ROAS global 1,92; Google 2,35; Meta 2,29; LinkedIn 1,87; Eventos 1,17; Email 0,91.
- Presupuesto: ejecución 94,06 %; S/ 1,91 M por debajo.
- Inventario: 12 de 20 productos con balance negativo; no hay stock inicial.

**Guion:**

> "El valor en riesgo es mayor que todo el ingreso atribuido de marketing. Retener es más barato que adquirir. En marketing, Google y Meta funcionan; Email y Eventos no justifican su ROAS. En finanzas hay subejecución, pero el gasto no está calibrado: no puedo concluir pérdida. En inventario faltan datos, no sobra análisis."

### Diapositiva 5 — Decisión (60 s)

**Visual:** plan de 90 días en tres columnas.

**Datos:**

1. Retener a los 17 clientes en riesgo (60 días).
2. Reasignar 30 % de Email/Eventos a Google/Meta (90 días).
3. Mejorar mix con Servicios/Mobiliario (2 trimestres).
4. Auditar gasto (30 días).
5. Cargar stock inicial (45 días).
6. Publicar tablero BI con RLS (30 días).

**Cierre:**

> "No propongo recortar a ciegas. Propongo retener, reasignar y corregir datos. En 90 días medimos retención, ROAS, margen y calidad. Si el piloto funciona, escalamos; si no, aprendemos con evidencia."

---

## 3. Versión de 10 minutos (10 diapositivas)

### 1. Portada (30 s)

- Título, nombre, rol, fecha.
- Tesis en una frase.
- Aviso: datos sintéticos.

### 2. Contexto (45 s)

- Cuatro áreas, cuatro versiones de la verdad.
- Pregunta de gerencia.
- Qué se decidirá con este análisis.

### 3. Datos y método (45 s)

- 6 500 ventas, 80 clientes, 700 gastos, 700 presupuestos, 1 800 movimientos.
- Reconciliación y 12 controles.
- Comparación ene-nov para no mezclar años incompletos.

### 4. Ventas y margen (60 s)

- Serie anual y YTD.
- Cifras clave.
- Mensaje: caída de volumen, margen estable.

### 5. Mix por categoría (75 s)

- Tabla de variación y margen.
- Mensaje: Servicios y Mobiliario cayeron más; mix hacia Tecnología.
- Regla de S/ 100 000.

### 6. Clientes en riesgo (75 s)

- 17 clientes, S/ 3,04 M, 22,67 %.
- Top 20 = 30,44 %.
- Churn: 1 cliente >90 días; no concluyente.
- Mensaje: retención prioritaria.

### 7. Marketing y presupuesto (75 s)

- ROAS por canal.
- Ejecución 94,06 %.
- Advertencia de calibración del gasto.
- Mensaje: reasignar con piloto, no recortar por pánico.

### 8. Operaciones y calidad (60 s)

- 1 800 movimientos; 12/20 negativos; 303 servicios.
- ABC: 10 productos = 79,88 %.
- 0 incidencias estructurales.
- Mensaje: el problema es de datos, no de análisis.

### 9. Plan de 90 días (90 s)

- Seis iniciativas.
- Impacto, esfuerzo, responsable, KPI.
- Tres horizontes: 30, 60, 90 días.

### 10. Límites y cierre (45 s)

- No concluir pérdida, quiebre, causalidad ni churn real.
- Frase de cierre.
- Pedido concreto: aprobar piloto y plan de datos.

---

## 4. Versión de 15 minutos (12 diapositivas + anexos)

Agrega:

### 11. Puente YTD por categoría (60 s)

| Categoría | 2025 | 2026 | Variación |
|---|---:|---:|---:|
| Tecnología | 5 504 322,65 | 5 397 314,45 | -1,94 % |
| Mobiliario | 4 297 925,40 | 4 059 503,30 | -5,55 % |
| Servicios | 3 053 175,90 | 2 758 386,25 | -9,66 % |
| Insumos | 177 323,40 | 175 820,05 | -0,85 % |

**Guion:** "El puente muestra que no hay una sola causa. La caída es transversal, pero el peso relativo de las categorías de alto margen empeora el resultado."

### 12. Escenario de reasignación (60 s)

- 30 % de Email + Eventos = S/ 31 209,83.
- ROAS actual combinado de Email/Eventos ≈ 1,06.
- ROAS histórico Google/Meta ≈ 2,33.
- Ingreso atribuido actual ≈ S/ 33 000; potencial ≈ S/ 72 600.
- **Cuidado:** no es causal; es un piloto.

### Anexos

- A. Modelo estrella y RLS.
- B. Medidas DAX.
- C. Calidad y limitaciones.
- D. Plan de medición.

---

## 5. Preguntas difíciles y respuestas cortas

### "¿Por qué no recomiendas bajar precios?"

Porque el margen porcentual está estable y el ticket ya cayó 2,52 %. Bajar precios profundizaría la caída de margen sin garantizar volumen. La evidencia apunta a mix y retención.

### "¿Cómo sabes que los 17 clientes están en riesgo?"

Por RFM de 12 meses: recencia baja y frecuencia media/alta. Es una definición analítica, no una baja confirmada. El dataset no tiene cancelaciones.

### "¿Por qué el resultado operativo es negativo?"

Porque el gasto sintético no está calibrado con el margen. Es una limitación del dataset, no una conclusión de negocio. Por eso no recomiendo recortes basados en ese número.

### "¿Qué harías con más tiempo?"

Tres cosas: validar la atribución con un test/control, cargar stock inicial y reconstruir cohortes con datos reales. También probaría un modelo de propensión a la fuga.

### "¿Qué fue lo más difícil?"

Separar los problemas de negocio de los problemas de datos. La tentación era presentar el resultado operativo negativo como hallazgo; documenté que era un artefacto de calibración del dataset.

### "¿Qué cambiarías de tu análisis?"

El supuesto de retención del 50 % es optimista. Lo cambiaría por un piloto con grupo de control y una medición a 60/90 días.

---

## 6. Reglas de comunicación

- Una idea por diapositiva.
- Título con conclusión, no con nombre de campo.
- Máximo 3 cifras por visual.
- Di "no lo sé" cuando el dato no permite concluir.
- Distingue siempre **dato**, **interpretación** y **recomendación**.
- Cierra con una decisión, no con "gracias".

---

## 7. Ensayo

1. Graba la versión de 5 minutos y cronométrala.
2. Pide a alguien no técnico que repita tu conclusión.
3. Si no puede, simplifica.
4. Ensaya las preguntas difíciles en voz alta.
5. Prepara una diapositiva de respaldo para cada límite.

---

**Volver:** [README del proyecto](../README.md) · **Informe:** [informe-final.md](informe-final.md) · **Defensa:** [defensa-entrevista.md](defensa-entrevista.md)
