# Plantilla — Checklist de calidad de datos

> Úsala antes de analizar o publicar un dataset. No es un examen: es una lista de control para no construir conclusiones sobre datos que no entiendes.

---

## 1. Identificación

| Campo | Valor |
|---|---|
| Dataset | |
| Fuente | |
| Fecha de extracción | |
| Periodo cubierto | |
| Responsable | |
| Versión | |

---

## 2. Completitud

| Chequeo | Resultado | Evidencia |
|---|---|---|
| ¿Todas las filas esperadas están presentes? | | |
| ¿Hay fechas faltantes en el periodo? | | |
| ¿Hay columnas clave con nulos? | | |
| ¿Los nulos tienen un significado documentado? | | |
| ¿Se perdió algún segmento o categoría? | | |

**Decisión sobre nulos:** eliminar / imputar / mantener y documentar.

---

## 3. Unicidad

| Chequeo | Resultado | Evidencia |
|---|---|---|
| ¿La clave primaria es única? | | |
| ¿Hay duplicados exactos? | | |
| ¿Hay duplicados por clave de negocio? | | |
| ¿El join con dimensiones multiplica filas? | | |

```sql
-- Ejemplo: duplicados por clave
SELECT cliente_id, COUNT(*) AS veces
FROM clientes
GROUP BY cliente_id
HAVING COUNT(*) > 1;
```

---

## 4. Consistencia

| Chequeo | Resultado | Evidencia |
|---|---|---|
| Tipos de datos correctos | | |
| Fechas en formato ISO | | |
| Montos con dos decimales | | |
| Categorías sin sinónimos | | |
| `venta_neta = cantidad * precio * (1 - descuento)` | | |
| `margen = venta_neta - costo_total` | | |
| Integridad referencial (sin huérfanos) | | |

---

## 5. Validez

| Chequeo | Resultado | Evidencia |
|---|---|---|
| Cantidades positivas | | |
| Descuentos entre 0 y 1 | | |
| Fechas dentro del periodo | | |
| Montos no negativos donde corresponde | | |
| Categorías dentro del dominio | | |
| Sin caracteres corruptos (UTF-8) | | |

---

## 6. Exactitud

| Chequeo | Resultado | Evidencia |
|---|---|---|
| Totales contra sistema fuente | | |
| Muestra manual contra registro original | | |
| Conciliación con finanzas | | |
| Diferencias explicadas | | |

**Tolerancia aceptada:**

---

## 7. Actualidad

| Chequeo | Resultado | Evidencia |
|---|---|---|
| Fecha de corte documentada | | |
| Retraso de actualización conocido | | |
| Versión del dataset | | |
| Cambios de esquema recientes | | |

---

## 8. Privacidad y seguridad

| Chequeo | Resultado | Evidencia |
|---|---|---|
| ¿Hay datos personales? | | |
| ¿Existe base legal y finalidad? | | |
| ¿Se aplicó minimización? | | |
| ¿Se enmascararon identificadores? | | |
| ¿El acceso está restringido? | | |
| ¿Se cumple la retención definida? | | |

**Marco aplicable en Perú:** Ley 29733 y Reglamento D.S. 016-2024-JUS. No sustituye asesoría legal.

---

## 9. Documentación

- [ ] Diccionario de datos con tipo, descripción y reglas.
- [ ] Grano declarado.
- [ ] Periodo y filtros.
- [ ] Fuente y propietario.
- [ ] Transformaciones.
- [ ] Supuestos.
- [ ] Limitaciones.
- [ ] Versión y cambios.

---

## 10. Resultado del quality gate

| Nivel | Criterio | Estado |
|---|---|---|
| Bloqueante | Totales no cuadran, claves duplicadas, datos personales expuestos | |
| Alto | Nulos sin explicar en columnas clave, periodo incompleto | |
| Medio | Categorías inconsistentes, formato irregular | |
| Bajo | Nombres poco claros, columnas innecesarias | |

**Decisión:** Aprobado / Aprobado con observaciones / Rechazado.

**Acciones correctivas:**

| Acción | Responsable | Plazo |
|---|---|---|
| | | |

---

**Plantilla relacionada:** [Ficha de proyecto](ficha-de-proyecto.md) · [Documentación de consulta SQL](documentacion-consulta-sql.md)
