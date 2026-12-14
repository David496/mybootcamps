# Módulo 02 — Excel profesional para análisis de datos

> Excel no es "la herramienta básica que ya todos saben". Bien usado, es un motor de análisis, limpieza y modelado. Mal usado, es una fuente de errores que nadie puede auditar.

---

## 1. Introducción

Excel sigue siendo la herramienta más extendida en las empresas peruanas. Aparece en casi todas las ofertas de analista, incluso cuando el stack principal es Power BI o SQL. No porque sea mejor, sino porque permite explorar rápido, compartir con áreas no técnicas y construir prototipos.

Este módulo enseña Excel con criterio profesional: tablas estructuradas, fórmulas auditables, Power Query para automatizar, tablas dinámicas para explorar y un modelo de datos básico. El objetivo no es memorizar 200 funciones, sino saber cuándo usar cada una y cómo evitar errores costosos.

## 2. Objetivos de aprendizaje

1. Usar referencias relativas, absolutas y mixtas sin romper fórmulas.
2. Convertir rangos en tablas estructuradas y aplicar validación/formato condicional.
3. Resolver búsquedas con `BUSCARV`, `BUSCARX`, `INDICE`/`COINCIDIR`.
4. Calcular agregaciones condicionales con `SUMAR.SI.CONJUNTO` y `CONTAR.SI.CONJUNTO`.
5. Manejar errores y valores nulos con `SI.ERROR`, `SI`, `COALESCE` equivalentes.
6. Usar funciones dinámicas: `FILTRAR`, `UNICOS`, `ORDENAR`.
7. Limpiar datos: duplicados, texto, fechas, tipos, columnas.
8. Construir tablas y gráficos dinámicos con segmentadores.
9. Automatizar importación y transformación con Power Query.
10. Crear un modelo de datos simple con Power Pivot y medidas DAX.
11. Diseñar reportes gerenciales claros y auditables.
12. Aplicar buenas prácticas con grandes volúmenes.

## 3. Importancia profesional

En una entrevista pueden pedirte:

- "Tienes dos tablas y necesitas cruzar clientes con ventas. ¿Cómo lo haces?"
- "El total de tu tabla dinámica no coincide con el sistema. ¿Qué revisas?"
- "¿Cómo automatizas la limpieza de un archivo que llega cada mes?"
- "¿Por qué usarías Power Query en vez de copiar y pegar?"

Un analista que domina Excel resuelve en minutos lo que a otros les toma horas, y lo hace de forma reproducible.

## 4. Conocimientos previos

- Operaciones aritméticas básicas.
- Navegación por hojas y celdas.
- Conceptos de fila, columna, celda y rango.
- Ninguna experiencia en macros.

## 5. Mapa del módulo

| Archivo | Contenido |
|---|---|
| [01-fundamentos-formulas.md](01-fundamentos-formulas.md) | Interfaz, tipos, referencias, tablas, validación, funciones base |
| [02-busquedas-condicionales-dinamicas.md](02-busquedas-condicionales-dinamicas.md) | Búsquedas, agregaciones condicionales, lógicas, dinámicas |
| [03-tablas-dinamicas-power-query.md](03-tablas-dinamicas-power-query.md) | Limpieza, tablas dinámicas, Power Query, automatización |
| [04-modelo-datos-power-pivot-dax.md](04-modelo-datos-power-pivot-dax.md) | Modelo, relaciones, DAX, reportes, rendimiento |

## 6. Desarrollo conceptual

### 6.1 El problema de Excel

Excel permite hacer casi cualquier cosa, y eso es peligroso. Un libro puede tener:

- Fórmulas copiadas con referencias incorrectas.
- Datos mezclados con presentación.
- Totales manuales.
- Hojas duplicadas.
- Versiones `final_v2_ahora_si`.

El analista profesional impone estructura:

1. Datos crudos separados de análisis.
2. Tablas estructuradas.
3. Fórmulas consistentes.
4. Una sola fuente de verdad.
5. Documentación de supuestos.
6. Automatización con Power Query.

### 6.2 Cuándo usar Excel y cuándo no

| Usa Excel cuando... | Evita Excel cuando... |
|---|---|
| El dataset es pequeño/mediano | Hay millones de filas |
| Necesitas exploración rápida | Varios usuarios deben colaborar en tiempo real |
| El usuario final no usa BI | Necesitas gobierno y auditoría estrictos |
| Necesitas un prototipo | El proceso debe ejecutarse solo y con logs |
| El análisis es puntual | Hay que integrar muchas fuentes complejas |

Para análisis serios con datos grandes, usa SQL/Python y deja Excel como capa de presentación o exploración.

## 7. Funcionamiento interno

Excel recalcula fórmulas según dependencias. Una fórmula puede ser:

- **Volátil:** se recalcula en cada cambio (`HOY`, `AHORA`, `ALEATORIO`, `INDIRECTO`, `DESREF`). Úsalas con cuidado.
- **Iterativa:** referencia a sí misma; requiere habilitar cálculo iterativo (evítalo).
- **Matricial/dinámica:** devuelve un rango de resultados.

