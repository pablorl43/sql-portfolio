-- ============================================================
-- DataLemur | Data Science Skills
-- Fuente     : LinkedIn | Dificultad: Easy
-- Motor      : PostgreSQL 14
-- Conceptos  : IN, GROUP BY, HAVING, COUNT
-- URL        : https://datalemur.com/questions/matching-skills
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Dada una tabla de candidatos y sus skills, encontrar los
--   candidatos que poseen TODOS los skills requeridos para un
--   puesto de Data Science: 'Python', 'Tableau' y 'PostgreSQL'.
--   Ordenar por candidate_id ascendente.
--   Asuncion: no hay filas duplicadas en candidates.
--
-- ESQUEMA:
--   candidates(candidate_id INTEGER, skill VARCHAR)
-- ============================================================

-- Solucion:
SELECT candidate_id
FROM candidates
WHERE skill IN ('Python', 'Tableau', 'PostgreSQL')
GROUP BY candidate_id
HAVING COUNT(*) = 3
ORDER BY candidate_id;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "De la tabla candidates, quedate solo con las filas cuyo
--   skill sea uno de los tres que nos importan. Luego agrupa
--   las filas por candidato, y de cada grupo quedate solo con
--   los que juntaron exactamente 3 skills (es decir, tienen los
--   tres). Muestra sus id ordenados de menor a mayor."
--
-- RAZONAMIENTO / LECCION CLAVE:
--   - IN ('Python','Tableau','PostgreSQL') es azucar sintactico
--     para: skill = 'Python' OR skill = 'Tableau' OR skill = 'PostgreSQL'.
--     OJO: en lenguaje natural decimos "Python Y Tableau Y PostgreSQL",
--     pero a nivel de FILA se implementa con OR, no con AND.
--   - Por que NO se puede con AND en el WHERE:
--     cada fila tiene UN solo valor de skill. Preguntar
--     "skill = 'Python' AND skill = 'Tableau'" es imposible para
--     una sola fila (no puede ser dos strings a la vez) -> 0 filas.
--   - El requisito de "las TRES" no vive en el WHERE, sino en
--     GROUP BY + HAVING COUNT(*) = 3. El WHERE filtra filas;
--     GROUP BY + HAVING filtra grupos. Son dos etapas distintas.
--   - Como no hay duplicados, contar filas = contar skills distintos,
--     asi que COUNT(*) = 3 significa "tiene los tres".
--   - No olvidar ORDER BY: el enunciado pide orden ascendente.
-- ============================================================
