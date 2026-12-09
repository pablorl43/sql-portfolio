-- ============================================================
-- DataLemur | Top Three Salaries
-- Fuente     : FAANG | Dificultad: MEDIUM
-- Motor      : PostgreSQL 14
-- Conceptos  : DENSE_RANK() OVER (PARTITION BY ...) = top N por grupo
--              con manejo de empates; IN para varios valores;
--              ORDER BY del ranking vs ORDER BY de presentacion;
--              version con subconsulta Y version con CTE (WITH)
-- URL        : https://datalemur.com/questions/sql-top-three-salaries
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Identificar a los "high earners" de cada departamento: empleados
--   cuyo salario esta entre los TRES salarios mas altos de su depto.
--   Salida: department_name, name, salary.
--   Orden: department_name ascendente, luego salary descendente, y si
--   hay empate de salario, por name alfabetico.
--   (Usar la funcion ventana de ranking adecuada para manejar empates.)
--
-- ESQUEMA:
--   employee(employee_id, name, salary, department_id, manager_id)
--   department(department_id, department_name)
-- ============================================================

-- ------------------------------------------------------------
-- SOLUCION 1 (la mia): subconsulta anidada
-- ------------------------------------------------------------
SELECT department_name, name, salary
FROM (
    SELECT
        d.department_name,
        e.name,
        DENSE_RANK() OVER (PARTITION BY e.department_id ORDER BY salary DESC) AS ranking,
        salary
    FROM employee AS e
    JOIN department AS d ON e.department_id = d.department_id
) AS sub
WHERE ranking IN (1, 2, 3)
ORDER BY department_name, salary DESC, name;

-- ------------------------------------------------------------
-- SOLUCION 2 (oficial): con CTE (WITH) - misma logica, mas legible
-- ------------------------------------------------------------
WITH ranked_salary AS (
    SELECT
        name,
        salary,
        department_id,
        DENSE_RANK() OVER (PARTITION BY department_id ORDER BY salary DESC) AS ranking
    FROM employee
)
SELECT
    d.department_name,
    s.name,
    s.salary
FROM ranked_salary AS s
JOIN department AS d ON s.department_id = d.department_id
WHERE s.ranking <= 3
ORDER BY d.department_name ASC, s.salary DESC, s.name ASC;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "Por cada departamento, rankea los salarios de mayor a menor
--   (DENSE_RANK: empates comparten puesto, sin saltar). Quedate con los
--   del puesto 1, 2 y 3 (los tres salarios mas altos del depto). Ordena
--   por departamento, luego salario descendente, y desempata por nombre."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - "top three SALARIES" = los tres VALORES de salario mas altos, no
--     tres empleados. Si varios empatan en un salario, comparten puesto.
--     Por eso DENSE_RANK (no ROW_NUMBER): da el mismo puesto a los empatados
--     y no salta numeros, asi "los 3 primeros puestos" captura a todos los
--     que empatan en esos salarios.
--   - PARTITION BY department_id: el ranking se reinicia por departamento
--     (top 3 de CADA uno). Patron "top N por grupo".
--   - WHERE ranking IN (1,2,3)  equivale a  WHERE ranking <= 3.
--     IN lista varios valores (= 1 OR = 2 OR = 3). Se filtra en la query
--     externa / tras el CTE, porque no se puede filtrar la funcion ventana
--     en el mismo nivel donde se calcula (orden de ejecucion).
--
--   *** LECCION CLAVE: DOS "ORDER BY" DISTINTOS ***
--   - El ORDER BY DENTRO de OVER(...) define el RANKING (que puesto recibe
--     cada fila). Aqui va SOLO "salary DESC". Si se le agrega un desempate
--     como ", name", los empleados con el MISMO salario reciben puestos
--     DISTINTOS, y eso rompe la logica: un 3er salario legitimo caeria al
--     puesto 4 y se perderia. (Bug real que tuve: faltaba una persona.)
--   - El ORDER BY FINAL de la query define solo la PRESENTACION. Ahi SI van
--     los desempates visuales (", name"), sin afectar el ranking.
--   No confundir: ranking (dentro de OVER) vs presentacion (ORDER BY final).
--
--   SUBCONSULTA vs CTE: hacen lo mismo. La subconsulta anida la logica en el
--   FROM; el CTE (WITH nombre AS (...)) la nombra arriba y la query final se
--   lee limpia de arriba a abajo. El CTE es mas legible en queries complejas
--   y es lo que prefieren muchos equipos y entrevistadores.
-- ============================================================
