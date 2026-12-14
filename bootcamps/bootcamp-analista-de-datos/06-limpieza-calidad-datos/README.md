# Módulo 06 — Limpieza y calidad de datos

> El análisis más sofisticado no salva datos incorrectos. La calidad de datos no es una etapa final: es una disciplina que se diseña, se mide y se monitorea.

---

## 1. Introducción

En la práctica, un analista dedica buena parte del tiempo a entender por qué un total no cuadra, por qué una fecha está como texto, por qué un cliente aparece duplicado o por qué un producto tiene stock negativo. La limpieza no consiste en "borrar filas raras": consiste en diagnosticar, definir reglas, aplicarlas de forma reproducible y documentar el impacto.

Este módulo enseña un proceso de quality gate: perfilar, medir, limpiar, validar y automatizar. Se practica con los CSV del bootcamp, que son sintéticos y relativamente limpios, más ejercicios controlados de errores.

## 2. Objetivos de aprendizaje

1. Definir qué significa calidad de datos en un contexto de negocio.
2. Medir completitud, unicidad, consistencia, validez, exactitud y actualidad.
3. Perfilar un dataset con SQL, pandas y Excel.
4. Detectar duplicados, nulos, valores atípicos e inconsistencias.
5. Definir reglas de limpieza justificadas y reproducibles.
6. Documentar decisiones y su impacto en los resultados.
7. Diseñar validaciones automáticas y un quality gate.
8. Comunicar problemas de calidad sin alarmismo y con evidencia.
9. Aplicar minimización y protección de datos personales.
10. Evitar que la limpieza introduzca sesgos.

## 3. Importancia profesional

Un dashboard con una cifra mal calculada destruye la confianza más rápido de lo que tarda en construirse. En una entrevista pueden preguntarte:

- "Te entregan dos fuentes que no cuadran. ¿Qué haces?"
- "¿Cómo detectas duplicados?"
- "¿Qué harías con los nulos de esta columna?"
- "¿Cómo aseguras que el proceso mensual no falle?"
- "¿Qué es un dato válido?"

La respuesta madura no es "limpio con Python"; es "primero defino el grano, mido, identifico la causa, aplico una regla y valido el efecto".

## 4. Conocimientos previos

- Módulo 02: Excel y Power Query.
- Módulo 03: modelo relacional y claves.
- Módulo 04: SQL, agregaciones y joins.
- Módulo 05: estadística descriptiva.

## 5. Mapa del módulo

| Archivo | Contenido |
|---|---|
| [01-perfilamiento-calidad.md](01-perfilamiento-calidad.md) | Dimensiones, perfilado, métricas, detección |
| [02-limpieza-transformacion.md](02-limpieza-transformacion.md) | Nulos, duplicados, tipos, outliers, reglas |
| [03-validacion-automatizacion.md](03-validacion-automatizacion.md) | Tests, quality gate, monitoreo, documentación |

## 6. Desarrollo conceptual

### 6.1 Qué es calidad de datos

La calidad es el grado en que los datos cumplen el propósito para el que se usan. No es absoluta: un dato puede ser suficientemente preciso para un tablero mensual y no para auditoría.

Dimensiones habituales:

| Dimensión | Pregunta | Ejemplo |
|---|---|---|
| Completitud | ¿Están todos los valores? | Cliente sin segmento |
| Unicidad | ¿Hay duplicados? | Misma venta registrada dos veces |
| Consistencia | ¿Coinciden reglas y formatos? | Fecha en dos formatos |
| Validez | ¿Cumple el dominio? | Descuento de 150 % |
| Exactitud | ¿Refleja la realidad? | Total no cuadra con finanzas |
| Actualidad | ¿Está al día? | Datos de hace tres días |
| Integridad | ¿Las referencias existen? | Venta con cliente inexistente |
| Accesibilidad | ¿Se puede usar y entender? | Diccionario inexistente |

### 6.2 Costos de la mala calidad

- Decisiones equivocadas.
- Retrabajo.
- Desconfianza en los reportes.
- Sanciones regulatorias.
- Pérdida de clientes.
- Tiempo de分析师 en lugar de análisis.

### 6.3 El proceso de quality gate

```mermaid
flowchart LR
    A[Perfilar] --> B[Definir reglas]
    B --> C[Limpiar]
    C --> D[Validar]
    D --> E{¿Pasa?}
    E -- Sí --> F[Publicar]
    E -- No --> G[Corregir / bloquear]
    G --> A
```

### 6.4 Perfilado

El perfilado responde:

- ¿Cuántas filas y columnas?
- ¿Qué tipos tienen?
- ¿Cuántos nulos por columna?
- ¿Cuántos valores distintos?
- ¿Cuáles son mínimos, máximos, medias y percentiles?
- ¿Hay duplicados?
- ¿Hay claves huérfanas?
- ¿Qué categorías existen y con qué frecuencia?

### 6.5 Reglas de negocio

Una regla de negocio es una restricción o cálculo definido por la organización:

- `descuento_pct` entre 0 y 1.
- `venta_neta = cantidad × precio × (1 − descuento)`.
- Un pedido no puede tener cantidad cero.
- Un cliente corporativo debe tener RUC.
- Un producto activo debe tener precio.

Las reglas deben documentarse y probarse.

