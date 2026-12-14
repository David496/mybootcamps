# Módulo 07 — Power BI profesional

> Power BI es la herramienta de BI más solicitada en el mercado peruano. Este módulo no enseña a "hacer gráficos": enseña a construir un modelo confiable, escribir DAX con criterio, diseñar reportes que se entiendan y publicar con seguridad.

---

## 1. Introducción

Power BI combina Power Query (ETL), un motor de modelado tabular, DAX (cálculos), visualización y un servicio de distribución. Es fácil crear un gráfico; es difícil crear un reporte que resista preguntas como "¿por qué este total no coincide con finanzas?" o "¿por qué este usuario ve datos de otra región?".

Este módulo sigue el flujo profesional: conectar, transformar, modelar, calcular, visualizar, publicar, asegurar y monitorear. Se practica con los datasets del bootcamp y se documentan las decisiones.

## 2. Objetivos de aprendizaje

1. Explicar la arquitectura de Power BI y los modos de almacenamiento.
2. Conectar CSV, Excel y PostgreSQL; documentar credenciales y actualización.
3. Transformar datos con Power Query y evaluar query folding.
4. Diseñar un modelo estrella con grano explícito y relaciones 1:*.
5. Crear una tabla calendario y usarla para time intelligence.
6. Escribir medidas DAX con contexto de filtro, `CALCULATE` y variables.
7. Implementar YoY, YTD, participación y ticket promedio.
8. Diseñar páginas con jerarquía visual y accesibilidad.
9. Publicar, programar actualización y configurar RLS.
10. Diagnosticar rendimiento con Performance Analyzer y DAX Studio.
11. Documentar el modelo, las medidas y las limitaciones.
12. Evitar errores que producen cifras incorrectas.

## 3. Importancia profesional

En las ofertas peruanas de analista de datos y BI, Power BI aparece junto a Excel y SQL como competencia central. Un candidato junior debe poder:

- Explicar la diferencia entre medida y columna calculada.
- Construir un modelo estrella simple.
- Escribir `CALCULATE` y una variación YoY.
- Detectar por qué un visual muestra filas en blanco.
- Configurar RLS y probarlo.
- Decir con honestidad qué licencia se necesita para publicar.

## 4. Conocimientos previos

- Módulo 02: Excel, Power Query, Power Pivot.
- Módulo 03: modelo relacional.
- Módulo 04: SQL y agregaciones.
- Módulo 06: calidad y limpieza.
- Módulo 09 (recomendado en paralelo): visualización.

## 5. Mapa del módulo

| Archivo | Contenido |
|---|---|
| [01-arquitectura-conexiones.md](01-arquitectura-conexiones.md) | Componentes, modos, conexiones, Power Query, actualización |
| [02-modelo-estrella-relaciones.md](02-modelo-estrella-relaciones.md) | Hechos, dimensiones, grano, calendario, relaciones |
| [03-dax-contexto-medidas.md](03-dax-contexto-medidas.md) | Contexto, CALCULATE, time intelligence, iteradores |
| [04-visualizacion-service-rls.md](04-visualizacion-service-rls.md) | Diseño, publicación, RLS, rendimiento, monitoreo |

## 6. Desarrollo conceptual

### 6.1 Arquitectura

```mermaid
flowchart LR
    A[CSV / Excel / PostgreSQL] --> B[Power Query]
    B --> C[Modelo tabular]
    C --> D[Medidas DAX]
    D --> E[Visuales]
    E --> F[Power BI Service]
    F --> G[Usuarios]
    F --> H[Actualización programada]
```

### 6.2 Modos de almacenamiento

- **Import:** datos en memoria, rápido, requiere refresco. Recomendado para la mayoría.
- **DirectQuery:** consulta la fuente en tiempo real; depende del origen.
- **Direct Lake:** Fabric; lee Delta sin importar todo.
- **Composite:** mezcla modos.

La elección afecta rendimiento, frescura, costo y funciones disponibles.

### 6.3 Modelo estrella

- Hechos: eventos medibles, grano definido.
- Dimensiones: contexto.
- Relaciones 1:* desde dimensión a hechos.
- Tabla calendario marcada.
- Evitar muchos a muchos y bidireccional sin justificación.

### 6.4 DAX

El lenguaje cambia según el contexto. Una medida no "devuelve un número fijo": devuelve un número para el contexto de filtro actual.

Conceptos clave:

- Contexto de fila.
- Contexto de filtro.
- Transición de contexto con `CALCULATE`.
- Variables.
- Time intelligence.
- Iteradores.

### 6.5 Visualización

Un reporte debe responder preguntas, no exhibir datos. Cada página tiene una idea principal, un KPI, una tendencia y un detalle. El título debe afirmar el hallazgo.

### 6.6 Publicación y seguridad

- Áreas de trabajo y apps.
- Permisos por rol.
- Actualización y gateway.
- RLS estática o dinámica.
- Monitoreo de fallos.

