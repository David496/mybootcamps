# Informe ejecutivo — Análisis comercial 2024-2026

**Cliente:** Andes Retail Perú S.A.C. (caso simulado)
**Autor:** Analista de datos
**Fecha:** 2026-12-12
**Datos:** sintéticos, periodo 2024-01-01 a 2026-11-30
**Herramientas:** PostgreSQL, Python/pandas

---

## 1. Resumen ejecutivo

Las ventas netas acumuladas del periodo ascienden a **S/ 40 550 916,45**, con un margen bruto de **S/ 14 007 125,30 (34,54 %)**. El negocio no está perdiendo rentabilidad unitaria: el margen porcentual se mantiene entre **34,14 % y 34,83 %** en los tres años. El problema es de **crecimiento y mix**.

En la comparación comparable enero-noviembre, las ventas caen **-4,92 %** y el margen bruto **-5,12 %** frente a 2025. La caída se concentra en Tecnología, la categoría de mayor peso (43,6 % del ingreso de 2026) y menor margen (26,4 %). Servicios, con solo 22,3 % del ingreso, aporta un margen de 45,3 %.

**Recomendación central:** recuperar volumen en Tecnología con una oferta combinada que incluya Servicios y Mobiliario, revisar la política de precios de Tecnología y proteger a los clientes de mayor valor. El objetivo no es solo vender más, sino mejorar la mezcla.

---

## 2. Contexto y pregunta

La gerencia comercial observa un estancamiento del ingreso y una caída en 2026. La hipótesis interna es que "el mercado está difícil". El análisis busca separar esa explicación de factores controlables: mix de categorías, canal, vendedor, descuento y concentración de clientes.

### Preguntas respondidas

1. ¿Cómo evolucionan ventas y margen?
2. ¿La caída es de volumen, precio o mix?
3. ¿Qué categorías y canales explican la variación?
4. ¿Qué clientes concentran el negocio?
5. ¿Qué acciones se recomiendan?

---

## 3. Metodología

1. **Carga y perfilado:** 6 500 líneas, 80 clientes, 24 productos, 6 vendedores.
2. **Validación:** sin duplicados en `venta_id + linea`, sin referencias huérfanas, sin ventas negativas ni descuentos fuera de rango.
3. **Reconciliación:** la suma de venta neta y margen coincide con los totales de control del dataset.
4. **Análisis:** series anuales y mensuales; comparación YTD enero-noviembre; dimensiones canal, categoría, departamento y vendedor.
5. **Concentración:** top 20 clientes por venta y margen.
6. **Síntesis:** hallazgos, limitaciones y recomendaciones.

**Nota metodológica:** no se compara 2026 (11 meses) contra 2025 completo (12 meses). Todas las variaciones interanuales usan enero-noviembre.

---

## 4. Hallazgos

### 4.1 Ventas y margen

| Año | Ventas netas (S/) | Margen bruto (S/) | Margen % | Órdenes |
|---|---:|---:|---:|---:|
| 2024 | 14 125 004,80 | 4 821 862,93 | 34,14 % | 1 143 |
| 2025 | 14 034 887,60 | 4 888 819,74 | 34,83 % | 1 134 |
| 2026 (ene-nov) | 12 391 024,05 | 4 296 442,63 | 34,67 % | 1 027 |

**Lectura:** el ingreso se estancó en 2025 y cayó en 2026. El margen porcentual es estable; no hay evidencia de deterioro del precio relativo ni de los costos unitarios.

### 4.2 Comparación comparable YTD

| Indicador | Ene-nov 2025 | Ene-nov 2026 | Variación |
|---|---:|---:|---:|
| Ventas netas | 13 032 747,35 | 12 391 024,05 | -4,92 % |
| Margen bruto | 4 528 089,32 | 4 296 442,63 | -5,12 % |
| Órdenes | 1 053 | 1 027 | -2,47 % |
| Margen % | 34,74 % | 34,67 % | -0,07 pp |

La caída no es solo de precio: hay menos órdenes y menos ingreso por orden. El ticket promedio baja, aunque la mayor parte de la variación absoluta proviene del volumen.

### 4.3 Categorías

| Categoría | Ventas 2026 (S/) | Participación | Margen % |
|---|---:|---:|---:|
| Tecnología | 5 397 314,45 | 43,6 % | 26,38 % |
| Mobiliario | 4 059 503,30 | 32,8 % | 38,96 % |
| Servicios | 2 758 386,25 | 22,3 % | 45,29 % |
| Insumos | 175 820,05 | 1,4 % | 23,65 % |

**Hallazgo:** el mix está dominado por la categoría de menor margen. Una variación de 1 punto porcentual en la participación de Servicios tiene un efecto material en el margen consolidado. La estabilidad del margen total se explica porque el mix se mantuvo casi constante; no porque la estrategia comercial sea óptima.

### 4.4 Canales

| Canal | Ventas (S/) | Participación | Margen % |
|---|---:|---:|---:|
| Corporativo | 12 033 286,05 | 29,7 % | 34,5 % |
| Tienda | 11 542 030,15 | 28,5 % | 34,5 % |
| Online | 11 287 942,70 | 27,8 % | 34,9 % |
| Distribuidor | 5 687 657,55 | 14,0 % | 33,9 % |

