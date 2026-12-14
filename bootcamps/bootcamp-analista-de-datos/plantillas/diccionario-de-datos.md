# Plantilla — Diccionario de datos

Usa esta plantilla para documentar una tabla, un archivo CSV o un conjunto de campos. Un diccionario bien hecho permite que otra persona entienda el dato sin preguntarte y que el equipo detecte definiciones ambiguas antes de analizar.

> Copia esta plantilla en `datasets/diccionarios-de-datos/` o en la carpeta `docs/` de tu proyecto.

---

## 1. Identificación

| Campo | Valor |
|---|---|
| Nombre del conjunto | |
| Tipo | CSV / tabla / vista / API |
| Ubicación | |
| Dueño del dato | |
| Responsable técnico | |
| Frecuencia de actualización | |
| Fecha de corte | |
| Clasificación | Público / Interno / Confidencial / Restringido |
| Versión del documento | |
| Última revisión | |

---

## 2. Descripción

Explica en dos o tres frases qué contiene el conjunto, qué representa una fila y para qué se usa. Evita copiar el nombre del archivo.

| Pregunta | Respuesta |
|---|---|
| ¿Qué representa una fila? | |
| ¿Qué periodo cubre? | |
| ¿Qué decisiones habilita? | |
| ¿Qué **no** incluye? | |
| ¿De qué sistema proviene? | |

---

## 3. Campos

| Campo | Tipo | Nulo | Clave | Descripción | Unidad / formato | Valores válidos | Ejemplo | Origen |
|---|---|---|---|---|---|---|---|---|
| `id` | texto | No | PK | Identificador único | `ABC-001` | — | `ABC-001` | ERP |
| `fecha` | fecha | No | FK | Fecha del evento | `YYYY-MM-DD` | 2024-01-01 a hoy | `2026-11-30` | ERP |
| `monto` | decimal | No | — | Monto neto | PEN, 2 decimales | ≥ 0 | `1234.56` | Facturación |

**Convenciones:**

- **PK:** clave primaria.
- **FK:** clave foránea.
- **Nulo:** indica si el campo puede faltar y por qué.
- **Unidad:** moneda, porcentaje, conteo, fecha, texto.
- **Valores válidos:** dominio permitido; si es categórico, enumera las categorías.

---

## 4. Reglas de calidad

| Regla | Descripción | Acción si falla |
|---|---|---|
| Unicidad | `id` no se repite | Rechazar o deduplicar con criterio documentado |
| Integridad referencial | Toda FK existe en la dimensión | Rechazar la fila o enviar a cuarentena |
| Rango | `monto >= 0` | Revisar signo y origen |
| Formato | Fechas ISO 8601 | Corregir en staging |
| Completitud | Campos críticos sin nulos | Bloquear la carga |
| Consistencia | `margen <= venta` | Revisar fórmula de costo |

---

## 5. Linaje

```text
Sistema origen → extracción → staging → transformación → tabla final → reporte
```

| Etapa | Herramienta | Responsable | Frecuencia |
|---|---|---|---|
| Origen | | | |
| Extracción | | | |
| Staging | | | |
| Transformación | | | |
| Consumo | | | |

---

## 6. Limitaciones conocidas

Documenta lo que el dato no permite afirmar. Ejemplos:

- No hay stock inicial: el balance no es inventario real.
- `fecha_alta` no coincide con la primera compra en 41 de 80 clientes.
- La atribución de campañas es declarada, no experimental.
- El gasto no está calibrado con el margen.
- Los datos son sintéticos y no representan una empresa real.

| Limitación | Impacto | Mitigación |
|---|---|---|
| | | |

---

## 7. Seguridad y privacidad

| Aspecto | Definición |
|---|---|
| Datos personales | Sí / No |
| Base legal | |
| Acceso permitido | |
| Retención | |
| Enmascaramiento | |
| Responsable | |

Si el conjunto contiene datos personales, revisa la [Ley 29733](../18-gobierno-seguridad-datos/01-marco-legal-peru.md) y aplica minimización: no incluyas campos que no necesitas.

---

## 8. Ejemplo de consulta

```sql
SELECT
    DATE_TRUNC('month', fecha) AS mes,
    COUNT(*)                   AS filas,
    SUM(monto)                 AS monto_total
FROM esquema.tabla
WHERE fecha >= '2026-01-01'
GROUP BY 1
ORDER BY 1;
```

---

## 9. Historial de cambios

| Versión | Fecha | Autor | Cambio |
|---|---|---|---|
| 1.0 | | | Creación |

---

## 10. Referencias

- [DATASETS.md](../DATASETS.md): inventario y controles de los datasets del bootcamp.
- [plantillas/checklist-calidad-datos.md](checklist-calidad-datos.md): validación antes de publicar.
- [plantillas/definicion-kpi.md](definicion-kpi.md): definición de indicadores.
- [18-gobierno-seguridad-datos](../18-gobierno-seguridad-datos/README.md): gobierno y seguridad.

---

**Volver:** [Plantillas](.) · [README del bootcamp](../README.md)
