# Arquitectura ETL/ELT y capas de datos

> La arquitectura no es un dibujo bonito: es la decisión de dónde ocurre cada transformación y quién es responsable de cada capa.

---

## 1. Comparación ETL vs ELT

| Aspecto | ETL | ELT |
|---|---|---|
| Orden | Extraer, transformar, cargar | Extraer, cargar, transformar |
| Cómputo | Servidor intermedio | Motor del warehouse |
| Datos crudos | No siempre se conservan | Se conservan |
| Flexibilidad | Menor | Mayor |
| Herramientas | Informatica, SSIS, Talend | dbt, SQL, Spark |
| Costo | Depende del servidor | Depende del warehouse |
| Auditoría | Más difícil sin capas | Mejor con raw preservado |

En cloud, ELT es común porque el warehouse tiene potencia y almacenamiento relativamente barato. Pero ETL sigue siendo válido cuando hay restricciones de privacidad o volumen.

---

## 2. Capas

### Raw / Bronze

- Copia fiel de la fuente.
- Sin transformaciones de negocio.
- Puede incluir columnas técnicas: `_archivo`, `_fecha_carga`, `_hash`.
- Sirve para reprocesar.

```sql
CREATE TABLE raw.ventas (
    venta_id TEXT,
    linea INTEGER,
    fecha TEXT,
    cliente_id TEXT,
    producto_id TEXT,
    vendedor_id TEXT,
    canal TEXT,
    cantidad TEXT,
    precio_unitario_pen TEXT,
    descuento_pct TEXT,
    costo_unitario_pen TEXT,
    venta_neta_pen TEXT,
    costo_total_pen TEXT,
    margen_bruto_pen TEXT,
    _archivo TEXT,
    _fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

**Nota:** en raw, los tipos pueden ser texto para no perder información. El tipado ocurre en staging.

### Staging / Silver

- Limpieza.
- Tipado.
- Normalización.
- Deduplicación.
- Validaciones.
- Una fila por entidad o por grano definido.

```sql
CREATE TABLE staging.stg_ventas AS
SELECT
    venta_id,
    linea,
    fecha::DATE AS fecha,
    UPPER(TRIM(cliente_id)) AS cliente_id,
    UPPER(TRIM(producto_id)) AS producto_id,
    UPPER(TRIM(vendedor_id)) AS vendedor_id,
    INITCAP(TRIM(canal)) AS canal,
    cantidad::INTEGER AS cantidad,
    precio_unitario_pen::NUMERIC(12,2) AS precio_unitario_pen,
    descuento_pct::NUMERIC(5,4) AS descuento_pct,
    costo_unitario_pen::NUMERIC(12,2) AS costo_unitario_pen,
    venta_neta_pen::NUMERIC(14,2) AS venta_neta_pen,
    costo_total_pen::NUMERIC(14,2) AS costo_total_pen,
    margen_bruto_pen::NUMERIC(14,2) AS margen_bruto_pen
FROM raw.ventas
WHERE venta_id IS NOT NULL;
```

### Intermediate

- Lógica reutilizable.
- Cruces entre entidades.
- Cálculos intermedios.
- No se expone al usuario final.

```sql
CREATE VIEW intermediate.int_ventas_cliente AS
SELECT
    v.*,
    c.segmento,
    c.departamento
FROM staging.stg_ventas v
LEFT JOIN staging.stg_clientes c USING (cliente_id);
```

### Marts / Gold

- Modelos para consumo.
- Hechos y dimensiones.
- Métricas de negocio.
- Optimizados para BI.

```sql
CREATE TABLE marts.fct_ventas AS
SELECT
    venta_id,
    linea,
    fecha,
    cliente_id,
    producto_id,
    vendedor_id,
    canal,
    cantidad,
    venta_neta_pen,
    margen_bruto_pen
