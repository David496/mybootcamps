# KPIs, dimensiones y casos de aplicación

> Un KPI no es cualquier número que se pueda graficar. Es una métrica vinculada a un objetivo, con una definición que todos entienden y una decisión asociada.

---

## 1. Métrica vs KPI

| Concepto | Definición | Ejemplo |
|---|---|---|
| Métrica | Medida cuantificable de un fenómeno | Ticket promedio, clics, margen |
| KPI | Métrica clave para un objetivo estratégico, con meta y responsable | Margen bruto mensual ≥ 32 % |
| Dimensión | Atributo que segmenta una métrica | Canal, región, categoría |
| Objetivo | Resultado que se quiere lograr | Aumentar retención de clientes |
| Meta | Valor cuantificado y fecha | Retención ≥ 45 % en Q2 |
| Umbral | Límite que dispara acción | Alerta si margen < 28 % |

No toda métrica es KPI. Si todo es "clave", nada lo es.

---

## 2. Anatomía de un KPI

Un KPI profesional debe tener:

1. **Nombre claro:** "Margen bruto porcentual".
2. **Definición:** `(ventas netas - costo de ventas) / ventas netas`.
3. **Unidad:** porcentaje.
4. **Grano:** mes, canal, categoría.
5. **Fuente:** tabla `ventas`, campos `venta_neta_pen` y `costo_total_pen`.
6. **Fórmula:** explícita, sin ambigüedad.
7. **Frecuencia:** mensual.
8. **Meta:** ≥ 32 %.
9. **Responsable:** gerencia comercial.
10. **Acción:** revisar descuentos si baja de 28 %.
11. **Limitaciones:** no incluye gastos operativos.
12. **Calidad:** validar contra contabilidad.

Usa la [plantilla de definición de KPI](../plantillas/definicion-kpi.md).

---

## 3. Indicadores por área

### Comerciales

- Ventas netas.
- Ticket promedio.
- Unidades por transacción.
- Tasa de conversión.
- Crecimiento mensual/interanual.
- Margen bruto.
- Descuento promedio.
- Participación por canal/categoría.

### Financieros

- Ingresos.
- Costo de ventas.
- Margen bruto.
- Gastos operativos.
- Margen neto.
- EBITDA (si hay datos).
- Presupuesto vs real.
- Desviación porcentual.
- Días de cobro (si hay cuentas por cobrar).

### Clientes y marketing

- Clientes nuevos.
- Clientes activos.
- Retención.
- Churn.
- Frecuencia de compra.
- CLV.
- CAC.
- CPL.
- ROAS.
- NPS.
- Tasa de conversión del funnel.

### Operaciones e inventario

- Rotación de inventario.
- Cobertura de stock.
- Quiebres.
- Fill rate.
- Lead time.
- Costo logístico por pedido.
- Entregas a tiempo.
- Productos obsoletos.

### Personas

- Rotación de personal.
- Ausentismo.
- Horas de capacitación.
- Costo por contratación.
- Productividad por colaborador.

### Atención al cliente

- Volumen de tickets.
- Tiempo de primera respuesta.
- Tiempo de resolución.
- Reapertura.
- Satisfacción (CSAT).
- NPS.

---

## 4. Fórmulas clave

```text
Ticket promedio = ventas netas / número de transacciones
Margen bruto = ventas netas - costo de ventas
Margen bruto % = margen bruto / ventas netas
Margen neto = margen bruto - gastos operativos
Crecimiento % = (valor actual - valor anterior) / valor anterior
Conversión = conversiones / visitas (o leads)
Churn = clientes perdidos / clientes al inicio
Retención = clientes que vuelven / clientes de la cohorte
CLV simple = ticket promedio × frecuencia anual × años de relación × margen
CAC = inversión en adquisición / nuevos clientes
ROAS = ingresos atribuidos / costo de campaña
Rotación = costo de ventas / inventario promedio
Cobertura = inventario promedio / costo de ventas diario
NPS = % promotores - % detractores
```

Cada fórmula requiere una definición de ventana, población y exclusiones.

---

## 5. Dimensiones

Una dimensión es un atributo que permite segmentar:

- Tiempo: día, semana, mes, trimestre, año.
- Geografía: país, departamento, ciudad, tienda.
- Producto: categoría, subcategoría, SKU.
- Cliente: segmento, antigüedad, canal.
- Canal: tienda, online, corporativo, distribuidor.
- Vendedor: zona, equipo.
- Operación: almacén, proveedor, centro de costo.

