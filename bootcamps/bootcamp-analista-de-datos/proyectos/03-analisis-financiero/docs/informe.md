# Informe ejecutivo — Análisis financiero y control presupuestal

**Cliente:** Andes Retail Perú S.A.C. (caso simulado)
**Autor:** Analista financiero / FP&A
**Fecha:** 2026-12-12
**Datos:** sintéticos, ventas 2024-01 a 2026-11; gastos y presupuesto 2024-2026
**Herramientas:** PostgreSQL, Python/pandas

---

## 1. Resumen ejecutivo

La venta neta acumulada asciende a **S/ 40 550 916,45**, con un margen bruto de **S/ 14 007 125,30 (34,54 %)**. El gasto operativo real es **S/ 30 245 088,97** frente a un presupuesto de **S/ 32 155 807,68**: ejecución de **94,06 %**, es decir, **S/ 1 910 718,71** por debajo de lo presupuestado.

Las cinco áreas ejecutan entre **92,91 %** y **95,45 %**. No hay una sobreejecución material que explique un problema de control; el patrón es de contención o subejecución. Sueldos concentra **29,79 %** del gasto, seguido por Alquiler (9,79 %) y Publicidad (8,27 %).

**Advertencia:** el resultado operativo calculado es **-S/ 16 237 963,67**, porque el gasto sintético no fue calibrado con la escala del margen bruto. Es una **limitación del dataset**, no una conclusión de rentabilidad. Este informe no recomienda recortes basados en ese resultado; recomienda auditar el dato y usar margen bruto y ejecución presupuestal para decidir.

---

## 2. Contexto y preguntas

La gerencia financiera prepara el cierre 2026 y el presupuesto 2027. Necesita saber:

1. ¿Cómo se compone el resultado?
2. ¿Qué áreas y cuentas ejecutan su presupuesto?
3. ¿Dónde están las desviaciones relevantes?
4. ¿Qué se puede concluir y qué no?

---

## 3. Metodología

### 3.1 P&L

```text
Ingresos netos
- Costo de ventas
= Margen bruto
- Gastos operativos
= Resultado operativo antes de depreciación e impuestos
```

No se calcula utilidad neta: faltan depreciación, intereses, impuesto a la renta y otros resultados.

### 3.2 Presupuesto vs. real

- Agregación por `anio, mes, área, cuenta`.
- Desviación = real - presupuesto.
- Ejecución = real / presupuesto.
- Favorable si el gasto es menor o igual; desfavorable si lo supera.
- Alerta alta si la desviación absoluta > 15 %; media entre 5 % y 15 %.

### 3.3 Validaciones

- Sin duplicados en `venta_id + linea` ni en `anio-mes-área-cuenta`.
- Sin gastos sin presupuesto.
- Sin importes no positivos.
- Reconciliación de venta y margen contra los totales de control.

---

## 4. Hallazgos

### 4.1 P&L anual

| Año | Ingresos (S/) | Margen bruto (S/) | Margen % | Opex (S/) | Resultado (S/) | Resultado % |
|---|---:|---:|---:|---:|---:|---:|
| 2024 | 14 125 004,80 | 4 821 862,93 | 34,14 % | 10 272 154,69 | -5 450 291,76 | -38,59 % |
| 2025 | 14 034 887,60 | 4 888 819,74 | 34,83 % | 10 432 249,11 | -5 543 429,37 | -39,50 % |
| 2026 (ene-nov) | 12 391 024,05 | 4 296 442,63 | 34,67 % | 9 540 685,17 | -5 244 242,54 | -42,32 % |
| **Total** | **40 550 916,45** | **14 007 125,30** | **34,54 %** | **30 245 088,97** | **-16 237 963,67** | **-40,04 %** |

**Lectura:** el margen bruto porcentual es estable. El resultado operativo es negativo todos los años porque el gasto operativo supera el margen bruto. Esa relación es **inconsistente con una empresa en operación** y confirma la falta de calibración del dataset.

### 4.2 Presupuesto vs. real por año

| Año | Presupuesto (S/) | Real (S/) | Desviación (S/) | Ejecución |
|---|---:|---:|---:|---:|
| 2024 | 10 976 597,42 | 10 272 154,69 | -704 442,73 | 93,58 % |
| 2025 | 11 078 313,05 | 10 432 249,11 | -646 063,94 | 94,17 % |
| 2026 (ene-nov) | 10 100 897,21 | 9 540 685,17 | -560 212,04 | 94,45 % |
| **Total** | **32 155 807,68** | **30 245 088,97** | **-1 910 718,71** | **94,06 %** |

La ejecución mejora ligeramente año a año, pero se mantiene por debajo del 95 %. No hay sobreejecución global.

### 4.3 Presupuesto vs. real por área (acumulado)

| Área | Presupuesto (S/) | Real (S/) | Desviación (S/) | Ejecución |
|---|---:|---:|---:|---:|
| Operaciones | 10 365 510,65 | 9 630 228,82 | -735 281,83 | **92,91 %** |
| Comercial | 7 054 019,77 | 6 732 798,36 | -321 221,41 | 95,45 % |
| Tecnología | 7 131 431,64 | 6 731 385,77 | -400 045,87 | 94,39 % |
| Administración | 4 134 227,24 | 3 851 952,58 | -282 274,66 | 93,17 % |
| Marketing | 3 470 618,38 | 3 298 723,44 | -171 894,94 | 95,05 % |

