# Tableau, Looker y Qlik

> Tres herramientas, tres filosofías: Tableau visualiza, Looker modela, Qlik asocia. Entender la filosofía evita trasladar recetas de una a otra sin criterio.

---

## 1. Tableau

### Filosofía

Exploración visual rápida. El usuario arrastra campos y construye visuales; el cálculo se hace con fórmulas propias.

### Conceptos

- **Workbook:** archivo.
- **Data source:** conexión.
- **Worksheet:** visual.
- **Dashboard:** composición.
- **Extract:** copia optimizada.
- **Live connection:** consulta directa.

### Cálculos

```tableau
// Margen %
SUM([Margen Bruto]) / SUM([Venta Neta])

// Variación YoY
(SUM([Venta Neta]) - LOOKUP(SUM([Venta Neta]), -12))
/ LOOKUP(SUM([Venta Neta]), -12)

// Clasificación
IF [Venta Neta] >= 10000 THEN "Alta"
ELSEIF [Venta Neta] >= 3000 THEN "Media"
ELSE "Baja"
END
```

### Fortalezas

- Visualización de alto nivel.
- Exploración interactiva.
- Comunidad y recursos.
- Tableau Public para portafolio.

### Límites

- Licencia de pago para uso profesional.
- Modelo semántico menos centralizado que Looker.
- Rendimiento depende del diseño de la fuente.

---

## 2. Looker

### Filosofía

Modelado semántico centralizado con LookML. Las definiciones viven en código versionado; los usuarios exploran sin escribir SQL.

### LookML

```lookml
view: ventas {
  sql_table_name: public.ventas ;;

  dimension: venta_id {
    primary_key: yes
    sql: ${TABLE}.venta_id ;;
  }

  dimension: canal {
    type: string
    sql: ${TABLE}.canal ;;
  }

  measure: venta_neta {
    type: sum
    sql: ${TABLE}.venta_neta_pen ;;
    value_format_name: decimal_2
  }

  measure: margen_pct {
    type: number
    sql: 1.0 * ${margen_bruto} / NULLIF(${venta_neta}, 0) ;;
    value_format_name: percent_2
  }
}
```

### Fortalezas

- Una sola definición para toda la organización.
- Gobierno y versionado.
- Métricas consistentes.
- Integración con BigQuery, Snowflake, Redshift.

### Límites

- Requiere equipo de modelado.
- Costo de plataforma.
- Curva de aprendizaje de LookML.
- Menos ágil para exploración ad hoc.

---

## 3. Qlik

### Filosofía

Modelo asociativo: el usuario explora relaciones entre campos sin escribir consultas. Qlik Sense es la versión moderna.

### Conceptos

- **App:** aplicación.
- **Sheet:** hoja.
- **Associations:** relaciones.
- **Expressions:** cálculos.
- **Script:** carga de datos.

### Expresiones

```qlik
// Margen %
Sum([Margen Bruto]) / Sum([Venta Neta])

// Acumulado
RangeSum(Above(Sum([Venta Neta]), 0, RowNo()))

// Variación
(Sum([Venta Neta]) - Above(Sum([Venta Neta])))
/ Above(Sum([Venta Neta]))
```

### Fortalezas

- Motor asociativo potente.
- Exploración libre.
- Buen rendimiento en memoria.
- Gobierno con Qlik Cloud.

### Límites

- Licenciamiento complejo.
- Curva de aprendizaje.
- Ecosistema más pequeño que Power BI/Tableau.

---

## 4. Comparación

| Criterio | Tableau | Looker | Qlik |
|---|---|---|---|
| Fuerte en | Visualización | Modelado semántico | Asociación |
| Cálculo | Fórmulas | LookML + SQL | Expresiones |
| Gobierno | Medio | Alto | Medio-alto |
| Curva | Media | Media-alta | Media |
| Nube | Tableau Cloud | Looker (Google Cloud) | Qlik Cloud |
| Prueba gratuita | Tableau Public / trial | Trial | Trial |
| Precio | Por usuario | Por usuario/plataforma | Por usuario/capacidad |

Verifica precios y condiciones en las fuentes oficiales. Los planes cambian.

---

## 5. Cómo trasladar un dashboard

### De Power BI a Tableau

| Power BI | Tableau |
|---|---|
| Medida DAX | Cálculo |
| Tabla calendario | Fuente de fechas |
| Segmentación | Filtro |
| Relación | Join en la fuente o relación lógica |
| RLS | Filtros de usuario / permisos |

### De Power BI a Looker

| Power BI | Looker |
|---|---|
| Modelo tabular | Views y Explores |
| Medida DAX | Measure en LookML |
| Relación | Join en LookML |
| RLS | Access filters |
| Actualización | Persistencia / PDT |

### De Power BI a Metabase

| Power BI | Metabase |
|---|---|
| Modelo | Dataset |
| Medida | Métrica |
| Visual | Pregunta |
| Dashboard | Dashboard |
| RLS | Permisos y sandbox (planes de pago) |

---

## 6. Elección según contexto

### Pyme con presupuesto bajo

- Looker Studio o Metabase.
- Power BI si ya usa Microsoft 365.
- Prioriza bajo mantenimiento.

### Empresa mediana con gobierno

- Power BI o Tableau.
- Looker si hay equipo de datos y foco en consistencia.

### Gran empresa con almacén cloud

- Looker, Tableau, Power BI Premium/Fabric.
- Evaluar TCO y soporte.

### Equipo técnico open source

- Superset o Metabase.
- Requiere administración.

---

## 7. Práctica

1. Crea una cuenta gratuita de Tableau Public (si está disponible en tu país).
2. Conecta `ventas.csv`.
3. Construye un gráfico de ventas por mes y canal.
4. Crea un cálculo de margen %.
5. Documenta tres diferencias con Power BI.
6. Repite el ejercicio en Looker Studio.
7. Compara esfuerzo y resultado.

No publiques datos personales. Usa los datos sintéticos.

---

## 8. Errores frecuentes

- Comparar herramientas sin probarlas.
- Ignorar el costo de gobierno.
- Trasladar DAX literalmente a otra herramienta.
- Suponer que la versión gratuita permite todo.
- No revisar límites de conectores.
- Elegir por moda.
- No documentar la decisión.

---

## 9. Referencias

- Tableau. *Documentation*. <https://help.tableau.com/>
- Tableau. *Pricing*. <https://www.tableau.com/pricing>
- Google Cloud. *Looker documentation*. <https://cloud.google.com/looker/docs>
- Qlik. *Documentation*. <https://help.qlik.com/>
- Qlik. *Pricing*. <https://www.qlik.com/us/pricing>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [02-open-source-metabase-superset.md](02-open-source-metabase-superset.md)
