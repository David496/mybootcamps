# Percepción visual, diseño y elección de gráficos

> El mejor gráfico no es el más bonito: es el que permite responder la pregunta correcta con el menor esfuerzo cognitivo.

## Qué es la percepción visual aplicada a datos

La percepción visual es el proceso por el cual el cerebro interpreta formas, posiciones, colores y tamaños. En visualización de datos no basta con que un valor esté presente: hay que hacerlo **visible y comparable**. Un gráfico es una traducción de números a propiedades visuales. Si la traducción destruye la proporción, oculta la variación o exige demasiada memoria, el lector llega a una conclusión distinta de la que los datos sostienen.

El diseño de visualizaciones combina tres capas. La primera es la **codificación**: qué variable se asigna a qué canal visual. La segunda es la **composición**: cómo se ordenan, agrupan y jerarquizan los elementos. La tercera es la **interpretación**: qué historia se cuenta y qué evidencia se destaca. Las tres deben estar alineadas con la decisión que se busca facilitar.

## Para qué sirve

Sirve para reducir la distancia entre un dato y una acción. Un gerente no necesita ver 6,500 filas de ventas; necesita saber si el margen está bajo presión, qué categoría lo explica y qué decisión puede tomar. La visualización cumple esa función cuando:

- Hace comparables valores que de otro modo requerirían cálculo mental.
- Muestra tendencias y patrones que una tabla oculta.
- Dirige la atención a lo importante sin ocultar el contexto.
- Permite detectar anomalías, valores atípicos y cambios de régimen.
- Facilita una conversación informada entre áreas.

No sirve para impresionar, para llenar una diapositiva ni para demostrar que se sabe usar una herramienta. Un gráfico que no cambia una decisión ni mejora una comprensión es decoración costosa.

## Cómo funciona la lectura de un gráfico

### Atributos preatentivos

El sistema visual detecta ciertas propiedades antes de la atención consciente: posición, longitud, tamaño, orientación, color, intensidad y forma. Se llaman atributos preatentivos porque permiten encontrar un elemento distinto en milisegundos. El diseñador puede usarlos para guiar la mirada, pero también puede generar distracciones involuntarias.

| Atributo | Uso recomendado | Precaución |
|---|---|---|
| Posición | Comparar magnitudes con precisión | Evitar posiciones no alineadas |
| Longitud | Barras y series temporales | Empezar en cero |
| Color (tono) | Distinguir categorías | Máximo 6-8 categorías; no usar solo color |
| Intensidad | Mostrar magnitud o densidad | Usar escalas ordenadas y perceptualmente uniformes |
| Tamaño | Énfasis o volumen | El área se percibe con error; etiquetar |
| Forma | Diferenciar pocas series | No usar formas demasiado similares |
| Orientación | Tendencias o pendientes | Reservar para casos específicos |

La jerarquía de precisión de Cleveland y McGill establece que las personas comparan mejor posiciones sobre una escala común que longitudes, y mejor longitudes que ángulos, áreas o colores. De ahí que las barras sean superiores a los pasteles para comparar valores, y que las líneas sean superiores a las áreas para leer tendencias.

### Principios de la Gestalt

La Gestalt describe cómo agrupamos lo que vemos. Aplicada a tableros:

- **Proximidad**: elementos cercanos se perciben como relacionados. Úsala para agrupar KPIs de una misma área.
- **Similitud**: elementos con el mismo color o forma se perciben como una categoría. No cambies el color de una serie a mitad del tablero.
- **Continuidad**: el ojo sigue líneas y alineaciones. Una línea de tiempo debe fluir de izquierda a derecha.
- **Cierre**: el cerebro completa formas incompletas. Un borde innecesario puede eliminarse sin perder estructura.
- **Conexión**: una línea que une dos elementos sugiere relación. Úsala solo cuando exista una relación real.
- **Figura-fondo**: el contraste entre datos y fondo debe ser suficiente para que los datos sean la figura, no el fondo.

## Elección del gráfico

La pregunta manda. Antes de elegir un visual, conviene clasificar la variable: ¿es categórica o numérica?, ¿es temporal?, ¿es parte de un todo?, ¿se busca una relación o una distribución? El siguiente árbol resume la decisión:

```mermaid
flowchart TD
    A{¿Qué se quiere mostrar?} --> B[Comparación entre categorías]
    A --> C[Tendencia en el tiempo]
    A --> D[Composición de un total]
    A --> E[Distribución]
    A --> F[Relación entre variables]
    A --> G[Ubicación geográfica]
    B --> B1[Barras horizontales ordenadas]
    C --> C1[Línea o área]
    D --> D1[Barra apilada 100% o tabla]
    E --> E1[Histograma o box plot]
    F --> F1[Dispersión]
    G --> G1[Mapa coroplético o de puntos]
```

| Pregunta | Visual | Por qué | Evitar |
|---|---|---|---|
| ¿Qué categoría vende más? | Barras horizontales ordenadas | Longitud comparable y etiquetas legibles | Pastel 3D |
| ¿Cómo evoluciona el ingreso? | Línea mensual | Continuidad temporal | Barras con 36 periodos |
| ¿Cómo se compone el ingreso? | Barra apilada 100% | Proporción visible | Pastel con 8 porciones |
| ¿Cómo se distribuyen los tickets? | Histograma | Forma de la distribución | Solo el promedio |
| ¿Precio y cantidad se relacionan? | Dispersión | Muestra relación y outliers | Línea de promedios |
| ¿Dónde se concentra la venta? | Mapa de puntos o coroplético | Patrón geográfico | Mapa con arcoíris |
| ¿Dónde se pierde el embudo? | Embudo o barras por etapa | Magnitud y caída entre etapas | Diagrama sin cifras |

## Ejemplos de gráficos malos y buenos

### Ejemplo 1: pastel 3D vs barras ordenadas

Un tablero muestra la venta por categoría con un pastel 3D y una porción explotada. La perspectiva hace que la porción delantera parezca más grande; la leyenda obliga a ir y volver entre color y nombre; los valores no están etiquetados. El lector no puede comparar Tecnología (43.0%) con Mobiliario (32.9%) sin esfuerzo.

La versión correcta es una barra horizontal ordenada de mayor a menor, con el valor al final de cada barra y una línea de referencia en el total. Si además se quiere explicar el margen, se puede usar un segundo gráfico de barras de margen porcentual, porque la pregunta cambió. Un solo gráfico no debe responder dos preguntas distintas.

### Ejemplo 2: eje truncado

Dos categorías tienen 34.5% y 35.2% de margen. Si el eje Y comienza en 34%, la primera ocupa 42% de la altura y la segunda 100%. La diferencia real es de 0.7 puntos porcentuales, pero visualmente parece que la segunda es 2.4 veces la primera. En barras, el eje debe empezar en cero. En líneas, un eje truncado puede ser aceptable si se señala con una ruptura visible y el texto lo explica; aun así, es preferible mostrar el cero cuando la variación es pequeña.

### Ejemplo 3: doble eje engañoso

Un gráfico superpone ventas en soles (eje izquierdo) y margen porcentual (eje derecho). Al mover la escala del segundo eje, se puede hacer que las líneas se crucen en cualquier punto. El lector interpreta el cruce como un evento de negocio, pero solo es una decisión arbitraria de escala. Si se necesitan ambas métricas, usar dos paneles apilados con el mismo eje temporal. La comparación visual debe ser honesta.

### Ejemplo 4: arcoíris secuencial

Un mapa de ventas por departamento usa rojo, amarillo, verde y azul sin orden. El color no comunica magnitud y las personas con daltonismo no pueden distinguir algunas combinaciones. Para una variable continua conviene una escala secuencial perceptualmente uniforme (por ejemplo, viridis) o una divergente con punto neutro si hay valores positivos y negativos.

### Ejemplo 5: demasiadas series

Un gráfico de líneas con 24 productos y 12 colores se convierte en una maraña. La solución no es agrandar la leyenda: es elegir las series relevantes, agrupar el resto en “Otros” o usar small multiples. La visualización debe priorizar; no tiene que mostrarlo todo.

## Color con propósito

El color cumple tres funciones: distinguir categorías, codificar magnitud y dirigir atención. No debería cumplir las tres a la vez en el mismo gráfico. Una paleta categórica necesita colores distinguibles y estables; una secuencial necesita variación ordenada de luminosidad; una divergente necesita dos polos y un centro neutro.

La paleta de Okabe-Ito es una opción segura para categorías porque evita combinaciones problemáticas para daltonismo: `#0072B2`, `#E69F00`, `#009E73`, `#CC79A7`, `#56B4E9`, `#D55E00`, `#F0E442`, `#000000`. No es obligatorio usarla, pero sí verificar que los colores sean distinguibles en escala de grises y con simuladores de daltonismo.

