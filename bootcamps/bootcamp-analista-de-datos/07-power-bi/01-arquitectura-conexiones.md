# Arquitectura, conexiones y Power Query en Power BI

> Power BI no empieza en el lienzo: empieza en la decisión de cómo obtener, transformar y almacenar los datos. Una mala conexión produce refrescos lentos y modelos frágiles.

---

## 1. Componentes de Power BI

| Componente | Función | Licencia |
|---|---|---|
| Power BI Desktop | Desarrollar reportes y modelos | Gratis |
| Power BI Service | Publicar, compartir, actualizar | Pro/PPU de pago; prueba limitada |
| Power BI Mobile | Consumir reportes | Según licencia |
| Power BI Gateway | Conectar fuentes locales | Incluido con el servicio; configuración |
| Power BI Report Server | Servidor local | Licencia corporativa |
| Fabric | Plataforma unificada de datos y BI | Capacidad de pago; prueba |

**Aclaración:** Desktop es gratuito para desarrollo. Publicar y compartir en el servicio requiere licencia. No presentes funciones de pago como gratuitas.

---

## 2. Flujo de trabajo profesional

```mermaid
flowchart LR
    A[Fuente] --> B[Power Query]
    B --> C[Modelo]
    C --> D[Medidas DAX]
    D --> E[Visuales]
    E --> F[Publicación]
    F --> G[Actualización]
    G --> H[Monitoreo]
```

Cada etapa tiene decisiones:

| Etapa | Decisión | Riesgo |
|---|---|---|
| Fuente | Importar vs DirectQuery | Rendimiento y frescura |
| Power Query | Transformar vs dejar en SQL | Duplicación de lógica |
| Modelo | Estrella vs plano | Medidas incorrectas |
| DAX | Medida vs columna | Rendimiento |
| Visual | Gráfico vs tabla | Mala interpretación |
| Publicación | Área de trabajo y permisos | Exposición de datos |
| Actualización | Frecuencia y gateway | Datos obsoletos |

---

## 3. Modos de almacenamiento

### Import

- Los datos se cargan en el modelo (VertiPaq, en memoria comprimida).
- Consultas rápidas.
- Requiere refresco.
- Límite de tamaño según licencia/capacidad.
- Recomendado para la mayoría de reportes.

### DirectQuery

- Las consultas se envían a la fuente en tiempo de visualización.
- Datos actualizados.
- Rendimiento depende de la fuente y la red.
- Menos funciones DAX disponibles.
- Puede saturar el origen.

### Direct Lake (Fabric)

- Lee archivos Delta de OneLake sin importar todo.
- Combina frescura y rendimiento.
- Requiere Fabric y un lakehouse/warehouse.
- Tiene consideraciones de "fallback" a DirectQuery.

### Composite

- Combina tablas import y DirectQuery.
- Útil para detalle histórico importado y datos recientes en vivo.
- Más complejo de modelar y optimizar.

### Elegir

| Necesidad | Recomendación |
|---|---|
| Reporte gerencial diario | Import |
| Datos casi en tiempo real | DirectQuery o Direct Lake |
| Fuente lenta | Import |
| Millones de filas y Fabric | Direct Lake |
| Prototipo | Import |

---

## 4. Conexiones

### Archivos

- CSV: `Obtener datos → Texto/CSV`.
- Excel: `Obtener datos → Excel`.
- Carpeta: `Obtener datos → Carpeta` para varios archivos.
- SharePoint: conector específico.

### Bases de datos

- PostgreSQL: `Obtener datos → Base de datos → PostgreSQL`.
- SQL Server: conector nativo.
- MySQL: conector nativo.
- Requiere servidor, base y credenciales.

### Servicios

- SharePoint, Dynamics, Salesforce, Google Analytics.
- APIs REST: `Obtener datos → Web`.
- OData.

### Credenciales

- No guardes contraseñas en el archivo `.pbix`.
- Usa la configuración de credenciales del servicio.
- Para gateway, configura la cuenta de servicio.
- Aplica mínimo privilegio: solo lectura.

---

## 5. Power Query

### Pasos esenciales

1. Seleccionar la fuente.
2. Revisar la vista previa.
3. Promover encabezados.
4. Cambiar tipos.
5. Eliminar columnas innecesarias.
6. Filtrar filas.
7. Combinar o anexar.
8. Renombrar pasos con claridad.
9. Cargar al modelo.

### Consulta de carpeta

Para archivos mensuales con la misma estructura:

1. `Obtener datos → Carpeta`.
2. Combinar archivos.
3. Agregar columna `Nombre.1` o ruta.
4. Filtrar extensiones.
5. Validar que todas las hojas/archivos tengan las mismas columnas.

