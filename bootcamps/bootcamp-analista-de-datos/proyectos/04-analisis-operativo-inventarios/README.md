# Proyecto 04 — Análisis operativo e inventarios

> **Pregunta central:** ¿qué productos explican el consumo, dónde hay riesgo de quiebre y qué problemas de datos impiden confiar en el stock?

**Rol simulado:** Analista de operaciones en Andes Retail Perú S.A.C.
**Herramientas:** PostgreSQL, Python (pandas), Excel/Power BI.
**Datos:** 1 800 movimientos de inventario, 24 productos, 5 proveedores y 3 almacenes (2025-01 a 2026-11).

---

## 1. Contexto de negocio

Andes Retail gestiona tres almacenes (Lima, Arequipa y Trujillo) y vende productos físicos y servicios. El área de operaciones reporta "faltantes" y "excesos" sin una base común. La gerencia pide responder:

1. ¿Qué productos concentran el consumo y justifican control estricto?
2. ¿Qué movimientos no cuadran y por qué?
3. ¿Qué productos requieren reposición según lead time y demanda?
4. ¿Podemos calcular rotación y stock con los datos actuales?

La última pregunta es clave: la respuesta honesta es **no con rigor**, porque faltan saldos iniciales. El proyecto demuestra cómo detectarlo y qué hacer al respecto.

## 2. Preguntas de negocio

1. ¿Cómo se distribuyen entradas, salidas y ajustes por producto, categoría y almacén?
2. ¿Qué productos generan el mayor valor de salida (ABC)?
3. ¿Qué productos tienen balance negativo de movimientos?
4. ¿Hay servicios con movimientos de inventario? ¿Por qué es un problema?
5. ¿Qué punto de reorden sugerido corresponde a cada producto?
6. ¿Qué calidad tienen los datos de costo, proveedor y fecha?
7. ¿Qué acciones se recomiendan para el control de inventario?

## 3. Datos utilizados

| Archivo | Granularidad | Filas | Uso |
|---|---|---|---|
| `datasets/raw/inventario_movimientos.csv` | Movimiento | 1 800 | Entradas, salidas, ajustes |
| `datasets/raw/productos.csv` | Producto | 24 | Categoría, costo, proveedor |
| `datasets/raw/proveedores.csv` | Proveedor | 5 | Lead time |
| `datasets/raw/ventas.csv` | Línea de venta | 6 500 | Demanda vendida (contraste) |

**Naturaleza:** datos 100 % sintéticos, semilla `20261212`.

**Problema central:** no existe archivo de **stock inicial**. Con solo movimientos, el "stock final" es un **balance de movimientos**, no un inventario físico. Por eso 12 de 20 productos físicos quedan con balance negativo, lo que es imposible en la realidad y confirma que falta la apertura o que hay movimientos no registrados.

## 4. Estructura

```text
04-analisis-operativo-inventarios/
├── README.md
├── sql/
│   └── analisis_inventarios.sql
├── python/
│   └── analisis_inventarios.py
├── docs/
│   └── informe.md
└── output/
```

## 5. Cómo ejecutarlo

### SQL

Desde la raíz:

```bash
psql -U postgres -d bootcamp -f proyectos/04-analisis-operativo-inventarios/sql/analisis_inventarios.sql
```

Crea el esquema `ops`, carga los CSV y construye vistas de flujo, ABC, punto de reorden y calidad.

### Python

```bash
python proyectos/04-analisis-operativo-inventarios/python/analisis_inventarios.py
```

Genera `output/flujo_producto.csv`, `output/abc.csv`, `output/punto_reorden.csv`, `output/calidad.json` y `output/resumen.json`.

## 6. Metodología

### 6.1 Flujo por producto

```text
Balance de movimientos = Entradas - Salidas + Ajustes
```

Se llama **balance**, no stock. Para obtener stock real se necesita inventario inicial y conteo físico.

### 6.2 ABC de consumo

- Valor de salida = unidades salidas × costo unitario.
- Se ordena de mayor a menor y se acumula.
- **A:** hasta ~80 % del valor.
- **B:** 80-95 %.
- **C:** 95-100 %.
- El ABC se basa en valor de consumo, no en unidades ni en margen.

### 6.3 Punto de reorden sugerido

```text
Demanda diaria = salidas / días del periodo
Punto de reorden = demanda diaria × lead time × factor de seguridad (1,5)
```

Es una **estimación**, no una política de inventario. Requiere validar estacionalidad, nivel de servicio y costo de quiebre.

### 6.4 Calidad

