-- ##############################################################
-- INTRO TO SQL (Kaggle) — REFERENCIA COMPLETA DE QUERIES
-- --------------------------------------------------------------
-- Cada lección trae: ficha de la tabla (columnas + tipos + filas
-- de ejemplo), query de exploración, las queries con su OUTPUT real
-- comentado debajo, los ERRORES que cometí (y su corrección), y
-- NOTAS conceptuales. Al final hay un GLOSARIO general.
--
-- ÍNDICE
--   Lección 1 — SELECT, FROM & WHERE        (openaq / global_air_quality)
--   Lección 2 — GROUP BY, HAVING & COUNT    (hacker_news / full)
--   Lección 3 — ORDER BY                    (world_bank / international_education)
--   Lección 4 — AS & WITH (alias y CTEs)    (chicago_taxi_trips / taxi_trips)
--   Lección 5 — JOINING DATA (JOIN + LIKE)  (stackoverflow / posts_*)
--   Glosario general
-- ##############################################################


-- ------------------------------------------------------------
-- PLANTILLA: cómo se ejecuta CUALQUIER query en Kaggle
-- El SQL es solo el texto de la consulta. En el notebook siempre se
-- envuelve en este mismo patrón de Python; solo cambian los nombres.
-- ------------------------------------------------------------
--   mi_query = """
--              SELECT ...
--              FROM `proyecto.dataset.tabla`
--              WHERE ...
--              """
--   safe_config = bigquery.QueryJobConfig(maximum_bytes_billed=10**10)
--   mi_query_job = client.query(mi_query, job_config=safe_config)  # manda la query
--   mi_result    = mi_query_job.to_dataframe()   # resultado como DataFrame
--   print(mi_result.head())
--   q_1.check()   # el corrector valida (o q_2, q_3, ... según el ejercicio)
--
-- Patrón que se repite SIEMPRE (los famosos huecos ____):
--   <nombre>_query_job = client.query(<nombre>_query, job_config=safe_config)
--   <nombre>_result    = <nombre>_query_job.to_dataframe()
-- ------------------------------------------------------------



-- ============================================================
-- LECCIÓN 1: SELECT, FROM & WHERE
-- Tabla: global_air_quality (dataset: openaq) — mediciones de contaminación
-- ------------------------------------------------------------
-- Columnas usadas:
--   location   TEXT      -- nombre del sitio de medición
--   city       TEXT      -- ciudad
--   country    TEXT      -- país (ej: 'US', 'PL')
--   pollutant  TEXT      -- contaminante (ej: 'bc')
--   value      FLOAT     -- valor medido
--   unit       TEXT      -- unidad (ej: 'µg/m³', 'ppm')
--   timestamp  TIMESTAMP -- fecha/hora de la medición
--
-- Filas de ejemplo (reales del preview):
--   location               | city    | country | pollutant | value   | unit  | timestamp
--   Borówiec, ul. Drapałka | Borówiec| PL      | bc        | 0.85217 | µg/m³ | 2022-04-28 07:00:00
--   Kraków, ul. Bulwarowa  | Kraków  | PL      | bc        | 0.91284 | µg/m³ | 2022-04-27 23:00:00
-- ============================================================

-- Explorar la tabla:
SELECT *
FROM `bigquery-public-data.openaq.global_air_quality`
LIMIT 10;

-- Ejemplo del tutorial: la ciudad de las filas donde el país es 'US'
SELECT city
FROM `bigquery-public-data.openaq.global_air_quality`
WHERE country = 'US';
-- Resultado: (no capturé el output; forma esperada: una columna 'city'.)

-- Ejercicio 1: ¿qué países reportan en unidades "ppm"?
SELECT country
FROM `bigquery-public-data.openaq.global_air_quality`
WHERE unit = 'ppm';
-- Resultado (real, primeras filas — salen con duplicados):
--   country → AR, AR, AR, AR, CO, ...
--   (Argentina y Colombia entre los que reportan en ppm. Con
--    SELECT DISTINCT country saldría cada país una sola vez.)

-- Ejercicio 2: todas las columnas de las filas con contaminación = 0
SELECT *
FROM `bigquery-public-data.openaq.global_air_quality`
WHERE value = 0;
-- Resultado (real, primeras filas):
--   location                              | city                | country | pollutant | value | unit  | timestamp
--   Koszalin, ul. Armii Krajowej          | Koszalin            | PL      | bc        | 0.0   | µg/m³ | 2022-05-05 01:00:00
--   Żary, ul. Szymanowskiego 8            | Żary                | PL      | bc        | 0.0   | µg/m³ | 2022-05-02 12:00:00
--   Kraków, ul. Bulwarowa                 | Kraków              | PL      | bc        | 0.0   | µg/m³ | 2022-04-08 04:00:00

