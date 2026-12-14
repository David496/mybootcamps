# Proyecto 07 — Proyecto final de portafolio

> **Pregunta central:** ¿puedes contar una historia completa —datos, análisis, riesgos, decisiones y límites— como lo haría un analista contratado, y defenderla ante un gerente y un entrevistador técnico?

**Rol simulado:** Analista de datos / BI junior en Andes Retail Perú S.A.C.
**Herramientas:** PostgreSQL, Python (pandas), Power BI, DAX, Git/GitHub.
**Datos:** los siete dominios del bootcamp: ventas, clientes, marketing, finanzas, operaciones y calidad.

---

## 1. Qué es este proyecto

Es el **caso integrador del portafolio**. No agrega una técnica nueva: obliga a conectar lo aprendido en los proyectos 01-06 en una sola narrativa profesional.

El entregable simula lo que ocurre en una entrevista o en el primer mes de trabajo:

1. Te dan datos incompletos y una pregunta de negocio.
2. Debes explorar, validar y detectar problemas.
3. Debes elegir qué analizar y qué descartar.
4. Debes producir una recomendación accionable.
5. Debes presentarla en 10 minutos y defenderla con evidencia.
6. Debes reconocer lo que no puedes concluir.

## 2. El caso

Andes Retail Perú vende tecnología, mobiliario, insumos y servicios. La gerencia observa que el ingreso de 2026 cae, pero el margen porcentual se mantiene. Al mismo tiempo:

- Comercial quiere recuperar volumen con descuentos.
- Marketing defiende todo el presupuesto de campañas.
- Finanzas muestra un gasto por debajo del presupuesto.
- Operaciones reporta faltantes de stock.
- Nadie confía en la cifra del otro.

La gerencia pide un **diagnóstico integrado** y un **plan de 90 días** con prioridades, responsables e indicadores.

## 3. Preguntas ejecutivas

1. ¿Qué está pasando realmente con ventas y margen?
2. ¿La caída es de precio, volumen o mix?
3. ¿Qué clientes y categorías sostienen el negocio?
4. ¿Qué valor está en riesgo y qué hacemos con él?
5. ¿Qué canales de marketing merecen más presupuesto?
6. ¿La ejecución presupuestal es sana?
7. ¿Qué se puede afirmar sobre inventario?
8. ¿Cuáles son las tres prioridades de los próximos 90 días?

## 4. Datos y controles

| Fuente | Filas | Uso |
|---|---:|---|
| `ventas.csv` | 6 500 | Ingreso, margen, clientes, productos |
| `clientes.csv` | 80 | Segmento, geografía, riesgo |
| `productos.csv` | 24 | Categoría, costo |
| `gastos.csv` | 700 | Gasto real por área |
| `presupuesto.csv` | 700 | Presupuesto por área |
| `campanias_marketing.csv` | 24 | ROAS, CPL, CAC |
| `inventario_movimientos.csv` | 1 800 | Flujo y alertas |

**Controles:** venta neta `S/ 40 550 916,45`; margen `S/ 14 007 125,30`; 0 incidencias estructurales; 12/12 controles del modelo BI.

**Naturaleza:** datos 100 % sintéticos, semilla `20261212`. No representan una empresa real.

## 5. Estructura

```text
07-proyecto-final/
├── README.md
├── sql/
│   └── consulta_integrada.sql       # carga y vistas del caso completo
├── python/
│   └── consolidar_indicadores.py    # scorecard y resumen ejecutivo
├── docs/
│   ├── informe-final.md             # informe integrado
│   ├── presentacion.md              # guion de 10-15 minutos
│   ├── defensa-entrevista.md        # preguntas y respuestas modelo
│   └── checklist-portafolio.md      # publicación y revisión
└── output/                          # se crea al ejecutar el script
```

## 6. Cómo ejecutarlo

### Python (paquete de entrega)

Desde la raíz del repositorio:

```bash
python proyectos/07-proyecto-final/python/consolidar_indicadores.py
```

Genera:

- `output/kpi_ejecutivo.json`: todos los indicadores del caso.
- `output/scorecard.csv`: tablero de control en formato tabla.
- `output/puente_ytd_categoria.csv`: variación por categoría.
- `output/prioridades.csv`: plan de acción priorizado.
- `output/resumen_ejecutivo.md`: resumen de una página con cifras reales del dataset.

El script valida la venta y el margen contra los totales de control. Si no coinciden, falla.

### SQL (PostgreSQL)

```bash
psql -U postgres -d bootcamp -f proyectos/07-proyecto-final/sql/consulta_integrada.sql
```

Crea el esquema `final`, carga los CSV y construye vistas de KPI anual, YTD, categorías, riesgo de clientes, marketing, presupuesto, inventario, scorecard y prioridades. Es autocontenido: no depende de los esquemas de los proyectos anteriores.

### Presentación

Abre [`docs/presentacion.md`](docs/presentacion.md), elige la versión de 5, 10 o 15 minutos y ensaya con el resumen ejecutivo generado.

## 7. Hallazgos integrados

Con los datos sintéticos:

| Dimensión | Hallazgo | Cifra |
|---|---|---:|
| Ventas | Venta neta acumulada | S/ 40 550 916,45 |
| Margen | Margen bruto | S/ 14 007 125,30 (34,54 %) |
| YTD | Ventas ene-nov 2026 vs 2025 | -4,92 % |
| YTD | Margen ene-nov 2026 vs 2025 | -5,12 % |
| Mix | Tecnología YTD 2026 | 43,56 % del ingreso; 26,38 % de margen |
| Clientes | 17 en riesgo | S/ 3 035 132,60 (22,67 % del ingreso 12M) |
| Marketing | ROAS global | 1,92 |
| Finanzas | Ejecución presupuestal | 94,06 % |
| Operaciones | Productos físicos con balance negativo | 12 de 20 |
| Calidad | Incidencias estructurales | 0 |

**Diagnóstico:** el problema principal es una **caída de volumen con mix costoso**, no una pérdida de margen unitario. La retención de clientes en riesgo y la mezcla hacia Servicios/Mobiliario tienen más impacto que un recorte general de precios.

**Advertencia:** el resultado operativo negativo es una limitación de calibración del gasto sintético; no es una conclusión de pérdida real. El balance de inventario no es stock porque falta el saldo inicial.

## 8. Plan de 90 días

| # | Iniciativa | Impacto | Esfuerzo | Horizonte | Responsable |
|---|---|---|---|---|---|
| 1 | Retención de los 17 clientes en riesgo | Alto | Medio | 60 días | Comercial / KAM |
| 2 | Reasignar Email/Eventos a Google/Meta | Medio | Bajo | 90 días | Marketing |
| 3 | Mejorar mix con Servicios y Mobiliario | Alto | Alto | 2 trimestres | Comercial / Producto |
| 4 | Auditar calibración de gastos | Alto | Medio | 30 días | Finanzas / Datos |
| 5 | Cargar stock inicial y excluir servicios | Medio | Medio | 45 días | Operaciones |
| 6 | Publicar tablero BI con RLS | Alto | Medio | 30 días | BI / Datos |

### Indicadores de seguimiento

- Retención de la cartera en riesgo a 60/90 días.
- Margen bruto consolidado y participación de Servicios/Mobiliario.
- ROAS global y CAC.
- Ejecución presupuestal por área y cuenta.
- Productos con balance negativo.
- Controles de calidad del tablero.

## 9. Entregables

- `sql/consulta_integrada.sql`: capa analítica del caso.
- `python/consolidar_indicadores.py`: scorecard reproducible.
- `docs/informe-final.md`: informe ejecutivo integrado.
- `docs/presentacion.md`: guion de presentación.
- `docs/defensa-entrevista.md`: preparación para la entrevista.
- `docs/checklist-portafolio.md`: publicación y revisión.
- `output/`: KPI, scorecard, prioridades y resumen.
- Este README.

## 10. Criterios de aceptación

El proyecto se considera terminado cuando:

1. El script se ejecuta sin errores y reconcilia los totales.
2. El informe contiene al menos cinco hallazgos con cifras y fuentes.
3. Las recomendaciones tienen responsable, indicador y plazo.
4. Las limitaciones están declaradas y no se ocultan.
5. La presentación se puede exponer en 10 minutos.
6. El repositorio está publicado y el README se entiende sin contexto oral.
7. No hay datos personales reales, credenciales ni capturas falsas.
8. La descripción del CV se puede defender en una entrevista.

## 11. Descripción para el CV

> **Caso final de análisis integrado (SQL, Python, Power BI).** Consolidé ventas, clientes, marketing, finanzas e inventario en un diagnóstico ejecutivo sobre 6 500 transacciones y S/ 40,55 M. Detecté una caída YTD de 4,92 % con margen estable, 17 clientes en riesgo por S/ 3,04 M y un mix con Tecnología al 43,56 % del ingreso pero solo 26,38 % de margen. Entregué un plan de 90 días priorizado y documenté las limitaciones de calibración del gasto y de stock.

## 12. Publicación del portafolio

1. Crea un repositorio público con este proyecto y los proyectos 01-06.
2. Usa el README como portada; enlaza los informes y el código.
3. Añade una captura real de tu tablero (no una imagen inventada).
4. Publica el resumen en LinkedIn con una lección aprendida, no solo el enlace.
5. Prepara una versión de 5 minutos y otra de 15.
6. Revisa [`docs/checklist-portafolio.md`](docs/checklist-portafolio.md) antes de postular.

## 13. Referencias

- PostgreSQL. *Documentation*. <https://www.postgresql.org/docs/>
- pandas. *Documentation*. <https://pandas.pydata.org/docs/>
- Microsoft. *Power BI guidance*. <https://learn.microsoft.com/power-bi/guidance/>
- Knaflic, C. *Storytelling with Data*.
- `PORTAFOLIO.md`, `MERCADO-LABORAL-PERU.md`, `21-empleabilidad/README.md`.

**Consultado:** 2026-12-12.

---

**Anterior:** [06-business-intelligence](../06-business-intelligence/README.md) · **Volver:** [README](../../README.md) · **Presentación:** [docs/presentacion.md](docs/presentacion.md)