### Granularidad

La granularidad es el nivel de detalle de una fila. Si analizas ventas por mes pero tu tabla tiene una fila por línea de venta, primero agregas. Si mezclas niveles, duplicas o promedias mal.

---

## 6. Casos de aplicación

### Caso 1: caída de margen

**Síntoma:** la venta crece 8 %, el margen cae 4 puntos.

**Análisis:**

- Margen por mes, categoría y canal.
- Descomposición: efecto precio, costo y mix.
- Descuento promedio por categoría.
- Contribución a la variación.

**Hallazgo:** dos categorías con mayor descuento explican la mayor parte.

**Recomendación:** revisar política de descuentos y probar un límite.

**Limitación:** no hay datos de competencia ni elasticidad.

### Caso 2: churn

**Síntoma:** la base de clientes crece, pero la recompra baja.

**Análisis:**

- Definir churn (por ejemplo, sin compras en 180 días).
- Churn por cohorte de alta y segmento.
- Recencia, frecuencia y valor.
- Motivos disponibles (si existen).

**Hallazgo:** los clientes adquiridos por campaña tienen mayor churn temprano.

**Recomendación:** mejorar onboarding y medir calidad de lead.

**Limitación:** no hay encuesta de salida ni datos de competencia.

### Caso 3: quiebre de stock

**Síntoma:** ventas perdidas en productos de alta rotación.

**Análisis:**

- Stock derivado por producto/almacén.
- Rotación y cobertura.
- Quiebres por fecha.
- Lead time del proveedor.

**Hallazgo:** los quiebres se concentran en productos A con lead time alto.

**Recomendación:** ajustar punto de reorden y revisar proveedor.

**Limitación:** no hay inventario inicial confiable ni ventas perdidas registradas.

---

## 7. Data-driven culture

Una cultura basada en datos no es "tener dashboards". Es:

- Definiciones compartidas.
- Decisiones documentadas.
- Acceso oportuno a datos confiables.
- Capacidad de cuestionar cifras.
- Métricas conectadas a objetivos.
- Aprendizaje después de cada decisión.

El analista contribuye con:

- Métricas claras.
- Reportes confiables.
- Explicaciones honestas.
- Formación a usuarios.
- Documentación.

---

## 8. Cómo comunicar un KPI

### Para gerencia

"El margen bruto de octubre fue 28.4 %, 3.6 puntos por debajo de la meta. La caída se concentra en Tecnología, donde el descuento promedio subió de 8 % a 14 %. Recomendamos revisar la política de descuentos de esa categoría antes de fin de mes."

### Para operaciones

"El quiebre de stock de los 5 productos A generó 12 días sin disponibilidad en Lima. El lead time del proveedor P02 es 10 días; el punto de reorden actual es menor al consumo durante ese plazo."

### Para el equipo técnico

"El KPI se calcula sobre `ventas` a nivel de línea, con `venta_neta_pen` y `costo_total_pen`. Se excluyen devoluciones porque el dataset no las contiene. La validación se hizo contra el total mensual de finanzas."

---

## 9. Errores con KPIs

- Definir el KPI después de ver el resultado.
- Cambiar la fórmula sin versionar.
- Usar promedios de promedios.
- Comparar periodos con distinta duración.
- Medir solo lo fácil.
- Fijar metas sin línea base.
- No asignar responsable.
- Tener 40 KPIs en un dashboard.
- Confundir actividad con resultado.
- Optimizar una métrica a costa de otra.

---

## 10. Práctica

Con el dataset de ventas:

1. Define 5 KPIs comerciales con fórmula y meta razonable.
2. Calcula la variación mensual de ventas y margen.
3. Segmenta por canal y categoría.
4. Escribe 3 hallazgos con evidencia y 1 limitación cada uno.
5. Propón una acción y cómo medirías su efecto.

No es un examen; es un laboratorio. Documenta tus supuestos.

## 11. Referencias

- Kaplan, R. y Norton, D. *The Balanced Scorecard*.
- Few, S. *Information Dashboard Design*.
- Microsoft Learn. *Power BI docs*.
- Kaushik, A. *Web Analytics 2.0* (métricas digitales).

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Relacionado:** [10-business-analytics-kpis](../10-business-analytics-kpis/README.md)
