-- ============================================================
-- DataLemur | Second Highest Salary
-- Fuente     : FAANG | Dificultad: MEDIUM
-- Motor      : PostgreSQL 14
-- Conceptos  : Funcion ventana DENSE_RANK() (vs RANK / ROW_NUMBER),
--              subconsulta, DISTINCT para empates
-- URL        : https://datalemur.com/questions/sql-second-highest-salary
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Encontrar el SEGUNDO salario mas alto entre todos los empleados.
--   Si varios comparten ese salario, mostrarlo una sola vez.
--
-- ESQUEMA:
--   employee(employee_id INTEGER, name VARCHAR, salary INTEGER,
--            department_id INTEGER, manager_id INTEGER)
-- ============================================================

-- Solucion (Camino B: DENSE_RANK, la mas escalable):
SELECT DISTINCT salary AS second_highest_salary
FROM (
    SELECT
        salary,
        DENSE_RANK() OVER (ORDER BY salary DESC) AS rnk
    FROM employee
) AS sub
WHERE rnk = 2;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "Ponle a cada salario su puesto (1 = el mas alto, 2 = el segundo
--   distinto, sin saltar numeros por empates). Quedate con los del puesto
--   2, y muestralo una sola vez."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - Las TRES funciones de ranking y como tratan empates:
--       ROW_NUMBER() -> 1,2,3,4 (siempre distintos, ignora empates)
--       RANK()       -> 1,2,2,4 (mismo n a empatados, LUEGO SALTA)
--       DENSE_RANK() -> 1,2,2,3 (mismo n a empatados, NO salta huecos)
--   - Se usa DENSE_RANK porque "segundo salario mas alto" = segundo VALOR
--     distinto = puesto 2. Si el salario mas alto estuviera empatado, RANK
--     saltaria el 2 y no habria "segundo"; DENSE_RANK no salta -> robusto.
--     ROW_NUMBER fallaria: numera filas, no valores (dos salarios iguales
--     tendrian 2 y 3, y filtrar =2 daria una fila repetida, no el 2do valor).
--   - SIN PARTITION BY: aqui el ranking es sobre TODA la tabla (no por grupo),
--     por eso solo ORDER BY. (PARTITION BY se pone solo para reiniciar por grupo.)
--   - DISTINCT: DENSE_RANK da el mismo puesto a los empatados, pero NO elimina
--     las filas repetidas. Si dos empleados comparten el 2do salario, quedan
--     dos filas con rnk=2; DISTINCT las colapsa en una ("display only once").
--     Gestionar el numero de puesto (DENSE_RANK) y eliminar filas duplicadas
--     (DISTINCT) son operaciones distintas.
--
--   ALTERNATIVA (solucion oficial, mas corta para el "segundo" especifico):
--     SELECT MAX(salary) AS second_highest_salary
--     FROM employee
--     WHERE salary < (SELECT MAX(salary) FROM employee);
--   = "el maximo salario que sea menor que el maximo". Elegante, pero NO
--   escala: para "el N-esimo mas alto" DENSE_RANK es superior (solo cambias
--   rnk = N). MAX anidado se vuelve impracticable para el 3ro, 4to, etc.
-- ============================================================