El orden de cálculo no es el orden visual de las hojas; sigue dependencias. Los errores de referencia circulares indican un ciclo.

## 8. Herramientas del módulo

- Microsoft Excel 365 (recomendado) o Excel 2021.
- Power Query integrado.
- Power Pivot (incluido en muchas ediciones; verifica tu licencia).
- Datos: `datasets/raw/ventas.csv`, `clientes.csv`, `productos.csv`.
- Plantillas: [definición de KPI](../plantillas/definicion-kpi.md), [informe ejecutivo](../plantillas/informe-ejecutivo.md).

> Las funciones `BUSCARX`, `FILTRAR`, `UNICOS`, `ORDENAR` requieren Excel 365/2021 o versiones compatibles. En Excel 2019 o anterior no están disponibles. No asumas que todos los usuarios las tienen.

## 9. Caso empresarial: cierre comercial mensual

**Contexto:** Comercial Andina recibe cada mes un CSV de ventas del ERP, un Excel de productos y otro de clientes. El analista debe:

1. Consolidar las tres fuentes.
2. Validar que no haya clientes/productos huérfanos.
3. Calcular ventas, margen y ticket por canal.
4. Comparar contra el mes anterior.
5. Entregar un reporte gerencial de una página.

**Solución:**

- Power Query importa y limpia los tres archivos.
- Se combinan por claves.
- Se crea una tabla dinámica por canal y categoría.
- Se agregan segmentadores y un gráfico de tendencia.
- Se documentan reglas y supuestos.

## 10. Procedimiento paso a paso

1. Guarda los archivos crudos en una carpeta `data/raw`.
2. Crea un libro nuevo y una hoja `Parámetros`.
3. Importa cada CSV con Power Query.
4. Revisa tipos, nulos y duplicados.
5. Combina consultas por `cliente_id` y `producto_id`.
6. Carga el resultado a una tabla o al modelo de datos.
7. Construye tablas dinámicas.
8. Agrega medidas y gráficos.
9. Valida totales contra el CSV original.
10. Documenta el proceso en una hoja `README` o documento aparte.

## 11. Buenas prácticas

- Usa tablas estructuradas, no rangos.
- Nombra las hojas y tablas con claridad.
- Una fórmula, un propósito.
- No mezcles datos y presentación en la misma hoja.
- Evita celdas combinadas en tablas de datos.
- Usa `SI.ERROR` solo cuando el error sea esperado; no ocultes errores reales.
- Documenta las reglas de negocio.
- Versiona el archivo con nombres claros o Git LFS (no binarios grandes en Git).
- Valida con una muestra y con los totales.

## 12. Errores frecuentes

- Copiar fórmulas sin fijar referencias.
- Usar `BUSCARV` con una columna de búsqueda que no es la primera.
- Duplicar filas por no revisar el grano.
- Sumar una columna que ya es un total.
- Usar promedios de promedios.
- Ocultar errores con `SI.ERROR` sin investigar.
- Mezclar fechas como texto.
- Ordenar solo una columna de una tabla.
- Compartir un archivo con fórmulas rotas o datos sensibles.

## 13. Limitaciones

- Excel no es una base de datos relacional.
- El rendimiento cae con muchas fórmulas volátiles y filas.
- La colaboración simultánea puede generar conflictos.
- La seguridad es limitada (protección de hoja no es seguridad real).
- Las funciones modernas dependen de la versión.
- Power Query no reemplaza un ETL corporativo.

## 14. Documentación

Cada libro de análisis debe incluir:

- Objetivo.
- Fuente y fecha de extracción.
- Descripción de hojas.
- Reglas de limpieza.
- Definición de métricas.
- Supuestos.
- Validaciones.
- Limitaciones.
- Autor y versión.

## 15. Glosario

**Rango, tabla estructurada, referencia absoluta, referencia relativa, referencia mixta, validación de datos, formato condicional, tabla dinámica, segmentador, Power Query, consulta, combinación, anexado, Power Pivot, modelo de datos, medida, columna calculada, DAX, M, consulta nativa.**

## 16. Referencias

- Microsoft Support. *Excel help & learning*. <https://support.microsoft.com/en-us/excel>
- Microsoft Learn. *Power Query documentation*. <https://learn.microsoft.com/en-us/power-query/>
- Microsoft Learn. *Power Pivot: Powerful data analysis and data modeling in Excel*. <https://support.microsoft.com/en-us/office/power-pivot-powerful-data-analysis-and-data-modeling-in-excel-a9c2b6a4-1c9f-4b4e-9c1a-6a0c1f3f0f5f>
- Microsoft Learn. *DAX guide*. <https://learn.microsoft.com/en-us/dax/>

**Consultado:** 2026-12-12.

---

**Siguiente:** [01-fundamentos-formulas.md](01-fundamentos-formulas.md) · **Volver:** [README](../README.md)
