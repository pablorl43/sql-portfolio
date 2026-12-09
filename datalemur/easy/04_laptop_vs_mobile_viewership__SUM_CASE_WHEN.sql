-- ============================================================
-- DataLemur | Laptop vs. Mobile Viewership
-- Fuente     : New York Times | Dificultad: Easy
-- Motor      : PostgreSQL 14
-- Conceptos  : Agregacion condicional - SUM(CASE WHEN), tambien
--              FILTER y COUNT(CASE WHEN); IN
-- URL        : https://datalemur.com/questions/laptop-mobile-viewership
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Calcular la viewership total de laptops y de moviles, donde
--   movil = tablet + phone. Salida: laptop_views y mobile_views
--   (una sola fila, dos columnas).
--
-- ESQUEMA:
--   viewership(user_id INTEGER, device_type VARCHAR, view_time TIMESTAMP)
--   device_type in ('laptop','tablet','phone')
-- ============================================================

-- Solucion (SUM + CASE WHEN, portable a cualquier motor):
SELECT
    SUM(CASE WHEN device_type = 'laptop' THEN 1 ELSE 0 END) AS laptop_views,
    SUM(CASE WHEN device_type IN ('tablet','phone') THEN 1 ELSE 0 END) AS mobile_views
FROM viewership;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "Recorre cada fila. Para laptop_views: si el device es laptop
--   anota un 1, si no un 0, y suma todos esos unos y ceros. Para
--   mobile_views: si el device es tablet o phone anota un 1, si no
--   un 0, y suma. El resultado son dos totales en una sola fila."
--
-- RAZONAMIENTO / LECCION CLAVE:
--   - Esto es AGREGACION CONDICIONAL: contar/sumar solo las filas
--     que cumplen una condicion.
--   - Error a evitar: COUNT(*) AS laptop, COUNT(*) AS mobile daria
--     el MISMO numero en ambas columnas (cuenta TODAS las filas).
--     El alias solo etiqueta; no cambia el calculo. "Corre pero miente".
--   - El CASE marca cada fila (1 o 0) y el SUM totaliza. Dos etapas:
--     marcar (por fila) y totalizar (agregacion).
--
--   TRES FORMAS EQUIVALENTES (todas dan lo mismo):
--   1) FILTER          -> COUNT(*) FILTER (WHERE device_type='laptop')
--                         [SOLO PostgreSQL; se cae en MySQL/SQL Server]
--   2) SUM(CASE WHEN)  -> necesita ELSE 0 (suma unos y ceros)  [UNIVERSAL]
--   3) COUNT(CASE WHEN)-> SIN ELSE (la fila que no cumple queda NULL,
--                         y COUNT ignora NULL)                 [UNIVERSAL]
--
--   TRAMPA "corre pero miente": COUNT(CASE WHEN ... THEN 1 ELSE 0 END)
--   contaria TAMBIEN los ceros (0 no es NULL) -> devuelve el total.
--   REGLA: SUM va con ELSE 0; COUNT va sin ELSE. Nunca los cruces.
--
--   Nota dialecto: FILTER es mas elegante pero solo Postgres.
--   Para entrevistas sin saber el motor, usar SUM(CASE WHEN) (portable).
-- ============================================================
