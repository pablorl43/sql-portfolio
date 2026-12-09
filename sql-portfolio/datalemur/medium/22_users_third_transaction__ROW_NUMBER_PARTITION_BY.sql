-- ============================================================
-- DataLemur | User's Third Transaction
-- Fuente     : Uber | Dificultad: MEDIUM
-- Motor      : PostgreSQL 14
-- Conceptos  : Funcion ventana ROW_NUMBER() + PARTITION BY,
--              subconsulta para filtrar por la ventana
-- URL        : https://datalemur.com/questions/sql-third-transaction
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Obtener la TERCERA transaccion de CADA usuario. Salida:
--   user_id, spend y transaction_date.
--
-- ESQUEMA:
--   transactions(user_id INTEGER, spend DECIMAL, transaction_date TIMESTAMP)
-- ============================================================

-- Solucion:
SELECT user_id, spend, transaction_date
FROM (
    SELECT
        user_id,
        spend,
        transaction_date,
        ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY transaction_date) AS row_num
    FROM transactions
) AS sub
WHERE row_num = 3;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   INTERNO: "A cada transaccion ponle un numero: reinicia el conteo por
--   usuario (PARTITION BY user_id), numerando en orden cronologico
--   (ORDER BY transaction_date). Cada usuario tendra sus transacciones
--   numeradas 1, 2, 3..."
--   EXTERNO: "De esa tabla numerada, quedate con las que son la numero 3."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - FUNCION VENTANA vs GROUP BY: una funcion ventana calcula un valor
--     por fila mirando un grupo de filas, pero NO colapsa las filas (las
--     conserva todas y agrega una columna). GROUP BY si colapsa. Aqui hay
--     que conservar las transacciones individuales para poder senalar "la
--     tercera", asi que GROUP BY no sirve.
--   - ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY transaction_date):
--     numera 1,2,3... reiniciando por usuario (PARTITION BY) y en orden de
--     fecha (ORDER BY). El PARTITION BY es el "GROUP BY sin colapsar".
--   - Hace falta SUBCONSULTA porque no se puede filtrar por la funcion
--     ventana (row_num) en el mismo WHERE: el WHERE corre antes que el
--     SELECT (orden de ejecucion), y la ventana se calcula en el SELECT.
--     Se calcula adentro y se filtra afuera (WHERE row_num = 3).
--   - Si un usuario tiene < 3 transacciones, no aparece (nunca llega a 3),
--     lo cual es correcto: no tiene "tercera transaccion".
--
--   PATRON: "el N-esimo de cada grupo" = ROW_NUMBER OVER (PARTITION BY ...
--   ORDER BY ...) + filtrar = N. Muy usado en entrevistas (ultima compra
--   de cada cliente, evento mas reciente de cada usuario, etc.).
-- ============================================================
