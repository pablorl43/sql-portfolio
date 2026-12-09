-- ============================================================
-- DataLemur | Odd and Even Measurements
-- Fuente     : Google | Dificultad: MEDIUM
-- Motor      : PostgreSQL 14
-- Conceptos  : ROW_NUMBER + PARTITION BY, MOD (par/impar), agregacion
--              condicional sumando VALORES, CAST de fecha; alternativa FILTER
-- URL        : https://datalemur.com/questions/odd-even-measurements
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Por cada dia, sumar por separado los measurement_value de las mediciones
--   impares (1a,3a,5a) y las pares (2a,4a,6a). Salida: measurement_day,
--   odd_sum, even_sum.
--
-- ESQUEMA:
--   measurements(measurement_id, measurement_value DECIMAL, measurement_time TIMESTAMP)
-- ============================================================

-- SOLUCION 1 (la mia): ROW_NUMBER + MOD + SUM(CASE WHEN)
SELECT
    sub.measurement_day,
    SUM(CASE WHEN MOD(sub.measurement_num, 2) = 1 THEN sub.measurement_value ELSE 0 END) AS odd_sum,
    SUM(CASE WHEN MOD(sub.measurement_num, 2) = 0 THEN sub.measurement_value ELSE 0 END) AS even_sum
FROM (
    SELECT
        CAST(measurement_time AS DATE) AS measurement_day,
        measurement_value,
        ROW_NUMBER() OVER (
            PARTITION BY CAST(measurement_time AS DATE)
            ORDER BY measurement_time
        ) AS measurement_num
    FROM measurements
) AS sub
GROUP BY sub.measurement_day
ORDER BY sub.measurement_day;

-- SOLUCION 2 (oficial): misma idea con FILTER (solo Postgres)
-- SUM(measurement_value) FILTER (WHERE measurement_num % 2 != 0) AS odd_sum
-- SUM(measurement_value) FILTER (WHERE measurement_num % 2 =  0) AS even_sum

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   INTERNO: "Numera las mediciones de cada dia en orden cronologico
--   (ROW_NUMBER + PARTITION BY la fecha). Cada dia: 1a, 2a, 3a..."
--   EXTERNO: "Agrupa por dia. Suma los valores de las de posicion impar
--   (odd_sum) y, por separado, las de posicion par (even_sum)."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - MOD(n, 2) = 1 -> impar ; = 0 -> par. (Operador % equivalente.)
--   - SUM(CASE WHEN ... THEN measurement_value ...): se suman VALORES, no 1.
--     (Contraste con contar, donde iba THEN 1.) SUM va con ELSE 0.
--   - ROW_NUMBER() OVER (PARTITION BY dia ORDER BY tiempo): numera las
--     mediciones por dia; esa posicion es la que define par/impar.
--   - CAST(measurement_time AS DATE): da la fecha pura (ej. 2022-07-10).
--     Forma estandar/portable (equivale a ::date y a DATE_TRUNC('day',...)).
--     NO usar EXTRACT(DAY): daria solo el numero de dia y fusionaria meses.
--   - GROUP BY measurement_day porque se mezcla columna + agregaciones.
--   - FILTER (Sol 2): mas corto pero solo Postgres; CASE WHEN es universal.
-- ============================================================