El contraste se calcula con la luminancia relativa. La fórmula de WCAG es:

\[
\text{contraste} = \frac{L_1 + 0.05}{L_2 + 0.05}
\]

donde \(L_1\) es la luminancia más clara y \(L_2\) la más oscura. Un contraste de 4.5:1 es el mínimo para texto normal; 3:1 para texto grande y elementos gráficos. Este código permite verificarlo:

```python
def luminancia(hex_color: str) -> float:
    s = hex_color.lstrip("#")
    canales = []
    for i in (0, 2, 4):
        c = int(s[i:i + 2], 16) / 255
        canales.append(c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4)
    return 0.2126 * canales[0] + 0.7152 * canales[1] + 0.0722 * canales[2]

def contraste(fg: str, bg: str) -> float:
    l1, l2 = sorted([luminancia(fg), luminancia(bg)], reverse=True)
    return (l1 + 0.05) / (l2 + 0.05)

print(round(contraste("#1F2937", "#FFFFFF"), 2))
```

El color semántico debe ser consistente: rojo para pérdida o riesgo, verde para cumplimiento, gris para referencia. Pero el color solo no basta. Añadir un icono, una etiqueta “−4.9%” o una trama garantiza que el mensaje llegue también a quien no distingue esos tonos.

## Jerarquía visual y composición

La jerarquía se construye con contraste y tamaño, no con más elementos. Un tablero legible suele tener:

1. **Título-hallazgo** en la parte superior, con la conclusión en una frase.
2. **Subtítulo de contexto**: periodo, filtro, moneda.
3. **Fila de KPIs** con valor, comparación y dirección del cambio.
4. **Visual principal** que responde la pregunta central.
5. **Visuales de apoyo** que explican el “por qué”.
6. **Nota de fuente y fecha de actualización** al pie.

El espacio en blanco es un recurso, no un vacío. Separar grupos con espacio comunica relación mejor que agregar marcos. Alinear los bordes izquierdos de títulos y gráficos reduce el ruido. Usar una sola familia tipográfica y dos o tres tamaños evita que el lector compita con la forma antes de llegar al contenido.

## Accesibilidad

Una visualización accesible puede ser entendida por personas con distintas capacidades, dispositivos y contextos. Las comprobaciones mínimas son:

- Contraste de texto y elementos gráficos según WCAG.
- Etiquetas directas en las series, no solo leyenda.
- Texto alternativo que describa el hallazgo, no solo el tipo de gráfico.
- Posibilidad de acceder a los datos en tabla.
- Navegación por teclado en dashboards interactivos.
- Tipografía de al menos 12 px en pantallas y 16 px en móvil.
- No depender exclusivamente del color para indicar estado.
- Títulos y ejes legibles sin zoom.
- Orden de lectura coherente para lectores de pantalla.

El texto alternativo debe ser específico. “Gráfico de ventas” no aporta; “Ventas mensuales cayeron 4.9% entre enero y noviembre de 2026 frente al mismo periodo de 2025, con la mayor caída en el canal Tienda” sí.

## Ejemplo completo en Python

El siguiente código genera una barra ordenada con etiquetas directas, título-hallazgo y una anotación. Usa los márgenes por categoría del caso Comercial Andina.

```python
import matplotlib.pyplot as plt

categorias = ["Tecnología", "Mobiliario", "Servicios", "Insumos"]
margen = [26.0, 38.8, 45.1, 23.5]
orden = sorted(range(len(margen)), key=lambda i: margen[i])
categorias = [categorias[i] for i in orden]
margen = [margen[i] for i in orden]

fig, ax = plt.subplots(figsize=(9, 4.5))
barras = ax.barh(categorias, margen, color="#0072B2", height=0.62)
ax.bar_label(barras, labels=[f"{v:.1f}%" for v in margen], padding=6, fontsize=10)
ax.set_xlim(0, 55)
ax.set_xlabel("Margen bruto (%)")
ax.set_title("Servicios y Mobiliario sostienen el margen; Tecnología vende más pero gana menos",
             loc="left", fontsize=12, fontweight="bold")
ax.text(0, 1.08, "Comercial Andina · enero 2024 – noviembre 2026 · datos sintéticos",
        transform=ax.transAxes, fontsize=9, color="#4B5563")
for lado in ("top", "right"):
    ax.spines[lado].set_visible(False)
ax.grid(axis="x", color="#E5E7EB", linewidth=0.8)
ax.set_axisbelow(True)
fig.tight_layout()
fig.savefig("margen_por_categoria.png", dpi=160, bbox_inches="tight")
```

