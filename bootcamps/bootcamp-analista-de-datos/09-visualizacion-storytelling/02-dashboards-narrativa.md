# Dashboards, narrativa e informe ejecutivo

> Un dashboard sin pregunta es un mural. Un informe sin recomendación es un archivo. La narrativa convierte evidencia en una decisión posible.

## Qué es un dashboard

Un dashboard es una interfaz visual, generalmente interactiva, que reúne un conjunto curado de indicadores y gráficos para monitorear un proceso, detectar desviaciones y apoyar decisiones. No es una exportación de la base de datos ni una colección de gráficos elegidos por gusto. Tiene una audiencia, una cadencia de actualización, un dueño y un propósito.

Se diferencia de un **reporte** en que el reporte suele ser estático, detallado y orientado a dejar constancia; el dashboard es recurrente, resumido y orientado a la acción. Se diferencia de una **exploración analítica** en que esta última no tiene un guion predefinido: el analista busca patrones y puede cambiar de pregunta sobre la marcha. El dashboard comunica lo que ya se sabe relevante.

## Para qué sirve

Un dashboard sirve para tres cosas concretas:

1. **Monitorear**: mostrar si el negocio está dentro o fuera de lo esperado.
2. **Explicar**: permitir que el usuario entienda qué componente causó el cambio.
3. **Decidir**: facilitar una acción concreta, con responsable y plazo.

Si un tablero solo cumple la primera función, se queda en semáforo. Si solo cumple la segunda, se convierte en un rompecabezas. La combinación de las tres es lo que lo vuelve útil. La prueba definitiva es preguntar: “¿qué harías distinto después de mirar esto?”. Si la respuesta es “nada”, el tablero no está justificado.

## Tipos de dashboard

| Tipo | Audiencia | Cadencia | Contenido típico | Decisión |
|---|---|---|---|---|
| Estratégico | Dirección, gerencia general | Mensual o trimestral | 5-9 KPIs, tendencia, variación vs meta, participación | Prioridades, inversión, riesgo |
| Operativo | Jefaturas de venta, operaciones, almacén | Diaria o semanal | Volumen, cumplimiento, alertas, colas, quiebres | Asignación, corrección inmediata |
| Analítico | Analistas, equipos de negocio | Bajo demanda | Segmentaciones, cohortes, detalle, drill-down | Hipótesis, campañas, políticas |
| Ejecutivo de una página | Comité, directorio | Mensual | Resumen narrativo, 3 hallazgos, recomendaciones | Aprobación y seguimiento |

No conviene mezclar los cuatro en un solo archivo. Un dashboard estratégico con 40 filtros y detalle a nivel de pedido pierde foco; un dashboard operativo que solo muestra tendencias anuales llega tarde. La separación por audiencia y cadencia es una decisión de producto, no de estética.

## Cómo se diseña: de la pregunta al wireframe

### 1. Definir audiencia y decisión

Antes de elegir visuales, completar esta ficha:

| Campo | Pregunta guía | Ejemplo |
|---|---|---|
| Audiencia | ¿Quién lo usa? | Gerencia comercial |
| Decisión | ¿Qué decide? | Dónde poner esfuerzo el próximo mes |
| Preguntas | ¿Qué debe responder? | ¿Cómo va la venta?, ¿qué categoría sostiene el margen?, ¿qué canal cae? |
| Métricas | ¿Con qué se responde? | Venta neta, margen %, variación YoY, ticket promedio |
| Grano | ¿A qué nivel? | Mes, categoría, canal |
| Filtros | ¿Qué necesita segmentar? | Periodo, canal, categoría |
| Actualización | ¿Cada cuánto? | Semanal, lunes 8 a. m. |
| Dueño | ¿Quién responde por el dato? | Analista comercial |
| Éxito | ¿Cómo se sabrá que sirve? | Se usa en el comité y genera acciones |

### 2. Elegir pocas preguntas

Un dashboard estratégico bien diseñado responde entre tres y cinco preguntas. El caso de Comercial Andina puede resolverse con:

