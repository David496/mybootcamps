# Módulo 15 — Herramientas BI alternativas

> Power BI no es la única herramienta. Tableau domina en visualización, Looker en modelado semántico, Qlik en asociación, y las opciones open source reducen costos. Un analista debe elegir con criterio, no por moda.

---

## 1. Introducción

El mercado peruano está dominado por Power BI y Excel, pero muchas empresas usan Tableau, Looker Studio, Qlik, Metabase o Superset. Saber comparar herramientas te permite adaptarte y responder en entrevistas sin fanatismo.

Este módulo no enseña cada herramienta a fondo: enseña qué las diferencia, cuándo elegir cada una y cómo trasladar conceptos (modelo, medidas, filtros, permisos) de una a otra. Se practica con Looker Studio y Metabase, que tienen opciones gratuitas, y se documentan las licencias de pago.

## 2. Objetivos de aprendizaje

1. Comparar herramientas BI por arquitectura, licencia y caso de uso.
2. Identificar el concepto de modelado semántico en cada plataforma.
3. Trasladar un dashboard de Power BI a otra herramienta.
4. Conocer las capacidades y límites de las versiones gratuitas.
5. Evaluar costo total de propiedad.
6. Diseñar criterios de selección para una organización.
7. Evitar comparaciones engañosas de precios.
8. Entender el ecosistema open source.
9. Documentar una decisión de herramienta.
10. Practicar con datos del bootcamp.

## 3. Importancia profesional

En una entrevista pueden preguntarte:

- "¿Por qué usarías Tableau en lugar de Power BI?"
- "¿Qué es LookML?"
- "¿Metabase es gratuito?"
- "¿Cómo migrarías un reporte?"
- "¿Qué herramienta elegirías para una pyme con presupuesto limitado?"
- "¿Qué es un modelo semántico?"

La respuesta madura considera usuarios, datos, presupuesto, gobierno y soporte, no solo preferencia personal.

## 4. Conocimientos previos

- Módulo 07: Power BI.
- Módulo 09: visualización.
- Módulo 12: modelado dimensional.

## 5. Mapa del módulo

| Archivo | Contenido |
|---|---|
| [01-tableau-looker-qlik.md](01-tableau-looker-qlik.md) | Tableau, Looker, Qlik: conceptos, licencias, comparación |
| [02-open-source-metabase-superset.md](02-open-source-metabase-superset.md) | Metabase, Superset, Looker Studio, criterios y costos |

## 6. Desarrollo conceptual

### 6.1 Categorías

| Categoría | Herramientas | Modelo |
|---|---|---|
| BI comercial | Power BI, Tableau, Qlik | Modelo en la herramienta |
| BI con modelado semántico | Looker | LookML en el almacén |
| BI open source | Metabase, Superset | Consultas y modelos livianos |
| BI gratuito en la nube | Looker Studio | Conectores y campos calculados |
| Notebooks/BI código | Evidence, Observable | Código y Markdown |

### 6.2 Criterios de selección

1. Usuarios y perfiles.
2. Fuentes de datos.
3. Volumen y latencia.
4. Presupuesto.
5. Gobierno y seguridad.
6. Facilidad de uso.
7. Ecosistema y soporte.
8. Costo de implementación.
9. Curva de aprendizaje.
10. Estrategia tecnológica de la empresa.

### 6.3 Costo total de propiedad

No es solo la licencia:

- Implementación.
- Capacitación.
- Mantenimiento.
- Infraestructura.
- Integraciones.
- Migración.
- Soporte.

Una herramienta "gratuita" puede costar más en tiempo de administración.

## 7. Funcionamiento interno

Todas las herramientas BI comparten un flujo:

```text
Fuente → Modelo/consulta → Visual → Distribución
```

Cambian el lugar donde se define el modelo y el lenguaje de cálculo:

- Power BI: modelo tabular + DAX.
- Tableau: fuentes de datos + cálculos.
- Looker: LookML + SQL generado.
- Qlik: modelo asociativo + expresiones.
- Metabase: preguntas + SQL.
- Superset: datasets + SQL Lab.

## 8. Herramientas

- Tableau Public/Desktop.
- Looker Studio.
- Metabase.
- Apache Superset.
- Qlik Sense.
- Power BI (referencia).

## 9. Caso empresarial

Una pyme peruana quiere un tablero de ventas para 10 usuarios. Tiene PostgreSQL y presupuesto limitado. Opciones:

| Opción | Costo | Ventaja | Riesgo |
|---|---|---|---|
| Power BI Pro | Por usuario/mes | Ecosistema, soporte | Costo recurrente |
| Looker Studio | Gratuito | Bajo costo, Google | Menos gobierno |
| Metabase OSS | Gratuito + infraestructura | Autohospedado | Mantenimiento |
| Tableau | De pago | Visualización | Costo alto |

La decisión depende de quién administra, cuánto crecerá y qué soporte necesita.

## 10. Procedimiento paso a paso

1. Lista requerimientos.
2. Identifica usuarios y perfiles.
3. Evalúa fuentes.
4. Compara licencias vigentes.
5. Prueba con un caso real.
6. Calcula costo total.
7. Revisa seguridad.
8. Documenta la decisión.

## 11. Buenas prácticas

- Verifica precios en la fuente oficial.
- No compares planes distintos.
- Prueba con tus datos.
- Considera la curva de aprendizaje.
- Documenta supuestos.
- Piensa en migración.
- Revisa límites de la versión gratuita.
- Involucra a TI y seguridad.

## 12. Errores frecuentes

- Comparar solo precio por usuario.
- Ignorar costos de infraestructura.
- Asumir que lo gratuito no tiene límites.
- Elegir por preferencia personal.
- No probar con datos reales.
- Ignorar gobierno.
- Subestimar capacitación.
- No planificar la salida.

## 13. Limitaciones

Las licencias y funcionalidades cambian. Este módulo documenta el estado al 2026-12-12 y debe verificarse antes de decidir. No se incluyen cuentas, credenciales ni capturas de herramientas de pago. Las prácticas se realizan con versiones gratuitas o documentación oficial.

## 14. Documentación

Incluye:

- Requerimientos.
- Opciones evaluadas.
- Licencias y precios consultados.
- Prueba realizada.
- Costo total.
- Riesgos.
- Decisión.
- Fecha.

## 15. Glosario

**BI, Tableau, Looker, LookML, Qlik, Metabase, Superset, Looker Studio, modelo semántico, licencia, TCO, autohospedado, SaaS, conector, extracto, live connection.**

## 16. Referencias

- Tableau. *Pricing*. <https://www.tableau.com/pricing>
- Google Cloud. *Looker*. <https://cloud.google.com/looker>
- Qlik. *Pricing*. <https://www.qlik.com/us/pricing>
- Metabase. *Pricing*. <https://www.metabase.com/pricing>
- Apache Superset. <https://superset.apache.org/>
- Looker Studio. <https://lookerstudio.google.com/>

**Consultado:** 2026-12-12.

---

**Siguiente:** [01-tableau-looker-qlik.md](01-tableau-looker-qlik.md) · **Volver:** [README](../README.md)
