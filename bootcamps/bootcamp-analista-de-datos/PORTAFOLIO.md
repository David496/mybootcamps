# Portafolio profesional de datos

> Un portafolio no es una carpeta con capturas de dashboards. Es evidencia de que puedes pensar un problema, trabajar con datos, validar resultados y comunicar una decisión.

---

## 1. Qué debe demostrar un portafolio junior

| Competencia | Evidencia mínima |
|---|---|
| SQL | Consultas con joins, CTE y funciones de ventana, resultados validados |
| Excel | Análisis, tabla dinámica, Power Query o modelo |
| Power BI | Modelo, DAX, dashboard, storytelling |
| Python | Script o notebook reproducible |
| Estadística | Análisis descriptivo y una comparación bien interpretada |
| Calidad | Reglas, nulos, duplicados, documento de supuestos |
| Negocio | Pregunta, KPIs, hallazgos y recomendaciones |
| Comunicación | README, informe ejecutivo, presentación |
| Git | Historial de commits y repositorio ordenado |

No necesitas demostrar todos los niveles C. Necesitas demostrar que sabes aprender y que tu trabajo es confiable.

---

## 2. Los tres proyectos que sí importan

En lugar de 10 proyectos superficiales, publica 3 proyectos pulidos:

1. **Análisis comercial completo** (Proyecto 01): SQL + Excel + Power BI + informe.
2. **Análisis de clientes** (Proyecto 02): RFM, cohortes, churn y campañas.
3. **Proyecto integrador** (Proyecto 05 o 07): Python + SQL + automatización + documentación.

Si tu objetivo es BI, añade el Proyecto 06. Si tu objetivo es finanzas u operaciones, adapta el tercer proyecto al sector.

---

## 3. Estructura de un repositorio de proyecto

```text
nombre-proyecto/
├── README.md
├── LICENSE
├── .gitignore
├── requirements.txt
├── data/
│   ├── raw/
│   └── processed/
├── sql/
│   ├── 01_staging.sql
│   ├── 02_modelo.sql
│   └── 03_kpis.sql
├── notebooks/
│   └── 01_eda.ipynb
├── src/
│   ├── limpieza.py
│   └── validaciones.py
├── powerbi/
│   ├── medidas.dax
│   └── especificacion-dashboard.md
├── outputs/
│   ├── tablas/
│   └── figuras/
├── docs/
│   ├── diccionario-de-datos.md
│   ├── supuestos.md
│   └── informe-ejecutivo.md
└── presentacion/
    └── guion.md
```

### Reglas

- No subas datos personales, credenciales ni archivos gigantes.
- Incluye datos sintéticos o un enlace a la fuente; si no puedes compartir datos, documenta el esquema y genera una muestra anonimizada.
- Un README debe permitir ejecutar el proyecto sin adivinar.
- Los notebooks deben estar ejecutados y con salidas legibles; no subas notebooks con errores.
- Los nombres de archivos deben ser descriptivos.
- Usa `.gitignore` para `.venv/`, `__pycache__/`, `.env`, archivos temporales y datos sensibles.

---

## 4. README mínimo

```markdown
# Título del proyecto

## Contexto
Empresa ficticia, sector, problema.

## Pregunta de negocio
¿Qué decisión debe apoyar el análisis?

## Datos
Fuente, periodo, granularidad, limitaciones.

## Método
SQL, Python, Power BI; pasos y supuestos.

## Resultados
3-5 hallazgos con evidencia.

## Recomendaciones
Qué hacer, con qué prioridad y qué riesgo.

## Cómo ejecutarlo
Requisitos, comandos, orden de scripts.

## Estructura
Árbol de carpetas.

## Limitaciones
Qué no se puede concluir.

## Autor
Nombre, LinkedIn, fecha.
```

---

## 5. Cómo presentar un dashboard

Un dashboard no se presenta diciendo "hice este gráfico". Se presenta así:

1. **Contexto:** "La empresa vende en cuatro canales y necesita explicar la caída del margen."
2. **Pregunta:** "¿Qué productos y canales explican la variación del margen entre agosto y octubre?"
3. **Método:** "Modelé ventas a nivel de línea, calculé margen por transacción y comparé contribuciones."
4. **Hallazgo:** "El 62 % de la caída se concentra en dos categorías con mayor descuento, no en un aumento de costo."
5. **Recomendación:** "Revisar la política de descuentos de esas categorías y monitorear el margen semanal."
6. **Limitación:** "No tenemos datos de competencia ni de elasticidad; la recomendación es una hipótesis a probar."

