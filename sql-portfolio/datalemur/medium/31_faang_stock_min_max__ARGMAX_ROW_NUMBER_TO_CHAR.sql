-- ============================================================
-- DataLemur | FAANG Stock Min-Max (Part 1)
-- Fuente     : Bloomberg | Dificultad: MEDIUM
-- Motor      : PostgreSQL 14
-- Conceptos  : patron ARGMAX (el atributo de la fila con el max/min),
--              ROW_NUMBER + PARTITION BY, MAX(CASE WHEN) para aplanar,
--              TO_CHAR para formato de fecha; alternativa con 2 CTEs + JOIN
-- URL        : https://datalemur.com/questions/sql-bloomberg-stock-min-max-1
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Por cada ticker (FAANG): el open mas alto y el mas bajo, y el MES-ANIO
--   ('Mon-YYYY') en que ocurrio cada uno. Salida: ticker, highest_open,
--   highest_mth, lowest_open, lowest_mth. Orden por ticker.
--
-- ESQUEMA:
--   stock_prices(date TIMESTAMP, ticker VARCHAR, open DECIMAL, high, low, close)
-- ============================================================

-- SOLUCION 1 (la mia): un CTE con ROW_NUMBER x2 + MAX(CASE WHEN) para aplanar
WITH ranked AS (
    SELECT
        ticker, open, date,
        ROW_NUMBER() OVER (PARTITION BY ticker ORDER BY open DESC) AS rn_high,
        ROW_NUMBER() OVER (PARTITION BY ticker ORDER BY open ASC)  AS rn_low
    FROM stock_prices
)
SELECT
    ticker,
    MAX(CASE WHEN rn_high = 1 THEN open END) AS highest_open,
    MAX(CASE WHEN rn_high = 1 THEN TO_CHAR(date, 'Mon-YYYY') END) AS highest_mth,
    MAX(CASE WHEN rn_low  = 1 THEN open END) AS lowest_open,
    MAX(CASE WHEN rn_low  = 1 THEN TO_CHAR(date, 'Mon-YYYY') END) AS lowest_mth
FROM ranked
GROUP BY ticker
ORDER BY ticker;

-- SOLUCION 2 (oficial): dos CTEs (highest/lowest) con su ranking, unidos por JOIN
-- WITH highest_prices AS ( ... ROW_NUMBER ... rn=1 ... ),
--      lowest_prices  AS ( ... ROW_NUMBER ... rn=1 ... )
-- SELECT ... FROM highest_prices h INNER JOIN lowest_prices l ON h.ticker=l.ticker;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "Por cada ticker, rankea sus filas por open: descendente (rn_high) y
--   ascendente (rn_low). La fila rn_high=1 es la del open mas alto; la
--   rn_low=1 la del mas bajo. De esas filas toma el open y su mes (TO_CHAR).
--   Aplana a una fila por ticker con MAX(CASE WHEN rn=1 ...)."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - PATRON ARGMAX: cuando pides un ATRIBUTO (el mes) asociado al MAX/MIN de
--     otra columna (el open), NO sirve MAX suelto. MAX(open) y MAX(mes) se
--     calcularian por separado y se DESACOPLAN (el mes no seria el del open
--     maximo). Hay que traer la FILA del extremo y sacar el atributo de ella.
--     Senal en el enunciado: "the month WITH the highest open". -> ventanas.
--   - ROW_NUMBER() OVER (PARTITION BY ticker ORDER BY open DESC/ASC): marca la
--     fila del max (rn_high=1) y del min (rn_low=1) por ticker.
--   - MAX(CASE WHEN rn=1 THEN ...): "pivota" filas en columnas; como solo una
--     fila cumple rn=1, el MAX recoge ese unico valor (las demas son NULL).
--   - TO_CHAR(date, 'Mon-YYYY'): formatea fecha como texto "Dec-2023".
--     'Mon' = nombre corto del mes, 'YYYY' = anio. (NO EXTRACT, que da numero.)
--
--   Estrategias de aplanado: Sol 1 colapsa con CASE WHEN en un CTE;
--   Sol 2 separa max y min en dos CTEs y los une con JOIN. Ambas validas.
-- ============================================================
