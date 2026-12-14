# Excel: fundamentos, referencias y funciones base

> La diferencia entre un usuario de Excel y un analista es la capacidad de construir una hoja que otra persona pueda auditar, reproducir y mantener.

---

## 1. Estructura de un libro

- **Libro:** archivo `.xlsx` o `.xlsm`.
- **Hoja:** pestaña dentro del libro.
- **Fila:** registro horizontal, identificada por número.
- **Columna:** campo vertical, identificada por letra.
- **Celda:** intersección; puede contener valor, fórmula, formato o comentario.
- **Rango:** conjunto de celdas (`A1:C10`).
- **Tabla estructurada:** rango con nombre, encabezados y filas; se expande automáticamente.

### Convención recomendada

| Hoja | Uso |
|---|---|
| `00_README` | Objetivo, fuentes, supuestos |
| `01_Datos` | Datos crudos o tabla importada |
| `02_Calculos` | Transformaciones y métricas |
| `03_Reporte` | Presentación |
| `99_Validacion` | Chequeos y totales de control |

No mezcles datos, cálculos y presentación en una sola hoja gigante.

---

## 2. Tipos de datos en Excel

| Tipo | Ejemplo | Riesgo |
|---|---|---|
| Texto | "C001", "Lima" | Números guardados como texto |
| Número | 1250.50 | Separadores decimales inconsistentes |
| Fecha | 2026-11-15 | Fechas como texto |
| Booleano | VERDADERO/FALSO | Comparaciones inesperadas |
| Error | `#N/A`, `#DIV/0!` | Ocultar errores reales |
| Matriz dinámica | Resultado de `FILTRAR` | Desbordamiento bloqueado |

### Cómo detectar problemas

- Alineación: los números se alinean a la derecha; el texto a la izquierda (por defecto).
- `ESNUMERO(A1)` devuelve `FALSO` si es texto.
- `FECHAVALOR` convierte texto a fecha si el formato es reconocible.
- `TIPO` devuelve el tipo de dato.

---

## 3. Referencias

### Relativa

`A1` cambia al copiar. Útil para fórmulas que se aplican a muchas filas.

### Absoluta

`$A$1` no cambia al copiar. Útil para parámetros y tablas de búsqueda.

### Mixta

`$A1` fija la columna; `A$1` fija la fila.

### Referencias a tablas

Si la tabla se llama `Ventas`:

```excel
=SUM(Ventas[venta_neta_pen])
=Ventas[@venta_neta_pen] * (1 - Ventas[@descuento_pct])
```

Ventajas: se expanden solas, son legibles y reducen errores.

---

## 4. Operadores

| Operador | Significado |
|---|---|
| `+`, `-`, `*`, `/`, `^` | Aritméticos |
| `&` | Concatenar texto |
| `=`, `<>`, `>`, `<`, `>=`, `<=` | Comparación |
| `:` | Rango |
| `,` o `;` | Separador de argumentos según configuración regional |
| `%` | Porcentaje |

En Excel en español, el separador suele ser `;`. En inglés, `,`. Los ejemplos usan `;`; ajústalos a tu configuración.

---

## 5. Funciones matemáticas y estadísticas

| Función | Uso | Ejemplo |
|---|---|---|
| `SUMA` | Sumar | `=SUMA(B2:B100)` |
| `PROMEDIO` | Media aritmética | `=PROMEDIO(B2:B100)` |
| `MEDIANA` | Mediana | `=MEDIANA(B2:B100)` |
| `MODA.UNO` | Moda | `=MODA.UNO(B2:B100)` |
| `MAX` / `MIN` | Extremos | `=MAX(B2:B100)` |
| `CONTAR` | Contar números | `=CONTAR(B2:B100)` |
| `CONTARA` | Contar no vacíos | `=CONTARA(A2:A100)` |
| `CONTAR.BLANCO` | Contar vacíos | `=CONTAR.BLANCO(A2:A100)` |
| `DESVEST.M` | Desviación estándar muestral | `=DESVEST.M(B2:B100)` |
| `VAR.S` | Varianza muestral | `=VAR.S(B2:B100)` |
| `CUARTIL.INC` | Cuartil | `=CUARTIL.INC(B2:B100;3)` |
| `PERCENTIL.INC` | Percentil | `=PERCENTIL.INC(B2:B100;0.9)` |
| `REDONDEAR` | Redondear | `=REDONDEAR(B2;2)` |
| `ENTERO` | Parte entera | `=ENTERO(B2)` |
| `ABS` | Valor absoluto | `=ABS(B2)` |

