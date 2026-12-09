-- ============================================================
-- DataLemur | Average Post Hiatus (Part 1)
-- Fuente     : Facebook | Dificultad: Easy
-- Motor      : PostgreSQL 14
-- Conceptos  : Aritmetica de fechas (MAX-MIN), cast ::date,
--              GROUP BY, HAVING, filtro de anio
-- URL        : https://datalemur.com/questions/sql-average-post-hiatus-1
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Para cada usuario que publico al menos DOS veces en 2021,
--   calcular el numero de dias entre su primer y su ultimo post
--   del anio. Salida: user_id y days_between.
--
-- ESQUEMA:
--   posts(user_id INTEGER, post_id INTEGER, post_content TEXT, post_date TIMESTAMP)
-- ============================================================

-- Solucion:
SELECT
    user_id,
    MAX(post_date::date) - MIN(post_date::date) AS days_between
FROM posts
WHERE post_date BETWEEN '2021-01-01' AND '2021-12-31'
GROUP BY user_id
HAVING COUNT(*) >= 2;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "De la tabla posts, quedate con los de 2021, agrupa por usuario,
--   y de cada usuario toma su fecha mas tardia menos su fecha mas
--   temprana (eso da los dias transcurridos). Quedate solo con los
--   usuarios que tienen 2 o mas posts. Muestra el usuario y esos dias."
--
-- RAZONAMIENTO / LECCION CLAVE:
--   - "Dias entre fechas" NO es COUNT (numero de posts). Se calcula
--     RESTANDO fechas: MAX(fecha) - MIN(fecha). Un usuario con 2 posts
--     puede tener 21 dias de diferencia, no 2. Confundir COUNT con la
--     resta de fechas = "corre pero miente".
--   - CAST ::date : post_date es TIMESTAMP (fecha+hora). Restar dos
--     timestamps devuelve un INTERVAL ("206 days 10:00:00"), no un
--     entero. Convertir con ::date recorta la hora, y restar dos
--     DATE puros da un ENTERO de dias. El corrector espera el entero.
--     (Forma estandar/portable: CAST(post_date AS date).)
--   - HAVING COUNT(*) >= 2 : "al menos dos veces" es un filtro sobre
--     el GRUPO (no sobre filas), por eso va en HAVING, no en WHERE.
--     >= es mas correcto que = porque "al menos" incluye 3, 4, ...
--   - CUIDADO borde de fechas: BETWEEN incluye ambos extremos y
--     '2021-12-31' = medianoche, asi que un post del 31-dic a las
--     14:00 podria quedar fuera. Version blindada: usar < '2022-01-01'
--     o EXTRACT(YEAR FROM post_date) = 2021.
--
--   NOTA: el "Example Output" de DataLemur es solo ilustrativo; el
--   corrector usa un dataset real distinto. Verificar con Submit,
--   no comparando con el ejemplo.
-- ============================================================
