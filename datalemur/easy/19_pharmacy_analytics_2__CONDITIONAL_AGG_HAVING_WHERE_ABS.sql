-- ============================================================
-- DataLemur | Pharmacy Analytics (Part 2)
-- Fuente     : CVS Health | Dificultad: Easy
-- Motor      : PostgreSQL 14
-- Conceptos  : Agregacion condicional (COUNT sin ELSE, SUM con ELSE 0),
--              HAVING para excluir grupos, valor absoluto manual.
--              (Alternativa mas simple con WHERE + ABS, ver nota.)
-- URL        : https://datalemur.com/questions/non-profitable-drugs
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Manufacturers cuyos drugs dieron perdidas. Salida: manufacturer,
--   numero de drugs con perdida (drug_count) y perdida total en valor
--   absoluto (total_loss). De mayor a menor perdida.
--
-- ESQUEMA:
--   pharmacy_sales(product_id, units_sold, total_sales DECIMAL,
--       cogs DECIMAL, manufacturer VARCHAR, drug VARCHAR)
-- ============================================================

-- Solucion (la que resolvi, con agregacion condicional + HAVING):
SELECT
    manufacturer,
    COUNT(CASE WHEN (total_sales - cogs) < 0 THEN 1 END) AS drug_count,
    SUM(CASE WHEN (total_sales - cogs) < 0 THEN -(total_sales - cogs) ELSE 0 END) AS total_loss
FROM pharmacy_sales
GROUP BY manufacturer
HAVING COUNT(CASE WHEN (total_sales - cogs) < 0 THEN 1 END) > 0
ORDER BY total_loss DESC;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "Agrupa por manufacturer. Cuenta cuantos de sus drugs dieron perdida
--   (total_sales < cogs), y suma esas perdidas en positivo. Quedate solo
--   con los manufacturers que tuvieron al menos una perdida. Ordena de
--   mayor a menor perdida."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - COUNT sin ELSE / SUM con ELSE 0 (contraste clave):
--       COUNT(CASE WHEN ... THEN 1 END)      -> sin ELSE: las no-perdidas
--         quedan NULL y COUNT las ignora -> cuenta solo perdidas.
--       SUM(CASE WHEN ... THEN valor ELSE 0 END) -> con ELSE 0: suma las
--         perdidas y las no-perdidas aportan 0.
--     Si a COUNT le pones ELSE 0, cuenta TAMBIEN los ceros (0 no es NULL)
--     y da el total de filas, no las perdidas. "Corre pero miente".
--   - HAVING COUNT(...) > 0 : excluye a los manufacturers sin ninguna
--     perdida (que darian total_loss = 0). El filtro es sobre el GRUPO,
--     por eso HAVING y no WHERE.
--   - Valor absoluto: -(total_sales - cogs). Como en perdida total_sales<cogs,
--     la resta es negativa; el signo menos la vuelve positiva.
--
--   ALTERNATIVA MAS SIMPLE (solucion oficial): filtrar las perdidas ANTES
--   de agrupar con WHERE, y asi evitar el CASE WHEN y el HAVING:
--     SELECT manufacturer, COUNT(drug) AS drug_count,
--            ABS(SUM(total_sales - cogs)) AS total_loss
--     FROM pharmacy_sales
--     WHERE total_sales - cogs < 0
--     GROUP BY manufacturer
--     ORDER BY total_loss DESC;
--   Leccion: si toda la query gira sobre UN subconjunto (solo perdidas),
--   WHERE es mas limpio. El CASE WHEN se justifica cuando necesitas VARIOS
--   subconjuntos en la misma fila (p.ej. clicks Y impressions). ABS() da
--   el valor absoluto de forma directa.
-- ============================================================
