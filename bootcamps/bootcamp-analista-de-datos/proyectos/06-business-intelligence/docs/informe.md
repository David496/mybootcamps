# Informe ejecutivo — Business Intelligence integral

**Cliente:** Andes Retail Perú S.A.C. (caso simulado)
**Autor:** Analista BI
**Fecha:** 2026-12-12
**Datos:** sintéticos; ventas 2024-01 a 2026-11; presupuesto y gastos 2024-2026; inventario 2025-2026
**Herramientas:** PostgreSQL, Python/pandas, SQLite, Power BI, DAX

---

## 1. Resumen ejecutivo

Se construyó una solución BI completa sobre **6 500 líneas de venta, 80 clientes, 24 productos, 700 registros de presupuesto, 700 gastos y 1 800 movimientos de inventario**. El modelo estrella tiene **8 dimensiones y 4 tablas de hechos**, con **12 controles de calidad aprobados** y reconciliación exacta de ventas y margen.

**Resultados del negocio simulado:**

- Venta neta acumulada: **S/ 40 550 916,45**.
- Margen bruto: **S/ 14 007 125,30 (34,54 %)**.
- Órdenes: **3 304**; ticket promedio: **S/ 12 273,28**.
- Tecnología: **43,05 %** del ingreso y **26,02 %** de margen; Servicios: **45,14 %** de margen.
- Lima: **48,71 %** del ingreso.
- Top 10 clientes: **15,96 %**; top 20: **30,44 %**.
- Gasto real: **S/ 30 245 088,97** vs. presupuesto **S/ 32 155 807,68**; ejecución **94,06 %**.

**Advertencia:** el resultado operativo calculado es negativo porque el gasto sintético no está calibrado con la escala del margen bruto. No es una conclusión de rentabilidad. El tablero debe mostrar esta advertencia y evitar decisiones de recorte basadas en ese cálculo.

La solución permite seis vistas: resumen ejecutivo, ventas y margen, clientes, finanzas, operaciones y detalle. Incluye RLS por departamento, medidas DAX documentadas y un plan de actualización mensual.

---

## 2. Contexto y problema

Andes Retail tiene datos, pero no una fuente común:

- Comercial trabaja con un Excel de ventas.
- Finanzas controla presupuesto en otra hoja.
- Operaciones registra movimientos en un archivo aparte.
- Cada área calcula sus propios indicadores.
- El cierre mensual tarda días y produce cifras distintas.

La gerencia necesita:

1. Una definición única de ventas, margen, ejecución y ticket.
2. Un modelo que soporte preguntas por tiempo, cliente, producto, canal y territorio.
3. Seguridad para que cada área vea solo lo que le corresponde.
4. Evidencia de que los datos cuadran antes de publicar.
5. Transparencia sobre lo que el dato no permite afirmar.

---

## 3. Metodología

### 3.1 Fases

| Fase | Actividad | Entregable |
|---|---|---|
| 1 | Levantamiento de requisitos | Matriz de 10 requisitos |
| 2 | Perfilado y calidad | 12 controles |
| 3 | Modelado dimensional | 8 dimensiones, 4 hechos |
| 4 | ETL | Staging, claves, índices, vistas |
| 5 | Modelo semántico | Relaciones, jerarquías, formato |
| 6 | Medidas | 40+ medidas DAX |
| 7 | Seguridad | RLS por departamento |
| 8 | Visualización | Especificación de 6 páginas |
| 9 | Validación | Reconciliación y pruebas de rol |

### 3.2 Criterios de diseño

- **Grano explícito:** cada hecho declara qué representa una fila.
- **Conformidad:** `dim_tiempo` y `dim_cliente` se comparten; no se duplican definiciones.
- **Separación:** ventas, gastos, presupuesto e inventario no se mezclan en una sola tabla.
- **Trazabilidad:** cada cifra se puede reproducir con SQL o Python.
- **Seguridad:** RLS falla cerrada.
- **Honestidad:** las limitaciones se muestran en el tablero, no se esconden.

### 3.3 Validaciones

| Control | Resultado |
|---|---|
| Filas de ventas | 6 500 |
| Venta neta | S/ 40 550 916,45 |
| Margen bruto | S/ 14 007 125,30 |
| Clientes | 80 |
| Productos | 24 |
| Fechas fuera de dimensión | 0 |
| FK de cliente huérfanas | 0 |
| FK de producto huérfanas | 0 |
| Gastos | 700 |
| Presupuesto | 700 |
| Inventario | 1 800 |
| Duplicados venta + línea | 0 |

**12/12 correctos.**

---

## 4. Arquitectura y modelo

```text
CSV → staging → validación → esquema estrella bi → modelo semántico → DAX → RLS → dashboard
```

### 4.1 Dimensiones

