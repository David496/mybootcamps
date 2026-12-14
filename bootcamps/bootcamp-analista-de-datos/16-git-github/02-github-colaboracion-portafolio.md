# GitHub, colaboración y portafolio

> Tu GitHub es una entrevista que queda abierta. Cada repositorio comunica cómo piensas, cómo documentas y si tu trabajo es reproducible.

---

## 1. Publicar un repositorio

```bash
git init
git add .
git commit -m "agrega estructura inicial"
git branch -M main
git remote add origin git@github.com:usuario/repositorio.git
git push -u origin main
```

### Antes de publicar

- [ ] `.gitignore` configurado.
- [ ] Sin `.env` ni credenciales.
- [ ] Sin datos personales.
- [ ] README con instrucciones.
- [ ] Licencia definida (si aplica).
- [ ] Datos sintéticos identificados.
- [ ] Código probado.
- [ ] Historial razonable.

---

## 2. README profesional

### Estructura

```markdown
# Título del proyecto

> Una frase que explique qué pregunta responde.

## Problema de negocio
...

## Datos
Fuente, periodo, limitaciones.

## Metodología
Pasos, herramientas, supuestos.

## Hallazgos
3-5 bullets con evidencia.

## Recomendaciones
Acciones concretas.

## Cómo ejecutar
Requisitos y comandos.

## Estructura
Árbol de carpetas.

## Limitaciones
...

## Autor
...
```

### Buenas prácticas

- Empieza por el problema, no por la herramienta.
- Incluye una imagen del dashboard (si es tuya).
- Muestra el SQL o código clave.
- Explica cómo reproducir.
- Declara que los datos son sintéticos.
- No exageres resultados.

---

## 3. Pull requests

### Flujo

1. Crea una rama.
2. Haz cambios.
3. Push.
4. Abre PR.
5. Describe qué cambia y por qué.
6. Revisa.
7. Mergea.
8. Borra la rama.

### Descripción de PR

```markdown
## Qué cambia
Agrega análisis de margen por canal.

## Por qué
Responde la pregunta 3 del proyecto.

## Cómo probar
1. Ejecutar `python src/analisis.py`.
2. Revisar `output/margen_canal.csv`.

## Checklist
- [ ] Sin datos personales
- [ ] Documentación actualizada
- [ ] Pruebas ejecutadas
```

### Revisión

- Lee el diff.
- Verifica que no haya secretos.
- Prueba el código.
- Revisa nombres y documentación.
- Comenta con respeto.

---

## 4. Issues

Un issue documenta una tarea, un bug o una idea.

```markdown
## Descripción
El total de ventas no coincide con finanzas.

## Pasos para reproducir
1. Ejecutar consulta X.
2. Comparar con reporte Y.

## Resultado esperado
Totales iguales.

## Contexto
Periodo 2026-11, filtro canal Online.
```

Los issues muestran que sabes planificar y comunicar problemas.

---

## 5. GitHub Pages y portafolio

Puedes publicar un sitio estático con GitHub Pages:

1. Crea un repositorio `usuario.github.io`.
2. Agrega `index.html` o usa Jekyll.
3. Activa Pages en Settings.
4. Publica.

También puedes usar el README de perfil (`usuario/usuario`) para una presentación breve.

---

## 6. Portafolio: qué mostrar

### Proyectos

- 3-5 proyectos bien documentados.
- Cada uno con problema, datos, método, hallazgos y limitaciones.
- Código reproducible.
- Dashboard o visualización propia.
- Conclusiones honestas.

### No muestres

- Copias de cursos sin contexto.
- Notebooks sin explicación.
- Datos personales.
- Resultados inventados.
- Repositorios vacíos.
- Capturas de dashboards ajenos.

### Estructura sugerida

```text
portafolio-data/
├── README.md
├── proyectos/
│   ├── 01-ventas/
│   │   ├── README.md
│   │   ├── sql/
│   │   ├── python/
│   │   ├── docs/
│   │   └── output/
│   └── ...
├── datasets/
└── plantillas/
```

---

## 7. Seguridad y privacidad

### Nunca subas

- Contraseñas.
- Tokens.
- Claves SSH.
- Archivos `.env`.
- Datos de clientes.
- Bases de datos con información personal.
- Documentos internos.

### Si subiste un secreto

1. Rota la credencial inmediatamente.
2. Elimina el archivo del historial (git filter-repo, BFG).
3. Fuerza el push con coordinación.
4. Documenta el incidente.

### Datos sintéticos

Si usas datos simulados, dilo claramente en el README y en el informe. No los presentes como datos reales.

---

## 8. Colaboración

### Reglas

- Una rama por cambio.
- PR pequeño.
- Revisión obligatoria.
- Convención de commits.
- No mergear sin pruebas.
- Resolver conversaciones.
- Documentar decisiones.

### Roles

- Autor: propone.
- Revisor: evalúa.
- Maintainer: integra.

---

## 9. GitHub Actions (introducción)

Automatiza tareas:

```yaml
name: verificar

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
      - run: pip install -r requirements.txt
      - run: python scripts/verificar_repositorio.py
```

Útil para validar enlaces, ejecutar tests o generar reportes. No es obligatorio para el primer empleo, pero demuestra madurez.

---

## 10. Checklist de repositorio

- [ ] Nombre claro.
- [ ] Descripción en GitHub.
- [ ] README completo.
- [ ] `.gitignore`.
- [ ] Licencia.
- [ ] Estructura ordenada.
- [ ] Código reproducible.
- [ ] Datos identificados.
- [ ] Sin secretos.
- [ ] Historial legible.
- [ ] Issues/PR si colaboras.
- [ ] Contacto o LinkedIn.

---

## 11. Errores frecuentes

- README genérico.
- Proyectos sin conclusión.
- Código que no corre.
- Datos inventados presentados como reales.
- Repositorios con archivos temporales.
- Commits "final", "final2", "ahora sí".
- Sin licencia.
- Sin instrucciones.
- Copiar proyectos de otros.
- No responder a issues.

---

## 12. Ejercicio

1. Publica un proyecto con README completo.
2. Agrega `.gitignore`.
3. Crea un issue y resuélvelo en una rama.
4. Abre un PR y descríbelo.
5. Agrega una licencia.
6. Pide a alguien que intente ejecutar tu proyecto siguiendo el README.
7. Corrige lo que falte.
8. Actualiza tu perfil de GitHub.

---

## 13. Referencias

- GitHub Docs. <https://docs.github.com/>
- GitHub Skills. <https://skills.github.com/>
- Choose a License. <https://choosealicense.com/>
- GitHub Pages. <https://docs.github.com/en/pages>
- git-filter-repo. <https://github.com/newren/git-filter-repo>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [01-git-fundamentos.md](01-git-fundamentos.md) · **Siguiente módulo:** [17-cloud-analytics](../17-cloud-analytics/README.md)
