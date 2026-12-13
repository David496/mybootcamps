# Roadmap de aprendizaje

Este documento propone una ruta para estudiar el bootcamp, las dependencias entre módulos y tres perfiles de salida. No es una camisa de fuerza: quien ya domine un tema puede avanzar al laboratorio y al proyecto correspondiente.

---

## 1. Mapa general

```mermaid
flowchart TD
  A[01 Fundamentos] --> B[02 Hardware]
  A --> C[03 Windows]
  B --> C
  C --> D[04 Redes]
  C --> E[05 Troubleshooting]
  D --> E
  C --> F[06 Windows Server]
  F --> G[07 Active Directory]
  D --> G
  C --> H[08 Microsoft 365]
  D --> I[09 Linux]
  G --> J[12 Virtualización]
  I --> J
  F --> K[13 Servidores y respaldos]
  G --> K
  K --> L[14 Cloud]
  C --> M[15 PowerShell]
  G --> M
  E --> N[16 ITIL y mesa de ayuda]
  F --> O[18 Monitoreo]
  K --> O
  M --> P[17 Inventario]
  N --> P
  A --> Q[10 Impresoras]
  C --> Q
  D --> R[19 Telefonía y colaboración]
  E --> S[20 Documentación]
  N --> T[21 Entorno laboral]
  S --> T
  P --> T
  O --> T
  L --> T
```

Las flechas indican dependencia recomendada, no requisito absoluto. Por ejemplo, se puede estudiar Microsoft 365 antes de Active Directory, pero la administración de identidades se comprende mejor después de ver cuentas y autenticación.

---

## 2. Secuencia recomendada (16 semanas)

| Semana | Módulos | Entregable de la semana |
|---|---|---|
| 1 | 01 Fundamentos | Mapa de áreas de TI y flujo de incidencia |
| 2 | 02 Hardware | Diagnóstico y mantenimiento de un equipo |
| 3–4 | 03 Windows | Estación Windows instalada y documentada |
| 5–6 | 04 Redes | Diseño de red /24 con subnetting y diagnóstico |
| 6–7 | 05 Troubleshooting | Tres casos resueltos con causa raíz |
| 8 | 12 Virtualización | Laboratorio base con VMs y red interna |
| 9 | 06 Windows Server | Servidor de archivos con SMB y cuotas |
| 10 | 07 Active Directory | Dominio, OU, usuarios, GPO y equipo unido |
| 11 | 08 Microsoft 365 | Tenant de prueba y casos de soporte |
| 12 | 09 Linux | Servidor Linux con SSH, UFW y cron |
| 12–13 | 10 Impresoras | Impresora de red y escaneo a carpeta |
| 13 | 11 Ciberseguridad | Checklist de hardening y simulacro de incidente |
| 14 | 13 Servidores y respaldos | Plan 3-2-1 con restauración probada |
| 14 | 14 Cloud | VM cloud y control de costos |
| 15 | 15 PowerShell | Kit de scripts e inventario CSV |
| 15 | 16 ITIL y mesa de ayuda | GLPI con SLA y base de conocimiento |
| 16 | 17–21 y proyectos | Inventario, monitoreo, documentación y portafolio |

La secuencia concentra los proyectos al final, pero es más eficaz ejecutar cada proyecto cuando se completan sus módulos base. En `proyectos/` se indica el prerrequisito de cada uno.

---

## 3. Dependencias detalladas

| Módulo | Requiere comprensión previa de | Se apoya en |
|---|---|---|
| 02 Hardware | 01 Fundamentos | — |
| 03 Windows | 01–02 | 12 Virtualización para laboratorio |
| 04 Redes | 01, 03 | 02 Hardware (interfaces) |
| 05 Troubleshooting | 03–04 | 02 |
| 06 Windows Server | 03–04 | 12 |
| 07 Active Directory | 03–06 | DNS de 04 |
| 08 Microsoft 365 | 03–04 | 07 para identidades |
| 09 Linux | 04 | 12 |
| 10 Impresoras | 03–04 | 02 |
| 11 Ciberseguridad | 03–04 | 07–08 para identidades |
| 12 Virtualización | 02–03 | 04 para redes virtuales |
| 13 Servidores y respaldos | 06, 07, 12 | 09 para Linux |
| 14 Cloud | 04, 06–07, 13 | 12 |
| 15 PowerShell | 03, 06–07 | 05 para diagnóstico |
| 16 ITIL | 01, 05 | — |
| 17 Inventario | 03, 06–08 | 15 para automatizar |
| 18 Monitoreo | 04, 06, 09 | 13 |
| 19 Telefonía | 04 | 03 |
| 20 Documentación | 01–19 (transversal) | 16 |
| 21 Entorno laboral | 01–20 | Proyectos |

