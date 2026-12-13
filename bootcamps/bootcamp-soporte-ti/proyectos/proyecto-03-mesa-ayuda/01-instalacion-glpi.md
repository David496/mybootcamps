# 01 — Instalación de GLPI

Este documento despliega GLPI para la mesa de ayuda de Andes Soluciones S.A.C. Se presentan dos rutas: **Docker Compose**, recomendada para el laboratorio por su rapidez y aislamiento, y **LAMP sobre Ubuntu Server 24.04**, útil cuando la empresa prefiere servicios nativos. Ambas terminan en el mismo punto: GLPI accesible por HTTPS, con base de datos persistente, tareas programadas y respaldo.

## 1. Requisitos

| Recurso | Mínimo | Recomendado |
|---|---|---|
| CPU | 2 vCPU | 4 vCPU |
| RAM | 4 GB | 8 GB |
| Disco | 40 GB | 100 GB SSD |
| Sistema | Ubuntu Server 24.04 LTS o Debian 12 | Ubuntu Server 24.04 LTS |
| Red | IP fija o reserva DHCP | IP fija y nombre DNS `glpi.andes.local` |
| Software | Docker Engine 24+ y Compose v2, o LAMP | Docker Compose v2 |
| Puerto | 80/443 | 443 con TLS |

La versión de referencia es **GLPI 10.0 LTS**. Antes de instalar, confirmar en la documentación oficial la versión estable vigente y los requisitos exactos de PHP y MariaDB. GLPI 11 puede requerir versiones distintas; no se debe mezclar la guía de una versión con binarios de otra.

## 2. Arquitectura del despliegue

```mermaid
flowchart TB
  USER["Navegador<br/>usuario / técnico"] -->|"HTTPS 443"| PROXY["Proxy inverso<br/>Nginx o Caddy"]
  PROXY -->|"HTTP 80"| APP["Contenedor GLPI<br/>Apache + PHP"]
  APP -->|"3306 red interna"| DB[("Contenedor MariaDB")]
  APP --> VOL1[("Volumen files")]
  APP --> VOL2[("Volumen config")]
  APP --> VOL3[("Volumen marketplace")]
  CRON["Cron cada minuto"] --> APP
  AGENT["GLPI Agent"] -->|"HTTPS"| PROXY
```

En Docker, GLPI y MariaDB comparten una red interna. Solo GLPI se publica; la base de datos no expone su puerto al host. Los volúmenes conservan archivos, configuración y plugins aunque se recree el contenedor.

## 3. Preparación del servidor

```bash
# Actualizar el sistema
sudo apt update && sudo apt upgrade -y

# Instalar utilidades
sudo apt install -y ca-certificates curl gnupg git unzip

# Zona horaria
sudo timedatectl set-timezone America/Lima
timedatectl

# Nombre del servidor
sudo hostnamectl set-hostname srv-glpi01

# IP y DNS (ejemplo con Netplan; ajustar al entorno)
ip -brief address
resolvectl status
```

El servidor debe resolver `glpi.andes.local` y los nombres del dominio. Si se integrará con Active Directory, verificar conectividad LDAP:

```bash
nc -zv srv-dc01.andes.local 389
nc -zv srv-dc01.andes.local 636
```

## 4. Instalación con Docker Compose

### 4.1 Instalar Docker Engine y Compose

```bash
# Repositorio oficial de Docker para Ubuntu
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
docker version
docker compose version
```

Si el usuario administrador no es `root`, se agrega al grupo `docker` y se vuelve a iniciar sesión. Pertenecer al grupo `docker` equivale a privilegios de root; se limita a cuentas de administración.

### 4.2 Crear el directorio del proyecto

```bash
sudo mkdir -p /opt/glpi
cd /opt/glpi
sudo chown "$USER":"$USER" /opt/glpi
```

### 4.3 Variables de entorno

Crear `/opt/glpi/.env` con contraseñas robustas. No se versiona este archivo.

```bash
cat > /opt/glpi/.env <<'EOF'
DB_ROOT_PASSWORD=CAMBIAR_ROOT_SEGURO
DB_NAME=glpi
DB_USER=glpi
DB_PASSWORD=CAMBIAR_USUARIO_SEGURO
GLPI_HTTP_PORT=8080
TZ=America/Lima
EOF

chmod 600 /opt/glpi/.env
```

Generar valores aleatorios:

```bash
openssl rand -base64 24
openssl rand -base64 24
```

Sustituir los marcadores por los valores generados. No se reutilizan contraseñas del dominio ni del host.

### 4.4 `docker-compose.yml`

