# 01 — Fundamentos, modelos de servicio y regiones

## Introducción

“La nube” no es un lugar único ni un servidor mágico: es un modelo de entrega de recursos de TI. Antes de crear una máquina virtual o firmar un contrato, el soporte técnico debe entender qué administra el proveedor, qué sigue administrando la empresa, dónde están los datos y qué ocurre cuando falla un componente. Esta lección establece ese marco conceptual con ejemplos aplicados a Andes Soluciones S.A.C.

## Objetivos de la lección

Al terminar, el estudiante podrá:

1. Explicar las cinco características esenciales del cloud computing.
2. Clasificar servicios en IaaS, PaaS y SaaS y asignar responsabilidades.
3. Comparar nube pública, privada e híbrida.
4. Describir región, zona de disponibilidad, borde y latencia.
5. Diferenciar virtualización tradicional de elasticidad cloud.
6. Identificar tipos de almacenamiento y redes virtuales.
7. Explicar identidad, RBAC y responsabilidad compartida.
8. Interpretar un SLA y estimar disponibilidad e impacto.
9. Evaluar un caso de migración con criterios técnicos y de negocio.

## 1. Definición de cloud computing

El NIST define cloud computing como un modelo que permite acceso de red ubicuo, conveniente y bajo demanda a un conjunto compartido de recursos configurables (redes, servidores, almacenamiento, aplicaciones y servicios) que se aprovisionan y liberan rápidamente con mínimo esfuerzo de gestión o interacción con el proveedor.

Sus cinco características esenciales son:

| Característica | Significado | Ejemplo |
|---|---|---|
| **Autoservicio bajo demanda** | El cliente aprovisiona recursos sin intervención manual del proveedor | Crear una VM desde el portal o CLI en minutos |
| **Acceso amplio por red** | Los servicios se usan por red mediante mecanismos estándar | HTTPS, SSH, RDP, APIs |
| **Agrupación de recursos** | Recursos compartidos entre clientes con aislamiento lógico | Hipervisores y almacenamiento multiusuario |
| **Elasticidad rápida** | Escalar hacia arriba o abajo según demanda | Agregar VM en horas pico y eliminarlas después |
| **Servicio medido** | Consumo medido y facturado | Pago por hora de VM y GB almacenados |

No toda aplicación alojada en Internet es “cloud”. Un servidor dedicado contratado por mes, sin autoservicio ni elasticidad, es hosting tradicional. La diferencia está en el modelo operativo y comercial.

## 2. IaaS, PaaS y SaaS

### IaaS (Infrastructure as a Service)

El proveedor entrega cómputo, almacenamiento y red. El cliente administra el sistema operativo, parches, middleware, aplicaciones, datos e identidades. Da máxima flexibilidad y control, pero también máxima carga operativa.

Ejemplos: Azure Virtual Machines, Amazon EC2, Google Compute Engine, discos y redes virtuales.

### PaaS (Platform as a Service)

El proveedor administra el sistema operativo, runtime, escalado y parte de la base de datos. El cliente se concentra en la aplicación, sus datos y su configuración. Reduce carga operativa, pero limita el control sobre la plataforma.

Ejemplos: Azure App Service, Azure SQL Database, AWS Elastic Beanstalk, Amazon RDS, Google App Engine, Cloud SQL.

### SaaS (Software as a Service)

El proveedor entrega la aplicación completa. El cliente administra usuarios, licencias, configuraciones y sus datos según el contrato. Es el modelo de Microsoft 365, Salesforce, Google Workspace o Dropbox.

| Aspecto | IaaS | PaaS | SaaS |
|---|---|---|---|
| Sistema operativo | Cliente | Proveedor | Proveedor |
| Runtime | Cliente | Proveedor | Proveedor |
| Aplicación | Cliente | Cliente | Proveedor |
| Datos | Cliente | Cliente | Cliente (con corresponsabilidad) |
| Identidades | Cliente | Cliente | Cliente |
| Parches de plataforma | Cliente | Proveedor | Proveedor |
| Control | Alto | Medio | Bajo |
| Esfuerzo operativo | Alto | Medio | Bajo |
| Caso típico | Servidor legacy, control total | API, web, base administrada | Correo, CRM, colaboración |

