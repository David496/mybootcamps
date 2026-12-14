# Módulo 10 — Business Analytics y KPIs

> Un analista de negocio no solo calcula métricas: elige las correctas, las conecta con decisiones y evita que la organización optimice lo que no importa.

---

## 1. Introducción

Business Analytics aplica métodos analíticos a problemas de negocio: rentabilidad, clientes, precios, demanda, retención, campañas y operaciones. Mientras BI responde "qué pasó", Business Analytics busca "por qué", "qué pasará" y "qué deberíamos hacer".

Este módulo conecta la estadística del módulo 05 con las decisiones comerciales. Se enfoca en KPIs, unit economics, análisis de clientes (RFM, cohortes, churn, CLV), funnels y experimentación básica.

## 2. Objetivos de aprendizaje

1. Diseñar un sistema de KPIs coherente con los objetivos.
2. Distinguir métricas de resultado, impulsores y guardarraíles.
3. Calcular y comunicar unit economics.
4. Segmentar clientes con RFM y valor.
5. Analizar cohortes de retención.
6. Definir y medir churn correctamente.
7. Calcular CLV y CAC con supuestos explícitos.
8. Analizar funnels de marketing y ventas.
9. Evaluar campañas con ROAS, CAC y margen.
10. Evitar métricas vanidad y efectos perversos.
11. Conectar análisis con decisiones y seguimiento.
12. Documentar definiciones y limitaciones.

## 3. Importancia profesional

En una entrevista pueden pedirte:

- "¿Qué KPI usarías para medir la salud de este negocio?"
- "El ticket promedio subió, ¿es bueno?"
- "¿Cómo defines churn?"
- "¿Qué es CLV y cómo lo calcularías con estos datos?"
- "¿Cómo sabes si una campaña funcionó?"
- "¿Qué métrica NO usarías y por qué?"

La diferencia entre un junior y un analista valioso está en el criterio para elegir y cuestionar métricas.

## 4. Conocimientos previos

- Módulo 01: KPIs y proceso analítico.
- Módulo 04: SQL.
- Módulo 05: estadística.
- Módulo 06: calidad.
- Módulo 09: visualización.

## 5. Mapa del módulo

| Archivo | Contenido |
|---|---|
| [01-metricas-negocio.md](01-metricas-negocio.md) | Sistema de KPIs, unit economics, métricas por área |
| [02-analisis-clientes-rfm-clv.md](02-analisis-clientes-rfm-clv.md) | RFM, segmentación, CLV, CAC |
| [03-cohortes-churn-funnel.md](03-cohortes-churn-funnel.md) | Retención, churn, cohortes, funnel, campañas |

## 6. Desarrollo conceptual

### 6.1 De la estrategia al KPI

```mermaid
flowchart LR
    A[Objetivo] --> B[Palanca]
    B --> C[Métrica]
    C --> D[Meta]
    D --> E[Acción]
    E --> F[Medición]
```

Ejemplo:

- Objetivo: crecer de forma rentable.
- Palanca: retención de clientes de alto valor.
- Métrica: retención a 90 días del segmento A.
- Meta: +5 puntos.
- Acción: programa de éxito del cliente.
- Medición: cohortes antes/después.

### 6.2 Tipos de métricas

- **Resultado:** ventas, margen, churn.
- **Impulsor:** tráfico, conversión, frecuencia.
- **Guardarraíl:** devoluciones, satisfacción, costo.
- **Diagnóstico:** mix, descuento, tiempo de entrega.

### 6.3 Unit economics

| Métrica | Fórmula | Interpretación |
|---|---|---|
| Ticket | ventas / pedidos | Valor medio por compra |
| Frecuencia | pedidos / clientes | Veces que compra un cliente |
| CLV | ticket × frecuencia × años × margen | Valor de un cliente |
| CAC | inversión / nuevos clientes | Costo de adquirir |
| Ratio CLV/CAC | CLV / CAC | Sostenibilidad |
| Payback | CAC / margen mensual | Meses para recuperar |

Los supuestos deben declararse. Un CLV con supuestos optimistas puede justificar cualquier inversión.

### 6.4 Análisis de clientes

- **RFM:** recencia, frecuencia, monetario.
- **Cohortes:** grupos por fecha de alta o primera compra.
- **Churn:** clientes que dejan de comprar según una ventana.
- **CLV:** valor futuro esperado.
- **Segmentación:** por valor, comportamiento, industria.

### 6.5 Funnel

```text
Impresiones → Clics → Leads → Oportunidades → Conversiones → Recompra
```

Cada etapa tiene una tasa. La etapa con mayor caída no siempre es la prioridad: depende del volumen y del costo.