### Media vs mediana

Si hay valores extremos (un cliente corporativo con una compra enorme), la media se distorsiona. La mediana es más robusta. Presenta ambas cuando la distribución sea asimétrica.

---

## 6. Funciones lógicas

```excel
=SI(A2>=1000;"Alto";"Bajo")
=SI(Y(B2="Lima";C2>0);"Incluir";"Excluir")
=SI(O(B2="Online";B2="Corporativo");"Digital";"Físico")
=SI.ERROR(BUSCARX(A2;Productos!A:A;Productos!C:C);"No encontrado")
=SI(A2="";"Sin dato";A2)
```

- `SI` evalúa una condición.
- `Y`/`O` combinan condiciones.
- `NO` invierte.
- `SI.ERROR` captura errores; no lo uses para esconder un problema de datos.
- `SI.CONJUNTO` simplifica múltiples condiciones (Excel 2019+).

```excel
=SI.CONJUNTO(A2>=90;"A";A2>=80;"B";A2>=70;"C";VERDADERO;"D")
```

---

## 7. Funciones de texto

| Función | Uso | Ejemplo |
|---|---|---|
| `IZQUIERDA` | Primeros caracteres | `=IZQUIERDA(A2;3)` |
| `DERECHA` | Últimos caracteres | `=DERECHA(A2;4)` |
| `EXTRAE` | Subcadena | `=EXTRAE(A2;4;2)` |
| `LARGO` | Longitud | `=LARGO(A2)` |
| `MAYUSC` / `MINUSC` | Mayúsculas/minúsculas | `=MAYUSC(A2)` |
| `NOMPROPIO` | Capitalizar | `=NOMPROPIO(A2)` |
| `ESPACIOS` | Quitar espacios extra | `=ESPACIOS(A2)` |
| `RECORTAR` | Quitar espacios | `=RECORTAR(A2)` |
| `SUSTITUIR` | Reemplazar texto | `=SUSTITUIR(A2;"-";"")` |
| `TEXTO` | Formatear como texto | `=TEXTO(B2;"#,##0.00")` |
| `CONCAT` / `&` | Unir texto | `=A2&" - "&B2` |
| `TEXTOANTES` / `TEXTODESPUES` | Separar por delimitador | `=TEXTOANTES(A2;"@")` |
| `DIVIDIRTEXTO` | Dividir en columnas | `=DIVIDIRTEXTO(A2;" ")` |

### Limpieza típica

```excel
=ESPACIOS(NOMPROPIO(SUSTITUIR(A2;"_";" ")))
```

Cuidado: `NOMPROPIO` puede arruinar siglas y nombres compuestos. Valida con una muestra.

---

## 8. Fechas y horas

| Función | Uso | Ejemplo |
|---|---|---|
| `HOY` | Fecha actual | `=HOY()` |
| `AHORA` | Fecha y hora | `=AHORA()` |
| `FECHA` | Construir fecha | `=FECHA(2026;11;15)` |
| `AÑO`, `MES`, `DIA` | Extraer partes | `=AÑO(A2)` |
| `FECHANUMERO` | Convertir texto | `=FECHANUMERO("2026-11-15")` |
| `DIAS` | Diferencia de días | `=DIAS(B2;A2)` |
| `DIAS.LAB` | Días hábiles | `=DIAS.LAB(A2;B2)` |
| `FIN.MES` | Último día del mes | `=FIN.MES(A2;0)` |
| `NUM.DE.SEMANA` | Día de la semana | `=NUM.DE.SEMANA(A2;2)` |
| `TEXTO` | Formatear fecha | `=TEXTO(A2;"AAAA-MM")` |

### Buenas prácticas con fechas

