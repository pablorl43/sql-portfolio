-- ============================================================
-- INTRO TO SQL (Kaggle) — LECCIÓN 5: JOINING DATA (JOIN + LIKE)
-- Dataset: stackoverflow — dos tablas que se conectan entre sí
-- ------------------------------------------------------------
-- Tabla posts_questions — preguntas. Columnas usadas:
--   id             INTEGER -- id único de la pregunta
--   title          TEXT    -- título de la pregunta
--   tags           TEXT    -- temas (ej: 'asp.net-mvc', 'haskell|lambda')
--   owner_user_id  INTEGER -- autor de la pregunta
--
--   Filas de ejemplo (reales del preview):
--     id     | title                             | tags               | owner_user_id
--     320268 | Html.ActionLink doesn't render... | asp.net-mvc        | (varía)
--     324003 | Primitive recursion               | haskell|lambda|... | 41000
--
-- Tabla posts_answers — respuestas. Columnas usadas:
--   id             INTEGER -- id único de la respuesta
--   parent_id      INTEGER -- id de la PREGUNTA que responde  ← el vínculo
--   owner_user_id  INTEGER -- autor de la respuesta
--   body           TEXT    -- texto de la respuesta
--
--   Filas de ejemplo (reales del preview):
--     id  | parent_id | owner_user_id | body
--     18  | 17        | (varía)       | <p>For a table like this:...
--     165 | 145       | (varía)       | <p>You can use a <a href...
--
-- EL VÍNCULO: posts_answers.parent_id = posts_questions.id
--   (cada respuesta apunta, con parent_id, al id de su pregunta)
--
-- NOTA de cuota: este dataset es grande. En Kaggle este ejercicio usa
--   safe_config = bigquery.QueryJobConfig(maximum_bytes_billed=27*10**10)
--   (un límite mayor que el 10**10 habitual). No cambiarlo.
-- ============================================================


-- Ejercicio 3: preguntas con el tema "bigquery" en sus tags
-- LIKE con % busca coincidencias parciales de texto.
SELECT id, title, owner_user_id
FROM `bigquery-public-data.stackoverflow.posts_questions`
WHERE tags LIKE '%bigquery%';
-- Resultado (real, primeras filas):
--   id       | title                                        | owner_user_id
--   64345717 | Loop by array and union looped result in ... | 13304769
--   64610766 | BigQuery Transfer jobs from S3 stuck pen...  | 14549617
--   64383871 | How to get sum of values in days interv...   | 12572644
--   64251948 | BigQuery get row above empty column          | 4572124
--   64323398 | SQL: Remove part of string that is in a...   | 6089137

-- Ejercicio 4 (primer JOIN): respuestas a preguntas sobre "bigquery"
SELECT a.id, a.body, a.owner_user_id
FROM `bigquery-public-data.stackoverflow.posts_answers` AS a
INNER JOIN `bigquery-public-data.stackoverflow.posts_questions` AS q
    ON q.id = a.parent_id
WHERE q.tags LIKE '%bigquery%';
-- Resultado (real, primeras filas):
--   id       | body                                    | owner_user_id
--   67845299 | <p>Thanks! I hadn't used a cross join... | 16131624
--   67847870 | <p><strong>It is NOT free.</strong>...   | 2508468
--   67854954 | <p>I think these are the urls:...        | 311130
--   67857925 | <p>I had the same issue and I resolv...  | 15799467
--   67860127 | <p>This provides you groups:...          | 436560

-- Ejercicio 5: usuarios "expertos" en bigquery y cuántas respuestas escribieron
-- Junta JOIN + WHERE(LIKE) + GROUP BY + COUNT (resumen de todo el curso).
SELECT a.owner_user_id AS user_id,
       COUNT(1) AS number_of_answers
FROM `bigquery-public-data.stackoverflow.posts_answers` AS a
INNER JOIN `bigquery-public-data.stackoverflow.posts_questions` AS q
    ON q.id = a.parent_id
WHERE q.tags LIKE '%bigquery%'
GROUP BY a.owner_user_id;
-- Resultado (real, primeras filas):
--   user_id  | number_of_answers
--   4696015  | 16
--   651174   | 5
--   1220188  | 1
--   14646467 | 1
--   1562121  | 1


-- ============================================================
-- ⚠️ ERRORES / PUNTOS FINOS DE ESTA LECCIÓN
-- ------------------------------------------------------------
-- 1) En el WHERE puse solo el patrón, sin columna ni operador:
--        WHERE '%bigquery%'
--    → Falta qué columna y cómo comparar. Correcto:
--        WHERE tags LIKE '%bigquery%'
--
-- 2) En el ejercicio 5 no renombré la columna del usuario:
--        SELECT a.owner_user_id, ...
--    → El enunciado pide que se llame user_id. Correcto:
--        SELECT a.owner_user_id AS user_id, ...
--      (mismo tipo de detalle que en la lección 2 con 'author')
-- ============================================================

-- ============================================================
-- 📝 NOTAS CONCEPTUALES
-- ------------------------------------------------------------
-- • LIKE + comodín % busca texto parcial:
--     '%bigquery%'  → contiene "bigquery" en cualquier parte
--                     (atrapa "bigquery", "bigquery-sql", "google-bigquery")
--   Se usa LIKE (no =) porque = exige coincidencia EXACTA.
--
-- • JOIN combina dos tablas para tratarlas como una sola.
--     INNER JOIN → conserva solo las filas con coincidencia en AMBAS.
--
-- • La cláusula ON es la REGLA de emparejamiento: dice qué columna de
--   una tabla equivale a qué columna de la otra.
--     ON q.id = a.parent_id
--   Significa: "une cada respuesta con su pregunta cuando el id de la
--   pregunta sea igual al parent_id de la respuesta".
--   Sin ON, SQL emparejaría cada fila con TODAS las de la otra tabla
--   (todas las combinaciones = sin sentido).
--
-- • Los alias de tabla (AS a, AS q) acortan el nombre y evitan
--   ambigüedad: como ambas tablas tienen columnas con el mismo nombre
--   (id, owner_user_id), el prefijo a. o q. dice de cuál tabla es.
--
-- • Este ejercicio junta todo: JOIN empareja, WHERE(LIKE) filtra por
--   tema, GROUP BY agrupa por usuario y COUNT cuenta sus respuestas.
-- ============================================================