FROM staging.stg_ventas;
```

---

## 3. Convenciones de nombres

| Prefijo | Capa | Ejemplo |
|---|---|---|
| `raw_` | Raw | `raw_ventas` |
| `stg_` | Staging | `stg_ventas` |
| `int_` | Intermediate | `int_ventas_cliente` |
| `dim_` | Dimensión | `dim_clientes` |
| `fct_` | Hecho | `fct_ventas` |
| `mart_` | Mart agregado | `mart_ventas_mensual` |

Elige una convención y documéntala. La consistencia importa más que el nombre exacto.

---

## 4. Batch, micro-batch y streaming

### Batch

- Se ejecuta cada hora, día o mes.
- Procesa un bloque.
- Fácil de recuperar.
- Ideal para reportes.

### Micro-batch

- Lotes pequeños cada pocos minutos.
- Usa Spark Structured Streaming o similares.
- Más complejo.

### Streaming

- Evento por evento.
- Latencia baja.
- Requiere colas, ventanas, estado, Exactly-once.
- Costoso.

### Criterio

| Necesidad | Modo |
|---|---|
| Reporte diario | Batch |
| Alertas de fraude | Streaming |
| Dashboard cada 15 min | Micro-batch |
| Cierre mensual | Batch |

No uses streaming para un KPI que se revisa una vez al mes.

---

## 5. Diseño de un pipeline

```mermaid
flowchart LR
    A[CSV ventas] --> B[raw.ventas]
    C[CSV clientes] --> D[raw.clientes]
    E[API productos] --> F[raw.productos]
    B --> G[stg_ventas]
    D --> H[stg_clientes]
    F --> I[stg_productos]
    G --> J[int_ventas]
    H --> J
    I --> J
    J --> K[fct_ventas]
    H --> L[dim_clientes]
    I --> M[dim_productos]
    K --> N[BI]
    L --> N
    M --> N
```

### Decisiones

- ¿Dónde se valida?
- ¿Dónde se deduplica?
- ¿Dónde se calculan métricas?
- ¿Qué se conserva para auditoría?
- ¿Cómo se reprocesa un periodo?

---

## 6. Esquema de control

Una tabla de control registra cada ejecución:

```sql
CREATE TABLE control.ejecuciones (
    ejecucion_id BIGSERIAL PRIMARY KEY,
    pipeline TEXT NOT NULL,
    inicio TIMESTAMP NOT NULL,
    fin TIMESTAMP,
    estado TEXT NOT NULL,
    filas_leidas INTEGER,
    filas_escritas INTEGER,
    mensaje TEXT,
    archivo_origen TEXT,
    hash_origen TEXT
);
```

### Estados

- `EN_PROCESO`
- `OK`
- `FALLIDO`
- `ADVERTENCIA`

Esto permite monitorear y auditar.

---

## 7. Reprocesamiento

Si un mes se cargó mal:

1. Identifica el periodo afectado.
2. Borra la partición de ese periodo en staging y marts.
3. Vuelve a cargar desde raw.
4. Ejecuta tests.
5. Registra la corrección.

Nunca edites manualmente el mart sin dejar rastro. Si lo haces, documenta la excepción.

---

## 8. Costos en la nube

- El almacenamiento suele ser barato; el cómputo es el costo principal.
- Un `SELECT *` sobre terabytes cuesta.
- Las tablas materializadas consumen espacio.
- Los reintentos infinitos consumen.
- Programa alertas de presupuesto.
- Apaga recursos de desarrollo.

Diseña para el volumen real, no para el peor escenario imaginario.

---

## 9. Seguridad por capa

| Capa | Acceso |
|---|---|
| Raw | Equipo de datos; datos sensibles restringidos |
| Staging | Analistas y engineers |
| Intermediate | Equipo de datos |
| Marts | Analistas y BI |
| Reportes | Usuarios según RLS |

Aplica mínimo privilegio. Enmascara datos personales en capas de consumo.

---

## 10. Ejercicio

1. Dibuja el flujo de tus cinco CSV a un mart.
2. Define el esquema de raw, staging y marts.
3. Escribe el DDL de tres tablas.
4. Define la clave de cada capa.
5. Explica cómo reprocesarías un mes.
6. Define tres tests.
7. Documenta los supuestos.

---

## 11. Referencias

- dbt. *Best practices*. <https://docs.getdbt.com/guides/best-practices>
- Kimball y Ross. *The Data Warehouse Toolkit*.
- Kleppmann, M. *Designing Data-Intensive Applications*.
- Microsoft Learn. *Data ingestion patterns*. <https://learn.microsoft.com/en-us/azure/architecture/data-guide/technology-choices/data-ingestion>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [02-pipelines-validacion.md](02-pipelines-validacion.md)
