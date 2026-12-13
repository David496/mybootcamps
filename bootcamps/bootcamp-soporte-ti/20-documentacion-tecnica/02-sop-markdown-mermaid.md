# Lección 02: SOP, Markdown y Mermaid

## Introducción y objetivos

Un procedimiento que solo existe en la cabeza de quien lo ejecuta no es un procedimiento: es una dependencia. Un SOP (Standard Operating Procedure, procedimiento operativo estándar) convierte una tarea repetible en una secuencia verificable, con responsables, requisitos, resultados esperados y plan de reversión. Markdown y Mermaid permiten escribir y versionar ese conocimiento como texto, sin depender de una herramienta gráfica.

Al finalizar esta lección, el estudiante podrá:

- Distinguir política, proceso, procedimiento e instructivo.
- Redactar un SOP completo y probarlo con otra persona.
- Crear manuales de usuario y manuales técnicos con estructuras diferentes.
- Escribir Markdown válido, con tablas, enlaces y bloques de código.
- Dibujar diagramas Mermaid legibles y versionables.
- Versionar documentación con Git y revisar cambios antes de publicarlos.

## Qué es un SOP

Un SOP es un documento que describe cómo ejecutar una tarea de forma consistente. Responde:

- ¿Para qué se hace?
- ¿A quién aplica y qué queda fuera?
- ¿Quién es responsable?
- ¿Qué se necesita antes de empezar?
- ¿Cuáles son los pasos exactos?
- ¿Cómo se comprueba que salió bien?
- ¿Qué hacer si falla?
- ¿Dónde se registra la evidencia?

No es lo mismo que una política. La política dice qué se debe cumplir; el proceso describe el flujo general; el procedimiento detalla los pasos; el instructivo explica una operación concreta a una persona. Un SOP puede incluir instructivos o enlazarlos.

| Documento | Nivel | Ejemplo |
|---|---|---|
| Política | Regla obligatoria | "Toda cuenta privilegiada debe usar MFA". |
| Proceso | Flujo de extremo a extremo | Gestión de altas y bajas de usuarios. |
| SOP | Tarea repetible | Crear una cuenta y asignar licencia. |
| Instructivo | Operación puntual | Cómo iniciar sesión en el portal de soporte. |
| Runbook | Respuesta operativa | Qué hacer si falla el servidor de archivos. |

## Cuándo escribir un SOP

Escriba un SOP cuando la tarea:

- Se repite con frecuencia.
- Tiene impacto en seguridad, disponibilidad o cumplimiento.
- La ejecutan varias personas.
- Requiere evidencia para auditoría.
- Ha fallado antes por pasos omitidos.
- Depende de un proveedor o de una ventana de cambio.

No escriba un SOP para una tarea única que no se repetirá, salvo que el aprendizaje deba conservarse. En ese caso, un artículo de conocimiento o un informe es más adecuado.

## Anatomía de un SOP

| Sección | Contenido mínimo |
|---|---|
| Control | Título, código, versión, estado, dueño, fechas. |
| Objetivo | Resultado verificable. |
| Alcance | A qué aplica y qué excluye. |
| Definiciones | Términos y acrónimos. |
| Roles | Quién ejecuta, aprueba y escala. |
| Requisitos | Accesos, herramientas, licencias y datos. |
| Preparación | Verificaciones previas y respaldo. |
| Procedimiento | Pasos numerados con resultado esperado. |
| Verificación | Cómo demostrar que funcionó. |
| Reversión | Cómo volver al estado anterior. |
| Escalamiento | A quién acudir y con qué evidencia. |
| Registros | Dónde queda la evidencia. |
| Anexos | Plantillas, capturas y referencias. |
| Historial | Cambios, autor, fecha y aprobación. |

## Procedimiento: redactar un SOP

**Objetivo**: producir un SOP que otra persona pueda ejecutar sin asistencia.

