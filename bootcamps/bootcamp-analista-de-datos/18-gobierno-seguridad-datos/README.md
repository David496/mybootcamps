# Módulo 18 — Gobierno, seguridad y ética de datos

> Los datos son un activo y un riesgo. Gobierno no es burocracia: es saber qué datos tienes, quién puede usarlos, para qué y durante cuánto tiempo.

---

## 1. Introducción

Toda empresa que analiza datos enfrenta preguntas difíciles: ¿quién es dueño de esta tabla?, ¿puedo cruzar estas fuentes?, ¿cuánto tiempo conservo estos datos?, ¿qué hago si encuentro un acceso indebido?, ¿cómo evito que un reporte exponga información personal?

Este módulo enseña los fundamentos de gobierno, seguridad y ética con enfoque peruano. No forma abogados ni auditores: forma analistas que reconocen riesgos, aplican controles básicos y saben cuándo escalar.

## 2. Objetivos de aprendizaje

1. Explicar qué es gobierno de datos y por qué importa.
2. Identificar roles: dueño, custodio, steward, usuario.
3. Clasificar datos por sensibilidad.
4. Conocer la Ley 29733 y su Reglamento (D.S. 016-2024-JUS).
5. Aplicar minimización, finalidad y consentimiento.
6. Diseñar controles de acceso y mínimo privilegio.
7. Reconocer riesgos de seguridad y respuesta a incidentes.
8. Detectar sesgos y usos discriminatorios.
9. Documentar linaje, calidad y retención.
10. Elaborar un plan básico de gobierno.
11. Comunicar riesgos sin alarmismo.
12. Distinguir asesoría legal de orientación general.

## 3. Importancia profesional

En una entrevista pueden pedirte:

- "¿Qué harías si encuentras datos personales en un dataset de prueba?"
- "¿Quién puede ver este reporte?"
- "¿Cuánto tiempo conservas los datos?"
- "¿Qué es minimización?"
- "¿Cómo evitas que un analista vea datos de otra región?"
- "¿Qué es un incidente de datos?"

Un analista que cuida la información es confiable. Uno que comparte un CSV con datos de clientes por correo es un riesgo.

## 4. Conocimientos previos

- Módulo 06: calidad de datos.
- Módulo 07: RLS.
- Módulo 12: modelado.
- Módulo 17: cloud.

## 5. Mapa del módulo

| Archivo | Contenido |
|---|---|
| [01-marco-legal-peru.md](01-marco-legal-peru.md) | Ley 29733, reglamento, derechos, obligaciones, ANPD |
| [02-seguridad-gobernanza.md](02-seguridad-gobernanza.md) | Roles, clasificación, accesos, incidentes, retención |
| [03-etica-sesgos.md](03-etica-sesgos.md) | Sesgos, equidad, transparencia, uso responsable |

## 6. Desarrollo conceptual

### 6.1 Gobierno de datos

Conjunto de políticas, roles, procesos y métricas para que los datos sean:

- Confiables.
- Descubribles.
- Seguros.
- Consistentes.
- Usados con propósito.

### 6.2 Roles

| Rol | Responsabilidad |
|---|---|
| Dueño (owner) | Decide sobre el dato y su uso |
| Custodio (custodian) | Administra la plataforma y accesos |
| Steward | Define estándares y calidad |
| Usuario | Usa según políticas |
| Oficial de privacidad | Cumplimiento legal |
| Seguridad | Controles técnicos |

En empresas pequeñas, una persona cumple varios roles. Lo importante es que estén asignados.

### 6.3 Clasificación

| Nivel | Ejemplo | Control |
|---|---|---|
| Público | Catálogo de productos | Libre |
| Interno | Ventas agregadas | Autenticación |
| Confidencial | Contratos, márgenes | Acceso restringido |
| Sensible | Datos personales, salud, finanzas | Cifrado, minimización, auditoría |

### 6.4 Calidad y linaje

El gobierno incluye:

- Diccionario de datos.
- Dueño de cada tabla.
- Linaje.
- Reglas de calidad.
- Versionado.
- Glosario de métricas.

### 6.5 Privacidad

Principios:

- Legalidad.
- Consentimiento.
- Finalidad.
- Proporcionalidad.
- Calidad.
- Seguridad.
- Disposición.

### 6.6 Seguridad