- ¿Cómo evoluciona la venta mensual y cómo se compara con el año anterior?
- ¿Qué categoría aporta ingreso y qué categoría aporta margen?
- ¿Qué canal explica la variación del periodo?
- ¿Qué alerta requiere atención esta semana?

Todo lo demás es detalle para un dashboard analítico o un anexo.

### 3. Construir el wireframe

La disposición recomendada para una pantalla de escritorio es una cuadrícula de 12 columnas con tres zonas: contexto, foco y detalle. En móvil, las zonas se apilan y se priorizan los KPIs.

```mermaid
flowchart TB
    subgraph Contexto
      T[Título-hallazgo y subtítulo de periodo]
      K[Fila de 4 KPIs: venta, margen, ticket, variación]
    end
    subgraph Foco
      L[Evolución mensual con comparación anual]
      B[Margen por categoría]
    end
    subgraph Detalle
      C[Variación por canal]
      N[Nota de hallazgo y fuente]
    end
    T --> K --> L
    L --> B
    B --> C --> N
```

La lectura debe funcionar en Z o en F: primero el título, luego los KPIs, después el visual principal y finalmente el detalle. El ojo no debería saltar de un extremo a otro para entender la relación entre cifras.

### 4. Aplicar la regla de los cinco segundos

Al abrir el tablero, una persona debe poder responder:

- ¿Qué periodo estoy viendo?
- ¿Estamos mejor o peor que antes?
- ¿Qué métrica requiere atención?
- ¿Dónde está el problema?

Si necesita hacer clic en tres filtros para entender el contexto, el diseño falla. Los filtros deben tener valores por defecto sensatos y mostrarse de forma visible, no escondidos en un menú.

## Ejemplo de dashboard malo y dashboard bueno

### El dashboard malo

La gerencia de Comercial Andina recibe un archivo con doce visuales:

- Un pastel 3D de ventas por categoría, con una porción explotada.
- Una línea con el eje Y truncado en S/ 700,000.
- Un gráfico de ventas y margen % en dos ejes.
- Tres tablas con 6,500 filas.
- Ocho filtros sin valores por defecto.
- Un título genérico: “Dashboard comercial”.
- Sin periodo, moneda, fuente ni fecha de actualización.

El resultado es predecible: nadie sabe si la caída es grande o pequeña, el pastel sugiere que Tecnología es “casi todo”, y el doble eje permite interpretar cualquier cruce como una crisis. El tablero se abre en el comité, se comenta durante dos minutos y se archiva.

### El dashboard bueno

El rediseño parte de tres preguntas y cinco visuales:

1. **Título-hallazgo**: “La venta cae 4.9% en 2026, pero el margen se mantiene; Tienda explica la mayor parte de la caída”.
2. **KPIs**: venta neta S/ 12.39 M, margen 34.7%, ticket promedio S/ 12,273, variación −4.9%.
3. **Línea mensual** con 2025 y 2026, misma escala, eje en cero y anotación en los meses de mayor caída.
4. **Barras de margen por categoría**, ordenadas, con etiquetas directas.
5. **Barras de variación por canal**: Tienda −15.0%, Corporativo −6.9%, Online −0.3%, Distribuidor +13.6%.
6. **Nota**: “Datos sintéticos del bootcamp. La variación es descriptiva; no implica causalidad”.

El tablero no oculta la caída ni la dramatiza. La historia está en el título, la evidencia en los visuales y la acción en la nota del comité. La diferencia no es la herramienta: es la curaduría.

## Narrativa: contexto, conflicto y resolución

Una narrativa de datos no es un cuento inventado. Es una secuencia que ayuda a interpretar evidencia. La estructura clásica de tres actos se adapta así:

