# 03 — Reportes, indicadores y mejora continua

Una mesa de ayuda que no mide no puede mejorar. Este documento define qué reportar, cómo calcular los indicadores, cómo interpretar los datos y cómo convertir los hallazgos en acciones concretas. Los números sin contexto no sirven; el objetivo es tomar decisiones sobre la operación.

## 1. Objetivo

Implantar un ciclo mensual de reporte y mejora para la mesa de ayuda de Andes Soluciones S.A.C., con:

- Fuente de datos confiable y criterios estables.
- Reportes operativos y ejecutivos.
- Indicadores de volumen, calidad, cumplimiento y satisfacción.
- Análisis de causas y priorización.
- Plan de acción con responsables y fechas.
- Verificación del impacto de cada mejora.

## 2. Calidad de los datos

Antes de reportar, validar:

| Control | Qué revisar | Frecuencia |
|---|---|---|
| Tickets sin categoría | Categoría vacía o "Otros" | Diaria |
| Tickets sin activo | Equipo afectado no vinculado | Semanal |
| Tickets sin solución | Cerrados sin descripción de la solución | Semanal |
| SLA sin calendario | Tickets con vencimientos fuera de horario | Mensual |
| Usuarios duplicados | Mismo correo o samaccountname | Mensual |
| Activos duplicados | Mismo número de serie | Mensual |
| Tickets antiguos | Abiertos por más de 30 días | Semanal |
| Encuestas vacías | Tickets cerrados sin encuesta | Mensual |

Un reporte con datos sucios produce decisiones equivocadas. La limpieza es parte del trabajo, no una tarea opcional.

## 3. Reportes de GLPI

| Reporte | Ruta aproximada | Uso |
|---|---|---|
| Dashboard | Inicio > Panel | Vista general en tiempo real |
| Tickets por estado | Asistencia > Tickets | Backlog y carga |
| Tickets por técnico | Asistencia > Tickets | Distribución del trabajo |
| Tickets por categoría | Asistencia > Tickets | Demanda por servicio |
| SLA | Asistencia > Tickets > SLA | Cumplimiento y vencimientos |
| Activos | Activos > Computadoras | Inventario y garantías |
| Contratos y proveedores | Gestión > Contratos | Vencimientos |
| Base de conocimiento | Herramientas > Base de conocimiento | Uso y vigencia |
| Encuestas | Asistencia > Encuestas | Satisfacción |
| Exportaciones | Botón Exportar | CSV para análisis |

Los nombres exactos del menú pueden variar según la versión y el idioma. Se documenta la ruta con la versión instalada y se capacita a los técnicos.

## 4. Indicadores

### 4.1 Volumen y demanda

| Indicador | Fórmula | Interpretación |
|---|---|---|
| Tickets creados | Conteo del periodo | Demanda total |
| Tickets por usuario | Tickets / usuarios activos | Intensidad de soporte |
| Tickets por categoría | Conteo agrupado | Servicios con más fricción |
| Tickets por canal | Conteo por origen | Eficacia del portal |
| Tickets por sede | Conteo por ubicación | Diferencias operativas |
| Crecimiento mensual | (Mes actual − mes anterior) / anterior | Tendencia |

### 4.2 Tiempo y cumplimiento

| Indicador | Fórmula | Meta |
|---|---|---|
| TTO promedio | Promedio de tiempo hasta la toma | Según prioridad |
| TTR promedio | Promedio de tiempo hasta la solución | Según prioridad |
| Cumplimiento TTO | Dentro de SLA / total con SLA | ≥ 95 % |
| Cumplimiento TTR | Resueltos en SLA / resueltos con SLA | ≥ 90 % |
| Backlog | Abiertos al cierre / creados del mes | ≤ 15 % |
| Antigüedad promedio | Días de los tickets abiertos | ≤ 5 días |
| Reapertura | Reabiertos / cerrados | ≤ 5 % |

### 4.3 Calidad y satisfacción