- Autenticación.
- Autorización.
- Cifrado.
- Auditoría.
- Respaldos.
- Gestión de vulnerabilidades.
- Respuesta a incidentes.

### 6.7 Ética

- No usar datos para fines no consentidos.
- No discriminar.
- No ocultar limitaciones.
- No manipular visualizaciones.
- No presentar datos sintéticos como reales.
- Respetar la dignidad de las personas.

## 7. Funcionamiento interno

El gobierno funciona cuando:

1. Hay inventario de datos.
2. Cada dato tiene dueño.
3. Hay políticas claras.
4. Los accesos se aplican técnicamente.
5. Se monitorea el cumplimiento.
6. Se revisa periódicamente.

Sin aplicación técnica, las políticas son documentos muertos. Sin políticas, los controles son arbitrarios.

## 8. Herramientas

- Catálogos: Purview, DataHub, Collibra, Alation.
- Calidad: Great Expectations, dbt tests.
- Seguridad: IAM, Key Vault, cifrado.
- BI: RLS, permisos.
- Documentación: Git, wikis.
- Privacidad: registros de tratamiento, evaluaciones de impacto.

## 9. Caso empresarial

Comercial Andina quiere compartir un tablero de clientes con el equipo comercial. El tablero incluye nombre, RUC, correo, teléfono y ventas.

**Riesgos:**

- Exposición de datos personales.
- Acceso de vendedores de otras zonas.
- Uso para fines no previstos.
- Retención indefinida.

**Plan:**

1. Clasificar el tablero como confidencial.
2. Minimizar columnas (sin teléfono ni correo).
3. Aplicar RLS por zona.
4. Definir dueño y finalidad.
5. Registrar acceso.
6. Revisar trimestralmente.
7. Documentar base legal.

## 10. Procedimiento paso a paso

1. Inventariar datos.
2. Clasificar.
3. Asignar dueños.
4. Definir políticas.
5. Aplicar controles técnicos.
6. Documentar linaje.
7. Capacitar.
8. Monitorear.
9. Revisar.
10. Mejorar.

## 11. Buenas prácticas

- Minimiza datos.
- Aplica mínimo privilegio.
- Documenta la finalidad.
- Revisa accesos.
- Cifra datos sensibles.
- Audita.
- Ten plan de incidentes.
- Capacita al equipo.
- No compartas por canales no aprobados.
- Escala dudas legales.

## 12. Errores frecuentes

- Compartir datos personales en Excel por correo.
- Usar datos reales en pruebas.
- Dar acceso global "para avanzar".
- No documentar el origen.
- Conservar datos para siempre.
- Ignorar sesgos.
- Presentar resultados sin limitaciones.
- No tener plan de incidentes.
- Confundir anonimización con seudonimización.
- Asumir que la nube es segura por defecto.

## 13. Limitaciones

Este módulo es orientación general, no asesoría legal. La aplicación de la Ley 29733 depende del caso, del tipo de datos y de la actividad. Consulta al oficial de privacidad o a un especialista. Las herramientas y normativas cambian; verifica la fuente oficial.

## 14. Documentación

Incluye:

- Inventario.
- Clasificación.
- Dueños.
- Políticas.
- Base legal.
- Controles.
- Incidentes.
- Retención.
- Revisiones.

## 15. Glosario

**Gobierno de datos, dueño, custodio, steward, clasificación, dato personal, dato sensible, consentimiento, finalidad, minimización, seudonimización, anonimización, RLS, cifrado, auditoría, incidente, retención, linaje, ANPD, Ley 29733.**

## 16. Referencias

- Congreso de la República del Perú. *Ley 29733*. <https://www.gob.pe/institucion/minjus/normas-legales/243470-29733>
- Ministerio de Justicia y Derechos Humanos. *Reglamento D.S. 016-2024-JUS*. <https://www.gob.pe/minjus>
- Autoridad Nacional de Protección de Datos Personales. <https://www.gob.pe/anpd>
- Microsoft Learn. *Microsoft Purview*. <https://learn.microsoft.com/en-us/purview/>
- NIST. *Cybersecurity Framework*. <https://www.nist.gov/cyberframework>
- DAMA International. *DAMA-DMBOK*.

**Consultado:** 2026-12-12.

---

**Siguiente:** [01-marco-legal-peru.md](01-marco-legal-peru.md) · **Volver:** [README](../README.md)
