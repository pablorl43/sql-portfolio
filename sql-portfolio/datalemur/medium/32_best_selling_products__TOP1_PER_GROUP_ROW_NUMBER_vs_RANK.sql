-- ============================================================
-- DataLemur | Best Selling Products (Highest-Grossing Items)
-- Fuente     : Amazon | Dificultad: MEDIUM
-- Motor      : PostgreSQL 14
-- Conceptos  : top-1 por grupo, ROW_NUMBER vs RANK (manejo de empates),
--              JOIN, funcion ventana filtrada en subconsulta
-- URL        : https://datalemur.com/questions/best-selling-products
-- ------------------------------------------------------------
-- ENUNCIADO:
--   El producto mas vendido (mayor sales_quantity) de CADA categoria.
--   Salida: category_name, product_name. Uno por categoria.
--
-- ESQUEMA:
--   products(product_id, product_name, category_name)
--   product_sales(product_id, sales_quantity, rating DECIMAL)
-- ============================================================

-- SOLUCION 1 (la mia): ROW_NUMBER (corta a 1 por categoria)
SELECT category_name, product_name
FROM (
    SELECT
        p.category_name,
        p.product_name,
        ROW_NUMBER() OVER (PARTITION BY p.category_name ORDER BY ps.sales_quantity DESC) AS ranking
    FROM product_sales AS ps
    JOIN products AS p ON p.product_id = ps.product_id
) AS sub
WHERE ranking = 1;

-- SOLUCION 2 (oficial): RANK con DESEMPATE por rating (determinista)
-- RANK() OVER (PARTITION BY category_name ORDER BY sales_quantity DESC, rating DESC) AS product_rank
-- ... WHERE product_rank = 1 ... ORDER BY category_name;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "Une products con product_sales. Por cada categoria, rankea los productos
--   por ventas de mayor a menor. Quedate con el ranking 1 (el mas vendido).
--   Muestra categoria y producto."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - JOIN necesario: sales_quantity esta en product_sales, no en products.
--   - "uno por categoria" = top 1 por grupo -> ROW_NUMBER() OVER (PARTITION
--     BY category ORDER BY sales DESC), filtrar = 1.
--   - Funcion ventana se filtra en SUBCONSULTA (WHERE ranking=1 afuera), nunca
--     en el WHERE del mismo SELECT (orden de ejecucion: WHERE antes que SELECT).
--   - ROW_NUMBER vs DENSE_RANK/RANK con EMPATES (clave de este ejercicio):
--       DENSE_RANK/RANK dan el mismo rank a empatados -> con =1 salen VARIOS
--         (si dos productos empatan en ventas, los dos). El enunciado queria
--         UNO por categoria, asi que DENSE_RANK daba filas de mas (Mismatched).
--       ROW_NUMBER da numeros distintos a empatados -> con =1 sale EXACTAMENTE
--         uno. Correcto aqui.
--   - MEJOR AUN (solucion oficial): RANK con DESEMPATE en el ORDER BY
--     (ORDER BY sales_quantity DESC, rating DESC). El rating rompe el empate,
--     asi cada producto tiene rank unico y la eleccion es DETERMINISTA (gana
--     el de mejor rating), no arbitraria como en ROW_NUMBER sin desempate.
--   REGLA: DENSE_RANK/RANK cuando los empates deben aparecer todos;
--          ROW_NUMBER (o RANK+desempate) cuando quieres exactamente N por grupo.
-- ============================================================
