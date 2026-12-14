# Defensa del proyecto — preparación para entrevistas

**Uso:** este documento no es un examen. Es un conjunto de preguntas frecuentes con respuestas modelo para ensayar en voz alta y adaptar a tu experiencia.
**Proyecto:** Caso final Andes Retail (datos sintéticos).
**Duración sugerida:** 45-60 minutos de preparación por bloque.

---

## 1. Pitch de 60 segundos

> "Construí un caso integrado de analista de datos para una empresa retail ficticia, Andes Retail. Partí de 6 500 ventas, 80 clientes, presupuesto, gastos, campañas e inventario. El objetivo era explicar por qué las ventas caían 4,92 % mientras el margen porcentual se mantenía. Descubrí que la caída era de volumen y mix: Servicios y Mobiliario, las categorías de mayor margen, cayeron más que Tecnología. También identifiqué 17 clientes en riesgo por S/ 3,04 M y un ROAS desigual por canal. Entregué un plan de 90 días y documenté tres límites: el gasto sintético no está calibrado, no hay stock inicial y la atribución no es causal. Lo que demuestro no es solo SQL o Power BI: demuestro criterio para decidir y para decir qué no se puede concluir."

**Por qué funciona:**

- Empieza con el problema, no con la herramienta.
- Da cifras verificables.
- Reconoce límites.
- Cierra con una decisión.

---

## 2. Preguntas de negocio

### 2.1 "Cuéntame el proyecto de principio a fin"

**Respuesta modelo:**

1. **Contexto:** cuatro áreas con cifras distintas; gerencia necesita un diagnóstico.
2. **Datos:** 6 500 ventas, 80 clientes, 24 productos, 700 gastos, 700 presupuestos, 1 800 movimientos.
3. **Calidad:** reconcilié S/ 40 550 916,45 de venta y S/ 14 007 125,30 de margen; 0 incidencias estructurales.
4. **Análisis:** comparación YTD, mix por categoría, RFM, ROAS, presupuesto e inventario.
5. **Hallazgo:** caída de volumen con mix hacia Tecnología; 17 clientes en riesgo; marketing desigual; datos incompletos.
6. **Recomendación:** plan de 90 días con seis iniciativas.
7. **Límites:** gasto no calibrado, sin stock inicial, atribución declarada.

**Por qué funciona:** demuestra orden, no memorización.

### 2.2 "¿Cuál fue el hallazgo principal?"

**Respuesta modelo:**

> "La caída de 4,92 % en ventas no vino de una pérdida de margen unitario: el margen porcentual quedó en 34,67 %. Vino de menos órdenes, menos unidades y un mix que se movió hacia Tecnología, la categoría de menor margen. Servicios cayó 9,66 % y Mobiliario 5,55 %, más que Tecnología. Eso empeora la mezcla. La palanca no es bajar precios, sino recuperar volumen rentable y retener clientes."

### 2.3 "¿Qué harías en los primeros 30 días?"

**Respuesta modelo:**

> "Tres frentes: datos, clientes y control. En datos, auditar la calibración del gasto, corregir `fecha_alta` y cargar stock inicial. En clientes, contactar a los 17 en riesgo y definir una oferta. En control, publicar el tablero con los 12 controles y RLS. No empezaría con un recorte general ni con un rediseño total del data warehouse."

### 2.4 "¿Cómo priorizaste las recomendaciones?"

**Respuesta modelo:**

> "Usé tres criterios: impacto económico, esfuerzo y evidencia. Retención tiene impacto alto y evidencia directa (S/ 3,04 M en riesgo). Reasignar marketing es bajo esfuerzo y tiene un piloto medible. Mejorar mix es alto impacto pero alto esfuerzo. Auditar gasto es habilitador: sin dato confiable no se puede concluir rentabilidad. No prioricé por lo que era más divertido técnicamente."

### 2.5 "¿Qué harías si la gerencia te pide recortar 10 % del gasto?"

**Respuesta modelo:**

> "Primero preguntaría qué gasto y con qué evidencia. El resultado operativo calculado no es confiable porque el gasto sintético no está calibrado. Revisaría las cuentas de mayor peso —Sueldos, Alquiler, Publicidad— y buscaría eficiencias específicas, no un recorte lineal. Un recorte lineal puede destruir capacidad comercial o de servicio. Propondría un análisis por centro de costo y un piloto antes de escalar."

---

## 3. Preguntas de datos y método

### 3.1 "¿Cómo validaste los datos?"

**Respuesta modelo:**

