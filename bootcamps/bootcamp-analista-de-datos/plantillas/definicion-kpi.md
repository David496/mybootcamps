# Plantilla — Definición de KPI

> Un KPI sin definición, dueño y acción asociada es solo un número. Completa esta ficha por cada indicador que publiques.

---

## 1. Identificación

| Campo | Valor |
|---|---|
| Nombre del KPI | |
| Código / alias | |
| Área | Comercial / Finanzas / Marketing / Operaciones / Personas / Atención |
| Versión | |
| Fecha de definición | |
| Autor | |
| Última revisión | |

---

## 2. Definición

**Descripción en una frase:**

**Fórmula:**

```text
KPI = ...
```

**Unidad:** soles / porcentaje / unidades / días / índice.

**Grano mínimo:** cliente / producto / transacción / día / mes.

**Población incluida:**

**Población excluida:**

**Ventana temporal:**

---

## 3. Fuente y cálculo

| Campo | Valor |
|---|---|
| Tabla(s) | |
| Columnas | |
| Filtros obligatorios | |
| Frecuencia de actualización | |
| Responsable del dato | |
| Query o medida de referencia | |

**Ejemplo de cálculo:**

```sql
-- Sustituye por la consulta real
SELECT ...
```

---

## 4. Interpretación

- **Un valor alto significa:**
- **Un valor bajo significa:**
- **Qué no mide:**
- **Qué puede distorsionarlo:**

---

## 5. Meta y umbrales

| Nivel | Valor | Acción |
|---|---:|---|
| Meta | | |
| Bueno | | |
| Alerta | | |
| Crítico | | |

**Línea base:** · **Periodo de referencia:**

**Responsable de la meta:**

**Acción si se desvía:**

---

## 6. Segmentación

Dimensiones permitidas:

- Tiempo:
- Geografía:
- Producto:
- Cliente:
- Canal:
- Otro:

**Restricciones:** no comparar periodos incompletos; no segmentar con menos de N observaciones; etc.

---

## 7. Calidad y validación

| Chequeo | Cómo se valida |
|---|---|
| Totales contra finanzas | |
| Duplicados | |
| Nulos | |
| Periodo completo | |
| Consistencia entre dashboards | |

**Tolerancia aceptable:**

---

## 8. Comunicación

- **Nombre para mostrar:**
- **Formato:** `S/ 1 234 567` / `32.4 %` / `1.8 días`.
- **Decimales:**
- **Color / semáforo:**
- **Nota al pie:**

**Audiencia:**

---

## 9. Historial de cambios

| Fecha | Versión | Cambio | Autor |
|---|---|---|---|
| | | | |

---

## 10. Ejemplo completo

| Campo | Ejemplo |
|---|---|
| Nombre | Margen bruto porcentual |
| Fórmula | `(SUM(venta_neta_pen) - SUM(costo_total_pen)) / SUM(venta_neta_pen)` |
| Unidad | Porcentaje |
| Grano | Mes, canal, categoría |
| Incluye | Ventas registradas en `ventas` |
| Excluye | Devoluciones (no existen en el dataset) |
| Meta | ≥ 32 % |
| Alerta | < 28 % |
| Acción | Revisar descuentos y costo de categorías con mayor caída |
| Fuente | `ventas.venta_neta_pen`, `ventas.costo_total_pen` |
| Limitación | No incluye gastos operativos; no es margen neto |

---

**Plantilla relacionada:** [Ficha de proyecto](ficha-de-proyecto.md) · [Informe ejecutivo](informe-ejecutivo.md)
