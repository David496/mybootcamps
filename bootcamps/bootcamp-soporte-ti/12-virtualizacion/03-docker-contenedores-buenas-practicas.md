# Lección 03 — Docker, contenedores y buenas prácticas

## Introducción

Un contenedor empaqueta una aplicación y sus dependencias para ejecutarse de forma reproducible. A diferencia de una máquina virtual, no incluye un sistema operativo completo ni un kernel propio: comparte el kernel del host y se aísla con namespaces y cgroups.

Docker es la herramienta más extendida para construir y ejecutar contenedores. En Andes Soluciones S.A.C. se usa para publicar la intranet, ejecutar una base de datos de desarrollo y distribuir una aplicación interna sin instalar dependencias en cada servidor.

## Objetivos

Al terminar la lección, el estudiante podrá:

- Explicar qué es un contenedor y cómo se diferencia de una VM.
- Describir imágenes, capas, registros, volúmenes y redes Docker.
- Instalar Docker Engine en Ubuntu Server 24.04.
- Ejecutar, inspeccionar, detener y eliminar contenedores.
- Construir una imagen con Dockerfile y publicar un puerto.
- Persistir datos con volúmenes y configurar una red de aplicación.
- Definir una aplicación multicontenedor con Docker Compose.
- Aplicar controles de seguridad y resolver problemas básicos.

## 1. Contenedores y máquinas virtuales

### Cómo funciona un contenedor

Un contenedor es un proceso (o grupo de procesos) aislado mediante:

- **Namespaces:** aíslan PID, red, montajes, hostname, IPC, usuarios y cgroups.
- **cgroups:** limitan CPU, memoria, procesos y E/S.
- **Capabilities:** reducen los privilegios del proceso.
- **Sistema de archivos por capas:** la imagen es de solo lectura y el contenedor agrega una capa escribible.

El contenedor comparte el kernel del host. Por eso no puede ejecutar un kernel distinto ni arrancar servicios de sistema como un host completo; en su lugar, ejecuta un proceso principal.

### VM vs contenedor

| Característica | VM | Contenedor |
|---|---|---|
| Kernel | Propio kernel invitado | Comparte kernel del host |
| Arranque | Decenas de segundos | Segundos o menos |
| Tamaño | GB | MB a cientos de MB |
| Aislamiento | Fuerte, hypervisor | A nivel de proceso, depende de configuración |
| Densidad | Decenas por host | Cientos por host |
| Sistema operativo | Completo | Solo librerías y aplicación |
| Persistencia | Disco virtual | Volumen o bind mount |
| Uso típico | Servidores, AD, sistemas legacy | Microservicios, web, CI/CD, herramientas |

Una VM es adecuada para un controlador de dominio o una aplicación que requiere un kernel específico. Un contenedor es adecuado para un servicio sin estado, una API o una tarea de integración continua. La elección depende del aislamiento, la persistencia y el equipo que lo opera.

```mermaid
flowchart TB
  subgraph VM["Máquina virtual"]
    APP1["Aplicación"] --> LIB1["Librerías"] --> OS1["Sistema operativo invitado"] --> VK["Kernel invitado"]
    VK --> HYP["Hipervisor"] --> HW1["Hardware"]
  end
  subgraph CT["Contenedores"]
    APP2["Aplicación A"] --> LIB2["Librerías"]
    APP3["Aplicación B"] --> LIB3["Librerías"]
    LIB2 --> ENGINE["Docker Engine"]
    LIB3 --> ENGINE
    ENGINE --> OS2["Kernel del host"] --> HW2["Hardware"]
  end
```

## 2. Arquitectura de Docker

| Componente | Función |
|---|---|
| Cliente `docker` | Envía comandos a la API |
| Daemon `dockerd` | Construye imágenes y administra contenedores |
| containerd | Gestiona el ciclo de vida de contenedores |
| runc | Crea y ejecuta el contenedor según OCI |
| Registro | Almacena imágenes; Docker Hub o registro privado |
| Imagen | Plantilla inmutable de capas |
| Contenedor | Instancia en ejecución de una imagen |
| Volumen | Almacenamiento persistente administrado por Docker |
| Red | Bridge, host, none, overlay o macvlan |

El flujo típico es: `docker build` crea una imagen; `docker push` la publica en un registro; `docker pull` la descarga; `docker run` crea un contenedor.

## 3. Instalación en Ubuntu Server 24.04

```bash
sudo apt update
sudo apt install -y ca-certificates curl gnupg
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | \
  sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo $VERSION_CODENAME) stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
sudo docker run hello-world
```

