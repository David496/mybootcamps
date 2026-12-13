# MyBootcamps

Biblioteca web estática para publicar **bootcamps generados con IA** en Markdown, con una experiencia de lectura cómoda en escritorio y en teléfonos. No necesita base de datos, servidor ni proceso de build complicado: el contenido son carpetas y archivos `.md`, y GitHub Pages se encarga de servirlo.

> **Contenido incluido:** Bootcamp Profesional de Soporte de TI, Asistencia de Sistemas y Administración de Infraestructura. Puedes reemplazarlo por tus propias carpetas cuando quieras.

## Características

- **Navegación por hash** (`#/`, `#/b/<slug>`, `#/b/<slug>/<ruta>.md`), ideal para GitHub Pages sin configurar redirecciones.
- **Árbol lateral** con carpetas, lecciones y progreso guardado en `localStorage`.
- **Búsqueda global** sobre títulos, carpetas, encabezados y contenido de todas las lecciones.
- **Lectura mejorada:** tablas responsivas, listas de tareas, bloques de código con resaltado y botón de copiado, alertas tipo GitHub, diagramas Mermaid ampliables con zoom, índice de la página y visor de imágenes.
- **Progreso por lección**, botón «Continuar donde lo dejaste» y porcentaje por bootcamp.
- **Modo claro y oscuro**, tipografía cuidada y diseño adaptable a móviles.
- **Generador propio sin dependencias**: crea `manifest.json` y `search-index.json` a partir de las carpetas.
- **Despliegue automático** con GitHub Actions.

## Inicio rápido

Requisitos: **Node.js 20 o superior**.

```bash
npm run dev
```

Abre `http://127.0.0.1:4173`. Mientras el servidor está en marcha, cualquier cambio en `bootcamps/` o en `site.json` regenera el índice automáticamente.

Para generar los índices manualmente:

```bash
npm run build
```

No hay dependencias externas de npm que instalar.

## Publicar en GitHub Pages

1. Crea un repositorio en GitHub (puede ser público o privado con Pages habilitado).
2. Sube este proyecto a la rama `main`:

   ```bash
   git init -b main
   git add .
   git commit -m "Publicar MyBootcamps"
   git remote add origin https://github.com/TU-USUARIO/TU-REPO.git
   git push -u origin main
   ```

3. En el repositorio, entra en **Settings → Pages** y elige **Source: GitHub Actions**.
4. El workflow **Publicar en GitHub Pages** se ejecutará en cada push a `main`. Cuando termine, la URL aparecerá en la pestaña **Actions** y en **Settings → Pages**.

La ruta base se detecta con `document.baseURI`, así que funciona tanto en `https://usuario.github.io/` como en `https://usuario.github.io/nombre-repo/` sin cambiar nada.

> Si tu repositorio se llama `TU-USUARIO.github.io`, el sitio se publica en la raíz. En cualquier otro caso se publica bajo `/<nombre-repo>/` y la aplicación lo resuelve sola.

## Estructura del proyecto

```text
.
├── bootcamps/                  # Contenido: una carpeta por bootcamp
│   └── mi-bootcamp/
│       ├── README.md           # Presentación (opcional pero recomendada)
│       ├── bootcamp.json       # Título, icono, color, tags y orden
│       ├── 01-introduccion/
│       │   ├── 01-primer-tema.md
│       │   └── 02-segundo-tema.md
│       ├── 02-practica/
│       │   └── 01-ejercicio.md
│       └── assets/             # Imágenes y archivos del bootcamp
├── scripts/
│   ├── build-manifest.mjs      # Genera manifest.json y search-index.json
│   └── serve.mjs               # Servidor local con recarga de índices
├── assets/
│   ├── app.js                  # Lógica de la aplicación
│   ├── app.css                 # Estilos y temas
│   └── favicon.svg
├── index.html                  # Shell de la SPA
├── site.json                   # Configuración global del sitio
├── manifest.json               # Generado (no editar a mano)
└── search-index.json           # Generado (no editar a mano)
```

## Crear un bootcamp

