# Visualización, publicación, RLS y rendimiento

> Un reporte profesional no termina en el lienzo: se publica, se asegura, se actualiza y se monitorea. La última milla es donde se pierde la confianza si no hay controles.

---

## 1. Diseño del reporte

### Antes de arrastrar visuales

1. ¿Quién es la audiencia?
2. ¿Qué decisión tomará?
3. ¿Cuál es el KPI principal?
4. ¿Qué preguntas sigue?
5. ¿Qué filtros necesita?
6. ¿Qué frecuencia de actualización?

### Estructura recomendada

| Página | Contenido |
|---|---|
| 1. Resumen | 3-5 KPIs, tendencia, conclusión |
| 2. Detalle | Por dimensión, tabla, comparaciones |
| 3. Diagnóstico | Segmentos, anomalías, contribución |
| 4. Metodología | Definiciones, fuentes, filtros |
| 5. Validación | Totales de control (puede estar oculta) |

### Reglas de diseño

- Una idea por visual.
- Título con el hallazgo, no solo la dimensión.
- Máximo 5-7 visuales por página.
- Colores consistentes y accesibles.
- Etiquetas claras, unidades visibles.
- Sin 3D, sin sombras innecesarias.
- Segmentadores en una zona predecible.
- Orden de lectura: arriba-izquierda a abajo-derecha.

---

## 2. Elegir el visual

| Pregunta | Visual |
|---|---|
| Comparar categorías | Barras horizontales |
| Evolución en el tiempo | Líneas |
| Contribución a un total | Barras apiladas / waterfall |
| Distribución | Histograma / boxplot (custom) |
| Correlación | Dispersión |
| Parte de un todo (pocas categorías) | Donut con moderación |
| Detalle exacto | Tabla / matriz |
| KPI único | Tarjeta / KPI visual |
| Mapa | Solo si la geografía es relevante |

Evita gráficos de torta con muchas categorías, ejes truncados y escalas que exageran diferencias.

---

## 3. Accesibilidad

- Contraste suficiente (WCAG AA).
- No dependas solo del color para transmitir significado.
- Texto alternativo en visuales.
- Orden de tabulación lógico.
- Títulos y etiquetas legibles.
- Tamaño de fuente mínimo razonable.
- Compatibilidad con lectores de pantalla.

Power BI tiene un panel de accesibilidad y comprobaciones. Úsalo antes de publicar.

---

## 4. Publicación

### Áreas de trabajo

- **Mi área de trabajo:** desarrollo personal.
- **Áreas de trabajo compartidas:** colaboración.
- **Aplicaciones:** distribución a usuarios finales.

### Flujo

1. Publicar desde Desktop.
2. Asignar área de trabajo.
3. Configurar credenciales del dataset.
4. Programar actualización.
5. Crear la app (si corresponde).
6. Asignar permisos.
7. Validar con un usuario.

### Permisos

- Viewer: solo ver.
- Contributor: editar contenido.
- Member: administrar.
- Admin: control total.

Aplica mínimo privilegio. No des Admin para "que funcione".

---

## 5. Actualización programada

- Requiere licencia adecuada y, para fuentes locales, gateway.
- Configura frecuencia según la decisión, no por moda.
- Revisa el historial.
- Configura alertas de fallo.
- Documenta la ventana de actualización.
- Valida totales después del refresco.

### Gateway

- Instalado en un servidor Windows.
- Cuenta de servicio con permisos de lectura.
- Configuración de origen de datos.
- Monitoreo de estado.
- Plan de continuidad.

---

## 6. RLS: seguridad a nivel de fila

### RLS estática

```dax
-- Rol: Lima
[departamento] = "Lima"
```

### RLS dinámica

```dax
-- Rol: Vendedor
[email] = USERPRINCIPALNAME()
```

O con una tabla de seguridad:

```dax
-- Tabla SeguridadUsuarios: email, vendedor_id
[email] = USERPRINCIPALNAME()
```

La tabla se relaciona con la dimensión y filtra los hechos.

### Configuración

1. Modelado → Administrar roles.
2. Crear rol.
3. Agregar tabla y expresión DAX.
4. Guardar.
5. Ver como rol.
6. Publicar.
7. Asignar usuarios/grupos al rol en el servicio.