| Acto | Función | Pregunta | Ejemplo |
|---|---|---|---|
| Contexto | Establecer lo esperado | ¿Qué debía pasar? | “En 2025 la venta acumulada a noviembre fue S/ 13.03 M y el margen 34.7%.” |
| Conflicto | Mostrar la tensión | ¿Qué cambió y por qué importa? | “En 2026 la venta cayó a S/ 12.39 M (−4.9%); Tienda cayó 15.0% y Corporativo 6.9%.” |
| Resolución | Proponer una acción | ¿Qué hacemos? | “Priorizar recuperación de Tienda, revisar descuentos y acelerar Distribuidor con control de margen.” |

La resolución debe ser proporcional a la evidencia. Si el análisis es descriptivo, la recomendación es una hipótesis a validar, no una orden. “Revisar la política de descuentos” es una acción razonable ante un margen estable con caída de venta; “despedir al gerente de Tienda” no lo es.

### Del dato a la frase

Un párrafo ejecutivo bien construido sigue esta secuencia:

1. **Observación**: cifra, periodo y comparación.
2. **Interpretación**: qué componente explica el cambio.
3. **Implicancia**: por qué importa para el negocio.
4. **Recomendación**: qué hacer, quién y cuándo.

Ejemplo:

> Entre enero y noviembre de 2026, Comercial Andina vendió S/ 12.39 M, 4.9% menos que en el mismo periodo de 2025 (S/ 13.03 M). El margen bruto se mantuvo en 34.7%, pero la caída se concentró en el canal Tienda (−15.0%) y en el segmento Corporativo (−6.9%), mientras Distribuidor creció 13.6%. La evidencia es descriptiva y proviene de datos sintéticos; antes de reasignar presupuesto conviene validar si la caída de Tienda responde a tráfico, surtido o precios. Se recomienda revisar la mezcla comercial y la política de descuentos —el descuento promedio fue 6.77%— con un piloto de cuatro semanas y seguimiento semanal de margen.

La frase final incluye responsable implícito, plazo y métrica de control. Eso la vuelve accionable.

## Informe ejecutivo

Un informe ejecutivo no es el dashboard impreso. Es un documento breve que interpreta y recomienda. Para un comité mensual, una estructura de una o dos páginas es suficiente:

| Sección | Extensión | Contenido |
|---|---|---|
| Encabezado | 2 líneas | Título-hallazgo, periodo, autor, fecha |
| Resumen ejecutivo | 1 párrafo | Situación, hallazgo principal, recomendación |
| Contexto | 1 párrafo | Objetivo, alcance, fuente y limitaciones |
| Hallazgos | 3 viñetas | Observación + evidencia + implicancia |
| Recomendaciones | 3 filas | Acción, responsable, plazo, indicador |
| Anexo | 1 página | Metodología, definiciones, tabla de datos |

El principio de la pirámide de Barbara Minto ayuda a ordenar: primero la respuesta, luego los argumentos, finalmente los detalles. El lector ejecutivo no quiere seguir el proceso de descubrimiento; quiere la conclusión y la evidencia que la sostiene.

### Plantilla de resumen ejecutivo

> **Situación.** [Qué se analizó y para qué].
>
> **Hallazgo.** [Cifra principal, periodo y comparación].
>
> **Causa probable.** [Componente que explica el cambio, con evidencia].
>
> **Riesgo.** [Qué pasa si no se actúa].
>
> **Recomendación.** [Acción concreta, responsable y plazo].
>
> **Métrica de seguimiento.** [Indicador y frecuencia].

## Especificación técnica del dashboard

Antes de construir, documentar el tablero como si fuera un producto:

| Componente | Definición |
|---|---|
| Nombre | Ventas y margen — Comité comercial |
| Audiencia | Gerencia comercial y dirección |
| Preguntas | Evolución, mezcla, canal, alerta |
| KPIs | Venta neta, margen %, ticket promedio, variación YoY |
| Grano | Mes × categoría × canal |
| Filtros | Periodo (últimos 24 meses), canal, categoría |
| Fuente | `fact_ventas`, `dim_fecha`, `dim_producto`, `dim_cliente` |
| Actualización | Semanal, lunes 8 a. m. |
| Seguridad | Rol de lectura para gerencia; datos agregados |
| Dueño | Analista comercial |
| Criterio de éxito | Usado en el comité; genera al menos una acción por mes |