---

## 4. Rutas de salida

### Ruta A — Soporte L1 / Help Desk (8–10 semanas)

Prioriza atención al usuario, Windows, redes básicas, impresoras, Microsoft 365, ITIL e inventario.

```text
01 → 02 → 03 → 04 → 05 → 08 → 10 → 16 → 17 → 21
```

Proyectos mínimos: 01 (estación de trabajo) y 03 (mesa de ayuda). Laboratorios obligatorios: 03, 04, 05, 08, 10, 16.

### Ruta B — Soporte L2 / Analista de soporte (12–14 semanas)

Agrega Windows Server, Active Directory, Linux, seguridad y PowerShell.

```text
01 → 02 → 03 → 04 → 05 → 12 → 06 → 07 → 09 → 11 → 15 → 16 → 17 → 18 → 20 → 21
```

Proyectos mínimos: 01, 02, 03 y 05. Laboratorios obligatorios: 03–09, 11, 15, 16.

### Ruta C — Administrador de sistemas junior (16 semanas)

Incluye todo el programa, con énfasis en servidores, respaldos, cloud, monitoreo y proyectos 02 y 04.

```text
01 → 02 → 03 → 04 → 05 → 12 → 06 → 07 → 09 → 08 → 10 → 11 → 13 → 14 → 15 → 16 → 17 → 18 → 19 → 20 → 21 → proyectos 01–05
```

---

## 5. Organización del estudio

### Rutina semanal sugerida (20 horas)

| Bloque | Horas | Actividad |
|---|---|---|
| Lectura activa | 5 | Lecciones, toma de notas, mapa conceptual |
| Laboratorio | 8 | Configuración real en VMs, capturas y verificación |
| Proyecto | 5 | Avance del entregable integrador |
| Documentación y repaso | 2 | SOP, informe, preguntas de repaso, glosario |

### Método de estudio por lección

1. Leer el README del módulo y ubicar el objetivo.
2. Leer la lección completa sin ejecutar.
3. Repetir el procedimiento en el laboratorio, anotando diferencias.
4. Provocar un error controlado y diagnosticarlo.
5. Documentar el resultado en Markdown.
6. Explicar el tema en voz alta, como si se lo enseñara a un usuario.

### Señales de que un tema está dominado

- Puedes explicar qué hace cada comando antes de ejecutarlo.
- Puedes diagnosticar un fallo usando al menos dos fuentes de evidencia.
- Puedes revertir el cambio y dejar el sistema en su estado anterior.
- Puedes documentar el procedimiento para que otra persona lo repita.
- Puedes reconocer cuándo el caso debe escalarse.

---

## 6. Hitos y portafolio

| Hito | Evidencia para el portafolio |
|---|---|
| H1 — Fundamentos y hardware | Informe de diagnóstico y mantenimiento |
| H2 — Windows y redes | Estación configurada + diseño de red + casos |
| H3 — Servidores e identidad | Dominio `andes.local` + GPO + servidor de archivos |
| H4 — Servicios y seguridad | Tenant M365 + servidor Linux + checklist de seguridad |
| H5 — Operación | GLPI + plan de respaldos + dashboard de monitoreo |
| H6 — Profesional | Proyecto integral + CV + guion de entrevista |

Cada evidencia debe estar anonimizada: sin nombres reales, correos personales, IP públicas, contraseñas ni datos de clientes.

---

## 7. Recomendaciones para avanzar

- No acumules teoría: cada lección debe terminar con algo ejecutado.
- Repite los laboratorios desde cero al menos una vez; la segunda vez revela lo que se memorizó.
- Lleva un registro de errores propios; es la mejor base de conocimiento personal.
- Usa snapshots antes de cambios riesgosos.
- Cuando un procedimiento no funcione, compara la versión del sistema y la documentación oficial.
- Documenta en el mismo formato que usarías en el trabajo: contexto, pasos, resultado, evidencia, riesgos.
- Al terminar cada módulo, actualiza el glosario personal y el CV si adquiriste una competencia demostrable.