1. Defina la tarea y el resultado esperado en una frase.
2. Identifique al dueño y a quien ejecuta.
3. Observe la tarea real; no redacte de memoria.
4. Divida el trabajo en pasos atómicos.
5. Para cada paso, indique acción, herramienta y resultado esperado.
6. Marque advertencias donde haya riesgo de interrupción o pérdida de datos.
7. Incluya la verificación y el plan de reversión.
8. Escriba el borrador con la plantilla.
9. Pida a otra persona que lo ejecute en un entorno de prueba.
10. Corrija ambigüedades y publique la versión aprobada.
11. Programe la revisión y registre el cambio.

### Reglas de redacción

- Use verbos de acción: "verificar", "crear", "reiniciar", "exportar".
- Un paso, una acción principal.
- Indique el resultado esperado después del paso.
- Evite "hacer lo necesario", "configurar según corresponda" y "revisar todo".
- Escriba las rutas completas o el lugar donde encontrarlas.
- Incluya valores concretos de laboratorio; en producción, use referencias a la ficha del entorno.
- Numere los pasos y no los mezcle con explicaciones largas.
- Separe la explicación conceptual de la ejecución.
- Use tablas para decisiones y listas para secuencias.
- Indique la versión del sistema cuando el comportamiento cambie.
- Documente el plan de reversión antes de un cambio riesgoso.

### Plantilla completa de SOP

```markdown
# SOP-XXX: Título del procedimiento

## Control del documento
| Campo | Valor |
|---|---|
| Código | SOP-XXX |
| Versión | 1.0 |
| Estado | Borrador / En revisión / Aprobado / Retirado |
| Dueño | Área responsable |
| Autor | Nombre |
| Fecha de creación | AAAA-MM-DD |
| Última revisión | AAAA-MM-DD |
| Próxima revisión | AAAA-MM-DD |
| Aprobado por | Nombre y cargo |

## 1. Objetivo
Describa el resultado verificable del procedimiento.

## 2. Alcance
Indique a qué equipos, servicios, sedes y usuarios aplica.
Indique explícitamente qué queda fuera.

## 3. Definiciones
| Término | Definición |
|---|---|
| Término | Significado |

## 4. Roles y responsabilidades
| Rol | Responsabilidad |
|---|---|
| Ejecutor | Realiza los pasos y registra evidencia. |
| Aprobador | Autoriza el cambio y la ventana. |
| Escalamiento | Atiende casos fuera de alcance. |

## 5. Requisitos
- Accesos y permisos necesarios.
- Herramientas y versiones.
- Datos de entrada.
- Ventana de mantenimiento.
- Respaldo o punto de restauración.

## 6. Preparación
1. Verifique que el servicio esté operativo.
2. Registre el estado inicial.
3. Confirme la autorización del cambio.
4. Prepare la reversión.

## 7. Procedimiento
1. Ejecute la acción.
   Resultado esperado: descripción observable.
2. Ejecute la siguiente acción.
   Resultado esperado: descripción observable.
3. Continúe hasta completar la tarea.

ADVERTENCIA: describa el riesgo y la condición que debe cumplirse.

## 8. Verificación
1. Compruebe el servicio o resultado.
2. Registre la evidencia.
3. Confirme con el usuario o responsable.

## 9. Reversión
1. Detenga el cambio si la verificación falla.
2. Restaure el respaldo o la configuración anterior.
3. Valide el servicio.
4. Informe al aprobador y registre el incidente.

## 10. Escalamiento
| Nivel | Contacto | Cuándo escalar | Evidencia |
|---|---|---|---|
| N1 | Mesa de ayuda | Primer contacto | Ticket y diagnóstico |
| N2 | Infraestructura | Requiere acceso especializado | Logs y capturas |
| N3 | Proveedor | Falla de producto o garantía | Caso y número de serie |

## 11. Registros y evidencia
- Ticket o cambio asociado.
- Capturas, logs o salidas de comandos.
- Fecha, hora, ejecutor y aprobador.
- Ubicación de la evidencia y tiempo de retención.

## 12. Anexos
- Diagramas.
- Plantillas.
- Enlaces a documentación relacionada.

## 13. Historial de cambios
| Versión | Fecha | Autor | Cambio | Aprobado por |
|---|---|---|---|---|
| 1.0 | AAAA-MM-DD | Nombre | Creación | Nombre |
```

