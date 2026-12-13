# Lección 01 — Tecnologías, componentes y mantenimiento

## Introducción y objetivos

Una impresora es un equipo electromecánico con partes que se desgastan, consumibles que se agotan y sensores que fallan. El soporte necesita reconocer qué tecnología tiene delante, qué componente produce cada síntoma y qué tareas puede hacer sin riesgo. Cambiar un tóner no es lo mismo que limpiar un fusor o intervenir un cabezal de inyección.

Al finalizar la lección, el estudiante podrá:

- Diferenciar impresoras láser, de inyección, térmicas, de matriz de puntos y multifuncionales.
- Identificar los componentes del recorrido del papel y del sistema de imagen.
- Explicar el funcionamiento del tóner, el tambor, el fusor y los cartuchos de tinta.
- Ejecutar mantenimiento preventivo y tareas de limpieza seguras.
- Detectar desgaste y decidir entre consumible, mantenimiento o reemplazo.
- Aplicar medidas de seguridad eléctrica, térmica y química.
- Documentar el estado del equipo con contadores y evidencias.

## 1. Tecnologías de impresión

### 1.1 Impresora láser

Una impresora láser forma la imagen con un haz de luz sobre un tambor fotoconductor, la revela con tóner y la fija al papel con calor y presión. Es la tecnología dominante en oficinas por velocidad, bajo costo por página y texto nítido.

Etapas del proceso:

1. **Carga:** el tambor recibe una carga electrostática uniforme.
2. **Exposición:** el láser dibuja la imagen y descarga las zonas que deben recibir tóner.
3. **Revelado:** el tóner se adhiere a las zonas cargadas.
4. **Transferencia:** el tóner pasa del tambor al papel mediante un rodillo de transferencia.
5. **Fusión:** el fusor aplica calor y presión para fijar el tóner.
6. **Limpieza:** se retira el tóner residual del tambor y se deposita en el contenedor de residuos.

```mermaid
flowchart LR
  L["Láser / LED"] --> D["Tambor fotoconductor"]
  T["Tóner"] --> D
  D -->|"Transferencia"| P["Papel"]
  P --> F["Fusor: calor y presión"]
  F --> S["Salida"]
  D --> W["Tóner residual"]
```

Ventajas: alta velocidad, texto preciso, costo por página bajo en volumen, tóner estable. Limitaciones: consume energía, el fusor tarda en calentar, el papel debe tener humedad controlada y la calidad fotográfica es inferior a una inyección de gama alta.

### 1.2 Impresora de inyección de tinta

La inyección expulsa gotas de tinta desde un cabezal. Puede ser térmica (calienta la tinta para formar una burbuja) o piezoeléctrica (deforma un cristal). Es habitual en equipos de fotografía, oficinas pequeñas y multifuncionales de bajo volumen.

Ventajas: calidad de color y fotografía, bajo consumo eléctrico, equipos compactos. Limitaciones: la tinta puede secarse si el equipo no se usa, el cabezal se obstruye, el costo por página puede ser alto y el papel satinado exige configuración específica.

Mantenimiento típico:

- Imprimir al menos una página de color con regularidad.
- Ejecutar el ciclo de limpieza del cabezal desde el panel o el software oficial.
- No dejar cartuchos fuera del equipo por periodos largos.
- Usar tinta original o compatible de proveedor confiable.
- Revisar derrames y limpiar con paño que no deje pelusa.

### 1.3 Impresora térmica

La impresión térmica se usa en recibos, etiquetas y logística. Hay dos variantes:

| Variante | Cómo imprime | Consumible | Uso |
|---|---|---|---|
| Térmica directa | Calienta el papel termosensible | Papel térmico | Recibos, tickets, etiquetas de corta vida |
| Transferencia térmica | Calienta una cinta y transfiere tinta | Cinta (ribbon) + papel | Etiquetas duraderas, códigos de barras |

El cabezal térmico es una línea de resistencias que se desgasta con el uso y con la abrasión del papel. La suciedad produce líneas blancas o etiquetas incompletas. Se limpia con alcohol isopropílico y un paño que no deje residuos, siempre con el equipo apagado y siguiendo el manual.