| Dimensión | Filas | Grano |
|---|---:|---|
| `dim_tiempo` | 1 096 | Día (2024-01-01 a 2026-12-31) |
| `dim_cliente` | 80 | Cliente |
| `dim_producto` | 24 | Producto |
| `dim_vendedor` | 6 | Vendedor |
| `dim_canal` | 4 | Canal |
| `dim_geografia` | 15 | Ciudad-departamento |
| `dim_area` | 5 | Área |
| `dim_cuenta` | 16 | Cuenta |

### 4.2 Hechos

| Hecho | Filas | Grano | Métricas |
|---|---:|---|---|
| `fact_ventas` | 6 500 | Línea | venta, costo, margen, cantidad |
| `fact_presupuesto` | 700 | Año-mes-área-cuenta | presupuesto |
| `fact_gastos` | 700 | Documento | monto |
| `fact_inventario` | 1 800 | Movimiento | cantidad, costo, valor |

### 4.3 Relaciones

Todas las relaciones son **1 a muchos** desde la dimensión hacia el hecho, con dirección de filtro simple. No se crean relaciones entre hechos. Esto evita ambigüedad, bucles y resultados inflados.

### 4.4 Modelo semántico

- `dim_tiempo` marcada como tabla de fechas.
- Claves sustitutas ocultas.
- Jerarquías de tiempo, geografía y producto.
- Formato de moneda `S/` y porcentaje con un decimal.
- Carpetas de visualización por dominio.
- Medidas documentadas y sin divisiones por cero.

---

## 5. Hallazgos

### 5.1 Ventas y margen

| Año | Ventas (S/) | Margen (S/) | Margen % | Órdenes |
|---|---:|---:|---:|---:|
| 2024 | 14 125 004,80 | 4 821 862,93 | 34,14 % | 1 235 |
| 2025 | 14 034 887,60 | 4 888 819,74 | 34,83 % | 1 042 |
| 2026 (ene-nov) | 12 391 024,05 | 4 296 442,63 | 34,67 % | 1 027 |
| **Total** | **40 550 916,45** | **14 007 125,30** | **34,54 %** | **3 304** |

El margen porcentual es estable, pero el ingreso cae en 2026. La comparación comparable enero-noviembre muestra **-4,92 %** en ventas y **-5,12 %** en margen. No es una crisis de rentabilidad unitaria; es una pérdida de volumen.

### 5.2 Categorías

| Categoría | Ventas (S/) | Participación | Margen % |
|---|---:|---:|---:|
| Tecnología | 17 455 164,00 | 43,05 % | 26,02 % |
| Mobiliario | 13 337 122,05 | 32,89 % | 38,81 % |
| Servicios | 9 223 134,80 | 22,74 % | 45,14 % |
| Insumos | 535 495,60 | 1,32 % | 23,50 % |

Tecnología aporta el mayor ingreso y el menor margen entre las categorías principales. El mix es la palanca más clara para mejorar el margen consolidado sin cambiar el volumen total.

### 5.3 Canales

| Canal | Ventas (S/) | Participación | Margen % |
|---|---:|---:|---:|
| Corporativo | 12 033 286,05 | 29,67 % | 34,50 % |
| Tienda | 11 542 030,15 | 28,46 % | 34,52 % |
| Online | 11 287 942,70 | 27,84 % | 34,94 % |
| Distribuidor | 5 687 657,55 | 14,03 % | 33,90 % |

Los márgenes por canal son muy similares. La diferencia está en el volumen y el tipo de cliente, no en la rentabilidad del canal.

### 5.4 Geografía

| Departamento | Ventas (S/) | Participación | Margen % |
|---|---:|---:|---:|
| Lima | 19 751 226,30 | 48,71 % | 34,42 % |
| Piura | 6 306 551,70 | 15,55 % | 34,82 % |
| Arequipa | 4 809 171,75 | 11,86 % | 34,44 % |
| La Libertad | 3 776 881,45 | 9,31 % | 34,63 % |
| Cusco | 3 171 883,25 | 7,82 % | 34,92 % |
| Junín | 2 735 202,00 | 6,75 % | 34,38 % |

Lima concentra casi la mitad del ingreso. Es una dependencia relevante para la continuidad, aunque el margen es similar al resto.

### 5.5 Clientes

- 80 clientes con compra.
- Top 10: **15,96 %** del ingreso.
- Top 20: **30,44 %**.
- Mayor cliente: **C040**, con **S/ 765 443,70**.
- La concentración es moderada: no hay un cliente que represente un riesgo existencial, pero el top 20 merece gestión de cuentas.

### 5.6 Presupuesto y gasto

| Concepto | Valor |
|---|---:|
| Presupuesto total | S/ 32 155 807,68 |
| Gasto real | S/ 30 245 088,97 |
| Ejecución | 94,06 % |
| Desviación | -S/ 1 910 718,71 |

