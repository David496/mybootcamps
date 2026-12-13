# Proyecto 01 — Preparación de una estación de trabajo empresarial

Proyecto integrador del módulo de soporte presencial. Consiste en alistar, configurar, asegurar y entregar una computadora corporativa a un nuevo trabajador de **Andes Soluciones S.A.C.**, cumpliendo el estándar técnico de la empresa y dejando evidencia documental de cada paso.

## 1. Introducción

En una empresa mediana, el alta de un trabajador rara vez es solo "instalar Windows". El área de soporte debe verificar que el equipo sea apto, que la licencia sea correcta, que el usuario acceda al dominio y al correo, que imprima, que sus aplicaciones funcionen, que el disco esté cifrado y que exista un acta firmada. Un equipo entregado sin controles es una deuda técnica y un riesgo de seguridad.

Este proyecto reproduce ese flujo completo con un caso realista: el ingreso de una analista al área de Ventas. El estudiante no solo ejecuta comandos: decide, comprueba, documenta y entrega. El resultado es un equipo productivo desde el primer inicio de sesión y un paquete de evidencias auditable.

La estación se integra al dominio `andes.local` y utiliza los servicios de los servidores `SRV-DC01` (192.168.10.10) y `SRV-FS01` (192.168.10.11), construidos en el [Proyecto 02](../proyecto-02-infraestructura-windows-server/README.md). Si el laboratorio se realiza de forma aislada, se puede trabajar con una cuenta local y un grupo de trabajo, dejando documentada la diferencia.

## 2. Objetivos de aprendizaje

Al terminar el proyecto, el estudiante será capaz de:

1. Evaluar el hardware de un equipo frente a los requisitos de Windows 11 y emitir un veredicto técnico.
2. Crear medios de instalación oficiales y desplegar Windows 11 en modo UEFI con Secure Boot y TPM 2.0.
3. Instalar drivers, firmware y actualizaciones verificando su origen y su estado final.
4. Desplegar aplicaciones corporativas con parámetros silenciosos y control de licencias.
5. Configurar correo, impresoras, red y acceso al dominio con comandos verificables.
6. Aplicar controles de seguridad: BitLocker, Microsoft Defender, firewall, UAC y bloqueo de pantalla.
7. Registrar el activo en el inventario y producir un acta de entrega con evidencias.
8. Diagnosticar fallas típicas de alta de equipos y aplicar un plan de reversión.

## 3. Conocimientos previos

- Instalación de sistemas operativos y particionado (módulo [03-windows](../../03-windows/)).
- Fundamentos de hardware, UEFI, TPM y discos SSD (módulo [02-hardware-mantenimiento](../../02-hardware-mantenimiento/)).
- Direccionamiento IPv4, DNS y DHCP (módulo [04-redes](../../04-redes/)).
- Uso básico de PowerShell: cmdlets, tuberías, variables y credenciales.
- Active Directory: usuarios, grupos, unión de equipos y GPO (módulos [06-windows-server](../../06-windows-server/) y [07-active-directory](../../07-active-directory/)).
- Gestión de impresoras en red (módulo [10-impresoras-perifericos](../../10-impresoras-perifericos/)).

## 4. Alcance y límites

**Incluido:**

- Un equipo de escritorio o portátil corporativo con Windows 11 Pro 24H2.
- Instalación limpia desde medio oficial, sin imágenes corporativas.
- Configuración de red por DHCP con reserva o dirección estática según estándar.
- Unión al dominio `andes.local`.
- Aplicaciones base: Microsoft 365 Apps, navegador, lector PDF, cliente de ERP y cliente VPN.
- Una impresora de red y una carpeta compartida de área.
- BitLocker con clave de recuperación resguardada.
- Inventario y acta de entrega.

**Excluido:**

- Despliegue masivo con Microsoft Deployment Toolkit, Configuration Manager o Intune.
- Compra, garantía o reparación física del equipo.
- Migración de datos desde un equipo anterior; solo se documenta el procedimiento.
- Configuración de telefonía IP y de aplicaciones de facturación sectorial.