Crea una carpeta dentro de `bootcamps/`. El nombre de la carpeta se convierte en el slug de la URL (por ejemplo, `mi-bootcamp` → `#/b/mi-bootcamp`).

### `bootcamp.json`

```json
{
  "title": "Mi bootcamp",
  "description": "Una descripción breve de lo que aprenderás.",
  "icon": "🚀",
  "color": "#8b5cf6",
  "tags": ["Frontend", "JavaScript"],
  "order": 1
}
```

| Campo | Uso |
| --- | --- |
| `title` | Nombre visible. Si falta, se usa el H1 del `README.md` o el nombre de la carpeta. |
| `description` | Texto de la tarjeta y meta descripción. |
| `icon` | Emoji o texto corto que aparece en la tarjeta y el árbol. |
| `color` | Color de acento en formato hexadecimal. |
| `tags` | Lista de etiquetas; la primera se muestra en la tarjeta. |
| `order` | Orden de los bootcamps en el inicio y el menú. |
| `slug` | Opcional. Fuerza el slug de la URL. |

También puedes declarar estos campos en el frontmatter del `README.md`; `bootcamp.json` tiene prioridad.

### Presentación: `README.md`

El `README.md` de la carpeta se muestra como página de presentación del bootcamp, no como una lección del árbol. Es el lugar ideal para objetivos, requisitos, tabla de contenidos y una guía de uso.

### Lecciones Markdown

Cada archivo `.md` dentro de subcarpetas es una lección. Los nombres empiezan con un número para ordenar (`01-...`, `02-...`), igual que las carpetas.

Frontmatter opcional:

```markdown
---
title: "Mi primera lección"
order: 1
---

# Mi primera lección

Contenido de la lección…
```

| Campo | Uso |
| --- | --- |
| `title` | Título en el árbol y la cabecera. Si falta, se usa el primer H1. |
| `order` | Orden dentro de su carpeta. |
| `draft` | `true` para excluir la lección de la web y de la búsqueda. |

El primer H1 se elimina al renderizar porque el título ya se muestra en la cabecera de la lección.

### Reglas de organización

- Se incluyen archivos `.md` y `.markdown`.
- Las carpetas y archivos que empiezan por `.` o `_` se ignoran.
- Un `README.md` en la raíz del bootcamp se trata como presentación; en subcarpetas se trata como una lección más.
- Las imágenes y enlaces relativos se resuelven respecto al archivo Markdown. Por ejemplo, `../assets/diagrama.svg` desde `01-intro/leccion.md`.
- Los enlaces relativos a otras lecciones `.md` se convierten en navegación interna de la SPA.
- Los enlaces externos se abren en una pestaña nueva.

## Markdown compatible

El renderizado usa **marked** con GFM y **DOMPurify** para sanear el HTML.

### Alertas tipo GitHub

```markdown
> [!NOTE]
> Información útil.

> [!TIP]
> Un consejo práctico.

> [!IMPORTANT]
> Algo que no deberías pasar por alto.

> [!WARNING]
> Un riesgo o error frecuente.

> [!CAUTION]
> Una advertencia especialmente delicada.
```

### Tablas y listas de tareas

```markdown
| Herramienta | Versión |
| --- | --- |
| Node.js | 20+ |

- [ ] Tarea pendiente
- [x] Tarea completada
```

### Bloques de código

````markdown
```js
const saludo = "Hola";
console.log(saludo);
```
````

Se resaltan con highlight.js y muestran un botón para copiar el código.

### Diagramas Mermaid

````markdown
```mermaid
flowchart LR
  A[Idea] --> B[Bootcamp]
  B --> C[Aprendizaje]
```
````

Mermaid se carga de forma diferida, solo cuando la página contiene un diagrama.

Haz clic en un diagrama o usa el botón **Ampliar** para abrirlo en el visor. Dentro del visor puedes:

- usar los botones **+** y **−** o la rueda del ratón para cambiar el zoom;
- pellizcar en una pantalla táctil y arrastrar para mover el diagrama;
- pulsar **Ajustar** para verlo completo;
- cambiar el zoom con las teclas `+`, `-` y `0`, y cerrar con `Esc`.

## Configuración del sitio

