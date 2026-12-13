# Módulo 14 — Cloud computing

**Empresa de referencia:** Andes Soluciones S.A.C. — sede Lima, 80 usuarios, dos sedes, dominio `andes.local`, red `192.168.10.0/24` (principal) y `192.168.20.0/24` (secundaria).

## 1. Descripción del módulo

Este módulo introduce la computación en nube desde la perspectiva del soporte técnico: modelos de servicio (IaaS, PaaS, SaaS), modelos de despliegue (pública, privada, híbrida), regiones y zonas de disponibilidad, máquinas virtuales, almacenamiento, redes virtuales, identidad, seguridad, costos y operación. Se usan Azure, AWS y Google Cloud como referencias prácticas, con comandos reales de sus CLI y advertencias claras de costo.

## 2. Introducción: por qué importa en el trabajo real

Andes Soluciones S.A.C. ya usa Microsoft 365 para correo y colaboración, pero mantiene el servidor de archivos y la aplicación contable en la sede. La gerencia quiere evaluar mover la aplicación a la nube, habilitar trabajo remoto seguro y reducir el riesgo de perder datos ante un incidente en la oficina. El soporte técnico recibe preguntas concretas: ¿dónde está el servidor?, ¿quién administra el sistema operativo?, ¿cuánto cuesta al mes?, ¿qué pasa si se cae una región?, ¿cómo se conecta la oficina con la nube?, ¿quién tiene acceso?

Responder sin fundamentos lleva a dos extremos: migrar todo sin analizar costos y dependencias, o rechazar la nube por miedo. Este módulo entrega el criterio para decidir, operar y explicar. La nube no elimina la responsabilidad de TI: la redistribuye. El proveedor protege la infraestructura física; el cliente sigue siendo responsable de identidades, datos, configuraciones, accesos y costos.

## 3. Objetivos de aprendizaje medibles

Al finalizar, el estudiante será capaz de:

1. Definir cloud computing y explicar sus cinco características esenciales.
2. Diferenciar IaaS, PaaS y SaaS con ejemplos y responsabilidades.
3. Comparar nube pública, privada e híbrida y elegir según el caso.
4. Explicar región, zona de disponibilidad, latencia y residencia de datos.
5. Crear y administrar grupos de recursos, VM, almacenamiento y redes en Azure con CLI.
6. Interpretar los componentes equivalentes en AWS y GCP.
7. Aplicar identidad, MFA, RBAC y mínimo privilegio en entornos cloud.
8. Estimar costos, configurar presupuestos y detectar deriva de gasto.
9. Diseñar una integración híbrida básica con identidad sincronizada y conectividad segura.
10. Diagnosticar incidencias comunes de VM, red, almacenamiento y sincronización de identidad.

## 4. Conocimientos previos necesarios

- Redes: IP, subredes, DNS, NAT, firewall y VPN (módulo 04).
- Windows Server y Active Directory: usuarios, grupos, GPO y DNS (módulos 06 y 07).
- Virtualización: VM, hipervisor, disco virtual y snapshot (módulo 12).
- Linux básico y línea de comandos (módulo 09).
- PowerShell o Bash para automatización (módulo 15).
- Fundamentos de seguridad: MFA, mínimo privilegio y cifrado (módulo 11).

## 5. Alcance y límites del módulo

**Incluye:** conceptos y modelos cloud; infraestructura global; creación de recursos en Azure; equivalencias AWS/GCP; identidad y acceso; redes virtuales; almacenamiento; monitoreo; costos; respaldos; integración híbrida; diagnóstico de incidencias.

**No incluye:** migraciones completas de centros de datos, diseño de landing zones empresariales, Kubernetes, desarrollo de aplicaciones cloud-native, contratos legales con proveedores ni arquitecturas multi-región avanzadas. Estos temas se derivan a especialistas y se mencionan como contexto.

## 6. Índice de lecciones

1. [Fundamentos, modelos de servicio y regiones](01-fundamentos-modelos-regiones.md)
2. [Azure: recursos, redes y máquinas virtuales](02-azure-recursos-redes.md)
3. [AWS, GCP y gestión de costos](03-aws-gcp-costos.md)
4. [Identidad, integración híbrida e incidencias](04-identidad-hibrido-incidencias.md)
5. [Laboratorio del módulo](LABORATORIO.md)

## 7. Mapa de contenidos

