-- ============================================================
-- DataLemur | Teams Power Users
-- Fuente     : Microsoft | Dificultad: Easy
-- Motor      : PostgreSQL 14
-- Conceptos  : ORDER BY ... DESC + LIMIT (ranking "top N"),
--              GROUP BY, COUNT, filtro de mes
-- URL        : https://datalemur.com/questions/teams-power-users
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Identificar los 2 "Power Users" que enviaron mas mensajes en
--   AGOSTO 2022. Mostrar su ID y el total de mensajes, en orden
--   descendente por cantidad de mensajes.
--   Asuncion: no hay empates en la cantidad de mensajes.
--
-- ESQUEMA:
--   messages(message_id INTEGER, sender_id INTEGER, receiver_id INTEGER,
--            content VARCHAR, sent_date DATETIME)
-- ============================================================

-- Solucion:
SELECT sender_id, COUNT(*) AS message_count
FROM messages
WHERE sent_date BETWEEN '2022-08-01' AND '2022-09-01'
GROUP BY sender_id
ORDER BY message_count DESC
LIMIT 2;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "De la tabla messages, quedate con los enviados en agosto 2022,
--   agrupa por remitente y cuenta cuantos mensajes envio cada uno.
--   Ordena de mayor a menor por esa cantidad y quedate solo con los
--   2 primeros. Muestra el remitente y su total de mensajes."
--
-- RAZONAMIENTO / LECCION CLAVE:
--   - "Top N" NO es un filtro de condicion (eso seria HAVING). Es un
--     RANKING con corte: ORDER BY ... DESC (ordena mayor a menor) +
--     LIMIT N (toma los N primeros).
--       * HAVING   = "quedate con los grupos que cumplen tal condicion"
--       * ORDER BY + LIMIT = "ordena todos y toma los N primeros"
--   - El filtro es AGOSTO, un solo mes (no todo el anio). Copiar el
--     rango de anio de otro ejercicio contaria mensajes de junio, etc.
--     -> "corre pero miente" con conteo inflado.
--   - Se puede usar el alias message_count en el ORDER BY porque este
--     se ejecuta DESPUES del SELECT (el alias ya existe). En el WHERE
--     no se podria (WHERE corre antes del SELECT).
--   - La "Asuncion: no hay empates" hace que LIMIT 2 sea inequivoco;
--     con empate en el 2do puesto, LIMIT 2 seria ambiguo.
--   - Borde de fechas: BETWEEN incluye extremos. Version blindada:
--     sent_date >= '2022-08-01' AND sent_date < '2022-09-01'.
-- ============================================================
