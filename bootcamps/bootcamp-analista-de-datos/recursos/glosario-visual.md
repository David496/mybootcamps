# Recursos — Glosario visual y chuletas

> Referencia rápida para consultar mientras trabajas. No sustituye los módulos; sirve para desbloquearte.

---

## 1. SQL

### Orden de escritura vs evaluación

```text
Escritura:  SELECT → FROM → JOIN → WHERE → GROUP BY → HAVING → ORDER BY → LIMIT
Evaluación: FROM → JOIN → WHERE → GROUP BY → HAVING → SELECT → DISTINCT → ORDER BY → LIMIT
```

### Chuleta de joins

```text
INNER JOIN  → solo coincidencias
LEFT JOIN   → todo lo de la izquierda + coincidencias
RIGHT JOIN  → todo lo de la derecha + coincidencias
FULL JOIN   → todo de ambos lados
CROSS JOIN  → producto cartesiano
```

### NULL

```sql
-- Correcto
WHERE columna IS NULL;
WHERE columna IS NOT NULL;

-- Incorrecto
WHERE columna = NULL;
```

### Ventanas

```sql
ROW_NUMBER() OVER (PARTITION BY canal ORDER BY venta DESC)
SUM(venta) OVER (ORDER BY fecha ROWS BETWEEN 6 PRECEDING AND CURRENT ROW)
LAG(venta) OVER (ORDER BY mes)
```

---

## 2. Excel

| Necesidad | Función |
|---|---|
| Buscar un valor | `BUSCARX` / `INDICE` + `COINCIDIR` |
| Sumar con condiciones | `SUMAR.SI.CONJUNTO` |
| Contar con condiciones | `CONTAR.SI.CONJUNTO` |
| Filtrar | `FILTRAR` |
| Valores únicos | `UNICOS` |
| Ordenar | `ORDENAR` / `ORDENARPOR` |
| Manejar error esperado | `SI.ERROR` |
| Fecha de corte fija | Celda de parámetros, no `HOY()` |

---

## 3. Power BI y DAX

### Medidas base

```dax
Ventas := SUM(Ventas[venta_neta_pen])
Margen := SUM(Ventas[margen_bruto_pen])
Margen % := DIVIDE([Margen], [Ventas])
Transacciones := DISTINCTCOUNT(Ventas[venta_id])
Ticket := DIVIDE([Ventas], [Transacciones])
```

### Time intelligence

```dax
Ventas YTD := TOTALYTD([Ventas], Calendario[Fecha])
Ventas LY := CALCULATE([Ventas], SAMEPERIODLASTYEAR(Calendario[Fecha]))
Var YoY := DIVIDE([Ventas] - [Ventas LY], [Ventas LY])
```

### Errores frecuentes

- Usar una columna calculada donde basta una medida.
- `CALCULATE` con filtros sobre la tabla equivocada.
- Relaciones inactivas sin `USERELATIONSHIP`.
- Tabla calendario no marcada como fecha.
- Medidas que ignoran el contexto de filtro.

---

## 4. Estadística

| Concepto | Fórmula / idea |
|---|---|
| Media | suma / n |
| Mediana | valor central ordenado |
| Varianza | promedio de desviaciones al cuadrado |
| Desviación estándar | raíz de la varianza |
| IQR | Q3 − Q1 |
| Outlier (Tukey) | < Q1 − 1.5·IQR o > Q3 + 1.5·IQR |
| Correlación | covarianza / (σx·σy), entre −1 y 1 |
| IC 95 % de media | media ± 1.96·(s/√n), aproximado |
| Valor p | probabilidad de observar algo tan extremo si H0 es cierta |

**Regla:** significancia estadística ≠ relevancia de negocio.

---

## 5. Métricas de negocio

```text
Ticket promedio = ventas / transacciones
Margen bruto % = (ventas − costo de ventas) / ventas
Crecimiento % = (actual − anterior) / anterior
Churn = perdidos / inicial
Retención = activos del periodo / cohorte inicial
CLV simple = ticket × frecuencia × años × margen
CAC = inversión / nuevos clientes
ROAS = ingresos atribuidos / costo
Rotación = costo de ventas / inventario promedio
Cobertura = inventario / ventas diarias
NPS = % promotores − % detractores
```

---

## 6. Modelado dimensional

```text
Hecho: evento medible (venta, movimiento, gasto)
Dimensión: contexto (cliente, producto, fecha, canal)
Esquema estrella: hechos rodeados de dimensiones
Copo de nieve: dimensiones normalizadas
Grano: qué representa una fila
SCD Tipo 1: sobrescribe
SCD Tipo 2: historiza con validez
```

---

## 7. Git

```bash
git status
git add archivo.md
git commit -m "docs: agrega análisis de margen"
git push origin main
git checkout -b feature/nuevo-kpi
git merge feature/nuevo-kpi
git log --oneline --graph
```

Convención de mensajes: `feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`.

---

## 8. Python / pandas

```python
import pandas as pd

df = pd.read_csv("ventas.csv", parse_dates=["fecha"])
df.info()
df.isna().sum()
df.duplicated(subset=["venta_id", "linea"]).sum()
df.groupby("canal", as_index=False).agg(
    venta=("venta_neta_pen", "sum"),
    margen=("margen_bruto_pen", "sum"),
    transacciones=("venta_id", "nunique"),
)
df.merge(clientes, on="cliente_id", how="left", validate="many_to_one")
```

---

## 9. Glosario mínimo

| Término | Definición breve |
|---|---|
| Dato | Registro sin contexto |
| Información | Dato contextualizado |
| KPI | Métrica clave con meta y responsable |
| Grano | Nivel de detalle de una fila |
| ETL | Extraer, transformar, cargar |
| ELT | Extraer, cargar, transformar |
| OLTP | Sistema transaccional |
| OLAP | Sistema analítico |
| Data warehouse | Repositorio analítico integrado |
| Data mart | Subconjunto del warehouse |
| RLS | Seguridad a nivel de fila |
| DAX | Lenguaje de cálculo de Power BI |
| M | Lenguaje de Power Query |
| Churn | Pérdida de clientes |
| Cohorte | Grupo con un evento común en el tiempo |
| RFM | Recencia, frecuencia, monetario |
| ABC | Clasificación por contribución |
| SCD | Dimensión de cambio lento |
| Data quality | Grado en que los datos cumplen su propósito |

---

**Volver:** [README.md](../README.md) · **Glosario completo:** [GLOSARIO.md](../GLOSARIO.md)
