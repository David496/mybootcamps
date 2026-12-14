# Modelo semántico y especificación del tablero BI

**Proyecto:** 06 — Business Intelligence integral
**Empresa simulada:** Andes Retail Perú S.A.C.
**Autor:** Analista BI
**Fecha:** 2026-12-12
**Datos:** sintéticos, ventas 2024-01 a 2026-11; presupuesto y gastos 2024-2026; inventario 2025-2026.

---

## 1. Objetivo

Diseñar una solución BI de punta a punta que permita a la gerencia responder cuatro preguntas con una sola fuente de verdad:

1. ¿Cómo evolucionan las ventas y el margen?
2. ¿Qué clientes, productos y territorios explican el resultado?
3. ¿Cómo se ejecuta el presupuesto por área y cuenta?
4. ¿Qué se puede afirmar sobre inventario y qué no?

La solución incluye requisitos, modelo estrella, ETL, modelo semántico, medidas DAX, seguridad, tablero y plan de validación.

---

## 2. Requisitos de negocio

| # | Requisito | Stakeholder | Prioridad | Criterio de aceptación |
|---|---|---|---|---|
| R1 | Ver ventas netas y margen por mes, año y YTD | Gerencia comercial | Alta | Cifras reconcilian con `S/ 40 550 916,45` y `S/ 14 007 125,30` |
| R2 | Comparar año actual vs. año anterior | Gerencia comercial | Alta | Variación YTD reproducible |
| R3 | Analizar categoría, canal y departamento | Comercial | Alta | Participaciones suman 100 % |
| R4 | Ranking y concentración de clientes | Comercial / KAM | Media | Top 10 y top 20 identificados |
| R5 | Presupuesto vs. real por área y cuenta | Finanzas | Alta | Ejecución y desviación por área |
| R6 | Semáforo de ejecución presupuestal | Finanzas | Media | Umbrales documentados |
| R7 | Ver flujo de inventario y alertas | Operaciones | Media | El tablero advierte que no hay stock real |
| R8 | Restringir ventas por departamento | Gerencia / Seguridad | Alta | RLS probado con 3 usuarios |
| R9 | Actualización mensual | TI / BI | Media | Ventana y dueño definidos |
| R10 | Exportar a Excel y PDF | Todos | Baja | Sin pérdida de medidas clave |

### Fuera de alcance

- Devoluciones, notas de crédito y cobranzas.
- Costeo por actividad o utilidad neta.
- Inventario físico y valorización de stock.
- Pronóstico y simulación de escenarios.
- Aplicación transaccional o edición de datos.

---

## 3. Arquitectura

```mermaid
flowchart LR
    A[CSV del ERP simulado] --> B[Staging PostgreSQL]
    B --> C[Validación y limpieza]
    C --> D[Esquema estrella bi]
    D --> E[Modelo semántico Power BI]
    E --> F[Medidas DAX]
    E --> G[RLS]
    F --> H[Dashboard 6 páginas]
    G --> H
    H --> I[Power BI Service]
    I --> J[Usuarios: gerencia, comercial, finanzas, operaciones]
```

### Capas

| Capa | Implementación | Responsable |
|---|---|---|
| Fuente | CSV sintéticos en `datasets/raw/` | Datos |
| Staging | Tablas `bi.stg_*` | Analista BI |
| Integración | Dimensiones y hechos `bi.dim_*`, `bi.fact_*` | Analista BI |
| Semántica | Modelo Power BI, relaciones, medidas, jerarquías | Analista BI |
| Presentación | Dashboard y narrativa | Analista BI |
| Distribución | Power BI Service, workspace y roles | TI / BI |
| Gobierno | Dueños, diccionario, RLS, calidad | Datos / Seguridad |

---

## 4. Modelo estrella

### 4.1 Diagrama

```mermaid
erDiagram
    dim_tiempo ||--o{ fact_ventas : fecha
    dim_tiempo ||--o{ fact_gastos : fecha
    dim_tiempo ||--o{ fact_presupuesto : fecha
    dim_tiempo ||--o{ fact_inventario : fecha
    dim_cliente ||--o{ fact_ventas : cliente_key
    dim_producto ||--o{ fact_ventas : producto_key
    dim_producto ||--o{ fact_inventario : producto_key
    dim_vendedor ||--o{ fact_ventas : vendedor_key
    dim_canal ||--o{ fact_ventas : canal_key
    dim_geografia ||--o{ fact_ventas : geografia_key
    dim_area ||--o{ fact_gastos : area_key
    dim_area ||--o{ fact_presupuesto : area_key
    dim_cuenta ||--o{ fact_gastos : cuenta_key
    dim_cuenta ||--o{ fact_presupuesto : cuenta_key
```