> "Tres capas. Primero, estructural: duplicados, claves huérfanas, tipos, fechas y rangos. Segundo, reconciliación: venta neta y margen contra totales de control con tolerancia de S/ 0,05. Tercero, semántica: revisé si las variables significaban lo que parecían. Ahí encontré que 41 de 80 clientes tenían `fecha_alta` posterior a su primera compra, que 303 movimientos de inventario eran servicios y que faltaba stock inicial. La calidad estructural era buena; la semántica no."

### 3.2 "¿Qué es calidad de datos para ti?"

**Respuesta modelo:**

> "No es solo que no haya nulos. Es que el dato sea completo, consistente, oportuno, válido y **semánticamente correcto**. Un campo puede estar 100 % lleno y aun así ser inútil si su definición no coincide con el proceso. En este caso, `fecha_alta` estaba llena pero no representaba la adquisición real."

### 3.3 "¿Cómo evitas conclusiones falsas?"

**Respuesta modelo:**

> "Separando dato, interpretación y recomendación. Si el gasto no está calibrado, no concluyo pérdida. Si no hay stock inicial, no concluyo quiebre. Si la atribución es declarada, no concluyo causalidad. Documento la limitación en el informe y en el tablero. Es mejor decir 'no se puede concluir' que inventar una historia."

### 3.4 "¿Por qué usaste YTD y no el año completo?"

**Respuesta modelo:**

> "Porque 2026 solo tiene enero a noviembre. Comparar 11 meses contra 12 infla artificialmente la caída. Usé enero-noviembre de ambos años. Para el análisis anual, 2024 y 2025 están completos; 2026 se presenta como YTD."

### 3.5 "¿Qué harías con datos faltantes?"

**Respuesta modelo:**

> "Depende del mecanismo. Si falta al azar y es poco, imputaría con mediana o modelo simple, documentando. Si falta por un proceso —por ejemplo, stock inicial no cargado—, no imputaría: corregiría el proceso. Imputar un stock inicial inventado sería peor que declarar la limitación."

---

## 4. Preguntas técnicas de SQL

### 4.1 "¿Qué diferencia hay entre WHERE y HAVING?"

**Respuesta modelo:**

> "`WHERE` filtra filas antes de agregar; `HAVING` filtra grupos después de `GROUP BY`. Si quiero clientes con más de 5 órdenes, uso `HAVING COUNT(*) > 5`. Si quiero solo ventas de 2026, uso `WHERE fecha >= '2026-01-01'`."

### 4.2 "¿Cómo calculas una variación YoY?"

**Respuesta modelo:**

```sql
WITH anual AS (
    SELECT EXTRACT(YEAR FROM fecha) AS anio,
           SUM(venta_neta_pen) AS ventas
    FROM ventas
    GROUP BY 1
)
SELECT anio, ventas,
       ventas / LAG(ventas) OVER (ORDER BY anio) - 1 AS variacion
FROM anual
ORDER BY anio;
```

> "Uso `LAG` para traer el año anterior. Si comparo YTD, filtro meses 1-11 en ambos años."

### 4.3 "¿Qué es una función de ventana y cuándo la usas?"

**Respuesta modelo:**

> "Calcula sobre un conjunto de filas sin colapsarlas. La uso para ranking (`RANK`), acumulados (`SUM OVER`), comparación con el periodo anterior (`LAG`) y participación sobre el total. Es distinta de `GROUP BY`, que devuelve una fila por grupo."

### 4.4 "¿Cómo detectas duplicados?"

**Respuesta modelo:**

```sql
SELECT venta_id, linea, COUNT(*)
FROM ventas
GROUP BY venta_id, linea
HAVING COUNT(*) > 1;
```

> "En el caso, la clave era `venta_id + linea`; no basta `venta_id` porque una orden tiene varias líneas."

### 4.5 "¿Cómo optimizarías una consulta lenta?"

**Respuesta modelo:**

> "Primero mido con `EXPLAIN ANALYZE`. Reviso si hay escaneo secuencial, índices ausentes, filtros no sargables, funciones sobre columnas indexadas o joins mal estimados. Luego pruebo índices, reescribo con CTE o filtro temprano. No agrego índices a ciegas: cada índice tiene costo de escritura."

### 4.6 "¿Qué es una CTE y cuándo no usarla?"

**Respuesta modelo:**

> "Una CTE es una consulta con nombre que se puede reutilizar. Mejora legibilidad y permite dividir lógica. No la usaría para materializar grandes volúmenes sin necesidad, ni para reemplazar una vista cuando el problema es de modelado. En PostgreSQL moderno muchas CTE se inlinean, pero conviene medir."