-- Bonus: SELECT DISTINCT elimina duplicados
SELECT DISTINCT country
FROM `bigquery-public-data.openaq.global_air_quality`
WHERE unit = 'ppm';

-- ⚠️ ERRORES QUE COMETÍ:
--   1) Escribí SQL como código Python suelto (first_query = SELECT ...)
--      → hay que envolverlo en comillas triples """ ... """.
--   2) Dejé "=" solo y """ en la línea de abajo → el = """ va en la misma línea.
--   3) Dejé el hueco ____ sin llenar → .head() da AttributeError.
--      Correcto: results = query_job.to_dataframe()



-- ============================================================
-- LECCIÓN 2: GROUP BY, HAVING & COUNT
-- Tabla: full (dataset: hacker_news) — posts y comentarios
-- ------------------------------------------------------------
-- Columnas usadas:
--   by       TEXT      -- autor ('by' es palabra reservada → usar `backticks`)
--   parent   INTEGER   -- id del post al que responde
--   id       INTEGER   -- id único del post
--   type     TEXT      -- 'story', 'comment', etc.
--   deleted  BOOLEAN   -- True si fue borrado (si no, suele ser NULL)
--   time     INTEGER   -- timestamp Unix
--   score    INTEGER   -- puntaje
--
-- Filas de ejemplo (representativas — el preview traía muchos NULL):
--   by      | parent | id | type    | deleted | score
--   pg      | NULL   | 1  | story   | NULL    | 57
--   patio11 | 1      | 2  | comment | NULL    | NULL
-- ============================================================

-- Explorar la tabla:
SELECT *
FROM `bigquery-public-data.hacker_news.full`
LIMIT 10;

-- Ejemplo del tutorial: comentarios padre con más de 10 respuestas
SELECT parent, COUNT(1) AS NumPosts
FROM `bigquery-public-data.hacker_news.full`
GROUP BY parent
HAVING COUNT(1) > 10;

-- Ejercicio 1: autores con más de 10.000 posts
SELECT `by` AS author, COUNT(1) AS NumPosts
FROM `bigquery-public-data.hacker_news.full`
GROUP BY `by`
HAVING COUNT(1) > 10000;
-- Resultado (real):
--   author   | NumPosts
--   wmf      | 21358
--   rsynnott | 13139
--   simonh   | 11553
--   mirimir  | 10309
--   mtgx     | 10058

-- Ejercicio 2: cuántos comentarios fueron borrados
SELECT COUNT(1) AS num_deleted_posts
FROM `bigquery-public-data.hacker_news.full`
WHERE deleted = True;
-- Resultado: num_deleted_posts = 0
--   ACLARACIÓN: NO es un error. La solución oficial de Kaggle también
--   usa "WHERE deleted = True" y da 0. Es la respuesta correcta.

-- ⚠️ ERRORES QUE COMETÍ:
--   1) GROUP BY id (id es único) en vez de GROUP BY `by` (el autor).
--   2) Umbral > 10 (del ejemplo) en vez de > 10000 (del enunciado).
--   3) No renombré: el checker pidió columnas 'author' y 'NumPosts'.
--   4) Usé HAVING con GROUP BY para contar borrados → BadRequest.
--      No hacía falta agrupar: SELECT COUNT(1) ... WHERE deleted = True.



-- ============================================================
-- LECCIÓN 3: ORDER BY
-- Tabla: international_education (dataset: world_bank_intl_education)
-- ------------------------------------------------------------
-- Columnas usadas:
--   country_name    TEXT     -- nombre del país (ej: 'Chad')
--   country_code    TEXT     -- código (ej: 'TCD')
--   indicator_name  TEXT     -- nombre del indicador
--   indicator_code  TEXT     -- código (ej: 'SE.XPD.TOTL.GD.ZS')
--   value           FLOAT    -- valor medido
--   year            INTEGER  -- año
--
-- Filas de ejemplo (reales del preview):
--   country_name | country_code | indicator_name                      | indicator_code | value    | year
--   Chad         | TCD          | Enrolment in lower secondary edu... | UIS.E.2        | 321921.0 | 2012
-- ============================================================

-- Explorar la tabla:
SELECT *
FROM `bigquery-public-data.world_bank_intl_education.international_education`
LIMIT 10;

-- Ejercicio 1: países que más gastan (% del PIB) en educación, 2010-2017
SELECT country_name, AVG(value) AS avg_ed_spending_pct
FROM `bigquery-public-data.world_bank_intl_education.international_education`
WHERE indicator_code = 'SE.XPD.TOTL.GD.ZS'
  AND year BETWEEN 2010 AND 2017
GROUP BY country_name
ORDER BY avg_ed_spending_pct DESC;
-- Resultado (real, primeras filas):
--   Cuba 12.837270 | Micronesia, Fed.Sts. 12.467750 | Solomon Islands 10.001080
--   Moldova 8.372153 | Namibia 8.349610

