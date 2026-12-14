# Requerimientos y stakeholders

> El error más caro de un proyecto de datos es construir algo que nadie pidió, para una decisión que nadie toma. Levantar requerimientos es la primera defensa contra ese error.

---

## 1. Antes de la entrevista

- Revisa el contexto del área.
- Conoce sus métricas actuales.
- Identifica al patrocinador.
- Prepara preguntas abiertas.
- Reserva 45-60 minutos.
- Evita llevar una solución cerrada.

---

## 2. Preguntas clave

### Sobre la decisión

1. ¿Qué decisión tomas con esta información?
2. ¿Qué harías distinto si el resultado fuera X?
3. ¿Con qué frecuencia la tomas?
4. ¿Qué pasa hoy si no la tomas?
5. ¿Quién más participa?

### Sobre el dato

6. ¿Dónde está hoy la información?
7. ¿Quién es el dueño?
8. ¿Con qué frecuencia se actualiza?
9. ¿Qué calidad tiene?
10. ¿Qué definiciones ya existen?

### Sobre el entregable

11. ¿Cómo prefieres consumirlo? (dashboard, correo, Excel)
12. ¿Qué nivel de detalle necesitas?
13. ¿Qué haría que lo consideres útil?
14. ¿Qué no debe incluir?
15. ¿Cuándo lo necesitas y por qué?

### Sobre el éxito

16. ¿Cómo sabremos que funcionó?
17. ¿Qué métrica medirá el impacto?
18. ¿Quién validará?

---

## 3. Del pedido a la necesidad

### Ejemplo 1

**Pedido:** "Quiero un dashboard de ventas por vendedor".

**Preguntas:** ¿Para qué? ¿Qué decisión? ¿Qué pasa hoy?

**Necesidad real:** identificar vendedores con caída de margen para coaching.

**Solución:** reporte de margen por vendedor con alerta, no un dashboard de 30 visuales.

### Ejemplo 2

**Pedido:** "Necesito todos los datos".

**Preguntas:** ¿Qué pregunta quieres responder? ¿Qué decisión?

**Necesidad real:** comparar dos campañas.

**Solución:** tabla agregada por campaña, no la base completa.

---

## 4. Documento de requerimientos

```markdown
# Requerimiento: Tablero comercial

## Contexto
La gerencia comercial revisa ventas mensualmente en Excel.

## Decisión
Priorizar acciones de retención y mix de productos.

## Preguntas
1. ¿Cómo evolucionan ventas y margen por canal?
2. ¿Qué categorías explican la variación?
3. ¿Qué clientes concentran el margen?

## Alcance
Incluye: ventas 2024-2026, margen, canal, categoría, top clientes.
No incluye: pronóstico, datos de competencia, campañas.

## Usuarios
Gerencia comercial (5), analistas (2).

## Fuentes
ventas.csv, clientes.csv, productos.csv.

## Criterios de aceptación
- Totales coinciden con finanzas.
- Actualización mensual.
- Tiempo de carga < 5 s.
- Validado por gerencia.

## Supuestos
- Datos sintéticos para práctica.
- Sin devoluciones.

## Fecha
2026-12-20.

## Responsable
Analista de datos.
```

---

## 5. Alcance

### Incluye / no incluye

Sé explícito. "No incluye" evita reclamos posteriores.

### Supuestos

- Disponibilidad de datos.
- Calidad mínima.
- Acceso.
- Tiempo del stakeholder.

### Dependencias

- Aprobaciones.
- Accesos.
- Cambios en la fuente.
- Otros equipos.

### Criterios de aceptación

Deben ser verificables:

- "Totales coinciden con la fuente".
- "El reporte carga en menos de 5 segundos".
- "El usuario encuentra el KPI en menos de 30 segundos".
- "RLS probado con dos usuarios".

---

## 6. Priorización

### Matriz de impacto y esfuerzo

| | Bajo esfuerzo | Alto esfuerzo |
|---|---|---|
| **Alto impacto** | Hacer primero | Planificar |
| **Bajo impacto** | Rápido si sobra tiempo | Evitar |

### MoSCoW

- **Must:** imprescindible.
- **Should:** importante, no crítico.
- **Could:** deseable.
- **Won't:** fuera de alcance.

### Valor vs urgencia

No todo lo urgente es valioso. Pregunta por la consecuencia de esperar.

---

## 7. Gestión de expectativas

### Plazos

- Da rangos, no fechas heroicas.
- Comunica riesgos temprano.
- Si algo se retrasa, avisa antes del plazo.
- Explica el impacto.

### Cambios de alcance

1. Escucha.
2. Evalúa impacto.
3. Propón alternativas.
4. Documenta.
5. Acuerda.

No aceptes cambios en silencio. Tampoco respondas "no" sin explicar.

---

## 8. Comunicación durante el proyecto

### Cadencia

- Reunión inicial.
- Avances semanales o quincenales.
- Revisión de prototipo.
- Entrega.
- Retroalimentación.

### Formato de avance

```text
Hecho: modelo y primera página.
En curso: validación de totales.
Riesgo: falta acceso a tabla de clientes.
Decisión necesaria: ¿incluimos margen por vendedor?
Próximo paso: revisión el jueves.
```

---

## 9. Validación con usuarios

- Muestra un prototipo temprano.
- Pide que realice una tarea.
- Observa dónde se pierde.
- Pregunta qué falta y qué sobra.
- Ajusta.
- Documenta.

No esperes al final para mostrar.

---

## 10. Errores frecuentes

- Aceptar el pedido literal.
- No preguntar por la decisión.
- No documentar.
- Prometer fechas sin evaluar.
- Incluir todo.
- No definir criterios.
- No validar con usuarios.
- Cambiar alcance sin registro.
- Ignorar dependencias.
- No medir uso.

---

## 11. Ejercicio

1. Entrevista a un compañero sobre una necesidad de datos.
2. Distingue pedido, necesidad y solución.
3. Escribe un documento de requerimientos.
4. Define alcance y no alcance.
5. Crea criterios de aceptación.
6. Prioriza con MoSCoW.
7. Presenta el documento y recoge feedback.

---

## 12. Referencias

- IIBA. *BABOK Guide*.
- Google. *Project management*. <https://developers.google.com/tech-writing>
- Microsoft Learn. *Power BI requirements*. <https://learn.microsoft.com/en-us/power-bi/>
- Knaflic, C. *Storytelling with Data*.

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [02-presentaciones-ejecutivas.md](02-presentaciones-ejecutivas.md)
