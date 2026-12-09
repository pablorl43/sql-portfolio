-- ============================================================
-- DataLemur | User Shopping Sprees
-- Fuente     : Amazon | Dificultad: MEDIUM
-- Motor      : PostgreSQL 14
-- Conceptos  : SELF JOIN multiple para dias consecutivos, aritmetica de
--              fechas (DATE()/::date, NO EXTRACT(DAY)), emparejar por entidad
-- URL        : https://datalemur.com/questions/amazon-shopping-spree
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Usuarios que hicieron compras en 3 o mas dias CONSECUTIVOS (spree).
--   Listar user_id (al menos 1 spree), orden ascendente.
--
-- ESQUEMA:
--   transactions(user_id, amount FLOAT, transaction_date TIMESTAMP)
-- ============================================================

-- Solucion (self-join triple, anclado a t1, EMPAREJANDO POR USUARIO):
SELECT DISTINCT t1.user_id
FROM transactions AS t1
JOIN transactions AS t2
    ON t2.user_id = t1.user_id
    AND DATE(t2.transaction_date) = DATE(t1.transaction_date) + 1
JOIN transactions AS t3
    ON t3.user_id = t1.user_id
    AND DATE(t3.transaction_date) = DATE(t1.transaction_date) + 2
ORDER BY t1.user_id;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "Toma una compra como ancla (dia d). Busca, del MISMO usuario, otra
--   compra en d+1 y otra en d+2. Si existen las tres, ese usuario tuvo 3 dias
--   seguidos. Lista los usuarios unicos, ordenados."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - "N dias consecutivos" con self-join: ancla una fila (t1) y exige que
--     existan filas en d+1 y d+2. Ancla TODO a t1 (+1, +2), no encadenes.
--   - DATE()/::date para la aritmetica de fechas. NUNCA EXTRACT(DAY): daria
--     solo el numero del dia del mes y se rompe en bordes de mes (31+1 != 1).
--   - *** CRITICO: emparejar por user_id en CADA join (t2.user_id=t1.user_id).
--     Un spree es por persona. Sin esta condicion se cruzarian dias de
--     usuarios DISTINTOS y se marcarian sprees FALSOS.
--     NOTA: la solucion oficial de DataLemur OMITE el user_id en los joins y
--     aun asi "pasa" (su dataset no dispara el caso), pero es LOGICAMENTE
--     INCORRECTA: flagearia a un usuario que compro un solo dia si otros
--     compraron en los dias siguientes. Esta version CON user_id es la
--     correcta y robusta. Leccion: no tragar una solucion solo porque "pasa";
--     verificar que la logica sea correcta.
--   - DISTINCT user_id ("al menos 1 spree") + ORDER BY user_id.
--
--   ALTERNATIVA (pendiente, para "N consecutivos" escalable): "gaps and
--   islands" con ROW_NUMBER + resta de fechas (fecha - row_number = constante
--   para dias consecutivos). Tecnica profesional para rachas.
-- ============================================================
