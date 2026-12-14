# Open source y BI gratuito: Metabase, Superset y Looker Studio

> "Gratis" no significa "sin costo". Significa que el gasto se mueve de la licencia a la infraestructura, el mantenimiento y el tiempo del equipo.

---

## 1. Metabase

### Qué es

Herramienta de BI open source con edición comunitaria gratuita y ediciones de pago (Pro/Enterprise) con funciones adicionales.

### Conceptos

- **Question:** consulta visual o SQL.
- **Dashboard:** colección de preguntas.
- **Collection:** carpeta.
- **Database:** conexión.
- **Model:** vista reutilizable.

### Ejemplo SQL

```sql
SELECT
    DATE_TRUNC('month', fecha) AS mes,
    canal,
    SUM(venta_neta_pen) AS ventas,
    SUM(margen_bruto_pen) AS margen
FROM ventas
GROUP BY 1, 2
ORDER BY 1, 2;
```

### Fortalezas

- Instalación simple.
- Interfaz amigable para usuarios no técnicos.
- Conexión a PostgreSQL, MySQL, BigQuery, Snowflake y más.
- Embudos y preguntas sin SQL.

### Límites

- Funciones avanzadas (sandbox, auditoría) en planes pagos.
- Gobierno limitado en la versión comunitaria.
- Requiere administración del servidor.
- Personalización visual menor que Tableau.

### Licencia

Verifica la licencia vigente en el repositorio oficial. La edición comunitaria es gratuita; las ediciones Pro/Enterprise son de pago.

---

## 2. Apache Superset

### Qué es

Plataforma de BI open source, orientada a equipos técnicos, con SQL Lab y dashboards.

### Conceptos

- **Database:** conexión.
- **Dataset:** tabla o consulta guardada.
- **Chart:** visual.
- **Dashboard:** composición.
- **SQL Lab:** editor SQL.

### Fortalezas

- Open source Apache.
- Amplia variedad de visuales.
- SQL Lab potente.
- Roles y permisos.
- Escalable.

### Límites

- Instalación y mantenimiento más complejos.
- Curva de aprendizaje mayor.
- No es tan simple para usuarios de negocio.
- Requiere infraestructura.

---

## 3. Looker Studio

### Qué es

Herramienta gratuita de Google para dashboards, con conectores a Google Analytics, Sheets, BigQuery y bases de datos.

### Fortalezas

- Gratuita para uso general.
- Fácil de compartir.
- Integración con Google.
- Plantillas.

### Límites

- Gobierno y modelado menos robustos.
- Rendimiento depende de la fuente.
- Conectores de pago para algunas fuentes.
- Funciones avanzadas limitadas.
- Propiedad y permisos ligados a cuentas Google.

### Cuándo usarla

- Reportes de marketing.
- Pymes con Google Workspace.
- Prototipos.
- Portafolio personal.

---

## 4. Comparación

| Criterio | Metabase | Superset | Looker Studio |
|---|---|---|---|
| Licencia | Open source + planes pagos | Apache 2.0 | Gratuito |
| Instalación | Simple | Compleja | Ninguna (SaaS) |
| Usuarios no técnicos | Muy bueno | Medio | Muy bueno |
| SQL | Sí | Sí | Limitado |
| Gobierno | Medio | Medio-alto | Bajo-medio |
| Costo | Infraestructura + tiempo | Infraestructura + tiempo | Gratis, con límites |
| Ideal para | Pymes, equipos chicos | Equipos técnicos | Marketing, Google |

---

## 5. Costo total de propiedad

### Autohospedado

| Componente | Costo |
|---|---|
| Servidor/cloud | Mensual |
| Base de datos | Incluida o adicional |
| Instalación | Horas de TI |
| Mantenimiento | Actualizaciones, backups |
| Seguridad | Parches, accesos |
| Soporte | Comunidad o contrato |
| Capacitación | Horas |

### SaaS gratuito

| Componente | Costo |
|---|---|
| Licencia | 0 |
| Límites | Funciones, usuarios, volumen |
| Datos | Riesgo de exposición |
| Soporte | Limitado |
| Migración | Si la herramienta cambia |

Un cálculo honesto incluye horas del equipo. Si administrar Metabase consume 10 horas al mes de un analista, no es gratis.

---

## 6. Seguridad en herramientas open source

- Mantén la versión actualizada.
- Cambia credenciales por defecto.
- Usa HTTPS.
- Restringe el acceso a la red.
- Configura backups.
- Aplica mínimo privilegio.
- Audita accesos.
- No expongas la base de datos directamente a internet.
- Revisa la licencia y el soporte.

---

## 7. Práctica con Metabase

1. Instala Metabase con Docker (si tienes Docker):

```bash
docker run -d -p 3000:3000 --name metabase metabase/metabase
```

2. Abre `http://localhost:3000`.
3. Conecta PostgreSQL con la base `bootcamp_datos`.
4. Crea una pregunta: ventas por mes.
5. Crea un dashboard con tres visuales.
6. Agrega un filtro de canal.
7. Documenta el proceso y los límites encontrados.

Si no tienes Docker, documenta los pasos y usa Looker Studio con un CSV exportado.

---

## 8. Práctica con Looker Studio

1. Exporta un resumen de ventas a Google Sheets.
2. Abre Looker Studio.
3. Conecta la hoja.
4. Crea un gráfico de líneas por mes.
5. Crea una tabla por canal.
6. Agrega un filtro de fecha.
7. Comparte el enlace (solo si no hay datos sensibles).

---

## 9. Criterios de decisión

| Pregunta | Si sí | Si no |
|---|---|---|
| ¿Hay equipo de TI para mantener? | Superset/Metabase | Looker Studio/Power BI |
| ¿Se necesita gobierno fuerte? | Looker/Power BI Premium | Metabase/Looker Studio |
| ¿Presupuesto cero? | Looker Studio/Metabase OSS | Evaluar TCO |
| ¿Usuarios no técnicos? | Metabase/Looker Studio | Superset |
| ¿Datos sensibles? | Autohospedado con controles | SaaS con contrato |

---

## 10. Errores frecuentes

- Creer que open source es gratis.
- Instalar sin backups.
- Exponer el servidor a internet.
- No actualizar.
- Ignorar límites de la versión gratuita.
- Comparar funciones de planes distintos.
- No documentar la decisión.
- Migrar sin plan.

---

## 11. Referencias

- Metabase. *Documentation*. <https://www.metabase.com/docs>
- Metabase. *Pricing*. <https://www.metabase.com/pricing>
- Apache Superset. *Documentation*. <https://superset.apache.org/docs/intro>
- Looker Studio. *Help*. <https://support.google.com/looker-studio>
- Docker. <https://docs.docker.com/>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [01-tableau-looker-qlik.md](01-tableau-looker-qlik.md) · **Siguiente módulo:** [16-git-github](../16-git-github/README.md)
