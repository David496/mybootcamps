# Datasets del bootcamp

> Datos sintéticos reproducibles para practicar sin exponer información real. Todos los nombres, correos, teléfonos, empresas y transacciones son ficticios.

---

## 1. Por qué datos sintéticos

Un bootcamp necesita datos que:

- No contengan información personal ni confidencial.
- Permitan reproducir exactamente los mismos resultados.
- Cubran ventas, clientes, productos, inventario, finanzas y marketing.
- Tengan problemas realistas: nulos, duplicados potenciales, fechas, categorías, valores atípicos y stock negativo.

La synthetic data **no reproduce** el comportamiento de una empresa real. Sirve para aprender el método, no para sacar conclusiones de mercado. Cualquier hallazgo de los proyectos es un ejercicio académico.

---

## 2. Cómo se generaron

El script [`scripts/generar_datasets.py`](scripts/generar_datasets.py):

- Usa una semilla fija (`20261212`) para que los archivos sean reproducibles.
- Genera 6 500 líneas de ventas entre 2024-01-01 y 2026-11-30.
- Crea 80 clientes, 24 productos, 6 vendedores y 5 proveedores.
- Genera presupuesto y gastos mensuales por área y cuenta (2024-2026).
- Genera 1 800 movimientos de inventario en 3 almacenes.
- Genera 24 campañas de marketing con funnel (impresiones, clics, leads, conversiones).
- Escribe los CSV con BOM UTF-8 para facilitar la apertura en Excel en español.
- Crea `api_productos.json` como respuesta simulada de una API.

Para regenerar:

```bash
python scripts/generar_datasets.py
```

Los archivos se sobrescriben. No edites manualmente los CSV si quieres conservar la reproducibilidad; crea una copia en `datasets/raw/` con otro nombre o documenta la modificación.

---

## 3. Archivos

| Archivo | Filas | Grano | Uso principal |
|---|---:|---|---|
| `ventas.csv` | 6 500 | Línea de venta | Proyectos 01, 02, 03, 06, 07 |
| `clientes.csv` | 80 | Cliente | Segmentación, RFM, cohortes |
| `productos.csv` | 24 | Producto | Análisis de categorías y márgenes |
| `vendedores.csv` | 6 | Vendedor | Performance comercial |
| `proveedores.csv` | 5 | Proveedor | Inventario y lead time |
| `presupuesto.csv` | 700 | Área-cuenta-mes | Control de gestión |
| `gastos.csv` | 700 | Gasto mensual | Variaciones y margen neto |
| `inventario_movimientos.csv` | 1 800 | Movimiento | Stock, rotación, ABC |
| `campanias_marketing.csv` | 24 | Campaña | Funnel, CAC, ROAS |
| `api_productos.json` | 24 productos | Producto | Práctica de APIs |
| `resumen_generacion.json` | — | Metadatos | Verificación |

### Vista rápida de relaciones

```mermaid
erDiagram
    CLIENTES ||--o{ VENTAS : compra
    PRODUCTOS ||--o{ VENTAS : contiene
    VENDEDORES ||--o{ VENTAS : vende
    PRODUCTOS ||--o{ INVENTARIO_MOVIMIENTOS : mueve
    PROVEEDORES ||--o{ PRODUCTOS : suministra
    PROVEEDORES ||--o{ INVENTARIO_MOVIMIENTOS : entrega
    PRESUPUESTO ||--o{ GASTOS : compara
    CAMPANIAS_MARKETING }o--|| CLIENTES : atrae
```

> `CAMPANIAS_MARKETING` no tiene una clave foránea directa a `CLIENTES` en estos datos. La relación es conceptual: una campaña atrae clientes, pero el dataset no traza atribución individual. Esto es una limitación que debes declarar al analizar marketing.

---

## 4. Diccionario rápido

### ventas.csv

| Campo | Tipo | Descripción |
|---|---|---|
| `venta_id` | texto | Identificador de la transacción; se repite en varias líneas |
| `linea` | entero | Número de línea dentro de la venta |
| `fecha` | fecha ISO | Fecha de la venta |
| `cliente_id` | texto | FK a `clientes.csv` |
| `producto_id` | texto | FK a `productos.csv` |
| `vendedor_id` | texto | FK a `vendedores.csv` |
| `canal` | texto | Tienda, Online, Corporativo, Distribuidor |
| `cantidad` | entero | Unidades vendidas |
| `precio_unitario_pen` | decimal | Precio de lista en soles |
| `descuento_pct` | decimal | Descuento aplicado (0-0.25) |
| `costo_unitario_pen` | decimal | Costo unitario en soles |
| `venta_neta_pen` | decimal | `cantidad * precio_unitario * (1 - descuento)` |
| `costo_total_pen` | decimal | `cantidad * costo_unitario` |
| `margen_bruto_pen` | decimal | `venta_neta - costo_total` |