### 4.2 Dimensiones

| Tabla | Filas | Grano | Clave | Atributos principales |
|---|---:|---|---|---|
| `dim_tiempo` | 1 096 | Día | `fecha` | año, trimestre, mes, año-mes, día, fin de semana |
| `dim_cliente` | 80 | Cliente | `cliente_key` | segmento, ciudad, departamento, alta, canal |
| `dim_producto` | 24 | Producto | `producto_key` | categoría, subcategoría, costo, tipo |
| `dim_vendedor` | 6 | Vendedor | `vendedor_key` | zona, fecha de ingreso |
| `dim_canal` | 4 | Canal | `canal_key` | Corporativo, Distribuidor, Online, Tienda |
| `dim_geografia` | 15 | Ciudad-departamento | `geografia_key` | ciudad, departamento |
| `dim_area` | 5 | Área | `area_key` | Administración, Comercial, Marketing, Operaciones, Tecnología |
| `dim_cuenta` | 16 | Cuenta contable | `cuenta_key` | Sueldos, Alquiler, Publicidad, etc. |

### 4.3 Hechos

| Tabla | Filas | Grano | Métricas |
|---|---:|---|---|
| `fact_ventas` | 6 500 | Línea de venta | cantidad, venta neta, costo, margen, descuento |
| `fact_presupuesto` | 700 | Año-mes-área-cuenta | presupuesto PEN |
| `fact_gastos` | 700 | Documento de gasto | monto PEN |
| `fact_inventario` | 1 800 | Movimiento | cantidad, costo, valor |

### 4.4 Decisiones de diseño

- **Surrogate keys** en dimensiones para desacoplar el modelo de las claves del ERP.
- **Una tabla de tiempo** compartida por los cuatro hechos; evita filtros de fecha inconsistentes.
- **Geografía separada** de cliente: permite agrupar por departamento sin duplicar la dimensión cliente.
- **Hechos separados** para ventas, gastos y presupuesto: distinto grano y distinta semántica. No se fuerzan relaciones muchos-a-muchos entre hechos.
- **`dim_producto[tipo]`** distingue físico de servicio y evita sumar servicios en el análisis de inventario.
- **Presupuesto a nivel año-mes-área-cuenta** y gasto a nivel documento; se comparan agregando a la misma granularidad.
- **Sin jerarquía de cuentas** porque el dataset no trae plan contable; se declara como limitación.

---

## 5. ETL y calidad

### 5.1 Flujo

1. Cargar CSV a staging con columnas de texto.
2. Validar conteos, fechas, claves y rangos.
3. Construir dimensiones con claves sustitutas.
4. Construir hechos con integridad referencial.
5. Crear índices y vistas.
6. Ejecutar controles.
7. Publicar el modelo semántico.

### 5.2 Controles ejecutados

El script `python/construir_modelo_bi.py` ejecutó **12/12 controles**:

| Control | Resultado |
|---|---|
| 6 500 filas de ventas | OK |
| Venta neta `S/ 40 550 916,45` | OK |
| Margen `S/ 14 007 125,30` | OK |
| 80 clientes | OK |
| 24 productos | OK |
| 0 fechas fuera de `dim_tiempo` | OK |
| 0 FK de cliente huérfanas | OK |
| 0 FK de producto huérfanas | OK |
| 700 gastos | OK |
| 700 registros de presupuesto | OK |
| 1 800 movimientos de inventario | OK |
| 0 duplicados venta + línea | OK |

### 5.3 Reglas de calidad

- La venta neta no puede ser negativa.
- El margen no puede superar la venta neta.
- El descuento debe estar entre 0 y 30 %.
- Toda venta debe tener cliente, producto, vendedor y canal.
- Toda fecha de hecho debe existir en `dim_tiempo`.
- El presupuesto debe ser no negativo.
- El gasto debe ser positivo.
- Los servicios no se analizan como inventario físico.

### 5.4 Limitaciones de origen

- `fecha_alta` de 41 clientes es posterior a su primera compra; no se usa para cohortes.
- El gasto sintético no está calibrado con el margen: el resultado operativo no es interpretable.
- No hay stock inicial: el balance de inventario no es stock.
- 303 movimientos de inventario corresponden a servicios.
- No hay plan contable jerárquico ni centros de costo normalizados.

---

## 6. Modelo semántico en Power BI

### 6.1 Relaciones

