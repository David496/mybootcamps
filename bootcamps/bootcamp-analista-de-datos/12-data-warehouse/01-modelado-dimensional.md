# Modelado dimensional: hechos, dimensiones y grano

> El modelado dimensional no empieza con tablas: empieza con la pregunta "¿qué evento quiero medir y a qué nivel?". La respuesta es el grano, y el grano lo condiciona todo.

---

## 1. Del proceso de negocio al modelo

### Pasos

1. Elige un proceso: ventas, inventario, gastos, campañas.
2. Declara el grano: una línea de pedido, un movimiento, un mes.
3. Identifica medidas: monto, cantidad, margen.
4. Identifica dimensiones: quién, qué, cuándo, dónde, cómo.
5. Define claves.
6. Valida contra preguntas reales.

### Ejemplo

| Pregunta | Hecho | Grano | Dimensiones |
|---|---|---|---|
| ¿Cuánto vendimos por canal? | Ventas | Línea de venta | Fecha, canal, producto, cliente |
| ¿Cómo evolucionó el stock? | Inventario | Movimiento | Fecha, producto, almacén, tipo |
| ¿Cumplimos el presupuesto? | Presupuesto | Mes/cuenta/área | Fecha, cuenta, área |

Si el grano no responde la pregunta, el modelo está mal.

---

## 2. Tabla de hechos

### Características

- Claves foráneas a dimensiones.
- Medidas numéricas.
- Grano uniforme.
- Puede tener claves degeneradas (número de pedido).
- No debería contener atributos descriptivos que pertenecen a dimensiones.

### Tipos

| Tipo | Descripción | Ejemplo |
|---|---|---|
| Transaccional | Una fila por evento | Línea de venta |
| Periódico | Una fila por periodo | Stock mensual, presupuesto |
| Acumulativo | Una fila por proceso con hitos | Pedido con fechas de creación, envío, entrega |

### Medidas

- **Aditivas:** se pueden sumar en todas las dimensiones (venta neta).
- **Semiaditivas:** se pueden sumar en algunas dimensiones, no en el tiempo (saldo de inventario).
- **No aditivas:** no se suman (margen %, precio promedio).

```sql
-- Mal: sumar un porcentaje
SUM(margen_pct)

-- Bien: recalcular
SUM(margen_bruto_pen) / NULLIF(SUM(venta_neta_pen), 0)
```

---

## 3. Dimensiones

### Atributos

Una dimensión contiene:

- Clave sustituta.
- Clave natural.
- Atributos descriptivos.
- Atributos de agrupación (categoría, región).
- Metadatos (vigencia, origen).

### Clave sustituta vs natural

| Clave | Ventaja | Riesgo |
|---|---|---|
| Natural (`cliente_id`) | Legible, viene de la fuente | Puede cambiar o reutilizarse |
| Sustituta (entero) | Estable, eficiente, permite SCD | Requiere mapeo |

En un DW, la clave sustituta es la práctica habitual. La natural se conserva para trazabilidad.

### Dimensión conformada

Una dimensión compartida por varios hechos, con el mismo significado y claves. Ejemplo: `DimFecha`, `DimCliente`, `DimProducto`. Permite comparar procesos sin contradicciones.

### Dimensión degenerada

Un identificador de negocio que vive en la tabla de hechos: número de pedido, número de factura. No amerita una dimensión propia.

---

## 4. Esquema estrella

```sql
CREATE TABLE dim_fecha (
    fecha_key INTEGER PRIMARY KEY,
    fecha DATE NOT NULL UNIQUE,
    anio SMALLINT NOT NULL,
    trimestre SMALLINT NOT NULL,
    mes SMALLINT NOT NULL,
    nombre_mes TEXT NOT NULL,
    dia SMALLINT NOT NULL,
    dia_semana SMALLINT NOT NULL,
    nombre_dia TEXT NOT NULL,
    es_fin_semana BOOLEAN NOT NULL,
    anio_mes TEXT NOT NULL
);

CREATE TABLE dim_cliente (
    cliente_key INTEGER PRIMARY KEY,
    cliente_id TEXT NOT NULL,
    nombre TEXT,
    segmento TEXT,
    ciudad TEXT,
    departamento TEXT,
    fecha_alta DATE,
    es_actual BOOLEAN NOT NULL DEFAULT TRUE,
    vigente_desde DATE,
    vigente_hasta DATE
);

CREATE TABLE dim_producto (
    producto_key INTEGER PRIMARY KEY,
    producto_id TEXT NOT NULL,
    nombre TEXT,
    categoria TEXT,
    subcategoria TEXT,
    proveedor_id TEXT,
    precio_lista_pen NUMERIC(12,2)
);

CREATE TABLE fact_ventas (
    venta_id TEXT NOT NULL,
    linea INTEGER NOT NULL,
    fecha_key INTEGER NOT NULL REFERENCES dim_fecha(fecha_key),
    cliente_key INTEGER NOT NULL REFERENCES dim_cliente(cliente_key),
    producto_key INTEGER NOT NULL REFERENCES dim_producto(producto_key),
    canal TEXT NOT NULL,
    cantidad INTEGER NOT NULL,
    venta_neta_pen NUMERIC(14,2) NOT NULL,
    costo_total_pen NUMERIC(14,2) NOT NULL,
    margen_bruto_pen NUMERIC(14,2) NOT NULL,
    PRIMARY KEY (venta_id, linea)
);
```