## Medidas DAX para el tablero

```dax
Ventas Netas = SUM ( fact_ventas[venta_neta_pen] )

Margen Bruto = SUM ( fact_ventas[margen_bruto_pen] )

Margen % = DIVIDE ( [Margen Bruto], [Ventas Netas] )

Ticket Promedio =
DIVIDE ( [Ventas Netas], DISTINCTCOUNT ( fact_ventas[venta_id] ) )

Ventas Año Anterior =
CALCULATE ( [Ventas Netas], SAMEPERIODLASTYEAR ( dim_fecha[fecha] ) )

Variación YoY % =
DIVIDE ( [Ventas Netas] - [Ventas Año Anterior], [Ventas Año Anterior] )

Ventas YTD =
TOTALYTD ( [Ventas Netas], dim_fecha[fecha] )
```

Para comparar enero-noviembre de 2026 con enero-noviembre de 2025, la medida debe respetar el filtro de periodo. `SAMEPERIODLASTYEAR` funciona si el modelo tiene una tabla de fechas marcada y relaciones activas. Si el año está incompleto, conviene usar una comparación YTD explícita y no un total anual.

## Consulta SQL para alimentar el tablero

```sql
WITH ventas_mes AS (
    SELECT
        f.anio,
        f.mes,
        SUM(v.venta_neta_pen) AS venta_neta,
        SUM(v.margen_bruto_pen) AS margen_bruto,
        COUNT(DISTINCT v.venta_id) AS pedidos
    FROM fact_ventas v
    JOIN dim_fecha f ON f.fecha_key = v.fecha_key
    GROUP BY f.anio, f.mes
)
SELECT
    anio,
    mes,
    venta_neta,
    margen_bruto,
    margen_bruto / NULLIF(venta_neta, 0) AS margen_pct,
    venta_neta / NULLIF(pedidos, 0) AS ticket_promedio,
    LAG(venta_neta) OVER (PARTITION BY mes ORDER BY anio) AS venta_anio_anterior,
    venta_neta / NULLIF(LAG(venta_neta) OVER (PARTITION BY mes ORDER BY anio), 0) - 1 AS var_yoy
FROM ventas_mes
ORDER BY anio, mes;
```

La consulta devuelve una fila por mes y permite comparar el mismo mes entre años. Para el acumulado, se suma sobre el rango y se compara con el mismo rango del año anterior; no se debe comparar un año completo con un año en curso.

## Interactividad y rendimiento

La interactividad debe tener un propósito. Un filtro que no cambia ninguna decisión es ruido. Las funciones útiles son:

- **Filtros por periodo y segmento** con valores por defecto.
- **Drill-down** de categoría a subcategoría o de mes a día.
- **Tooltips** con la definición y el valor exacto.
- **Botones de reset** visibles.
- **Marcadores** para vistas predefinidas (resumen, detalle, alerta).
- **Drill-through** a una página de detalle con el contexto seleccionado.

El rendimiento también es parte de la experiencia. Un tablero que tarda diez segundos en abrir se abandona. Conviene reducir el número de visuales, usar agregaciones, evitar medidas costosas en tablas de alto grano y limitar los filtros que obligan a recalcular todo el modelo. En Power BI, revisar el tamaño del modelo, las relaciones y las medidas con `Performance Analyzer`; en Tableau, revisar el número de consultas y el uso de extractos.

## Accesibilidad y móvil

Un dashboard debe funcionar en el dispositivo donde se usa. En Perú es común revisar indicadores desde el celular, en reuniones o fuera de la oficina. Eso implica:

- Priorizar tres a cinco visuales en la vista móvil.
- Usar tarjetas de KPI apiladas y tipografía legible.
- Evitar tablas anchas y mapas con etiquetas diminutas.
- Incluir una versión resumida con los mismos filtros.
- Verificar contraste y navegación táctil.
- Proveer una tabla o exportación para quien no puede interpretar el visual.