**Grano:** una fila = una línea de una venta. Para contar transacciones, usa `COUNT(DISTINCT venta_id)`, no `COUNT(*)`.

### clientes.csv

| Campo | Tipo | Descripción |
|---|---|---|
| `cliente_id` | texto | PK |
| `nombre` | texto | Nombre ficticio |
| `segmento` | texto | Corporativo, Pyme, Retail |
| `ciudad` | texto | Ciudad ficticia |
| `departamento` | texto | Departamento del Perú |
| `fecha_alta` | fecha | Alta del cliente |
| `canal_adquisicion` | texto | Origen declarado |
| `email` | texto | Correo ficticio `@example.com` |
| `telefono` | texto | Teléfono ficticio |

### productos.csv

| Campo | Tipo | Descripción |
|---|---|---|
| `producto_id` | texto | PK |
| `nombre` | texto | Nombre del producto |
| `categoria` | texto | Tecnología, Mobiliario, Insumos, Servicios |
| `subcategoria` | texto | Subcategoría |
| `precio_lista_pen` | decimal | Precio de lista |
| `costo_unitario_pen` | decimal | Costo estándar |
| `activo` | texto | Sí/No |
| `proveedor_id` | texto | FK a proveedores |

### presupuesto.csv y gastos.csv

| Campo | Descripción |
|---|---|
| `anio`, `mes` | Periodo |
| `area` | Comercial, Operaciones, Tecnología, Marketing, Administración |
| `cuenta` | Cuenta de gasto |
| `presupuesto_pen` | Presupuesto mensual |
| `monto_pen` | Gasto real (en `gastos.csv`) |
| `centro_costo`, `proveedor`, `estado` | Atributos operativos del gasto |

### inventario_movimientos.csv

| Campo | Descripción |
|---|---|
| `movimiento_id` | PK |
| `fecha` | Fecha del movimiento |
| `producto_id` | FK |
| `almacen` | ALM-LIMA, ALM-AREQUIPA, ALM-TRUJILLO |
| `tipo_movimiento` | Entrada, Salida, Ajuste |
| `cantidad` | Unidades; en Ajuste puede ser negativa |
| `costo_unitario_pen` | Costo del movimiento |
| `proveedor_id` | Proveedor en entradas |
| `documento` | Documento ficticio |

> El stock no viene calculado. Debes definirlo: stock actual = stock inicial + entradas - salidas + ajustes. No hay `stock_inicial` en el dataset; una convención es asumir 0 al inicio y declararlo como supuesto, o cargar un inventario inicial ficticio. Si el resultado es negativo, es una señal de calidad de datos, no un error de SQL.

### campanias_marketing.csv

| Campo | Descripción |
|---|---|
| `campania_id` | PK |
| `fecha_inicio`, `fecha_fin` | Periodo |
| `canal` | Google Ads, Meta Ads, Email, LinkedIn, Eventos |
| `segmento_objetivo` | Corporativo, Pyme, Retail |
| `impresiones`, `clics`, `leads`, `conversiones` | Funnel |
| `costo_pen` | Inversión |
| `ingresos_atribuidos_pen` | Ingreso atribuido (ficticio) |

---

## 5. Cómo cargar en PostgreSQL

### Opción A: pgAdmin

1. Crea la base `bootcamp_datos`.
2. Crea las tablas con los tipos correctos.
3. Usa **Import/Export Data** y selecciona el CSV.
4. Marca `Header` y codificación UTF-8.
5. Revisa que los decimales usen punto y las fechas ISO.

### Opción B: psql con `\copy`

```sql
CREATE TABLE clientes (
    cliente_id TEXT PRIMARY KEY,
    nombre TEXT,
    segmento TEXT,
    ciudad TEXT,
    departamento TEXT,
    fecha_alta DATE,
    canal_adquisicion TEXT,
    email TEXT,
    telefono TEXT
);

\copy clientes FROM 'datasets/raw/clientes.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
```

Para `ventas`, define las columnas y carga:

```sql
CREATE TABLE ventas (
    venta_id TEXT,
    linea INTEGER,
    fecha DATE,
    cliente_id TEXT,
    producto_id TEXT,
    vendedor_id TEXT,
    canal TEXT,
    cantidad INTEGER,
    precio_unitario_pen NUMERIC(12,2),
    descuento_pct NUMERIC(5,4),
    costo_unitario_pen NUMERIC(12,2),
    venta_neta_pen NUMERIC(14,2),
    costo_total_pen NUMERIC(14,2),
    margen_bruto_pen NUMERIC(14,2),
    PRIMARY KEY (venta_id, linea)
);

\copy ventas FROM 'datasets/raw/ventas.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
```