```yaml
services:
  db:
    image: mariadb:10.11
    container_name: glpi-db
    restart: unless-stopped
    environment:
      MARIADB_ROOT_PASSWORD: ${DB_ROOT_PASSWORD}
      MARIADB_DATABASE: ${DB_NAME}
      MARIADB_USER: ${DB_USER}
      MARIADB_PASSWORD: ${DB_PASSWORD}
      TZ: ${TZ}
    volumes:
      - db_data:/var/lib/mysql
    networks:
      - glpi-net
    healthcheck:
      test: ["CMD", "healthcheck.sh", "--connect", "--innodb_initialized"]
      interval: 10s
      timeout: 5s
      retries: 10

  glpi:
    image: glpi/glpi:10.0
    container_name: glpi-app
    restart: unless-stopped
    depends_on:
      db:
        condition: service_healthy
    ports:
      - "${GLPI_HTTP_PORT}:80"
    environment:
      TZ: ${TZ}
    volumes:
      - glpi_files:/var/www/html/files
      - glpi_config:/var/www/html/config
      - glpi_marketplace:/var/www/html/marketplace
    networks:
      - glpi-net

volumes:
  db_data:
  glpi_files:
  glpi_config:
  glpi_marketplace:

networks:
  glpi-net:
    driver: bridge
```

Si la etiqueta `10.0` no está disponible en el registro, consultar las etiquetas publicadas y fijar una versión concreta. No se usa `latest` en producción porque impide reproducir el entorno.

### 4.5 Levantar los servicios

```bash
cd /opt/glpi
docker compose pull
docker compose up -d
docker compose ps
docker compose logs -f glpi
```

Esperar a que MariaDB aparezca como `healthy` y GLPI como `running`. La primera vez, GLPI muestra el asistente de instalación.

### 4.6 Asistente web

1. Abrir `http://IP-DEL-SERVIDOR:8080`.
2. Seleccionar idioma **Español** y aceptar la licencia.
3. Elegir **Instalar**.
4. Completar la conexión a la base:
   - Servidor: `db`
   - Usuario: `glpi`
   - Contraseña: la definida en `.env`
   - Base de datos: `glpi`
5. Seleccionar la base e iniciar la instalación.
6. Al finalizar, la aplicación muestra los usuarios de demostración.

Credenciales iniciales de GLPI:

| Usuario | Perfil | Contraseña inicial |
|---|---|---|
| `glpi` | Superadministrador | `glpi` |
| `tech` | Técnico | `tech` |
| `normal` | Usuario | `normal` |

**Cambiar todas las contraseñas inmediatamente.** Eliminar o deshabilitar las cuentas que no se usen.

### 4.7 Eliminar el instalador y programar cron

```bash
# Eliminar el directorio de instalación dentro del contenedor
docker compose exec glpi rm -rf /var/www/html/install

# Verificar que ya no sea accesible
curl -I http://localhost:8080/install/install.php
```

GLPI necesita ejecutar tareas programadas cada minuto. En el host:

```bash
sudo crontab -e
```

Agregar:

```cron
* * * * * docker exec glpi-app php /var/www/html/front/cron.php >> /var/log/glpi-cron.log 2>&1
```

Verificar:

```bash
sudo tail -n 20 /var/log/glpi-cron.log
docker compose exec glpi php /var/www/html/front/cron.php
```

## 5. Instalación alternativa LAMP

### 5.1 Paquetes

```bash
sudo apt update
sudo apt install -y apache2 mariadb-server \
  php php-cli php-mysql php-mbstring php-curl php-gd php-xml \
  php-intl php-zip php-bz2 php-ldap php-apcu libapache2-mod-php unzip

sudo systemctl enable --now apache2 mariadb
php -v
apache2 -v
```

### 5.2 Base de datos

```bash
sudo mariadb-secure-installation
```

Responder las preguntas: contraseña de root, eliminar usuarios anónimos, prohibir login remoto de root, eliminar base de prueba y recargar privilegios.

```bash
sudo mariadb
```

```sql
CREATE DATABASE glpi CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'glpi'@'localhost' IDENTIFIED BY 'CAMBIAR_PASSWORD_SEGURO';
GRANT ALL PRIVILEGES ON glpi.* TO 'glpi'@'localhost';
FLUSH PRIVILEGES;
EXIT;
```

### 5.3 Descargar y ubicar GLPI

Descargar el archivo `.tgz` de la versión estable desde la página oficial de releases de GLPI. No se usa un enlace de terceros.