La accesibilidad no es solo para personas con discapacidad. Un tablero claro funciona mejor en una pantalla pequeña, con mala iluminación o con poco tiempo.

## Checklist de calidad antes de publicar

| Verificación | Criterio |
|---|---|
| Propósito | Responde tres a cinco preguntas definidas |
| Título | Enuncia un hallazgo, no un tema |
| Contexto | Periodo, moneda, fuente y fecha visibles |
| KPIs | Fórmula, comparación y dirección del cambio |
| Gráficos | Tipo adecuado; ejes en cero; una escala por visual |
| Color | Paleta limitada, consistente y con contraste |
| Accesibilidad | Etiquetas, alt text, tabla alternativa, teclado |
| Interactividad | Filtros con default, reset y rendimiento aceptable |
| Narrativa | Contexto, conflicto, resolución y siguiente paso |
| Mantenimiento | Dueño, frecuencia y proceso de actualización |

## Errores frecuentes

- Construir el tablero antes de definir la decisión.
- Incluir todos los datos disponibles “por si acaso”.
- Usar el mismo tablero para directorio y operación.
- Ocultar los filtros aplicados o no ofrecer un reset.
- Poner veinte KPIs sin jerarquía.
- Escribir títulos descriptivos en lugar de conclusiones.
- Confundir un dashboard con un informe: el dashboard no reemplaza la interpretación.
- Presentar la variación sin base de comparación.
- Atribuir causalidad a una caída observada en un corte transversal.
- Publicar sin revisar actualización, seguridad y permisos.

## Buenas prácticas

- Diseñar el wireframe en papel antes de la herramienta.
- Empezar por la pregunta y el KPI, no por el visual.
- Usar una sola historia por pantalla.
- Escribir el título después de conocer el hallazgo.
- Reducir la paleta y aumentar el espacio en blanco.
- Probar con un usuario real y pedirle que explique lo que ve.
- Documentar definiciones y limitaciones en una página de metodología.
- Versionar el tablero y registrar cambios.
- Medir el uso: visitas, filtros aplicados, tiempo en pantalla.
- Cerrar el ciclo: registrar qué acción se tomó después de mirar el tablero.

## Limitaciones

Un dashboard es una representación parcial y fechada. No captura el contexto competitivo, la calidad del dato ni las decisiones políticas de la organización. La narrativa puede iluminar o manipular: seleccionar un periodo conveniente, omitir una categoría o usar una escala truncada son formas de sesgo. El analista tiene una responsabilidad ética: mostrar la evidencia que contradice la historia, no solo la que la confirma. Los datos sintéticos del bootcamp sirven para practicar el diseño, pero las conclusiones del caso no deben extrapolarse a una empresa real. Finalmente, el impacto de un tablero depende de que alguien lo use y actúe; sin adopción, es solo un entregable.

## Referencias

- Microsoft. *Power BI documentation*. https://learn.microsoft.com/power-bi/ (consultado 2026-12-12).
- Microsoft. *DAX documentation*. https://learn.microsoft.com/dax/ (consultado 2026-12-12).
- Microsoft. *Power BI guidance*. https://learn.microsoft.com/power-bi/guidance/ (consultado 2026-12-12).
- W3C. *WCAG 2.2 Quick Reference*. https://www.w3.org/WAI/WCAG22/quickref/ (consultado 2026-12-12).
- Storytelling with Data. *Resources*. https://www.storytellingwithdata.com/ (consultado 2026-12-12).
- Financial Times. *Visual Vocabulary*. https://github.com/Financial-Times/chart-doctor/tree/main/visual-vocabulary (consultado 2026-12-12).
- Minto, B. (2008). *The Pyramid Principle: Logic in Writing and Thinking*. Pearson.
- Knaflic, C. N. (2015). *Storytelling with Data*. Wiley.
