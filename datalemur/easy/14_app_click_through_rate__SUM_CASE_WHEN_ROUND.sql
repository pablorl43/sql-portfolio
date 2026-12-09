-- ============================================================
-- DataLemur | App Click-through Rate (CTR)
-- Fuente     : Facebook | Dificultad: Easy
-- Motor      : PostgreSQL 14
-- Conceptos  : Agregacion condicional SUM(CASE WHEN), evitar division
--              entera con *100.0, ROUND, EXTRACT
-- URL        : https://datalemur.com/questions/click-through-rate
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Calcular el click-through rate (CTR) de cada app en 2022,
--   redondeado a 2 decimales.
--   CTR = 100.0 * numero de clicks / numero de impressions.
--   Nota del enunciado: multiplicar por 100.0 (no 100) para evitar
--   division entera.
--
-- ESQUEMA:
--   events(app_id INTEGER, event_type VARCHAR, timestamp DATETIME)
--   -- event_type in ('click','impression')
-- ============================================================

-- Solucion:
SELECT
    app_id,
    ROUND(
        SUM(CASE WHEN event_type = 'click' THEN 1 ELSE 0 END) * 100.0
        / SUM(CASE WHEN event_type = 'impression' THEN 1 ELSE 0 END)
    , 2) AS ctr
FROM events
WHERE EXTRACT(YEAR FROM timestamp) = 2022
GROUP BY app_id;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "Para cada app (2022): cuenta los eventos 'click' (marcando 1/0 y
--   sumando), divide entre los eventos 'impression' (igual), multiplica
--   por 100.0 para tener el porcentaje con decimales, redondea a 2
--   decimales, y muestra eso como ctr."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - NO usar SUM(event_type = 'click'): una comparacion devuelve un
--     BOOLEANO (TRUE/FALSE), y PostgreSQL no lo suma
--     ("function sum(boolean) does not exist"). Hay que traducir la
--     condicion a numero con CASE WHEN ... THEN 1 ELSE 0 END.
--     (MySQL si convierte bool a 1/0; Postgres es estricto.)
--   - DIVISION ENTERA: dividir dos enteros trunca (1/2 -> 0). El *100.0
--     (decimal) fuerza el calculo en decimales y conserva la precision.
--     Un ".0" de mas o de menos cambia el resultado -> "corre pero miente".
--   - ROUND(..., 2): el enunciado pide 2 decimales explicito.
--   - Cuidar el balance de parentesis: el *100.0 va DENTRO del ROUND,
--     y el CASE cierra con END (no lleva parentesis propio):
--     SUM(CASE WHEN ... END) tiene un parentesis (el del SUM).
-- ============================================================