Ventaja: no copias y pegas cada mes.

### Combinar vs anexar

- **Combinar (merge):** une columnas por clave. Equivale a JOIN.
- **Anexar (append):** apila filas. Equivale a UNION ALL.

### Query folding

Si la fuente es relacional, Power Query intenta traducir pasos a SQL. Cuantos más pasos se plieguen, menos datos se traen.

- Filtra y selecciona columnas temprano.
- Evita funciones no traducibles.
- Revisa "Ver consulta nativa".
- Un paso que rompe el plegado puede ralentizar todo.

---

## 6. Buenas prácticas en Power Query

- Nombra consultas con propósito: `Ventas_Crudas`, `DimClientes`, `FactVentas`.
- Una consulta, una responsabilidad.
- Documenta el origen y los filtros.
- Cambia tipos explícitamente.
- No cargues columnas que no usarás.
- Evita pasos redundantes.
- No uses "Quitar errores" sin investigar.
- Separa staging de presentación.
- Mantén una consulta de validación (conteos, nulos, duplicados).
- Versiona el archivo y documenta cambios.

---

## 7. Parámetros

Un parámetro permite cambiar ruta, servidor o periodo sin editar consultas.

1. Inicio → Administrar parámetros → Nuevo parámetro.
2. Nombre: `RutaDatos`, tipo texto, valor.
3. Reemplaza la ruta fija.
4. Documenta cómo cambiarlo.

Para entornos (dev/prod), usa parámetros y no edites manualmente cada consulta.

---

## 8. Errores de conexión frecuentes

| Error | Causa | Solución |
|---|---|---|
| No se puede conectar | Credenciales o red | Revisar credenciales y firewall |
| Tabla no encontrada | Esquema o nombre cambió | Actualizar consulta |
| Tipos incorrectos | Configuración regional | Definir tipos y locale |
| Refresco lento | Consulta no plegada | Revisar folding y filtros |
| Duplicados | Join muchos a muchos | Validar cardinalidad |
| Columnas cambiadas | Fuente evolucionó | Manejar nombres dinámicos con cuidado |

---

## 9. Actualización

### En Desktop

- `Inicio → Actualizar`.
- `Actualizar todo` vs `Actualizar tabla`.

### En Service

- Programar refresco (frecuencia según licencia).
- Configurar gateway para fuentes locales.
- Revisar historial de actualizaciones.
- Alertar si falla.

### Buenas prácticas

- Programa el refresco fuera de horas punta.
- Documenta la ventana de actualización.
- Monitorea duración y fallos.
- No actualices cada minuto si la decisión es mensual.
- Valida totales después de actualizar.

---

## 10. Seguridad de conexión

- Usa cuentas de servicio para el gateway, no cuentas personales.
- Rota credenciales.
- Restringe quién puede publicar.
- Separa áreas de trabajo por dominio.
- No publiques datos personales sin base legal.
- Aplica RLS cuando corresponda (ver archivo 04).

---

## 11. Caso: conectar el dataset del bootcamp

1. Abre Power BI Desktop.
2. `Obtener datos → Texto/CSV`.
3. Selecciona `datasets/raw/ventas.csv`.
4. Verifica codificación UTF-8 y delimitador coma.
5. Promueve encabezados.
6. Cambia `fecha` a Fecha, montos a Decimal, `descuento_pct` a Porcentaje.
7. Filtra `venta_neta_pen > 0`.
8. Renombra la consulta a `FactVentas`.
9. Repite con clientes, productos, vendedores y calendario.
10. Carga al modelo.

---

## 12. Ejercicio

1. Conecta los cinco CSV principales.
2. Documenta cada consulta: origen, filtros, tipos.
3. Crea una consulta de validación con conteos.
4. Configura un parámetro de ruta.
5. Compara Import vs DirectQuery en una copia del modelo.
6. Escribe tres riesgos de tu diseño de conexión.

---

## 13. Referencias

- Microsoft Learn. *Power BI documentation*. <https://learn.microsoft.com/en-us/power-bi/>
- Microsoft Learn. *Storage modes in Power BI*. <https://learn.microsoft.com/en-us/power-bi/transform-model/desktop-storage-mode>
- Microsoft Learn. *Power Query documentation*. <https://learn.microsoft.com/en-us/power-query/>
- Microsoft Learn. *Query folding*. <https://learn.microsoft.com/en-us/power-query/query-folding-basics>
- Microsoft Learn. *Direct Lake*. <https://learn.microsoft.com/en-us/fabric/get-started/direct-lake-overview>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [02-modelo-estrella-relaciones.md](02-modelo-estrella-relaciones.md)
