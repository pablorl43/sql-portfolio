-- ============================================================
-- DataLemur | Pharmacy Analytics (Part 1)
-- Fuente     : CVS Health | Dificultad: Easy
-- Motor      : PostgreSQL 14
-- Conceptos  : Resta de columnas, ORDER BY + LIMIT (top N),
--              cuando NO usar GROUP BY
-- URL        : https://datalemur.com/questions/top-profitable-drugs
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Los 3 drugs mas rentables y su profit. Profit = total_sales - cogs.
--   Sin empates. De mayor a menor profit.
--
-- ESQUEMA:
--   pharmacy_sales(product_id INTEGER, units_sold INTEGER,
--       total_sales DECIMAL, cogs DECIMAL, manufacturer VARCHAR, drug VARCHAR)
-- ============================================================

-- Solucion:
SELECT
    drug,
    (total_sales - cogs) AS total_profit
FROM pharmacy_sales
ORDER BY total_profit DESC
LIMIT 3;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "De cada fila, calcula el profit (ventas menos costo). Ordena de
--   mayor a menor profit y quedate con los 3 primeros drugs."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - NO necesita GROUP BY: cada drug ya es UNA fila en la tabla, no hay
--     varias filas por drug que combinar. El profit se calcula fila por
--     fila y listo. Meter GROUP BY drug daria el error
--     "must appear in GROUP BY clause" (porque total_sales/cogs sueltas
--     no estarian ni agrupadas ni agregadas).
--   - Regla de la "regla del GROUP BY": con GROUP BY, toda columna del
--     SELECT debe estar en el GROUP BY o dentro de una agregacion. Si no
--     hay varias filas por entidad que combinar, NO uses GROUP BY.
--   - "Top N" = ORDER BY ... DESC + LIMIT N (mismo patron que Teams Power
--     Users). El "sin empates" hace LIMIT 3 inequivoco.
-- ============================================================
