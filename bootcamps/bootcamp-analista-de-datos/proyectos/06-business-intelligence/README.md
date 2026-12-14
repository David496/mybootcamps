# Proyecto 06 — Business Intelligence integral

> **Pregunta central:** ¿cómo pasar de cuatro archivos CSV dispersos a un modelo BI confiable, seguro y útil para decidir, sin ocultar las limitaciones de los datos?

**Rol simulado:** Analista BI en Andes Retail Perú S.A.C.
**Herramientas:** PostgreSQL, Python (pandas, SQLite), Power BI Desktop/Service, DAX, Git.
**Datos:** ventas 2024-01 a 2026-11, presupuesto y gastos 2024-2026, inventario 2025-2026.

---

## 1. Contexto de negocio

Andes Retail vende tecnología, mobiliario, insumos y servicios en seis departamentos del Perú. Cada área tiene su propio Excel: Comercial reporta ventas, Finanzas controla el presupuesto, Operaciones sigue movimientos de almacén y Marketing mide campañas. Los números no coinciden y las reuniones se pierden discutiendo cifras.

La gerencia pide una **sola fuente de verdad** para el cierre mensual: un modelo BI que integre ventas, margen, presupuesto, gasto e inventario, con permisos por departamento y un tablero que distinga lo que se sabe de lo que no.

Este proyecto no se limita a construir visualizaciones. Documenta requisitos, diseña un esquema estrella, implementa el ETL, define medidas DAX, aplica RLS y especifica un tablero de seis páginas.

## 2. Preguntas de negocio

1. ¿Cómo evolucionan ventas netas, margen y ticket por mes y año?
2. ¿Qué categorías, canales y departamentos explican el resultado?
3. ¿Qué clientes concentran el ingreso y cuánto riesgo hay en el top 10?
4. ¿Cómo se ejecuta el presupuesto por área y cuenta?
5. ¿Qué productos concentran el flujo de inventario y qué datos faltan para gestionar stock?
6. ¿Cómo restringir el acceso por departamento sin duplicar reportes?
7. ¿Qué controles garantizan que el tablero no publique cifras inconsistentes?

## 3. Datos utilizados

| Archivo | Granularidad | Filas | Uso |
|---|---|---:|---|
| `datasets/raw/ventas.csv` | Línea de venta | 6 500 | Ventas, margen, clientes, productos |
| `datasets/raw/clientes.csv` | Cliente | 80 | Segmento, geografía, alta |
| `datasets/raw/productos.csv` | Producto | 24 | Categoría, costo, tipo |
| `datasets/raw/vendedores.csv` | Vendedor | 6 | Zona, ingreso |
| `datasets/raw/presupuesto.csv` | Año-mes-área-cuenta | 700 | Presupuesto |
| `datasets/raw/gastos.csv` | Documento | 700 | Gasto real |
| `datasets/raw/inventario_movimientos.csv` | Movimiento | 1 800 | Flujo de inventario |

**Controles:** venta neta `S/ 40 550 916,45`; margen bruto `S/ 14 007 125,30 (34,54 %)`; 3 304 órdenes; 80 clientes; 24 productos.

**Naturaleza:** datos 100 % sintéticos, semilla `20261212`. Ver `DATASETS.md`.

## 4. Estructura

```text
06-business-intelligence/
├── README.md
├── sql/
│   └── modelo_bi.sql              # DDL, ETL, vistas, calidad y RLS
├── python/
│   └── construir_modelo_bi.py     # modelo SQLite y validaciones
├── dax/
│   └── medidas.dax                # 40+ medidas y expresión RLS
├── docs/
│   ├── modelo-semantico.md        # arquitectura, modelo, tablero y gobierno
│   └── informe.md                 # informe ejecutivo del proyecto
└── output/                        # se crea al ejecutar el script
```

## 5. Cómo ejecutarlo

### Python (modelo local verificable)

Desde la raíz del repositorio:

```bash
python proyectos/06-business-intelligence/python/construir_modelo_bi.py
```

Genera:

- `output/analytics_bi.db`: base SQLite con 8 dimensiones y 4 hechos.
- `output/kpi_mensual.csv`: 35 meses.
- `output/kpi_categoria.csv`, `output/kpi_canal.csv`, `output/kpi_departamento.csv`.
- `output/control_modelo.json`: 12 controles y conteos.

El script no modifica los CSV originales. Falla si un total no reconcilia o si hay claves huérfanas.

### PostgreSQL (modelo de producción)