| Tema | Archivo | Resultado esperado |
|---|---|---|
| Definición y características de cloud | `01-fundamentos-modelos-regiones.md` | Explicar nube y responsabilidad compartida |
| IaaS, PaaS, SaaS | `01-fundamentos-modelos-regiones.md` | Clasificar servicios y responsabilidades |
| Pública, privada, híbrida | `01-fundamentos-modelos-regiones.md` | Elegir modelo de despliegue |
| Regiones y zonas | `01-fundamentos-modelos-regiones.md` | Diseñar disponibilidad y latencia |
| Jerarquía de Azure | `02-azure-recursos-redes.md` | Organizar suscripciones y recursos |
| VM, VNet, NSG, storage | `02-azure-recursos-redes.md` | Crear y validar recursos con CLI |
| AWS y GCP | `03-aws-gcp-costos.md` | Comparar servicios y comandos |
| Costos y presupuestos | `03-aws-gcp-costos.md` | Estimar, etiquetar y controlar gasto |
| Entra ID e híbrido | `04-identidad-hibrido-incidencias.md` | Sincronizar identidades y diagnosticar |
| Incidencias cloud | `04-identidad-hibrido-incidencias.md` | Aplicar runbooks de soporte |
| Caso integral | `LABORATORIO.md` | Crear, verificar y eliminar recursos |

## 8. Herramientas utilizadas y licenciamiento

| Herramienta | Uso | Licenciamiento / costo |
|---|---|---|
| Microsoft Azure | IaaS, PaaS, identidad, monitoreo | Cuenta gratuita con crédito limitado; consumo pago |
| Azure CLI | Administración por línea de comandos | Gratuita (MIT) |
| Microsoft Entra ID | Identidad y acceso | Incluido en suscripciones; planes premium pagos |
| AWS | IaaS, PaaS, almacenamiento | Free Tier limitado; consumo pago |
| AWS CLI | Administración por línea de comandos | Gratuita (Apache 2.0) |
| Google Cloud Platform | IaaS, PaaS, almacenamiento | Crédito inicial y capa gratuita limitada |
| Google Cloud CLI (`gcloud`) | Administración por línea de comandos | Gratuita |
| Git y editor de texto | Versionar scripts y documentación | Software libre |
| Mermaid | Diagramas en Markdown | Software libre |
| Navegador actualizado | Consolas web y documentación | Gratuito |

> **Advertencia de costo:** crear recursos cloud puede generar cargos aunque exista crédito gratuito. El laboratorio indica cómo limitar tamaño, región y tiempo de vida, y cómo eliminar todo al final. No dejar VM encendidas ni discos huérfanos.

## 9. Resumen de conceptos fundamentales

- **Cloud computing:** suministro bajo demanda de recursos de cómputo, almacenamiento y red por red, con autoservicio, elasticidad y pago por uso.
- **IaaS:** el proveedor ofrece infraestructura (VM, red, discos); el cliente administra sistema operativo, middleware, aplicaciones y datos.
- **PaaS:** el proveedor administra la plataforma (runtime, base de datos, escalado); el cliente administra la aplicación y sus datos.
- **SaaS:** el proveedor entrega la aplicación completa; el cliente administra usuarios, configuraciones y datos según el contrato.
- **Nube pública:** recursos compartidos sobre infraestructura del proveedor, accesibles por Internet.
- **Nube privada:** infraestructura dedicada a una organización, operada por ella o por un tercero.
- **Nube híbrida:** combinación de nube pública y privada con orquestación e identidad integradas.
- **Región:** área geográfica con varios centros de datos; determina latencia y residencia.
- **Zona de disponibilidad:** grupo de centros de datos aislados dentro de una región, con energía y red independientes.
- **VNet:** red virtual aislada donde se despliegan recursos cloud.
- **NSG:** grupo de seguridad de red que filtra tráfico por reglas.
- **Entra ID:** servicio de identidad en la nube de Microsoft.
- **RBAC:** control de acceso basado en roles.
- **Etiqueta (tag):** metadato para organizar, cobrar y automatizar recursos.
- **Presupuesto:** límite y alerta de gasto configurado en el proveedor.

## 10. Arquitectura y mapa conceptual

```mermaid
flowchart TB
  subgraph OnPrem[Sede Lima 192.168.10.0/24]
    AD[AD DS andes.local]
    FS[SRV-FS01 192.168.10.11]
    APP[Aplicación contable]
    U[Usuarios]
  end
  subgraph Cloud[Microsoft Azure]
    ENTRA[Entra ID]
    RG[Resource Group RG-Andes-Prod]
    VNET[VNet 10.20.0.0/16]
    VM[VM de aplicación]
    ST[Storage Account]
    MON[Azure Monitor]
  end
  AD -->|Entra Connect / Cloud Sync| ENTRA
  U -->|MFA y acceso condicional| ENTRA
  ENTRA --> RG
  RG --> VNET
  VNET --> VM
  VM --> ST
  VM --> MON
  OnPrem -->|VPN site-to-site| VNET
  FS -.->|Backup híbrido| ST
```