### 6.6 Limpieza vs transformación

- **Limpieza:** corregir errores, unificar formatos, tratar nulos y duplicados.
- **Transformación:** crear métricas, agregar, unir tablas, modelar.

A veces se solapan, pero conviene separar capas: crudo → limpio → analítico.

### 6.7 Reproducibilidad

Una limpieza manual en Excel no es reproducible. Un script o una consulta versionada sí. La regla es:

> Si no puedes volver a ejecutar el proceso desde los datos crudos y obtener el mismo resultado, no es un proceso, es una anécdota.

### 6.8 Privacidad

La limpieza también es una oportunidad para minimizar datos personales:

- Eliminar columnas que no se usan.
- Enmascarar identificadores.
- Agregar antes de compartir.
- No copiar datos reales a entornos personales.

En Perú aplica la Ley 29733 y su Reglamento D.S. 016-2024-JUS.

## 7. Funcionamiento interno: dónde se rompe la calidad

| Etapa | Falla típica | Síntoma |
|---|---|---|
| Captura | Campo obligatorio no validado | Nulos inesperados |
| Integración | Claves con formatos distintos | Joins que pierden filas |
| Transformación | Regla mal aplicada | Totales inflados |
| Almacenamiento | Sobrescritura sin historial | No se puede auditar |
| Consumo | Filtro no documentado | Cifras distintas entre áreas |

## 8. Herramientas

- SQL: perfiles, duplicados, huérfanos, reglas.
- pandas: `info`, `describe`, `isna`, `duplicated`, `groupby`.
- Excel/Power Query: perfilado y transformación.
- Great Expectations / dbt tests: validación automatizada.
- Git: versionado de reglas y scripts.

## 9. Caso empresarial: cierre mensual

Comercial Andina recibe ventas del ERP, clientes del CRM y productos de compras. Los tres archivos llegan en fechas distintas. El reporte gerencial muestra un total distinto al de finanzas.

**Plan:**

1. Perfilar los tres archivos.
2. Verificar filas, claves y duplicados.
3. Comparar totales con finanzas.
4. Identificar ventas con clientes o productos inexistentes.
5. Revisar fechas fuera del periodo.
6. Documentar ajustes.
7. Definir un quality gate antes de publicar.

**Hallazgo típico:** el CRM tiene clientes duplicados por diferencias de espacios y mayúsculas; el join multiplica ventas. La solución no es `DISTINCT` global, sino normalizar la clave y definir una regla de deduplicación.

## 10. Procedimiento paso a paso

1. Define el grano y la clave de cada tabla.
2. Cuenta filas y columnas.
3. Revisa tipos y nulos.
4. Mide valores distintos y frecuencias.
5. Busca duplicados por clave.
6. Verifica integridad referencial.
7. Valida rangos y reglas de negocio.
8. Compara totales con una fuente independiente.
9. Documenta hallazgos y decisiones.
10. Implementa validaciones reproducibles.

## 11. Buenas prácticas

- Perfila antes de limpiar.
- No borres sin investigar.
- Documenta cada regla y su justificación.
- Mantén los datos crudos intactos.
- Separa capas raw, staging y marts.
- Valida antes y después.
- Automatiza lo repetitivo.
- Mide el impacto de la limpieza en los totales.
- Protege datos personales.
- Versiona scripts y reglas.

## 12. Errores frecuentes

- Eliminar nulos sin entender qué significan.
- Quitar duplicados solo por una columna.
- Usar `DISTINCT` para ocultar un join mal hecho.
- Convertir ceros en nulos o viceversa.
- Corregir outliers sin evidencia.
- Limpiar en silencio y no documentar.
- Cambiar el grano sin avisar.
- Confiar en que "los datos siempre llegan igual".
- No validar después de transformar.
- Compartir datos personales sin minimizar.

## 13. Limitaciones

La calidad perfecta no existe. El objetivo es que los datos sean suficientemente buenos para la decisión, con riesgos conocidos y documentados. Un quality gate no reemplaza el criterio: detecta lo que sabe medir.

## 14. Documentación

Cada proceso de limpieza debe incluir:

- Fuente y fecha.
- Grano y clave.
- Perfil inicial.
- Reglas aplicadas.
- Filas afectadas.
- Impacto en totales.
- Validaciones.
- Limitaciones.
- Responsable.

Usa la [checklist de calidad](../plantillas/checklist-calidad-datos.md).

## 15. Glosario

**Calidad, completitud, unicidad, consistencia, validez, exactitud, actualidad, integridad, perfilado, nulo, duplicado, outlier, regla de negocio, quality gate, staging, linaje, minimización, enmascaramiento.**

## 16. Referencias

- DAMA International. *DAMA-DMBOK*.
- Great Expectations. <https://docs.greatexpectations.io/>
- dbt. *Tests*. <https://docs.getdbt.com/docs/build/tests>
- pandas. *Working with missing data*. <https://pandas.pydata.org/docs/user_guide/missing_data.html>
- PostgreSQL. *Constraints*. <https://www.postgresql.org/docs/current/ddl-constraints.html>

**Consultado:** 2026-12-12.

---

**Siguiente:** [01-perfilamiento-calidad.md](01-perfilamiento-calidad.md) · **Volver:** [README](../README.md)