| Indicador | Fórmula | Meta |
|---|---|---|
| FCR | Resueltos en primer contacto / total | ≥ 40 % |
| Resolución por KB | Tickets con artículo / resueltos | ≥ 20 % |
| CSAT | Encuestas positivas / respuestas | ≥ 85 % |
| Reincidencia | Tickets del mismo activo en 30 días | ≤ 10 % |
| Precisión de categoría | Auditoría de muestra | ≥ 95 % |
| Cobertura de activos | Activos con usuario / total | ≥ 95 % |

### 4.4 Inventario y conocimiento

| Indicador | Fórmula | Meta |
|---|---|---|
| Activos inventariados | Activos en GLPI / activos esperados | ≥ 98 % |
| Agentes activos | Equipos con inventario reciente | ≥ 90 % |
| Artículos vigentes | Revisados en 6 meses / publicados | ≥ 90 % |
| Uso de KB | Vistas o tickets resueltos con KB | Tendencia creciente |
| Garantías por vencer | Activos con garantía en 60 días | Gestionar al 100 % |

## 5. Consultas SQL de apoyo

GLPI almacena los datos en MariaDB. Las consultas se ejecutan con un usuario de solo lectura y sirven para reportes propios, no para modificar la base.

### 5.1 Tickets abiertos por prioridad

```sql
SELECT
  priority,
  COUNT(*) AS total
FROM glpi_tickets
WHERE is_deleted = 0
  AND status NOT IN (5, 6)
GROUP BY priority
ORDER BY priority;
```

Estados de GLPI: 1 nuevo, 2 asignado, 3 planificado, 4 pendiente, 5 resuelto, 6 cerrado. La consulta excluye resueltos y cerrados.

### 5.2 Tickets por categoría en el periodo

```sql
SELECT
  COALESCE(c.name, 'Sin categoría') AS categoria,
  COUNT(*) AS total
FROM glpi_tickets t
LEFT JOIN glpi_itilcategories c ON c.id = t.itilcategories_id
WHERE t.is_deleted = 0
  AND t.date >= '2026-01-01'
GROUP BY c.name
ORDER BY total DESC;
```

### 5.3 Cumplimiento de TTR

```sql
SELECT
  SUM(CASE WHEN solvedate IS NOT NULL AND solvedate <= time_to_resolve THEN 1 ELSE 0 END) AS dentro_sla,
  SUM(CASE WHEN solvedate IS NOT NULL THEN 1 ELSE 0 END) AS resueltos,
  ROUND(
    100 * SUM(CASE WHEN solvedate IS NOT NULL AND solvedate <= time_to_resolve THEN 1 ELSE 0 END)
    / NULLIF(SUM(CASE WHEN solvedate IS NOT NULL THEN 1 ELSE 0 END), 0),
    2
  ) AS porcentaje_cumplimiento
FROM glpi_tickets
WHERE is_deleted = 0
  AND time_to_resolve IS NOT NULL
  AND date >= '2026-01-01';
```

### 5.4 MTTR por prioridad

```sql
SELECT
  priority,
  ROUND(AVG(TIMESTAMPDIFF(HOUR, date, solvedate)), 2) AS mttr_horas,
  COUNT(*) AS resueltos
FROM glpi_tickets
WHERE is_deleted = 0
  AND solvedate IS NOT NULL
  AND date >= '2026-01-01'
GROUP BY priority
ORDER BY priority;
```

### 5.5 Tickets asociados a activos

```sql
SELECT
  i.itemtype,
  COUNT(*) AS total
FROM glpi_items_tickets i
JOIN glpi_tickets t ON t.id = i.tickets_id
WHERE t.is_deleted = 0
  AND t.date >= '2026-01-01'
GROUP BY i.itemtype
ORDER BY total DESC;
```

**Advertencia:** el esquema de GLPI puede cambiar entre versiones. Antes de usar una consulta en producción, probarla en una copia de la base y validar los nombres de tablas y columnas de la versión instalada. No se ejecutan `UPDATE` ni `DELETE` directos sobre la base.