**Lectura:** Operaciones tiene la mayor desviación absoluta y la menor ejecución. Puede ser eficiencia o subejecución (mantenimiento postergado, proyectos no iniciados). Hay que revisar por cuenta antes de calificarlo como ahorro.

### 4.4 Cuentas de mayor peso

| Cuenta | Gasto (S/) | Participación |
|---|---:|---:|
| Sueldos | 9 010 816,94 | 29,79 % |
| Alquiler | 2 962 270,68 | 9,79 % |
| Publicidad | 2 501 557,31 | 8,27 % |
| Infraestructura | 2 099 615,98 | 6,94 % |
| Movilidad | 1 806 179,67 | 5,97 % |
| **Top 5** | **18 380 440,58** | **60,77 %** |

El control del 60 % del gasto depende de cinco cuentas. Cualquier iniciativa de eficiencia debe empezar por ellas.

### 4.5 Margen por categoría (2026)

| Categoría | Ingresos (S/) | Margen bruto (S/) | Margen % |
|---|---:|---:|---:|
| Tecnología | 5 397 314,45 | 1 423 973,24 | 26,38 % |
| Mobiliario | 4 059 503,30 | 1 581 597,23 | 38,96 % |
| Servicios | 2 758 386,25 | 1 249 285,48 | 45,29 % |
| Insumos | 175 820,05 | 41 586,68 | 23,65 % |

El **mix** es la palanca de margen: Servicios y Mobiliario tienen márgenes muy superiores a Tecnología. Esto conecta con el proyecto 01.

### 4.6 Calidad del dato

| Control | Resultado |
|---|---|
| Duplicados venta + línea | 0 |
| Duplicados presupuesto | 0 |
| Gastos sin presupuesto | 0 |
| Gastos no positivos | 0 |
| Productos sin maestro | 0 |
| Reconciliación de venta y margen | Correcta |

La calidad estructural es buena. El problema es de **calibración económica**, no de integridad.

---

## 5. Implicaciones

1. **No se puede concluir rentabilidad.** El resultado operativo negativo es un artefacto del dataset.
2. **La ejecución presupuestal es sana en apariencia, pero requiere auditoría.** Estar por debajo del presupuesto no siempre es bueno.
3. **Operaciones y Administración** concentran la mayor desviación absoluta y menor ejecución.
4. **Sueldos, Alquiler y Publicidad** son las cuentas que determinan el control.
5. **El margen bruto por categoría** ofrece una palanca real de mejora, independiente del problema de calibración.

---

## 6. Recomendaciones

| # | Acción | Responsable | Indicador | Plazo |
|---|---|---|---|---|
| 1 | Auditar la generación y calibración del gasto vs. ventas | Datos / Finanzas | Resultado coherente | 30 días |
| 2 | Revisar subejecución de Operaciones por cuenta | Operaciones / Finanzas | Ejecución y nivel de servicio | 60 días |
| 3 | Analizar las cinco cuentas de mayor peso | Finanzas | Gasto y tendencia | 60 días |
| 4 | Incorporar centro de costo y proveedor al control mensual | Finanzas | Cobertura 100 % | 45 días |
| 5 | Usar margen por categoría en decisiones de mix | Comercial / Finanzas | Margen consolidado | 90 días |
| 6 | Conciliar gasto con contabilidad antes de publicar | Finanzas | Diferencia cero | Mensual |

### Cómo medir

- Ejecución presupuestal por área y cuenta.
- Desviación absoluta y relativa.
- Margen bruto por categoría.
- Cobertura de centro de costo.
- Diferencia gasto-contabilidad.

---

## 7. Limitaciones

- Datos **sintéticos**; no son estados financieros reales.
- Gasto no calibrado con el margen: el resultado operativo no es interpretable.
- No hay balance, flujo de caja, depreciación, intereses ni impuestos.
- Gasto devengado; `Pagado`/`Pendiente` no es flujo de caja.
- Presupuesto estático, sin forecast ni versiones.
- Sin asignación de opex por producto o cliente.
- Punto de equilibrio simplificado.
- Clasificación favorable/desfavorable contable, no estratégica.

---

## 8. Próximos pasos

1. Corregir o recalibrar el dataset de gastos para práctica avanzada.
2. Validar la estructura de cuentas con contraloría.
3. Construir el tablero de control en Power BI (proyecto 06).
4. Integrar el análisis de margen con el proyecto 01.
5. Documentar supuestos en el modelo financiero.

---

## 9. Anexos

- `sql/analisis_financiero.sql`: 600+ líneas, 8 secciones.
- `python/analisis_financiero.py`: P&L, presupuesto y validaciones.
- `output/pl_anual.csv`, `output/presupuesto_area.csv`, `output/margen_categoria.csv`.
- `DATASETS.md`.

**Descargo:** datos simulados con fines educativos. No presentar como análisis financiero real.