Todas las áreas ejecutan por debajo del 100 %: Operaciones 92,91 %, Administración 93,17 %, Tecnología 94,39 %, Marketing 95,05 %, Comercial 95,45 %.

**Lectura:** no hay sobreejecución global. La pregunta es si la subejecución es ahorro o falta de inversión. Se debe revisar por cuenta, no solo por área.

### 5.7 Inventario

- 1 800 movimientos; 15 972 unidades de entrada, 18 716 de salida y +53 neto en ajustes.
- **12 de 20 productos físicos** con balance negativo.
- **303 movimientos** corresponden a 4 servicios.
- Valor de salidas físicas: **S/ 12 175 898,39**.
- 10 productos concentran **79,88 %** del valor.

**No se puede calcular stock ni rotación** sin inventario inicial. El tablero debe mostrar el balance como flujo, no como existencia.

---

## 6. Tablero

### 6.1 Páginas

1. **Resumen ejecutivo:** KPI, tendencia, categoría, canal, geografía y tres mensajes.
2. **Ventas y margen:** comparación YoY, mix, matriz categoría-canal y cascada.
3. **Clientes:** ranking, top 10, cobertura y dispersión.
4. **Finanzas:** presupuesto vs. real, ejecución, desviación y semáforo.
5. **Operaciones:** ABC, balance de movimientos y alertas.
6. **Detalle:** auditoría, fecha de corte y control de calidad.

### 6.2 Principios de diseño

- Un mensaje por página.
- Máximo 4-5 visuales por sección.
- Títulos con conclusión.
- Colores accesibles; no depender solo de rojo/verde.
- Tooltips con definición y periodo.
- Advertencia de datos sintéticos visible.
- Sin gráficos 3D ni ejes truncados.

### 6.3 Seguridad

- RLS sobre `dim_cliente`.
- Gerencia y Finanzas: acceso total.
- Comercial Lima: solo Lima.
- Comercial Arequipa: solo Arequipa.
- Usuario no registrado: sin filas.
- Validación con **Ver como rol** antes de publicar.

---

## 7. Impacto esperado

| Antes | Después |
|---|---|
| Varias versiones de ventas | Una cifra reconciliada |
| Cierre manual en Excel | Modelo con 12 controles |
| Reportes duplicados por área | Un tablero con RLS |
| Métricas informales | 40+ medidas documentadas |
| Decisiones sin contexto | Advertencias y limitaciones visibles |

El impacto no se mide solo en horas ahorradas. Se mide en **confianza**: que gerencia, finanzas y comercial discutan la decisión y no la cifra.

---

## 8. Recomendaciones

| # | Acción | Responsable | Plazo |
|---|---|---|---|
| 1 | Publicar el modelo con los 12 controles en OK | BI / Datos | 30 días |
| 2 | Usar el tablero en el cierre mensual | Gerencia / Finanzas | 60 días |
| 3 | Revisar el mix Tecnología vs. Servicios/Mobiliario | Comercial | 90 días |
| 4 | Auditar la calibración del gasto | Finanzas / Datos | 30 días |
| 5 | Cargar stock inicial y excluir servicios | Operaciones | 45 días |
| 6 | Revisar RLS y permisos | Seguridad / BI | Trimestral |
| 7 | Documentar dueños y linaje | Datos | 60 días |

### Indicadores de éxito

- Tiempo de cierre mensual.
- Número de versiones de una misma cifra.
- Controles aprobados.
- Usuarios activos por rol.
- Incidencias de acceso.
- Satisfacción de usuarios.

---

## 9. Limitaciones

- Datos sintéticos; no representan una empresa real.
- Gasto no calibrado con el margen: resultado operativo no interpretable.
- Sin stock inicial: no hay inventario real ni rotación.
- `fecha_alta` inconsistente en 41 de 80 clientes.
- Sin plan contable jerárquico.
- Sin forecast ni escenarios.
- `.pbix` no incluido; se especifica para construirlo.
- RLS no protege exportaciones.
- El modelo no sustituye gobierno corporativo ni un data warehouse formal.

---

## 10. Próximos pasos

1. Revisar requisitos con gerencia y ajustar KPIs.
2. Construir el `.pbix` siguiendo la especificación.
3. Probar RLS con usuarios reales de prueba.
4. Publicar en un workspace con permisos mínimos.
5. Documentar el linaje y los dueños.
6. Medir adopción durante tres cierres mensuales.
7. Extender el modelo a campañas y clientes (proyecto 02).

---

## 11. Anexos

- `sql/modelo_bi.sql`.
- `python/construir_modelo_bi.py`.
- `dax/medidas.dax`.
- `docs/modelo-semantico.md`.
- `output/control_modelo.json`.
- `output/kpi_mensual.csv`, `output/kpi_categoria.csv`, `output/kpi_canal.csv`, `output/kpi_departamento.csv`.

**Descargo:** datos simulados con fines educativos. No presentar como tablero real de una empresa.