La plantilla debe adaptarse a la organización. Un SOP de restablecimiento de contraseña no necesita la misma profundidad que un cambio de firmware en un firewall.

## Manuales de usuario y manuales técnicos

### Manual de usuario

Está orientado a la tarea, no al sistema. Responde "¿cómo hago esto?" con lenguaje simple.

Estructura recomendada:

1. Qué puede hacer con esta guía.
2. Requisitos de acceso.
3. Pasos ilustrados.
4. Qué hacer si algo falla.
5. A quién contactar.
6. Preguntas frecuentes.
7. Glosario mínimo.

Evite capturas desactualizadas y explicaciones internas que no ayudan al usuario. Incluya el nombre del servicio, la URL y el horario de soporte. No incluya contraseñas ni datos de otras personas.

### Manual técnico

Está orientado a operar, configurar y diagnosticar. Incluye arquitectura, dependencias, parámetros, comandos, respaldos, monitoreo, errores conocidos y escalamiento.

Estructura recomendada:

1. Descripción del servicio.
2. Arquitectura y componentes.
3. Requisitos y dependencias.
4. Instalación o configuración.
5. Operación diaria.
6. Verificación y monitoreo.
7. Respaldo y recuperación.
8. Diagnóstico de errores.
9. Seguridad y permisos.
10. Referencias y contactos.

| Audiencia | Pregunta central | Nivel de detalle | Ejemplo |
|---|---|---|---|
| Usuario | ¿Cómo lo uso? | Pasos y capturas | Cómo entrar a una reunión. |
| Mesa de ayuda | ¿Cómo lo diagnostico? | Síntomas y soluciones | Qué revisar si no hay audio. |
| Infraestructura | ¿Cómo lo opero y recupero? | Arquitectura y comandos | Restaurar el servicio desde respaldo. |
| Jefatura | ¿Qué riesgo y costo tiene? | Resumen y decisiones | Plan de renovación. |

## Markdown: escribir documentación versionable

Markdown es un formato de texto con marcas simples que se convierte en HTML. Es legible sin procesar y funciona bien con Git, porque los cambios se ven línea por línea.

### Sintaxis esencial

```markdown
# Título de nivel 1
## Sección
### Subsección

Texto normal con **negrita**, *cursiva* y `código en línea`.

- Lista con viñetas
- Otro elemento

1. Paso uno
2. Paso dos

| Columna | Valor |
|---|---|
| IP | 192.168.10.10 |

[Enlace al README](README.md)

![Texto alternativo](imagenes/topologia.png)

> Nota o advertencia.

- [ ] Tarea pendiente
- [x] Tarea completada
```

Los bloques de código se abren y cierran con tres comillas invertidas y el lenguaje correspondiente, por ejemplo:

```powershell
Get-NetIPConfiguration
```

Nunca deje un bloque sin cerrar: el resto del documento se renderiza como código.

### Enlaces relativos

Use rutas relativas para que el repositorio funcione en local y en el portal:

```markdown
[Lección 01](01-documentacion-diagramas-inventarios.md)
[Inventario](../17-inventario-activos/README.md)
[Sección de puertos](#puertos-y-protocolos)
```

Verifique los enlaces después de mover o renombrar archivos. Un enlace absoluto a una unidad local, como `C:\Users\...`, se rompe para cualquier otra persona.

### Front matter

```yaml
---
title: SOP de restablecimiento de contraseña
owner: Mesa de ayuda
version: 1.0
status: aprobado
last_review: 2026-12-11
next_review: 2027-03-11
tags:
  - sop
  - identidad
---
```

El front matter facilita filtros y publicación. No todos los visores lo muestran; verifique la herramienta antes de depender de él.

### Reglas de estilo

