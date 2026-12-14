# Informe final — Caso integrado Andes Retail

**Cliente:** Andes Retail Perú S.A.C. (caso simulado)
**Autor:** Analista de datos / BI
**Fecha:** 2026-12-12
**Datos:** sintéticos, semilla `20261212`; ventas 2024-01 a 2026-11; finanzas y marketing 2024-2026; inventario 2025-2026
**Herramientas:** PostgreSQL, Python/pandas, Power BI, DAX

---

## 1. Resumen ejecutivo

Andes Retail acumula **S/ 40 550 916,45** de venta neta y **S/ 14 007 125,30** de margen bruto (**34,54 %**). En la comparación enero-noviembre, las ventas caen **4,92 %** y el margen **5,12 %**, pero el margen porcentual se mantiene en **34,67 %** (vs. 34,74 % en 2025). No es una crisis de rentabilidad unitaria: es una **pérdida de volumen con un mix que se desplazó hacia la categoría de menor margen**.

Tres hallazgos ordenan la agenda:

1. **Categorías:** las tres principales cayeron. Servicios **-9,66 %**, Mobiliario **-5,55 %** y Tecnología **-1,94 %**. Como Servicios y Mobiliario tienen márgenes de **45,29 %** y **38,96 %**, su caída relativa deteriora el mix. Tecnología concentra **43,56 %** del ingreso YTD con solo **26,38 %** de margen.
2. **Clientes:** **17 clientes en riesgo** representan **S/ 3 035 132,60 (22,67 %)** del ingreso de los últimos 12 meses. Retenerlos es la palanca de corto plazo más concreta.
3. **Datos:** la calidad estructural es buena (**0 incidencias**), pero hay tres limitaciones que impiden conclusiones: el gasto sintético no está calibrado con el margen, no existe stock inicial y la atribución de campañas es declarada.

**Recomendación:** ejecutar un plan de 90 días con seis iniciativas: retención priorizada, reasignación de marketing de bajo ROAS, mejora de mix, auditoría de gasto, saneamiento de inventario y publicación del tablero BI con RLS. El objetivo no es "hacer más gráficos": es **decidir con una sola cifra y con límites explícitos**.

---

## 2. Contexto

Andes Retail vende a clientes corporativos, pymes y retail en seis departamentos. La gerencia ve señales contradictorias:

- El ingreso de 2026 está por debajo de 2025.
- El margen porcentual "no se ha movido".
- Comercial pide descuentos para recuperar volumen.
- Marketing defiende su presupuesto.
- Finanzas muestra subejecución.
- Operaciones reporta faltantes.

Cada área mide distinto. El caso pide un diagnóstico integrado y un plan accionable, no una colección de dashboards.

### Preguntas

1. ¿Qué pasó con ventas y margen?
2. ¿La caída es precio, volumen o mix?
3. ¿Qué clientes y categorías sostienen el negocio?
4. ¿Qué valor está en riesgo?
5. ¿Qué canales de marketing funcionan?
6. ¿La ejecución presupuestal es sana?
7. ¿Qué se puede afirmar sobre inventario?
8. ¿Qué hacer en los próximos 90 días?

---

## 3. Método

### 3.1 Fuentes y controles

| Fuente | Filas | Uso |
|---|---:|---|
| Ventas | 6 500 | Ingreso, margen, unidades, órdenes |
| Clientes | 80 | Segmento, geografía, antigüedad |
| Productos | 24 | Categoría, costo, tipo |
| Gastos | 700 | Gasto real por área y cuenta |
| Presupuesto | 700 | Presupuesto por área y cuenta |
| Campañas | 24 | Costo, leads, conversiones, ingreso atribuido |
| Inventario | 1 800 | Entradas, salidas, ajustes |

**Reconciliación:** venta neta `S/ 40 550 916,45` y margen `S/ 14 007 125,30`, con tolerancia de S/ 0,05. Los 12 controles del modelo BI están en OK.

### 3.2 Enfoque