La identidad es el plano de control: sin un directorio integrado, los usuarios tendrían cuentas duplicadas y los permisos serían inconsistentes. La red híbrida conecta la sede con la VNet; el monitoreo y las etiquetas permiten operar y cobrar con orden.

## 11. Procedimientos clave

| Procedimiento | Herramienta | Lección |
|---|---|---|
| Crear y organizar un resource group | `az group create` | 02 |
| Crear una VM Linux y abrir SSH | `az vm create`, NSG | 02 |
| Listar y validar VM | `az vm list -d -o table` | 02 |
| Crear una storage account | `az storage account create` | 02 |
| Consultar métricas | `az monitor metrics list` | 02 |
| Listar buckets y VM en AWS | `aws s3 ls`, `aws ec2 describe-instances` | 03 |
| Listar VM en GCP | `gcloud compute instances list` | 03 |
| Estimar y controlar costos | Calculadora, tags, budgets | 03 |
| Sincronizar identidades | Entra Connect / Cloud Sync | 04 |
| Diagnosticar VM inaccesible | NSG, IP pública, boot diagnostics | 04 |

## 12. Escenarios empresariales que cubre

- **Migración de una aplicación interna a Azure:** se evalúan dependencias, tamaño de VM, red, almacenamiento, respaldo y costo.
- **Trabajo remoto seguro:** usuarios acceden a Microsoft 365 con MFA y acceso condicional; no se abre RDP a Internet.
- **Sincronización de identidades:** un usuario cambia su contraseña en AD y debe usarla en la nube; se diagnostica Entra Connect.
- **VM cloud inaccesible:** se revisan NSG, IP pública, estado de la VM y diagnóstico de arranque.
- **Factura sorpresa:** un recurso quedó encendido o una storage account acumuló datos; se revisan tags, métricas y presupuesto.
- **Respaldo híbrido:** una copia local se replica a almacenamiento cloud inmutable.
- **Cuenta comprometida:** se revocan sesiones, se fuerza cambio de contraseña y se revisan roles.
- **Sede sin Internet:** se valida la continuidad de servicios locales y la reconexión de la VPN.

## 13. Diagnóstico y solución de problemas (resumen)

| Síntoma | Comprobación | Causa probable | Acción |
|---|---|---|---|
| VM no responde por SSH/RDP | `az vm get-instance-view`, NSG, IP pública | Regla bloqueada, servicio caído, IP cambiada | Revisar NSG, boot diagnostics, reiniciar con cuidado |
| Usuario no accede a la nube | Estado de cuenta, licencia, MFA | Cuenta bloqueada, licencia ausente, MFA perdido | Restablecer acceso con autorización |
| Cambio de contraseña no llega a la nube | Estado de Entra Connect | Sincronización detenida o error de credenciales | Revisar servicio, logs y conectividad |
| Gasto mayor al esperado | Cost analysis, tags, budgets | Recursos huérfanos o tamaño excesivo | Apagar, redimensionar, eliminar, etiquetar |
| No se puede crear recurso | Cuota, suscripción, política | Límite de suscripción o región | Revisar cuotas, región y permisos |
| Storage devuelve 403 | RBAC, firewall, SAS expirado | Permiso o red incorrecta | Revisar rol, red y vigencia de SAS |

## 14. Errores frecuentes

1. Tratar la nube como “el servidor de otra persona” y no documentar responsables.
2. Abrir RDP o SSH a `0.0.0.0/0` y confiar solo en la contraseña.
3. Usar la cuenta global administrator para tareas diarias.
4. Crear recursos sin etiquetas ni grupo de recursos definido.
5. Dejar VM encendidas después de una prueba.
6. Elegir una región lejana sin analizar latencia y residencia de datos.
7. Asumir que el proveedor hace backup automático de todo.
8. No configurar presupuesto ni alertas de gasto.
9. Sincronizar identidades sin planificar el impacto de cambios masivos.
10. Guardar secretos en scripts, repositorios o tickets.

## 15. Seguridad y consideraciones profesionales