-- Ejercicio 2: códigos de indicador con al menos 175 registros en 2016
SELECT indicator_name, indicator_code, COUNT(1) AS num_rows
FROM `bigquery-public-data.world_bank_intl_education.international_education`
WHERE year = 2016
GROUP BY indicator_name, indicator_code
HAVING COUNT(1) >= 175
ORDER BY num_rows DESC;
-- Resultado (real, primeras filas):
--   Population growth (annual %)    | SP.POP.GROW       | 232
--   Population, total               | SP.POP.TOTL       | 232
--   Internet users (per 100 people) | IT.NET.USER.P2    | 223

-- ⚠️ ERRORES QUE COMETÍ:
--   Ej.1: usé COUNT(value) en vez de AVG(value); olvidé country_name en
--         el SELECT; faltó AND year BETWEEN 2010 AND 2017; ORDER BY vacío.
--   Ej.2: GROUP BY incompleto (deben ir ambas columnas); usé > 175 en vez
--         de >= 175; faltó ORDER BY num_rows DESC.



-- ============================================================
-- LECCIÓN 4: AS & WITH (alias y CTEs)
-- Tabla: taxi_trips (dataset: chicago_taxi_trips) — viajes de taxi
-- ------------------------------------------------------------
-- Columnas usadas:
--   trip_start_timestamp  TIMESTAMP -- inicio del viaje
--   trip_end_timestamp    TIMESTAMP -- fin del viaje
--   trip_seconds          INTEGER   -- duración en segundos
--   trip_miles            FLOAT     -- distancia en millas
--
-- Filas de ejemplo (reales del preview):
--   trip_start_timestamp | trip_end_timestamp  | trip_seconds | trip_miles
--   2016-02-01 17:45:00  | 2016-02-01 17:45:00 | 210          | 1.0
-- ============================================================

-- Explorar la tabla:
SELECT *
FROM `bigquery-public-data.chicago_taxi_trips.taxi_trips`
LIMIT 10;

-- Ejercicio 3: número de viajes por año
SELECT EXTRACT(YEAR FROM trip_start_timestamp) AS year,
       COUNT(1) AS num_trips
FROM `bigquery-public-data.chicago_taxi_trips.taxi_trips`
GROUP BY year
ORDER BY year;
-- Resultado (real): 2013→47108387 | 2014→33689489 | 2015→34759549
--                   2016→25907313 | 2017→14799687 | ... (baja hasta 2023)

-- Ejercicio 4: viajes por mes, solo en 2016
SELECT EXTRACT(MONTH FROM trip_start_timestamp) AS month,
       COUNT(1) AS num_trips
FROM `bigquery-public-data.chicago_taxi_trips.taxi_trips`
WHERE EXTRACT(YEAR FROM trip_start_timestamp) = 2016
GROUP BY month
ORDER BY month;
-- Resultado (real): 1→2271440 | 2→2338006 | 3→2648604 | 4→2630693
--                   ... (hasta 12→1413326)

-- Ejercicio 5 (el difícil): viajes y velocidad promedio por hora, ene-mar 2016
WITH RelevantRides AS
(
    SELECT trip_start_timestamp, trip_miles, trip_seconds
    FROM `bigquery-public-data.chicago_taxi_trips.taxi_trips`
    WHERE trip_start_timestamp > '2016-01-01'
      AND trip_start_timestamp < '2016-04-01'
      AND trip_seconds > 0
      AND trip_miles > 0
)
SELECT EXTRACT(HOUR FROM trip_start_timestamp) AS hour_of_day,
       COUNT(1) AS num_trips,
       3600 * SUM(trip_miles) / SUM(trip_seconds) AS avg_mph
FROM RelevantRides
GROUP BY hour_of_day
ORDER BY hour_of_day;
-- Resultado (real): 0→155652/16.51 | 1→135499/16.37 | 2→114019/15.35
--                   3→95373/14.95 | ... (hasta la hora 23)

-- ⚠️ ERRORES / TROPIEZOS:
--   0) Intenté correr en Colab → KaggleApiHTTPError 400 (sin credenciales).
--      Estos ejercicios se hacen DENTRO de Kaggle.
--   Ej.5 (CTE): repetí una columna y olvidé trip_miles; fechas sin comillas.
--   Ej.5 (SELECT final): faltó AS hour_of_day; faltó avg_mph; coma de más;
--        GROUP BY/ORDER BY usaban "HOUR" en vez del alias hour_of_day.



