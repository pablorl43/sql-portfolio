-- ============================================================
-- DataLemur | Average Review Ratings
-- Fuente     : Amazon | Dificultad: Easy
-- Motor      : PostgreSQL 14
-- Conceptos  : AVG, ROUND, EXTRACT(MONTH), GROUP BY por dos columnas
--              (doble AGRUPACION, no doble agregacion), alias
-- URL        : https://datalemur.com/questions/sql-avg-review-ratings
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Calificacion promedio (star rating) por producto, agrupado por
--   mes. Salida: mes como numero, product_id, y promedio redondeado
--   a 2 decimales. Ordenar por mes y luego por product_id.
--
-- ESQUEMA:
--   reviews(review_id INTEGER, user_id INTEGER, submit_date DATETIME,
--           product_id INTEGER, stars INTEGER)  -- stars 1..5
-- ============================================================

-- Solucion:
SELECT
    EXTRACT(MONTH FROM submit_date) AS mth,
    product_id AS product,
    ROUND(AVG(stars), 2) AS avg_stars
FROM reviews
GROUP BY EXTRACT(MONTH FROM submit_date), product_id
ORDER BY mth, product;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "De la tabla reviews, agrupa las filas por la combinacion (mes,
--   producto). Para cada grupo, saca el promedio de la columna stars
--   y redondealo a 2 decimales. Muestra el mes como numero, el
--   producto y ese promedio. Ordena primero por mes y luego por
--   producto."
--
-- RAZONAMIENTO / LECCION CLAVE:
--   - "average star rating" = AVG(stars) : promedia los VALORES de la
--     columna stars. NO es AVG(COUNT(*)) (eso promediaria cantidades de
--     resenas, un sinsentido). AVG(columna) promedia valores; COUNT(*)
--     cuenta filas. Son preguntas distintas.
--   - NO necesita subconsulta: es UNA agregacion (AVG) con DOBLE
--     AGRUPACION (mes y producto). "Doble agrupacion" != "doble
--     agregacion". Contraste con Histogram of Tweets, que si requeria
--     subconsulta (un COUNT sobre otro COUNT).
--   - ROUND(AVG(stars), 2) : el enunciado pide 2 decimales explicito;
--     sin ROUND daria 3.3333... y el formato no coincide -> "corre pero
--     no pasa".
--   - ORDER BY mth, product : el orden de las columnas importa (mes
--     manda, producto desempata).
--   - Poner alias explicito a la columna calculada (AS avg_stars).
--     Sin alias, Postgres la nombraria "round" por la funcion externa;
--     nombrar bien las columnas de salida es parte del trabajo.
-- ============================================================
