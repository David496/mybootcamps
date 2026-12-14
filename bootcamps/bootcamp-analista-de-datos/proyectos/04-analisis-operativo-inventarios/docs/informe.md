# Informe ejecutivo — Operaciones e inventarios

**Cliente:** Andes Retail Perú S.A.C. (caso simulado)
**Autor:** Analista de operaciones
**Fecha:** 2026-12-12
**Datos:** sintéticos, 1 800 movimientos (2025-01 a 2026-11)
**Herramientas:** PostgreSQL, Python/pandas

---

## 1. Resumen ejecutivo

El almacén registra **1 800 movimientos**: **15 972 unidades de entrada**, **18 716 de salida** y **125 ajustes** con un neto de **+53 unidades**. El valor de las salidas físicas al costo asciende a **S/ 12 175 898,39**.

Hay dos hallazgos que deben resolverse antes de tomar decisiones de compra:

1. **Falta el stock inicial.** El balance de movimientos es negativo en **12 de 20 productos físicos** (Papel bond -554, Docking Station -376, Laptop Essential -289, entre otros). Físicamente imposible: el archivo no permite calcular stock real ni rotación.
2. **303 movimientos corresponden a 4 productos de Servicios**, que no deberían tener inventario físico. Es un error de modelo o de registro.

Aun así, el análisis de flujo permite priorizar: **10 productos concentran el 79,87 % del valor de salidas** (clase A). Para ellos se proponen puntos de reorden según lead time y demanda diaria, sujetos a validación con conteo físico.

---

## 2. Contexto y preguntas

Operaciones reporta faltantes y excesos sin una base común. La gerencia pide:

1. ¿Qué productos concentran el consumo?
2. ¿Qué movimientos no cuadran?
3. ¿Qué productos requieren reposición?
4. ¿Se puede calcular rotación y stock?

La respuesta a la última pregunta es **no con los datos actuales**. Documentarlo es parte del valor del análisis.

---

## 3. Metodología

### 3.1 Flujo

```text
Balance de movimientos = Entradas - Salidas + Ajustes
```

Es un **balance**, no un stock. Para stock real se necesita inventario inicial y conteo físico.

### 3.2 ABC

- Valor de salida = unidades × costo unitario.
- Orden descendente y acumulado.
- A: hasta 80 %; B: 80-95 %; C: 95-100 %.

### 3.3 Punto de reorden

```text
Demanda diaria = salidas / 699 días
Punto de reorden = demanda diaria × lead time × 1,5
```

El factor 1,5 es un supuesto de seguridad. No es una política validada.

### 3.4 Calidad

- Servicios con movimientos.
- Balance negativo.
- Ajustes negativos.
- Costos inconsistentes.
- Duplicados y fechas.

---

## 4. Hallazgos

### 4.1 Movimientos por tipo

| Tipo | Registros | Unidades |
|---|---:|---:|
| Entrada | 784 | 15 972 |
| Salida | 891 | 18 716 |
| Ajuste | 125 | +53 neto |
| **Total** | **1 800** | — |

La diferencia entre salidas y entradas (2 744 unidades) se explica parcialmente por ajustes y, sobre todo, por la falta de stock inicial.

### 4.2 Servicios con inventario

| Producto | Movimientos | Unidades |
|---|---:|---:|
| Implementación de red | 76 | 936 salidas |
| Soporte técnico mensual | 76 | 906 salidas |
| Capacitación Power BI | 75 | 909 salidas |
| Mantenimiento preventivo | 76 | 825 salidas |

**Total:** 303 movimientos. Un servicio no tiene stock físico; estos registros distorsionan el análisis y deben excluirse o corregirse en el sistema.

### 4.3 Balance negativo (productos físicos)

| Producto | Entradas | Salidas | Ajustes | Balance |
|---|---:|---:|---:|---:|
| Papel bond A4 80 g | 480 | 1 039 | +5 | **-554** |
| Docking Station USB-C | 526 | 901 | -1 | **-376** |
| Laptop Essential 15 | 674 | 960 | -3 | **-289** |
| Sofá modular 3 cuerpos | 718 | 1 005 | -1 | **-288** |
| Casco de protección | 597 | 852 | +18 | -237 |
| Silla ergonómica | 631 | 837 | +8 | -198 |

**12 de 20** productos físicos tienen balance negativo. Sin apertura, no se puede saber si el problema es de registro, de transferencias no capturadas o de salidas superiores a las reales.

### 4.4 ABC de consumo

| Clase | Productos | Valor de salidas (S/) | Participación |
|---|---:|---:|---:|
| A | 10 | 9 724 626,56 | 79,88 % |
| B | 3 | 1 640 878,51 | 13,49 % |
| C | 7 | 810 393,32 | 6,65 % |

**Top 5 de valor de salida:**

| Producto | Valor (S/) | Participación |
|---|---:|---:|
| Sofá modular 3 cuerpos | 1 265 857,80 | 10,40 % |
| Mouse ergonómico | 1 174 596,55 | 9,65 % |
| Silla ergonómica | 1 152 205,83 | 9,46 % |
| Router WiFi 6 | 1 079 986,68 | 8,87 % |
| Escritorio operativo 1.2 m | 989 485,36 | 8,13 % |

