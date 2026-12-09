-- ============================================================
-- DataLemur | Supercloud Customer
-- Fuente     : Microsoft | Dificultad: MEDIUM
-- Motor      : PostgreSQL 14
-- Conceptos  : JOIN, COUNT(DISTINCT), subconsulta dinamica (vs numero
--              hardcodeado); alternativa con CTE
-- URL        : https://datalemur.com/questions/supercloud-customer
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Clientes que compraron al menos un producto de CADA categoria de la
--   tabla products (un "Supercloud customer"). Salida: customer_id.
--
-- ESQUEMA:
--   customer_contracts(customer_id, product_id, amount)
--   products(product_id, product_category, product_name)
-- ============================================================

-- SOLUCION 1 (la mia): subconsulta + filtro
SELECT customer_id
FROM (
    SELECT customer_id, COUNT(DISTINCT product_category) AS req
    FROM customer_contracts AS cc
    JOIN products AS p ON cc.product_id = p.product_id
    GROUP BY customer_id
) AS sub
WHERE req = (SELECT COUNT(DISTINCT product_category) FROM products);
-- (lo resolvi con "req >= 3" hardcodeando el 3; ver correccion abajo)

-- SOLUCION 2 (oficial, con CTE): equivalente y mas legible
WITH supercloud_cust AS (
    SELECT cc.customer_id, COUNT(DISTINCT p.product_category) AS product_count
    FROM customer_contracts AS cc
    INNER JOIN products AS p ON cc.product_id = p.product_id
    GROUP BY cc.customer_id
)
SELECT customer_id
FROM supercloud_cust
WHERE product_count = (SELECT COUNT(DISTINCT product_category) FROM products);

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "Por cada cliente, cuenta cuantas categorias DISTINTAS compro (uniendo
--   sus contratos con products). Quedate con los clientes cuyo numero de
--   categorias sea IGUAL al numero total de categorias que existen."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - "compro de CADA categoria" = su conteo de categorias distintas = el
--     total de categorias que existen. COUNT(DISTINCT product_category).
--   - CORRECCION IMPORTANTE (hardcode vs dinamico): yo filtre con "req >= 3"
--     escribiendo el 3 a mano (conte las categorias del ejemplo). Eso es
--     FRAGIL: si el dataset tuviera otro numero de categorias, fallaria.
--     La version ROBUSTA compara contra un conteo DINAMICO:
--        WHERE req = (SELECT COUNT(DISTINCT product_category) FROM products)
--     Asi la query se ajusta sola. Un umbral "numero magico" se rompe en
--     silencio cuando cambian los datos; uno calculado se mantiene correcto.
--   - CTE vs subconsulta: misma logica, el CTE (WITH) se lee de arriba a abajo.
-- ============================================================
