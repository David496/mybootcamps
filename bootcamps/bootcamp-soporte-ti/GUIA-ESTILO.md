# Guía de estilo y estándares del bootcamp

Este documento define cómo se redacta y organiza todo el material del repositorio. Es de cumplimiento obligatorio para cualquier persona o agente que agregue contenido.

## 1. Idioma y tono

- Todo el contenido en **español neutro profesional**, con términos técnicos en inglés cuando sean el estándar de la industria (por ejemplo, *switch*, *ticket*, *patch panel*).
- Explicar cada acrónimo la primera vez: **DNS (Domain Name System, sistema de nombres de dominio)**.
- Tono de instructor experimentado: directo, preciso, orientado al trabajo real. Sin relleno motivacional.
- No usar promesas de empleo, cifras salariales inventadas ni estadísticas sin fuente.

## 2. Reglas de exactitud técnica

- No inventar comandos, rutas, versiones, características ni procedimientos.
- Distinguir entre **recomendación** y **requisito**.
- Cuando una instrucción dependa de la versión, indicarlo (por ejemplo, Windows 11 24H2, Ubuntu Server 24.04 LTS, Windows Server 2022/2025).
- Los comandos deben ir en bloques de código con el lenguaje correcto: `powershell`, `bash`, `cmd`, `yaml`, `json`, `sql`, `text`.
- En procedimientos peligrosos (formatear discos, cambiar GPO, reiniciar servidores), incluir advertencia y plan de reversión.
- Enlaces oficiales con fecha de consulta: **consultado: 2026-12-11**. Usar URLs estables de documentación oficial.

## 3. Estructura obligatoria de cada módulo

Cada carpeta de módulo contiene:

```text
NN-nombre-modulo/
├── README.md
├── 01-tema.md
├── 02-tema.md
├── 03-tema.md
├── (04-tema.md si aplica)
└── LABORATORIO.md
```

### README.md del módulo

Debe incluir, en este orden:

1. Título y descripción del módulo.
2. Introducción (por qué importa en el trabajo real).
3. Objetivos de aprendizaje medibles.
4. Conocimientos previos necesarios.
5. Alcance y límites del módulo.
6. Índice de lecciones con enlaces relativos.
7. Mapa de contenidos (tabla tema → archivo).
8. Herramientas utilizadas y licenciamiento.
9. Resumen de los conceptos fundamentales.
10. Arquitectura o mapa conceptual (Mermaid cuando aporte).
11. Procedimientos clave (resumen y enlace a la lección).
12. Escenarios empresariales que cubre.
13. Diagnóstico y solución de problemas (resumen).
14. Errores frecuentes.
15. Seguridad y consideraciones profesionales.
16. Documentación que debe producir el estudiante.
17. Glosario del módulo (10–25 términos).
18. Referencias oficiales.
19. Enlaces a módulos relacionados.

### Lecciones

Cada lección desarrolla un bloque temático amplio. Debe incluir:

- Introducción y objetivos.
- Definición y explicación conceptual.
- Funcionamiento interno y componentes.
- Arquitectura y diagramas.
- Casos de uso empresariales.
- Procedimientos paso a paso (objetivo, requisitos, preparación, pasos, verificación, errores).
- Comandos y herramientas con explicación de su salida.
- Diagnóstico de problemas.
- Buenas prácticas y seguridad.
- Errores que debe evitar un profesional.
- Ejemplo práctico guiado.
- Preguntas de repaso conceptual (sin exámenes ni puntuación).
- Referencias.

### LABORATORIO.md

- Objetivo del laboratorio.
- Escenario empresarial.
- Requisitos de hardware, software y red.
- Topología (Mermaid).
- Pasos detallados reproducibles.
- Comandos exactos.
- Resultados esperados y criterios de verificación.
- Errores frecuentes y solución.
- Entregables (documentos, capturas, scripts).
- Limpieza del entorno y consideraciones de seguridad.

