-- ============================================================
-- DataLemur | Compressed Mode
-- Fuente     : Alibaba | Dificultad: MEDIUM
-- Motor      : PostgreSQL 14
-- Conceptos  : moda estadistica, MODE() WITHIN GROUP (ordered-set aggregate),
--              subconsulta como umbral; alternativa mas clara con MAX
-- URL        : https://datalemur.com/questions/alibaba-compressed-mode
-- *** NOTA: ejercicio ESTUDIADO (vi la solucion). ***
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Moda del numero de items por orden: el/los item_count con mayor
--   order_occurrences. Si varios empatan en el maximo, devolver todos.
--   Salida: mode (= item_count). Orden ascendente.
--
-- ESQUEMA:
--   items_per_order(item_count INTEGER, order_occurrences INTEGER)
-- ============================================================

-- SOLUCION 1 (oficial, estudiada): MODE() WITHIN GROUP
SELECT item_count AS mode
FROM items_per_order
WHERE order_occurrences = (
    SELECT MODE() WITHIN GROUP (ORDER BY order_occurrences DESC)
    FROM items_per_order
)
ORDER BY item_count;

-- SOLUCION 2 (mas clara y robusta): MAX como umbral
SELECT item_count AS mode
FROM items_per_order
WHERE order_occurrences = (
    SELECT MAX(order_occurrences) FROM items_per_order
)
ORDER BY item_count;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "La moda es el item_count que ocurrio mas veces = el que tiene el mayor
--   order_occurrences. Dame los item_count cuyo order_occurrences sea igual
--   al maximo (si varios empatan en el maximo, salen todos). Ordena ascendente."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - MODE() WITHIN GROUP (ORDER BY col) es un "ordered-set aggregate":
--     devuelve la MODA (el valor mas frecuente) de col. Sintaxis WITHIN GROUP
--     obligatoria para estas funciones. Es la moda estadistica como funcion SQL.
--   - La solucion oficial usa MODE() sobre order_occurrences como umbral, lo
--     cual es ingenioso pero confuso. La intencion ("el item_count con mas
--     ocurrencias") se expresa mas claro y robusto con MAX(order_occurrences).
--     Por eso documento la version MAX como principal.
--   - El empate (varios item_count con el mismo maximo) sale natural: el
--     filtro "= maximo" deja pasar a todos los que lo igualan.
-- ============================================================