| Desde | Hacia | Cardinalidad | Dirección del filtro |
|---|---|---|---|
| `dim_tiempo[fecha]` | `fact_ventas[fecha]` | 1:* | Simple |
| `dim_tiempo[fecha]` | `fact_gastos[fecha]` | 1:* | Simple |
| `dim_tiempo[fecha]` | `fact_presupuesto[fecha]` | 1:* | Simple |
| `dim_tiempo[fecha]` | `fact_inventario[fecha]` | 1:* | Simple |
| `dim_cliente[cliente_key]` | `fact_ventas[cliente_key]` | 1:* | Simple |
| `dim_producto[producto_key]` | `fact_ventas[producto_key]` | 1:* | Simple |
| `dim_producto[producto_key]` | `fact_inventario[producto_key]` | 1:* | Simple |
| `dim_vendedor[vendedor_key]` | `fact_ventas[vendedor_key]` | 1:* | Simple |
| `dim_canal[canal_key]` | `fact_ventas[canal_key]` | 1:* | Simple |
| `dim_geografia[geografia_key]` | `fact_ventas[geografia_key]` | 1:* | Simple |
| `dim_area[area_key]` | `fact_gastos[area_key]` | 1:* | Simple |
| `dim_area[area_key]` | `fact_presupuesto[area_key]` | 1:* | Simple |
| `dim_cuenta[cuenta_key]` | `fact_gastos[cuenta_key]` | 1:* | Simple |
| `dim_cuenta[cuenta_key]` | `fact_presupuesto[cuenta_key]` | 1:* | Simple |

**Regla:** no crear relaciones entre `fact_ventas` y `fact_gastos` ni entre hechos. Se comparan a través de dimensiones conformadas (tiempo, área cuando aplique).

### 6.2 Propiedades

- `dim_tiempo` marcada como **tabla de fechas**.
- Ocultar claves sustitutas al usuario final.
- Ordenar `nombre_mes` por `mes`; `nombre_dia` por `dia_semana`.
- Formato de moneda: `S/ #,0.00`; porcentaje: `0.0 %`.
- Jerarquías: Año → Trimestre → Mes → Día; Departamento → Ciudad; Categoría → Subcategoría → Producto.
- Descripciones de medidas en el panel de campos.
- Carpetas de visualización: Ventas, Clientes, Productos, Finanzas, Inventario, Seguridad.

### 6.3 Medidas

El archivo [`dax/medidas.dax`](../dax/medidas.dax) contiene 40+ medidas documentadas. Las principales:

| Medida | Uso | Grano |
|---|---|---|
| `Ventas netas` | KPI base | Línea de venta |
| `Margen bruto` / `Margen %` | Rentabilidad | Línea de venta |
| `Órdenes` | Volumen | Orden |
| `Clientes activos` | Cobertura | Cliente |
| `Ticket promedio` | Valor por orden | Orden |
| `Ventas YTD` / `Ventas LY` | Comparación temporal | Periodo |
| `Var YoY %` | Crecimiento | Periodo |
| `Ventas 12M` | Tendencia móvil | Periodo |
| `Ranking cliente` | Priorización | Cliente |
| `% Top 10 clientes` | Concentración | Cartera |
| `Presupuesto` / `Gasto real` | Control | Área-cuenta |
| `Ejecución %` / `Desviación` | Control | Área-cuenta |
| `Semáforo ejecución` | Alerta visual | Área |
| `Balance movimientos` | Inventario (con advertencia) | Producto |

**Advertencia:** `Resultado operativo` existe para transparencia, pero no debe usarse para concluir rentabilidad. El gasto sintético no está calibrado con el margen.

---

## 7. Seguridad y RLS

### 7.1 Modelo de acceso

| Rol | Alcance | Implementación |
|---|---|---|
| Gerencia | Todo | Departamento vacío en `seguridad_usuario` |
| Finanzas | Todo | Departamento vacío |
| Comercial Lima | Solo Lima | `departamento = 'Lima'` |
| Comercial Arequipa | Solo Arequipa | `departamento = 'Arequipa'` |
| Usuario no registrado | Sin acceso | La expresión falla cerrada |

### 7.2 Expresión del rol

La expresión completa está documentada en [`dax/medidas.dax`](../dax/medidas.dax), sección 7. Se aplica sobre `dim_cliente`; el filtro se propaga a `fact_ventas`.

Puntos clave:

- `USERPRINCIPALNAME()` identifica al usuario.
- Se busca el registro activo en `seguridad_usuario`.
- Si el departamento está vacío, el usuario tiene acceso total.
- Si el usuario no existe, no ve filas.
- No se usa `LOOKUPVALUE` con valor alternativo blanco, porque abriría acceso a desconocidos.