**Ejemplo en Andes:** la aplicación contable instalada en una VM de Azure es IaaS; si se migra a una base de datos administrada, la base es PaaS; Microsoft 365 es SaaS. Una misma solución puede combinar los tres modelos.

## 3. Modelos de despliegue

| Modelo | Descripción | Ventajas | Desventajas | Caso |
|---|---|---|---|---|
| **Pública** | Recursos sobre infraestructura del proveedor | Elasticidad, costo inicial bajo, alcance global | Dependencia del proveedor, egreso de datos, residencia | Microsoft 365, web pública |
| **Privada** | Infraestructura dedicada a una organización | Control, cumplimiento, personalización | Costo, especialización, escala limitada | Data center propio virtualizado |
| **Híbrida** | Integra nube pública y privada | Flexibilidad, continuidad, datos sensibles locales | Complejidad de red e identidad | AD local + Azure |
| **Comunitaria** | Compartida por organizaciones con requisitos comunes | Costos compartidos, cumplimiento sectorial | Gobernanza compleja | Sector público o salud |
| **Multi-cloud** | Varios proveedores públicos | Evita dependencia única, elige mejor servicio | Complejidad, costos de integración | Gran empresa con AWS y Azure |

Andes es un caso híbrido: mantiene Active Directory y archivos locales, usa Microsoft 365 para correo y evalúa Azure para la aplicación contable. El éxito depende de integrar identidad, red, monitoreo y respaldo, no solo de contratar servicios.

```mermaid
flowchart LR
  subgraph Privada[Infraestructura local]
    AD[AD DS]
    FS[Archivos]
    ERP[ERP local]
  end
  subgraph Publica[Nube pública]
    M365[Microsoft 365]
    AZ[Azure VM / Storage]
    MON[Monitoreo]
  end
  AD <-->|Identidad híbrida| M365
  AD <-->|VPN / ExpressRoute| AZ
  FS -->|Backup| AZ
  ERP --> MON
```

## 4. Regiones, zonas y borde

### Región

Una **región** es un área geográfica donde el proveedor opera uno o más centros de datos y ofrece un conjunto de servicios. La elección afecta:

- **Latencia:** distancia física y calidad de red hacia los usuarios.
- **Residencia de datos:** leyes y contratos que exigen que los datos permanezcan en un país.
- **Disponibilidad de servicios:** no todos los servicios existen en todas las regiones.
- **Costo:** el precio varía por región y por disponibilidad de energía.
- **Continuidad:** distancia respecto de la sede y de otras regiones.

Azure tiene regiones en América, Europa, Asia y otras; AWS agrupa sus regiones por geografía; Google Cloud también organiza regiones y zonas. La lista cambia con el tiempo, por lo que se consulta la documentación vigente antes de diseñar.

### Zona de disponibilidad

Una **zona de disponibilidad (AZ)** es un dominio de fallo aislado dentro de una región: centros de datos separados con energía, refrigeración y red independientes, conectados por enlaces de baja latencia. Desplegar réplicas en varias zonas protege ante el fallo de un centro de datos.

| Concepto | Alcance | Protege ante |
|---|---|---|
| **Zona** | Centro de datos aislado | Falla de energía, refrigeración o red de un edificio |
| **Región** | Conjunto de zonas | Falla localizada; no ante un desastre regional |
| **Región par** | Región asociada a otra | Desastre amplio, replicación geográfica |
| **Borde (edge)** | Punto de presencia cercano al usuario | Latencia y distribución de contenido |

No todos los servicios soportan zonas. Una VM puede ser “zonal” (fijada a una zona), “de disponibilidad por conjunto” (availability set, distribuida en un centro de datos) o “regional” (servicio administrado con redundancia interna). El soporte debe leer el SLA de cada servicio, no asumir que “cloud” significa alta disponibilidad automática.

### SLA y disponibilidad

Un **SLA (Service Level Agreement)** compromete un nivel de servicio y define créditos si no se cumple. No es una garantía absoluta ni reemplaza el diseño del cliente.

| Disponibilidad | Tiempo de inactividad anual aproximado |
|---|---|
| 99 % | 3 días 15 h 36 min |
| 99.9 % | 8 h 45 min |
| 99.95 % | 4 h 22 min |
| 99.99 % | 52 min 35 s |
| 99.999 % | 5 min 15 s |

