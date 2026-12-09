-- ============================================================
-- DataLemur | Second Day Confirmation
-- Fuente     : TikTok | Dificultad: Easy
-- Motor      : PostgreSQL 14
-- Conceptos  : INNER JOIN, aritmetica de fechas (fecha + 1),
--              cast ::date, sensibilidad a mayusculas en strings
-- URL        : https://datalemur.com/questions/second-day-confirmation
-- ------------------------------------------------------------
-- ENUNCIADO:
--   IDs de los usuarios que NO confirmaron su registro el primer dia,
--   pero SI lo confirmaron al dia siguiente (segundo dia).
--   action_date = fecha en que activaron/confirmaron por texto.
--
-- ESQUEMA:
--   emails(email_id INTEGER, user_id INTEGER, signup_date DATETIME)
--   texts(text_id INTEGER, email_id INTEGER, signup_action VARCHAR,
--         action_date DATETIME)   -- signup_action in ('Confirmed','Not confirmed')
-- ============================================================

-- Solucion:
SELECT e.user_id
FROM emails AS e
JOIN texts AS t ON e.email_id = t.email_id
WHERE signup_action = 'Confirmed'
  AND t.action_date::date = e.signup_date::date + 1;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "Une emails con texts por email_id. Quedate con las confirmaciones
--   ('Confirmed') donde la fecha de accion sea exactamente el dia
--   siguiente a la fecha de registro. Muestra el user_id."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - "segundo dia" = dia siguiente = signup_date + 1 (NO +2).
--     Dia 1 = registro; dia 2 = un dia despues.
--   - NUNCA usar EXTRACT(DAY FROM fecha) para aritmetica de dias:
--     EXTRACT(DAY) devuelve solo el NUMERO del dia del mes (14, 31...),
--     perdiendo mes y anio. Se rompe en bordes de mes:
--     31-ene + 1 dia = 1-feb, pero EXTRACT daria "1 = 31+1 = 32" -> falso.
--   - FORMA CORRECTA: operar sobre fechas COMPLETAS.
--       Opcion A: t.action_date::date - e.signup_date::date = 1
--       Opcion B: t.action_date::date = e.signup_date::date + 1
--     Restar/sumar sobre ::date entiende bien los saltos de mes y anio
--     (30-dic-2021 -> 1-ene-2022 tambien funciona).
--   - MAYUSCULAS en strings: la columna guarda 'Confirmed' (con C
--     mayuscula). SQL distingue mayusculas en el CONTENIDO de los
--     strings, asi que 'confirmed' no haria match -> 0 filas.
--   - El ::date recorta la hora del timestamp (mismo cast de Post Hiatus).
-- ============================================================