### 7.3 Validación

1. Abrir **Modelado → Ver como rol**.
2. Elegir `Comercial por departamento` y un usuario de prueba.
3. Verificar que el total de ventas cambie.
4. Probar un usuario no registrado: debe ver cero filas.
5. Publicar y asignar roles en el workspace.
6. Revisar trimestralmente la tabla de seguridad.

### 7.4 Límites

- RLS no impide exportar datos a Excel si el usuario tiene permiso de exportación.
- RLS no reemplaza la seguridad del workspace ni del gateway.
- Los datos sintéticos no contienen información personal real; aun así, se aplica el principio de mínimo privilegio.

---

## 8. Tablero: especificación de páginas

### 8.1 Página 1 — Resumen ejecutivo

**Público:** gerencia.
**Mensaje:** ventas y margen estables en porcentaje, ingreso 2026 por debajo del año anterior y concentración moderada.

| Visual | Campos | Medidas |
|---|---|---|
| Tarjetas KPI | — | Ventas netas, Margen %, Órdenes, Ticket promedio |
| Línea temporal | `anio_mes` | Ventas netas, Ventas LY |
| Barras por categoría | `categoria` | Ventas netas, Margen % |
| Anillo por canal | `canal` | Ventas netas |
| Mapa o barras por departamento | `departamento` | Ventas netas |
| Cuadro de texto | — | 3 hallazgos y 1 advertencia |

**Filtros:** año, canal, departamento.
**Advertencia visible:** datos sintéticos; margen bruto, no utilidad.

### 8.2 Página 2 — Ventas y margen

| Visual | Campos | Medidas |
|---|---|---|
| Línea mensual | `anio_mes` | Ventas netas, Margen neto, Var YoY % |
| Columnas apiladas | `anio`, `categoria` | Ventas netas |
| Matriz | `categoria`, `canal` | Ventas, Margen %, Participación |
| Cascada | `categoria` | Variación vs. año anterior |
| Tarjeta | — | Ventas YTD, Var YTD vs LY % |

**Pregunta que responde:** ¿la caída es volumen, precio o mix?

### 8.3 Página 3 — Clientes

| Visual | Campos | Medidas |
|---|---|---|
| Tabla ranking | `nombre`, `segmento`, `departamento` | Ventas, Margen %, Ranking |
| Barras top 10 | `nombre` | Ventas netas |
| Tarjeta | — | Clientes activos, % Cobertura, % Top 10 |
| Dispersión | `Órdenes` vs. `Margen %` | Tamaño: Ventas |

**Pregunta:** ¿qué clientes sostienen el negocio y cuáles concentran riesgo?

### 8.4 Página 4 — Finanzas

| Visual | Campos | Medidas |
|---|---|---|
| Tarjetas | — | Presupuesto, Gasto real, Ejecución %, Desviación |
| Barras por área | `area` | Presupuesto, Gasto real |
| Matriz | `area`, `cuenta` | Presupuesto, Real, Desviación %, Semáforo |
| Línea mensual | `anio_mes` | Gasto real vs. presupuesto |
| Cuadro de texto | — | Advertencia de calibración |

**Pregunta:** ¿dónde se ejecuta el presupuesto y qué desviaciones requieren acción?

### 8.5 Página 5 — Operaciones

| Visual | Campos | Medidas |
|---|---|---|
| Barras ABC | `producto`, `categoria` | Valor salidas, % acumulado |
| Tarjetas | — | Movimientos, Balance, Valor salidas |
| Tabla de alertas | `producto` | Balance, Situación |
| Cuadro de texto | — | Stock no calculable |

**Pregunta:** ¿qué productos priorizar y qué datos faltan para gestionar stock?

### 8.6 Página 6 — Detalle y calidad

| Visual | Campos | Medidas |
|---|---|---|
| Tabla de detalle | `venta_id`, `fecha`, `cliente`, `producto` | Ventas, Margen |
| Tarjetas de control | — | Filas, fechas fuera de dimensión, duplicados |
| Botón | — | Volver al resumen |
| Nota | — | Fuente, fecha de corte, dueño |

**Uso:** auditoría y preguntas puntuales, no navegación principal.

### 8.7 Diseño y accesibilidad

- Cuadrícula de 12 columnas; márgenes de 8-16 px.
- Máximo 4-5 visuales por sección; no saturar.
- Paleta sobria: azul corporativo, gris neutro, naranja para alertas.
- No usar rojo/verde como única señal: acompañar con texto e icono.
- Contraste mínimo AA; tamaño de fuente ≥ 10 pt en ejes.
- Títulos con la conclusión, no con el nombre del campo.
- Tooltips con definición y periodo.
- Evitar gráficos 3D, donuts con muchas categorías y ejes truncados.