## 5. Índice de documentos

1. [Implementación paso a paso](01-implementacion.md): evaluación, instalación, configuración, seguridad e inventario.
2. [Validación y entrega](02-validacion-entrega.md): matriz de pruebas, evidencias, acta y seguimiento.

## 6. Mapa de contenidos

| Tema | Documento | Resultado esperado |
|---|---|---|
| Evaluación de hardware y compatibilidad | 01-implementacion.md | Ficha técnica y veredicto |
| Instalación de Windows 11 | 01-implementacion.md | Sistema operativo activo y actualizado |
| Drivers y firmware | 01-implementacion.md | Dispositivos sin errores |
| Aplicaciones corporativas | 01-implementacion.md | Software base instalado y licenciado |
| Correo, impresoras y red | 01-implementacion.md | Servicios accesibles |
| Cuenta de usuario y dominio | 01-implementacion.md | Inicio de sesión con `ANDES\usuario` |
| Seguridad del endpoint | 01-implementacion.md | BitLocker, Defender y firewall activos |
| Inventario y acta | 01-implementacion.md y 02-validacion-entrega.md | Activo registrado y entrega firmada |
| Pruebas de aceptación | 02-validacion-entrega.md | Checklist aprobado con evidencias |

## 7. Herramientas y licenciamiento

| Herramienta | Uso | Licenciamiento |
|---|---|---|
| Windows 11 Pro 24H2 | Sistema operativo corporativo | Licencia OEM o por volumen; Pro es requisito para BitLocker administrado |
| Media Creation Tool | Creación del USB de instalación | Gratuita, Microsoft |
| PowerShell 5.1 / 7.4 | Configuración y diagnóstico | Incluida / MIT |
| Microsoft 365 Apps | Ofimática y correo | Suscripción por usuario |
| Microsoft Edge | Navegador corporativo | Gratuito |
| 7-Zip | Compresión de archivos | LGPL |
| Lector PDF corporativo | Documentos | Licencia según fabricante |
| Cliente VPN corporativo | Acceso remoto | Licencia según fabricante |
| GLPI Agent | Inventario automático | GPLv3 |
| Quick Assist | Soporte remoto | Incluido en Windows |
| Sysinternals Suite | Diagnóstico avanzado | Licencia Microsoft |
| Rufus (opcional) | USB de instalación | GPLv3 |

## 8. Conceptos fundamentales

**Imagen limpia frente a imagen corporativa.** Una instalación limpia parte del medio oficial y se configura a mano. Una imagen corporativa se despliega con herramientas de gestión. Este proyecto usa la primera porque permite entender cada componente; en producción se preferirá una imagen estandarizada y repetible.

**UEFI, GPT, Secure Boot y TPM.** UEFI es el firmware moderno que reemplaza al BIOS; GPT es el esquema de particiones que acompaña a UEFI. Secure Boot verifica la firma del cargador de arranque y TPM 2.0 es el chip que almacena claves y mide la integridad del arranque. Windows 11 exige los tres para reducir el riesgo de arranque no autorizado.

**Driver frente a firmware.** El driver es el software que permite al sistema operativo comunicarse con un dispositivo. El firmware es el software que vive dentro del dispositivo. Actualizar el firmware sin respaldo ni alimentación estable puede inutilizar el equipo; se hace con la herramienta del fabricante y con batería suficiente.

**Dominio y perfil.** Al unir el equipo a `andes.local`, el usuario inicia sesión con credenciales de Active Directory y recibe un perfil. El perfil local se crea en el primer inicio; los datos de trabajo deben vivir en OneDrive o en la carpeta compartida, no solo en el disco.

**BitLocker.** Cifra el volumen y protege los datos si el equipo se pierde. Con TPM 2.0 y Secure Boot, el desbloqueo es transparente para el usuario. La clave de recuperación debe quedar en Active Directory o en un repositorio controlado; guardarla en el mismo equipo anula su propósito.

