-- ============================================================
-- DataLemur | Duplicate Job Listings
-- Fuente     : LinkedIn | Dificultad: Easy
-- Motor      : PostgreSQL 14
-- Conceptos  : GROUP BY multi-columna, HAVING COUNT(*) > 1 (detectar
--              duplicados), COUNT(DISTINCT), subconsulta en FROM
-- URL        : https://datalemur.com/questions/duplicate-job-listings
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Contar cuantas EMPRESAS han publicado ofertas de trabajo
--   duplicadas.
--   Definicion de duplicado: dos ofertas DENTRO DE LA MISMA empresa
--   que comparten titulo Y descripcion identicos.
--
-- ESQUEMA:
--   job_listings(job_id INTEGER, company_id INTEGER, title VARCHAR, description VARCHAR)
-- ============================================================

-- Solucion:
SELECT COUNT(DISTINCT company_id) AS duplicate_companies
FROM (
    -- PASO INTERNO: combinaciones (empresa+titulo+descripcion) repetidas
    SELECT company_id
    FROM job_listings
    GROUP BY company_id, title, description
    HAVING COUNT(*) > 1
) AS duplicados;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   PASO INTERNO: "Agrupa las ofertas por la combinacion completa
--   (empresa, titulo, descripcion). Quedate solo con las combinaciones
--   que aparecen mas de una vez (esas son las duplicadas), y toma su
--   company_id."
--   PASO EXTERNO: "De esas empresas con duplicados, cuenta cuantas son
--   DISTINTAS (sin repetir), aunque una tenga varios tipos de duplicado."
--
-- RAZONAMIENTO / LECCION CLAVE:
--   - GROUP BY por las TRES columnas (no solo titulo+descripcion):
--     un duplicado exige MISMA empresa tambien. Dos ofertas iguales
--     de empresas distintas NO son duplicados. Agrupar por la tripleta
--     completa las separa correctamente.
--   - GROUP BY multi-columna: cada grupo = una combinacion distinta de
--     esas columnas. COUNT(*) cuenta cuantas filas cayeron en cada
--     combinacion. HAVING COUNT(*) > 1 = "esta combinacion se repite"
--     = es un duplicado. (> 1, no = 2, porque 3+ veces sigue siendo dup.)
--   - COUNT(DISTINCT company_id) en el paso externo: una misma empresa
--     puede tener VARIAS combinaciones duplicadas y apareceria varias
--     veces en la subconsulta. COUNT(*) la contaria de mas; DISTINCT
--     cuenta empresas UNICAS. "Corre pero miente" clasico si se omite.
--   - Se puede SELECT company_id aunque se agrupe por 3 columnas, porque
--     company_id esta dentro del GROUP BY (cada grupo tiene uno unico).
--
--   PATRON DE RIESGO: contar entidades unicas (clientes en mora, etc.)
--   siempre con COUNT(DISTINCT), no COUNT(*), si pueden repetirse en filas.
-- ============================================================