1. **Perfilado y calidad:** duplicados, claves huérfanas, rangos, fechas y totales.
2. **Análisis comercial:** anual, YTD comparable, categoría, canal, geografía, cliente y vendedor.
3. **Clientes:** RFM de 12 meses, riesgo por recencia y frecuencia, cohortes con limitaciones.
4. **Marketing:** CTR, CPL, CAC, conversión y ROAS por canal.
5. **Finanzas:** P&L simplificado, presupuesto vs. real, desviación y ejecución.
6. **Operaciones:** flujo, ABC, punto de reorden y alertas de datos.
7. **Síntesis:** priorización por impacto, esfuerzo y evidencia.
8. **Comunicación:** resumen ejecutivo, presentación y defensa.

### 3.3 Decisiones metodológicas

- Se compara **enero-noviembre 2025 vs. enero-noviembre 2026** para no mezclar un año completo con uno incompleto.
- El margen es **bruto**; no incluye opex, depreciación ni impuestos.
- El análisis de clientes usa la **primera compra** para cohortes, no `fecha_alta`, porque 41 de 80 clientes tienen alta posterior a su primera compra.
- El churn se aproxima por inactividad; el dataset no contiene bajas.
- El inventario se analiza como **flujo**, no como stock.
- La atribución de campañas es la del archivo, no un experimento.

---

## 4. Hallazgos

### 4.1 Ventas y margen

| Año | Ventas (S/) | Margen (S/) | Margen % | Órdenes |
|---|---:|---:|---:|---:|
| 2024 | 14 125 004,80 | 4 821 862,93 | 34,14 % | 1 235 |
| 2025 | 14 034 887,60 | 4 888 819,74 | 34,83 % | 1 042 |
| 2026 (ene-nov) | 12 391 024,05 | 4 296 442,63 | 34,67 % | 1 027 |
| **Total** | **40 550 916,45** | **14 007 125,30** | **34,54 %** | **3 304** |

**Comparación comparable ene-nov:**

| Indicador | 2025 | 2026 | Variación |
|---|---:|---:|---:|
| Ventas | 13 032 747,35 | 12 391 024,05 | **-4,92 %** |
| Margen | 4 528 089,32 | 4 296 442,63 | **-5,12 %** |
| Órdenes | 1 053 | 1 027 | -2,47 % |
| Unidades | 8 435 | 8 279 | -1,85 % |
| Ticket promedio | 12 376,78 | 12 065,26 | -2,52 % |

La caída combina **menos órdenes, menos unidades y ticket más bajo**. No es un problema de precio aislado. El margen porcentual cae solo **0,07 pp** (34,74 % → 34,67 %), lo que confirma que la rentabilidad unitaria resiste; el ingreso y el mix son el problema.

### 4.2 Mix por categoría

| Categoría | YTD 2025 (S/) | YTD 2026 (S/) | Variación | Participación 2026 | Margen 2026 |
|---|---:|---:|---:|---:|---:|
| Tecnología | 5 504 322,65 | 5 397 314,45 | -1,94 % | 43,56 % | 26,38 % |
| Mobiliario | 4 297 925,40 | 4 059 503,30 | -5,55 % | 32,76 % | 38,96 % |
| Servicios | 3 053 175,90 | 2 758 386,25 | -9,66 % | 22,26 % | 45,29 % |
| Insumos | 177 323,40 | 175 820,05 | -0,85 % | 1,42 % | 23,65 % |

**Lectura:**

- Las tres categorías principales cayeron. La mayor caída absoluta es **Servicios (-S/ 294 789,65)** y la mayor caída relativa también (**-9,66 %**).
- El mix se movió **+1,33 pp hacia Tecnología**, la categoría de menor margen. Eso explica por qué el margen consolidado no mejora aunque Tecnología haya subido su margen interno de **25,71 % a 26,38 %**.
- **Regla práctica:** cada **S/ 100 000** que se muevan de Tecnología a Servicios mejora el margen bruto en aproximadamente **S/ 18 900**, si el resto se mantiene.

### 4.3 Canales y geografía

| Canal | Ventas (S/) | Participación | Margen % |
|---|---:|---:|---:|
| Corporativo | 12 033 286,05 | 29,67 % | 34,50 % |
| Tienda | 11 542 030,15 | 28,46 % | 34,52 % |
| Online | 11 287 942,70 | 27,84 % | 34,94 % |
| Distribuidor | 5 687 657,55 | 14,03 % | 33,90 % |

