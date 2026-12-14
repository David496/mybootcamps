# Informe técnico — Pipeline SQL + Python

**Cliente:** Andes Retail Perú S.A.C. (caso simulado)
**Autor:** Analista de datos / automatización
**Fecha:** 2026-12-12
**Datos:** CSV sintéticos del bootcamp
**Herramientas:** Python 3.12, pandas, sqlite3, SQL, PostgreSQL (variante de producción)

---

## 1. Resumen ejecutivo

Se construyó un pipeline reproducible que extrae **6 500 ventas, 80 clientes y 24 productos**, ejecuta **9 controles de calidad**, carga una base SQLite, aplica vistas SQL y exporta tres marts: mensual, por categoría y por cliente.

En la ejecución de referencia:

- **9/9 controles correctos.**
- **35 meses** en el mart mensual.
- **4 categorías** y **80 clientes**.
- **1,07 segundos** de duración.
- **0** intervenciones manuales.

El pipeline **falla de forma controlada** si un archivo falta, si hay duplicados, referencias huérfanas o si los totales no cuadran. No publica resultados parciales.

---

## 2. Problema

El cierre mensual se hacía en Excel:

1. Descargar archivos.
2. Copiar y pegar.
3. Cruzar tablas manualmente.
4. Revisar totales "a ojo".
5. Armar el reporte.

Problemas:

- No hay validación sistemática.
- Los errores se detectan tarde.
- No hay historial de ejecuciones.
- Depende de una persona.
- Los números cambian entre versiones.

El pipeline reemplaza ese proceso por pasos explícitos y verificables.

---

## 3. Diseño

```text
CSV
 → Extract (pandas)
 → Validate (contratos + controles)
 → Load (SQLite / PostgreSQL)
 → Transform (SQL)
 → Export (CSV)
 → Log + resumen
```

### 3.1 Separación de responsabilidades

| Etapa | Responsable | Por qué |
|---|---|---|
| Extract | Python | Leer archivos y tipos |
| Validate | Python | Falla rápido, mensajes claros |
| Load | Python / SQL | Carga masiva |
| Transform | SQL | Agregaciones auditables |
| Export | Python | Entrega a BI |
| Log | Python | Trazabilidad |

### 3.2 Idempotencia

Cada ejecución:

- elimina y recrea `analytics.db`;
- sobrescribe los CSV;
- vuelve a crear las vistas.

El resultado es el mismo si se ejecuta una o diez veces con los mismos insumos.

### 3.3 Fail-fast

Si falla una validación, el pipeline devuelve código 1 y no exporta marts. Esto evita que un reporte con datos incompletos llegue a la gerencia.

---

## 4. Controles implementados

| # | Control | Regla | Resultado |
|---|---|---|---|
| 1 | Columnas de ventas | Todas presentes | OK |
| 2 | Columnas de clientes | Todas presentes | OK |
| 3 | Columnas de productos | Todas presentes | OK |
| 4 | Filas de ventas | 6 500 | OK |
| 5 | Duplicados `venta_id + linea` | 0 | OK |
| 6 | Integridad referencial | 0 huérfanos | OK |
| 7 | Venta neta total | S/ 40 550 916,45 ± 0,05 | OK |
| 8 | Margen bruto total | S/ 14 007 125,30 ± 0,05 | OK |
| 9 | Fechas e importes | Reglas de rango | OK |

**Nota:** los controles 1-3 son de contrato; 4-9 son de negocio y calidad.

---

## 5. Resultados

### 5.1 Mart mensual

- 35 filas (2024-01 a 2026-11).
- Ventas, margen, margen %, órdenes, clientes, unidades y ticket.
- Listo para una serie temporal en Power BI.

### 5.2 Mart por categoría