- Un solo título de nivel 1 por documento.
- Un salto de línea antes y después de títulos, listas y bloques.
- Lenguaje en los bloques de código.
- Tablas con encabezado y separador.
- Sin líneas excesivamente largas si el equipo usa revisión por diff.
- Sin espacios al final de línea.
- Nombres de archivo en minúsculas, sin tildes y con guiones: `02-sop-markdown-mermaid.md`.
- Una idea por sección; enlaces en lugar de duplicación.

### Validación

```bash
npm install --global markdownlint-cli2
markdownlint-cli2 "**/*.md"
```

Corrija los errores de estructura, no los ignore. Algunas reglas de longitud son configurables; otras, como un solo H1 o bloques cerrados, son obligatorias para una publicación limpia.

## Mermaid: diagramas como texto

Mermaid permite escribir diagramas en un bloque de código. Se versionan con Git y se revisan como cualquier texto.

### Flujo de diagnóstico

```mermaid
flowchart TD
  A[Usuario reporta problema] --> B{¿Afecta a una persona?}
  B -- Sí --> C[Revisar equipo y cuenta]
  B -- No --> D{¿Afecta a un área?}
  D -- Sí --> E[Revisar servicio y red]
  D -- No --> F[Declarar incidente mayor]
  C --> G{¿Se resuelve en 15 min?}
  G -- Sí --> H[Documentar y cerrar]
  G -- No --> I[Escalar a N2]
  E --> I
  F --> I
```

### Secuencia de una solicitud de cambio

```mermaid
sequenceDiagram
  participant U as Usuario
  participant SD as Mesa de ayuda
  participant CAB as Aprobador
  participant T as Técnico
  U->>SD: Solicita cambio
  SD->>SD: Clasifica y registra
  SD->>CAB: Envía solicitud
  CAB-->>SD: Aprueba ventana
  SD->>T: Asigna ejecución
  T->>T: Ejecuta y verifica
  T-->>SD: Devuelve evidencia
  SD-->>U: Confirma resultado
```

### Estados de un ticket

```mermaid
stateDiagram-v2
  [*] --> Nuevo
  Nuevo --> Asignado
  Asignado --> EnProgreso
  EnProgreso --> PendienteUsuario
  PendienteUsuario --> EnProgreso
  EnProgreso --> Resuelto
  Resuelto --> Cerrado
  Resuelto --> Reabierto
  Reabierto --> EnProgreso
  Cerrado --> [*]
```

### Buenas prácticas de Mermaid

- Use identificadores cortos y sin espacios: `A`, `PBX`, `USR`.
- Ponga las etiquetas con espacios entre comillas: `A["Servidor de archivos"]`.
- Evite paréntesis y punto y coma sin comillas dentro de las etiquetas.
- No use `end` como identificador; es una palabra reservada.
- Agrupe con `subgraph` cuando haya sedes o dominios.
- Use `<br/>` para saltos de línea dentro de una etiqueta.
- Mantenga el diagrama pequeño; si necesita más de 20 nodos, divídalo.
- Incluya una leyenda o un texto que explique el contexto.
- Valide el diagrama en el editor antes de publicarlo.

### Validación de Mermaid

```bash
npx -y @mermaid-js/mermaid-cli -i diagrama.mmd -o diagrama.svg
```

Si el comando falla, revise la línea indicada por el parser. Los errores más comunes son comillas sin cerrar, etiquetas con caracteres reservados y subgrafos sin `end`. La herramienta descarga dependencias; verifique la política de la empresa antes de usarla.

## Procedimiento: versionar documentación con Git

**Objetivo**: mantener historial, revisión y reversión de los documentos.

1. Instale Git y configure su identidad:

```bash
git config --global user.name "Nombre Apellido"
git config --global user.email "nombre.apellido@andes.local"
```

2. Cree o clone el repositorio:

```bash
git init documentacion-ti
cd documentacion-ti
git status
```

3. Cree una rama para el cambio:

```bash
git switch -c docs/sop-restablecimiento
```