Los márgenes por canal son casi idénticos (33,9 %-34,9 %). La diferencia está en volumen y tipo de cliente, no en la rentabilidad del canal. **No hay evidencia para privilegiar un canal por margen**; sí para revisar el costo de servir.

| Departamento | Ventas (S/) | Participación | Margen % |
|---|---:|---:|---:|
| Lima | 19 751 226,30 | 48,71 % | 34,42 % |
| Piura | 6 306 551,70 | 15,55 % | 34,82 % |
| Arequipa | 4 809 171,75 | 11,86 % | 34,44 % |
| La Libertad | 3 776 881,45 | 9,31 % | 34,63 % |
| Cusco | 3 171 883,25 | 7,82 % | 34,92 % |
| Junín | 2 735 202,00 | 6,75 % | 34,38 % |

Lima concentra **casi la mitad** del ingreso. Es una dependencia relevante para continuidad y para el plan comercial; el margen es similar al resto.

### 4.4 Clientes

- **80 clientes** con compra.
- **Top 10:** 15,96 % del ingreso.
- **Top 20:** 30,44 %.
- **Mayor cliente:** C040, con **S/ 765 443,70**.
- **17 clientes en riesgo** (segmentos "en riesgo" y "en riesgo valiosos"): **S/ 3 035 132,60**, el **22,67 %** del ingreso de los últimos 12 meses.
- **Churn por inactividad:** solo **1 cliente** supera 90 días (1,25 %); **11** superan 60 días. El dato no simula abandono real, así que el churn no debe presentarse como una tasa definitiva.

**Lectura:** la concentración es moderada, pero el valor en riesgo es material. Retener a los 17 clientes es más barato que adquirir el equivalente en ingreso nuevo.

### 4.5 Marketing

| Canal | Costo (S/) | Ingreso atribuido (S/) | ROAS | CPL (S/) | CAC (S/) |
|---|---:|---:|---:|---:|---:|
| Google Ads | 129 028,91 | 303 583,26 | **2,35** | 47,88 | 204,48 |
| Meta Ads | 97 070,93 | 222 542,78 | **2,29** | 62,79 | 272,67 |
| LinkedIn | 32 010,68 | 59 832,26 | 1,87 | 41,63 | 307,80 |
| Eventos | 58 554,06 | 68 758,22 | 1,17 | 85,86 | 483,92 |
| Email | 45 478,70 | 41 542,67 | **0,91** | 132,59 | 659,11 |
| **Total** | **362 143,28** | **696 259,19** | **1,92** | **60,01** | **282,70** |

**Lectura:**

- Google y Meta combinan volumen y eficiencia; juntos explican el **77,0 %** de las conversiones.
- Email tiene el peor ROAS y el mayor CAC: pierde valor incluso antes de costos operativos.
- Eventos tiene un ROAS bajo, pero puede tener un rol de relación y marca que no se mide con ROAS. Debe justificarse con objetivos explícitos.
- **Escenario:** reasignar 30 % de Email y Eventos (**S/ 31 209,83**) a Google/Meta, manteniendo el ROAS histórico combinado de 2,33, generaría aproximadamente **S/ 72 600** de ingreso atribuido frente a **S/ 33 000** actuales. Es un piloto, no una garantía: la atribución no es causal.

### 4.6 Finanzas

| Concepto | Valor |
|---|---:|
| Presupuesto | S/ 32 155 807,68 |
| Gasto real | S/ 30 245 088,97 |
| Ejecución | 94,06 % |
| Desviación | -S/ 1 910 718,71 |

| Área | Presupuesto (S/) | Real (S/) | Ejecución |
|---|---:|---:|---:|
| Operaciones | 10 365 510,65 | 9 630 228,82 | 92,91 % |
| Comercial | 7 054 019,77 | 6 732 798,36 | 95,45 % |
| Tecnología | 7 131 431,64 | 6 731 385,77 | 94,39 % |
| Administración | 4 134 227,24 | 3 851 952,58 | 93,17 % |
| Marketing | 3 470 618,38 | 3 298 723,44 | 95,05 % |