## 4. Profundidad mínima

- README de módulo: **mínimo 100 líneas útiles** (sin contar líneas en blanco).
- Lección: **mínimo 140 líneas útiles**.
- Laboratorio: **mínimo 100 líneas útiles**.
- No usar marcadores como “TODO”, “pendiente”, “completar”, “aquí va…”, “etc.” para reemplazar contenido.
- Evitar archivos de más de ~400 líneas: dividir en lecciones.
- Cada tema debe responder: qué es, para qué sirve, cómo funciona, dónde se usa, ejemplo real, relación con otros conceptos y qué debe saber un profesional de soporte.

## 5. Diagramas y tablas

- Usar Mermaid para arquitecturas, flujos de diagnóstico, topologías y secuencias.
- Usar tablas para comparaciones (RAID, licencias, comandos, puertos, tipos de backup, etc.).
- Los diagramas deben ser legibles y aportar información, no decorar.

Ejemplo de diagrama válido:

```mermaid
flowchart LR
  U[Usuario] --> SD[Service Desk]
  SD --> L1[Soporte L1]
  L1 -->|No resuelto| L2[Soporte L2]
  L2 -->|Requiere especialista| L3[Infraestructura / L3]
  L1 --> KB[(Base de conocimiento)]
```

## 6. Escenarios empresariales obligatorios

Cuando el tema lo permita, usar casos como:

- Un trabajador no puede iniciar sesión.
- Un equipo no obtiene dirección IP.
- Un usuario perdió acceso a una carpeta compartida.
- Una impresora de red dejó de funcionar.
- Outlook no recibe correos.
- Un equipo presenta lentitud.
- Un servidor no responde.
- Una cuenta de dominio está bloqueada.
- Un usuario necesita acceso a Teams.
- Se prepara una computadora para un nuevo empleado.
- Se detecta comportamiento sospechoso en un endpoint.
- Se recupera información desde un respaldo.

Para cada caso: síntomas, preguntas de diagnóstico, hipótesis, comprobaciones, solución, verificación y documentación.

## 7. Seguridad y ética

- Todo procedimiento debe incluir el principio de mínimo privilegio.
- No incluir instrucciones ofensivas, exploits ni formas de evadir controles.
- En ciberseguridad, el enfoque es defensivo, preventivo y de respuesta.
- Proteger datos personales y credenciales; nunca incluir contraseñas reales en documentación.
- Señalar cuándo se requiere autorización del usuario, del área de seguridad o de la jefatura.

## 8. Referencias

- Priorizar documentación oficial: Microsoft Learn, Ubuntu, Debian, Cisco, Wireshark, PowerShell, GLPI, Zabbix, ITIL/PeopleCert, NIST, ISO.
- Formato: `- [Título](URL) — Documentación oficial. Consultado: 2026-12-11.`
- No citar foros como fuente principal.
- Si un dato no se pudo verificar, indicarlo expresamente.

## 9. Coherencia entre módulos

- Enlazar con rutas relativas: `../04-redes/02-ipv4-ipv6-subnetting.md`.
- Reutilizar nombres de parámetros y convenciones (por ejemplo, dominio `empresa.local`, red `192.168.10.0/24`, servidor `SRV-DC01`).
- Mantener una empresa ficticia de referencia: **Andes Soluciones S.A.C.**, sede Lima, 80 usuarios, dos sedes, dominio `andes.local`, red `192.168.10.0/24` (sede principal) y `192.168.20.0/24` (sede secundaria).
- Los laboratorios deben poder ejecutarse en un equipo con 16 GB de RAM como mínimo; indicar requisitos mayores cuando aplique.

## 10. Verificación antes de terminar

1. Confirmar que todos los archivos existen y no están vacíos.
2. Revisar que no haya enlaces relativos rotos.
3. Verificar que los bloques de código estén cerrados.
4. Comprobar que no queden marcadores de plantilla.
5. Reportar archivos creados y cualquier limitación real.