4. Edite los archivos y revise el diff:

```bash
git diff
git status
```

5. Agregue solo los archivos relacionados:

```bash
git add 20-documentacion-tecnica/02-sop-markdown-mermaid.md
git commit -m "docs: agrega SOP de restablecimiento de contraseña"
```

6. Publique la rama y solicite revisión:

```bash
git push -u origin docs/sop-restablecimiento
```

7. Tras la aprobación, integre en `main` y etiquete la versión:

```bash
git switch main
git pull
git merge --no-ff docs/sop-restablecimiento
git tag -a v1.0-sop -m "SOP aprobado 2026-12-11"
git push origin main --tags
```

### Reglas de convivencia con Git

- Un commit debe explicar un cambio coherente.
- No mezcle formato, contenido y configuración en el mismo commit.
- No suba secretos, capturas con datos personales ni archivos temporales.
- Use `.gitignore` para excluir artefactos:

```text
*.tmp
~$*
.vscode/
capturas/
*.pcapng
```

- Revise el historial antes de publicar:

```bash
git log --oneline --graph --decorate -n 20
```

- Si hay conflicto, no sobrescriba a ciegas: lea ambas versiones, combine el contenido y pruebe los enlaces.
- Si un secreto llegó al repositorio, rótelo y limpie el historial con una herramienta aprobada; borrar el archivo no es suficiente.

### Flujo docs-as-code

```mermaid
flowchart LR
  IDEA[Solicitud o incidente] --> BRANCH[Rama de documentación]
  BRANCH --> EDIT[Edición en Markdown]
  EDIT --> LINT[Validación Markdown y Mermaid]
  LINT --> REVIEW[Revisión por par]
  REVIEW --> MERGE[Integración en main]
  MERGE --> PUBLISH[Publicación]
  PUBLISH --> FEEDBACK[Comentarios y mejora]
  FEEDBACK --> BRANCH
```

## Diagnóstico de problemas de documentación

| Problema | Causa probable | Solución |
|---|---|---|
| El diagrama no renderiza | Error de sintaxis Mermaid | Revisar la línea indicada y validar con CLI. |
| El enlace no abre | Ruta relativa incorrecta | Corregir desde la ubicación real del archivo. |
| El bloque de código se come el texto | Falta cerrar comillas | Cerrar el bloque con tres comillas invertidas. |
| La tabla se ve mal | Falta separador o columnas desiguales | Completar encabezado y separador. |
| Git muestra conflicto | Dos ramas editaron la misma línea | Resolver manualmente y probar. |
| El documento no se encuentra | Título o nombre ambiguo | Mejorar nombre, índice y etiquetas. |
| El SOP no se puede ejecutar | Pasos incompletos | Probar con otra persona y corregir. |
| Se publicó información sensible | Falta de revisión | Retirar, rotar credenciales y documentar el incidente. |

## Buenas prácticas y seguridad

- Escriba para la persona que ejecutará la tarea, no para lucirse.
- Use ejemplos con datos ficticios y cohérentes con Andes Soluciones S.A.C.
- Nunca incluya contraseñas, tokens ni claves privadas.
- Revise los enlaces y los diagramas antes de publicar.
- Firme la documentación con fecha, versión y responsable.
- Mantenga una sola fuente de verdad y enlace desde los demás documentos.
- Use revisiones por pares para procedimientos críticos.
- Archive versiones anteriores sin borrar el historial.
- Publique solo en repositorios con el nivel de acceso correcto.
- Capacite a quien usará el SOP; un documento no reemplaza la práctica.

## Errores que debe evitar un profesional

1. Escribir un SOP después de un incidente y no probarlo nunca.
2. Usar capturas sin fecha ni versión del sistema.
3. Mezclar instrucciones para usuarios y técnicos en el mismo documento.
4. Guardar el diagrama solo como imagen, sin fuente editable.
5. Poner contraseñas "temporales" en el repositorio.
6. Hacer un commit con todo el disco y mensajes como "cambios".
7. Ignorar los errores del linter porque "igual se ve".
8. Publicar un diagrama con nodos ilegibles o sin leyenda.
9. Duplicar el mismo procedimiento en tres archivos.
10. Suponer que el lector conoce la terminología interna.

