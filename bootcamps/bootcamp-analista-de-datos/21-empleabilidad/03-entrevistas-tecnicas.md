# Entrevistas técnicas y de negocio

> La entrevista no evalúa si memorizaste sintaxis: evalúa si puedes pensar, comunicar y resolver con las herramientas disponibles.

---

## 1. Etapas típicas

| Etapa | Qué evalúa |
|---|---|
| Filtro RRHH | Fit, motivación, expectativa |
| Prueba técnica | SQL, Excel, Python, lógica |
| Caso de negocio | Estructura, KPIs, comunicación |
| Entrevista con manager | Experiencia, criterio, trabajo en equipo |
| Cultural | Valores, colaboración |
| Oferta | Negociación |

---

## 2. SQL

### Temas frecuentes

- SELECT, WHERE, ORDER BY.
- JOIN (INNER, LEFT).
- GROUP BY, HAVING.
- Subconsultas.
- CTE.
- Funciones de ventana.
- NULL.
- Duplicados.

### Ejemplo

```sql
-- Top 3 clientes por ventas en 2026
WITH ventas_cliente AS (
    SELECT
        cliente_id,
        SUM(venta_neta_pen) AS ventas
    FROM ventas
    WHERE fecha >= DATE '2026-01-01'
      AND fecha < DATE '2027-01-01'
    GROUP BY cliente_id
),
ranking AS (
    SELECT
        cliente_id,
        ventas,
        ROW_NUMBER() OVER (ORDER BY ventas DESC) AS rn
    FROM ventas_cliente
)
SELECT cliente_id, ventas
FROM ranking
WHERE rn <= 3;
```

### Cómo practicar

- Escribe la consulta en papel.
- Explica el grano.
- Prueba en PostgreSQL.
- Revisa NULL y duplicados.
- Menciona rendimiento.

### Errores

- `SELECT *`.
- Olvidar `GROUP BY`.
- Filtrar después de agregar.
- Confundir `WHERE` y `HAVING`.
- No validar duplicados en joins.

---

## 3. Excel

### Temas

- BUSCARV/XLOOKUP.
- SUMIFS, COUNTIFS.
- Tablas dinámicas.
- Power Query.
- Limpieza.
- Validación.

### Caso

"Tienes ventas por vendedor y quieres el top 5 por margen". Explica tabla dinámica, medida calculada y validación.

---

## 4. Power BI

### Temas

- Modelo estrella.
- Relaciones.
- Medidas vs columnas.
- CALCULATE.
- Time intelligence.
- RLS.
- Rendimiento.

### Preguntas

- "¿Por qué una medida da distinto en una tabla?"
- "¿Cómo calcularías YoY?"
- "¿Qué hace CALCULATE?"
- "¿Cómo probarías RLS?"
- "¿Qué harías si el reporte está lento?"

### Ejemplo de medida

```dax
Ventas YoY % :=
VAR Actual = [Ventas]
VAR Anterior = CALCULATE([Ventas], SAMEPERIODLASTYEAR(DimFecha[Date]))
RETURN DIVIDE(Actual - Anterior, Anterior)
```

---

## 5. Python

### Temas

- pandas: lectura, filtro, groupby, merge.
- Tipos y nulos.
- Fechas.
- Visualización.
- APIs.
- Validaciones.

### Ejemplo

```python
import pandas as pd

ventas = pd.read_csv("ventas.csv", parse_dates=["fecha"])
resumen = (
    ventas.groupby("canal", as_index=False)
    .agg(ventas=("venta_neta_pen", "sum"),
         margen=("margen_bruto_pen", "sum"))
)
resumen["margen_pct"] = resumen["margen"] / resumen["ventas"]
print(resumen.sort_values("ventas", ascending=False))
```

### Preguntas

- "¿Cómo validas un merge?"
- "¿Cómo tratas nulos?"
- "¿Cómo automatizas un reporte?"
- "¿Qué harías si el archivo pesa 5 GB?"

