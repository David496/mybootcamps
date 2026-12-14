# Seguridad y gobernanza en la práctica

> La seguridad no es un producto que se compra: es un conjunto de decisiones que se aplican todos los días. La gobernanza es lo que hace que esas decisiones sean consistentes.

---

## 1. Inventario de datos

### Qué registrar

| Campo | Ejemplo |
|---|---|
| Nombre | `clientes` |
| Descripción | Maestro de clientes |
| Dueño | Gerencia comercial |
| Custodio | Equipo de datos |
| Clasificación | Confidencial |
| Contiene datos personales | Sí |
| Base legal | Contrato / consentimiento |
| Retención | 5 años |
| Ubicación | PostgreSQL producción |
| Acceso | Rol `analistas_comercial` |
| Actualización | Diaria |

Sin inventario no hay gobierno. No puedes proteger lo que no sabes que tienes.

---

## 2. Roles y responsabilidades

### Dueño del dato

- Decide quién accede.
- Define finalidad.
- Aprueba cambios.
- Asume el riesgo de negocio.

### Custodio

- Administra la plataforma.
- Aplica controles.
- Gestiona respaldos.
- Monitorea.

### Steward

- Define estándares.
- Documenta.
- Resuelve calidad.
- Facilita el uso.

### Usuario

- Usa según política.
- Reporta incidentes.
- No comparte sin autorización.

### RACI

| Actividad | Dueño | Custodio | Steward | Usuario |
|---|---|---|---|---|
| Definir política | A | C | C | I |
| Aplicar acceso | A | R | I | I |
| Documentar | I | C | R | I |
| Reportar incidente | I | R | C | R |

A = aprueba, R = responsable, C = consultado, I = informado.

---

## 3. Clasificación y etiquetado

### Niveles

1. **Público:** sin restricción.
2. **Interno:** solo empleados.
3. **Confidencial:** need-to-know.
4. **Restringido:** datos sensibles o regulados.

### Etiquetas

- En catálogo.
- En el nombre de la tabla o columna cuando sea posible.
- En el reporte.
- En el contrato del proveedor.

La clasificación debe traducirse en controles, no quedarse en una hoja.

---

## 4. Control de acceso

### Principios

- Mínimo privilegio.
- Need-to-know.
- Separación de funciones.
- Revisión periódica.
- Revocación al salir.

### Implementación

- Roles, no permisos individuales.
- Grupos de Entra ID/AD.
- RLS en BI.
- Acceso a tablas, no a bases completas.
- MFA.
- Cuentas de servicio separadas.

```sql
-- PostgreSQL: rol de solo lectura
CREATE ROLE analista_lectura;
GRANT CONNECT ON DATABASE bootcamp_datos TO analista_lectura;
GRANT USAGE ON SCHEMA marts TO analista_lectura;
GRANT SELECT ON ALL TABLES IN SCHEMA marts TO analista_lectura;
ALTER DEFAULT PRIVILEGES IN SCHEMA marts
GRANT SELECT ON TABLES TO analista_lectura;
```

### Revisión

- Trimestral para roles críticos.
- Al cambiar de puesto.
- Al salir de la empresa.
- Ante incidentes.

---

## 5. Seguridad técnica

- Cifrado en tránsito (TLS).
- Cifrado en reposo.
- Gestión de secretos (Key Vault, Secrets Manager).
- Parches.
- Respaldos probados.
- Registro de auditoría.
- Segmentación de red.
- Firewall.
- Monitoreo.

### Secretos

Nunca en:

- Código.
- Notebooks.
- Repositorios.
- Mensajes.
- Hojas de cálculo.

Sí en:

- Variables de entorno.
- Secret manager.
- Conexiones gestionadas.

---

## 6. Calidad y linaje como gobierno

- Diccionario de datos.
- Definiciones de métricas.
- Dueño de cada KPI.
- Tests de calidad.
- Linaje documentado.
- Versionado de transformaciones.

Un número sin dueño ni definición no es confiable.

---

## 7. Retención y eliminación

### Preguntas

1. ¿Cuánto tiempo necesito el dato?
2. ¿Hay obligación legal de conservarlo?
3. ¿Cómo lo elimino?
4. ¿Cómo garantizo que se eliminó de respaldos?
5. ¿Quién autoriza?

### Buenas prácticas

- Política de retención por tipo.
- Eliminación programada.
- Registro de eliminación.
- Revisión de respaldos.
- No conservar "por si acaso".

---

## 8. Incidentes

### Tipos

- Acceso no autorizado.
- Pérdida de dispositivo.
- Envío a destinatario equivocado.
- Ransomware.
- Exposición de credenciales.
- Reporte con datos excesivos.

### Respuesta

```text
1. Detectar
2. Contener
3. Evaluar alcance
4. Notificar
5. Erradicar
6. Recuperar
7. Documentar
8. Aprender
```

### Evidencia

- Logs.
- Correos.
- Capturas.
- Cronología.
- Personas involucradas.

No borres evidencia.

---

## 9. Terceros y nube

- Evaluar seguridad del proveedor.
- Contrato con cláusulas de datos.
- Ubicación de los datos.
- Subencargados.
- Certificaciones.
- Plan de salida.
- Auditoría.

La responsabilidad no se transfiere por usar la nube. El proveedor protege la infraestructura; tú proteges los datos y accesos.

---

## 10. Cultura

- Capacitación periódica.
- Simulaciones de phishing.
- Canal de reporte.
- Sin represalias por reportar.
- Ejemplos reales.
- Liderazgo visible.

La seguridad falla más por personas que por tecnología.

---

## 11. Plan básico de gobierno

| Componente | Acción | Plazo |
|---|---|---|
| Inventario | Registrar tablas críticas | 1 mes |
| Dueños | Asignar por dominio | 1 mes |
| Clasificación | Etiquetar | 2 meses |
| Accesos | Revisar roles | 2 meses |
| Calidad | Tests en marts | 3 meses |
| Retención | Política | 3 meses |
| Incidentes | Procedimiento | 2 meses |
| Capacitación | Sesión | 3 meses |

---

## 12. Ejercicio

1. Inventaria cinco tablas del bootcamp.
2. Clasifícalas.
3. Asigna dueño y custodio.
4. Diseña roles de acceso.
5. Define retención.
6. Escribe un procedimiento de incidentes.
7. Revisa un reporte y elimina columnas innecesarias.
8. Documenta el plan.

---

## 13. Referencias

- DAMA International. *DAMA-DMBOK*.
- NIST. *Cybersecurity Framework*. <https://www.nist.gov/cyberframework>
- NIST. *Privacy Framework*. <https://www.nist.gov/privacy-framework>
- Microsoft Learn. *Purview*. <https://learn.microsoft.com/en-us/purview/>
- PostgreSQL. *GRANT*. <https://www.postgresql.org/docs/current/sql-grant.html>
- Autoridad Nacional de Protección de Datos Personales. <https://www.gob.pe/anpd>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Anterior:** [01-marco-legal-peru.md](01-marco-legal-peru.md) · **Siguiente:** [03-etica-sesgos.md](03-etica-sesgos.md)