**Principio de mínimo privilegio.** El usuario trabaja como usuario estándar. Las tareas administrativas se realizan con una cuenta distinta, debidamente autorizada y registrada. Esto limita el impacto de malware y de errores humanos.

## 9. Arquitectura de la estación

```mermaid
flowchart LR
  subgraph LAN["LAN 192.168.10.0/24"]
    DHCP["DHCP<br/>SRV-DC01"]
    DNS["DNS<br/>SRV-DC01"]
    AD["AD DS<br/>andes.local"]
    FS["SRV-FS01<br/>Archivos e impresoras"]
    WS["Estación Windows 11<br/>192.168.10.120"]
  end
  WAN["Internet / Microsoft 365"]
  WS -->|"DHCP + DNS"| DHCP
  WS --> DNS
  WS -->|"Kerberos / LDAP"| AD
  WS -->|"SMB / cola de impresión"| FS
  WS -->|"HTTPS 443"| WAN
```

La estación obtiene dirección por DHCP, resuelve nombres contra `SRV-DC01`, autentica contra Active Directory y accede a recursos de `SRV-FS01`. La salida a Internet pasa por el gateway y el firewall perimetral.

## 10. Procedimientos clave

| Procedimiento | Comando o herramienta | Verificación |
|---|---|---|
| Comprobar requisitos | `Get-Tpm`, `Confirm-SecureBootUEFI`, `Get-ComputerInfo` | Todos los valores esperados |
| Instalar Windows 11 | USB oficial + OOBE | `winver` y `Get-ComputerInfo` |
| Instalar drivers | Herramienta del fabricante, `pnputil` | `Get-PnpDevice -Status Error` vacío |
| Actualizar sistema | Windows Update o PSWindowsUpdate | `Get-HotFix` y build vigente |
| Unir al dominio | `Add-Computer` | `nltest /dsgetdc:andes.local` |
| Configurar BitLocker | `Enable-BitLocker` | `Get-BitLockerVolume` al 100 % |
| Validar Defender | `Get-MpComputerStatus` | Tiempo real activo |
| Instalar impresora | `Add-Printer -ConnectionName` | Página de prueba |
| Inventariar | `Get-CimInstance Win32_BIOS` | Serie y modelo registrados |

## 11. Escenario empresarial

**Caso.** Lucía Ramírez ingresa como analista de Ventas el lunes. Recursos Humanos notificó el viernes. Soporte recibe un portátil HP ProBook 450 G10 con 16 GB de RAM, SSD de 512 GB, Intel Core i5 de 13.ª generación, TPM 2.0 y Windows 11 Pro preinstalado de fábrica. Se decide reinstalar desde cero para eliminar software del fabricante y garantizar el estándar.

**Restricciones.** La analista necesita Microsoft 365, el cliente del ERP, la impresora de Ventas y la carpeta `\\SRV-FS01\Ventas`. Su cuenta debe ser estándar. El equipo debe salir cifrado y con la clave de recuperación respaldada. La entrega se coordina para el lunes a las 09:00.

**Criterio de éxito.** La usuaria inicia sesión con `ANDES\lramirez`, abre Outlook sin asistencia, imprime en la impresora de Ventas, accede a la carpeta del área, ejecuta el ERP y el equipo no muestra alertas de seguridad. El acta queda firmada y el activo aparece en el inventario.

## 12. Diagnóstico y solución de problemas