Limitaciones: la térmica directa se decolora con calor, luz o fricción; el papel debe almacenarse lejos de fuentes de calor. La transferencia térmica requiere cinta compatible y calibración de densidad.

### 1.4 Matriz de puntos

La matriz de puntos golpea una cinta entintada contra el papel. Sigue presente en facturación, formularios multicopia y entornos industriales. Es ruidosa y lenta, pero imprime copias físicas simultáneas y tolera papel continuo.

### 1.5 Multifuncional (MFP)

Una multifuncional integra impresión, escaneo, copia y, en algunos modelos, fax. Componentes adicionales:

- **ADF:** alimenta varias hojas para copiar o escanear.
- **Cristal de exposición:** superficie para una hoja o un libro.
- **Sensor CIS o CCD:** captura la imagen.
- **Dúplex:** imprime o escanea por ambas caras.
- **Bandejas:** entrada de papel y salida.
- **Panel de control:** configuración local y códigos de error.

Las multifuncionales concentran el mantenimiento: además del sistema de impresión, hay que limpiar cristal, rodillos del ADF y sensores de papel.

### 1.6 Comparación

| Criterio | Láser | Inyección | Térmica | Matriz de puntos |
|---|---|---|---|---|
| Uso principal | Oficina, texto, volumen | Color, fotografía, bajo volumen | Recibos, etiquetas | Formularios multicopia |
| Consumible | Tóner | Tinta | Papel térmico o cinta | Cinta |
| Velocidad | Alta | Media | Alta en recibos | Baja |
| Costo por página | Bajo en volumen | Variable | Bajo | Medio |
| Calidad de texto | Muy buena | Buena | Limitada | Básica |
| Mantenimiento | Fusor, tambor, rodillos | Cabezal, limpieza | Cabezal, calibración | Cinta, cabezal |
| Ruido | Medio | Bajo | Bajo | Alto |

## 2. Componentes y recorrido del papel

```mermaid
flowchart LR
  B["Bandeja"] --> R["Rodillo de arrastre"]
  R --> S["Separador"]
  S --> G["Guías y registro"]
  G --> T["Transferencia"]
  T --> F["Fusor"]
  F --> O["Salida"]
  G --> D["Dúplex"]
  D --> T
```

| Componente | Función | Síntoma de desgaste |
|---|---|---|
| Bandeja | Almacena el papel | Atascos por papel mal cargado |
| Rodillo de arrastre | Toma la hoja | No alimenta o alimenta varias hojas |
| Separador | Evita hojas múltiples | Doble alimentación |
| Guías | Alinean el papel | Desalineación, atascos |
| Sensor de papel | Detecta presencia | “Sin papel” con papel presente |
| Rodillo de transferencia | Pasa el tóner al papel | Imagen débil o fondo sucio |
| Fusor | Fija el tóner | Tóner que se borra, arrugas, ruido |
| Tambor / unidad de imagen | Forma la imagen | Líneas, fondo gris, puntos repetidos |
| Unidad láser | Exposición | Líneas blancas, imagen borrosa |
| Contenedor de residuos | Recoge tóner usado | Aviso de residuos lleno |
| ADF | Alimenta originales | Atascos y copias con líneas |
| Cristal | Apoyo del original | Manchas y líneas en copias |
| Formatter | Procesa el trabajo | Errores de lenguaje o memoria |
| Fuente de alimentación | Convierte energía | No enciende o reinicia |

## 3. Tóner, cartuchos y consumibles

### 3.1 Tóner

El tóner es un polvo fino compuesto por resina, pigmento y aditivos. Se comporta como un material particulado: no debe inhalarse ni dispersarse. Un cartucho de tóner puede incluir el depósito, el revelador y, en algunos modelos, el tambor.

Buenas prácticas:

- Agitar suavemente el cartucho solo si el fabricante lo indica; no golpearlo.
- No exponerlo a calor, humedad o luz directa.
- Instalarlo siguiendo las flechas y el manual del modelo.
- No tocar el tambor con los dedos ni dejarlo expuesto.
- Guardar el cartucho usado en la bolsa original para reciclaje.
- Limpiar derrames con paño seco o agua fría; nunca con agua caliente, porque fija el tóner.

### 3.2 Rendimiento y cobertura

