-- ============================================================
-- DataLemur | Uncategorized Calls Percentage
-- Fuente     : UnitedHealth (Advocate4Me) | Dificultad: MEDIUM
-- Motor      : PostgreSQL 14
-- Conceptos  : porcentaje con agregacion condicional, manejo de NULL con
--              IS NULL (NUNCA = NULL ni OR NULL), logica de tres valores,
--              100.0 para division real, ROUND; alternativa oficial con CTE
-- URL        : https://datalemur.com/questions/uncategorized-calls-percentage
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Las llamadas se clasifican en categorias, pero algunas no se pueden
--   categorizar: aparecen como 'n/a' O quedan VACIAS (NULL) cuando el agente
--   no escribe nada. Que % de llamadas no se pueden categorizar? Redondear a
--   1 decimal.
--
-- ESQUEMA:
--   callers(policy_holder_id INT, case_id VARCHAR, call_category VARCHAR,
--           call_date TIMESTAMP, call_duration_secs INT)
-- ============================================================

-- SOLUCION 1 (la mia): agregacion condicional con IS NULL
SELECT
    ROUND(
        SUM(CASE WHEN call_category = 'n/a' OR call_category IS NULL THEN 1 ELSE 0 END) * 100.0
        / COUNT(*)
    , 1) AS uncategorised_call_pct
FROM callers;

-- SOLUCION 2 (oficial): CTE que cuenta los no categorizados, divide entre el total
-- WITH uncategorised_callers AS (
--     SELECT COUNT(case_id) AS uncategorised_calls
--     FROM callers
--     WHERE call_category IS NULL
--        OR call_category = 'n/a'
-- )
-- SELECT ROUND(
--     100.0 * uncategorised_calls / (SELECT COUNT(*) FROM callers)
-- , 1) AS uncategorised_call_pct
-- FROM uncategorised_callers;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   SOL 1: "Recorre todas las llamadas. Suma 1 cada vez que la categoria sea
--   'n/a' O este vacia (IS NULL); 0 en cualquier otro caso. Divide entre el
--   total de llamadas por 100 y redondea a 1 decimal."
--   SOL 2: "Cuenta aparte las no categorizadas (WHERE 'n/a' o vacia) y divide
--   ese conteo entre el total de llamadas."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   *** EL ERROR CLAVE Y SU LECCION (lo mas importante de este ejercicio):
--   Primero escribi "CASE WHEN call_category = 'n/a' OR NULL THEN 1...".
--   CORRIO y dio 3.0 -> parecia bien. ERA FALSO. Al corregir dio 5.5: el
--   "OR NULL" estaba DEJANDO ESCAPAR casi la mitad de las no categorizadas.
--   Patron "corre pero miente": un resultado numerico NO garantiza logica
--   correcta.
--
--   POR QUE "OR NULL" NO SIRVE - LOGICA DE TRES VALORES:
--   En SQL una condicion puede ser TRUE, FALSE o NULL (desconocido). NULL
--   NUNCA es "verdadero" para un WHEN/WHERE. Fila por fila con "= 'n/a' OR NULL":
--     - 'emergency'  -> FALSE OR NULL = NULL     -> no entra (ok)
--     - 'n/a'        -> TRUE  OR NULL = TRUE      -> suma 1 (ok)
--     - VACIA (NULL) -> (NULL='n/a')=NULL; NULL OR NULL = NULL -> NO ENTRA (MAL)
--   Las vacias, que SI debo contar, se perdian. "OR NULL" no aporta nada.
--
--   LA REGLA DE ORO DE LOS NULL:
--   - NUNCA comparar con "= NULL" ni meter "OR NULL": "columna = NULL" SIEMPRE
--     da NULL (nunca TRUE), aunque la columna sea nula.
--   - Para "esta vacio?" se usa SIEMPRE "IS NULL" (y "IS NOT NULL").
--   - Correcto: "call_category = 'n/a' OR call_category IS NULL".
--
--   Resto del patron (ya dominado del ejercicio anterior #36):
--   - % = parte/total*100; clasificar con SUM(CASE), no filtrar con WHERE si en
--     la misma consulta se necesita el total.
--   - 100.0 (decimal) para DIVISION REAL; con 100 entero Postgres trunca -> 0.
--   - ROUND(x,1): 1 decimal.
--   - Denominador COUNT(*) (filas), no SUM de nada.
--
--   ALTERNATIVAS mas compactas (criterio):
--   - COALESCE: "CASE WHEN COALESCE(call_category,'n/a')='n/a' THEN 1 ELSE 0"
--     (rellena los NULL con 'n/a' y asi un solo test atrapa ambos).
--   - COUNT(*) FILTER: "COUNT(*) FILTER (WHERE call_category='n/a'
--     OR call_category IS NULL) * 100.0 / COUNT(*)".
--   - La oficial usa COUNT(case_id): cuenta los case_id NO nulos de las filas
--     ya filtradas; como case_id siempre existe, equivale a COUNT(*) de esas
--     filas. (Ojo: COUNT(columna) ignora nulos; COUNT(*) cuenta filas.)
-- ============================================================
