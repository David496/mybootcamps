# Búsquedas, agregaciones condicionales y funciones dinámicas

> El 80 % del trabajo diario en Excel se resume en cuatro operaciones: buscar un valor, sumar con condiciones, contar con condiciones y filtrar una tabla. Dominarlas bien evita la mayoría de los errores de reporting.

---

## 1. BUSCARV

### Sintaxis

```excel
=BUSCARV(valor_buscado; tabla_busqueda; número_columna; [coincidencia_exacta])
```

Ejemplo: obtener el nombre del cliente a partir de `cliente_id`.

```excel
=BUSCARV([@cliente_id]; Clientes; 2; FALSO)
```

- `Clientes` es una tabla estructurada.
- La columna 2 debe contener el nombre.
- `FALSO` fuerza coincidencia exacta.

### Limitaciones

- La clave debe estar en la **primera columna** de la tabla buscada.
- Si insertas columnas, el número de columna puede quedar desactualizado.
- No busca hacia la izquierda.
- Es sensible a espacios y tipos.
- Devuelve el primer resultado; no maneja duplicados.

### Errores típicos

| Problema | Solución |
|---|---|
| `#N/A` aunque el valor existe | Revisar espacios, formato texto/número, coincidencia exacta |
| Devuelve el valor equivocado | Revisar el número de columna |
| Se rompe al agregar columnas | Usar `INDICE`/`COINCIDIR` o `BUSCARX` |

---

## 2. BUSCARX

### Sintaxis

```excel
=BUSCARX(valor_buscado; matriz_buscada; matriz_devuelta; [si_no_encontrado]; [modo_coincidencia]; [modo_busqueda])
```

Ejemplo:

```excel
=BUSCARX([@cliente_id]; Clientes[cliente_id]; Clientes[nombre]; "No encontrado"; 0; 1)
```

Ventajas:

- Busca en cualquier dirección.
- Devuelve un rango, no un número de columna.
- Permite valor por defecto.
- Permite coincidencia exacta (`0`), exacta o siguiente mayor (`1`), exacta o siguiente menor (`-1`), comodín (`2`).
- Es más legible.

Limitaciones:

- Requiere Excel 365/2021 o posterior.
- No está disponible en versiones antiguas.
- Si la clave se repite, devuelve la primera coincidencia (salvo que uses otras técnicas).

### Ejemplo con varias columnas devueltas

```excel
=BUSCARX([@producto_id]; Productos[producto_id]; Productos[[nombre]:[categoria]])
```

Devuelve un rango de dos columnas; se derrama si hay espacio.

---

## 3. INDICE y COINCIDIR

### Sintaxis

```excel
=INDICE(matriz; número_fila; [número_columna])
=COINCIDIR(valor_buscado; matriz_buscada; [tipo_coincidencia])
```

Ejemplo:

```excel
=INDICE(Productos[nombre]; COINCIDIR([@producto_id]; Productos[producto_id]; 0))
```

Ventajas:

- Compatible con versiones antiguas.
- Flexible: permite búsquedas a la izquierda.
- El número de columna es explícito y fácil de auditar.

Desventajas:

- Más difícil de leer.
- Más propenso a errores si se copia mal.
- No tiene valor por defecto integrado; combínalo con `SI.ERROR`.

### ¿Cuál usar?

| Situación | Recomendación |
|---|---|
| Excel 365/2021 | `BUSCARX` |
| Compatibilidad con Excel 2016 | `INDICE`/`COINCIDIR` |
| Búsqueda a la izquierda | `BUSCARX` o `INDICE`/`COINCIDIR` |
| Múltiples columnas devueltas | `BUSCARX` |
| Clave duplicada | Definir regla o usar `FILTRAR` |

---

## 4. SUMAR.SI y SUMAR.SI.CONJUNTO

### Sintaxis

```excel
=SUMAR.SI(rango; criterio; [rango_suma])
=SUMAR.SI.CONJUNTO(rango_suma; rango_criterios1; criterio1; [rango_criterios2; criterio2]; ...)
```

Ejemplos:

```excel
=SUMAR.SI(Ventas[canal]; "Online"; Ventas[venta_neta_pen])
=SUMAR.SI.CONJUNTO(Ventas[venta_neta_pen]; Ventas[canal]; "Online"; Ventas[categoria]; "Tecnología")
```

### Criterios

| Criterio | Significado |
|---|---|
| `"Lima"` | Igual a Lima |
| `"<>Lima"` | Distinto de Lima |
| `">1000"` | Mayor que 1000 |
| `">="&A2` | Mayor o igual al valor de A2 |
| `"*Pro*"` | Contiene "Pro" |
| `"?na"` | Un carácter + "na" |

### Cuidado con el grano

Si `Ventas` tiene una fila por línea, `SUMAR.SI.CONJUNTO` suma líneas. Si quieres contar transacciones, usa `COUNT` sobre `venta_id` único o una tabla agregada.

---

## 5. CONTAR.SI y CONTAR.SI.CONJUNTO

```excel
=CONTAR.SI(Ventas[canal]; "Online")
=CONTAR.SI.CONJUNTO(Ventas[canal]; "Online"; Ventas[margen_bruto_pen]; ">0")
=CONTAR.SI.CONJUNTO(Ventas[cliente_id]; "*"; Ventas[fecha]; ">="&FECHA(2026;1;1))
```

Para contar valores únicos, Excel 365 tiene `CONTAR.UNICOS` (si está disponible) o se usa `SUMAPRODUCTO(1/CONTAR.SI(...))` con cuidado.

---

## 6. SI, SI.ERROR y manejo de nulos

```excel
=SI([@margen_bruto_pen]>=0; "Rentable"; "Pérdida")
=SI.ERROR([@margen_bruto_pen]/[@venta_neta_pen]; 0)
=SI([@venta_neta_pen]=0; "Sin venta"; [@margen_bruto_pen]/[@venta_neta_pen])
```

