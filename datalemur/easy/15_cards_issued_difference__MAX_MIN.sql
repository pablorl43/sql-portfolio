-- ============================================================
-- DataLemur | Cards Issued Difference
-- Fuente     : JPMorgan | Dificultad: Easy
-- Motor      : PostgreSQL 14
-- Conceptos  : MAX - MIN (rango), GROUP BY, ORDER BY
-- URL        : https://datalemur.com/questions/cards-issued-difference
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Para cada tarjeta, la diferencia entre el mes con mas emisiones y
--   el mes con menos emisiones. Salida: card_name y difference, en
--   orden descendente por difference.
--
-- ESQUEMA:
--   monthly_cards_issued(card_name VARCHAR, issued_amount INTEGER,
--                        issue_month INTEGER, issue_year INTEGER)
-- ============================================================

-- Solucion:
SELECT
    card_name,
    MAX(issued_amount) - MIN(issued_amount) AS difference
FROM monthly_cards_issued
GROUP BY card_name
ORDER BY difference DESC;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "Agrupa por tarjeta. De cada tarjeta, toma su emision mas alta y
--   restale su emision mas baja (eso es la diferencia entre su mejor y
--   su peor mes). Ordena de mayor a menor diferencia."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - difference = MAX(issued_amount) - MIN(issued_amount): el "mejor mes"
--     es el maximo y el "peor mes" el minimo. Mismo patron que
--     "Average Post Hiatus" (MAX(fecha) - MIN(fecha)), pero con numeros.
--   - NO necesita CASE WHEN: no hay condicion que evaluar, solo maximo y
--     minimo de una columna. Reconocer cuando NO usar una herramienta es
--     tan valioso como saber usarla (evitar sobre-ingenieria).
--   - Reconocer que era MAX-MIN y no complicar con CASE fue la clave.
-- ============================================================
