-- ============================================================
-- INTRO TO SQL (Kaggle) — LECCIÓN 2: GROUP BY, HAVING & COUNT
-- Tabla: full (dataset: hacker_news) — posts y comentarios
-- ------------------------------------------------------------
-- Columnas usadas:
--   by       TEXT      -- autor del post. OJO: 'by' es palabra reservada
--                      --   en SQL → como nombre de columna necesita `backticks`
--   parent   INTEGER   -- id del comentario/post al que responde
--   id       INTEGER   -- id único del post
--   type     TEXT      -- 'story', 'comment', etc.
--   deleted  BOOLEAN   -- True si el post fue borrado (si no, suele ser NULL)
--   time     INTEGER   -- fecha en formato timestamp Unix
--   score    INTEGER   -- puntaje
--
-- Filas de ejemplo (representativas — el preview real traía muchos NULL):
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
-- NOTA: la columna del autor se llama `by` (no 'author'). Se renombra
-- con AS author porque el corrector espera ese nombre.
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
--   ACLARACIÓN IMPORTANTE: que dé 0 NO es un error. La solución oficial
--   de Kaggle usa exactamente "WHERE deleted = True" y también termina
--   con num_deleted_posts = 0. Era la respuesta correcta; no hay que
--   reconfirmar nada. (En este dataset, con ese filtro, el conteo da 0.)


-- ============================================================
-- ⚠️ ERRORES QUE COMETÍ AQUÍ (y cómo se corrigen)
-- ------------------------------------------------------------
-- 1) Agrupé por la columna equivocada:
--        SELECT id, COUNT(1) ... GROUP BY id
--    → 'id' es único por fila, así no cuenta posts por persona.
--      El autor está en la columna `by`. Correcto: GROUP BY `by`.
--
-- 2) Usé el umbral del ejemplo (> 10) en vez del que pedía el
--    enunciado (> 10000). Siempre leer el número exacto del ejercicio.
--
-- 3) No renombré la columna del autor:
--        SELECT `by`, COUNT(1) AS NumPosts
--    → el checker se quejó: "columns should be NumPosts and author".
--      Correcto: SELECT `by` AS author, ...
--
-- 4) Confundí HAVING con WHERE en el ejercicio de borrados:
--        ... GROUP BY deleted HAVING COUNT(1) > true
--    → BadRequest. No hacía falta agrupar nada; solo contar filas
--      filtradas. Correcto: SELECT COUNT(1) ... WHERE deleted = True.
-- ============================================================

-- ============================================================
-- 📝 NOTAS CONCEPTUALES
-- ------------------------------------------------------------
-- • WHERE vs HAVING:
--     WHERE  → filtra FILAS *antes* de agrupar.
--     HAVING → filtra GRUPOS *después* de un GROUP BY.
--   Si no hay GROUP BY, se usa WHERE (como en el conteo de borrados).
--
-- • COUNT(1) cuenta FILAS, no columnas. El "1" es una marca por fila;
--   no mira ninguna columna. Equivale a COUNT(*).
--     - COUNT(1) / COUNT(*)  → cuenta TODAS las filas.
--     - COUNT(columna)       → cuenta solo las filas donde esa columna
--                              NO es NULL.
--   En tablas sin NULL en esa columna, dan el mismo número.
--
-- • ¿COUNT necesita GROUP BY? NO.
--     - COUNT solo               → un único número (toda la tabla).
--     - columna + COUNT juntos   → ahí SÍ se necesita GROUP BY,
--                                  para saber a qué grupo pertenece
--                                  cada conteo.
--
-- • Toda columna del SELECT que no sea una agregación (COUNT/AVG/SUM...)
--   debe estar también en el GROUP BY.
--
-- • `by` es palabra reservada (GROUP BY, ORDER BY). Como nombre de
--   columna se protege con backticks: `by`.
-- ============================================================