### 6.6 Métricas vanidad

- Seguidores.
- Visitas sin conversión.
- Usuarios registrados sin activación.
- Ventas sin margen.
- Crecimiento sin retención.

### 6.7 Efectos perversos

Una métrica mal diseñada incentiva comportamientos indeseados:

- Optimizar ticket puede expulsar clientes pequeños.
- Optimizar tiempo de atención puede reducir calidad.
- Optimizar ventas puede aumentar devoluciones.
- Optimizar clics puede atraer tráfico no calificado.

Acompaña siempre con guardarraíles.

### 6.8 Comunicación

Un KPI debe tener:

- Nombre.
- Definición.
- Fórmula.
- Fuente.
- Grano.
- Meta.
- Dueño.
- Acción.
- Limitaciones.

Usa la [plantilla de definición de KPI](../plantillas/definicion-kpi.md).

## 7. Funcionamiento interno: el sistema de métricas

Un KPI no vive solo. Se conecta con:

- Objetivos estratégicos.
- Procesos operativos.
- Datos disponibles.
- Incentivos del equipo.
- Decisiones periódicas.

Si un KPI no cambia ninguna decisión, es un adorno. Si cambia una decisión pero incentiva un comportamiento dañino, es peligroso.

## 8. Herramientas

- SQL para cálculo y cohortes.
- Python para RFM, CLV y segmentación.
- Power BI/Excel para seguimiento.
- Plantillas de definición.
- Experimentos A/B cuando sea posible.

## 9. Caso empresarial: crecimiento rentable

Comercial Andina crece en ventas, pero el margen cae. La gerencia pide un diagnóstico y un sistema de métricas.

**Preguntas:**

1. ¿Qué clientes generan valor y cuáles destruyen margen?
2. ¿La retención mejora o empeora?
3. ¿Qué canales adquieren clientes rentables?
4. ¿Las campañas tienen CAC y ROAS sostenibles?
5. ¿Qué métricas deben ir al tablero gerencial?

**Entregables:**

- Definiciones de 12 KPIs.
- Análisis RFM.
- Cohortes de retención.
- Churn con ventana definida.
- Funnel de marketing.
- Recomendaciones y guardarraíles.

## 10. Procedimiento paso a paso

1. Define objetivos y decisiones.
2. Elige métricas y guardarraíles.
3. Documenta fórmulas y fuentes.
4. Calcula líneas base.
5. Segmenta clientes.
6. Analiza cohortes y churn.
7. Evalúa campañas.
8. Identifica hallazgos.
9. Propón acciones.
10. Define seguimiento.

## 11. Buenas prácticas

- Menos KPIs, mejor elegidos.
- Define antes de calcular.
- Segmenta antes de promediar.
- Incluye margen, no solo ventas.
- Mide retención, no solo adquisición.
- Declara supuestos de CLV.
- Usa guardarraíles.
- Revisa efectos perversos.
- Documenta definiciones.
- Revisa periódicamente.

## 12. Errores frecuentes

- Medir todo.
- Cambiar definiciones sin versionar.
- Usar ventas como único indicador de salud.
- Ignorar el costo de adquisición.
- Calcular churn sin ventana.
- Comparar cohortes de distinto tamaño sin normalizar.
- Presentar CLV como certeza.
- Optimizar una métrica a costa de otra.
- No medir el efecto de las acciones.

## 13. Limitaciones

Los datos sintéticos permiten practicar la metodología, pero no representan un negocio real. Los resultados no deben presentarse como hallazgos reales. Además, no hay datos de competencia, satisfacción ni costos completos.

## 14. Documentación

Incluye:

- Objetivos.
- KPIs y fórmulas.
- Segmentos.
- Periodo.
- Supuestos.
- Resultados.
- Limitaciones.
- Recomendaciones.
- Seguimiento.

## 15. Glosario

**KPI, métrica, guardarraíl, unit economics, ticket, frecuencia, CLV, CAC, payback, RFM, cohorte, churn, retención, funnel, conversión, ROAS, margen, segmentación, valor del cliente.**

## 16. Referencias

- Kaplan y Norton. *The Balanced Scorecard*.
- Croll y Yoskovitz. *Lean Analytics*.
- Kaushik, A. *Web Analytics 2.0*.
- Kohavi, Tang y Xu. *Trustworthy Online Controlled Experiments*.
- Microsoft Learn. *Power BI guidance*. <https://learn.microsoft.com/en-us/power-bi/guidance/>

**Consultado:** 2026-12-12.

---

**Siguiente:** [01-metricas-negocio.md](01-metricas-negocio.md) · **Volver:** [README](../README.md)