| Síntoma | Pregunta de diagnóstico | Comprobación | Solución probable |
|---|---|---|---|
| Windows 11 no se instala | ¿TPM 2.0 y Secure Boot están activos? | `Get-Tpm`, firmware UEFI | Habilitar TPM/PTT y Secure Boot; actualizar firmware |
| No aparece la red | ¿Driver de NIC ausente? | Administrador de dispositivos | Instalar driver desde otro medio |
| No resuelve `andes.local` | ¿DNS apunta al DC? | `Resolve-DnsName andes.local` | Corregir servidor DNS o conectar a la LAN |
| No puede unirse al dominio | ¿Hora y DNS correctos? | `w32tm /query /status`, `nltest` | Sincronizar hora y DNS |
| No imprime | ¿Cola accesible? ¿Driver? | `Test-NetConnection SRV-FS01 -Port 445` | Reinstalar cola o corregir GPO Point and Print |
| Outlook no conecta | ¿Autodiscover resuelve? | `Resolve-DnsName autodiscover.andes.local` | Corregir DNS o perfil de Outlook |
| BitLocker no se activa | ¿TPM listo? ¿Edición Pro? | `Get-Tpm`, `winver` | Preparar TPM, verificar licencia |
| Equipo lento tras entrega | ¿Antivirus escaneando? ¿Perfil en red? | Administrador de tareas, `Get-MpComputerStatus` | Esperar análisis inicial, revisar GPO y disco |

## 13. Errores frecuentes

1. **Instalar sin verificar TPM y Secure Boot.** Se pierde tiempo y se termina con un sistema sin los controles exigidos.
2. **Usar drivers descargados de sitios no oficiales.** Riesgo de malware y de incompatibilidad.
3. **Entregar el equipo con la cuenta de administrador local.** Viola el mínimo privilegio.
4. **Guardar la clave de BitLocker en el escritorio del usuario.** Cualquier persona con acceso físico la obtiene.
5. **No documentar la licencia de las aplicaciones.** Genera observaciones en auditoría.
6. **Configurar la impresora con IP fija sin reserva DHCP.** La impresora puede cambiar de dirección.
7. **No probar el inicio de sesión del usuario antes de la entrega.** El primer día se convierte en soporte urgente.
8. **Olvidar sincronizar la hora.** Kerberos falla y el dominio rechaza la autenticación.
9. **Desactivar Defender "para que funcione" una aplicación.** Se debe aplicar una exclusión justificada y documentada.
10. **No registrar el número de serie.** El activo no se puede rastrear ni garantizar.

## 14. Seguridad y consideraciones profesionales

- Trabajar con autorización escrita del área de TI y de Recursos Humanos para manipular el equipo y la cuenta.
- No usar contraseñas reales en capturas, documentos ni repositorios. En el laboratorio, usar contraseñas de práctica y rotarlas.
- El usuario final no debe ser administrador local. Si una aplicación lo exige, se documenta la excepción y se revisa periódicamente.
- BitLocker debe estar activo antes de entregar el equipo; la clave de recuperación se custodia en AD DS o en el gestor de secretos corporativo.
- El firewall se mantiene activo en todos los perfiles. Las excepciones se limitan a puertos y programas concretos.
- Las aplicaciones se instalan desde repositorios o medios oficiales. Todo instalador se verifica con hash cuando el fabricante lo publique.
- Los datos del usuario anterior se borran de forma segura antes de reutilizar el equipo; si el disco no se puede borrar, se destruye según la política.
- Cualquier cambio en el equipo se registra en la bitácora del ticket y en el inventario.

## 15. Entregables del proyecto

| Entregable | Contenido | Responsable |
|---|---|---|
| Ficha técnica del equipo | Marca, modelo, serie, CPU, RAM, disco, TPM, MAC | Técnico de soporte |
| Checklist de implementación | Fases firmadas y observaciones | Técnico de soporte |
| Capturas de verificación | `winver`, BitLocker, Defender, dominio, impresora | Técnico de soporte |
| Inventario del activo | Registro en GLPI o plantilla CSV | Técnico de soporte |
| Acta de entrega | Datos, software, accesorios, firmas | Soporte y usuaria |
| Informe de validación | Matriz de pruebas y resultado | Soporte |

## 16. Criterios de aceptación

