# Marco legal de protección de datos en Perú

> Este archivo es orientación general para analistas, no asesoría legal. La Ley 29733 y su Reglamento establecen obligaciones que dependen del caso concreto.

---

## 1. Normativa principal

- **Ley 29733, Ley de Protección de Datos Personales** (2011).
- **Reglamento de la Ley 29733**, aprobado por **D.S. 016-2024-JUS**, publicado en 2024 y vigente desde el **30 de marzo de 2025**.
- Normas complementarias y directivas de la Autoridad Nacional de Protección de Datos Personales (ANPD), adscrita al Ministerio de Justicia y Derechos Humanos.

**Verifica siempre la versión vigente en el portal oficial.** Las normas pueden modificarse.

---

## 2. Qué es un dato personal

Cualquier información que identifique o haga identificable a una persona natural.

### Ejemplos

- Nombre, DNI, RUC de persona natural.
- Correo, teléfono, dirección.
- Fecha de nacimiento.
- Datos laborales.
- Historial de compras vinculado a una persona.
- IP, identificadores de dispositivo en ciertos contextos.
- Datos biométricos.

### Datos sensibles

El reglamento y la ley otorgan protección reforzada a categorías como:

- Origen racial o étnico.
- Ingresos económicos, opiniones políticas.
- Convicciones religiosas o filosóficas.
- Salud o vida sexual.
- Datos biométricos.
- Datos de menores de edad.

El tratamiento de datos sensibles requiere condiciones adicionales y mayor cuidado.

---

## 3. Principios

| Principio | Qué implica |
|---|---|
| Legalidad | Base legal o consentimiento |
| Consentimiento | Libre, previo, expreso, informado |
| Finalidad | Uso determinado, explícito y lícito |
| Proporcionalidad | Solo datos adecuados y necesarios |
| Calidad | Exactos, actualizados |
| Seguridad | Medidas técnicas y organizativas |
| Disposición | Eliminación cuando corresponda |
| Transparencia | Información al titular |

### Minimización

No recojas datos "por si acaso". Cada columna debe tener una finalidad.

---

## 4. Base legal

El consentimiento no es la única base. Según el caso, pueden existir otras habilitaciones legales. No asumas que "como la empresa lo necesita" ya hay base legal. Consulta al área de privacidad.

### Consentimiento

Debe ser:

- Libre.
- Previo.
- Expreso.
- Informado.
- Por finalidad específica.

El silencio no es consentimiento.

---

## 5. Derechos del titular

Los derechos ARCO-PD:

| Derecho | Contenido |
|---|---|
| Acceso | Saber qué datos se tienen |
| Rectificación | Corregir datos inexactos |
| Cancelación | Eliminar cuando corresponda |
| Oposición | Oponerse a ciertos tratamientos |
| Portabilidad | Recibir los datos en formato estructurado |
| Información | Conocer el tratamiento |

La empresa debe tener un canal para atender solicitudes y plazos definidos.

---

## 6. Obligaciones de la empresa

- Registrar el tratamiento de datos.
- Informar al titular.
- Implementar medidas de seguridad.
- Designar responsable.
- Atender derechos.
- Reportar incidentes cuando corresponda.
- Evaluar impacto en privacidad para tratamientos de riesgo.
- Contratar encargados con garantías.
- Transferencias internacionales con condiciones.

### Encargado vs responsable

- **Responsable:** decide sobre el tratamiento.
- **Encargado:** trata datos por cuenta del responsable.

El contrato debe definir finalidad, seguridad y prohibiciones.

---

## 7. Seguridad

Medidas mínimas razonables:

- Control de acceso.
- Autenticación.
- Cifrado.
- Registro de actividad.
- Respaldos.
- Gestión de incidentes.
- Capacitación.
- Evaluación de proveedores.

No existe seguridad absoluta. El objetivo es reducir riesgo de forma proporcional.

---

## 8. Incidentes

### Qué es un incidente