**Lectura:** no hay sobreejecución global. La subejecución puede ser ahorro, retraso de inversión o falta de registro; se debe revisar por cuenta. Sueldos (**29,79 %**), Alquiler (**9,79 %**) y Publicidad (**8,27 %**) concentran el control.

**Advertencia crítica:** el resultado operativo calculado es aproximadamente **-S/ 16,24 M** porque el gasto sintético no fue calibrado con el margen. **No es una conclusión de pérdida real.** Cualquier recomendación de recorte basada en ese número sería un error de análisis.

### 4.7 Operaciones

- **1 800 movimientos:** 784 entradas, 891 salidas, 125 ajustes.
- **15 972 unidades** de entrada y **18 716** de salida; ajustes netos **+53**.
- **303 movimientos** corresponden a 4 productos de Servicios.
- **12 de 20 productos físicos** tienen balance negativo.
- **10 productos** concentran **79,88 %** del valor de salidas (**S/ 12 175 898,39**).
- No hay stock inicial ni conteo físico: **no se puede calcular stock real ni rotación**.

**Lectura:** el ABC es útil para priorizar compras; el balance negativo es una alerta de datos, no una prueba de quiebre. Lima y Trujillo tienen más salidas que entradas y no hay transferencias registradas.

### 4.8 Calidad

| Control | Resultado |
|---|---|
| Duplicados venta + línea | 0 |
| Clientes o productos huérfanos | 0 |
| Ventas negativas | 0 |
| Margen mayor que venta | 0 |
| Descuentos fuera de rango | 0 |
| Presupuesto duplicado | 0 |
| Gastos sin presupuesto | 0 |
| Fechas fuera de rango | 0 |
| **Incidencias estructurales** | **0** |

La integridad es correcta. Los problemas son **semánticos y de calibración**: servicios en inventario, `fecha_alta` inconsistente, ausencia de stock inicial y gasto no calibrado.

---

## 5. Diagnóstico integrado

### 5.1 La historia en una frase

**Andes Retail vende menos, no más barato; su mix se desplazó hacia Tecnología, que aporta volumen pero no margen; la cartera tiene valor en riesgo; y parte del presupuesto de marketing y del control financiero no está bien asignado o medido.**

### 5.2 Las tres tensiones

| Tensión | Evidencia | Decisión |
|---|---|---|
| **Volumen vs. margen** | Ventas -4,92 %; margen % estable; Servicios -9,66 % | Recuperar volumen rentable, no volumen a cualquier precio |
| **Retención vs. adquisición** | S/ 3,04 M en riesgo vs. S/ 0,70 M de ingreso atribuido | Priorizar retención y reasignar marketing |
| **Confianza vs. urgencia** | 0 incidencias estructurales, pero 4 limitaciones semánticas | Corregir datos antes de conclusiones de rentabilidad y stock |

### 5.3 Lo que no se puede concluir

- Que la empresa tenga pérdida operativa: el gasto no está calibrado.
- Que haya quiebres de stock: falta inventario inicial.
- Que una campaña haya causado las ventas: la atribución es declarada.
- Que el churn sea 1,25 %: el dataset no simula bajas.
- Que el mercado peruano se comporte así: los datos son sintéticos.

---

## 6. Recomendaciones y plan de 90 días

### 6.1 Priorización

| # | Iniciativa | Impacto | Esfuerzo | Horizonte | Responsable | KPI |
|---|---|---|---|---|---|---|
| 1 | Retención de los 17 clientes en riesgo | Alto | Medio | 60 días | Comercial / KAM | Retención y ventas 12M |
| 2 | Reasignar Email/Eventos a Google/Meta | Medio | Bajo | 90 días | Marketing | ROAS y CAC |
| 3 | Mejorar mix con Servicios y Mobiliario | Alto | Alto | 2 trimestres | Comercial / Producto | Margen bruto |
| 4 | Auditar calibración de gastos | Alto | Medio | 30 días | Finanzas / Datos | Resultado coherente |
| 5 | Cargar stock inicial y excluir servicios | Medio | Medio | 45 días | Operaciones | Balance negativo = 0 |
| 6 | Publicar tablero BI con RLS | Alto | Medio | 30 días | BI / Datos | 12 controles OK |