1. Windows 11 Pro 24H2 inicia en modo UEFI, con Secure Boot y TPM 2.0 activos.
2. El equipo está unido a `andes.local` y la usuaria inicia sesión con su cuenta de dominio.
3. La cuenta es estándar; existe una cuenta administrativa separada y controlada.
4. Microsoft 365, navegador, lector PDF, ERP y VPN están instalados y licenciados.
5. Outlook recibe y envía correo; la impresora de Ventas imprime una página de prueba.
6. La carpeta `\\SRV-FS01\Ventas` es accesible según los permisos del área.
7. BitLocker está activo, la clave de recuperación está respaldada y verificada.
8. Defender y firewall están activos; el equipo no tiene alertas pendientes.
9. El activo está inventariado y el acta está firmada.
10. El usuario recibió una breve inducción de uso seguro y de cómo abrir un ticket.

## 17. Glosario

| Término | Definición |
|---|---|
| AD DS | Active Directory Domain Services, servicio de directorio de Microsoft |
| BitLocker | Cifrado de volumen de Windows |
| DHCP | Dynamic Host Configuration Protocol, asigna direcciones IP automáticamente |
| DNS | Domain Name System, traduce nombres a direcciones IP |
| Driver | Software que controla un dispositivo de hardware |
| Firmware | Software embebido en un dispositivo |
| GPT | GUID Partition Table, esquema de particiones moderno |
| GPO | Group Policy Object, objeto de directiva de grupo |
| KMS | Key Management Service, activación por volumen de Microsoft |
| OOBE | Out-of-Box Experience, asistente de primer inicio de Windows |
| PnP | Plug and Play, detección automática de dispositivos |
| PowerShell | Shell y lenguaje de scripting de Microsoft |
| Secure Boot | Arranque seguro verificado por firmware |
| SMB | Server Message Block, protocolo de archivos e impresión en red |
| TPM | Trusted Platform Module, chip de seguridad |
| UEFI | Unified Extensible Firmware Interface, firmware moderno |
| UAC | User Account Control, control de elevación de privilegios |
| VPN | Virtual Private Network, red privada sobre Internet |
| WinRM | Windows Remote Management, administración remota |
| WinRE | Windows Recovery Environment, entorno de recuperación |

## 18. Referencias oficiales

- [Windows 11: requisitos del sistema](https://learn.microsoft.com/windows/whats-new/windows-11-requirements) — Microsoft Learn. Consultado: 2026-12-11.
- [Implementación de Windows 11](https://learn.microsoft.com/windows/deployment/) — Microsoft Learn. Consultado: 2026-12-11.
- [BitLocker](https://learn.microsoft.com/windows/security/operating-system-security/data-protection/bitlocker/) — Microsoft Learn. Consultado: 2026-12-11.
- [Microsoft Defender Antivirus](https://learn.microsoft.com/defender-endpoint/microsoft-defender-antivirus-windows) — Microsoft Learn. Consultado: 2026-12-11.
- [Windows Firewall](https://learn.microsoft.com/windows/security/operating-system-security/network-security/windows-firewall/) — Microsoft Learn. Consultado: 2026-12-11.
- [Add-Printer](https://learn.microsoft.com/powershell/module/printmanagement/add-printer) — Microsoft Learn. Consultado: 2026-12-11.
- [Enable-BitLocker](https://learn.microsoft.com/powershell/module/bitlocker/enable-bitlocker) — Microsoft Learn. Consultado: 2026-12-11.
- [Sysinternals](https://learn.microsoft.com/sysinternals/) — Microsoft Learn. Consultado: 2026-12-11.
- [GLPI Agent](https://glpi-agent.readthedocs.io/) — Documentación oficial. Consultado: 2026-12-11.

## 19. Módulos relacionados

- [01 — Fundamentos de TI](../../01-fundamentos-ti/)
- [02 — Hardware y mantenimiento](../../02-hardware-mantenimiento/)
- [03 — Windows](../../03-windows/)
- [04 — Redes](../../04-redes/)
- [05 — Troubleshooting](../../05-troubleshooting/)
- [07 — Active Directory](../../07-active-directory/)
- [10 — Impresoras y periféricos](../../10-impresoras-perifericos/)
- [11 — Ciberseguridad](../../11-ciberseguridad/)
- [17 — Inventario de activos](../../17-inventario-activos/)
- [20 — Documentación técnica](../../20-documentacion-tecnica/)