```bash
psql -U postgres -d bootcamp -f proyectos/06-business-intelligence/sql/modelo_bi.sql
```

Crea el esquema `bi`, carga los CSV con `\copy`, construye dimensiones y hechos, vistas de KPI, controles y una demostración de RLS. Requiere PostgreSQL 15+ y ejecutar `psql` desde la raíz.

### Power BI

1. Abre Power BI Desktop.
2. Importa las tablas del esquema `bi` (o los CSV si no tienes PostgreSQL).
3. Marca `dim_tiempo` como tabla de fechas.
4. Crea las relaciones del documento [modelo-semantico.md](docs/modelo-semantico.md).
5. Copia las medidas de [`dax/medidas.dax`](dax/medidas.dax).
6. Construye las seis páginas según la especificación.
7. Configura RLS y pruébala con **Ver como rol**.
8. Publica en un workspace de práctica y documenta la URL.

> No se incluye un archivo `.pbix` fabricado. El repositorio entrega el modelo, las medidas y la especificación para que construyas el tablero con tu propia cuenta.

## 6. Arquitectura

```text
CSV → staging → validación → esquema estrella bi → modelo semántico → DAX → RLS → dashboard
```

| Capa | Archivo / herramienta |
|---|---|
| Staging y transformación | `sql/modelo_bi.sql` |
| Modelo local reproducible | `python/construir_modelo_bi.py` |
| Semántica y medidas | `dax/medidas.dax` |
| Especificación del tablero | `docs/modelo-semantico.md` |
| Validación | `output/control_modelo.json` |

## 7. Modelo estrella

| Tipo | Tablas | Filas |
|---|---|---:|
| Dimensiones | `dim_tiempo`, `dim_cliente`, `dim_producto`, `dim_vendedor`, `dim_canal`, `dim_geografia`, `dim_area`, `dim_cuenta` | 1 096 + 80 + 24 + 6 + 4 + 15 + 5 + 16 |
| Hechos | `fact_ventas`, `fact_presupuesto`, `fact_gastos`, `fact_inventario` | 6 500 + 700 + 700 + 1 800 |

**Decisiones clave:**

- Claves sustitutas en dimensiones.
- Una dimensión de tiempo compartida.
- Hechos separados por grano y semántica.
- Geografía independiente del cliente.
- `dim_producto[tipo]` separa físicos de servicios.
- Sin relaciones muchos-a-muchos entre hechos.

## 8. Medidas DAX

El archivo [`dax/medidas.dax`](dax/medidas.dax) incluye medidas de:

- Ventas, margen, órdenes, ticket, unidades y descuento ponderado.
- YTD, año anterior, variación YoY, MoM, ventanas de 3 y 12 meses.
- Ranking y concentración de clientes y productos.
- Presupuesto, gasto, ejecución, desviación y semáforo.
- Inventario con advertencia explícita.
- RLS dinámico por correo y departamento.

Las medidas usan `DIVIDE` para evitar divisiones por cero y están agrupadas por dominio.

## 9. Seguridad

| Rol | Acceso |
|---|---|
| Gerencia | Todos los departamentos |
| Finanzas | Todos los departamentos |
| Comercial Lima | Solo Lima |
| Comercial Arequipa | Solo Arequipa |
| Usuario no registrado | Sin filas |

La expresión de RLS falla cerrada: si el correo no está en `seguridad_usuario`, no se muestran datos. Se valida con **Ver como rol** en Power BI Desktop y con la tabla de seguridad en PostgreSQL.

## 10. Hallazgos principales

Con los datos sintéticos:

- **Ventas:** `S/ 40,55 M` acumulados; **3 304 órdenes**; ticket promedio `S/ 12 273,28`; 80 clientes.
- **Margen:** `S/ 14,01 M (34,54 %)`. Es estable en el tiempo, pero varía por categoría: Servicios **45,14 %**, Mobiliario **38,81 %**, Tecnología **26,02 %**, Insumos **23,50 %**.
- **Mix:** Tecnología concentra **43,05 %** del ingreso y solo **26,02 %** de margen. Es la principal palanca de mezcla.
- **Canales:** Corporativo `S/ 12,03 M (29,67 %)`, Tienda `S/ 11,54 M (28,46 %)`, Online `S/ 11,29 M (27,84 %)`, Distribuidor `S/ 5,69 M (14,03 %)`. Los márgenes por canal son parecidos (33,9 %-34,9 %).
- **Geografía:** Lima `S/ 19,75 M (48,71 %)`; Piura `S/ 6,31 M (15,55 %)`; Arequipa `S/ 4,81 M (11,86 %)`.
- **Clientes:** top 10 = **15,96 %** del ingreso; top 20 = **30,44 %**. Concentración moderada.
- **Presupuesto:** gasto real `S/ 30,25 M` vs. presupuesto `S/ 32,16 M`; ejecución **94,06 %**. Todas las áreas están por debajo del 100 %.
- **Inventario:** 1 800 movimientos; 12 de 20 productos físicos con balance negativo; 303 movimientos de servicios. **No se puede calcular stock real** sin inventario inicial.

