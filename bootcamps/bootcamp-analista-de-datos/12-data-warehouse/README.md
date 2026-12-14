# Módulo 12 — Data Warehouse y modelado dimensional

> Un data warehouse no es una copia grande de la base operativa. Es una estructura diseñada para responder preguntas, con historia, granularidad explícita y definiciones consistentes.

---

## 1. Introducción

Las bases transaccionales están diseñadas para registrar operaciones: una venta, un pago, un movimiento de stock. Los data warehouses (DW) están diseñados para analizarlas: comparar periodos, combinar fuentes, segmentar y agregar sin degradar el sistema operativo.

Este módulo enseña los conceptos que sostienen Power BI, Tableau, Looker y cualquier plataforma analítica: hechos, dimensiones, granularidad, esquema estrella, historia (SCD), marts y lakehouse. Sin este fundamento, DAX y SQL se vuelven recetas frágiles.

## 2. Objetivos de aprendizaje

1. Diferenciar OLTP de OLAP y justificar un DW.
2. Explicar hechos, dimensiones, grano y claves.
3. Diseñar un esquema estrella para un proceso de negocio.
4. Implementar dimensiones que cambian lentamente (SCD tipo 1 y 2).
5. Diseñar una tabla calendario y dimensiones conformadas.
6. Distinguir data warehouse, data mart y data lake.
7. Explicar arquitecturas modernas: lakehouse, medallion, Delta.
8. Modelar hechos transaccionales, periódicos y acumulativos.
9. Validar un modelo contra las preguntas de negocio.
10. Documentar linaje, grano y métricas.
11. Reconocer cuándo un esquema estrella es suficiente y cuándo no.
12. Evitar errores que multiplican filas o distorsionan totales.

## 3. Importancia profesional

En una entrevista pueden pedirte:

- "¿Qué es el grano de una tabla de hechos?"
- "¿Por qué no usar una sola tabla plana?"
- "¿Cómo guardarías el cambio de ciudad de un cliente?"
- "¿Qué diferencia hay entre un data mart y un data warehouse?"
- "¿Qué es un esquema copo de nieve y cuándo lo usarías?"
- "¿Cómo modelarías ventas y devoluciones?"

Un analista que entiende el modelo puede responder por qué un total cambió y cómo corregirlo. Uno que solo conoce la herramienta, no.

## 4. Conocimientos previos

- Módulo 03: modelo relacional, claves, normalización.
- Módulo 04: SQL, joins, agregaciones.
- Módulo 06: calidad de datos.
- Módulo 11: ETL/ELT y capas.

## 5. Mapa del módulo

| Archivo | Contenido |
|---|---|
| [01-modelado-dimensional.md](01-modelado-dimensional.md) | Hechos, dimensiones, grano, estrella, SCD, calendario |
| [02-arquitectura-dw-lakehouse.md](02-arquitectura-dw-lakehouse.md) | DW, marts, lake, lakehouse, medallion, Delta |
| [03-optimizacion-marts.md](03-optimizacion-marts.md) | Rendimiento, particiones, agregados, validación |

## 6. Desarrollo conceptual

### 6.1 OLTP vs OLAP

| Aspecto | OLTP | OLAP |
|---|---|---|
| Objetivo | Registrar operaciones | Analizar |
| Operaciones | INSERT/UPDATE pequeños | SELECT grandes |
| Modelo | Normalizado | Dimensional |
| Historia | Estado actual | Series históricas |
| Usuarios | Operación | Analistas, gerencia |
| Métricas | Una transacción | Agregados |

### 6.2 Hechos y dimensiones

- **Hecho:** evento medible. Ventas, movimientos, gastos.
- **Dimensión:** contexto descriptivo. Cliente, producto, fecha, canal.
- **Grano:** qué representa una fila de hechos.
- **Medida:** valor numérico aditivo, semiaditivo o no aditivo.

### 6.3 Esquema estrella

Una tabla de hechos central rodeada de dimensiones. Es simple para el usuario, eficiente para consultas y fácil de mantener.

```mermaid
erDiagram
    DimFecha ||--o{ FactVentas : fecha
    DimCliente ||--o{ FactVentas : cliente
    DimProducto ||--o{ FactVentas : producto
    DimCanal ||--o{ FactVentas : canal
```

### 6.4 Esquema copo de nieve

Las dimensiones se normalizan en subdimensiones. Menos redundancia, más joins. En BI se prefiere desnormalizar para simplificar.

### 6.5 SCD

- **Tipo 1:** sobrescribe el valor. Se pierde la historia.
- **Tipo 2:** nueva fila con vigencia. Permite analizar el pasado con el atributo vigente en ese momento.
- **Tipo 3:** columnas de valor anterior/actual. Limitado.

### 6.6 Tabla calendario