La misma lógica aplica en Power BI: ordenar el visual por margen, mostrar etiquetas de datos, fijar el eje en cero, usar un título que sea una conclusión y limitar la paleta a dos colores más un gris de contexto.

## Del gráfico al tablero: un antes y un después

| Elemento | Tablero malo | Tablero bueno |
|---|---|---|
| Propósito | “Mostrar todo lo que hay” | Responder tres preguntas de decisión |
| Cantidad de visuales | Doce, sin jerarquía | Cinco, con un visual principal |
| Título | “Dashboard comercial” | “El margen se sostiene, pero la mezcla se deteriora” |
| Gráfico principal | Pastel 3D | Línea de venta y barra de margen |
| Color | Un color por visual, sin regla | Azul para ingreso, naranja para margen, gris para contexto |
| Escalas | Eje truncado y doble eje | Ejes en cero y unidades separadas |
| Contexto | Sin periodo ni fuente | Periodo, moneda, fuente y fecha |
| Acción | Ninguna | Revisar descuentos y mezcla comercial |

## Errores frecuentes

- Elegir el gráfico por costumbre o por lo que permite la herramienta.
- Confundir una tabla con un dashboard y llamar “interactivo” a un filtro.
- Usar pastel para comparar más de cinco categorías.
- Cambiar la escala para que la historia sea más dramática.
- Colorear cada barra de distinto color sin que el color represente nada.
- Poner leyendas lejanas cuando una etiqueta directa resolvería el problema.
- Saturar de anotaciones hasta que el dato desaparezca.
- Omitir la unidad, el periodo o la fuente.
- Asumir que el lector verá el tablero en un monitor de escritorio.
- No probar la visualización con alguien que no participó del análisis.

## Buenas prácticas

- Escribir la pregunta antes de abrir la herramienta.
- Hacer un boceto en papel con cajas y una sola idea por visual.
- Empezar en blanco y negro; agregar color solo cuando codifique información.
- Ordenar categorías por el valor que se quiere comparar.
- Etiquetar directamente y eliminar leyendas redundantes.
- Usar títulos con verbo y hallazgo; evitar rótulos genéricos.
- Verificar el contraste y probar con simulación de daltonismo.
- Incluir una tabla de datos o una nota metodológica para trazabilidad.
- Reducir el número de visuales hasta que cada uno tenga una función.
- Validar la lectura con un usuario real antes de publicar.

## Limitaciones

Las guías visuales son heurísticas, no leyes. Un gráfico de pastel con dos categorías puede ser perfectamente claro; un mapa puede ser la mejor opción aunque sea más difícil de leer. La accesibilidad no se resuelve solo con contraste: depende del dispositivo, del contexto y del lector. Los datos sintéticos del bootcamp permiten practicar, pero no reflejan la estacionalidad ni la calidad de una empresa real. Finalmente, ninguna visualización corrige un indicador mal definido; la claridad del gráfico no sustituye la validez del dato.

## Referencias

- Microsoft. *Power BI documentation*. https://learn.microsoft.com/power-bi/ (consultado 2026-12-12).
- W3C. *WCAG 2.2 Quick Reference*. https://www.w3.org/WAI/WCAG22/quickref/ (consultado 2026-12-12).
- W3C. *Designing for Web Accessibility*. https://www.w3.org/WAI/tips/designing/ (consultado 2026-12-12).
- Financial Times. *Visual Vocabulary*. https://github.com/Financial-Times/chart-doctor/tree/main/visual-vocabulary (consultado 2026-12-12).
- ColorBrewer. *Color Advice for Cartography*. https://colorbrewer2.org/ (consultado 2026-12-12).
- Matplotlib. *Documentation*. https://matplotlib.org/stable/ (consultado 2026-12-12).
- Cleveland, W. S. y McGill, R. (1984). *Graphical Perception*. Journal of the American Statistical Association, 79(387), 531-554.
- Knaflic, C. N. (2015). *Storytelling with Data*. Wiley.