- Servicios con movimientos (no deberían tener inventario físico).
- Balance negativo.
- Ajustes negativos.
- Costos que no coinciden con el maestro.
- Movimientos sin proveedor en entradas.
- Duplicados y fechas fuera de rango.

## 7. Hallazgos principales

- **1 800 movimientos**: 784 entradas, 891 salidas y 125 ajustes. Periodo: 2025-01-01 a 2026-11-30.
- **303 movimientos corresponden a 4 productos de Servicios**, que no deberían tener inventario físico. Es un error de modelado o de registro.
- **12 de 20 productos físicos** tienen balance negativo (por ejemplo, Papel bond: -554 unidades; Docking Station: -376; Laptop Essential: -289). Sin stock inicial, el balance no es un inventario; el dato no permite afirmar que haya quiebre real.
- **10 productos concentran el 79,9 % del valor de salidas**; 11 explican el 85,1 %. El control ABC debe priorizar ese grupo.
- El valor de salidas físicas al costo es **S/ 12 175 898,39**. Los mayores: Sofá modular (S/ 1 265 857,80), Mouse ergonómico (S/ 1 174 596,55), Silla ergonómica (S/ 1 152 205,83) y Router WiFi 6 (S/ 1 079 986,68).
- Los costos de los 1 800 movimientos coinciden con el maestro de productos: buena consistencia de costo.
- Los ajustes suman +53 unidades netas, pero incluyen -118 y +171: hay correcciones en ambas direcciones. Mobiliario tiene ajuste neto negativo (-12), lo que requiere revisión.
- Lima y Trujillo muestran más salidas que entradas; Arequipa está casi equilibrado. Sin transferencias registradas, no se puede explicar el flujo entre almacenes.

> Cifras sobre datos sintéticos. No son inventarios reales.

## 8. Recomendaciones

| Prioridad | Acción | Indicador | Plazo |
|---|---|---|---|
| 1 | Incorporar stock inicial y conteo físico por almacén | Diferencia conteo vs. sistema | 15 días |
| 2 | Excluir Servicios del inventario físico | Movimientos de servicios | 15 días |
| 3 | Investigar los 12 productos con balance negativo | Causa raíz por producto | 30 días |
| 4 | Implementar ABC y política de reorden para los 10 productos A | Quiebres y exceso de stock | 60 días |
| 5 | Registrar transferencias entre almacenes | Cuadre por almacén | 30 días |
| 6 | Revisar ajustes negativos y su autorización | Ajustes documentados | 30 días |
| 7 | Calcular rotación con saldos iniciales y finales | Rotación por producto | 60 días |

### Cómo medir

- Diferencia entre conteo físico y sistema.
- Quiebres de stock por producto A.
- Días de inventario.
- Rotación por producto.
- Ajustes como % de las salidas.

## 9. Limitaciones

- **No hay stock inicial ni conteo físico**: no se puede calcular stock real ni rotación rigurosa.
- Los movimientos de servicios contaminan el análisis físico.
- No hay transferencias entre almacenes.
- No hay información de recepción, lote, vencimiento ni ubicación.
- El punto de reorden es una estimación con factor fijo, sin nivel de servicio.
- Los datos son sintéticos y las cantidades no representan una operación real.
- El valor de salida usa costo del maestro, no costo promedio ponderado.

## 10. Entregables

- `sql/analisis_inventarios.sql`: flujo, ABC, reorden, calidad y consultas de dashboard.
- `python/analisis_inventarios.py`: cálculo reproducible y exportación.
- `docs/informe.md`: informe ejecutivo con la limitación de stock inicial.
- Este README.

## 11. Descripción para el CV

> **Análisis operativo e inventarios (SQL, Python).** Analicé 1 800 movimientos de tres almacenes, detecté que 12 de 20 productos físicos tenían balance negativo por falta de stock inicial y que 303 movimientos correspondían a servicios. Clasifiqué el consumo con ABC (10 productos = 79,9 % del valor) y propuse puntos de reorden según lead time y demanda.

## 12. Referencias

- PostgreSQL. *Documentation*. <https://www.postgresql.org/docs/>
- Chopra, S. y Meindl, P. *Supply Chain Management*.
- CSCMP. *Inventory management*. <https://cscmp.org/>
- `DATASETS.md` y `plantillas/informe-ejecutivo.md`.

**Consultado:** 2026-12-12.

---

**Anterior:** [03-analisis-financiero](../03-analisis-financiero/README.md) · **Siguiente:** [05-sql-python-integracion](../05-sql-python-integracion/README.md) · **Volver:** [README](../../README.md)
