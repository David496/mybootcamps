# Módulo 16 — Git, GitHub y flujos profesionales

> Un portafolio sin historial parece una carpeta. Un repositorio con commits claros, README y buenas prácticas demuestra que sabes trabajar como parte de un equipo.

---

## 1. Introducción

Git registra la historia de un proyecto. GitHub publica, colabora y muestra evidencia. Para un analista, no es una herramienta "de programadores": es la forma de versionar consultas SQL, scripts, documentación, notebooks y modelos.

Este módulo enseña lo esencial para trabajar solo y en equipo: commits, ramas, pull requests, resolución de conflictos, `.gitignore` y publicación de portafolio. No pretende convertirte en ingeniero DevOps.

## 2. Objetivos de aprendizaje

1. Explicar qué es un repositorio y para qué sirve.
2. Configurar Git y SSH.
3. Crear commits claros y atómicos.
4. Usar ramas y merge.
5. Resolver conflictos simples.
6. Publicar en GitHub.
7. Escribir un README profesional.
8. Proteger datos y secretos con `.gitignore`.
9. Colaborar con pull requests.
10. Mantener un historial limpio.
11. Usar GitHub como portafolio.
12. Evitar errores que exponen información.

## 3. Importancia profesional

En una entrevista pueden pedirte:

- "¿Qué es un commit?"
- "¿Qué diferencia hay entre `merge` y `rebase`?"
- "¿Cómo resolviste un conflicto?"
- "¿Qué no debe subirse a GitHub?"
- "¿Cómo organizas un proyecto?"
- "Muéstrame tu repositorio."

Un GitHub ordenado vale más que diez certificados sin evidencia.

## 4. Conocimientos previos

- Módulo 08: Python y estructura de proyectos.
- Módulo 11: pipelines.

## 5. Mapa del módulo

| Archivo | Contenido |
|---|---|
| [01-git-fundamentos.md](01-git-fundamentos.md) | Repositorio, commits, ramas, merge, conflictos |
| [02-github-colaboracion-portafolio.md](02-github-colaboracion-portafolio.md) | Remotos, PR, README, portafolio, seguridad |

## 6. Desarrollo conceptual

### 6.1 Git vs GitHub

- **Git:** sistema de control de versiones local.
- **GitHub:** plataforma de alojamiento y colaboración.
- Alternativas: GitLab, Bitbucket, Azure Repos.

### 6.2 Modelo mental

```text
Working directory → Staging area → Repository local → Remoto
```

- `git add` mueve al staging.
- `git commit` guarda en el repositorio local.
- `git push` publica al remoto.
- `git pull` trae cambios.

### 6.3 Commits

Un commit debe:

- Tener un mensaje claro.
- Representar un cambio lógico.
- No mezclar refactor con funcionalidad.
- No incluir secretos.

### 6.4 Ramas

Permiten trabajar sin afectar la rama principal.

- `main`: estable.
- `feature/...`: nueva funcionalidad.
- `fix/...`: corrección.

### 6.5 Pull request

Propone cambios, permite revisión y discusión. En equipos, es el mecanismo para integrar.

### 6.6 Conflictos

Ocurren cuando dos cambios tocan la misma línea. Se resuelven manualmente, se prueba y se confirma.

## 7. Funcionamiento interno

Git guarda snapshots mediante objetos:

- **Blob:** contenido de archivo.
- **Tree:** directorio.
- **Commit:** snapshot con metadatos y padre.
- **Ref:** puntero a un commit.

Las ramas son punteros móviles. Por eso crear una rama es barato.

## 8. Herramientas

- Git.
- GitHub.
- VS Code (integración Git).
- GitHub Desktop (opcional).
- Git Bash.
- gh CLI.

## 9. Caso: portafolio de análisis

Un analista quiere publicar tres proyectos. Estructura:

```text
portafolio-data/
├── README.md
├── proyectos/
│   ├── 01-ventas/
│   ├── 02-clientes/
│   └── 03-finanzas/
├── datasets/
│   └── README.md
└── .gitignore
```

Cada proyecto tiene su README, código, SQL y conclusiones. Los datos sensibles no se suben; se documenta cómo obtenerlos o se usan datos sintéticos.

## 10. Procedimiento paso a paso

1. Configura nombre y correo.
2. Crea el repositorio.
3. Agrega `.gitignore`.
4. Haz el primer commit.
5. Crea el remoto en GitHub.
6. Publica.
7. Trabaja en ramas.
8. Abre pull requests.
9. Documenta.
10. Mantén el historial.

## 11. Buenas prácticas

- Commits pequeños y frecuentes.
- Mensajes en imperativo: "agrega análisis de margen".
- README en cada proyecto.
- `.gitignore` desde el inicio.
- No subir datos personales.
- No subir credenciales.
- Revisar `git diff` antes de commitear.
- Usar ramas para cambios grandes.
- Etiquetar versiones.
- Mantener el repositorio limpio.

## 12. Errores frecuentes

- Subir `.env` o contraseñas.
- Subir datasets con datos personales.
- Commits gigantes con mensajes vacíos.
- Trabajar siempre en `main`.
- No revisar conflictos.
- No documentar cómo ejecutar.
- Subir archivos generados o temporales.
- Reescribir historia en ramas compartidas.
- Usar `git push --force` sin cuidado.
- No tener README.

## 13. Limitaciones

Git no reemplaza la documentación ni la calidad del análisis. Un repositorio bonito con conclusiones incorrectas sigue siendo malo. Además, GitHub no es infinito: revisa límites de tamaño y políticas de datos.

## 14. Documentación

Cada repositorio debe incluir:

- Qué contiene.
- Cómo ejecutarlo.
- Requisitos.
- Estructura.
- Datos y limitaciones.
- Autor.
- Licencia.

## 15. Glosario

**Git, GitHub, repositorio, commit, rama, merge, rebase, conflicto, remoto, push, pull, pull request, fork, clone, staging, .gitignore, tag, README, SSH, gh CLI.**

## 16. Referencias

- Git. *Documentation*. <https://git-scm.com/doc>
- GitHub Docs. <https://docs.github.com/>
- GitHub Skills. <https://skills.github.com/>
- Pro Git Book. <https://git-scm.com/book/es/v2>

**Consultado:** 2026-12-12.

---

**Siguiente:** [01-git-fundamentos.md](01-git-fundamentos.md) · **Volver:** [README](../README.md)