Edita `site.json`:

```json
{
  "title": "MyBootcamps",
  "tagline": "Mi biblioteca de aprendizaje",
  "description": "Bootcamps generados con IA, organizados para aprender a mi ritmo.",
  "author": "Tu nombre",
  "repo": "https://github.com/TU-USUARIO/TU-REPO"
}
```

- `title`: nombre en la barra superior y el pie.
- `tagline`: texto pequeño sobre el título del inicio.
- `description`: descripción global y meta etiqueta.
- `author`: reservado para metadatos.
- `repo`: si tiene una URL `http(s)`, aparecen los enlaces a GitHub en la barra y el pie. Si está vacío, se ocultan.

## Cómo funciona

1. `scripts/build-manifest.mjs` recorre `bootcamps/`, lee los frontmatter, calcula palabras y minutos de lectura, y genera:
   - `manifest.json`: estructura de navegación, metadatos y estadísticas.
   - `search-index.json`: texto plano por lección para la búsqueda.
2. `assets/app.js` carga el manifiesto y renderiza la vista según el hash de la URL.
3. El contenido Markdown se descarga bajo demanda desde `bootcamps/` y se renderiza en el navegador.
4. El progreso, el tema y el último punto de lectura se guardan en `localStorage` con claves que empiezan por `mb:`.

El workflow de GitHub Pages ejecuta el generador antes de empaquetar el sitio, por lo que `manifest.json` y `search-index.json` siempre reflejan el contenido de `main`.

## Comandos

| Comando | Descripción |
| --- | --- |
| `npm run dev` | Servidor local con recarga de índices. |
| `npm run build` | Regenera `manifest.json` y `search-index.json`. |
| `npm run serve` | Igual que `npm run dev` (alias). |

Para usar otro puerto:

```powershell
$env:PORT=4174; npm run dev
```

```bash
PORT=4174 npm run dev
```

## Solución de problemas

**No aparecen mis cambios.**
Ejecuta `npm run build` y recarga. Si usas `npm run dev`, espera un segundo: el servidor regenera el índice al detectar cambios. El sitio añade un sello `?v=` a `assets/app.css` y `assets/app.js` (basado en su fecha de modificación en local y en el commit al desplegar), así que los cambios de estilos y scripts no deberían quedarse en caché.

**Una lección nueva devuelve «No encontramos esa página».**
Comprueba que el archivo tenga extensión `.md` y que no esté dentro de una carpeta que empiece por `.` o `_`. Luego regenera el manifiesto.

**El Markdown se ve como texto o no se renderiza.**
marked, DOMPurify, highlight.js y Mermaid se cargan por CDN. Necesitas conexión a internet la primera vez (o en cada carga, según la caché del navegador). Si tu red bloquea `cdn.jsdelivr.net`, descarga esas librerías y cambia las rutas en `index.html` y `assets/app.js`.

**Un diagrama Mermaid muestra «No se pudo renderizar el diagrama».**
La sintaxis del bloque no es válida para la versión de Mermaid. Prueba el código en [mermaid.live](https://mermaid.live) y corrige la línea que indica el error. Por ejemplo, los diagramas de secuencia no admiten flechas bidireccionales como `<->>`: usa dos flechas separadas o una sola con una nota. El sitio muestra el código original del diagrama para que puedas localizar el problema.

**Los acentos o emojis se ven mal en la terminal.**
Es un problema de la consola de Windows, no de los archivos: el contenido se guarda en UTF-8. El navegador lo mostrará correctamente.

**El puerto 4173 está ocupado.**
Arranca con otro puerto usando la variable `PORT` (ver arriba).

**GitHub Pages muestra 404 después de publicar.**
Revisa que **Settings → Pages → Source** sea **GitHub Actions** y que el workflow haya terminado en verde. El archivo `.nojekyll` ya está incluido para evitar el procesamiento de Jekyll.

## Contenido incluido

El bootcamp incluido es material de formación en español y sirve como plantilla para crear los tuyos. Puedes reemplazarlo o eliminarlo sin afectar al resto del sitio.

---

Hecho para aprender a tu ritmo.