## Ejemplo práctico guiado

**Situación**: la mesa de ayuda recibe cada semana solicitudes para restablecer contraseñas de usuarios de Andes Soluciones S.A.C. Cada técnico lo hace distinto y algunos piden la contraseña por chat, lo que es un riesgo.

**Desarrollo**:

1. Se define el objetivo: restablecer una contraseña verificando identidad y sin pedir la clave al usuario.
2. Se identifican roles: usuario, mesa de ayuda, seguridad y jefatura.
3. Se escribe el SOP con requisitos, pasos, verificación, reversión y escalamiento.
4. Se dibuja el flujo con Mermaid para mostrar la decisión de identidad.
5. Se prueba el SOP con un usuario de laboratorio y se corrigen dos pasos ambiguos.
6. Se versiona en Git, se revisa con el responsable de seguridad y se publica.
7. Se enlaza desde la plantilla de tickets y se capacita al equipo.

```mermaid
flowchart TD
  A[Solicitud de restablecimiento] --> B{¿Identidad verificada?}
  B -- No --> C[Solicitar verificación por canal aprobado]
  C --> B
  B -- Sí --> D[Generar contraseña temporal]
  D --> E[Entregar por canal seguro]
  E --> F[Forzar cambio en el próximo inicio]
  F --> G[Registrar en el ticket]
  G --> H[Confirmar acceso con el usuario]
```

**Resultado**: el procedimiento es repetible, seguro y auditables. La contraseña temporal no queda en el ticket ni en el chat; se entrega por el canal definido y se fuerza el cambio.

## Preguntas de repaso

1. ¿Qué diferencia hay entre política, proceso, SOP e instructivo?
2. ¿Qué secciones no pueden faltar en un SOP?
3. ¿Por qué un SOP debe probarse con otra persona?
4. ¿Qué características debe tener un manual de usuario?
5. ¿Cuándo conviene un manual técnico y cuándo un runbook?
6. ¿Por qué Markdown es adecuado para documentación versionada?
7. ¿Qué reglas de Mermaid evitan errores de renderizado?
8. ¿Cómo se revisa un cambio antes de integrarlo a `main`?
9. ¿Qué hacer si se descubre un secreto en el historial de Git?
10. ¿Cómo se mide si un SOP es útil?

## Referencias

- [CommonMark Specification](https://spec.commonmark.org/) — Documentación oficial. Consultado: 2026-12-11.
- [Markdown Guide](https://www.markdownguide.org/) — Guía de referencia. Consultado: 2026-12-11.
- [Mermaid Documentation](https://mermaid.js.org/intro/) — Documentación oficial. Consultado: 2026-12-11.
- [Mermaid Live Editor](https://mermaid.live/) — Herramienta oficial. Consultado: 2026-12-11.
- [Git Documentation](https://git-scm.com/doc) — Documentación oficial. Consultado: 2026-12-11.
- [Pro Git Book](https://git-scm.com/book/es/v2) — Documentación oficial. Consultado: 2026-12-11.
- [markdownlint](https://github.com/DavidAnson/markdownlint) — Documentación oficial. Consultado: 2026-12-11.
- [Diátaxis Documentation Framework](https://diataxis.fr/) — Marco de documentación. Consultado: 2026-12-11.
- [Microsoft Writing Style Guide](https://learn.microsoft.com/en-us/style-guide/welcome/) — Documentación oficial. Consultado: 2026-12-11.

## Navegación

- [Volver al README del módulo](README.md)
- [Lección 01: Documentación, diagramas e inventarios](01-documentacion-diagramas-inventarios.md)
- [Lección 03: Informes, gestión del conocimiento y comunicación](03-informes-gestion-conocimiento.md)
- [Laboratorio del módulo](LABORATORIO.md)
