# Fundamentos de Git

> Git no es difícil por los comandos, sino por el modelo mental. Una vez que entiendes commits, ramas y remotos, los comandos son secundarios.

---

## 1. Instalación y configuración

### Windows

1. Descarga Git desde <https://git-scm.com/downloads>.
2. Instala con las opciones por defecto.
3. Abre Git Bash o PowerShell.
4. Verifica:

```bash
git --version
```

### Configuración inicial

```bash
git config --global user.name "Tu Nombre"
git config --global user.email "tu@email.com"
git config --global init.defaultBranch main
git config --global core.autocrlf true   # Windows
git config --list
```

### SSH en GitHub

```bash
ssh-keygen -t ed25519 -C "tu@email.com"
cat ~/.ssh/id_ed25519.pub
```

Copia la clave pública en GitHub → Settings → SSH and GPG keys. Prueba:

```bash
ssh -T git@github.com
```

---

## 2. Crear un repositorio

```bash
mkdir mi-proyecto
cd mi-proyecto
git init
```

### Estado

```bash
git status
git log --oneline
git diff
```

### Primer commit

```bash
git add README.md
git commit -m "agrega README inicial"
```

### Agregar todo

```bash
git add .
git status
git commit -m "agrega estructura del proyecto"
```

Revisa `git diff --staged` antes de confirmar.

---

## 3. Commits

### Anatomía

```bash
git commit -m "agrega consulta de margen por canal"
```

### Buenos mensajes

| Mal | Bien |
|---|---|
| "cambios" | "corrige cálculo de ticket promedio" |
| "update" | "agrega dashboard de ventas por mes" |
| "final" | "documenta limitaciones del dataset" |

### Convención

```text
tipo: descripción breve

cuerpo opcional
```

Tipos: `feat`, `fix`, `docs`, `refactor`, `test`, `chore`.

### Commits atómicos

Un commit, un cambio lógico. Si mezclas limpieza, nueva feature y documentación, el historial se vuelve difícil de revisar.

---

## 4. Ramas

```bash
git branch
git branch feature/rfm
git switch feature/rfm
# o
git switch -c feature/rfm
```

### Merge

```bash
git switch main
git merge feature/rfm
```

### Eliminar rama

```bash
git branch -d feature/rfm
```

### Rebase (con cuidado)

```bash
git switch feature/rfm
git rebase main
```

Rebase reescribe la historia. No lo uses en ramas compartidas sin coordinación.

---

## 5. Conflictos

### Cuándo ocurren

Dos ramas modifican la misma línea.

### Resolución

```bash
git switch main
git merge feature/rfm
# CONFLICT in archivo.md
```

1. Abre el archivo.
2. Verás:

```text
<<<<<<< HEAD
contenido de main
=======
contenido de la rama
>>>>>>> feature/rfm
```

3. Elige o combina.
4. Elimina los marcadores.
5. Prueba.
6. Confirma:

```bash
git add archivo.md
git commit -m "resuelve conflicto en README"
```

### Prevención

- Ramas cortas.
- Pull frecuente.
- Cambios pequeños.
- Comunicación.

---

## 6. Deshacer

### Antes del commit

```bash
git restore archivo.md          # descarta cambios
git restore --staged archivo.md # saca del staging
```

### Después del commit, antes de push

```bash
git commit --amend -m "mejor mensaje"
git reset --soft HEAD~1   # deshace commit, conserva cambios
git reset --hard HEAD~1   # cuidado: descarta cambios
```

### Después de push

No reescribas la historia compartida. Usa un nuevo commit que corrija.

### Revert

```bash
git revert <hash>
```

Crea un commit que deshace otro. Es seguro en ramas compartidas.

---

## 7. .gitignore

```gitignore
# Entornos
.venv/
venv/
__pycache__/
*.pyc

# Secretos
.env
*.key
*.pem
credentials.json

# Datos generados
output/
*.log

# Notebooks
.ipynb_checkpoints/

# Sistema
.DS_Store
Thumbs.db

# Power BI temporales
~$*.pbix
```

### Verificar

```bash
git check-ignore -v archivo
git status --ignored
```

Si ya subiste un secreto, no basta con borrarlo en un commit: queda en la historia. Rota la credencial y limpia el historial con herramientas especializadas.

---

## 8. Remotos

```bash
git remote add origin git@github.com:usuario/repositorio.git
git remote -v
git push -u origin main
```

### Traer cambios

```bash
git pull origin main
```

`pull` = `fetch` + `merge`.

### Fetch sin merge

```bash
git fetch origin
git log origin/main --oneline
```

---

## 9. Clonar

```bash
git clone git@github.com:usuario/repositorio.git
cd repositorio
```

### Fork

Copia un repositorio a tu cuenta para proponer cambios. Se usa en contribuciones open source.

---

## 10. Tags y versiones

```bash
git tag -a v1.0 -m "primera versión del análisis"
git push origin v1.0
```

Útil para marcar entregables.

---

## 11. Flujo de trabajo recomendado

```text
1. Actualiza main: git pull
2. Crea rama: git switch -c feature/nombre
3. Trabaja y commitea
4. Prueba
5. Push: git push -u origin feature/nombre
6. Abre pull request
7. Revisa y mergea
8. Borra la rama
```

---

## 12. Errores frecuentes

- No configurar nombre/correo.
- Commitear todo sin revisar.
- Subir `.env`.
- Trabajar en `main`.
- Hacer `push --force` en ramas compartidas.
- Resolver conflictos borrando el trabajo del otro.
- No usar `.gitignore`.
- Commits con mensajes vacíos.
- Ignorar `git status`.
- No hacer pull antes de push.

---

## 13. Ejercicio

1. Configura Git y SSH.
2. Crea un repositorio local con README.
3. Haz tres commits atómicos.
4. Crea una rama, modifica un archivo y mergea.
5. Provoca un conflicto y resuélvelo.
6. Agrega `.gitignore`.
7. Publica en GitHub.
8. Revisa el historial con `git log --graph --oneline`.

---

## 14. Referencias

- Git. *Documentation*. <https://git-scm.com/doc>
- Pro Git Book. <https://git-scm.com/book/es/v2>
- GitHub Docs. *Get started*. <https://docs.github.com/en/get-started>
- Oh Shit, Git!?! <https://ohshitgit.com/>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [02-github-colaboracion-portafolio.md](02-github-colaboracion-portafolio.md)
