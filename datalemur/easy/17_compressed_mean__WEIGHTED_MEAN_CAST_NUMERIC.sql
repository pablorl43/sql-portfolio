-- ============================================================
-- DataLemur | Compressed Mean
-- Fuente     : Alibaba | Dificultad: Easy
-- Motor      : PostgreSQL 14
-- Conceptos  : Media ponderada, cast ::numeric para ROUND,
--              evitar division entera
-- URL        : https://datalemur.com/questions/alibaba-compressed-mean
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Media (promedio) del numero de items por orden, redondeada a 1
--   decimal. La tabla guarda, por cada item_count, cuantas ordenes lo
--   tienen (order_occurrences). Es una MEDIA PONDERADA.
--
-- ESQUEMA:
--   items_per_order(item_count INTEGER, order_occurrences INTEGER)
-- ============================================================

-- Solucion:
SELECT
    ROUND(
        SUM(item_count * order_occurrences)::numeric
        / SUM(order_occurrences)
    , 1) AS mean
FROM items_per_order;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "Multiplica cada item_count por cuantas ordenes lo tienen y suma todo
--   (total de items). Divide entre el total de ordenes (suma de
--   order_occurrences). Redondea a 1 decimal. Eso es la media ponderada."
--   Ej.: (1*500 + 2*1000 + 3*800 + 4*1000) / (500+1000+800+1000)
--        = 8900 / 3300 = 2.7
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - MEDIA PONDERADA, no AVG(item_count): cada fila representa MUCHAS
--     ordenes (order_occurrences), asi que hay que pesar cada item_count
--     por su numero de ordenes. AVG(item_count) daria (1+2+3+4)/4 = 2.5,
--     ignorando los pesos -> incorrecto.
--   - numerador = SUM(item_count * order_occurrences)
--     denominador = SUM(order_occurrences)
--   - ::numeric hace DOS cosas: (1) evita la division entera (que
--     truncaria a 2 en vez de 2.7), y (2) da el tipo que ROUND necesita.
--   - TRAMPA de tipos en Postgres: ROUND(x, n) con decimales SOLO existe
--     para 'numeric'. Si x es 'double precision' (p.ej. por multiplicar
--     por 1.0), da error "function round(double precision, integer) does
--     not exist". Solucion: castear con ::numeric antes de redondear.
--     (Primo del ::date: en Postgres los tipos importan y hay que convertir.)
-- ============================================================