```bash
# Suponiendo que el archivo descargado es /tmp/glpi.tgz
sudo tar -xzf /tmp/glpi.tgz -C /var/www/
sudo mv /var/www/glpi /var/www/glpi-app
sudo chown -R www-data:www-data /var/www/glpi-app
sudo find /var/www/glpi-app -type d -exec chmod 755 {} \;
sudo find /var/www/glpi-app -type f -exec chmod 644 {} \;
sudo chmod -R 775 /var/www/glpi-app/files /var/www/glpi-app/config /var/www/glpi-app/marketplace
```

### 5.4 VirtualHost de Apache

```bash
sudo a2enmod rewrite headers ssl
sudo tee /etc/apache2/sites-available/glpi.conf > /dev/null <<'EOF'
<VirtualHost *:80>
    ServerName glpi.andes.local
    DocumentRoot /var/www/glpi-app/public

    <Directory /var/www/glpi-app/public>
        Require all granted
        AllowOverride All
        RewriteEngine On
        RewriteCond %{REQUEST_FILENAME} !-f
        RewriteRule ^ index.php [QSA,L]
    </Directory>

    ErrorLog ${APACHE_LOG_DIR}/glpi-error.log
    CustomLog ${APACHE_LOG_DIR}/glpi-access.log combined
</VirtualHost>
EOF

sudo a2ensite glpi.conf
sudo a2dissite 000-default.conf
sudo apache2ctl configtest
sudo systemctl reload apache2
```

### 5.5 PHP

Editar el `php.ini` de Apache (la ruta depende de la versión de PHP instalada):

```ini
memory_limit = 256M
upload_max_filesize = 20M
post_max_size = 20M
max_execution_time = 120
date.timezone = America/Lima
```

```bash
sudo systemctl restart apache2
```

### 5.6 Asistente y cron

Abrir `http://glpi.andes.local/`, completar el asistente con:

- Servidor: `localhost`
- Usuario: `glpi`
- Contraseña: la creada en MariaDB
- Base de datos: `glpi`

Al finalizar:

```bash
sudo rm -rf /var/www/glpi-app/install
sudo crontab -u www-data -e
```

```cron
* * * * * php /var/www/glpi-app/front/cron.php >> /var/log/glpi-cron.log 2>&1
```

## 6. HTTPS

En producción no se publica GLPI por HTTP. Opciones:

| Escenario | Solución |
|---|---|
| Dominio interno con CA corporativa | Certificado emitido por AD CS |
| Servidor con nombre público | Let's Encrypt con Certbot |
| Laboratorio sin DNS público | Certificado autofirmado y confianza explícita |

Ejemplo con Nginx como proxy inverso:

```nginx
server {
    listen 443 ssl;
    server_name glpi.andes.local;

    ssl_certificate     /etc/ssl/certs/glpi.crt;
    ssl_certificate_key /etc/ssl/private/glpi.key;

    location / {
        proxy_pass http://127.0.0.1:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

Si se usa proxy inverso, configurar en GLPI la URL base y la confianza en el proxy para que los enlaces y las direcciones IP de los clientes sean correctos.

## 7. Configuración inicial

| Ajuste | Ruta en GLPI | Valor |
|---|---|---|
| Entidad | Administración > Entidades | Andes Soluciones S.A.C. |
| Idioma | Configuración > General | Español |
| Zona horaria | Configuración > General | America/Lima |
| Correo | Configuración > Notificaciones | SMTP corporativo |
| URL base | Configuración > General | `https://glpi.andes.local` |
| Perfiles | Administración > Perfiles | Uno por rol |
| Registro de tickets | Configuración > Asistencia | Canales habilitados |

### 7.1 Correo saliente

```text
Servidor SMTP: smtp.andes.local
Puerto: 587
Cifrado: STARTTLS
Autenticación: usuario de servicio
Remitente: mesaayuda@andes.local
```

Usar una cuenta de servicio con permisos mínimos para enviar correo. Probar con **Configuración > Notificaciones > Probar envío**. Si falla, revisar firewall, certificado y credenciales.

### 7.2 Autenticación LDAP

1. Ir a **Configuración > Autenticación > LDAP**.
2. Crear un directorio:
   - Servidor: `srv-dc01.andes.local`
   - Puerto: `389` (o `636` con LDAPS)
   - Base DN: `DC=andes,DC=local`
   - DN de conexión: cuenta de servicio con permiso de lectura
   - Filtro: `(sAMAccountName=%login%)`
3. Probar la conexión.
4. Importar usuarios o habilitar la sincronización.
5. Asignar el perfil por defecto a los usuarios importados.

La cuenta de servicio LDAP solo necesita lectura. No se usa una cuenta de administrador del dominio.

## 8. Respaldo y restauración

### 8.1 Docker