## 6. Reporte mensual

### 6.1 Estructura

1. **Resumen ejecutivo:** tres hallazgos y tres acciones.
2. **Volumen:** tickets creados, cerrados y backlog.
3. **Cumplimiento:** TTO, TTR y tickets vencidos.
4. **Demanda:** categorías, sedes y activos con más incidentes.
5. **Calidad:** reaperturas, FCR y satisfacción.
6. **Conocimiento:** artículos nuevos, actualizados y usados.
7. **Inventario:** activos nuevos, retirados y garantías por vencer.
8. **Incidentes relevantes:** P1/P2, causa raíz y acciones.
9. **Plan de mejora:** acciones, responsables, fechas e indicadores.
10. **Anexos:** consultas, evidencias y limitaciones.

### 6.2 Ejemplo de tablero del laboratorio

Los siguientes valores son un ejemplo didáctico, no datos reales de una empresa:

| Indicador | Enero | Febrero | Marzo | Tendencia |
|---|---|---|---|---|
| Tickets creados | 120 | 132 | 118 | Estable |
| Tickets cerrados | 115 | 128 | 121 | Mejora |
| Backlog | 18 | 22 | 19 | Estable |
| Cumplimiento TTO | 92 % | 94 % | 96 % | Mejora |
| Cumplimiento TTR | 84 % | 87 % | 90 % | Mejora |
| Reapertura | 6 % | 5 % | 4 % | Mejora |
| CSAT | 80 % | 83 % | 86 % | Mejora |

La lectura correcta no es "todo va bien": el backlog sigue cerca del límite y la categoría Impresión concentra el 22 % de los tickets. La acción debe atacar la causa, no solo celebrar el porcentaje.

## 7. Análisis de causas

### 7.1 Herramientas

| Herramienta | Uso |
|---|---|
| Pareto | Identificar el 20 % de causas que genera el 80 % de los tickets |
| 5 porqués | Llegar a la causa raíz de un incidente |
| Ishikawa | Agrupar causas por persona, proceso, tecnología, entorno |
| Tendencia | Detectar aumento o reducción en el tiempo |
| Benchmark interno | Comparar sedes, turnos o categorías |

### 7.2 Ejemplo de Pareto

| Categoría | Tickets | Acumulado |
|---|---|---|
| Impresión | 44 | 37 % |
| Accesos | 30 | 63 % |
| Red / VPN | 22 | 81 % |
| Correo | 14 | 93 % |
| Otros | 8 | 100 % |

Si Impresión, Accesos y Red concentran el 81 %, el plan debe priorizar esas tres categorías. Un artículo de KB sobre la cola de impresión y una guía de VPN pueden reducir el volumen más que una campaña genérica.

## 8. Plan de mejora

### 8.1 Priorización

| Acción | Impacto | Esfuerzo | Prioridad |
|---|---|---|---|
| Publicar guía de VPN | Alto | Bajo | 1 |
| Automatizar restablecimiento de contraseña | Alto | Medio | 2 |
| Revisar driver de impresoras | Medio | Bajo | 3 |
| Crear artículo de acceso a carpetas | Medio | Bajo | 4 |
| Implementar encuesta de satisfacción | Medio | Medio | 5 |
| Migrar inventario manual a agente | Alto | Alto | 6 |

### 8.2 Plan de acción

| Acción | Responsable | Fecha | Indicador | Estado |
|---|---|---|---|---|
| Publicar 10 artículos de KB | Soporte N1 | 2026-12-20 | Uso de KB ≥ 15 % | En curso |
| Reducir backlog a ≤ 15 % | Supervisión | 2026-12-31 | Backlog mensual | En curso |
| Revisar SLA de P3 | Jefatura TI | 2026-12-18 | Cumplimiento TTR | Pendiente |
| Automatizar reporte mensual | Infraestructura | 2027-01-15 | Horas de elaboración | Pendiente |
| Auditar 20 tickets cerrados | Calidad | 2026-12-22 | Precisión ≥ 95 % | Pendiente |