Para usar Docker sin `sudo`:

```bash
sudo usermod -aG docker $USER
newgrp docker
docker version
docker info
```

Pertenecer al grupo `docker` equivale a privilegios de root sobre el host. En producción, evaluar Docker rootless o una política de acceso estricta.

### Docker Desktop

Docker Desktop para Windows/macOS usa WSL2 o una VM ligera. Su licencia es gratuita para uso personal, educativo y empresas pequeñas dentro de los límites publicados; fuera de esos límites requiere suscripción. Verificar las condiciones vigentes antes de instalarlo en una organización. Docker Engine, en Linux, es software libre con licencia Apache 2.0.

## 4. Imágenes y contenedores

```bash
docker pull nginx:1.27-alpine
docker images
docker run -d --name web -p 8080:80 nginx:1.27-alpine
docker ps
docker logs -f web
docker exec -it web sh
docker stop web
docker rm web
docker rmi nginx:1.27-alpine
```

Lectura de `docker ps`:

- **CONTAINER ID:** identificador corto.
- **IMAGE:** imagen de origen.
- **COMMAND:** proceso principal.
- **STATUS:** `Up` con tiempo o `Exited`.
- **PORTS:** mapeo `host:contenedor`.
- **NAMES:** nombre asignado.

Buenas prácticas:

- Usar nombres explícitos y etiquetas de versión, no `latest`.
- Publicar solo los puertos necesarios.
- Revisar logs antes de reiniciar.
- No ejecutar procesos interactivos en producción sin necesidad.
- Eliminar contenedores detenidos y recursos huérfanos con cuidado.

### Ciclo de vida

```mermaid
flowchart LR
  A["docker pull"] --> B["docker run"]
  B --> C["Up"]
  C -->|stop| D["Exited"]
  D -->|start| C
  C -->|rm| E["Eliminado"]
  D -->|rm| E
```

`docker run` crea un contenedor nuevo; `docker start` reanuda uno existente. Los datos escritos en la capa del contenedor se pierden al eliminarlo, salvo que estén en un volumen.

## 5. Puertos, volúmenes y redes

### Puertos

```bash
docker run -d --name web -p 127.0.0.1:8080:80 nginx:1.27-alpine
```

El formato es `IP_HOST:PUERTO_HOST:PUERTO_CONTENEDOR`. Publicar en `127.0.0.1` limita el acceso al host; publicar en `0.0.0.0` expone el servicio a la red. Abrir un puerto no configura el firewall del host.

### Volúmenes

```bash
docker volume create datos-web
docker volume ls
docker run -d --name web -p 8080:80 \
  -v datos-web:/usr/share/nginx/html nginx:1.27-alpine
docker inspect -f '{{ .Mounts }}' web
```

- **Volumen nombrado:** Docker lo administra; recomendado para bases de datos.
- **Bind mount:** monta una ruta del host; útil para desarrollo, riesgoso en producción.
- **tmpfs:** memoria; se pierde al detener el contenedor.

Un volumen no es un respaldo. Se debe respaldar con `docker run --rm -v volumen:/datos -v $(pwd):/backup alpine tar czf /backup/datos.tar.gz /datos` o con la herramienta del motor de base de datos.

### Redes

```bash
docker network create red-app
docker network ls
docker network inspect red-app
docker run -d --name db --network red-app --env-file .env postgres:16-alpine
docker run -d --name api --network red-app -p 8080:8080 miapi:1.0
```

En una red definida por el usuario, los contenedores se resuelven por nombre. La red `bridge` por defecto no ofrece resolución DNS automática entre contenedores; por eso se crea una red propia.

| Red | Uso |
|---|---|
| bridge | Aislamiento local; la más común |
| host | Sin aislamiento de red; el contenedor usa la pila del host |
| none | Sin red |
| overlay | Varios hosts Docker Swarm |
| macvlan | IP y MAC propias en la LAN |

## 6. Dockerfile

Un Dockerfile describe cómo construir una imagen. Cada instrucción crea una capa; el orden importa para aprovechar la caché.

```dockerfile
FROM nginxinc/nginx-unprivileged:1.27-alpine
LABEL org.opencontainers.image.title="intranet-andes"
LABEL org.opencontainers.image.version="1.0"
COPY sitio/ /usr/share/nginx/html/
EXPOSE 8080
```

Construir y ejecutar:

```bash
docker build -t intranet-andes:1.0 .
docker run -d --name intranet -p 8080:8080 intranet-andes:1.0
curl -I http://127.0.0.1:8080/
docker logs intranet
```