-- ============================================================
-- LECCIÓN 5: JOINING DATA (JOIN + LIKE)
-- Dataset: stackoverflow — dos tablas conectadas por parent_id = id
-- ------------------------------------------------------------
-- posts_questions (preguntas): id, title, tags, owner_user_id
-- posts_answers   (respuestas): id, parent_id, owner_user_id, body
-- VÍNCULO: posts_answers.parent_id = posts_questions.id
--
-- Filas de ejemplo (reales del preview):
--   posts_questions: 324003 | Primitive recursion | haskell|lambda|... | 41000
--   posts_answers:   18      | parent_id=17        | <p>For a table...
--
-- NOTA de cuota: dataset grande → safe_config usa 27*10**10 (no 10**10).
-- ============================================================

-- Ejercicio 3: preguntas con el tema "bigquery" en sus tags
SELECT id, title, owner_user_id
FROM `bigquery-public-data.stackoverflow.posts_questions`
WHERE tags LIKE '%bigquery%';
-- Resultado (real, primeras filas):
--   64345717 | Loop by array and union looped result... | 13304769
--   64610766 | BigQuery Transfer jobs from S3 stuck...  | 14549617

-- Ejercicio 4 (primer JOIN): respuestas a preguntas sobre "bigquery"
SELECT a.id, a.body, a.owner_user_id
FROM `bigquery-public-data.stackoverflow.posts_answers` AS a
INNER JOIN `bigquery-public-data.stackoverflow.posts_questions` AS q
    ON q.id = a.parent_id
WHERE q.tags LIKE '%bigquery%';
-- Resultado (real, primeras filas):
--   67845299 | <p>Thanks! I hadn't used a cross join... | 16131624
--   67847870 | <p><strong>It is NOT free.</strong>...   | 2508468

-- Ejercicio 5: usuarios "expertos" en bigquery y cuántas respuestas escribieron
SELECT a.owner_user_id AS user_id,
       COUNT(1) AS number_of_answers
FROM `bigquery-public-data.stackoverflow.posts_answers` AS a
INNER JOIN `bigquery-public-data.stackoverflow.posts_questions` AS q
    ON q.id = a.parent_id
WHERE q.tags LIKE '%bigquery%'
GROUP BY a.owner_user_id;
-- Resultado (real, primeras filas):
--   4696015 | 16 | 651174 | 5 | 1220188 | 1 | 14646467 | 1 | 1562121 | 1

-- ⚠️ ERRORES QUE COMETÍ:
--   1) WHERE '%bigquery%' (sin columna ni operador) → WHERE tags LIKE '%bigquery%'.
--   2) No renombré a.owner_user_id AS user_id (el enunciado lo pedía).



-- ##############################################################
-- GLOSARIO GENERAL (lo que más me costó, en un solo lugar)
-- --------------------------------------------------------------
-- WHERE vs HAVING
--   WHERE  filtra FILAS antes de agrupar.
--   HAVING filtra GRUPOS después del GROUP BY.
--   Sin GROUP BY se usa WHERE.
--
-- COUNT
--   COUNT(1) = COUNT(*) → cuenta TODAS las filas (no mira columnas).
--   COUNT(columna)      → cuenta solo filas donde esa columna NO es NULL.
--   COUNT solo          → un número (toda la tabla), NO necesita GROUP BY.
--   columna + COUNT     → ahí SÍ hace falta GROUP BY.
--
-- GROUP BY
--   Toda columna del SELECT que no sea agregación (COUNT/AVG/SUM...)
--   debe estar también en el GROUP BY. La columna agregada (value)
--   NO va en el GROUP BY: va dentro de AVG()/SUM()/COUNT().
--
-- ORDER BY
--   ASC (por defecto) = menor→mayor; DESC = mayor→menor.
--   Se puede ordenar por el alias definido con AS.
--
-- AS (alias)
--   Renombra una columna/tabla en el resultado. Sin AS, una agregación
--   sale con nombre feo (f0_). El checker suele exigir nombres exactos.
--
-- WITH (CTE)
--   Crea una "tabla temporal" para filtrar/reducir primero y calcular
--   después sobre ese subconjunto. El CTE solo selecciona/filtra.
--
-- EXTRACT
--   EXTRACT(YEAR|MONTH|HOUR FROM timestamp) saca una parte de una fecha.
--
-- LIKE + %
--   Búsqueda de texto parcial. '%x%' = contiene x. Se usa LIKE, no =.
--
-- JOIN + ON
--   JOIN combina dos tablas. INNER JOIN conserva solo coincidencias en
--   ambas. ON es la regla de emparejamiento (qué columna = qué columna).
--   Alias de tabla (AS a / AS q) acortan y evitan ambigüedad de nombres.
--
-- Rutas de tabla
--   Siempre `proyecto.dataset.tabla` entre backticks en el FROM.
--
-- Patrón Python en Kaggle
--   query → QueryJobConfig(safe_config) → client.query(...) →
--   .to_dataframe() → q_N.check(). Rellenar SIEMPRE los huecos ____.
-- ##############################################################
