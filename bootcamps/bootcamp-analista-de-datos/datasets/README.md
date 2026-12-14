# Datasets de práctica

> Todos los datos de esta carpeta son **sintéticos**, generados con fines educativos por `scripts/generar_datasets.py` con semilla `20261212`. No representan a una empresa real ni contienen datos personales de personas reales.

---

## 1. Contenido

| Archivo | Filas | Grano | Descripción |
|---|---:|---|---|
| `raw/ventas.csv` | 6 500 | línea de venta | Ventas 2024-01 a 2026-11, cuatro canales |
| `raw/clientes.csv` | 80 | cliente | Segmento, ciudad, departamento, fecha de alta |
| `raw/productos.csv` | 24 | producto | Categoría, subcategoría, precio, costo, proveedor |
| `raw/vendedores.csv` | 6 | vendedor | Zona y fecha de ingreso |
| `raw/proveedores.csv` | 5 | proveedor | Categoría y lead time |
| `raw/presupuesto.csv` | 700 | año-mes-área-cuenta | Presupuesto mensual por cuenta |
| `raw/gastos.csv` | 700 | gasto | Gasto real por área, cuenta y periodo |
| `raw/inventario_movimientos.csv` | 1 800 | movimiento | Entradas, salidas y ajustes por producto/almacén |
| `raw/campanias_marketing.csv` | 24 | campaña | Impresiones, clics, leads, conversiones, costo, ingresos |
| `raw/api_productos.json` | 24 | producto | Respuesta simulada de API |
| `raw/resumen_generacion.json` | — | metadatos | Semilla, conteos y totales de control |

Los diccionarios detallados están en [`diccionarios-de-datos/`](diccionarios-de-datos/).

---

## 2. Cómo regenerar

Desde la raíz del repositorio:

```bash
python scripts/generar_datasets.py
```

El script:

1. Fija la semilla `20261212`.
2. Genera clientes, productos, vendedores, proveedores.
3. Genera ventas con estacionalidad, descuentos y márgenes.
4. Genera presupuesto, gastos, inventario y campañas.
5. Escribe los CSV en UTF-8 y un JSON de resumen.
6. No descarga datos externos.

**Advertencia:** si modificas el script, los totales cambiarán. Actualiza los valores de control en `DATASETS.md` y en los proyectos. No edites los CSV a mano si necesitas reproducibilidad.

---

## 3. Carga en PostgreSQL

La forma recomendada es usar el esquema del módulo 04:

```bash
createdb bootcamp_datos
psql -U postgres -d bootcamp_datos -f 04-sql/00-setup.sql
```

El script crea las tablas y ejecuta `\copy` desde `datasets/raw/`. Debes ejecutarlo desde la raíz del repositorio para que las rutas relativas funcionen.

### Carga manual con `\copy`

```sql
\copy clientes FROM 'datasets/raw/clientes.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
\copy productos FROM 'datasets/raw/productos.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
\copy ventas FROM 'datasets/raw/ventas.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
```

### Carga con Python

```python
import pandas as pd
from sqlalchemy import create_engine

engine = create_engine("postgresql+psycopg2://postgres:password@localhost:5432/bootcamp_datos")
ventas = pd.read_csv("datasets/raw/ventas.csv", parse_dates=["fecha"])
ventas.to_sql("ventas", engine, if_exists="append", index=False)
```

No publiques credenciales. Usa variables de entorno o un archivo `.env` ignorado por Git.

---

## 4. Carga en Excel o Power BI

- **Excel:** Datos → Obtener datos → Desde texto/CSV. Verifica codificación UTF-8 y separador coma.
- **Power Query:** cambia tipos explícitamente (`fecha` a Fecha, montos a Número decimal, `descuento_pct` a Porcentaje).
- **Power BI:** usa `Obtener datos → Texto/CSV`; para PostgreSQL, `Obtener datos → Base de datos → PostgreSQL`.
- No cargues columnas que no necesitas; el modelo será más liviano.

---

