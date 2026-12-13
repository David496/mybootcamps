# Proyectos integradores

Los cinco proyectos convierten los módulos en entregables verificables. Cada uno simula una responsabilidad real de un área de TI y produce documentación que puede formar parte de un portafolio profesional.

> Ejecuta los proyectos en el laboratorio descrito en `../ENTORNOS-DE-PRACTICA.md`. No uses datos reales de personas, empresas o clientes.

---

## 1. Visión general

| Proyecto | Escenario | Módulos base | Dificultad | Duración estimada |
|---|---|---|---|---|
| [01 — Estación de trabajo](proyecto-01-estacion-trabajo/README.md) | Preparar el equipo de un nuevo colaborador | 02, 03, 08, 10, 17 | Básica | 8–10 h |
| [02 — Infraestructura Windows Server](proyecto-02-infraestructura-windows-server/README.md) | Dominio, DNS, DHCP, archivos y GPO | 04, 06, 07, 12 | Intermedia | 16–20 h |
| [03 — Mesa de ayuda](proyecto-03-mesa-ayuda/README.md) | Helpdesk con GLPI, SLA y base de conocimiento | 01, 05, 16, 17 | Intermedia | 12–16 h |
| [04 — Infraestructura integral](proyecto-04-infraestructura-integral/README.md) | Empresa de 80 usuarios y dos sedes | 03–08, 11, 13, 14, 15, 18, 20 | Avanzada | 24–30 h |
| [05 — Automatización](proyecto-05-automatizacion/README.md) | Inventario y administración remota con PowerShell | 03, 07, 15, 17 | Intermedia | 10–14 h |

---

## 2. Secuencia sugerida

```mermaid
flowchart LR
  P1[Proyecto 01<br/>Estación de trabajo] --> P2[Proyecto 02<br/>Windows Server]
  P2 --> P3[Proyecto 03<br/>Mesa de ayuda]
  P3 --> P5[Proyecto 05<br/>Automatización]
  P2 --> P4[Proyecto 04<br/>Infraestructura integral]
  P3 --> P4
  P5 --> P4
```

No es obligatorio seguir el orden, pero el proyecto 04 consume entregables de los anteriores: inventario, dominio, mesa de ayuda, respaldos y monitoreo.

---

## 3. Entregables comunes

Cada proyecto debe producir:

- **README del proyecto:** contexto, objetivos, alcance, arquitectura y requisitos.
- **Diagrama:** topología, flujo o arquitectura en Mermaid.
- **Procedimiento de implementación:** pasos reproducibles con comandos.
- **Configuraciones:** tablas de IP, usuarios, grupos, permisos, GPO, licencias.
- **Evidencias:** salidas de comandos o capturas anonimizadas.
- **Pruebas de validación:** cómo se comprobó que funciona.
- **Documentación operativa:** SOP, inventario, acta o informe.
- **Lecciones aprendidas:** problemas, causa, solución y recomendación.

---

## 4. Reglas de entrega

1. Guarda cada proyecto en su carpeta, sin mezclar archivos de otros proyectos.
2. Usa nombres ficticios y coherentes con `andes.local`.
3. No incluyas contraseñas, tokens, correos personales ni IP públicas.
4. Verifica que los comandos se puedan repetir desde un snapshot limpio.
5. Documenta la versión de cada sistema y herramienta.
6. Incluye una sección de riesgos y medidas de seguridad.
7. Al terminar, exporta un PDF o conserva el Markdown en tu portafolio.

---

## 5. Criterios de calidad

Un proyecto está completo cuando otra persona con conocimientos equivalentes puede:

- Entender la arquitectura sin preguntarte.
- Repetir la implementación en su propio laboratorio.
- Verificar que el resultado es correcto.
- Diagnosticar los fallos más comunes.
- Revertir los cambios sin destruir el entorno.
- Encontrar las decisiones y sus justificaciones.

---

## 6. Plantilla mínima de README de proyecto

```markdown
# Proyecto NN — Nombre

## 1. Contexto y objetivo
## 2. Alcance
## 3. Arquitectura
## 4. Requisitos
## 5. Herramientas
## 6. Direccionamiento / inventario
## 7. Implementación
## 8. Validación
## 9. Seguridad
## 10. Documentación entregable
## 11. Riesgos y limitaciones
## 12. Referencias
```
