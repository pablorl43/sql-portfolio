-- ============================================================
-- DataLemur | Frequent Callers
-- Fuente     : UnitedHealth | Dificultad: Easy
-- Motor      : PostgreSQL 14
-- Conceptos  : Subconsulta, GROUP BY + HAVING, doble agregacion
--              (COUNT sobre grupos filtrados)
-- URL        : https://datalemur.com/questions/frequent-callers
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Contar cuantos policy holders hicieron 3 o mas llamadas.
--   Salida: policy_holder_count (un solo numero).
--
-- ESQUEMA:
--   callers(policy_holder_id INTEGER, case_id VARCHAR, call_category VARCHAR, ...)
-- ============================================================

-- Solucion:
SELECT COUNT(*) AS policy_holder_count
FROM (
    -- interno: policy holders con 3 o mas llamadas
    SELECT policy_holder_id, COUNT(*)
    FROM callers
    GROUP BY policy_holder_id
    HAVING COUNT(*) >= 3
) AS sub;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   INTERNO: "Agrupa las llamadas por policy holder y quedate solo con
--   los que hicieron 3 o mas (HAVING COUNT(*) >= 3)."
--   EXTERNO: "Cuenta cuantos policy holders quedaron en esa lista."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - Dos niveles: (1) filtrar los policy holders con 3+ llamadas
--     (GROUP BY + HAVING), (2) contar cuantos son (COUNT en la query
--     externa). Mismo patron de doble agregacion que Histogram of Tweets.
--   - HAVING COUNT(*) >= 3 : el "3 o mas" es un filtro sobre el GRUPO
--     (no sobre filas), por eso HAVING y no WHERE.
--   - COUNT(*) vs COUNT(columna): aqui dan lo mismo porque no hay NULLs
--     en las claves. La solucion oficial usa COUNT(policy_holder_id);
--     ambas equivalentes.
--
--   NOTA: la solucion oficial tambien ofrece una version con CTE
--   (WITH call_records AS (...)), equivalente pero mas legible. La
--   subconsulta y el CTE hacen lo mismo; el CTE se lee de arriba a abajo.
-- ============================================================