Un SLA de 99.9 % de una VM no cubre una mala configuración, un borrado accidental ni una aplicación caída. La disponibilidad real se compone de la infraestructura, la aplicación, la red y los procesos de soporte. Para calcularla se multiplican las dependencias: si dos servicios con 99.9 % son estrictamente secuenciales, la disponibilidad combinada ronda 99.8 %.

## 5. Virtualización en la nube

La virtualización permite ejecutar varios sistemas operativos sobre un hipervisor. En cloud se agregan automatización, APIs, imágenes, plantillas y facturación por consumo.

| Concepto | Significado |
|---|---|
| **Imagen** | Plantilla de disco y configuración para crear VM |
| **Instancia** | VM en ejecución |
| **Tipo/tamaño** | Combinación de vCPU, RAM, disco y red |
| **Disco efímero** | Almacenamiento local que se pierde al detener/eliminar la VM |
| **Disco persistente** | Volumen independiente que sobrevive a la VM |
| **Escalado vertical** | Cambiar el tamaño de la VM |
| **Escalado horizontal** | Agregar o quitar instancias |
| **Autoescalado** | Reglas que ajustan instancias según métricas |
| **Serverless** | Ejecutar código sin administrar servidores |

Una VM cloud no es inmortal: puede ser detenida, migrada o eliminada. Los datos importantes deben estar en discos persistentes, bases administradas o almacenamiento de objetos con respaldo.

## 6. Almacenamiento cloud

| Tipo | Unidad | Ejemplos | Uso |
|---|---|---|---|
| **Objeto** | Objeto con clave y metadatos | Azure Blob, Amazon S3, Cloud Storage | Archivos, backups, imágenes, sitios estáticos |
| **Bloque** | Volumen conectado a una VM | Azure Disk, Amazon EBS, Persistent Disk | Sistema operativo, bases de datos |
| **Archivo** | Recurso compartido por red | Azure Files, Amazon EFS, Filestore | Carpetas compartidas entre VM |
| **Archivo/colas/tablas** | Servicios administrados | Azure Queue, SQS, Pub/Sub | Mensajería y desacoplamiento |

Los almacenes de objetos suelen ofrecer capas de acceso (hot, cool, archive), versionado, replicación y bloqueo de objetos. Elegir mal la capa o no configurar ciclo de vida puede multiplicar el costo.

## 7. Redes virtuales

Una **red virtual** (VNet en Azure, VPC en AWS, VPC en GCP) es un espacio IP aislado donde se conectan los recursos. Incluye:

- **Subredes:** segmentos con rangos IP y reglas propias.
- **Tablas de rutas:** deciden por dónde sale el tráfico.
- **Grupos de seguridad:** filtran tráfico de entrada y salida.
- **Puertas de enlace:** conectan con la sede (VPN o enlace dedicado).
- **Peering:** conecta redes virtuales entre sí.
- **Balanceadores:** distribuyen tráfico entre instancias.
- **DNS privado:** resuelve nombres internos.

```mermaid
flowchart TB
  subgraph VNet[VNet 10.20.0.0/16]
    subgraph S1[Subred app 10.20.1.0/24]
      VM1[VM-App01]
    end
    subgraph S2[Subred data 10.20.2.0/24]
      DB[(Base de datos)]
    end
    NSG[NSG: solo 443 desde usuarios]
  end
  GW[VPN Gateway] --> VNet
  OnPrem[Sede 192.168.10.0/24] --> GW
  Users[Usuarios] --> NSG
  NSG --> VM1
  VM1 --> DB
```

Regla de oro: la subred no es un firewall por sí sola; el filtrado se hace con grupos de seguridad, firewalls y rutas. Abrir un puerto “para probar” y olvidarlo es una de las causas más comunes de exposición.

## 8. Identidad, permisos y responsabilidad compartida

La identidad es el nuevo perímetro. En cloud se usan directorios y políticas:

- **Microsoft Entra ID:** identidades, grupos, MFA, acceso condicional y aplicaciones.
- **AWS IAM:** usuarios, roles, políticas y federation.
- **Google Cloud IAM:** roles y políticas sobre recursos.

Principios:

