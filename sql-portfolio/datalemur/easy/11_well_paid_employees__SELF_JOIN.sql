-- ============================================================
-- DataLemur | Well Paid Employees (employees earning more than manager)
-- Fuente     : FAANG | Dificultad: Easy
-- Motor      : PostgreSQL 14
-- Conceptos  : SELF JOIN (tabla unida consigo misma), alias obligatorios,
--              prefijos de columna, comportamiento de NULL en INNER JOIN
-- URL        : https://datalemur.com/questions/sql-well-paid-employees
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Identificar todos los empleados que ganan MAS que su jefe directo.
--   Salida: employee_id y nombre del empleado.
--
-- ESQUEMA:
--   employee(employee_id INTEGER, name VARCHAR, salary INTEGER,
--            department_id INTEGER, manager_id INTEGER)
--   -- manager_id apunta al employee_id del jefe
-- ============================================================

-- Solucion:
SELECT
    e.employee_id,
    e.name AS employee_name
FROM employee AS e
JOIN employee AS m ON e.manager_id = m.employee_id
WHERE e.salary > m.salary;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "Toma la tabla de empleados y llamala 'e' (el empleado). Unela
--   CONSIGO MISMA, y a esa segunda copia llamala 'm' (el jefe),
--   emparejando cada empleado con su jefe donde el manager_id del
--   empleado coincida con el employee_id del jefe. De todas esas
--   parejas empleado-jefe, quedate con las que el empleado gana mas
--   que el jefe. Muestra el id y nombre del empleado."
--
-- RAZONAMIENTO / LECCION CLAVE:
--   - SELF JOIN: se usa cuando la relacion jerarquica esta DENTRO de
--     una misma tabla (empleado-jefe, categoria-subcategoria, etc.).
--     El salario del empleado y el del jefe estan en FILAS distintas;
--     SQL compara valores en la MISMA fila, asi que unimos la tabla
--     consigo misma para ponerlos lado a lado y poder compararlos.
--   - Dos alias (e y m) OBLIGATORIOS: son la misma tabla fisica, pero
--     al darles dos nombres SQL las trata como dos fuentes distintas.
--   - Condicion del ON: e.manager_id = m.employee_id (el manager_id del
--     empleado "apunta" al employee_id del jefe). La direccion importa.
--   - PREFIJOS OBLIGATORIOS aqui: como ambas copias tienen las mismas
--     columnas, escribir employee_id a secas da error "column reference
--     is ambiguous". Hay que decir e.employee_id / e.name.
--   - WHERE e.salary > m.salary : ">" es "gana MAS que". Cuidado de no
--     invertir el operador ("<" daria los que ganan menos = lo contrario;
--     "corre pero miente").
--   - NULL a favor: los jefes sin jefe (manager_id NULL) no encuentran
--     pareja en el INNER JOIN (NULL = algo -> UNKNOWN) y quedan fuera,
--     que es lo correcto (alguien sin jefe no puede ganar mas que su jefe).
-- ============================================================