Contiene un registro por día, con atributos: año, trimestre, mes, semana, día, feriado, año fiscal. Es esencial para time intelligence y para mostrar periodos sin datos.

### 6.7 Data mart

Subconjunto del DW orientado a un área: ventas, finanzas, marketing. Puede ser dependiente (del DW) o independiente (más riesgo de inconsistencia).

### 6.8 Lakehouse y medallion

- **Data lake:** almacena archivos crudos en formato abierto.
- **Lakehouse:** combina almacenamiento de lake con transacciones y SQL de warehouse (Delta Lake, Iceberg, Hudi).
- **Medallion:** capas bronze (crudo), silver (limpio), gold (marts).

## 7. Funcionamiento interno

Un DW separa la carga del consumo. La carga se ejecuta en ventanas controladas; el consumo consulta estructuras optimizadas. Las dimensiones permiten filtrar y agrupar; los hechos contienen las métricas.

La calidad del modelo determina la calidad de las respuestas. Un error de granularidad produce totales duplicados; una dimensión no única multiplica filas; una SCD mal implementada atribuye ventas al cliente equivocado.

## 8. Herramientas

- PostgreSQL para práctica.
- Power BI y DAX para consumo.
- dbt para transformaciones.
- Snowflake, BigQuery, Redshift, Fabric para nube.
- Delta Lake / Databricks para lakehouse.
- SQLMesh, Airflow, Prefect para orquestación.

## 9. Caso empresarial: Comercial Andina

La empresa tiene ventas en PostgreSQL, clientes en un CRM y productos en una API. Quiere un DW para:

1. Ventas por mes, canal, categoría y departamento.
2. Margen por cliente y producto.
3. Evolución del precio y del descuento.
4. Comparación presupuesto vs real.
5. Historia de cambios de segmento de cliente.

**Diseño:** `FactVentas` al grano de línea, `FactPresupuesto` al grano de mes/cuenta, dimensiones conformadas de fecha, cliente, producto, canal y vendedor. SCD tipo 2 para cliente.

## 10. Procedimiento paso a paso

1. Identifica procesos de negocio.
2. Define el grano de cada hecho.
3. Identifica dimensiones y atributos.
4. Define claves sustitutas.
5. Diseña SCD según necesidad histórica.
6. Construye la tabla calendario.
7. Implementa ETL/ELT.
8. Valida totales y granularidad.
9. Documenta el modelo.
10. Optimiza y monitorea.

## 11. Buenas prácticas

- Declara el grano antes de crear la tabla.
- Usa claves sustitutas en dimensiones.
- Mantén dimensiones conformadas.
- Desnormaliza dimensiones para BI.
- Documenta cada medida y su aditividad.
- Valida que los joins no multipliquen filas.
- Separa capas.
- Versiona el modelo.
- Incluye fecha de carga y origen.
- Revisa el modelo con las preguntas de negocio.

## 12. Errores frecuentes

- No definir el grano.
- Mezclar niveles de agregación en una tabla.
- Usar claves naturales que cambian.
- Dimensiones duplicadas.
- SCD tipo 1 cuando se necesita historia.
- Sumar porcentajes.
- Ignorar fechas sin ventas.
- Crear un esquema estrella con hechos a distinto grano.
- No documentar.
- Optimizar antes de validar.

## 13. Limitaciones

Un DW de práctica no reproduce la complejidad de una organización: múltiples dominios, regulaciones, volúmenes y equipos. Los principios son transferibles; la implementación requiere contexto. Los datasets sintéticos no tienen la riqueza de un negocio real.

## 14. Documentación

Incluye:

- Procesos de negocio.
- Grano de cada hecho.
- Dimensiones y atributos.
- Claves.
- SCD.
- Diagrama.
- Medidas y aditividad.
- Linaje.
- Validaciones.
- Limitaciones.

## 15. Glosario

**OLTP, OLAP, data warehouse, data mart, data lake, lakehouse, medallion, hecho, dimensión, grano, medida aditiva, semiaditiva, no aditiva, esquema estrella, copo de nieve, SCD, clave sustituta, dimensión conformada, tabla calendario, partición, linaje.**

## 16. Referencias

- Kimball, R. y Ross, M. *The Data Warehouse Toolkit*, 3.ª ed.
- Inmon, W. H. *Building the Data Warehouse*.
- Databricks. *What is a lakehouse?* <https://www.databricks.com/glossary/data-lakehouse>
- Delta Lake. <https://docs.delta.io/>
- Microsoft Learn. *Star schema guidance*. <https://learn.microsoft.com/en-us/power-bi/guidance/star-schema>
- dbt. *Best practices*. <https://docs.getdbt.com/guides/best-practices>

**Consultado:** 2026-12-12.

---

**Siguiente:** [01-modelado-dimensional.md](01-modelado-dimensional.md) · **Volver:** [README](../README.md)
