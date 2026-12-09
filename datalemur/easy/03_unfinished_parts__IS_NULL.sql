-- ============================================================
-- DataLemur | Unfinished Parts
-- Fuente     : Tesla | Dificultad: Easy
-- Motor      : PostgreSQL 14
-- Conceptos  : IS NULL (sobre una sola tabla)
-- URL        : https://datalemur.com/questions/unfinished-parts
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Encontrar las piezas que aun NO han terminado su ensamblaje.
--   Una pieza sin terminar tiene finish_date vacio (NULL).
--
-- ESQUEMA:
--   parts_assembly(part VARCHAR, finish_date TIMESTAMP, assembly_step INTEGER)
-- ============================================================

-- Solucion:
SELECT part, assembly_step
FROM parts_assembly
WHERE finish_date IS NULL;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "De la tabla parts_assembly, quedate con las filas cuya
--   fecha de finalizacion este vacia (sin terminar), y muestra
--   la pieza y su paso de ensamblaje."
--
-- RAZONAMIENTO / LECCION CLAVE:
--   - Contraste con "Page With No Likes": alli la ausencia era
--     una FILA que no existia en otra tabla (hacia falta JOIN).
--     AQUI la pieza SI existe como fila; lo que falta es un VALOR
--     en una columna (finish_date vacio = NULL). La info de "sin
--     terminar" ya vive en la misma tabla -> basta WHERE ... IS NULL
--     sobre una sola tabla, sin JOIN.
--   - Saber cuando hace falta JOIN y cuando no es clave en entrevistas.
--     Traer un JOIN innecesario delata que no viste que los datos
--     ya estaban ahi.
--   - Se aplico correctamente IS NULL (no "= NULL"), reforzando la
--     leccion del ejercicio anterior.
-- ============================================================