### 6.7 Licencias

- Power BI Desktop: gratis para desarrollo.
- Power BI Pro/PPU: necesarias para publicar y compartir según el escenario.
- Capacidad Fabric/Premium: para funciones avanzadas y Copilot.
- Copilot requiere capacidad F2+ o P1+ y habilitación; Pro/PPU por sí solo no basta.

## 7. Funcionamiento interno

Power BI usa un motor tabular en memoria con compresión columnar (VertiPaq). Las medidas se evalúan en consultas enviadas por los visuales. Un modelo con alta cardinalidad, relaciones complejas o medidas ineficientes genera consultas lentas.

El rendimiento se diagnostica con:

- Performance Analyzer.
- DAX Studio.
- VertiPaq Analyzer.
- Revisión de cardinalidad y tamaño.

## 8. Herramientas

- Power BI Desktop (versión actual).
- Power BI Service (licencia según uso).
- DAX Studio (gratis).
- Tabular Editor (versión gratuita/limitada).
- PostgreSQL y DBeaver para validar.
- Git para documentación; los `.pbix` no se versionan bien en texto.

## 9. Caso empresarial: reporte comercial

Comercial Andina necesita un reporte para gerencia con:

1. Ventas, margen, ticket y pedidos.
2. Evolución mensual y YoY.
3. Contribución por categoría y canal.
4. Top clientes.
5. Detalle filtrable.
6. RLS por departamento.
7. Actualización mensual.

**Entregables:**

- Modelo estrella documentado.
- 15 medidas DAX.
- Reporte de 4 páginas.
- Roles RLS probados.
- Página de metodología.
- Validación contra SQL.

## 10. Procedimiento paso a paso

1. Define preguntas y KPIs.
2. Conecta y perfila las fuentes.
3. Limpia en Power Query.
4. Diseña el modelo estrella.
5. Crea la tabla calendario.
6. Escribe medidas base.
7. Valida totales contra SQL.
8. Construye visuales por página.
9. Aplica RLS.
10. Publica y programa actualización.
11. Documenta.
12. Monitorea.

## 11. Buenas prácticas

- Modela antes de visualizar.
- Una medida, una definición.
- Documenta fórmulas.
- Valida contra la fuente.
- Usa la tabla calendario.
- Evita bidireccional.
- Diseña para la audiencia.
- Prueba RLS con usuarios reales.
- Mide rendimiento.
- Versiona documentación y especificaciones.

## 12. Errores frecuentes

- Modelo plano.
- Medidas que suman columnas de totales.
- `CALCULATE` con filtros en la tabla equivocada.
- Relaciones inactivas sin `USERELATIONSHIP`.
- Fechas sin tabla calendario.
- Visuales 3D.
- Publicar sin credenciales.
- RLS sin probar.
- Confundir licencia gratuita con publicación gratuita.
- Presentar el reporte sin metodología.

## 13. Limitaciones

Power BI cambia con frecuencia. Las funciones, límites y precios deben verificarse en la documentación oficial. Este módulo no incluye archivos `.pbix`; se especifican modelo, medidas y diseño para que el estudiante construya el suyo. Publicar requiere licencia; el entorno gratuito es Desktop.

## 14. Documentación

Cada reporte debe incluir:

- Objetivo y audiencia.
- Fuentes y periodo.
- Diagrama del modelo.
- Grano de los hechos.
- Medidas y fórmulas.
- Páginas y visuales.
- RLS y permisos.
- Actualización.
- Limitaciones.
- Validación.

Usa la [ficha de proyecto](../plantillas/ficha-de-proyecto.md) y la [definición de KPI](../plantillas/definicion-kpi.md).

## 15. Glosario

**Power Query, M, modelo tabular, VertiPaq, estrella, copo de nieve, hecho, dimensión, grano, relación, cardinalidad, DAX, medida, columna calculada, contexto de filtro, contexto de fila, CALCULATE, time intelligence, RLS, gateway, actualización, área de trabajo, app, capacidad.**

## 16. Referencias

- Microsoft Learn. *Power BI documentation*. <https://learn.microsoft.com/en-us/power-bi/>
- Microsoft Learn. *Star schema guidance*. <https://learn.microsoft.com/en-us/power-bi/guidance/star-schema>
- Microsoft Learn. *DAX documentation*. <https://learn.microsoft.com/en-us/dax/>
- Microsoft Learn. *Row-level security*. <https://learn.microsoft.com/en-us/power-bi/enterprise/service-admin-rls>
- Microsoft Learn. *Power BI accessibility*. <https://learn.microsoft.com/en-us/power-bi/create-reports/desktop-accessibility-creating-reports>
- Ferrari y Russo. *The Definitive Guide to DAX*.

**Consultado:** 2026-12-12.

---

**Siguiente:** [01-arquitectura-conexiones.md](01-arquitectura-conexiones.md) · **Volver:** [README](../README.md)
