-- ============================================================
-- DataLemur | Spotify Streaming History
-- Fuente     : Spotify | Dificultad: MEDIUM
-- Motor      : PostgreSQL 14
-- Conceptos  : FULL OUTER JOIN, COALESCE (NULL -> 0), aritmetica con NULL,
--              subconsulta con agregacion; alternativa con UNION ALL
-- URL        : https://datalemur.com/questions/spotify-streaming-history
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Conteo acumulado de reproducciones por (user_id, song_id) hasta el
--   2022-08-04, combinando el historico (songs_history) con la semana
--   actual (songs_weekly, contada hasta esa fecha). Orden descendente.
--   Puede haber usuarios/canciones nuevos en weekly que no estan en history,
--   y debe incluirse el historico de history.
--
-- ESQUEMA:
--   songs_history(history_id, user_id, song_id, song_plays)
--   songs_weekly(user_id, song_id, listen_time TIMESTAMP)
-- ============================================================

-- SOLUCION 1 (la mia): FULL OUTER JOIN + COALESCE
SELECT
    COALESCE(sub.user_id, sh.user_id) AS user_id,
    COALESCE(sub.song_id, sh.song_id) AS song_id,
    (COALESCE(sh.song_plays, 0) + COALESCE(song_plays_sub, 0)) AS song_plays
FROM (
    SELECT user_id, song_id, COUNT(*) AS song_plays_sub
    FROM songs_weekly
    WHERE listen_time <= '2022-08-04 23:59:59'
    GROUP BY user_id, song_id
) AS sub
FULL OUTER JOIN songs_history AS sh
    ON sh.user_id = sub.user_id AND sh.song_id = sub.song_id
ORDER BY song_plays DESC;

-- SOLUCION 2 (oficial): UNION ALL (apilar y sumar) - evita los NULL
SELECT user_id, song_id, SUM(song_plays) AS song_plays
FROM (
    SELECT user_id, song_id, song_plays
    FROM songs_history
    UNION ALL
    SELECT user_id, song_id, 1 AS song_plays
    FROM songs_weekly
    WHERE listen_time <= '2022-08-04 23:59:59'
) AS report
GROUP BY user_id, song_id
ORDER BY song_plays DESC;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   SOL 1 (horizontal): "Cuenta las reproducciones de la semana por
--   (usuario,cancion). Unelas LADO A LADO con el historico via FULL OUTER
--   JOIN (conserva ambos lados). Suma historico + semanal, tratando los
--   huecos (NULL) como 0."
--   SOL 2 (vertical): "Apila (UNION ALL) las filas del historico y una fila
--   por cada reproduccion de la semana; agrupa por (usuario,cancion) y suma."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - FULL OUTER JOIN: conserva filas de AMBAS tablas. Aqui es necesario
--     porque hay (a) usuarios/canciones nuevos solo en weekly y (b) historico
--     que puede no tener fila en weekly. LEFT JOIN solo protegeria un lado.
--     Familia completa: INNER, LEFT, RIGHT, FULL OUTER, SELF, CROSS.
--   - COALESCE(x, 0): rellena los NULL que deja el FULL OUTER JOIN. Como
--     CUALQUIER lado puede ser NULL, hay que poner COALESCE en AMBOS terminos
--     de la suma (no en uno solo). NULL + algo = NULL ("corre pero miente").
--   - COALESCE(sub.user_id, sh.user_id): el id tambien puede venir de un lado
--     u otro, asi que se toma el que exista.
--   - Fecha con comillas y formato ISO: '2022-08-04 23:59:59'.
--   - UNION ALL (Solucion 2): apila filas de dos consultas con las MISMAS
--     columnas. ALL conserva duplicados (necesario aqui, no perder plays).
--     UNION a secas eliminaria duplicados. Enfoque vertical: no hay NULL que
--     rellenar porque no empareja, apila.
-- ============================================================