Cada acción debe tener un responsable con nombre, una fecha y un indicador medible. "Mejorar la atención" no es una acción.

## 9. Dashboard y comunicación

### 9.1 Vista operativa diaria

- Tickets nuevos sin asignar.
- P5/P6 abiertos.
- Tickets vencidos o por vencer.
- Backlog por técnico.
- Encuestas negativas recientes.

### 9.2 Vista mensual para jefatura

- Cumplimiento de SLA por prioridad.
- Volumen y tendencia.
- Top cinco categorías y activos.
- Reaperturas y satisfacción.
- Acciones de mejora y su avance.

### 9.3 Buenos gráficos

- Barras para comparar categorías.
- Líneas para tendencias en el tiempo.
- Pareto para priorizar.
- Semáforos para cumplimiento.
- Evitar gráficos 3D, escalas engañosas y colores sin significado.

## 10. Satisfacción y voz del usuario

La encuesta se envía al cerrar el ticket. Un modelo simple:

| Pregunta | Escala |
|---|---|
| ¿Qué tan satisfecho está con la atención? | 1–5 |
| ¿El problema se resolvió? | Sí / No |
| ¿El tiempo de respuesta fue adecuado? | Sí / No |
| Comentario libre | Texto |

Analizar:

- Promedio y distribución, no solo el promedio.
- Comentarios negativos por categoría y técnico.
- Relación entre cumplimiento de SLA y satisfacción.
- Casos donde el SLA se cumplió pero la experiencia fue mala.

La satisfacción no reemplaza el cumplimiento; ambos dimensionan la calidad.

## 11. Auditoría y validación

| Actividad | Frecuencia | Responsable |
|---|---|---|
| Revisión de tickets sin categoría | Semanal | Supervisión |
| Auditoría de 20 tickets cerrados | Mensual | Calidad |
| Validación de SLA y calendario | Mensual | Jefatura |
| Revisión de accesos y perfiles | Trimestral | Seguridad |
| Prueba de restauración | Trimestral | Infraestructura |
| Revisión de artículos de KB | Semestral | Soporte |

Criterios de auditoría:

1. El ticket tiene síntoma, impacto y categoría.
2. La solución está documentada y es reproducible.
3. El activo está vinculado cuando corresponde.
4. El SLA se aplicó correctamente.
5. El cierre tiene confirmación o justificación.
6. No hay datos personales innecesarios.

## 12. Resultados esperados

Al finalizar el proyecto, el estudiante debe presentar:

- Un tablero operativo y otro mensual.
- Un reporte mensual con datos del laboratorio.
- Tres hallazgos sustentados con evidencia.
- Un plan de mejora con responsables y fechas.
- Una consulta SQL validada sobre una copia de la base.
- Una comparación antes/después de al menos una acción.

## 13. Referencias

- [Documentación de GLPI](https://glpi-project.org/documentation/) — GLPI Project. Consultado: 2026-12-11.
- [GLPI: reportes](https://glpi-project.org/documentation/) — GLPI Project. Consultado: 2026-12-11.
- [MariaDB Documentation](https://mariadb.org/documentation/) — MariaDB Foundation. Consultado: 2026-12-11.
- [ITIL 4 Foundation](https://www.peoplecert.org/browse-certifications/it-governance-and-service-management/ITIL-1/itil-4-foundation-2565) — PeopleCert. Consultado: 2026-12-11.
- [NIST Cybersecurity Framework](https://www.nist.gov/cyberframework) — NIST. Consultado: 2026-12-11.

## 14. Documentos relacionados

- [Instalación de GLPI](01-instalacion-glpi.md)
- [Operación, SLA y base de conocimiento](02-operacion-sla-base-conocimiento.md)
- [README del proyecto](README.md)