El rendimiento de un cartucho se mide con normas como ISO/IEC 19752 para monocromo y ISO/IEC 19798 para color. El valor se basa en una cobertura de página concreta (habitualmente 5 %), no en el uso real. Una página con fotografías o gráficos consume mucho más tóner. No se debe prometer “X páginas” sin explicar la cobertura.

### 3.3 Cartuchos de tinta

- Instalar el cartucho correcto por color y modelo.
- Retirar la cinta protectora solo al instalar.
- No rellenar cartuchos fuera del procedimiento del fabricante.
- Ejecutar limpieza de cabezal cuando aparezcan líneas o espacios.
- Revisar la fecha de caducidad si el equipo estuvo almacenado.
- Reciclar según el programa del fabricante.

### 3.4 Original, compatible y remanufacturado

| Tipo | Ventaja | Riesgo |
|---|---|---|
| Original | Calidad y garantía del fabricante | Costo mayor |
| Compatible nuevo | Precio menor | Calidad variable, problemas de reconocimiento |
| Remanufacturado | Menor impacto ambiental | Desgaste del tambor, fugas, contadores alterados |

La decisión es de la organización, no del técnico. Si se usa compatible, se documenta el proveedor y se conserva una unidad original para diagnóstico. Una falla de calidad con consumible no original se prueba con uno original antes de intervenir el equipo.

## 4. Mantenimiento preventivo

El plan debe basarse en el manual del fabricante, el volumen mensual y el ambiente. No existe un intervalo único para todos los modelos.

| Frecuencia | Tarea | Criterio |
|---|---|---|
| Diaria | Revisar papel, bandeja y panel | Sin errores activos |
| Semanal | Limpiar exterior y cristal | Sin polvo ni marcas |
| Semanal | Revisar nivel de tóner o tinta | Consumible disponible |
| Mensual | Limpiar rodillos del ADF | Sin residuos de papel |
| Mensual | Ejecutar página de prueba | Calidad estable |
| Trimestral | Revisar contador y mantenimiento | Dentro del intervalo |
| Trimestral | Actualizar firmware si corresponde | Versión aprobada |
| Semestral | Revisar cables, regletas y ventilación | Sin daños ni sobrecalentamiento |
| Anual | Limpieza profunda o kit de mantenimiento | Según fabricante |

### 4.1 Limpieza del exterior y cristal

1. Apagar el equipo y desconectar si el manual lo indica.
2. Usar paño de microfibra ligeramente humedecido con agua o limpiador aprobado.
3. No rociar líquido directamente sobre el equipo.
4. Limpiar el cristal con movimiento uniforme y secarlo.
5. Revisar que no queden pelusas ni residuos.
6. Encender y hacer una copia de prueba.

### 4.2 Limpieza del ADF

1. Abrir la tapa del alimentador.
2. Limpiar los rodillos con paño humedecido; no usar alcohol si el fabricante lo prohíbe.
3. Revisar la almohadilla de separación.
4. Retirar restos de papel con pinzas, nunca con objetos metálicos.
5. Cerrar, encender y escanear una hoja con texto por ambas caras.

### 4.3 Rodillos de alimentación

Los rodillos se cargan de polvo de papel y pierden adherencia. Se limpian con paño humedecido o se sustituyen si están brillantes, agrietados o deformados. No se lubrican con aceites genéricos; solo el lubricante indicado por el fabricante.

### 4.4 Fusor y kits de mantenimiento

El fusor alcanza temperaturas altas. No se toca hasta que el equipo esté apagado y frío. Los kits incluyen fusor, rodillos y separadores; se cambian según el contador o el síntoma. Después del cambio se reinicia el contador de mantenimiento con el procedimiento del fabricante y se hace una prueba.

### 4.5 Contadores y estado

El contador de páginas se consulta en la página web del equipo (EWS), el panel o la herramienta del fabricante. Desde Windows se puede ver la cola y el estado, pero no siempre el contador real:

```powershell
Get-Printer | Select-Object Name, DriverName, PortName, Shared, Published
Get-CimInstance Win32_Printer | Select-Object Name, PortName, WorkOffline, Default
```