### Opción C: Python + pandas

```python
import pandas as pd
from sqlalchemy import create_engine

engine = create_engine("postgresql+psycopg2://postgres:tu_password@localhost:5432/bootcamp_datos")
ventas = pd.read_csv("datasets/raw/ventas.csv", parse_dates=["fecha"])
ventas.to_sql("ventas", engine, if_exists="replace", index=False)
```

No publiques tu contraseña. Usa variables de entorno o un archivo `.env` ignorado por Git.

---

## 6. Problemas de calidad intencionales y no intencionales

| Situación | Dónde | Qué hacer |
|---|---|---|
| Stock puede quedar negativo | inventario | Investigar supuesto inicial o movimientos faltantes; no “corregir” sin evidencia |
| Nombres con acentos | CSV | Verificar codificación UTF-8 al cargar |
| `proveedor_id` vacío en salidas | inventario | Es esperado: una salida no tiene proveedor |
| `venta_id` repetido | ventas | Es esperado por el grano de línea; no eliminar duplicados sin entender |
| Campañas sin atribución individual | marketing | No atribuir ventas a campañas sin un modelo definido |
| Fechas futuras | ventas hasta 2026-11-30 | Verificar el corte temporal del análisis |
| Precios sintéticos | productos | No representan precios de mercado |
| Datos faltantes | no se introdujeron masivamente | Practica imputación con un subconjunto o crea un escenario propio documentado |

---

## 7. Datasets públicos recomendados

Si quieres practicar con datos reales, verifica la licencia y la fecha de descarga. No los subas a GitHub si la licencia no lo permite.

| Dataset | Fuente | Uso |
|---|---|---|
| Superstore Sales | [Kaggle: Superstore Dataset](https://www.kaggle.com/datasets/vivek468/superstore-dataset-final) | Ventas, margen, regiones |
| Online Retail II | [UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii) | Transacciones, RFM, cohortes |
| Brazilian E-Commerce (Olist) | [Kaggle: Brazilian E-Commerce](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) | Múltiples tablas, logística, reviews |
| NYC Taxi Trips | [NYC TLC](https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page) | Grandes volúmenes, fechas, geografía |
| Chinook | [GitHub: lerocha/chinook-database](https://github.com/lerocha/chinook-database) | Modelo relacional para SQL |
| Northwind | [GitHub: pthom/northwind_psql](https://github.com/pthom/northwind_psql) | SQL clásico, joins |
| Titanic | [Kaggle: Titanic](https://www.kaggle.com/c/titanic) | Clasificación básica, limpieza |
| Iris | [UCI Iris](https://archive.ics.uci.edu/dataset/53/iris) | Estadística y clustering |
| Google Analytics sample | [BigQuery public datasets](https://cloud.google.com/bigquery/public-data) | Analytics web |
| Datos abiertos Perú | [datosabiertos.gob.pe](https://www.datosabiertos.gob.pe/) | Contexto peruano, sector público |

**Advertencia:** las URLs y licencias pueden cambiar. Descarga desde la fuente oficial y cita la versión/fecha.

---

## 8. Ética y privacidad

- No uses datos personales reales sin base legal, consentimiento o anonimización adecuada.
- No subas a GitHub teléfonos, correos, documentos, direcciones ni identificadores.
- Los correos `@example.com` y teléfonos de este dataset son ficticios.
- Si trabajas con datos de una empresa, aplica el principio de mínimo privilegio y las políticas internas.
- La seudonimización no es anonimización: si existe una tabla de correspondencia, sigue siendo dato personal.
- En Perú, revisa la Ley 29733 y su Reglamento (D.S. 016-2024-JUS). Ver [marco legal peruano](18-gobierno-seguridad-datos/01-marco-legal-peru.md).

---

## 9. Diccionarios detallados

- [Ventas](datasets/diccionarios-de-datos/ventas.md)
- [Clientes](datasets/diccionarios-de-datos/clientes.md)
- [Productos e inventario](datasets/diccionarios-de-datos/productos-inventario.md)
- [Finanzas](datasets/diccionarios-de-datos/finanzas.md)
- [Marketing](datasets/diccionarios-de-datos/marketing.md)

---

**Relacionado:** [README](README.md) · [Proyectos](proyectos/README.md) · [Herramientas](HERRAMIENTAS.md) · [Plantilla de diccionario](plantillas/diccionario-de-datos.md)
