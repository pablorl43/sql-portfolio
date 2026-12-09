-- ============================================================
-- DataLemur | Swapped Food Delivery
-- Fuente     : Zomato | Dificultad: MEDIUM
-- Motor      : PostgreSQL 14
-- Conceptos  : CASE con logica de swap par/impar (%), CROSS JOIN para
--              traer un valor global (total), CTE
-- URL        : https://datalemur.com/questions/sql-swapped-food-delivery
-- *** NOTA: ejercicio ESTUDIADO (vi la solucion), no resuelto por mi solo.
--     Pendiente rehacerlo con LEAD/LAG (funciones ventana) mas idiomatico. ***
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Cada item quedo intercambiado con la fila siguiente. Corregir: emparejar
--   bien order_id con item. Si el ultimo order_id es impar, se queda igual.
--   Salida: corrected_order_id, item.
--
-- ESQUEMA:
--   orders(order_id INTEGER, item VARCHAR)
-- ============================================================

-- Solucion:
WITH order_counts AS (
    SELECT COUNT(order_id) AS total_orders
    FROM orders
)
SELECT
    CASE
        WHEN order_id % 2 != 0 AND order_id != total_orders THEN order_id + 1
        WHEN order_id % 2 != 0 AND order_id  = total_orders THEN order_id
        ELSE order_id - 1
    END AS corrected_order_id,
    item
FROM orders
CROSS JOIN order_counts
ORDER BY corrected_order_id;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "Calcula el total de ordenes. Para cada fila: si el order_id es impar y
--   NO es el ultimo, su item debe subir una posicion (order_id + 1); si es
--   impar y es el ultimo, se queda; si es par, baja una posicion
--   (order_id - 1). Ordena por el order_id corregido."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - Swap de pares adyacentes: impar (1,3,5) -> +1 ; par (2,4,6) -> -1.
--     order_id % 2 != 0 detecta impares (el modulo, otra vez).
--   - Caso borde: ultimo order_id impar no tiene pareja siguiente -> se queda.
--     Por eso se compara order_id contra total_orders (= el ultimo).
--   - CROSS JOIN: order_counts tiene UNA fila (el total). CROSS JOIN pega ese
--     unico valor a TODAS las filas de orders, para poder compararse contra el.
--     Uso tipico del CROSS JOIN: traer un valor global (total/max/promedio)
--     a cada fila. Completa la familia de JOINs.
--
--   ALTERNATIVA MAS IDIOMATICA (pendiente): LEAD()/LAG() son funciones ventana
--   que miran la fila siguiente/anterior; "intercambiar con la de al lado" se
--   expresa naturalmente con ellas. Rehacer cuando domine mas ventanas.
-- ============================================================