---

## 9. Rendimiento

| Técnica | Aplicación |
|---|---|
| Modelo estrella | Menos relaciones y filtros predecibles |
| Columnas necesarias | No importar campos vacíos o redundantes |
| Medidas explícitas | Evitar cálculos en columnas calculadas |
| Agregaciones | Para 6 500 filas no son necesarias; documentar umbral |
| DirectQuery | No recomendado para este volumen; usar Import |
| Incremental refresh | Opcional cuando crezca el histórico |
| Cardinalidad | Revisar columnas de texto de alta cardinalidad |
| DAX | Evitar `FILTER` sobre tablas grandes si existe una relación |

**Volumen actual:** 6 500 ventas, 1 800 inventario, 700 gastos y 700 presupuestos. El modelo entra con comodidad en Power BI Desktop; el cuello de botella sería la calidad, no el tamaño.

---

## 10. Actualización y operación

| Aspecto | Definición |
|---|---|
| Frecuencia | Mensual, día 3 hábil |
| Ventana | 06:00-08:00 hora Perú |
| Dueño | Analista BI |
| Fuente | CSV del ERP simulado / carpeta controlada |
| Gateway | Requerido si la fuente es local |
| Validación | Conteos y totales contra `resumen_generacion.json` |
| Rollback | Conservar versión anterior del modelo y del CSV |
| Alertas | Correo al dueño si falla la actualización |

### Checklist de publicación

- [ ] Los 12 controles están en OK.
- [ ] Las medidas reconcilian con los totales de control.
- [ ] RLS probado con 3 usuarios.
- [ ] Nombres y descripciones revisados.
- [ ] Formato de moneda y porcentaje correcto.
- [ ] Fecha de corte visible.
- [ ] Limitaciones visibles en el tablero.
- [ ] Permisos de workspace asignados.
- [ ] Respaldo del archivo `.pbix` versionado.
- [ ] Dueño y fecha de próxima revisión definidos.

---

## 11. Gobierno

| Elemento | Definición |
|---|---|
| Dueño del dato | Gerencia de Operaciones / Finanzas según dominio |
| Steward | Analista BI |
| Clasificación | Interno; confidencial para márgenes y sueldos |
| Retención | Según política corporativa; el dataset de práctica no contiene datos reales |
| Linaje | CSV → staging → `bi` → modelo → tablero |
| Diccionario | `DATASETS.md` y `datasets/diccionarios-de-datos/` |
| Calidad | Controles automáticos y revisión mensual |
| Cambios | Versionado en Git y registro de cambios |

---

## 12. Criterios de aceptación

1. El modelo carga sin errores y con 12/12 controles.
2. Las ventas totales reconcilian con `S/ 40 550 916,45`.
3. El margen total reconcilia con `S/ 14 007 125,30`.
4. Las seis páginas responden a las preguntas definidas.
5. RLS restringe Lima y Arequipa correctamente.
6. El tablero declara que los datos son sintéticos y que el resultado operativo no es interpretable.
7. Un usuario nuevo puede reproducir el modelo con el README y los scripts.
8. Las medidas DAX están documentadas y no hay errores de división por cero.

---

## 13. Limitaciones

- Datos sintéticos; no representan una empresa real.
- Sin plan contable jerárquico ni centro de costo normalizado.
- Sin stock inicial, no se calcula inventario real.
- `fecha_alta` inconsistente; no usar para cohortes.
- El gasto no está calibrado con el margen.
- Sin escenarios ni forecast.
- Sin integración real a Power BI Service en este repositorio.
- El archivo `.pbix` no se incluye; se especifica para que el estudiante lo construya.

---

## 14. Referencias

- Microsoft. *Modelado de datos en Power BI*. <https://learn.microsoft.com/power-bi/guidance/star-schema>
- Microsoft. *Seguridad de nivel de fila (RLS)*. <https://learn.microsoft.com/power-bi/enterprise/service-admin-rls>
- Microsoft. *DAX*. <https://learn.microsoft.com/dax/>
- Kimball, R. y Ross, M. *The Data Warehouse Toolkit*.
- PostgreSQL. *Documentation*. <https://www.postgresql.org/docs/>
- `../../../07-power-bi/README.md`, `../../../12-data-warehouse/01-modelado-dimensional.md`.

**Consultado:** 2026-12-12.

---

**Volver:** [README del proyecto](../README.md) · **Informe:** [informe.md](informe.md) · **Raíz:** [README](../../../README.md)
