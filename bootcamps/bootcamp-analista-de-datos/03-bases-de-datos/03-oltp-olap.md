# OLTP vs OLAP: sistemas transaccionales y analíticos

> Un sistema que registra una venta y un sistema que analiza un millón de ventas tienen objetivos distintos. Confundirlos produce consultas lentas, bloqueos y decisiones sobre datos inconsistentes.

---

## 1. OLTP

**Online Transaction Processing:** sistemas orientados a operaciones del día a día.

### Características

- Muchas transacciones pequeñas.
- Lecturas y escrituras frecuentes.
- Datos normalizados.
- Consistencia fuerte.
- Baja latencia por operación.
- Registros actualizados en tiempo real.

### Ejemplos

- ERP: registrar una factura.
- CRM: actualizar un cliente.
- Inventario: descontar stock.
- Banca: transferir dinero.

### Consultas típicas

```sql
SELECT * FROM ventas WHERE venta_id = 'F000001';
UPDATE inventario SET stock = stock - 1 WHERE producto_id = 'PR001';
```

### Riesgos para analistas

- Consultas pesadas pueden bloquear operaciones.
- `SELECT *` sobre millones de filas afecta a todos.
- Los datos cambian mientras consultas.
- El esquema normalizado requiere muchos joins.

---

## 2. OLAP

**Online Analytical Processing:** sistemas orientados a consultas analíticas.

### Características

- Menos transacciones, consultas grandes.
- Lecturas masivas y agregaciones.
- Datos históricos.
- Modelo dimensional (estrella/copo).
- Optimizado para escaneo y summarización.
- Actualización batch o micro-batch.

### Ejemplos

- Data warehouse.
- Data mart.
- Cubo OLAP.
- Modelo semántico de Power BI.

### Consultas típicas

```sql
SELECT
    DATE_TRUNC('month', fecha) AS mes,
    canal,
    SUM(venta_neta) AS ventas,
    SUM(margen_bruto) AS margen
FROM ventas
WHERE fecha >= DATE '2026-01-01'
GROUP BY 1, 2
ORDER BY 1, 2;
```

---

## 3. Comparación

| Dimensión | OLTP | OLAP |
|---|---|---|
| Objetivo | Operar | Analizar |
| Usuarios | Operadores, sistemas | Analistas, gerencia |
| Operaciones | Insert/update/delete | Select/agregaciones |
| Volumen por consulta | Pocas filas | Millones de filas |
| Frecuencia | Alta | Media/baja |
| Esquema | Normalizado | Dimensional |
| Historial | Actual | Histórico |
| Índices | Para transacciones | Para consultas analíticas |
| Consistencia | Estricta | Depende del proceso |
| Latencia | Milisegundos | Segundos/minutos |

---

## 4. Por qué no analizar directamente el OLTP

### Problemas

- **Rendimiento:** una consulta analítica puede consumir CPU y bloquear.
- **Modelo:** los joins son complejos y propensos a errores.
- **Historial:** el OLTP puede sobrescribir datos; no guarda versiones.
- **Calidad:** los datos operativos tienen reglas locales.
- **Seguridad:** no quieres que un analista acceda a toda la base de producción.

### Soluciones

- Réplica de lectura.
- Extractos batch a un warehouse.
- ETL/ELT.
- Modelo dimensional.
- Dataset certificado.

---

## 5. Esquema normalizado vs dimensional

### Normalizado (OLTP)

```text
clientes → ventas ← venta_detalle → productos
```

Muchas tablas, poca redundancia, joins frecuentes.

### Dimensional (OLAP)

```text
dim_clientes ← fact_ventas → dim_productos
                  ↑
             dim_fecha
```

Menos joins, más legibilidad analítica, agregaciones rápidas.

No son enemigos: el OLTP protege la operación; el OLAP facilita el análisis. El ETL/ELT conecta ambos.

---

## 6. Data Warehouse y Data Mart

- **Data Warehouse:** repositorio central, integrado, histórico.
- **Data Mart:** subconjunto orientado a un área (ventas, finanzas, marketing).
- **Staging:** área temporal de carga y limpieza.
- **ODS:** Operational Data Store, copia integrada cercana al tiempo real.

```mermaid
flowchart LR
    A[ERP/CRM] --> B[Staging]
    C[Archivos/APIs] --> B
    B --> D[Data Warehouse]
    D --> E[Data Mart Ventas]
    D --> F[Data Mart Finanzas]
    E --> G[Power BI]
    F --> G
```

---

## 7. Cuándo usar cada uno

| Necesidad | Solución |
|---|---|
| Registrar una venta | OLTP |
| Ver el stock actual | OLTP o réplica |
| Analizar ventas de 3 años | OLAP/warehouse |
| Dashboard diario | Modelo semántico sobre warehouse o réplica |
| Reporte regulatorio | Warehouse con controles |
| Prueba de una hipótesis | Extracto controlado o dataset analítico |

---

## 8. Buenas prácticas para analistas

- No ejecutes consultas pesadas en producción sin autorización.
- Usa la réplica o el warehouse.
- Filtra por fecha y partición.
- Evita `SELECT *`.
- Documenta el periodo y la fuente.
- Verifica si el dato es histórico o actual.
- Coordina con el equipo de datos si necesitas una tabla nueva.
- No copies datos personales a tu equipo local.

## 9. Errores frecuentes

- Analizar el OLTP en hora punta.
- Asumir que el warehouse está actualizado al segundo.
- Comparar un dato operativo con uno del warehouse sin revisar el corte.
- Usar el mismo modelo para operar y analizar.
- No documentar la ventana de actualización.

## 10. Práctica

1. Identifica en tu empresa (o en el caso) qué sistemas son OLTP.
2. Diseña un flujo de extracción a un data mart.
3. Escribe una consulta OLTP y una OLAP para la misma pregunta.
4. Explica por qué no usarías la OLTP para el dashboard.
5. Define la frecuencia de actualización.

## 11. Referencias

- Kimball, R. y Ross, M. *The Data Warehouse Toolkit*.
- Inmon, W. H. *Building the Data Warehouse*.
- PostgreSQL. *Concurrency control*. <https://www.postgresql.org/docs/current/mvcc.html>
- Microsoft Learn. *Data warehouse vs OLTP*. <https://learn.microsoft.com/en-us/azure/architecture/data-guide/relational-data/online-transaction-processing>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Relacionado:** [12-data-warehouse](../12-data-warehouse/README.md)
