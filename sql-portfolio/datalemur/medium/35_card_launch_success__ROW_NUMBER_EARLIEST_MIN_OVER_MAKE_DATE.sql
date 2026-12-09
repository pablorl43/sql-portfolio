-- ============================================================
-- DataLemur | Card Launch Success
-- Fuente     : JPMorgan | Dificultad: MEDIUM
-- Motor      : PostgreSQL 14
-- Conceptos  : "registro mas temprano por grupo" (ROW_NUMBER ordenado por
--              fecha), ORDER BY multi-criterio en la ventana (coma);
--              alternativa oficial con MIN() OVER + MAKE_DATE
-- URL        : https://datalemur.com/questions/card-launch-success
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Por cada tarjeta, cuantas se emitieron en su mes de LANZAMIENTO (el
--   registro mas temprano en monthly_cards_issued). Salida: card_name,
--   issued_amount. Orden del mayor al menor issued_amount.
--
-- ESQUEMA:
--   monthly_cards_issued(issue_month INT, issue_year INT, card_name VARCHAR,
--                        issued_amount INT)
-- ============================================================

-- SOLUCION 1 (la mia): ROW_NUMBER ordenado por fecha, filtrar rank 1
SELECT card_name, issued_amount
FROM (
    SELECT
        card_name,
        issued_amount,
        issue_month,
        issue_year,
        ROW_NUMBER() OVER (PARTITION BY card_name ORDER BY issue_year ASC, issue_month ASC) AS ranking
    FROM monthly_cards_issued
) AS sub
WHERE ranking = 1
ORDER BY issued_amount DESC;

-- SOLUCION 2 (oficial): MIN() OVER para el launch_date + MAKE_DATE, luego filtrar
WITH card_launch AS (
    SELECT
        card_name,
        issued_amount,
        MAKE_DATE(issue_year, issue_month, 1) AS issue_date,
        MIN(MAKE_DATE(issue_year, issue_month, 1)) OVER (PARTITION BY card_name) AS launch_date
    FROM monthly_cards_issued
)
SELECT card_name, issued_amount
FROM card_launch
WHERE issue_date = launch_date
ORDER BY issued_amount DESC;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   SOL 1: "Por cada tarjeta, numera sus registros del mas antiguo al mas
--   nuevo (ROW_NUMBER por anio y mes ascendente). El #1 es el mes de
--   lanzamiento. Quedate con esos y ordena por monto descendente."
--   SOL 2: "Arma la fecha de cada registro (MAKE_DATE). Por cada tarjeta
--   calcula su fecha minima = fecha de lanzamiento (MIN OVER). Quedate con
--   los registros cuya fecha = la de lanzamiento."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - "el registro mas temprano por grupo": ROW_NUMBER() OVER (PARTITION BY
--     card_name ORDER BY anio, mes) y filtrar = 1. Hermano del patron argmax.
--   - ORDER BY MULTI-CRITERIO en la ventana: va en UNA sola clausula con COMA
--     (ORDER BY issue_year ASC, issue_month ASC). NO dos ORDER BY (da syntax
--     error). Mismo principio que un ORDER BY normal de varios campos.
--   - Funcion ventana se filtra en subconsulta/CTE (ranking=1 afuera).
--   - ORDER BY issued_amount DESC final (lo pide el enunciado).
--
--   ALTERNATIVA (Sol 2) - dos conceptos nuevos:
--   - MIN(...) OVER (PARTITION BY card_name): las agregaciones (MIN/MAX/SUM..)
--     tambien funcionan como funcion ventana; aqui MIN OVER da la fecha mas
--     temprana de cada tarjeta SIN colapsar filas, para compararla fila a fila.
--   - MAKE_DATE(anio, mes, dia): construye un DATE a partir de enteros
--     separados (util cuando la fecha viene en columnas year/month).
--   Enfoque: en vez de rankear y tomar el 1, marca la fecha minima por grupo
--   y filtra las filas que la igualan. Dos caminos validos al mismo resultado.
--
--   NOTA tecnica: el error "column card_name does not exist" que vi (aunque la
--   columna existe) fue por un CARACTER INVISIBLE al copiar/pegar. Se arregla
--   reescribiendo la query a mano.
-- ============================================================