`WorkOffline` indica que Windows no enviará trabajos. `PortName` muestra el puerto asociado. Para el contador de páginas y consumibles, usar la interfaz del equipo; no se inventa un valor a partir del número de trabajos de Windows.

## 5. Gestión de consumibles

- Mantener un stock mínimo por modelo y sede.
- Registrar número de serie del cartucho y fecha de instalación.
- Revisar el rendimiento real con el contador, no solo con el aviso del equipo.
- Definir umbral de reposición antes de que el equipo se detenga.
- Centralizar compras para evitar modelos duplicados.
- Reciclar cartuchos y tóner con el programa del fabricante.
- No almacenar consumibles en lugares húmedos, calurosos o con luz directa.
- Documentar el costo por página cuando la organización lo solicite.

## 6. Seguridad e higiene

- **Térmica:** el fusor y la platina pueden quemar. Esperar el enfriamiento.
- **Eléctrica:** desconectar antes de limpiar; no usar agua cerca de conectores.
- **Química:** el tóner es irritante; evitar inhalación y contacto con ojos.
- **Láser:** no mirar el haz ni desmontar la unidad láser.
- **Ergonomía:** las multifuncionales pesan; mover entre dos personas o con ayuda.
- **ESD:** descargar estática antes de tocar placas o memorias.
- **Residuos:** seguir la normativa local para tóner, tinta y componentes electrónicos.
- **Datos:** antes de desechar una impresora con disco, borrar la configuración y los datos almacenados.

Limpieza de un derrame de tóner:

1. No usar agua caliente.
2. No usar una aspiradora doméstica; puede dispersar partículas.
3. Recoger con paño húmedo o aspiradora apta para tóner.
4. Lavar la piel con agua fría y jabón; no frotar.
5. Ventilar la zona.
6. Si hay exposición a los ojos o inhalación fuerte, buscar atención médica.

## 7. Procedimiento: cambio de tóner

**Objetivo:** sustituir el tóner sin dañar el tambor ni generar derrames.

1. Confirmar el modelo exacto y el consumible correcto.
2. Encender el equipo y abrir la tapa según el manual.
3. Retirar el cartucho usado con el asa; no tirar de piezas internas.
4. Colocar el usado en la bolsa de reciclaje.
5. Retirar protectores del nuevo cartucho.
6. Agitar suavemente si el fabricante lo indica.
7. Insertar hasta el clic, sin tocar el tambor.
8. Cerrar y esperar la calibración.
9. Imprimir una página de prueba y revisar calidad.
10. Registrar fecha, contador y número de cartucho.

**Errores:** forzar el cartucho, tocar el tambor, dejar restos de la cinta, no reiniciar el contador cuando corresponde, mezclar modelos.

## 8. Procedimiento: mantenimiento mensual de una multifuncional

1. Registrar contador inicial y avisos del panel.
2. Revisar papel y bandejas; retirar hojas arrugadas.
3. Limpiar cristal y ADF.
4. Revisar rodillos y separador.
5. Ejecutar página de prueba y una copia.
6. Revisar calidad: líneas, manchas, alineación y duplex.
7. Revisar tóner y contenedor de residuos.
8. Revisar cables y ventilación.
9. Actualizar firmware solo si hay una versión aprobada.
10. Registrar contador final, tareas y observaciones.

## 9. Diagnóstico de problemas de mantenimiento

| Síntoma | Causa probable | Comprobación | Acción |
|---|---|---|---|
| Atasco en bandeja | Papel húmedo, rodillo sucio, guías mal puestas | Inspeccionar recorrido | Cambiar papel, limpiar rodillo, ajustar guías |
| Varias hojas a la vez | Separador desgastado | Probar con papel nuevo | Sustituir separador |
| Tóner se borra | Fusor frío o presión baja | Página de prueba | Revisar fusor y configuración de papel |
| Fondo gris | Tambor o revelador | Contador y muestras | Mantenimiento o reemplazo |
| Líneas blancas | Láser, tambor o tóner | Patrón repetido | Limpiar o sustituir unidad |
| Manchas de tóner | Derrame o rodillo sucio | Inspección visual | Limpiar según manual |
| Copias con líneas | Cristal o ADF sucio | Limpiar y repetir | Limpieza o sustitución |
| Aviso de residuos | Contenedor lleno | Panel/EWS | Vaciar o sustituir |
| No alimenta | Rodillo gastado | Prueba con bandeja manual | Sustituir rodillo |
| Ruido en fusor | Rodamiento o fusor desgastado | Escuchar y revisar | Escalar a servicio técnico |