```bash
# Base de datos
docker compose exec db sh -c 'exec mariadb-dump -u root -p"$MARIADB_ROOT_PASSWORD" glpi' \
  > /opt/glpi/backup-glpi-$(date +%F).sql

# Archivos y configuración
docker run --rm \
  -v glpi_glpi_files:/data/files:ro \
  -v glpi_glpi_config:/data/config:ro \
  -v /opt/glpi:/backup \
  alpine tar -czf /backup/glpi-files-$(date +%F).tar.gz -C /data .

# Verificar
ls -lh /opt/glpi/backup-*
```

El nombre de los volúmenes puede variar según el nombre del proyecto Compose. Verificar con `docker volume ls`.

### 8.2 LAMP

```bash
sudo mariadb-dump -u root -p glpi > /backup/glpi-$(date +%F).sql
sudo tar -czf /backup/glpi-files-$(date +%F).tar.gz /var/www/glpi-app/files /var/www/glpi-app/config
```

### 8.3 Restauración

1. Detener la aplicación.
2. Restaurar la base de datos.
3. Restaurar los volúmenes o directorios de archivos y configuración.
4. Iniciar la aplicación y validar el inicio de sesión.
5. Documentar fecha, versión y resultado.

**Advertencia:** restaurar una base antigua sobre una instalación actualizada puede corromper el esquema. La restauración se hace con la misma versión de GLPI del respaldo o se sigue el procedimiento oficial de actualización.

## 9. Actualizaciones

```bash
# Docker
cd /opt/glpi
docker compose pull
docker compose up -d
docker compose logs -f glpi
```

Antes de actualizar:

1. Leer las notas de la versión y los requisitos.
2. Respaldar base y archivos.
3. Probar en un entorno de laboratorio.
4. Ejecutar la actualización en una ventana de mantenimiento.
5. Validar el inicio de sesión, los tickets, los SLA y los reportes.

No se saltan versiones mayores sin revisar la ruta de actualización documentada.

## 10. Diagnóstico

| Problema | Comprobación | Solución |
|---|---|---|
| Error 500 al abrir | `docker compose logs glpi` | Permisos, extensiones PHP o memoria |
| "No se puede conectar a la base" | `docker compose logs db` | Credenciales, host `db`, salud del contenedor |
| Página en blanco | Logs de Apache/PHP | Habilitar errores en laboratorio y revisar |
| Instalador accesible | `curl -I /install/` | Eliminar el directorio `install` |
| Correo no sale | Prueba SMTP | Revisar puerto, TLS y credenciales |
| Cron no ejecuta | `crontab -l`, log | Corregir ruta y usuario |
| LDAP falla | Prueba de conexión | Revisar DN, filtro, puerto y certificado |
| Archivos no se guardan | Permisos del volumen | Ajustar propietario y modo |
| Lentitud | `docker stats` | Aumentar RAM, limpiar logs, revisar disco |
| Actualización falla | Logs y versión | Restaurar respaldo y revisar requisitos |

## 11. Checklist de instalación

- [ ] Servidor con IP fija, DNS y hora correcta.
- [ ] Docker y Compose instalados, o LAMP operativo.
- [ ] Base de datos creada con contraseña robusta.
- [ ] GLPI accesible por el puerto de servicio.
- [ ] Asistente de instalación completado.
- [ ] Contraseñas iniciales cambiadas.
- [ ] Directorio `install` eliminado.
- [ ] Cron configurado y verificado.
- [ ] HTTPS configurado.
- [ ] Correo saliente probado.
- [ ] LDAP/AD probado si aplica.
- [ ] Respaldo ejecutado y restauración documentada.
- [ ] Alertas y logs revisados.

## 12. Referencias

- [Documentación de GLPI](https://glpi-project.org/documentation/) — GLPI Project. Consultado: 2026-12-11.
- [Guía de instalación](https://glpi-install.readthedocs.io/en/latest/) — GLPI Install. Consultado: 2026-12-11.
- [GLPI con Docker](https://help.glpi-project.org/procedures/running_glpi_on_docker) — GLPI Install. Consultado: 2026-12-11.
- [Releases de GLPI](https://github.com/glpi-project/glpi/releases) — GitHub. Consultado: 2026-12-11.
- [Docker Compose](https://docs.docker.com/compose/) — Docker Docs. Consultado: 2026-12-11.
- [MariaDB Documentation](https://mariadb.org/documentation/) — MariaDB Foundation. Consultado: 2026-12-11.
- [Apache HTTP Server](https://httpd.apache.org/docs/) — Apache Software Foundation. Consultado: 2026-12-11.
- [Ubuntu Server](https://ubuntu.com/server/docs) — Canonical. Consultado: 2026-12-11.

## 13. Documento siguiente

Continuar con [Operación, SLA y base de conocimiento](02-operacion-sla-base-conocimiento.md).