## 5. Reglas y convenciones

- Fechas en ISO `AAAA-MM-DD`.
- Montos en soles peruanos (`PEN`), con dos decimales.
- `descuento_pct` entre 0 y 1 (0.15 = 15 %).
- `venta_neta_pen = cantidad * precio_unitario_pen * (1 - descuento_pct)`.
- `costo_total_pen = cantidad * costo_unitario_pen`.
- `margen_bruto_pen = venta_neta_pen - costo_total_pen`.
- Una fila de `ventas` es una línea, no una transacción completa. Una transacción se identifica por `venta_id`.
- `inventario_movimientos` no incluye stock inicial; el stock debe derivarse y declararse como estimado.

---

## 6. Calidad y limitaciones

### Lo que los datos permiten practicar

- Análisis descriptivo y segmentación.
- Tendencias, variaciones y comparaciones.
- Modelo estrella y medidas DAX.
- RFM, cohortes y churn con definiciones explícitas.
- Presupuesto vs real y análisis de variaciones.
- Rotación, cobertura y ABC.
- Funnels de marketing y ROAS.
- ETL, validaciones y automatización.

### Lo que no permiten concluir

- No son datos de una empresa real: los hallazgos son ejercicios metodológicos.
- No hay devoluciones, anulaciones ni notas de crédito.
- No hay costos indirectos completos ni estado de resultados auditable.
- No hay datos de competencia, elasticidad de precio ni satisfacción del cliente.
- No hay stock inicial confiable; el stock es una estimación.
- Las campañas tienen ingresos atribuidos simulados; no prueban causalidad.
- Los clientes son ficticios y no corresponden a personas reales.

### Sesgos introducidos por el generador

- La estacionalidad y los descuentos siguen reglas programadas.
- Los segmentos y categorías tienen distribuciones fijas.
- No hay valores faltantes masivos ni errores sucios por defecto; la limpieza se practica con ejercicios controlados.
- Los outliers existen, pero no representan crisis reales.

---

## 7. Integridad referencial

El generador garantiza que:

- Cada venta tiene un `cliente_id`, `producto_id` y `vendedor_id` existentes.
- Cada producto tiene un `proveedor_id` existente.
- Cada movimiento de inventario tiene un producto existente.
- Los presupuestos y gastos comparten la misma combinación de año, mes, área y cuenta.

Puedes verificar con:

```sql
SELECT COUNT(*) FROM ventas v
LEFT JOIN clientes c ON c.cliente_id = v.cliente_id
WHERE c.cliente_id IS NULL;
```

Debe devolver 0. Si no, revisa la carga.

---

## 8. Privacidad y uso

- Los datos son ficticios; aun así, trátalos con las mismas reglas que usarías con datos reales.
- No los presentes como información confidencial de una empresa.
- Si los publicas, indica claramente que son sintéticos y cita este repositorio.
- Para datos reales, aplica la Ley 29733 y su Reglamento (D.S. 016-2024-JUS), minimización, finalidad y seguridad.

---

## 9. Estructura de carpetas

```text
datasets/
├── README.md
├── diccionarios-de-datos/
│   ├── ventas.md
│   ├── clientes.md
│   ├── productos-inventario.md
│   ├── finanzas.md
│   └── marketing.md
└── raw/
    ├── ventas.csv
    ├── clientes.csv
    ├── productos.csv
    ├── vendedores.csv
    ├── proveedores.csv
    ├── presupuesto.csv
    ├── gastos.csv
    ├── inventario_movimientos.csv
    ├── campanias_marketing.csv
    ├── api_productos.json
    └── resumen_generacion.json
```

---

**Volver:** [README.md](../README.md) · **Diccionarios:** [ventas](diccionarios-de-datos/ventas.md) · [clientes](diccionarios-de-datos/clientes.md) · [productos e inventario](diccionarios-de-datos/productos-inventario.md) · [finanzas](diccionarios-de-datos/finanzas.md) · [marketing](diccionarios-de-datos/marketing.md)