1. **Mínimo privilegio:** asignar solo los permisos necesarios.
2. **Roles, no usuarios individuales:** facilitar auditoría y rotación.
3. **MFA:** obligatoria para administradores y recomendada para todos.
4. **Cuentas de servicio:** con permisos acotados y secretos rotados.
5. **Revisión periódica:** retirar accesos que ya no se usan.
6. **Separación de funciones:** quien crea recursos no debería aprobar su propio gasto.

### Responsabilidad compartida

| Capa | On-premises | IaaS | PaaS | SaaS |
|---|---|---|---|---|
| Datos y accesos | Cliente | Cliente | Cliente | Cliente |
| Aplicación | Cliente | Cliente | Cliente | Proveedor |
| Runtime | Cliente | Cliente | Proveedor | Proveedor |
| Sistema operativo | Cliente | Cliente | Proveedor | Proveedor |
| Virtualización | Cliente | Proveedor | Proveedor | Proveedor |
| Red física | Cliente | Proveedor | Proveedor | Proveedor |
| Instalaciones | Cliente | Proveedor | Proveedor | Proveedor |

El proveedor nunca asume la responsabilidad de quién tiene acceso a los datos del cliente ni de cómo se configura una política. “Seguro por defecto” no significa “seguro sin configuración”.

## 9. Costos: CapEx, OpEx y modelos de pago

La nube convierte inversión de capital (CapEx) en gasto operativo (OpEx). Los modelos habituales son:

| Modelo | Descripción | Ahorro | Riesgo |
|---|---|---|---|
| **Pago por uso** | Se factura el consumo | Flexibilidad | Gasto impredecible |
| **Reservado/comprometido** | Compromiso de 1–3 años | Alto | Pagar recursos no usados |
| **Savings plan** | Compromiso de gasto por periodo | Medio-alto | Menos específico que reserva |
| **Spot/preemptible** | Capacidad sobrante con descuento | Muy alto | Interrupción |
| **Capa gratuita** | Límites gratuitos por servicio | Limitado | Cargos al exceder |

Costos que suelen olvidarse: egreso de datos (egress), discos de VM apagada, IPs públicas, snapshots, almacenamiento de logs, licencias, soporte y backup. El costo total de propiedad incluye personas, capacitación, seguridad y tiempo de migración.

## 10. Caso de decisión: aplicación contable de Andes

**Situación:** la aplicación corre en `SRV-APP01`, Windows Server 2016, base SQL Server, 4 vCPU y 16 GB de RAM. El proveedor exige Windows Server y SQL Server; la empresa quiere reducir el riesgo de la sede y permitir acceso remoto.

**Análisis:**

| Criterio | Evaluación |
|---|---|
| Modelo | IaaS (VM con Windows Server y SQL) o PaaS si el proveedor lo certifica |
| Región | Este de EE. UU. o una región cercana con latencia < 60 ms; validar residencia |
| Disponibilidad | Dos VM en zonas distintas o backup/restore si el RTO lo permite |
| Red | VNet con subred de aplicación y base; VPN site-to-site o acceso por punto de presencia |
| Identidad | Entra ID con MFA; base con autenticación integrada si es compatible |
| Datos | Cifrado en reposo; backup con retención; prueba de restauración |
| Costo | Estimación mensual + soporte + egreso + licencias |
| Salida | Evitar dependencia extrema; documentar exportación de datos |

**Decisión razonable:** IaaS en una región cercana, con dos zonas si el RTO es menor a 4 horas, backup inmutable y VPN. Reevaluar PaaS cuando el proveedor de la aplicación lo certifique.

## 11. Diagnóstico conceptual

| Pregunta | Qué revisar |
|---|---|
| ¿El servicio está caído o solo mi acceso? | Estado del proveedor, monitoreo, alcance de usuarios |
| ¿Es un problema de red o de aplicación? | `Test-NetConnection`, NSG, logs de aplicación |
| ¿Es un problema de identidad? | Cuenta, licencia, MFA, roles, sincronización |
| ¿Es un problema de capacidad? | Métricas de CPU, memoria, disco, IOPS, conexiones |
| ¿Es un problema de costo? | Facturación, tags, recursos huérfanos, tamaño |
| ¿Es un problema de datos? | Backup, versión, integridad, retención |