Los canales están balanceados. Distribuidor tiene el menor margen y menor participación; conviene revisar sus condiciones comerciales antes que expandirlo.

### 4.5 Departamentos y clientes

Lima concentra **S/ 19 751 226,30 (48,7 %)** del ingreso, seguida por Piura (15,6 %), Arequipa (11,9 %), La Libertad (9,3 %), Cusco (7,8 %) y Junín (6,7 %).

Los 20 clientes principales representan **30,44 % de las ventas** y **30,47 % del margen**. No hay una dependencia extrema de un solo cliente: el mayor (C040) aporta S/ 765 443,70, aproximadamente 1,9 % del total. Aun así, el top 20 merece un plan de cuentas.

### 4.6 Descuentos y vendedores

El descuento promedio pasó de **6,86 %** en 2024 a **6,63 %** en 2026. La caída de ventas no se explica por un aumento de descuentos; si acaso, el descuento se redujo.

Los seis vendedores tienen ventas anuales relativamente cercanas (S/ 6,40 M a S/ 7,05 M en el acumulado). No se observa un outlier que explique la caída. La variación es sistémica, no atribuible a una persona.

### 4.7 Productos

| Producto | Categoría | Ventas (S/) | Margen (S/) |
|---|---|---:|---:|
| Mouse ergonómico | Tecnología | 4 413 675,50 | 1 642 539,95 |
| Implementación de red | Servicios | 4 127 607,90 | 1 497 388,33 |
| Router WiFi 6 | Tecnología | 3 479 243,80 | 737 898,30 |
| Escritorio operativo 1.2 m | Mobiliario | 3 036 150,00 | 1 440 987,39 |
| Soporte técnico mensual | Servicios | 2 896 401,95 | 1 664 179,70 |

El producto de mayor ingreso (Mouse ergonómico) no es el de mayor margen absoluto. El soporte técnico, con menos ventas, genera más margen. Esa diferencia refuerza la tesis del mix.

---

## 5. Implicaciones

1. **El problema no es el precio unitario ni el descuento.** El margen porcentual es estable y el descuento bajó.
2. **El problema es la mezcla y el volumen.** Tecnología pesa demasiado y su margen es bajo.
3. **Servicios es la palanca de margen.** Tiene 45,3 % de margen y solo 22,3 % del ingreso.
4. **La caída es transversal.** No se explica por un vendedor, un canal o un cliente específico.
5. **El top 20 de clientes es importante, pero no crítico.** Un plan de cuentas es prudente; una estrategia de un solo cliente sería frágil.

---

## 6. Recomendaciones

| # | Acción | Responsable | Indicador | Meta | Plazo |
|---|---|---|---|---|---|
| 1 | Diseñar paquetes Tecnología + Servicios + Mobiliario | Gerencia comercial | Margen % de paquetes | +1,5 pp vs. Tecnología sola | 90 días |
| 2 | Revisar precios y descuentos en Tecnología | Pricing / Comercial | Margen % Tecnología | ≥ 28 % | 60 días |
| 3 | Campaña de Servicios a clientes actuales | Marketing / Cuentas | Participación Servicios | +2 pp | 2 trimestres |
| 4 | Plan de cuentas para top 20 | KAM | Retención top 20 | ≥ 95 % | 90 días |
| 5 | Revisar condiciones de Distribuidor | Comercial | Margen Distribuidor | ≥ 35 % | 90 días |
| 6 | Tablero mensual de mix y ticket | BI | Uso del tablero | 100 % de reuniones | 30 días |

### Cómo medir

- **Ventas YTD vs. año anterior.**
- **Margen bruto % por categoría y consolidado.**
- **Participación de Servicios y Mobiliario.**
- **Ticket promedio y órdenes por canal.**
- **Retención y venta de los top 20 clientes.**

---

## 7. Limitaciones

- Datos **sintéticos**; los patrones no son evidencia de mercado real.
- No se incluyen devoluciones, notas de crédito, fletes, comisiones ni costos logísticos.
- El margen es bruto; no incorpora gastos operativos, depreciación ni impuestos.
- 2026 está incompleto (enero-noviembre).
- El análisis es descriptivo; no prueba causalidad.
- La categoría "Servicios" no tiene inventario físico, pero el dataset de inventario la incluye; ese problema se trata en el proyecto 04.
- Los nombres de clientes y productos son ficticios.

---

## 8. Próximos pasos

1. Validar los hallazgos con el área comercial (supuestos y definiciones).
2. Cruzar con datos de mercado y competencia, hoy ausentes.
3. Construir el tablero en Power BI con el modelo del proyecto 06.
4. Diseñar un piloto de paquetes en dos departamentos y medir 8 semanas.
5. Revisar el mix mensualmente, no solo el ingreso total.

---

## 9. Anexos

- `sql/analisis_comercial.sql`: consultas reproducibles.
- `python/analisis_comercial.py`: validación y exportación de KPIs.
- `output/`: resultados generados por el script.
- `DATASETS.md`: diccionario y limitaciones de los datos.

**Descargo:** este informe usa datos simulados con fines educativos. No debe presentarse como análisis de una empresa real.
