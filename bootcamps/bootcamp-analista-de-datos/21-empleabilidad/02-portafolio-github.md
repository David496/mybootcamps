# Portafolio y GitHub

> Un portafolio no es una colección de notebooks: es la demostración de que puedes resolver un problema, documentarlo y defenderlo.

---

## 1. Qué debe demostrar

1. Formula preguntas de negocio.
2. Obtiene y valida datos.
3. Limpia con criterio.
4. Analiza con SQL/Python/Excel.
5. Modela y visualiza.
6. Comunica hallazgos.
7. Declara limitaciones.
8. Documenta para reproducir.

No necesitas 20 proyectos. Necesitas 3-5 bien hechos.

---

## 2. Selección de proyectos

| Proyecto | Competencia | Nivel |
|---|---|---|
| Análisis comercial | SQL, Power BI, KPIs | Imprescindible |
| Clientes y marketing | RFM, cohortes, Python | Diferenciador |
| Finanzas | Presupuesto, variaciones | Diferenciador |
| Operaciones | Inventario, rotación | Sectorial |
| Integración SQL+Python | Automatización | Técnico |
| BI integral | Modelo, RLS, ETL | Avanzado |
| Final | Caso completo | Portafolio |

Elige los que cuenten una historia coherente con el rol objetivo.

---

## 3. Estructura de un proyecto

```text
proyecto/
├── README.md
├── datos/
│   └── README.md
├── sql/
│   └── analisis.sql
├── python/
│   └── analisis.py
├── docs/
│   ├── informe.md
│   └── metodologia.md
├── output/
│   └── (gráficos, CSV)
└── requirements.txt
```

### README

- Problema.
- Datos.
- Metodología.
- Hallazgos.
- Recomendaciones.
- Cómo ejecutar.
- Limitaciones.
- Autor.

---

## 4. Cada proyecto debe tener

### Pregunta

No "analicé ventas", sino "¿por qué cayó el margen en 2026?".

### Datos

Fuente, periodo, granularidad, limitaciones. Si son sintéticos, dilo.

### Método

Pasos, herramientas, supuestos, validaciones.

### Resultados

3-5 hallazgos con evidencia. Cifras con contexto.

### Recomendaciones

Acciones concretas, responsables y métricas.

### Limitaciones

Qué no puedes afirmar.

### Reproducibilidad

Comandos, dependencias, datos.

---

## 5. README que destaca

### Ejemplo

```markdown
# Análisis comercial 2024-2026

## Pregunta
¿Por qué cayó el margen 4 puntos en 2026?

## Datos
6 500 líneas de venta sintéticas (2024-01 a 2026-11), 80 clientes, 24 productos.
Limitación: sin devoluciones ni costos logísticos completos.

## Método
1. Perfilado y validación en PostgreSQL.
2. Modelo estrella en Power BI.
3. Análisis de contribución y regresión descriptiva.
4. Validación de totales contra la fuente.

## Hallazgos
- El margen pasó de 38.5 % a 34.5 %.
- 60 % de la caída se asocia a descuentos en Tecnología y Online.
- 20 clientes concentran el 45 % del margen.

## Recomendación
Limitar descuento a 15 % en las categorías afectadas durante 4 semanas, con criterio de reversión.

## Cómo ejecutar
...

## Limitaciones
Datos sintéticos; no es un caso real.
```

---

## 6. Visualizaciones

- Incluye 3-5 imágenes propias.
- Títulos con hallazgo.
- Ejes claros.
- Fuente.
- No uses capturas genéricas.
- Si el dashboard es interactivo, agrega enlace o video.
- No publiques datos personales.

---

## 7. GitHub

### Perfil

- Foto profesional.
- Bio con rol y stack.
- Enlaces a LinkedIn y portafolio.
- Repositorios fijados.

### Repositorios

- Nombres claros: `analisis-ventas-peru`.
- Descripción.
- README.
- Topics: `data-analysis`, `sql`, `power-bi`, `python`.
- Licencia.
- Sin secretos.

### Commits

- Historia legible.
- Mensajes claros.
- No "final final".

---

## 8. Portafolio web

Opciones:

- GitHub Pages.
- Notion público.
- Sitio estático.
- PDF con enlaces.

### Contenido

- Presentación breve.
- Proyectos con enlace.
- Habilidades.
- Contacto.
- CV descargable.

No necesitas un dominio propio para empezar.

---

## 9. Presentar un proyecto en 3 minutos

```text
1. Contexto y pregunta (30 s)
2. Datos y método (60 s)
3. Hallazgo principal (60 s)
4. Recomendación y limitación (30 s)
```

Ensaya. No leas.

---

## 10. Errores frecuentes

- Proyectos sin pregunta.
- README vacío.
- Código que no corre.
- Datos sin contexto.
- Capturas ajenas.
- Resultados inventados.
- Sin limitaciones.
- Demasiados proyectos superficiales.
- Notebooks sin orden.
- Sin enlace en el CV.

---

## 11. Checklist

- [ ] 3 proyectos completos.
- [ ] README en cada uno.
- [ ] Código reproducible.
- [ ] Datos identificados.
- [ ] Hallazgos con evidencia.
- [ ] Limitaciones.
- [ ] Visualizaciones propias.
- [ ] Sin datos personales.
- [ ] Enlaces en CV y LinkedIn.
- [ ] Perfil de GitHub cuidado.

---

## 12. Ejercicio

1. Elige tres proyectos.
2. Escribe el README de cada uno.
3. Verifica que el código corre desde cero.
4. Agrega una visualización propia.
5. Publica en GitHub.
6. Enlaza en LinkedIn.
7. Pide a alguien que lo revise en 5 minutos.
8. Corrige.

---

## 13. Referencias

- GitHub Docs. <https://docs.github.com/>
- GitHub Pages. <https://docs.github.com/en/pages>
- Choose a License. <https://choosealicense.com/>
- Kaggle. *Portfolio tips*. <https://www.kaggle.com/>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [01-cv-linkedin.md](01-cv-linkedin.md) · **Siguiente:** [03-entrevistas-tecnicas.md](03-entrevistas-tecnicas.md)
