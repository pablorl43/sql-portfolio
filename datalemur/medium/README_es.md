# SQL Portfolio — DataLemur (Medium)

Soluciones a ejercicios de dificultad **Medium** de [DataLemur](https://datalemur.com),
continuación del portafolio Easy. El salto a Medium introduce sobre todo las
**funciones ventana** y variantes de JOIN menos comunes.

- **Motor:** PostgreSQL 14
- **Autor:** Pablo Rengifo

Cada archivo incluye enunciado, esquema, solución confirmada, traducción a
lenguaje natural, bloque de razonamiento y —donde aplica— la **solución oficial
/ alternativa** con su contraste.

## Ejercicios

| # | Ejercicio | Fuente | Conceptos clave |
|---|-----------|--------|-----------------|
| 22 | User's Third Transaction | Uber | `ROW_NUMBER() OVER (PARTITION BY ...)` + subconsulta |
| 23 | Second Highest Salary | FAANG | `DENSE_RANK()` (vs `RANK`/`ROW_NUMBER`), `DISTINCT` |
| 24 | Time Spent Snapping | Snapchat | `JOIN` + `SUM(CASE WHEN)`, porcentaje, `ROUND` |
| 25 | Rolling Average Tweets | Twitter | `AVG() OVER (... ROWS BETWEEN ...)`, promedio móvil |
| 26 | Top Three Salaries | FAANG | top-N por grupo: `DENSE_RANK` + `IN`, CTE, 2 `ORDER BY` |
| 27 | Spotify Streaming History | Spotify | `FULL OUTER JOIN` + `COALESCE` / `UNION ALL` |
| 28 | Supercloud Customer | Microsoft | `COUNT(DISTINCT)`, subconsulta dinámica (vs hardcode), CTE |
| 29 | Odd and Even Measurements | Google | `ROW_NUMBER` + `MOD` + agregación condicional + `CAST` |
| 30 | Swapped Food Delivery | Zomato | `CASE` swap par/impar (`%`), `CROSS JOIN` (estudiado) |
| 31 | FAANG Stock Min-Max | Bloomberg | patrón **argmax** (`ROW_NUMBER`), `TO_CHAR`, 2 estrategias |
| 32 | Best Selling Products | Amazon | top-1 por grupo, `ROW_NUMBER` vs `RANK`+desempate |
| 33 | User Shopping Sprees | Amazon | `SELF JOIN` días consecutivos, `DATE()`, emparejar por usuario |
| 34 | Compressed Mode | Alibaba | `MODE() WITHIN GROUP` (ordered-set) vs `MAX` (estudiado) |
| 35 | Card Launch Success | JPMorgan | "más temprano por grupo": `ROW_NUMBER` vs `MIN() OVER` + `MAKE_DATE` |
| 36 | International Call Percentage | Verizon | % con `SUM(CASE)`/`COUNT(*)`, doble self-join, `COUNT(*) FILTER`, `100.0` |
| 37 | Uncategorized Calls Percentage | UnitedHealth | % condicional, `IS NULL` (nunca `OR NULL`), lógica de tres valores |

## Funciones ventana — resumen

Una **función ventana** (`... OVER (...)`) calcula un valor por fila mirando una
"ventana" de filas relacionadas, **sin colapsar** las filas (a diferencia de `GROUP BY`).

- **`ROW_NUMBER()`** → 1,2,3,4 (empates reciben números distintos). Para "exactamente N por grupo".
- **`RANK()`** → 1,2,2,4 (empatados comparten, luego salta).
- **`DENSE_RANK()`** → 1,2,2,3 (empatados comparten, sin saltar). Para "todos los empatados".
- **`AVG/SUM/COUNT ... OVER (... ROWS BETWEEN n PRECEDING AND CURRENT ROW)`** → marco móvil (rolling).

Partes del `OVER`: `PARTITION BY` (reinicia por grupo), `ORDER BY` (orden interno;
un 2º criterio sirve de **desempate determinista**), `ROWS BETWEEN` (marco deslizante).

Patrón filtrado: la función ventana se calcula en una **subconsulta/CTE** y se filtra
afuera (el `WHERE` corre antes que el `SELECT`, no "ve" la columna ventana).

## Conceptos nuevos de esta tanda

- **Familia de JOINs completa**: `INNER`, `LEFT`, `RIGHT`, `FULL OUTER` (conserva ambos
  lados — Spotify), `SELF` (jerarquías / consecutivos — Sprees), `CROSS` (traer un valor
  global a cada fila — Swapped).
- **`COALESCE(x, 0)`**: rellena los `NULL` que deja un OUTER JOIN. Con `FULL OUTER`, en
  **ambos** términos de una suma.
- **Patrón argmax**: el atributo asociado al máximo/mínimo NO se saca con `MAX` suelto
  (se desacopla) → rankear y traer la fila del extremo.
- **`MOD` / `%`**: par/impar y lógica de posiciones.
- **`TO_CHAR(fecha, 'Mon-YYYY')`**: formato de fecha como texto.
- **`MODE() WITHIN GROUP`**: moda estadística (ordered-set aggregate).
- **`UNION ALL`**: apila filas de dos consultas (vertical), conserva duplicados.
- **Fechas**: `DATE()` / `::date` para aritmética real; nunca `EXTRACT(DAY)` (bordes de mes).
  **`MAKE_DATE(año, mes, día)`** construye un `DATE` desde enteros separados.
- **Porcentaje con agregación condicional**: `SUM(CASE WHEN cond THEN 1 ELSE 0 END)*100.0/COUNT(*)`
  o, más limpio, `COUNT(*) FILTER (WHERE cond)*100.0/COUNT(*)`. Clasificar, no filtrar
  con `WHERE` (que borra filas y deja sin denominador). `100.0` fuerza división real.
- **NULL — lógica de tres valores**: una condición puede ser TRUE/FALSE/**NULL**, y NULL
  nunca es "verdadero". Para vacíos se usa **`IS NULL`**, nunca `= NULL` ni `OR NULL`
  (ambos dan NULL y no atrapan nada). `COALESCE(col, valor)` rellena nulos.

## Criterio / pensamiento crítico (notas de riesgo)

- **No tragar soluciones solo porque "pasan"**: la oficial de *User Shopping Sprees* omite
  emparejar por `user_id` y es lógicamente incorrecta aunque pase; la versión correcta
  empareja por usuario. Verificar la lógica, no solo el "Accepted".
- **Umbrales dinámicos, no hardcodeados**: *Supercloud* debe comparar contra
  `(SELECT COUNT(DISTINCT ...))`, no un número escrito a mano (frágil si cambian los datos).
- **"Corre pero miente"**: `NULL` en aritmética, `ROW_NUMBER` vs `DENSE_RANK` con empates,
  `EXTRACT(DAY)` en bordes de mes. Caso real (#37): `OR NULL` daba **3.0**; con `IS NULL`
  el valor correcto era **5.5** — el número en pantalla no prueba que la lógica esté bien.
- **No sumar identificadores** (#36): `SUM(caller_id)` no tiene sentido (un id es etiqueta,
  no magnitud). "Cuántos registros hay" es siempre `COUNT`, nunca `SUM`/`AVG` de un id.