- Guarda fechas como fecha, no como texto.
- Usa ISO `AAAA-MM-DD` para archivos.
- Define zona horaria si hay eventos.
- No uses `HOY()` en cálculos históricos que deben ser reproducibles; guarda la fecha de corte en una celda de parámetros.

---

## 9. Formato y presentación

- **Formato de número:** separador de miles, decimales, moneda.
- **Formato de fecha:** ISO o local consistente.
- **Formato condicional:** resalta valores, duplicados, escalas de color, barras de datos.
- **Validación de datos:** listas, rangos, fechas, números.
- **Estilos de celda:** usa estilos nombrados para mantener consistencia.

### Validación de datos

1. Selecciona la columna.
2. Datos → Validación de datos.
3. Elige lista, rango o fórmula.
4. Agrega mensaje de entrada y alerta de error.

Ejemplo: lista de canales `Tienda,Online,Corporativo,Distribuidor`.

### Formato condicional útil

- Duplicados en una clave.
- Valores fuera de rango.
- Semáforo de KPI.
- Barras de datos para comparar magnitudes.
- Escala de color para mapas de calor.

No uses formato condicional como sustituto de una validación de datos: el color no impide escribir un valor inválido.

---

## 10. Tablas estructuradas

### Crear

Selecciona el rango → Insertar → Tabla → marca "La tabla tiene encabezados".

### Ventajas

- Se expande al agregar filas.
- Permite columnas calculadas.
- Referencias legibles.
- Filtros y totales integrados.
- Base para tablas dinámicas y Power Query.

### Nombres

- `Ventas`, `Clientes`, `Productos`, `Calendario`.
- Sin espacios ni caracteres especiales.
- Un nombre por tabla.

### Columna calculada

En una tabla, escribe una fórmula en una celda de una columna vacía; Excel la propaga. Ejemplo:

```excel
=[@cantidad] * [@precio_unitario_pen] * (1 - [@descuento_pct])
```

---

## 11. Ordenar y filtrar

- Filtros por columna.
- Filtros avanzados.
- Ordenar por varias columnas.
- Ordenar por color o icono.
- Segmentadores para tablas dinámicas.

**Cuidado:** si ordenas solo una columna de un rango no tabular, desalineas los registros. Usa una tabla o selecciona todo el rango.

---

## 12. Errores comunes y cómo corregirlos

| Error | Causa | Solución |
|---|---|---|
| `#N/A` | Valor no encontrado | Revisar clave, espacios, tipo |
| `#¡VALOR!` | Tipo incompatible | Convertir texto a número |
| `#¡DIV/0!` | División por cero | Usar `SI.ERROR` o validar |
| `#¡REF!` | Referencia eliminada | Revisar fórmula |
| `#¡DESBORDAMIENTO!` | Matriz dinámica bloqueada | Dejar espacio libre |
| Totales no coinciden | Filas duplicadas o filtros | Revisar grano y filtros |

---

## 13. Práctica guiada

Con `datasets/raw/ventas.csv`:

1. Impórtalo a una hoja.
2. Convierte el rango en tabla `Ventas`.
3. Crea una columna calculada `margen_pct`:
   `=[@margen_bruto_pen]/[@venta_neta_pen]`.
4. Calcula ventas totales, ticket promedio y margen.
5. Filtra por canal `Online`.
6. Ordena por venta neta descendente.
7. Valida que la suma de `venta_neta_pen` coincida con el total del CSV.

---

## 14. Referencias

- Microsoft Support. *Excel functions (alphabetical)*. <https://support.microsoft.com/en-us/office/excel-functions-alphabetical-b3944572-255d-4efb-bb96-c6d90033e188>
- Microsoft Support. *Create and format tables*. <https://support.microsoft.com/en-us/office/create-and-format-tables-e81aa349-b006-4f8a-9806-5af9df0ac664>
- Microsoft Support. *Data validation*. <https://support.microsoft.com/en-us/office/apply-data-validation-to-cells-29fecbcc-d1b9-42c1-9d76-eff3ce5f5a1b>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [02-busquedas-condicionales-dinamicas.md](02-busquedas-condicionales-dinamicas.md)
