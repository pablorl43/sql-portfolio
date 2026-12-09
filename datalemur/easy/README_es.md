# SQL Portfolio — DataLemur

Colección de soluciones a ejercicios de SQL de [DataLemur](https://datalemur.com),
resueltas y documentadas como preparación para roles de **analítica de datos y
riesgo**. Cada archivo incluye el enunciado, el esquema de las tablas, la solución
final, una **traducción de la query a lenguaje natural** y un bloque de razonamiento
con la lección clave (aciertos, errores comunes y el porqué de cada decisión).

- **Motor:** PostgreSQL 14 (el que usa DataLemur por defecto).
- **Autor:** Pablo Rengifo
- **Nota:** algunas funciones son específicas de PostgreSQL (`FILTER`, `::date`,
  `::numeric`). Donde aplica, el archivo señala la alternativa portable a otros motores.

## Cómo está organizado

```
sql-portfolio/
├── README.md                 <- este archivo
├── datalemur/                <- una solución .sql por ejercicio
└── notas/
    └── orden_ejecucion.md    <- concepto transversal a casi todos los ejercicios
```

El nombre de cada archivo incluye las **funciones/conceptos** que se necesitan,
para que sirva de índice rápido de repaso.

## Ejercicios

| # | Ejercicio | Fuente | Conceptos clave |
|---|-----------|--------|-----------------|
| 01 | Data Science Skills | LinkedIn | `IN`, `GROUP BY`, `HAVING`, `COUNT` |
| 02 | Page With No Likes | Facebook | `LEFT JOIN`, `IS NULL` (vs `= NULL`) |
| 03 | Unfinished Parts | Tesla | `IS NULL` (tabla única) |
| 04 | Laptop vs. Mobile Viewership | NY Times | Agregación condicional: `SUM(CASE WHEN)`, `FILTER`, `IN` |
| 05 | Histogram of Tweets | Twitter | Subconsulta, doble agregación, `EXTRACT` |
| 06 | Average Post Hiatus | Facebook | Aritmética de fechas, cast `::date`, `HAVING` |
| 07 | Teams Power Users | Microsoft | `ORDER BY ... DESC` + `LIMIT` (top N) |
| 08 | Cities With Completed Trades | Robinhood | `INNER JOIN` + agregación + ranking |
| 09 | Duplicate Job Listings | LinkedIn | `GROUP BY` multi-columna, `HAVING COUNT>1`, `COUNT(DISTINCT)` |
| 10 | Average Review Ratings | Amazon | `AVG`, `ROUND`, `EXTRACT`, doble agrupación |
| 11 | Well Paid Employees | FAANG | `SELF JOIN`, prefijos de columna |
| 12 | Final Account Balance | PayPal | Agregación condicional con signos: `SUM(CASE WHEN)` |
| 13 | IBM db2 Product Analytics | IBM | `LEFT JOIN` + `COUNT(DISTINCT)` + subconsulta + filtro en `ON` + borde de fechas |
| 14 | App Click-through Rate | Facebook | `SUM(CASE WHEN)`, evitar división entera (`*100.0`), `ROUND` |
| 15 | Cards Issued Difference | JPMorgan | `MAX - MIN` (rango), `GROUP BY` |
| 16 | Second Day Confirmation | TikTok | `JOIN`, aritmética de fechas (`::date + 1`), mayúsculas en strings |
| 17 | Compressed Mean | Alibaba | Media ponderada, cast `::numeric` para `ROUND` |
| 18 | Pharmacy Analytics (Part 1) | CVS Health | `ORDER BY` + `LIMIT`, cuándo NO usar `GROUP BY` |
| 19 | Pharmacy Analytics (Part 2) | CVS Health | Agregación condicional, `HAVING` para excluir grupos, `WHERE`+`ABS` (alt.) |
| 20 | Pharmacy Analytics (Part 3) | CVS Health | `CONCAT`/`\|\|`, formateo de números como texto, `ORDER BY` por el número |
| 21 | Frequent Callers | UnitedHealth | Subconsulta, `GROUP BY` + `HAVING`, doble agregación |

## Conceptos transversales aprendidos

- **Orden de ejecución de SQL** (ver `notas/orden_ejecucion.md`): por qué el alias
  sirve en `ORDER BY` pero no en `WHERE`, y por qué `WHERE` filtra filas y `HAVING`
  filtra grupos.
- **NULL no es un valor**: es "desconocido". Nunca `= NULL`, siempre `IS NULL`.
  `COUNT(columna)` ignora los NULL (útil para que un `LEFT JOIN` dé 0 en ausencias).
- **Agregación condicional**: `SUM(CASE WHEN)` / `COUNT(CASE WHEN)` / `FILTER` son
  tres formas de la misma idea (contar/sumar solo lo que cumple una condición).
  Una comparación (`col = 'x'`) da un booleano, no un número: hay que envolverla en `CASE`.
- **Cuándo anidar y cuándo no**: distinguir "doble agrupación" (un `GROUP BY` por
  varias columnas) de "doble agregación" (un conteo sobre otro conteo, que sí exige
  subconsulta). Y reconocer cuándo NO complicar (a veces es solo `MAX - MIN`).
- **JOINs**: `INNER JOIN` (solo coincidencias), `LEFT JOIN` (conserva la izquierda,
  para detectar ausencias), `SELF JOIN` (una tabla contra sí misma, jerarquías).
  Filtro sobre la tabla derecha de un `LEFT JOIN` va en el `ON`, no en el `WHERE`.
- **Tipos de datos (PostgreSQL es estricto)**: `::date` para restar fechas y obtener
  enteros de días; `::numeric` para que `ROUND(x, n)` funcione; `*100.0` / `::numeric`
  para evitar la división entera que trunca decimales.
- **Fechas**: nunca `EXTRACT(DAY)` para aritmética de días (se rompe en bordes de mes);
  usar `fecha ± n` o resta de `::date`. Para rangos sobre timestamps, usar
  `>= inicio AND < día_siguiente`, nunca `BETWEEN` (pierde el último día).
- **Formateo de texto**: `CONCAT(...)` o `||` pegan strings y números en una cadena
  (p. ej. `'$' || 114 || ' million'` → `"$114 million"`). CLAVE: una vez que un número
  se formatea como texto, `ORDER BY` sobre esa columna ordena alfabéticamente, no por
  valor; hay que ordenar por la expresión numérica original.
- **`WHERE` vs `CASE WHEN` para agregar un subconjunto**: si toda la query gira sobre
  un solo subconjunto, `WHERE` (antes de agregar) es más limpio; si necesitas varios
  subconjuntos en la misma fila, usa `CASE WHEN` dentro de la agregación. `HAVING`
  filtra grupos ya formados (p. ej. excluir grupos con conteo 0).
- **"Corre pero miente"**: queries que se ejecutan sin error pero devuelven un
  resultado incorrecto (p. ej. `= NULL`, olvidar `ORDER BY`, `COUNT(*)` donde iba
  `COUNT(DISTINCT)`, filtrar el rango de fechas equivocado, división entera,
  mayúsculas mal en un string). Detectarlos es central en analítica de riesgo.
- **Dialectos**: `FILTER`, `::date`, `::numeric` son de PostgreSQL; sus equivalentes
  portables son `SUM(CASE WHEN)` y `CAST(... AS tipo)`.