---

## 6. Casos de negocio

### Estructura

1. Clarifica el objetivo.
2. Pregunta por datos y restricciones.
3. Define métricas.
4. Propón análisis.
5. Interpreta.
6. Recomienda.
7. Declara limitaciones.

### Ejemplo

"Las ventas cayeron 10 % este mes. ¿Qué harías?"

**Respuesta estructurada:**

- ¿Es caída real o de medición?
- ¿En qué segmentos?
- ¿Precio, volumen o mix?
- ¿Competencia, estacionalidad, campaña?
- ¿Qué datos necesito?
- ¿Qué acción?

No saltes a la conclusión.

---

## 7. Preguntas de comportamiento (STAR)

### STAR

- **Situación.**
- **Tarea.**
- **Acción.**
- **Resultado.**

### Ejemplo

> "En un proyecto de bootcamp (S), debía analizar ventas con datos incompletos (T). Validé duplicados, documenté supuestos y comparé totales contra la fuente (A). Entregué el informe con limitaciones y la gerencia ficticia pudo priorizar dos categorías (R)."

### Preguntas

- "Cuéntame un error y qué aprendiste".
- "¿Cómo manejaste un conflicto?"
- "¿Cómo priorizaste cuando todo era urgente?"
- "¿Cómo explicaste algo técnico a alguien no técnico?"

---

## 8. Preguntas para hacer

- ¿Cómo se mide el éxito del rol?
- ¿Qué herramientas usan?
- ¿Cómo es el equipo?
- ¿Cuál es el mayor reto del área?
- ¿Cómo se toman las decisiones?
- ¿Qué esperan en los primeros 90 días?
- ¿Cómo es el proceso de feedback?

No preguntes solo por beneficios en la primera entrevista.

---

## 9. Prueba técnica en vivo

### Consejos

- Piensa en voz alta.
- Aclara supuestos.
- Empieza simple.
- Prueba con un ejemplo.
- Revisa casos límite.
- Si te trabas, explica tu razonamiento.
- No te quedes en silencio.

### Si no sabes

> "No recuerdo la sintaxis exacta, pero la lógica sería... ¿Puedo consultar la documentación?"

La honestidad y el método valen más que la memorización.

---

## 10. Preparación

### Plan de 4 semanas

| Semana | Actividad |
|---|---|
| 1 | 20 consultas SQL + 10 preguntas de Excel |
| 2 | 10 medidas DAX + 5 casos de negocio |
| 3 | 5 ejercicios de pandas + proyecto |
| 4 | Simulacros completos + preguntas STAR |

### Simulacro

- Graba la respuesta.
- Cronometra.
- Pide feedback.
- Corrige.

---

## 11. Errores frecuentes

- No aclarar el problema.
- Escribir SQL sin explicar.
- Inventar experiencia.
- Hablar mal de otros.
- No preguntar nada.
- Llegar tarde.
- No investigar la empresa.
- Exagerar resultados.
- No reconocer límites.
- Discutir con el entrevistador.

---

## 12. Ejercicio

1. Resuelve 10 consultas SQL cronometradas.
2. Explica un proyecto en 3 minutos.
3. Responde 5 preguntas STAR.
4. Haz un caso de negocio en 15 minutos.
5. Prepara 5 preguntas para el entrevistador.
6. Simula con un compañero.
7. Corrige.

---

## 13. Referencias

- SQLBolt. <https://sqlbolt.com/>
- LeetCode. *Database*. <https://leetcode.com/problemset/database/>
- StrataScratch. <https://www.stratascratch.com/>
- HackerRank. *SQL*. <https://www.hackerrank.com/domains/sql>
- Microsoft Learn. *DAX*. <https://learn.microsoft.com/en-us/dax/>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [02-portafolio-github.md](02-portafolio-github.md) · **Siguiente:** [04-busqueda-laboral-peru.md](04-busqueda-laboral-peru.md)
