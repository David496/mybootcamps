# Estadística aplicada al negocio

> En una empresa no necesitas demostrar teoremas: necesitas decidir con evidencia suficiente, comunicar incertidumbre y evitar conclusiones que cuesten dinero.

---

## 1. Del dato a la decisión

```mermaid
flowchart LR
    A[Pregunta de negocio] --> B[Datos]
    B --> C[Descriptiva]
    C --> D[Comparación / modelo]
    D --> E[Interpretación]
    E --> F[Decisión]
    F --> G[Medición del efecto]
    G --> A
```

Cada paso tiene un riesgo:

| Paso | Riesgo |
|---|---|
| Pregunta | Responder algo que nadie va a usar |
| Datos | Muestra sesgada, periodo incompleto |
| Descriptiva | Promedios que ocultan distribución |
| Comparación | Confundir asociación con causa |
| Interpretación | Exagerar magnitud o generalizar |
| Decisión | Ignorar costos y restricciones |
| Medición | No definir métrica de seguimiento |

---

## 2. Comparar periodos correctamente

### Errores comunes

- Comparar enero (31 días) con febrero (28).
- Comparar un mes completo con uno en curso.
- Ignorar estacionalidad.
- Cambiar la definición de la métrica entre periodos.
- Comparar tiendas de distinto tamaño.

### Buenas prácticas

- Usa periodos equivalentes o tasas diarias.
- Compara contra el mismo periodo del año anterior si hay estacionalidad.
- Documenta cambios de definición.
- Normaliza por tamaño cuando corresponda.
- Muestra la serie completa, no solo dos puntos.

### Ejemplo

Dos meses con ventas de S/ 1 000 000 y S/ 1 050 000. Parece un crecimiento de 5 %. Pero:

- El segundo mes tuvo una campaña con 20 % de descuento.
- El margen cayó.
- El número de transacciones creció 15 %, pero el ticket bajó.

La conclusión "crecimos" es incompleta. La pregunta correcta es "¿crecimos de forma rentable y sostenible?".

---

## 3. Descomposición de variaciones

Cuando una métrica cambia, descompón el efecto en componentes.

### Ventas = clientes × frecuencia × ticket

```text
ΔVentas ≈ ΔClientes × Frecuencia × Ticket
        + Clientes × ΔFrecuencia × Ticket
        + Clientes × Frecuencia × ΔTicket
        + interacciones
```

En la práctica, usa un análisis de contribución o una descomposición secuencial documentada.

### Ejemplo

| Componente | Periodo A | Periodo B | Variación |
|---|---:|---:|---:|
| Clientes activos | 1 000 | 1 050 | +5 % |
| Frecuencia | 3.0 | 2.8 | −6.7 % |
| Ticket | S/ 300 | S/ 310 | +3.3 % |
| Ventas | S/ 900 000 | S/ 911 400 | +1.3 % |

La venta crece poco porque la frecuencia cae. Recomendación: investigar retención, no solo adquisición.

---

## 4. Segmentación antes de promediar

Un promedio global puede esconder realidades opuestas.

### Ejemplo de Simpson

| Segmento | Campaña A | Campaña B |
|---|---:|---:|
| Nuevos | 10 % conversión (100) | 20 % conversión (10) |
| Recurrentes | 30 % conversión (10) | 40 % conversión (100) |
| Global | 12 % | 38 % |

La campaña B parece mejor globalmente, pero A es mejor en ambos segmentos. La diferencia está en la mezcla de la muestra. **Siempre segmenta cuando los grupos tengan composiciones distintas.**

---

## 5. Tendencias y estacionalidad

### Componentes de una serie

- **Tendencia:** dirección de largo plazo.
- **Estacionalidad:** patrón que se repite (semanal, mensual, anual).
- **Ciclo:** fluctuación no periódica.
- **Ruido:** variación aleatoria.

### Herramientas

- Media móvil.
- Comparación interanual.
- STL (Seasonal-Trend decomposition using LOESS).
- Modelos ARIMA/SARIMA (módulo 13).

### Cuidado

- Un crecimiento de tres meses no es tendencia.
- Diciembre suele ser atípico en retail.
- Los cambios de mix pueden parecer tendencia.
- La pandemia o una huelga pueden romper la serie.

---

## 6. Anomalías

### Detección

- z-score.
- IQR.
- Modelos de series temporales (residuo anómalo).
- Reglas de negocio (caída > 30 % vs media móvil).

### Interpretación

Una anomalía puede ser:

1. Error de datos.
2. Evento real (campaña, quiebre, competencia).
3. Cambio estructural.
4. Ruido.

No la "corrijas" sin investigar. Documenta la decisión.

---

## 7. Métricas y decisiones

### Cómo elegir una métrica

1. ¿Qué decisión cambia?
2. ¿Qué comportamiento queremos incentivar?
3. ¿Se puede manipular fácilmente?
4. ¿Se puede medir con datos disponibles?
5. ¿Tiene una definición estable?

