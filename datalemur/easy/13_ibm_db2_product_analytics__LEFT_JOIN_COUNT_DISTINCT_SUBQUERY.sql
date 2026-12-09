-- ============================================================
-- DataLemur | IBM db2 Product Analytics
-- Fuente     : IBM | Dificultad: Easy (en realidad el mas dificil de la tanda)
-- Motor      : PostgreSQL 14
-- Conceptos  : LEFT JOIN + COUNT(DISTINCT) que da 0 por NULL +
--              doble agregacion (subconsulta) + filtro en el ON +
--              caso borde de fechas con timestamp
-- URL        : https://datalemur.com/questions/sql-ibm-db2-product-analytics
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Histograma del numero de queries UNICAS que corrio cada empleado
--   durante el Q3 de 2023 (julio a septiembre). Ademas, contar los
--   empleados que NO corrieron ninguna query en ese periodo.
--   Salida: unique_queries (bucket) y employee_count.
--
-- ESQUEMA:
--   queries(employee_id INTEGER, query_id INTEGER, query_starttime TIMESTAMP,
--           execution_time INTEGER)   -- query_id es Primary Key
--   employees(employee_id INTEGER, full_name VARCHAR, gender VARCHAR)
-- ============================================================

-- Solucion:
SELECT
    unique_queries,
    COUNT(*) AS employee_count
FROM (
    -- nivel interno: queries unicas de CADA empleado (incluidos los de 0)
    SELECT
        e.employee_id,
        COUNT(DISTINCT q.query_id) AS unique_queries
    FROM employees AS e
    LEFT JOIN queries AS q
        ON e.employee_id = q.employee_id
        AND q.query_starttime >= '2023-07-01'
        AND q.query_starttime <  '2023-10-01'
    GROUP BY e.employee_id
) AS sub
GROUP BY unique_queries
ORDER BY unique_queries;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   NIVEL INTERNO: "Parte de TODOS los empleados (tabla employees) y
--   pegales sus queries del Q3 2023 con un LEFT JOIN. A los que no
--   corrieron ninguna, el LEFT JOIN igual los conserva con q.query_id
--   en NULL. Cuenta las queries distintas de cada empleado: los que no
--   tienen dan 0 (porque COUNT ignora NULL)."
--   NIVEL EXTERNO: "Agrupa esos conteos por unique_queries y cuenta
--   cuantos empleados hay en cada bucket (incluido el bucket 0)."
--
-- RAZONAMIENTO / LECCIONES CLAVE (este ejercicio junta 4):
--   1) LEFT JOIN por la AUSENCIA: los empleados que no corrieron queries
--      no existen en la tabla queries. Para contarlos hay que partir de
--      employees (universo completo) y usar LEFT JOIN, igual que en
--      "Page With No Likes".
--   2) COUNT(DISTINCT q.query_id) da 0 para los sin queries: por el LEFT
--      JOIN su q.query_id es NULL, y COUNT ignora NULL -> 0. Si se usara
--      COUNT(*) contaria la fila del LEFT JOIN (que existe con NULLs) y
--      daria 1 en vez de 0. "Corre pero miente".
--   3) DOBLE AGREGACION (subconsulta): contar queries por empleado, y
--      luego empleados por cantidad. Mismo patron que "Histogram of Tweets".
--   4) FILTRO DE FECHA EN EL ON, no en el WHERE: si el filtro
--      query_starttime va en un WHERE, elimina a los empleados sin queries
--      (su query_starttime es NULL -> NULL comparado da UNKNOWN -> fuera),
--      destruyendo el LEFT JOIN. En el ON, el filtro se aplica durante el
--      emparejamiento y el LEFT JOIN preserva a todos los de la izquierda.
--
--   CASO BORDE DE FECHAS (timestamp): la primera version uso
--   BETWEEN '2023-07-01' AND '2023-09-30' y fallo por poco (Mismatched):
--   '2023-09-30' = medianoche, asi que las queries del 30-sep despues de
--   medianoche quedaban fuera y varios empleados caian al bucket equivocado.
--   CORRECCION: >= '2023-07-01' AND < '2023-10-01' (captura todo septiembre).
--   REGLA: para rangos de fechas sobre timestamps, usar
--   >= inicio AND < dia_siguiente_al_final, NUNCA BETWEEN.
-- ============================================================
