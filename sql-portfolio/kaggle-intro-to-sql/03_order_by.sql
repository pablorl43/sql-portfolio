-- ============================================================
-- INTRO TO SQL (Kaggle) — LECCIÓN 3: ORDER BY
-- Tabla: international_education (dataset: world_bank_intl_education)
--        indicadores de educación por país y año
-- ------------------------------------------------------------
-- Columnas usadas:
--   country_name    TEXT     -- nombre del país (ej: 'Chad')
--   country_code    TEXT     -- código del país (ej: 'TCD')
--   indicator_name  TEXT     -- nombre del indicador
--   indicator_code  TEXT     -- código del indicador (ej: 'SE.XPD.TOTL.GD.ZS')
--   value           FLOAT    -- valor medido
--   year            INTEGER  -- año
--
-- Filas de ejemplo (reales del preview):
--   country_name | country_code | indicator_name                      | indicator_code | value    | year
--   Chad         | TCD          | Enrolment in lower secondary edu... | UIS.E.2        | 321921.0 | 2012
--   Chad         | TCD          | Enrolment in upper secondary edu... | UIS.E.3        | 68809.0  | 2006
-- ============================================================


-- Explorar la tabla:
SELECT *
FROM `bigquery-public-data.world_bank_intl_education.international_education`
LIMIT 10;

-- Ejercicio 1: países que más gastan (% del PIB) en educación, 2010-2017
SELECT country_name, AVG(value) AS avg_ed_spending_pct
FROM `bigquery-public-data.world_bank_intl_education.international_education`
WHERE indicator_code = 'SE.XPD.TOTL.GD.ZS'
  AND year BETWEEN 2010 AND 2017
GROUP BY country_name
ORDER BY avg_ed_spending_pct DESC;
-- Resultado (real, primeras filas):
--   country_name        | avg_ed_spending_pct
--   Cuba                | 12.837270
--   Micronesia, Fed.Sts.| 12.467750
--   Solomon Islands     | 10.001080
--   Moldova             | 8.372153
--   Namibia             | 8.349610

-- Ejercicio 2: códigos de indicador con al menos 175 registros en 2016
SELECT indicator_name, indicator_code, COUNT(1) AS num_rows
FROM `bigquery-public-data.world_bank_intl_education.international_education`
WHERE year = 2016
GROUP BY indicator_name, indicator_code
HAVING COUNT(1) >= 175
ORDER BY num_rows DESC;
-- Resultado (real, primeras filas):
--   indicator_name                  | indicator_code    | num_rows
--   Population growth (annual %)     | SP.POP.GROW       | 232
--   Population, total                | SP.POP.TOTL       | 232
--   Internet users (per 100 people)  | IT.NET.USER.P2    | 223
--   Population, ages 15-64, female   | SP.POP.1564.FE.IN | 213
--   Population, ages 15-64, total    | SP.POP.1564.TO    | 213


-- ============================================================
-- ⚠️ ERRORES QUE COMETÍ AQUÍ (y cómo se corrigen)
-- ------------------------------------------------------------
-- Ejercicio 1:
--   1) Usé COUNT(value) cuando el enunciado pedía el PROMEDIO → AVG(value).
--   2) Olvidé country_name en el SELECT (solo iba a mostrar el número).
--   3) Faltaba el filtro de años → AND year BETWEEN 2010 AND 2017.
--   4) Dejé el ORDER BY vacío → hay que decir columna y dirección:
--        ORDER BY avg_ed_spending_pct DESC   (DESC = de mayor a menor)
--
-- Ejercicio 2:
--   1) GROUP BY incompleto: tenía indicator_name e indicator_code en el
--      SELECT, pero solo agrupé por uno. Deben ir AMBOS en el GROUP BY.
--   2) Usé > 175 cuando el enunciado pedía "175 o más" → >= 175.
--   3) Faltaba el ORDER BY (pedía de más a menos frecuente):
--        ORDER BY num_rows DESC
-- ============================================================

-- ============================================================
-- 📝 NOTAS CONCEPTUALES
-- ------------------------------------------------------------
-- • ORDER BY ordena el resultado:
--     ASC  → ascendente (menor a mayor). Es el valor por defecto.
--     DESC → descendente (mayor a menor).
--
-- • Se puede ordenar (y agrupar) por el ALIAS definido con AS:
--     SELECT AVG(value) AS avg_ed_spending_pct ... ORDER BY avg_ed_spending_pct DESC
--
-- • country_name va en el SELECT (para mostrarlo) Y en el GROUP BY
--   (para agrupar por él). value NO va en el GROUP BY: es la columna
--   que se resume dentro de AVG(value).
--
-- • BETWEEN a AND b incluye ambos extremos (2010 y 2017 entran).
--
-- • Orden lógico de escritura de una query:
--     SELECT → FROM → WHERE → GROUP BY → HAVING → ORDER BY
-- ============================================================