## 10. Buenas prácticas

- Mantener una ficha por equipo con modelo, serie, IP, contador y consumibles.
- Usar siempre el driver y el firmware del fabricante.
- No mezclar papel de distintos gramajes en la misma bandeja.
- Almacenar papel en lugar seco, sobre pallet o estante, no en el suelo.
- No reutilizar papel arrugado o con grapas.
- Revisar el estado del equipo antes de un evento o cierre de mes.
- Programar el mantenimiento en horario de baja demanda.
- Documentar cada cambio de consumible y cada reparación.
- Reemplazar equipos cuyo costo de reparación supere el valor residual.

## 11. Errores que debe evitar un profesional

- Abrir el fusor sin esperar a que enfríe.
- Usar aspiradora doméstica para tóner.
- Limpiar el tambor con alcohol o paños abrasivos.
- Forzar un cartucho que no corresponde.
- Ignorar un aviso de mantenimiento hasta que el equipo se detiene.
- Cambiar el tóner sin revisar si el problema es del fusor.
- Guardar papel en un ambiente húmedo y culpar a la impresora.
- Tirar una impresora con disco sin borrar datos.
- Comprar consumibles sin verificar el modelo exacto.

## 12. Ejemplo práctico guiado

**Caso:** la multifuncional de recepción imprime con una línea blanca vertical y las copias tienen manchas.

1. Registrar el síntoma y el contador.
2. Imprimir la página de estado desde el panel.
3. Revisar si la línea aparece en la página interna: si aparece, es del motor de impresión; si no, es del escaneo.
4. Limpiar el cristal y el ADF; repetir una copia.
5. Revisar el tóner y el tambor; buscar residuos o rayas.
6. Si el defecto persiste en la página interna, escalar a mantenimiento.
7. Documentar modelo, contador, consumible y evidencia.
8. Programar la sustitución del tambor o del kit si el fabricante lo indica.

**Resultado esperado:** se distingue un problema de impresión de uno de escaneo antes de cambiar piezas.

## 13. Preguntas de repaso

1. ¿Cuáles son las etapas del proceso láser?
2. ¿Qué diferencia hay entre térmica directa y transferencia térmica?
3. ¿Por qué el rendimiento del tóner se mide con una cobertura del 5 %?
4. ¿Qué componente fija el tóner al papel?
5. ¿Cómo se limpia un derrame de tóner?
6. ¿Qué tareas incluye el mantenimiento mensual de una multifuncional?
7. ¿Cuándo se reemplaza un rodillo de alimentación?
8. ¿Qué riesgo tiene un cartucho remanufacturado?
9. ¿Dónde se consulta el contador real de páginas?
10. ¿Qué se revisa antes de desechar una impresora?

## 14. Referencias

- [Administración de impresión en Windows](https://learn.microsoft.com/en-us/troubleshoot/windows-server/printing/printing-overview) — Documentación oficial. Consultado: 2026-12-11.
- [Print Spooler](https://learn.microsoft.com/en-us/windows/win32/printdocs/print-spooler) — Documentación oficial. Consultado: 2026-12-11.
- [Get-Printer](https://learn.microsoft.com/powershell/module/printmanagement/get-printer) — Documentación oficial. Consultado: 2026-12-11.
- [Get-CimInstance Win32_Printer](https://learn.microsoft.com/windows/win32/cimwin32prov/win32-printer) — Documentación oficial. Consultado: 2026-12-11.
- [ISO/IEC 19752: rendimiento de tóner monocromo](https://www.iso.org/standard/39068.html) — Documentación de la norma. Consultado: 2026-12-11.
- [ISO/IEC 19798: rendimiento de tóner color](https://www.iso.org/standard/64668.html) — Documentación de la norma. Consultado: 2026-12-11.
- [Windows Imaging Component y escaneo](https://learn.microsoft.com/windows/win32/wia/-wia-startpage) — Documentación oficial. Consultado: 2026-12-11.