| Categoría | Ventas (S/) | Margen % | Participación |
|---|---:|---:|---:|
| Tecnología | 17 455 164,00 | 26,02 % | 43,04 % |
| Mobiliario | 13 337 122,05 | 38,81 % | 32,89 % |
| Servicios | 9 223 134,80 | 45,14 % | 22,74 % |
| Insumos | 535 495,60 | 23,50 % | 1,32 % |

### 5.3 Mart por cliente

- 80 filas.
- Ranking por venta, margen, segmento y departamento.
- Base para RFM y gestión de cuentas.

### 5.4 Salidas

```text
output/
├── analytics.db
├── kpi_mensual.csv
├── kpi_categoria.csv
├── kpi_cliente.csv
├── resumen_ejecucion.json
└── pipeline.log
```

---

## 6. Manejo de errores

| Escenario | Comportamiento | Código |
|---|---|---|
| Archivo faltante | Mensaje con ruta | 1 |
| Columna faltante | Lista de faltantes | 1 |
| Duplicados | Cuenta y detiene | 1 |
| FK huérfana | Cuenta y detiene | 1 |
| Total distinto | Diferencia y detiene | 1 |
| SQL inválido | Rollback | 1 |
| Error inesperado | Log con traza | 1 |
| Éxito | Resumen y salidas | 0 |

### Ejemplo de mensaje

```text
2026-12-12 10:00:00 | ERROR | Pipeline detenido: Hay 3 duplicados en venta_id + linea
```

---

## 7. Decisiones y trade-offs

| Decisión | Alternativa | Motivo |
|---|---|---|
| SQLite local | PostgreSQL obligatorio | Demo sin instalar servidor |
| Full refresh | Carga incremental | Simplicidad y datos pequeños |
| Pandas para validar | SQL constraints | Mensajes claros y tempranos |
| SQL para marts | Todo en pandas | Agregaciones auditables |
| CSV de salida | Solo base de datos | Consumo fácil en Excel/BI |

### ¿Por qué no todo en Python?

Porque SQL es más claro para agregaciones y permite que otra persona audite la lógica. Python es mejor para orquestar, validar y manejar archivos.

### ¿Por qué no todo en SQL?

Porque la validación de tipos, el manejo de archivos y los mensajes de error son más expresivos en Python.

---

## 8. Limitaciones

- SQLite no replica permisos, concurrencia ni funciones de PostgreSQL.
- Carga completa; no incremental.
- Sin orquestador (Airflow, Prefect, cron).
- Sin tests unitarios formales; las validaciones son de datos.
- Sin monitoreo ni alertas.
- Sin integración con Power BI Service.
- Datos sintéticos.
- El log no rota; en producción usar rotación.

---

## 9. Recomendaciones

| # | Acción | Beneficio | Plazo |
|---|---|---|---|
| 1 | Agregar tests unitarios de funciones | Menos regresiones | 1 semana |
| 2 | Programar ejecución con cron/Airflow | Cierre automático | 2 semanas |
| 3 | Implementar carga incremental | Escalabilidad | 1 mes |
| 4 | Agregar alertas por correo/Teams | Detección temprana | 2 semanas |
| 5 | Migrar a PostgreSQL en producción | Permisos y concurrencia | 1 mes |
| 6 | Publicar marts en Power BI | Autoservicio | 2 semanas |
| 7 | Documentar linaje y dueño de datos | Gobierno | 1 mes |

---

## 10. Cómo reproducir

```bash
# Desde la raíz del repositorio
python proyectos/05-sql-python-integracion/python/pipeline.py

# Ver resultados
cat proyectos/05-sql-python-integracion/output/resumen_ejecucion.json
```

Para PostgreSQL:

```bash
psql -U postgres -d bootcamp -f proyectos/05-sql-python-integracion/sql/pipeline_postgresql.sql
```

---

## 11. Anexos

- `python/pipeline.py`.
- `sql/consultas_mart.sql`.
- `sql/pipeline_postgresql.sql`.
- `output/resumen_ejecucion.json`.
- `output/pipeline.log`.

**Descargo:** datos simulados con fines educativos.
