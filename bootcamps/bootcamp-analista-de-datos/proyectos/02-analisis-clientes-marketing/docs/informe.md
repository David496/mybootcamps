# Informe ejecutivo — Clientes y marketing

**Cliente:** Andes Retail Perú S.A.C. (caso simulado)
**Autor:** Analista de clientes y marketing
**Fecha:** 2026-12-12
**Datos:** sintéticos, ventas 2024-01 a 2026-11; campañas 2026
**Herramientas:** PostgreSQL, Python/pandas

---

## 1. Resumen ejecutivo

La cartera tiene **80 clientes con compra**. En los últimos 12 meses, **19 campeones** generan **S/ 3 930 410,15 (29,35 %)** de la venta y **S/ 1 307 999,82** de margen. En el otro extremo, **17 clientes en riesgo** (8 "valiosos" y 9 "en riesgo") representan **S/ 3 035 132,60 (22,67 %)** del ingreso reciente y **S/ 1 072 378,99** de margen. Si se pierden, el impacto es material.

En marketing, la inversión de **S/ 362 143,28** generó **S/ 696 259,19** de ingreso atribuido, un ROAS global de **1,92**. **Google Ads (2,35)** y **Meta Ads (2,29)** superan el promedio; **Email (0,91)** y **Eventos (1,17)** destruyen valor. La recomendación es doble: **retener a los 17 clientes en riesgo** y **reasignar presupuesto de Email/Eventos a Google/Meta**, midiendo el efecto con un piloto.

---

## 2. Contexto y preguntas

La gerencia comercial y marketing necesita priorizar el presupuesto 2027. Las preguntas son:

1. ¿Quiénes son los clientes más valiosos?
2. ¿Quiénes están en riesgo y cuánto valor representan?
3. ¿Cómo evoluciona la retención?
4. ¿Qué canales de marketing funcionan?
5. ¿Qué acciones se recomiendan?

---

## 3. Metodología

### 3.1 Datos

- 80 clientes, 6 500 líneas de venta, 24 campañas.
- Periodo de ventas: 2024-01-01 a 2026-11-30.
- Datos sintéticos, semilla `20261212`.

### 3.2 RFM

- **Recencia:** días desde la última compra hasta 2026-12-01.
- **Frecuencia:** órdenes distintas en los últimos 12 meses.
- **Monetario:** venta neta en los últimos 12 meses.
- Quintiles 1-5 y regla de segmentación documentada en el SQL.
- Ventana de 12 meses: prioriza comportamiento reciente; puede excluir clientes estacionales.

### 3.3 Churn

El dataset no contiene bajas. Se aproxima por inactividad: >60 días "en riesgo", >90 "churn probable", >120 "churn extendido". La definición debe validarse con negocio.

### 3.4 Cohortes

Cohorte = mes de primera compra. Se usa **primera compra** y no `fecha_alta` porque 41 de 80 clientes tienen `fecha_alta` posterior a su primera compra: un problema de calidad del dataset.

### 3.5 Marketing

CTR, CPL, CAC, conversión lead→cliente y ROAS calculados sobre los totales de cada canal. La atribución es la del archivo, no un experimento controlado.

---

## 4. Hallazgos

### 4.1 Segmentos RFM (últimos 12 meses)

| Segmento | Clientes | Ventas 12M (S/) | Margen 12M (S/) | Participación |
|---|---:|---:|---:|---:|
| Campeones | 19 | 3 930 410,15 | 1 307 999,82 | 29,35 % |
| Nuevos/prometedores | 17 | 2 082 576,85 | 724 161,97 | 15,55 % |
| Hibernando | 15 | 1 804 921,95 | 662 216,03 | 13,48 % |
| Necesitan atención | 8 | 1 740 195,90 | 614 346,11 | 13,00 % |
| En riesgo (valiosos) | 8 | 1 519 625,55 | 520 436,18 | 11,35 % |
| En riesgo | 9 | 1 515 507,05 | 551 942,81 | 11,32 % |
| Leales | 4 | 797 963,95 | 275 483,82 | 5,96 % |

