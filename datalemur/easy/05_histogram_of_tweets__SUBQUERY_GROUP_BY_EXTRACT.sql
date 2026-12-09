-- ============================================================
-- DataLemur | Histogram of Tweets
-- Fuente     : Twitter | Dificultad: Easy
-- Motor      : PostgreSQL 14
-- Conceptos  : Subconsulta en FROM, doble agregacion (COUNT sobre
--              COUNT), EXTRACT (filtro de anio), alias obligatorio
-- URL        : https://datalemur.com/questions/sql-histogram-tweets
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Histograma de tweets por usuario en 2022. Salida: la cantidad
--   de tweets como "bucket" y cuantos usuarios caen en ese bucket.
--   (Agrupar usuarios por # de tweets posteados en 2022 y contar
--    cuantos usuarios hay en cada grupo.)
--
-- ESQUEMA:
--   tweets(tweet_id INTEGER, user_id INTEGER, msg VARCHAR, tweet_date TIMESTAMP)
-- ============================================================

-- Solucion:
SELECT
    tweets_posted AS tweet_bucket,
    COUNT(*)      AS users_num
FROM (
    -- PASO INTERNO: cuantos tweets publico cada usuario en 2022
    SELECT
        user_id,
        COUNT(*) AS tweets_posted
    FROM tweets
    WHERE EXTRACT(YEAR FROM tweet_date) = 2022
    GROUP BY user_id
) AS sub
GROUP BY tweets_posted;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   PASO INTERNO (parentesis): "De la tabla tweets, quedate solo
--   con los de 2022, agrupa por usuario, y cuenta cuantos tweets
--   tiene cada uno (tweets_posted). Esto da una tabla temporal
--   (usuario, cantidad_de_tweets) llamada sub."
--   PASO EXTERNO: "Toma esa tabla temporal y agrupa sus filas por
--   tweets_posted (todos los usuarios con la misma cantidad juntos).
--   Cuenta cuantos usuarios hay en cada grupo (users_num). Muestra
--   la cantidad de tweets como tweet_bucket y ese conteo de usuarios."
--   RESUMEN: "Cuenta tweets por usuario, y luego cuenta usuarios por
--   cada cantidad de tweets." Dos conteos anidados.
--
-- RAZONAMIENTO / LECCION CLAVE:
--   - "bucket" = clase/intervalo de un histograma (como en estadistica).
--     No se crea a mano la lista 1,2,3...; EMERGE del GROUP BY externo.
--     SQL es DECLARATIVO: describes que quieres, no como construirlo.
--   - Se necesitan DOS pasos porque hay DOS niveles de conteo:
--     (1) tweets por usuario  -> (2) usuarios por cantidad de tweets.
--     Un solo GROUP BY no puede contar dos cosas en dos niveles.
--   - tweet_bucket NO es columna de la tabla: es el conteo interno
--     (tweets_posted) renombrado. Nacio del COUNT del paso interno.
--   - "AS sub" es OBLIGATORIO: en PostgreSQL toda subconsulta en el
--     FROM debe tener alias, aunque no se use explicitamente.
--   - Filtro de anio: EXTRACT(YEAR FROM tweet_date) = 2022. (Alternativa
--     con rango: tweet_date >= '2022-01-01' AND < '2023-01-01', mas
--     rapida en tablas grandes por uso de indices.)
-- ============================================================