## 12. Buenas prácticas

1. Diseñar antes de crear: nombres, regiones, redes, etiquetas y presupuesto.
2. Empezar pequeño y medir; no sobredimensionar por intuición.
3. Automatizar con CLI o IaC para reproducir entornos.
4. Etiquetar todo recurso con dueño, ambiente y centro de costo.
5. Definir RPO/RTO antes de elegir la estrategia de disponibilidad.
6. Documentar las dependencias entre servicios.
7. Revisar el gasto semanalmente durante los primeros meses.
8. Probar la restauración y la salida del proveedor.
9. Capacitar al equipo en el modelo de responsabilidad compartida.
10. No usar la cuenta de administrador global para operar.

## 13. Errores que debe evitar un profesional

- Creer que la nube es automáticamente más barata.
- Asumir que el proveedor hace backup de todo.
- Elegir región por precio sin evaluar latencia y residencia.
- Diseñar alta disponibilidad sin presupuesto ni RTO definido.
- Abrir puertos de administración a Internet.
- Usar una sola cuenta para todo y sin MFA.
- No etiquetar ni documentar recursos.
- Ignorar el egreso de datos y los discos huérfanos.
- Migrar una aplicación sin inventariar dependencias.
- Firmar un SLA sin entender los créditos y exclusiones.

## 14. Ejemplo práctico guiado: comparar dos opciones

Andes necesita una API interna para 200 usuarios. Opción A: VM IaaS con Ubuntu, Nginx y PostgreSQL. Opción B: App Service (PaaS) con Azure SQL.

| Criterio | Opción A (IaaS) | Opción B (PaaS) |
|---|---|---|
| Administración | Parches, SO, runtime | Solo aplicación y datos |
| Escalado | Manual o scripts | Reglas administradas |
| Costo inicial | Medio | Bajo/medio |
| Control | Alto | Limitado |
| Disponibilidad | Responsabilidad del diseño | Incluida por el servicio |
| Bloqueo | Bajo | Medio |
| Esfuerzo de soporte | Alto | Bajo |

**Recomendación:** si el equipo no tiene experiencia en parches y el RTO es estándar, PaaS reduce riesgo operativo. Si la aplicación requiere control del sistema o software no soportado, IaaS es la opción. La decisión se documenta con costo a 3 años, no solo con el precio mensual.

## 15. Preguntas de repaso

1. ¿Cuáles son las cinco características esenciales del cloud según NIST?
2. ¿Qué administra el cliente en IaaS que no administra en PaaS?
3. ¿Qué diferencia hay entre nube privada e híbrida?
4. ¿Para qué sirve una zona de disponibilidad?
5. ¿Qué factores se consideran al elegir una región?
6. ¿Qué significa un SLA de 99.9 % en tiempo anual?
7. ¿Por qué el egreso de datos puede aumentar la factura?
8. ¿Qué es la responsabilidad compartida?
9. ¿Cuándo conviene una VM y cuándo un servicio PaaS?
10. ¿Qué riesgos tiene una arquitectura multi-cloud?

## Referencias

- [NIST SP 800-145 — The NIST Definition of Cloud Computing](https://csrc.nist.gov/pubs/sp/800/145/final) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Azure regions and availability zones](https://learn.microsoft.com/en-us/azure/reliability/availability-zones-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Shared responsibility model](https://learn.microsoft.com/en-us/azure/security/fundamentals/shared-responsibility) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Azure SLA](https://www.microsoft.com/licensing/docs/view/Service-Level-Agreements-SLA-for-Online-Services) — Documentación oficial. Consultado: 2026-12-11.
- [AWS — Global infrastructure](https://aws.amazon.com/about-aws/global-infrastructure/) — Documentación oficial. Consultado: 2026-12-11.
- [AWS — Shared responsibility model](https://aws.amazon.com/compliance/shared-responsibility-model/) — Documentación oficial. Consultado: 2026-12-11.
- [Google Cloud — Regions and zones](https://cloud.google.com/compute/docs/regions-zones) — Documentación oficial. Consultado: 2026-12-11.
- [Google Cloud — Shared responsibility](https://cloud.google.com/architecture/framework/security/shared-responsibility-shared-fate) — Documentación oficial. Consultado: 2026-12-11.