- Aplicar mínimo privilegio en RBAC/IAM y revisar accesos periódicamente.
- Habilitar MFA para todas las cuentas administrativas y de usuarios.
- Segmentar redes con NSG, subredes y firewalls; no exponer puertos de administración.
- Cifrar datos en tránsito y en reposo; usar almacenes de secretos.
- Etiquetar datos según sensibilidad y conocer la residencia.
- Monitorear auditoría, alertas de seguridad y cambios de configuración.
- Definir retención y respaldo; verificar restauración.
- Documentar la responsabilidad compartida y las obligaciones contractuales.
- No usar datos reales en laboratorios ni en cuentas personales.

## 16. Documentación que debe producir el estudiante

- Inventario de recursos cloud con nombre, región, grupo, etiquetas y costo estimado.
- Diagrama de red con VNet, subredes, NSG y conectividad híbrida.
- Matriz IaaS/PaaS/SaaS de los servicios de Andes.
- Registro de identidades y roles con justificación.
- Presupuesto y alertas configuradas.
- Runbook de diagnóstico de VM inaccesible.
- Acta de creación, verificación y eliminación del laboratorio.
- Informe de costos con supuestos y limitaciones.

## 17. Glosario del módulo

| Término | Definición |
|---|---|
| **IaaS** | Infraestructura como servicio: VM, red y almacenamiento administrados por el cliente. |
| **PaaS** | Plataforma como servicio: runtime y servicios administrados por el proveedor. |
| **SaaS** | Software como servicio: aplicación completa entregada por el proveedor. |
| **Región** | Área geográfica con uno o más centros de datos. |
| **Zona de disponibilidad** | Dominio de fallo aislado dentro de una región. |
| **Latencia** | Tiempo de ida y vuelta de una comunicación; afecta la experiencia. |
| **VNet** | Red virtual definida por el cliente en Azure. |
| **Subred** | Segmento de una VNet con su propio rango IP. |
| **NSG** | Network Security Group: reglas de filtrado de tráfico. |
| **UDR** | User Defined Route: ruta personalizada de tráfico. |
| **RBAC** | Role-Based Access Control: permisos mediante roles. |
| **Entra ID** | Directorio de identidades cloud de Microsoft. |
| **Tenant** | Instancia dedicada de Entra ID para una organización. |
| **Suscripción** | Unidad de facturación y límites en Azure. |
| **Resource group** | Contenedor lógico de recursos con ciclo de vida común. |
| **Storage account** | Cuenta de almacenamiento de Azure para blobs, archivos, colas y tablas. |
| **SLA** | Acuerdo de nivel de servicio con disponibilidad comprometida. |
| **Tag** | Etiqueta de metadatos para organización y costos. |
| **Budget** | Presupuesto con alertas de gasto. |
| **Híbrido** | Integración de infraestructura local con servicios cloud. |

## 18. Referencias oficiales

- [NIST SP 800-145 — The NIST Definition of Cloud Computing](https://csrc.nist.gov/pubs/sp/800/145/final) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Azure architecture center](https://learn.microsoft.com/en-us/azure/architecture/) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Azure CLI documentation](https://learn.microsoft.com/en-us/cli/azure/) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Shared responsibility model](https://learn.microsoft.com/en-us/azure/security/fundamentals/shared-responsibility) — Documentación oficial. Consultado: 2026-12-11.
- [Microsoft Learn — Microsoft Entra documentation](https://learn.microsoft.com/en-us/entra/) — Documentación oficial. Consultado: 2026-12-11.
- [AWS Documentation](https://docs.aws.amazon.com/) — Documentación oficial. Consultado: 2026-12-11.
- [Google Cloud Documentation](https://cloud.google.com/docs) — Documentación oficial. Consultado: 2026-12-11.
- [Google Cloud — Regions and zones](https://cloud.google.com/compute/docs/regions-zones) — Documentación oficial. Consultado: 2026-12-11.
- [Azure — Regions and availability zones](https://learn.microsoft.com/en-us/azure/reliability/availability-zones-overview) — Documentación oficial. Consultado: 2026-12-11.

## 19. Enlaces a módulos relacionados

- [Módulo 04 — Redes](../04-redes/)
- [Módulo 06 — Windows Server](../06-windows-server/)
- [Módulo 07 — Active Directory](../07-active-directory/)
- [Módulo 08 — Microsoft 365](../08-microsoft-365/)
- [Módulo 11 — Ciberseguridad](../11-ciberseguridad/)
- [Módulo 12 — Virtualización](../12-virtualizacion/)
- [Módulo 13 — Servidores y respaldos](../13-servidores-respaldos/)
- [Módulo 18 — Monitoreo de infraestructura](../18-monitoreo-infraestructura/)