La imagen `nginx-unprivileged` escucha en 8080 y ejecuta como usuario no root. Es una base más segura que `nginx` para un sitio estático.

### Ejemplo con Python

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
RUN useradd --create-home app && chown -R app:app /app
USER app
EXPOSE 8000
CMD ["python", "app.py"]
```

Buenas prácticas:

- Usar imágenes base oficiales y versionadas.
- Ejecutar como usuario no root.
- Copiar primero dependencias y luego el código para aprovechar la caché.
- Usar `.dockerignore` para excluir `.git`, secretos y archivos temporales.
- No instalar herramientas de compilación en la imagen final; usar multi-stage.
- No incluir contraseñas ni claves en `ENV` ni en capas.
- Etiquetar con versión y, si es crítico, con digest.

## 7. Docker Compose

Compose define varios servicios en un archivo `compose.yaml`. Es útil para desarrollo y para aplicaciones pequeñas.

```yaml
services:
  web:
    build: .
    image: intranet-andes:1.0
    ports:
      - "8080:8080"
    restart: unless-stopped
    networks:
      - frontend
      - backend
  db:
    image: postgres:16-alpine
    environment:
      POSTGRES_DB: andes
      POSTGRES_USER: andes
      POSTGRES_PASSWORD_FILE: /run/secrets/db_password
    secrets:
      - db_password
    volumes:
      - db_data:/var/lib/postgresql/data
    networks:
      - backend
volumes:
  db_data:
secrets:
  db_password:
    file: ./secrets/db_password.txt
networks:
  frontend:
  backend:
```

Comandos:

```bash
docker compose up -d --build
docker compose ps
docker compose logs -f web
docker compose exec web sh
docker compose down
docker compose down -v
```

`down` elimina contenedores y redes; conserva volúmenes. `down -v` elimina también los volúmenes y sus datos. Confirmar antes de ejecutarlo.

El archivo `secrets/db_password.txt` no debe versionarse. Agregar `secrets/` y `.env` a `.gitignore`. Para producción, usar un gestor de secretos externo o Docker Swarm secrets.

## 8. Administración y diagnóstico

```bash
docker ps -a
docker stats
docker inspect web
docker logs --tail 100 web
docker exec -it web sh
docker top web
docker port web
docker diff web
docker system df
```

| Síntoma | Comando | Causa probable |
|---|---|---|
| Contenedor reinicia | `docker logs`, `docker inspect` | Aplicación falla, límite de memoria |
| Puerto ocupado | `ss -tulpn`, `docker ps` | Otro proceso usa el puerto |
| No resuelve otro servicio | `docker network inspect` | Contenedores en redes distintas |
| Permiso denegado en volumen | `docker exec id`, `ls -ln` | UID/GID del proceso |
| Disco lleno | `docker system df` | Imágenes y capas huérfanas |
| Docker no responde | `systemctl status docker` | Servicio detenido o permisos |
| Cambios no persisten | `docker inspect -f '{{ .Mounts }}'` | Falta volumen |
| Build lento | `docker build --progress=plain` | Caché invalidada o contexto grande |

Limpieza controlada:

```bash
docker system df
docker image prune
docker container prune
docker volume prune
docker system prune -a
```

`docker system prune -a --volumes` elimina imágenes, contenedores, redes y volúmenes no usados. Es destructivo; no ejecutarlo en producción sin revisar qué se eliminará.

## 9. Seguridad

- Ejecutar como usuario no root dentro de la imagen.
- Usar `--read-only` y `--tmpfs /tmp` cuando la aplicación lo permita.
- Eliminar capacidades: `--cap-drop=ALL` y agregar solo las necesarias.
- Evitar `--privileged` y montar `/var/run/docker.sock` dentro de contenedores.
- Aplicar `--security-opt no-new-privileges`.
- Limitar recursos: `--memory`, `--cpus`, `--pids-limit`.
- Publicar puertos en `127.0.0.1` cuando el acceso sea local.
- Usar secretos, no variables de entorno visibles en `docker inspect`.
- Escanear imágenes y reconstruir ante vulnerabilidades.
- Fijar versiones y digests; actualizar la base periódicamente.
- Separar redes de frontend y backend.
- Revisar logs y configurar alertas de reinicios.

Ejemplo de ejecución endurecida:

```bash
docker run -d --name web \
  --read-only --tmpfs /tmp \
  --cap-drop=ALL \
  --security-opt no-new-privileges \
  --memory 256m --cpus 0.5 --pids-limit 100 \
  -p 127.0.0.1:8080:8080 \
  intranet-andes:1.0