---

## 5. Preguntas técnicas de Python

### 5.1 "¿Cómo cargas y validas un CSV?"

**Respuesta modelo:**

> "Con `pandas.read_csv`, tipos explícitos y `parse_dates`. Luego valido columnas requeridas, nulos, duplicados, claves huérfanas y totales. En el proyecto, si la venta o el margen no coinciden con el control, el script falla con código distinto de cero. No publico un resultado parcial."

### 5.2 "¿Qué diferencia hay entre merge, join y concat?"

**Respuesta modelo:**

> "`merge` combina por columnas clave, como un JOIN de SQL. `join` de pandas usa el índice por defecto. `concat` apila filas o columnas sin buscar claves. Para ventas con clientes, usaría `merge` por `cliente_id`."

### 5.3 "¿Cómo evitas el problema de los promedios de promedios?"

**Respuesta modelo:**

> "Calculo el ratio sobre los totales, no el promedio de ratios. Por ejemplo, margen % = suma de margen / suma de ventas. Si agrupo por mes y luego promedio los márgenes mensuales, estoy dando el mismo peso a meses de distinto volumen. Eso es un error frecuente."

### 5.4 "¿Qué es idempotencia en un pipeline?"

**Respuesta modelo:**

> "Es que ejecutar el proceso dos veces con los mismos insumos produzca el mismo resultado, sin duplicar datos. En el proyecto, cada ejecución recrea la base SQLite y sobrescribe las salidas. En producción usaría `MERGE` o cargas incrementales con claves."

### 5.5 "¿Cómo manejarías un archivo corrupto?"

**Respuesta modelo:**

> "Fallo rápido con un mensaje claro, registro el error y no publico marts. Si es un problema de encoding, lo detecto al leer. Si es una columna faltante, valido el contrato antes de transformar. La prioridad es no enviar un reporte incorrecto a gerencia."

---

## 6. Preguntas de BI y modelado

### 6.1 "¿Por qué un esquema estrella y no normalizado?"

**Respuesta modelo:**

> "Porque el objetivo es analizar, no transaccionar. Un esquema estrella reduce joins, hace el modelo predecible y facilita que Power BI filtre bien. La normalización es útil para el OLTP; para analítica, la simplicidad y el rendimiento importan más."

### 6.2 "¿Qué es la granularidad de un hecho?"

**Respuesta modelo:**

> "Es qué representa una fila. En `fact_ventas`, una línea de venta. En `fact_presupuesto`, un registro año-mes-área-cuenta. Si la granularidad no está definida, las sumas se duplican o se pierden. Es la primera pregunta que hago antes de modelar."

### 6.3 "¿Cómo funciona RLS?"

**Respuesta modelo:**

> "En Power BI, defino un rol con una expresión DAX que filtra una dimensión; el filtro se propaga a los hechos. En el caso, `dim_cliente` se filtra por departamento usando el correo del usuario. Si el usuario no está registrado, no ve filas. Lo probé con 'Ver como rol'. RLS no protege exportaciones ni capturas, así que se complementa con permisos de workspace y gobierno."

### 6.4 "¿Qué es una medida y en qué se diferencia de una columna calculada?"

**Respuesta modelo:**

> "Una medida se evalúa en el contexto de filtro y no ocupa espacio en el modelo; una columna calculada se materializa fila por fila. Para ratios y agregaciones uso medidas. Para atributos que necesito filtrar o relacionar, una columna calculada o, mejor, transformarla en Power Query."

### 6.5 "¿Cómo evitas un modelo many-to-many?"

**Respuesta modelo:**

> "Con dimensiones conformadas y hechos al grano correcto. Si dos hechos necesitan combinarse, no los relaciono directamente: los comparo a través de dimensiones comunes (tiempo, área). Si hay un many-to-many real, lo modelo con una tabla puente y reglas explícitas, no con una relación ambigua."

### 6.6 "¿Qué es Direct Lake y cuándo lo usarías?"

**Respuesta modelo:**

> "Es un modo de Fabric que lee Delta Parquet en OneLake sin importar todo el modelo, con rendimiento cercano a Import. Lo consideraría si la empresa ya está en Fabric, los datos están en OneLake y el volumen justifica evitar duplicación. No lo elegiría para 6 500 filas: Import es más simple."

---

## 7. Preguntas de negocio y comunicación

### 7.1 "¿Cómo presentarías esto a un gerente no técnico?"