**Lectura:**

- Los campeones son el núcleo: 23,75 % de los clientes y 29,35 % del ingreso.
- Los 17 clientes en riesgo son el **21,25 %** de la cartera y el **22,67 %** del ingreso. Es la prioridad de retención.
- Los "nuevos/prometedores" tienen buen valor y recencia; conviene desarrollar su frecuencia.
- "Hibernando" y "necesitan atención" suman 23 clientes con S/ 3,54 M; hay espacio para reactivación selectiva.

### 4.2 Valor en riesgo

| Indicador | Valor |
|---|---:|
| Clientes en riesgo | 17 |
| Ventas 12M en riesgo | S/ 3 035 132,60 |
| Margen 12M en riesgo | S/ 1 072 378,99 |
| Participación del ingreso 12M | 22,67 % |

No todos se perderán. Un plan de retención con contacto personalizado, revisión de precio y oferta de servicios puede proteger una parte. El costo del plan debe compararse con el margen en juego.

### 4.3 Inactividad

Con corte al 2026-11-30:

- **1 cliente** supera 90 días sin compra (1,25 %).
- **11 clientes** superan 60 días (13,75 %).
- La mayoría compra con frecuencia mensual o bimensual.

**Cuidado:** un churn del 1,25 % sería engañosamente bajo. El dataset no simula abandono real; los clientes siguen comprando hasta el final. Por eso se usa RFM y no se declara una tasa de churn definitiva.

### 4.4 Cohortes

- 80 clientes, todos con primera compra entre enero y abril de 2024.
- Solo hay **4 cohortes mensuales**, con tamaños pequeños.
- La retención en el mes 1 es **75 %**; en el mes 2, **66,2 %**; en el mes 6, **70 %**; en el mes 12, **75 %**.
- No se observa una tendencia decreciente clara: el patrón es ruido de una muestra pequeña y de compras aleatorias.

**Conclusión:** la curva de retención es descriptiva, no concluyente. Para un análisis de cohortes serio se necesitan más periodos de adquisición y datos reales.

### 4.5 Marketing por canal

| Canal | Campañas | Costo (S/) | Ingreso (S/) | CTR | CPL (S/) | CAC (S/) | ROAS |
|---|---:|---:|---:|---:|---:|---:|---:|
| Google Ads | 8 | 129 028,91 | 303 583,26 | 2,99 % | 47,88 | 204,48 | **2,35** |
| Meta Ads | 6 | 97 070,93 | 222 542,78 | 2,07 % | 62,79 | 272,67 | **2,29** |
| LinkedIn | 3 | 32 010,68 | 59 832,26 | 2,03 % | 41,63 | 307,80 | 1,87 |
| Eventos | 5 | 58 554,06 | 68 758,22 | 2,09 % | 85,86 | 483,92 | 1,17 |
| Email | 2 | 45 478,70 | 41 542,67 | 2,46 % | 132,59 | 659,11 | **0,91** |

**Total:** costo S/ 362 143,28; ingreso S/ 696 259,19; ROAS 1,92; CTR 2,35 %; conversión lead→cliente 21,23 %; CPL S/ 60,01; CAC S/ 282,70.

**Lectura:**

- Google Ads combina volumen y eficiencia: 631 conversiones, el 49,3 % del total.
- Meta Ads es el segundo mejor canal y el de mayor alcance.
- LinkedIn tiene CPL bajo pero CAC alto: los leads no convierten igual.
- Eventos y Email tienen ROAS menor a 1,2. No necesariamente hay que eliminarlos (pueden tener valor de marca o relación), pero deben justificarse con objetivos distintos al ROAS.
- El ROAS global de 1,92 es positivo, pero deja poco margen para costos operativos y de atención.

### 4.6 Campañas por segmento