### Métricas engañosas

- **Clics** sin conversión.
- **Usuarios registrados** sin activación.
- **Ventas** sin margen.
- **Ticket promedio** que sube porque se pierden clientes pequeños.
- **Satisfacción** medida solo con quienes responden.

### Métricas balanceadas

Acompaña cada métrica de resultado con una de calidad o guardarraíl:

| Resultado | Guardarraíl |
|---|---|
| Ventas | Margen, devoluciones |
| Nuevos clientes | Churn, CAC |
| Velocidad de entrega | Errores, costo |
| Ahorro de costos | Calidad de servicio |

---

## 8. Causalidad en datos observacionales

### Preguntas antes de afirmar una causa

- ¿Existe un mecanismo plausible?
- ¿La temporalidad es correcta? (causa antes que efecto)
- ¿Hay variables de confusión?
- ¿Hay un grupo de comparación?
- ¿El efecto es robusto a especificaciones?
- ¿Hay experimento o cuasi-experimento?

### Métodos cuasi-experimentales

- **Antes/después con grupo de control.**
- **Diferencias en diferencias.**
- **Regresión discontinua.**
- **Propensity score matching.**
- **Variables instrumentales.**

No los apliques sin entender sus supuestos. Para un analista junior, es valioso saber cuándo llamar a un especialista.

---

## 9. Comunicar incertidumbre

### Mal

> "La campaña aumentó las ventas en 12 %."

### Mejor

> "Observamos un aumento de 12 % en ventas durante la campaña (IC 95 %: 6 % a 18 %). No podemos atribuirlo por completo a la campaña porque coincidió con una promoción de la competencia y no hubo grupo de control."

### Elementos

- Estimación puntual.
- Rango o intervalo.
- Comparación.
- Supuestos.
- Limitaciones.
- Qué haría falta para estar más seguros.

---

## 10. Caso integrador: caída de margen

**Contexto:** ventas +8 %, margen −4 puntos.

**Preguntas:**

1. ¿La caída es por precio, costo o mix?
2. ¿Qué categorías contribuyen más?
3. ¿Afecta a todos los canales?
4. ¿Los descuentos explican la caída?
5. ¿Qué clientes concentran el margen?

**Análisis descriptivo:**

- Margen por mes, categoría y canal.
- Descuento promedio y distribución.
- Contribución a la variación.

**Análisis inferencial (con cautela):**

- Regresión de margen % vs descuento, controlando categoría y canal.
- Comparación de medias antes/después con intervalos.
- Revisión de outliers.

**Conclusión posible:**

> "El 60 % de la caída se asocia con mayores descuentos en dos categorías de tecnología. No hay evidencia de un aumento general de costos. La relación no es causal porque los descuentos no se asignaron aleatoriamente."

**Recomendación:**

- Probar un límite de descuento en esas categorías.
- Medir margen y volumen durante cuatro semanas.
- Definir criterio de reversión.

---

## 11. Buenas prácticas

- Empieza por la decisión.
- Describe antes de inferir.
- Segmenta antes de promediar.
- Reporta n y dispersión.
- Usa intervalos, no solo puntos.
- Distingue asociación de causalidad.
- Documenta supuestos y limitaciones.
- Define cómo medirás el efecto de la acción.
- Revisa sesgos.
- Pide revisión crítica.

---

## 12. Errores frecuentes

- Comparar periodos no comparables.
- Promediar promedios.
- Ocultar outliers.
- Elegir la métrica después de ver el resultado.
- Afirmar causalidad sin diseño.
- Ignorar el costo de la recomendación.
- Presentar un modelo complejo sin interpretación.
- No medir si la acción funcionó.
- Confundir precisión con exactitud.
- Generalizar de una muestra de conveniencia.

---

## 13. Práctica final del módulo

Con `ventas.csv`:

1. Calcula la variación mensual de ventas y margen.
2. Descompone la variación de ventas en clientes, frecuencia y ticket.
3. Segmenta por canal y categoría.
4. Compara el margen de dos canales con intervalo de confianza.
5. Ajusta una regresión simple de margen % vs descuento.
6. Escribe un informe de una página con:
   - Pregunta.
   - Método.
   - 3 hallazgos con evidencia.
   - Limitaciones.
   - Recomendación y métrica de seguimiento.

---

## 14. Referencias

- OpenIntro. *OpenIntro Statistics*.
- Kahneman, D. *Thinking, Fast and Slow*.
- Kohavi, Tang y Xu. *Trustworthy Online Controlled Experiments*.
- Hyndman y Athanasopoulos. *Forecasting: Principles and Practice*.
- NIST/SEMATECH. *e-Handbook of Statistical Methods*.

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [03-correlacion-regresion.md](03-correlacion-regresion.md) · **Siguiente módulo:** [06-limpieza-calidad-datos](../06-limpieza-calidad-datos/README.md)