El control de inventario debe enfocarse en estos productos, no en los 20 por igual.

### 4.5 Punto de reorden sugerido (top 10 por salidas)

| Producto | Salidas | Demanda diaria | Lead time | Punto de reorden |
|---|---:|---:|---:|---:|
| Papel bond A4 80 g | 1 039 | 1,49 | 21 | 47 |
| Sofá modular 3 cuerpos | 1 005 | 1,44 | 21 | 45 |
| Laptop Essential 15 | 960 | 1,37 | 10 | 21 |
| Detergente industrial | 913 | 1,31 | 5 | 10 |
| Docking Station USB-C | 901 | 1,29 | 21 | 41 |
| Archivador metálico | 855 | 1,22 | 7 | 13 |
| Casco de protección | 852 | 1,22 | 14 | 26 |
| Silla ergonómica | 837 | 1,20 | 5 | 9 |
| Switch 24 puertos | 833 | 1,19 | 5 | 9 |
| Laptop Pro 14 | 803 | 1,15 | 5 | 9 |

**Lectura:** los productos con lead time de 21 días (Papel bond, Sofá, Docking) requieren mayor colchón. Los de lead time 5 días pueden operar con menos inventario, si el proveedor cumple.

### 4.6 Almacenes

| Almacén | Entradas | Salidas | Ajustes |
|---|---:|---:|---:|
| Arequipa | 4 883 | 4 852 | +16 |
| Lima | 3 918 | 5 115 | +36 |
| Trujillo | 4 706 | 5 173 | +1 |

Lima y Trujillo tienen más salidas que entradas. Sin transferencias registradas, el flujo no cuadra. Es otra señal de que faltan movimientos o de que el stock inicial estaba en esos almacenes.

### 4.7 Calidad

| Control | Resultado |
|---|---|
| Servicios con movimientos | 303 (crítico) |
| Productos físicos con balance negativo | 12 (crítico) |
| Ajustes negativos | 60 registros, -118 unidades |
| Entradas sin proveedor | 0 |
| Costo distinto al maestro | 0 de 1 800 |
| Duplicados | 0 |
| Fechas fuera de rango | 0 |

La integridad estructural es buena; el problema es de **completitud** (falta apertura) y **modelado** (servicios en inventario).

---

## 5. Implicaciones

1. **No se puede calcular rotación ni stock real.** Cualquier informe que lo haga con estos datos estaría inventando.
2. **El ABC sí es útil**, porque se basa en flujos de salida y costos consistentes.
3. **Los servicios contaminan el inventario.** Deben excluirse.
4. **Los balances negativos son una alerta de registro**, no una prueba de quiebre.
5. **Lima y Trujillo** requieren revisión de transferencias y apertura.

---

## 6. Recomendaciones

| # | Acción | Responsable | Indicador | Plazo |
|---|---|---|---|---|
| 1 | Cargar stock inicial por almacén y producto | Operaciones / Datos | Diferencia conteo vs. sistema | 15 días |
| 2 | Excluir Servicios del inventario físico | Datos / Operaciones | 0 movimientos de servicios | 15 días |
| 3 | Investigar los 12 balances negativos | Operaciones | Causa raíz documentada | 30 días |
| 4 | Implementar ABC y reorden para los 10 productos A | Compras / Operaciones | Quiebres y exceso | 60 días |
| 5 | Registrar transferencias entre almacenes | Operaciones | Cuadre por almacén | 30 días |
| 6 | Revisar y autorizar ajustes negativos | Operaciones / Auditoría | 100 % documentados | 30 días |
| 7 | Calcular rotación con saldos iniciales y finales | Datos | Rotación mensual | 60 días |

### Cómo medir

- Diferencia entre conteo físico y sistema.
- Quiebres de stock en clase A.
- Días de inventario.
- Rotación por producto.
- Ajustes como % de salidas.

---

## 7. Limitaciones

- **No hay stock inicial ni conteo físico**: no se calcula inventario real ni rotación.
- Servicios incluidos en inventario.
- Sin transferencias entre almacenes.
- Sin lotes, vencimientos ni ubicación.
- Punto de reorden con factor fijo, sin nivel de servicio.
- Datos sintéticos; las cantidades no representan una operación real.
- Costo del maestro, no costo promedio ponderado.

---

## 8. Próximos pasos

1. Solicitar inventario inicial y último conteo.
2. Limpiar servicios y transferencias.
3. Recalcular ABC y reorden con datos completos.
4. Diseñar política de inventario por clase.
5. Integrar el tablero de operaciones con el proyecto 06.

---

## 9. Anexos

- `sql/analisis_inventarios.sql`.
- `python/analisis_inventarios.py`.
- `output/flujo_producto.csv`, `output/abc.csv`, `output/punto_reorden.csv`.
- `DATASETS.md`.

**Descargo:** datos simulados con fines educativos. No presentar como inventario real.