| Segmento | Leads | Conversiones | Costo (S/) | Ingreso (S/) | ROAS |
|---|---:|---:|---:|---:|---:|
| Pyme | 3 420 | 685 | 133 518,79 | 301 118,07 | 2,26 |
| Corporativo | 1 181 | 265 | 78 065,20 | 183 471,28 | 2,35 |
| Retail | 1 434 | 331 | 150 559,29 | 211 669,84 | 1,41 |

Pyme aporta volumen; Corporativo, eficiencia. Retail es el segmento menos eficiente y el más caro; conviene revisar su propuesta de valor y la calidad del lead.

---

## 5. Implicaciones

1. **Retención antes que adquisición.** El valor en riesgo (S/ 3,04 M) es mayor que el ingreso atribuido de todas las campañas (S/ 0,70 M). Proteger la cartera actual es más barato que adquirir.
2. **No todos los clientes merecen el mismo esfuerzo.** Campeones requieren fidelización; en riesgo, contacto y oferta; hibernando, reactivación selectiva.
3. **El gasto en marketing no es uniformemente eficiente.** Google y Meta justifican más presupuesto; Email y Eventos deben demostrar su rol.
4. **La atribución es débil.** Sin experimentos ni control, el ROAS es una estimación.
5. **La calidad de datos limita las cohortes.** Corregir `fecha_alta` es requisito para un análisis de adquisición confiable.

---

## 6. Recomendaciones

| # | Acción | Responsable | Indicador | Meta | Plazo |
|---|---|---|---|---|---|
| 1 | Contacto personalizado a los 17 clientes en riesgo | KAM / Comercial | Retención de cartera en riesgo | ≥ 60 % | 60 días |
| 2 | Oferta de reactivación para hibernando con historial | Marketing | Tasa de reactivación | ≥ 20 % | 90 días |
| 3 | Reasignar 20-30 % del presupuesto de Email/Eventos a Google/Meta | Marketing | ROAS global | ≥ 2,2 | 90 días |
| 4 | Programa de fidelización para campeones | Comercial | Frecuencia y margen | +5 % | 2 trimestres |
| 5 | Revisar la calidad del lead de Retail | Marketing | CAC Retail | ≤ S/ 400 | 60 días |
| 6 | Corregir `fecha_alta` y definir cohorte oficial | Datos | Consistencia | 100 % | 30 días |
| 7 | Diseñar un piloto de atribución (test/control) | Marketing / Datos | Incrementalidad | Medible | 1 trimestre |

### Cómo medir

- Retención de los clientes en riesgo a 60/90 días.
- ROAS por canal y por segmento.
- CAC y CPL.
- Frecuencia y margen de campeones.
- Tasa de reactivación de hibernando.

---

## 7. Limitaciones

- Datos **sintéticos**; no representan clientes ni campañas reales.
- No hay bajas, cancelaciones, encuestas de satisfacción ni motivos de churn.
- La ventana RFM de 12 meses puede excluir clientes estacionales.
- Solo 4 cohortes mensuales y tamaños pequeños; la retención no es concluyente.
- La atribución de campañas es declarada, no experimental.
- No se incluyen costos de atención, descuentos de retención ni valor de vida completo.
- El ROAS no descuenta costos operativos ni margen; un ROAS de 1,92 no equivale a rentabilidad.

---

## 8. Próximos pasos

1. Validar segmentos y definición de churn con negocio.
2. Corregir la fecha de alta y reconstruir cohortes.
3. Ejecutar el plan de retención y medir a 60/90 días.
4. Hacer un piloto de reasignación de presupuesto.
5. Integrar el tablero de clientes con el modelo del proyecto 06.

---

## 9. Anexos

- `sql/analisis_clientes_marketing.sql`.
- `python/rfm_cohortes_campanias.py`.
- `output/rfm.csv`, `output/cohortes.csv`, `output/campanias_por_canal.csv`.
- `DATASETS.md`.

**Descargo:** datos simulados con fines educativos. No presentar como análisis real.