Este guion es más valioso que una captura bonita.

---

## 6. Portafolio en GitHub

### Perfil

- Foto profesional.
- Bio: "Analista de datos junior | SQL, Power BI, Python | Proyectos de análisis comercial y clientes".
- Enlace a LinkedIn.
- Repositorios fijados (3-6).

### Repositorios fijados

| Repo | Qué demuestra |
|---|---|
| `analisis-comercial-retail` | SQL + Power BI + negocio |
| `rfm-cohortes-clientes` | Análisis de clientes + Python |
| `pipeline-ventas-python` | Automatización + calidad |
| `dw-ventas-powerbi` | Modelado dimensional + BI |

### Qué evitar

- Repositorios con solo un notebook sin README.
- Código copiado sin explicación.
- Capturas sin contexto.
- Datos reales de una empresa.
- Commits con mensajes como "update", "cambios", "final final".
- Enlaces rotos.

---

## 7. Portafolio en LinkedIn

- Titular claro: "Data Analyst Junior | SQL · Power BI · Python · Excel".
- Extracto con evidencia, no adjetivos vacíos.
- Proyectos destacados con enlace al repositorio.
- Certificaciones con nombre oficial y fecha.
- Experiencia, prácticas y voluntariado.
- Aptitudes alineadas con las ofertas.
- Actividad: comparte un aprendizaje o un proyecto cada 2-4 semanas.

Ejemplo de extracto:

> Ingeniero de Software en transición a análisis de datos. Construyo reportes y análisis reproducibles con SQL, Power BI y Python. Mis proyectos cubren análisis comercial, segmentación RFM, cohortes y calidad de datos. Busco mi primera oportunidad como Analista de Datos Junior o BI Junior en Lima.

---

## 8. Presentación oral de 5 minutos

| Minuto | Contenido |
|---|---|
| 0:00-0:30 | Quién eres y qué problema resolviste |
| 0:30-1:30 | Contexto y preguntas de negocio |
| 1:30-2:30 | Datos, método y decisiones técnicas |
| 2:30-3:30 | Hallazgos con evidencia |
| 3:30-4:30 | Recomendaciones y limitaciones |
| 4:30-5:00 | Qué aprenderías o harías después |

Practica sin leer. Ten el dashboard abierto, pero cuenta la historia.

---

## 9. CV: cómo describir proyectos

### Mal

> Hice un dashboard de ventas en Power BI.

### Bien

> Analicé 6 500 líneas de venta (2024-2026) con SQL y Power BI; construí un modelo estrella y 12 medidas DAX para margen, ticket promedio y variación mensual. Identifiqué que dos categorías concentraban el 58 % de la caída de margen y propuse una revisión de descuentos.

### Muy bien

> Diseñé un pipeline reproducible en Python/SQL que valida 6 500 transacciones sintéticas, calcula KPIs comerciales y alimenta un dashboard de Power BI. Documenté supuestos, reglas de calidad y limitaciones; el análisis identificó concentración de margen en dos categorías y permitió priorizar una revisión de pricing.

---

## 10. Lista de comprobación final

- [ ] 3 proyectos publicados y fijados en GitHub.
- [ ] Cada README se entiende sin abrir el código.
- [ ] Cada proyecto tiene una pregunta de negocio clara.
- [ ] Hay al menos un análisis SQL no trivial.
- [ ] Hay un dashboard con narrativa.
- [ ] Hay un script Python reproducible.
- [ ] Las limitaciones están declaradas.
- [ ] No hay datos personales ni secretos.
- [ ] El CV y LinkedIn enlazan al portafolio.
- [ ] Puedo presentar cada proyecto en 5 minutos.
- [ ] Puedo responder "¿qué harías diferente?".
- [ ] Puedo explicar por qué elegí cada métrica.

---

**Relacionado:** [README](README.md) · [Proyectos](proyectos/README.md) · [Mercado laboral](MERCADO-LABORAL-PERU.md) · [Empleabilidad](21-empleabilidad/README.md) · [Git/GitHub](16-git-github/README.md)
