-- ============================================================
-- DataLemur | Rolling Average Tweets
-- Fuente     : Twitter | Dificultad: MEDIUM
-- Motor      : PostgreSQL 14
-- Conceptos  : Funcion ventana con MARCO (window frame):
--              AVG() OVER (... ROWS BETWEEN n PRECEDING AND CURRENT ROW),
--              promedio movil (rolling average)
-- URL        : https://datalemur.com/questions/rolling-average-tweets
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Promedio movil de 3 dias del tweet_count por usuario. Para cada fecha,
--   el promedio de esa fecha y las 2 anteriores. Redondear a 2 decimales.
--
-- ESQUEMA:
--   tweets(user_id INTEGER, tweet_date TIMESTAMP, tweet_count INTEGER)
--   -- OJO: la tabla se llama "tweets" (con s), no "tweet".
-- ============================================================

-- Solucion:
SELECT
    user_id,
    tweet_date,
    ROUND(AVG(tweet_count) OVER (
        PARTITION BY user_id
        ORDER BY tweet_date
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS rolling_avg_3d
FROM tweets;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "Para cada fila (usuario+fecha), calcula el promedio de tweet_count
--   mirando una ventana deslizante: la fila actual y las 2 anteriores del
--   mismo usuario, en orden de fecha. Redondea a 2 decimales."
--   Ej. (dias 1..5 con counts 2,1,3,4,5):
--     dia1: 2/1=2.00 | dia2: (2+1)/2=1.50 | dia3: (2+1+3)/3=2.00
--     dia4: (1+3+4)/3=2.67 | dia5: (3+4+5)/3=4.00  (ventana de 3 se desliza)
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - GROUP BY no sirve: necesitas UNA fila por fecha, cada una con su
--     propio promedio movil. Eso exige funcion ventana (conserva filas).
--   - Las agregaciones (AVG, SUM, COUNT) tambien pueden ser funciones
--     ventana con OVER, y traen el MARCO DE VENTANA (window frame):
--     ROWS BETWEEN 2 PRECEDING AND CURRENT ROW = "la fila actual + las 2
--     anteriores" = los 3 dias. Ese marco es lo que hace el "rolling".
--   - PARTITION BY user_id: el promedio movil no mezcla usuarios.
--   - ORDER BY tweet_date: "las 2 anteriores" solo tiene sentido con las
--     filas ordenadas por fecha.
--   - Al inicio (dias 1 y 2) hay menos de 3 filas, asi que promedia las que
--     hay (por eso 2.00 y 1.50).
--   - NO necesita subconsulta: solo se muestra la columna, no se filtra por ella.
--   - Anatomia de parentesis: ROUND( AVG(tweet_count) OVER ( ... ) , 2 ).
--     AVG(tweet_count) cierra su propio parentesis; OVER (...) es otro par.
--
--   OTROS MARCOS utiles:
--     ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW = total acumulado (running total)
--     ROWS BETWEEN 4 PRECEDING AND CURRENT ROW = rolling de 5
--   Muy usado en series de tiempo: ventas moviles, saldos promedio, tendencias.
-- ============================================================