```

No todas las aplicaciones funcionan con `--read-only`; probar en laboratorio antes de producción.

## 10. Caso empresarial: intranet de Andes

**Situación:** Andes necesita publicar una intranet estática y una base PostgreSQL para una aplicación interna de inventario.

**Diseño:**

1. La imagen `intranet-andes:1.0` se construye desde un Dockerfile y se publica en un registro privado.
2. El servicio `web` se conecta a las redes `frontend` y `backend`.
3. PostgreSQL se conecta solo a `backend` y usa un volumen `db_data`.
4. El puerto web se publica en el host; la base no se publica.
5. La contraseña se entrega con secreto, no en `compose.yaml`.
6. Se configuran límites de memoria y reinicio `unless-stopped`.
7. Se prueba `curl`, `docker compose logs` y una consulta a la base.
8. Se documenta el respaldo del volumen y la actualización de imágenes.

**Resultado:** la aplicación se despliega con un comando y se puede reconstruir en otro host. La base persiste y no queda expuesta a la red.

## 11. Buenas prácticas

- Usar una etiqueta de versión y un digest para producción.
- Mantener las imágenes pequeñas y sin herramientas innecesarias.
- No ejecutar como root ni con privilegios.
- Usar volúmenes para datos y respaldarlos.
- Definir healthchecks y límites de recursos.
- Centralizar logs y monitorear reinicios.
- Separar entornos con archivos Compose y redes distintas.
- Documentar puertos, volúmenes y variables.
- Revisar licencias de Docker Desktop y de las imágenes base.
- Probar la restauración de un volumen, no solo el respaldo.

## 12. Errores que debe evitar un profesional

- Usar `latest` y no saber qué versión se desplegó.
- Ejecutar `docker run --privileged` para resolver un permiso.
- Montar el socket de Docker en un contenedor sin necesidad.
- Publicar la base de datos en `0.0.0.0`.
- Guardar contraseñas en el Dockerfile o en Git.
- Usar `docker compose down -v` sin entender que borra datos.
- Ignorar que la capa del contenedor es efímera.
- Construir imágenes de 2 GB con compiladores y archivos temporales.
- No fijar UID/GID y romper permisos de volúmenes.
- Confundir un contenedor con una VM y esperar un kernel propio.

## 13. Preguntas de repaso

1. ¿Qué comparte un contenedor con el host?
2. ¿Qué diferencia hay entre imagen y contenedor?
3. ¿Qué hace un volumen y cómo se diferencia de un bind mount?
4. ¿Para qué sirve una red definida por el usuario?
5. ¿Qué instrucción de Dockerfile copia el código?
6. ¿Cómo se ejecuta Compose en segundo plano?
7. ¿Qué significa `docker compose down -v`?
8. ¿Qué controles reducen privilegios de un contenedor?
9. ¿Por qué no se debe publicar PostgreSQL en `0.0.0.0`?
10. ¿Qué comando muestra uso de CPU y memoria de contenedores?

## 14. Referencias

- [Docker — Documentation](https://docs.docker.com/) — Documentación oficial. Consultado: 2026-12-11.
- [Docker — Install Docker Engine on Ubuntu](https://docs.docker.com/engine/install/ubuntu/) — Documentación oficial. Consultado: 2026-12-11.
- [Docker — CLI reference](https://docs.docker.com/reference/cli/docker/) — Documentación oficial. Consultado: 2026-12-11.
- [Docker — Dockerfile reference](https://docs.docker.com/reference/dockerfile/) — Documentación oficial. Consultado: 2026-12-11.
- [Docker — Compose](https://docs.docker.com/compose/) — Documentación oficial. Consultado: 2026-12-11.
- [Docker — Engine security](https://docs.docker.com/engine/security/) — Documentación oficial. Consultado: 2026-12-11.
- [Docker — Pricing FAQ](https://www.docker.com/pricing/faq/) — Documentación oficial. Consultado: 2026-12-11.
- [NIST SP 800-190 — Application Container Security Guide](https://csrc.nist.gov/pubs/sp/800/190/final) — Documento oficial. Consultado: 2026-12-11.
- [CIS — Docker Benchmark](https://www.cisecurity.org/benchmark/docker) — Documentación oficial. Consultado: 2026-12-11.

## 15. Navegación

- [Lección anterior: laboratorios y snapshots](02-laboratorios-redes-snapshots.md)
- [README del módulo](README.md)
- [Laboratorio del módulo](LABORATORIO.md)
- [Módulo 09 — Linux](../09-linux/)