### Pruebas

- Ver como rol en Desktop.
- Probar con un usuario real en el servicio.
- Verificar que los totales cambien.
- Probar un usuario sin rol (no debe ver datos).
- Documentar la lógica.

### Limitaciones

- RLS no cifra los datos.
- No protege contra usuarios con permisos de edición.
- No reemplaza la seguridad de la fuente.
- Requiere mantenimiento de la tabla de seguridad.
- El rendimiento puede verse afectado.

---

## 7. Rendimiento

### Modelo

- Reduce columnas y cardinalidad.
- Evita relaciones bidireccionales.
- Usa medidas, no columnas calculadas.
- Revisa el tamaño del modelo.
- Separa hechos y dimensiones.

### DAX

- Variables.
- Evita iteradores innecesarios.
- No uses `FILTER` sobre tablas completas.
- Mide con DAX Studio.
- Revisa las consultas del visual.

### Visuales

- Menos visuales por página.
- Evita tablas con miles de filas.
- Limita el uso de segmentaciones costosas.
- Usa "Aplicar" en segmentaciones, no "Actualizar".
- Reduce el número de páginas si no se usan.

### Herramientas

- Performance Analyzer (Desktop).
- DAX Studio.
- Tabular Editor (edición avanzada).
- VertiPaq Analyzer.

---

## 8. Monitoreo y mantenimiento

| Actividad | Frecuencia |
|---|---|
| Revisar actualizaciones fallidas | Diaria/semanal |
| Validar totales | Cada actualización |
| Revisar uso del reporte | Mensual |
| Actualizar permisos | Al cambiar el equipo |
| Revisar medidas y modelo | Trimestral |
| Documentar cambios | Cada versión |

---

## 9. Documentación del reporte

Incluye:

- Objetivo y audiencia.
- Fuentes y periodo.
- Modelo (diagrama).
- Medidas y definiciones.
- Páginas y visuales.
- Filtros y RLS.
- Frecuencia de actualización.
- Limitaciones.
- Autor y versión.

---

## 10. Checklist antes de publicar

- [ ] Los totales cuadran con la fuente.
- [ ] Las medidas están documentadas.
- [ ] El modelo tiene relaciones correctas.
- [ ] La tabla calendario está marcada.
- [ ] RLS probado.
- [ ] Accesibilidad revisada.
- [ ] Sin datos personales innecesarios.
- [ ] Títulos con hallazgos.
- [ ] Sin visuales 3D.
- [ ] Actualización programada.
- [ ] Un usuario validó el reporte.
- [ ] Existe una página de metodología.

---

## 11. Errores frecuentes

- Publicar sin configurar credenciales.
- Compartir con "todo el mundo" por defecto.
- RLS mal probado.
- Actualización fallida sin alerta.
- Reporte con 30 visuales.
- Medidas sin documentar.
- Modelo con relaciones muchos a muchos.
- Duplicar reportes en lugar de usar una app.
- No medir el uso.
- Presentar datos sintéticos como reales.

---

## 12. Ejercicio

1. Diseña la estructura de páginas de un reporte comercial.
2. Crea 3 roles RLS y pruébalos.
3. Configura una actualización programada (o documenta el proceso si no tienes licencia).
4. Ejecuta Performance Analyzer en una página.
5. Escribe un plan de monitoreo mensual.
6. Publica (o documenta) el reporte y comparte el enlace.

---

## 13. Referencias

- Microsoft Learn. *Power BI documentation*. <https://learn.microsoft.com/en-us/power-bi/>
- Microsoft Learn. *Row-level security*. <https://learn.microsoft.com/en-us/power-bi/enterprise/service-admin-rls>
- Microsoft Learn. *Accessibility*. <https://learn.microsoft.com/en-us/power-bi/create-reports/desktop-accessibility-creating-reports>
- Microsoft Learn. *Performance Analyzer*. <https://learn.microsoft.com/en-us/power-bi/create-reports/desktop-performance-analyzer>
- Microsoft Learn. *Deployment pipelines*. <https://learn.microsoft.com/en-us/power-bi/create-reports/deployment-pipelines-overview>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [03-dax-contexto-medidas.md](03-dax-contexto-medidas.md)