> Cifras sobre datos sintéticos. No son resultados de una empresa real.

## 11. Recomendaciones

| # | Acción | Responsable | Indicador | Plazo |
|---|---|---|---|---|
| 1 | Publicar el modelo con los 12 controles en OK | BI / Datos | Controles aprobados | 30 días |
| 2 | Usar el tablero en el cierre mensual | Gerencia / Finanzas | Cierre con una sola cifra | 60 días |
| 3 | Revisar el mix de Tecnología vs. Servicios/Mobiliario | Comercial | Margen consolidado | 90 días |
| 4 | Auditar la calibración de gastos | Finanzas / Datos | Resultado coherente | 30 días |
| 5 | Cargar stock inicial y excluir servicios del inventario | Operaciones | Stock real y 0 servicios | 45 días |
| 6 | Revisar RLS y permisos trimestralmente | Seguridad / BI | 0 accesos indebidos | Trimestral |
| 7 | Documentar dueños y linaje de cada tabla | Datos | Catálogo completo | 60 días |

### Cómo medir el éxito

- Tiempo de cierre mensual.
- Número de versiones distintas de una misma cifra.
- Controles de calidad aprobados.
- Usuarios activos por rol.
- Incidencias de acceso.
- Satisfacción de gerencia con el tablero (encuesta simple).

## 12. Limitaciones

- Datos sintéticos; no representan una empresa real.
- El gasto no está calibrado con el margen: el resultado operativo no es interpretable.
- Sin stock inicial ni conteo físico: el balance de inventario no es stock.
- `fecha_alta` inconsistente en 41 de 80 clientes.
- Sin plan contable jerárquico ni centro de costo normalizado.
- Sin forecast, escenarios ni simulación.
- El `.pbix` no está incluido; se especifica para construirlo.
- RLS no protege exportaciones ni capturas de pantalla.
- El modelo no reemplaza un data warehouse corporativo ni un proceso de gobierno formal.

## 13. Entregables

- `sql/modelo_bi.sql`: DDL, ETL, vistas, calidad y RLS.
- `python/construir_modelo_bi.py`: modelo SQLite y validaciones.
- `dax/medidas.dax`: medidas y seguridad.
- `docs/modelo-semantico.md`: arquitectura, modelo, tablero y gobierno.
- `docs/informe.md`: informe ejecutivo.
- `output/`: base, KPI y control de calidad.
- Este README.

## 14. Descripción para el CV

> **Business Intelligence integral (PostgreSQL, Power BI, DAX, Python).** Diseñé un esquema estrella de 8 dimensiones y 4 hechos para 6 500 ventas, 700 gastos y 1 800 movimientos, con 12 controles de calidad y reconciliación de `S/ 40,55 M`. Especifiqué 40+ medidas DAX, un tablero de 6 páginas y RLS por departamento; documenté las limitaciones de calibración del gasto y de stock para evitar conclusiones erróneas.

## 15. Referencias

- Microsoft. *Star schema guidance*. <https://learn.microsoft.com/power-bi/guidance/star-schema>
- Microsoft. *Row-level security*. <https://learn.microsoft.com/power-bi/enterprise/service-admin-rls>
- Microsoft. *DAX reference*. <https://learn.microsoft.com/dax/>
- PostgreSQL. *Documentation*. <https://www.postgresql.org/docs/>
- Kimball, R. y Ross, M. *The Data Warehouse Toolkit*.
- `DATASETS.md`, `12-data-warehouse/01-modelado-dimensional.md`, `07-power-bi/README.md`.

**Consultado:** 2026-12-12.

---

**Anterior:** [05-sql-python-integracion](../05-sql-python-integracion/README.md) · **Siguiente:** [07-proyecto-final](../07-proyecto-final/README.md) · **Volver:** [README](../../README.md)
