# Checklist — Publicación del portafolio

**Uso:** revisa esta lista antes de publicar el repositorio, postular a una vacante o presentar el caso en una entrevista.
**Proyecto:** 07 — Caso final Andes Retail.
**Fecha de referencia:** 2026-12-12.

---

## 1. Contenido del repositorio

- [ ] El README raíz explica qué es el bootcamp, para quién es y cómo se navega.
- [ ] Los siete proyectos tienen README propio y se puede ejecutar su código.
- [ ] Cada proyecto incluye SQL, Python, informe y salidas.
- [ ] Las cifras de los informes coinciden con las salidas del código.
- [ ] No hay archivos vacíos, marcadores de pendiente ni secciones sin terminar.
- [ ] No hay credenciales, tokens, contraseñas ni rutas personales.
- [ ] No hay datos personales reales ni capturas de sistemas corporativos.
- [ ] Los datos sintéticos están declarados como tales.

## 2. Código

- [ ] Los scripts se ejecutan desde la raíz con los comandos documentados.
- [ ] Las dependencias están en `requirements.txt` con versiones compatibles.
- [ ] El código valida totales y falla si no reconcilian.
- [ ] No hay rutas absolutas de tu máquina.
- [ ] Los nombres de archivos y columnas son consistentes.
- [ ] Los comentarios explican el porqué, no solo el qué.
- [ ] No se suben bases SQLite, `.pbix`, entornos virtuales ni archivos temporales.
- [ ] El `.gitignore` cubre `output/` si las salidas se regeneran, o las salidas están versionadas a propósito.

## 3. Informes

- [ ] Cada informe tiene resumen ejecutivo, método, hallazgos, recomendaciones y limitaciones.
- [ ] Los hallazgos incluyen cifras verificables.
- [ ] Las recomendaciones tienen responsable, indicador y plazo.
- [ ] Las limitaciones son visibles, no están escondidas al final.
- [ ] Se distingue dato, interpretación y recomendación.
- [ ] No se presentan escenarios como certezas.
- [ ] No se atribuye causalidad a datos observacionales.
- [ ] El informe se entiende sin leer el código.

## 4. Visualizaciones y tablero

- [ ] Las capturas son reales, tomadas de tu propio tablero.
- [ ] No hay imágenes inventadas, editadas para simular resultados ni mockups presentados como reales.
- [ ] Cada página tiene un mensaje y un título con conclusión.
- [ ] Los ejes no están truncados de forma engañosa.
- [ ] Los colores no dependen solo de rojo/verde.
- [ ] Las fuentes y fechas de corte son visibles.
- [ ] Las limitaciones aparecen en el tablero.
- [ ] El tablero se puede abrir o reconstruir con las instrucciones.

## 5. Git y GitHub

- [ ] El repositorio tiene un nombre claro, por ejemplo `analisis-datos-portafolio`.
- [ ] La descripción del repositorio explica el contenido en una frase.
- [ ] Hay commits con mensajes descriptivos, no `update` o `final`.
- [ ] El historial no contiene datos sensibles.
- [ ] El README se ve correctamente en GitHub (tablas, enlaces, imágenes).
- [ ] Los enlaces relativos funcionan.
- [ ] Hay una licencia o una nota de uso educativo.
- [ ] El repositorio está público o accesible para el reclutador.

## 6. CV y LinkedIn

- [ ] El CV menciona los proyectos con resultados, no solo herramientas.
- [ ] Cada viñeta se puede defender en una entrevista.
- [ ] Las cifras del CV coinciden con el repositorio.
- [ ] LinkedIn enlaza al repositorio y al caso principal.
- [ ] La publicación cuenta una lección o decisión, no solo "terminé un curso".
- [ ] No se exagera el nivel: junior es junior.
- [ ] Se indica que los datos son sintéticos cuando corresponde.

## 7. Presentación

- [ ] Existe una versión de 60 segundos.
- [ ] Existe una versión de 5 minutos.
- [ ] Existe una versión de 10 minutos.
- [ ] La narrativa sigue: contexto → pregunta → evidencia → interpretación → decisión → límite.
- [ ] Las preguntas difíciles están ensayadas.
- [ ] Hay una respuesta honesta para "¿qué no pudiste concluir?".
- [ ] Se puede dibujar el modelo estrella en una hoja.
- [ ] Se puede explicar una consulta SQL con funciones de ventana.
- [ ] Se puede explicar una validación en Python.
- [ ] Se puede explicar RLS y sus límites.

## 8. Revisión final de calidad

| Control | Estado | Evidencia |
|---|---|---|
| Totales de ventas reconciliados | | `S/ 40 550 916,45` |
| Totales de margen reconciliados | | `S/ 14 007 125,30` |
| Controles del modelo BI | | 12/12 |
| Incidencias estructurales | | 0 |
| Enlaces del repositorio | | Verificador sin errores |
| Codificación UTF-8 sin BOM | | Verificador |
| Datos sintéticos declarados | | README e informes |
| Sin credenciales | | Búsqueda manual |

---

## 9. Errores que debes evitar

1. **Presentar datos sintéticos como reales.** Es la falta más grave.
2. **Inventar capturas o resultados.** Se detecta en la primera pregunta.
3. **Ocultar limitaciones.** Un límite declarado suma credibilidad; uno oculto la destruye.
4. **Inflar el CV.** Si no puedes defenderlo, no lo escribas.
5. **Subir archivos pesados o bases locales.** Usa `.gitignore`.
6. **Mezclar años incompletos.** Compara YTD con YTD.
7. **Promediar promedios.** Calcula ratios sobre totales.
8. **Confundir margen bruto con utilidad.** Declara qué incluye cada métrica.
9. **Atribuir causalidad a campañas.** La atribución declarada no es un experimento.
10. **Publicar sin revisar enlaces.** Un README con enlaces rotos resta.

---

## 10. Después de publicar

- [ ] Comparte el enlace con una persona de confianza y pide que repita tu conclusión.
- [ ] Revisa el repositorio en una ventana de incógnito.
- [ ] Comprueba que el README se entiende sin contexto oral.
- [ ] Actualiza el portafolio cuando mejores un proyecto.
- [ ] Registra las preguntas de entrevista que no supiste responder y prepáralas.
- [ ] Repite el ciclo con cada nueva versión.

---

**Volver:** [README del proyecto](../README.md) · **Informe:** [informe-final.md](informe-final.md) · **Presentación:** [presentacion.md](presentacion.md) · **Defensa:** [defensa-entrevista.md](defensa-entrevista.md)
