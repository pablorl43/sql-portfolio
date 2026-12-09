-- ============================================================
-- DataLemur | Cities With Completed Trades
-- Fuente     : Robinhood | Dificultad: Easy
-- Motor      : PostgreSQL 14
-- Conceptos  : INNER JOIN + GROUP BY + COUNT + ORDER BY + LIMIT,
--              orden correcto de clausulas, alias de tabla
-- URL        : https://datalemur.com/questions/completed-trades
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Top 3 ciudades con mayor numero de trade orders COMPLETADAS,
--   en orden descendente. Mostrar nombre de ciudad y numero de
--   trades completadas.
--
-- ESQUEMA:
--   trades(order_id INTEGER, user_id INTEGER, quantity INTEGER,
--          status VARCHAR, date TIMESTAMP, price DECIMAL)
--   users(user_id INTEGER, city VARCHAR, email VARCHAR, signup_date DATETIME)
-- ============================================================

-- Solucion:
SELECT
    u.city,
    COUNT(*) AS total_orders
FROM trades AS t
JOIN users AS u ON t.user_id = u.user_id
WHERE t.status = 'Completed'
GROUP BY u.city
ORDER BY total_orders DESC
LIMIT 3;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "Une la tabla trades con users emparejando por user_id, para
--   pegarle a cada trade la ciudad de su usuario. Quedate solo con
--   los trades completados. Agrupa por ciudad y cuenta cuantos trades
--   completados hay en cada una. Ordena de mayor a menor y toma las
--   3 primeras. Muestra la ciudad y su total."
--
-- RAZONAMIENTO / LECCION CLAVE:
--   - ORDEN DE ESCRITURA de las clausulas (no negociable, o error):
--       SELECT -> FROM -> JOIN ... ON -> WHERE -> GROUP BY -> HAVING
--       -> ORDER BY -> LIMIT
--     El JOIN va PEGADO al FROM (forma la fuente de datos), no al final.
--     El WHERE va DESPUES del JOIN pero ANTES del GROUP BY.
--   - Se necesita JOIN porque la columna a agrupar (city) esta en OTRA
--     tabla (users), no en trades. Contraste con Teams Power Users, que
--     no necesitaba JOIN (sender_id ya estaba en la misma tabla).
--   - Prefijos de tabla (t., u.): buena practica en JOINs para evitar
--     ambiguedad y dejar claro de que tabla sale cada columna. Con
--     user_id (existe en AMBAS tablas) el prefijo es OBLIGATORIO.
--   - Se usa el alias total_orders en ORDER BY (corre despues del SELECT).
-- ============================================================
