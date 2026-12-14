# IA como copiloto del analista

> La IA es útil cuando reduce el tiempo de tareas acotadas y verificables. Es peligrosa cuando reemplaza el juicio en tareas ambiguas o sensibles.

---

## 1. Casos de uso por etapa

| Etapa | Uso de IA | Nivel de riesgo |
|---|---|---|
| Entender el problema | Explicar conceptos, generar preguntas | Bajo |
| Explorar datos | Sugerir código de perfilado | Medio |
| Limpiar | Generar reglas, explicar errores | Medio |
| SQL | Borrador de consultas | Medio |
| Python | Funciones, tests, depuración | Medio |
| Visualización | Sugerir gráficos, títulos | Bajo |
| Documentación | Borradores, resúmenes | Bajo |
| Presentación | Estructura, narrativa | Bajo |
| Decisiones | No delegar | Alto |

---

## 2. Exploración de datos

### Prompt útil

```text
Tengo un CSV con estas columnas: [lista].
Escribe un script de pandas que:
1. Muestre shape, tipos y nulos.
2. Calcule estadísticas descriptivas de las columnas numéricas.
3. Detecte duplicados por (venta_id, linea).
4. Imprima las categorías de canal con su frecuencia.
No modifiques el archivo original.
```

### Verificación

- Ejecutar.
- Revisar que las columnas existan.
- Confirmar que no borra datos.
- Revisar nulos y tipos.

---

## 3. SQL

### Prompt con contexto

```text
Motor: PostgreSQL 16.
Tablas:
- ventas(venta_id, linea, fecha, cliente_id, producto_id, canal, cantidad, venta_neta_pen, margen_bruto_pen)
- clientes(cliente_id, segmento, departamento)
Tarea: margen porcentual por departamento para 2026, solo departamentos con más de 100 pedidos.
Restricciones: usa CTE, NULLIF para división, no SELECT *, ordena por margen descendente.
```

### Verificación

```sql
-- Total de control
SELECT SUM(venta_neta_pen), SUM(margen_bruto_pen) FROM ventas;
```

Compara el resultado de la consulta generada con una consulta escrita por ti. Revisa:

- Filtros de fecha.
- Joins y duplicados.
- División por cero.
- Redondeos.
- Orden.

### Errores típicos de la IA en SQL

- Inventar columnas.
- Usar sintaxis de otro motor.
- Olvidar `GROUP BY`.
- Duplicar filas con joins.
- Usar `COUNT(*)` en lugar de `COUNT(DISTINCT ...)`.
- Filtrar después de agregar.

---

## 4. Python y pandas

### Prompt

```text
Escribe una función en Python 3.12 con pandas que:
- Lea datasets/raw/ventas.csv con parse_dates=["fecha"].
- Valide que no haya duplicados en (venta_id, linea).
- Calcule ventas y margen por mes y canal.
- Devuelva un DataFrame ordenado.
Incluye docstring, type hints y un bloque if __name__ == "__main__".
No uses variables globales.
```

### Verificación

- Ejecutar con el dataset real.
- Revisar tipos.
- Comparar totales.
- Probar con un subconjunto.
- Revisar casos límite (vacío, nulos).

---

## 5. Documentación

La IA puede ayudar a:

- Redactar un README.
- Resumir un análisis.
- Convertir notas en informe.
- Generar un glosario.
- Revisar estilo.

### Prompt

```text
Convierte estas notas en un informe ejecutivo de una página:
[notas]
Audiencia: gerencia comercial.
Incluye: contexto, 3 hallazgos con evidencia, limitaciones, 2 recomendaciones.
Tono: claro, sin jerga innecesaria.
No inventes cifras.
```

### Verificación

- Cada cifra debe existir en el análisis.
- Las recomendaciones deben ser accionables.
- Las limitaciones deben ser reales.
- El tono debe ser adecuado.

---

## 6. Aprendizaje

### Usos

- Explicar un concepto con un ejemplo.
- Comparar herramientas.
- Generar ejercicios.
- Revisar tu razonamiento.
- Traducir documentación.

### Cuidado

- Puede simplificar demasiado.
- Puede confundir versiones.
- Puede inventar fuentes.
- No sustituye la práctica.

**Regla:** usa la IA para preguntar mejor, no para evitar pensar.

---

## 7. Automatización con supervisión

Puedes usar IA para generar scripts repetitivos, pero:

- Revisa el código.
- Ejecuta en un entorno seguro.
- Prueba con datos ficticios.
- Agrega logs.
- Define revisión humana.
- No automatices decisiones sensibles.

---

## 8. Flujo de trabajo recomendado

```mermaid
flowchart LR
    A[Tarea] --> B{¿Apta para IA?}
    B -- No --> C[Trabajo manual]
    B -- Sí --> D[Prompt con contexto]
    D --> E[Resultado]
    E --> F[Verificación]
    F --> G{¿Correcto?}
    G -- No --> D
    G -- Sí --> H[Documentar]
    H --> I[Entregar]
```

---

## 9. Ejemplo completo

**Tarea:** calcular clientes en riesgo.

**Prompt:** describe la regla, las columnas, el motor y el formato.

**Resultado:** consulta SQL.

**Verificación:**

1. Ejecutar.
2. Contar clientes.
3. Revisar 5 casos manualmente.
4. Comparar con una definición alternativa.
5. Medir tiempo.

**Documentación:**

> "Se usó un asistente de IA para el borrador de la consulta. Se corrigió el filtro de fecha y se validó contra 5 casos. La definición de riesgo fue aprobada por el área comercial."

---

## 10. Errores frecuentes

- Prompt sin contexto.
- Copiar sin ejecutar.
- No revisar columnas.
- Confiar en explicaciones.
- No documentar.
- Enviar datos sensibles.
- Usar IA para decisiones de personas.
- No probar casos límite.
- Ignorar la versión del motor.
- Presentar el resultado como propio sin revisión.

---

## 11. Ejercicio

1. Pide a la IA una consulta de margen por canal.
2. Verifica el resultado contra SQL propio.
3. Pide una función de validación.
4. Prueba con datos incompletos.
5. Pide un informe ejecutivo a partir de tus hallazgos.
6. Corrige las cifras inventadas.
7. Documenta el proceso.

---

## 12. Referencias

- OpenAI. *Prompt engineering*. <https://platform.openai.com/docs/guides/prompt-engineering>
- Microsoft Learn. *Copilot*. <https://learn.microsoft.com/en-us/copilot/>
- Google. *Prompting strategies*. <https://ai.google.dev/gemini-api/docs/prompting-strategies>
- Anthropic. *Prompt engineering*. <https://docs.anthropic.com/en/docs/build-with-claude/prompt-engineering/overview>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [02-prompting-verificacion.md](02-prompting-verificacion.md)