### 6.2 Plan por horizonte

**Primeros 30 días**

- Auditar la generación del gasto y reconciliar con contabilidad.
- Corregir `fecha_alta` y documentar la cohorte oficial.
- Cargar stock inicial por almacén y excluir servicios del inventario.
- Publicar el tablero BI con los 12 controles y RLS.
- Iniciar contacto con los 17 clientes en riesgo.

**Días 31-60**

- Medir retención a 60 días y ajustar la oferta.
- Ejecutar el piloto de reasignación de marketing.
- Implementar ABC y punto de reorden para los 10 productos clase A.
- Revisar las cinco cuentas de mayor gasto.
- Documentar dueños y linaje de datos.

**Días 61-90**

- Medir ROAS, CAC y retención del piloto.
- Evaluar el plan de mix con Servicios y Mobiliario.
- Preparar el presupuesto 2027 con supuestos explícitos.
- Revisar adopción del tablero y permisos.
- Presentar resultados a gerencia y actualizar el portafolio.

### 6.3 Impacto esperado

| Acción | Impacto estimado | Supuesto |
|---|---|---|
| Retener 50 % del valor en riesgo | ~S/ 1,52 M en ventas 12M | Contacto efectivo y oferta relevante |
| Reasignar 30 % de Email/Eventos | ~S/ 39,6 k de ingreso incremental | ROAS histórico se mantiene; no causal |
| Mover S/ 100 k de Tecnología a Servicios | ~S/ 18,9 k de margen | Márgenes constantes |
| Corregir stock inicial | Decisión de compras confiable | Conteo físico completo |

Los impactos son **escenarios**, no promesas. Se deben validar con pilotos y medición.

---

## 7. Presentación y defensa

El caso se acompaña de:

- [`presentacion.md`](presentacion.md): guion de 5, 10 y 15 minutos, con estructura de diapositivas.
- [`defensa-entrevista.md`](defensa-entrevista.md): preguntas frecuentes y respuestas modelo.
- [`checklist-portafolio.md`](checklist-portafolio.md): revisión antes de publicar.

### Mensaje de cierre

> "No encontramos una empresa que pierde margen por unidad; encontramos un negocio que vende menos, con un mix más caro en volumen y menos rentable en porcentaje, una cartera valiosa en riesgo y datos que todavía no permiten concluir rentabilidad o stock. La prioridad es retener, reasignar y corregir datos, no recortar a ciegas."

---

## 8. Limitaciones

- Datos **sintéticos**; no representan una empresa real.
- Gasto no calibrado con el margen: resultado operativo no interpretable.
- Sin stock inicial: no hay inventario real ni rotación.
- `fecha_alta` inconsistente en 41 de 80 clientes.
- Sin bajas ni motivos de churn.
- Atribución de campañas declarada, no experimental.
- Sin costos de servir, depreciación, intereses ni impuestos.
- Sin plan contable jerárquico.
- Los escenarios de impacto son ilustrativos.
- El tablero `.pbix` no se incluye; se especifica para construirlo.

---

## 9. Próximos pasos

1. Validar el diagnóstico con gerencia, comercial, finanzas y operaciones.
2. Ejecutar el plan de 90 días con reuniones quincenales.
3. Medir retención, ROAS, margen y calidad de datos.
4. Publicar el caso en GitHub y LinkedIn con una captura real del tablero.
5. Preparar la defensa de 10 minutos y ensayar con una persona no técnica.
6. Actualizar el CV con resultados verificables, no con adjetivos.

---

## 10. Anexos

- `sql/consulta_integrada.sql`.
- `python/consolidar_indicadores.py`.
- `output/kpi_ejecutivo.json`.
- `output/scorecard.csv`.
- `output/puente_ytd_categoria.csv`.
- `output/prioridades.csv`.
- `output/resumen_ejecutivo.md`.
- Proyectos 01-06 del repositorio.

**Descargo:** datos simulados con fines educativos. No presentar como análisis real de una empresa.