**Respuesta modelo:**

> "Con tres mensajes: qué pasó, por qué importa y qué hacer. No mostraría el modelo estrella ni DAX. Mostraría una línea de ventas, una tabla de categorías y una lista de seis acciones con responsable y plazo. Cerraría con los límites: no podemos concluir pérdida ni quiebre con los datos actuales."

### 7.2 "¿Qué haces si el gerente no está de acuerdo?"

**Respuesta modelo:**

> "Escucho la objeción y la convierto en una pregunta verificable. Si dice 'la caída es por precio', propongo mirar ticket, descuento y volumen por categoría. Si dice 'el mercado está mal', busco datos externos o comparo con el histórico. No defiendo mi narrativa; defiendo la evidencia."

### 7.3 "¿Cómo priorizas cuando todo es urgente?"

**Respuesta modelo:**

> "Por impacto, esfuerzo y riesgo. Impacto económico, número de usuarios afectados y costo de no hacerlo. Si dos iniciativas compiten, prefiero la que genera aprendizaje rápido y reversible. En el caso, retención y auditoría de datos van primero porque habilitan decisiones posteriores."

### 7.4 "¿Qué harías si no tienes datos?"

**Respuesta modelo:**

> "Primero definiría qué decisión se necesita y qué dato mínimo la habilitaría. Luego buscaría una fuente alternativa, una muestra o un proxy. Si no hay dato, diría que no se puede decidir con evidencia y propondría cómo obtenerlo. No inventaría."

---

## 8. Preguntas conductuales

### 8.1 "Cuéntame un error que hayas cometido en un análisis"

**Respuesta modelo:**

> "Al inicio interpreté el resultado operativo negativo como un hallazgo de negocio. Luego vi que el gasto sintético no estaba calibrado con la escala de ventas. El error fue no cuestionar la generación del dato. Lo corregí documentando la limitación y eliminando la conclusión de pérdida. Aprendí a revisar la calibración antes de interpretar."

### 8.2 "¿Cómo manejas un plazo ajustado?"

**Respuesta modelo:**

> "Defino el mínimo entregable que responde la pregunta, negocio el alcance y automatizo lo repetible. En el caso, prioricé el diagnóstico de ventas y margen; el análisis de cohortes quedó como limitación porque solo había cuatro cohortes. Es mejor entregar una respuesta sólida y declarar lo que falta que entregar todo a medias."

### 8.3 "¿Cómo trabajas con alguien que no confía en los datos?"

**Respuesta modelo:**

> "Le muestro el linaje y la reconciliación. Le pido que revise un caso puntual conmigo. Si encuentra una diferencia, la investigo y la documento. La confianza no se gana con un dashboard; se gana con trazabilidad y consistencia."

### 8.4 "¿Por qué deberíamos contratarte?"

**Respuesta modelo:**

> "Porque no solo ejecuto consultas: entiendo el negocio, documento supuestos, detecto cuándo el dato no permite concluir y comunico con claridad. Este proyecto demuestra que puedo llevar un caso de datos desde la calidad hasta la recomendación, y que puedo defender las limitaciones sin esconderlas."

---

## 9. Preguntas que tú deberías hacer

Al final de la entrevista, pregunta:

1. ¿Cuál es el mayor problema de datos que enfrenta el equipo hoy?
2. ¿Cómo se mide el éxito de un analista en los primeros 90 días?
3. ¿Qué herramientas usan y qué decisiones dependen de sus reportes?
4. ¿Cómo se gobiernan los accesos y la calidad?
5. ¿Qué esperan que aprenda en los primeros seis meses?

**Por qué funciona:** demuestra interés por el negocio, no solo por el puesto.

---

## 10. Checklist antes de la entrevista

- [ ] Puedo explicar el proyecto en 60 segundos.
- [ ] Sé de memoria las cinco cifras clave.
- [ ] Puedo dibujar el modelo estrella en una hoja.
- [ ] Puedo explicar una consulta SQL con funciones de ventana.
- [ ] Puedo explicar una validación en Python.
- [ ] Puedo explicar RLS y sus límites.
- [ ] Tengo una respuesta honesta para "¿qué no pudiste concluir?".
- [ ] Tengo tres preguntas para el entrevistador.
- [ ] Mi repositorio está público y sin datos sensibles.
- [ ] Mi CV coincide con lo que puedo defender.

---

**Volver:** [README del proyecto](../README.md) · **Informe:** [informe-final.md](informe-final.md) · **Presentación:** [presentacion.md](presentacion.md)