### Por qué funciona

- El usuario filtra por atributos de dimensión.
- Las medidas se agregan en el hecho.
- Los joins son predecibles.
- El rendimiento es bueno.

---

## 5. SCD: dimensiones que cambian

### Tipo 1

```sql
UPDATE dim_cliente
SET ciudad = 'Arequipa'
WHERE cliente_id = 'C001';
```

Sobrescribe. Simple, pero pierde la historia.

### Tipo 2

```sql
-- Cerrar la versión anterior
UPDATE dim_cliente
SET vigente_hasta = DATE '2026-05-31',
    es_actual = FALSE
WHERE cliente_id = 'C001' AND es_actual = TRUE;

-- Insertar la nueva versión
INSERT INTO dim_cliente (
    cliente_key, cliente_id, nombre, segmento, ciudad,
    vigente_desde, vigente_hasta, es_actual
)
VALUES (
    1001, 'C001', 'Cliente Andino', 'Corporativo', 'Arequipa',
    DATE '2026-06-01', NULL, TRUE
);
```

Las ventas anteriores siguen apuntando a la versión antigua; las nuevas, a la nueva.

### Tipo 3

Columnas `ciudad_actual` y `ciudad_anterior`. Útil para comparaciones puntuales, limitado para historia completa.

### Decisión

Pregunta: ¿necesitas analizar el pasado con el atributo que tenía el cliente en ese momento?

- Sí: tipo 2.
- No: tipo 1.
- Solo último cambio: tipo 3.

---

## 6. Tabla calendario

```sql
INSERT INTO dim_fecha (
    fecha_key, fecha, anio, trimestre, mes, nombre_mes,
    dia, dia_semana, nombre_dia, es_fin_semana, anio_mes
)
SELECT
    TO_CHAR(d, 'YYYYMMDD')::INTEGER,
    d,
    EXTRACT(YEAR FROM d),
    EXTRACT(QUARTER FROM d),
    EXTRACT(MONTH FROM d),
    TO_CHAR(d, 'TMMonth'),
    EXTRACT(DAY FROM d),
    EXTRACT(ISODOW FROM d),
    TO_CHAR(d, 'TMDay'),
    EXTRACT(ISODOW FROM d) IN (6, 7),
    TO_CHAR(d, 'YYYY-MM')
FROM generate_series(DATE '2024-01-01', DATE '2027-12-31', INTERVAL '1 day') AS d;
```

### Usos

- Mostrar meses sin ventas.
- Comparar mismo periodo del año anterior.
- Calcular días hábiles.
- Agregar por semana, trimestre o año fiscal.
- Evitar depender de fechas dispersas en los hechos.

---

## 7. Modelado de un caso: ventas

### Grano

Una línea de venta (`venta_id`, `linea`).

### Hechos

`cantidad`, `precio_unitario`, `descuento`, `venta_neta`, `costo_total`, `margen_bruto`.

### Dimensiones

Fecha, cliente, producto, vendedor, canal.

### Preguntas que el modelo debe responder

1. Ventas por mes y canal.
2. Margen por categoría.
3. Top clientes por margen.
4. Ticket promedio (ventas / pedidos distintos).
5. Evolución del descuento promedio ponderado.
6. Clientes que compraron en 2025 pero no en 2026.

### Validación

```sql
-- Total del hecho vs fuente
SELECT SUM(venta_neta_pen) FROM fact_ventas;       -- 40550916.45
SELECT SUM(venta_neta_pen) FROM staging.stg_ventas; -- debe coincidir

-- Grano único
SELECT COUNT(*) FROM (
    SELECT venta_id, linea FROM fact_ventas
    GROUP BY venta_id, linea HAVING COUNT(*) > 1
) d; -- debe ser 0
```

---

## 8. Errores frecuentes

- No declarar el grano.
- Mezclar líneas y pedidos en la misma tabla.
- Sumar medidas no aditivas.
- Usar la clave natural como clave de dimensión y reutilizarla.
- Implementar SCD tipo 1 y luego querer historia.
- No incluir fechas sin ventas en el calendario.
- Duplicar dimensiones con nombres distintos.
- Hacer joins sin validar cardinalidad.
- Ignorar la zona horaria en eventos.
- No documentar el modelo.

---

## 9. Ejercicio

1. Declara el grano de ventas, presupuesto e inventario.
2. Dibuja el esquema estrella de ventas.
3. Escribe el DDL de las dimensiones y el hecho.
4. Implementa una SCD tipo 2 para clientes.
5. Crea la tabla calendario para 2024-2027.
6. Valida los totales contra `ventas.csv`.
7. Responde 5 preguntas de negocio con el modelo.
8. Documenta una limitación.

---

## 10. Referencias

- Kimball, R. y Ross, M. *The Data Warehouse Toolkit*, 3.ª ed.
- Microsoft Learn. *Star schema guidance*. <https://learn.microsoft.com/en-us/power-bi/guidance/star-schema>
- Microsoft Learn. *Slowly changing dimensions*. <https://learn.microsoft.com/en-us/power-bi/guidance/star-schema>
- PostgreSQL. *CREATE TABLE*. <https://www.postgresql.org/docs/current/sql-createtable.html>
- dbt. *Dimensional modeling*. <https://docs.getdbt.com/>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [02-arquitectura-dw-lakehouse.md](02-arquitectura-dw-lakehouse.md)