Pérdida, acceso no autorizado, alteración o divulgación de datos personales.

### Pasos

1. Contener.
2. Evaluar alcance.
3. Notificar internamente.
4. Documentar.
5. Notificar a la autoridad y titulares cuando corresponda.
6. Corregir.
7. Aprender.

No ocultes un incidente para "no alarmar". El tiempo empeora el daño.

---

## 9. Transferencias y proveedores

- Verifica dónde se alojan los datos.
- Revisa el contrato.
- Evalúa medidas de seguridad.
- Documenta la transferencia.
- Verifica el cumplimiento del proveedor.
- Restringe subencargados.

Usar un servicio gratuito con datos personales puede implicar transferencia internacional sin garantías.

---

## 10. Anonimización y seudonimización

### Seudonimización

Reemplaza identificadores por claves, pero es reversible con información adicional. Sigue siendo dato personal.

### Anonimización

Irreversible. Si es realmente anónimo, deja de ser dato personal. En la práctica es difícil lograrlo sin perder utilidad.

**Cuidado:** agregar no siempre anonimiza. Un grupo pequeño puede permitir reidentificación.

---

## 11. Aplicación al análisis

### Antes de usar un dataset

1. ¿Contiene datos personales?
2. ¿Tengo base legal?
3. ¿La finalidad está definida?
4. ¿Puedo minimizar?
5. ¿Necesito identificadores?
6. ¿Dónde lo almaceno?
7. ¿Quién accede?
8. ¿Cuánto tiempo lo conservo?
9. ¿Cómo lo elimino?

### En reportes

- Agrega cuando no necesites detalle.
- Evita mostrar identificadores.
- Aplica RLS.
- No exportes a canales no aprobados.
- Documenta la fuente.

---

## 12. Caso práctico

Un analista recibe una base de clientes con nombre, DNI, teléfono y correo para un análisis de churn.

**Acciones correctas:**

1. Verificar la base legal y la finalidad.
2. Solicitar solo las columnas necesarias (sin DNI).
3. Trabajar en un entorno aprobado.
4. No copiar a correo personal.
5. Aplicar acceso restringido.
6. Eliminar al terminar.
7. Documentar.

**Acciones incorrectas:**

- Subir la base a un servicio gratuito sin contrato.
- Compartir el CSV por WhatsApp.
- Usar datos reales en una prueba pública.
- Conservar la base indefinidamente.

---

## 13. Errores frecuentes

- Creer que el consentimiento es eterno.
- Usar datos para una finalidad distinta.
- No informar al titular.
- No tener canal de derechos.
- Compartir datos sin contrato.
- Confundir anonimización con seudonimización.
- Ignorar incidentes.
- No capacitar al equipo.
- Asumir que la nube resuelve el cumplimiento.
- Copiar datos reales a entornos de prueba.

---

## 14. Ejercicio

1. Identifica si un dataset del bootcamp contiene datos personales.
2. Clasifica las columnas por sensibilidad.
3. Propón una versión minimizada.
4. Define base legal y finalidad para un caso ficticio.
5. Diseña un canal de derechos.
6. Escribe un procedimiento de incidentes de 10 líneas.
7. Documenta limitaciones de tu análisis.

---

## 15. Referencias

- Congreso de la República del Perú. *Ley 29733*. <https://www.gob.pe/institucion/minjus/normas-legales/243470-29733>
- Ministerio de Justicia y Derechos Humanos. *D.S. 016-2024-JUS*. <https://www.gob.pe/minjus>
- Autoridad Nacional de Protección de Datos Personales. <https://www.gob.pe/anpd>
- Ministerio de Justicia. *Protección de datos personales*. <https://www.gob.pe/545-proteccion-de-datos-personales>

**Consultado:** 2026-12-12. **Aviso:** Orientación general; no sustituye asesoría legal.

---

**Volver:** [README.md](README.md) · **Siguiente:** [02-seguridad-gobernanza.md](02-seguridad-gobernanza.md)