### Regla

- `SI.ERROR` captura **cualquier** error, incluido un error de tipeo o una referencia rota. Úsalo cuando el error sea esperado (por ejemplo, división por cero).
- Para errores específicos, usa `SI(ESERROR(...))` o `SI.ERROR` con una validación previa.
- No ocultes `#N/A` de una búsqueda sin investigar por qué no coincide.

### Equivalentes de COALESCE

Excel no tiene `COALESCE` nativo. Alternativas:

```excel
=SI(ESBLANCO(A2); B2; A2)
=SI.ERROR(BUSCARX(...); "Sin dato")
=SI(A2=""; "Sin dato"; A2)
```

---

## 7. Funciones dinámicas

Las funciones dinámicas devuelven matrices que se derraman en celdas vecinas. Requieren espacio libre.

### FILTRAR

```excel
=FILTRAR(Ventas; Ventas[canal]="Online"; "Sin resultados")
```

Filtros múltiples:

```excel
=FILTRAR(Ventas; (Ventas[canal]="Online")*(Ventas[categoria]="Tecnología"); "Sin resultados")
```

En Excel, `*` equivale a `Y`; `+` equivale a `O`.

### UNICOS

```excel
=UNICOS(Ventas[canal])
=UNICOS(Ventas[cliente_id])
```

### ORDENAR

```excel
=ORDENAR(Ventas; 13; -1)
```

Ordena por la columna 13 de la matriz, descendente. Es frágil si cambia el orden de columnas; prefiere `ORDENARPOR`.

### ORDENARPOR

```excel
=ORDENARPOR(Ventas; Ventas[venta_neta_pen]; -1)
```

### Ejemplo combinado: top clientes

```excel
=TOMARS(FILTRAR(UNICOS(Ventas[cliente_id]); UNICOS(Ventas[cliente_id])<>""); 10)
```

Para calcular el total por cliente, primero agrupa con una tabla dinámica o `SUMAR.SI.CONJUNTO`. Las funciones dinámicas no reemplazan una buena agregación.

### Grupo por

`AGRUPAR` (si está disponible en tu versión) permite agrupar y agregar:

```excel
=AGRUPAR(Ventas[cliente_id]; Ventas[venta_neta_pen]; SUMA; 0; -2)
```

Verifica disponibilidad; no está en todas las versiones.

---

## 8. Ejemplo integrador con el dataset

Objetivo: tabla de ventas por canal y categoría.

1. Crea una tabla dinámica con:
   - Filas: `canal`, `categoria`.
   - Valores: suma de `venta_neta_pen`, suma de `margen_bruto_pen`.
2. Agrega una columna calculada de margen %:
   `=margen / venta`.
3. Ordena por venta descendente.
4. Filtra categorías con margen negativo.
5. Crea un gráfico de barras.

Con fórmulas:

```excel
=SUMAR.SI.CONJUNTO(Ventas[venta_neta_pen]; Ventas[canal]; $A2; Ventas[categoria]; $B2)
=SUMAR.SI.CONJUNTO(Ventas[margen_bruto_pen]; Ventas[canal]; $A2; Ventas[categoria]; $B2)
=SI.ERROR(C2/B2; 0)
```

---

## 9. Validación de búsquedas

Antes de confiar en un `BUSCARX`:

1. Verifica que la clave no tenga espacios ocultos: `ESPACIOS`.
2. Verifica tipos: `ESNUMERO`, `ESTEXTO`.
3. Busca duplicados en la tabla de referencia.
4. Compara cuántos valores no coinciden.
5. Revisa si hay valores nulos.

```excel
=CONTAR.SI(Clientes[cliente_id]; [@cliente_id])
```

Si devuelve 0, no existe; si devuelve >1, hay duplicados.

---

## 10. Errores frecuentes

- Usar `BUSCARV` con `VERDADERO` (aproximado) sin ordenar.
- Buscar un número almacenado como texto.
- Copiar fórmulas sin fijar la tabla de referencia.
- Usar `FILTRAR` sin espacio para el derrame.
- Confundir `UNICOS` con `DISTINCT` de SQL (son similares, pero manejan la salida de forma distinta).
- Sumar una columna de totales en cada fila.
- Ocultar errores con `SI.ERROR` y perder la pista del problema.

---

## 11. Práctica

1. Cruza `ventas.csv` con `clientes.csv` para traer `segmento` y `departamento`.
2. Calcula ventas por segmento con `SUMAR.SI.CONJUNTO`.
3. Cuenta clientes distintos por canal.
4. Filtra las ventas de Lima con margen negativo.
5. Ordena por margen ascendente.
6. Escribe una validación que cuente cuántos `cliente_id` no existen en `clientes`.

---

## 12. Referencias

- Microsoft Support. *XLOOKUP function*. <https://support.microsoft.com/en-us/office/xlookup-function-b7fd680e-6d10-43e6-84f9-88eae8bf5929>
- Microsoft Support. *VLOOKUP function*. <https://support.microsoft.com/en-us/office/vlookup-function-0bbc8083-26fe-4963-8ab8-93a18ad188a1>
- Microsoft Support. *SUMIFS function*. <https://support.microsoft.com/en-us/office/sumifs-function-c9e748f5-7ea7-455d-9406-611cebce642b>
- Microsoft Support. *FILTER function*. <https://support.microsoft.com/en-us/office/filter-function-f4f7cb66-82eb-4767-8f7c-4877ad80c759>

**Consultado:** 2026-12-12.

---

**Volver:** [README.md](README.md) · **Siguiente:** [03-tablas-dinamicas-power-query.md](03-tablas-dinamicas-power-query.md)
