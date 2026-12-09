-- ============================================================
-- INTRO TO SQL (Kaggle) — LECCIÓN 4: AS & WITH (alias y CTEs)
-- Tabla: taxi_trips (dataset: chicago_taxi_trips) — viajes de taxi
-- ------------------------------------------------------------
-- Columnas usadas:
--   trip_start_timestamp  TIMESTAMP -- inicio del viaje
--   trip_end_timestamp    TIMESTAMP -- fin del viaje
--   trip_seconds          INTEGER   -- duración en segundos
--   trip_miles            FLOAT     -- distancia en millas
--   (los campos de ubicación traen None/NaN → cuidado al usarlos)
--
-- Filas de ejemplo (reales del preview):
--   trip_start_timestamp | trip_end_timestamp  | trip_seconds | trip_miles
--   2016-02-01 17:45:00  | 2016-02-01 17:45:00 | 210          | 1.0
--   2016-02-01 17:45:00  | 2016-02-01 18:15:00 | 1438         | 2.8
--
-- Cómo se descubrió el nombre de la tabla (ejercicio "Find the data"):
--   dataset_ref = client.dataset("chicago_taxi_trips", project="bigquery-public-data")
--   tables = list(client.list_tables(client.get_dataset(dataset_ref)))
--   for t in tables: print(t.table_id)   → apareció: taxi_trips
-- ============================================================


-- Explorar la tabla:
SELECT *
FROM `bigquery-public-data.chicago_taxi_trips.taxi_trips`
LIMIT 10;

-- Ejercicio 3: número de viajes por año
SELECT EXTRACT(YEAR FROM trip_start_timestamp) AS year,
       COUNT(1) AS num_trips
FROM `bigquery-public-data.chicago_taxi_trips.taxi_trips`
GROUP BY year
ORDER BY year;
-- Resultado (real, primeras filas):
--   year | num_trips
--   2013 | 47108387
--   2014 | 33689489
--   2015 | 34759549
--   2016 | 25907313
--   2017 | 14799687
--   ...  | (sigue bajando hasta 2023)

-- Ejercicio 4: viajes por mes, solo en 2016
SELECT EXTRACT(MONTH FROM trip_start_timestamp) AS month,
       COUNT(1) AS num_trips
FROM `bigquery-public-data.chicago_taxi_trips.taxi_trips`
WHERE EXTRACT(YEAR FROM trip_start_timestamp) = 2016
GROUP BY month
ORDER BY month;
-- Resultado (real, primeras filas):
--   month | num_trips
--   1     | 2271440
--   2     | 2338006
--   3     | 2648604
--   4     | 2630693
--   ...   | (hasta 12 | 1413326)

-- Ejercicio 5 (el difícil): viajes y velocidad promedio por hora, ene-mar 2016
-- CTE (WITH): primero filtra los viajes relevantes en una "tabla temporal",
-- luego calcula sobre ese subconjunto más pequeño.
WITH RelevantRides AS
(
    SELECT trip_start_timestamp, trip_miles, trip_seconds
    FROM `bigquery-public-data.chicago_taxi_trips.taxi_trips`
    WHERE trip_start_timestamp > '2016-01-01'
      AND trip_start_timestamp < '2016-04-01'
      AND trip_seconds > 0
      AND trip_miles > 0
)
SELECT EXTRACT(HOUR FROM trip_start_timestamp) AS hour_of_day,
       COUNT(1) AS num_trips,
       3600 * SUM(trip_miles) / SUM(trip_seconds) AS avg_mph
FROM RelevantRides
GROUP BY hour_of_day
ORDER BY hour_of_day;
-- Resultado (real, primeras filas):
--   hour_of_day | num_trips | avg_mph
--   0           | 155652    | 16.505345
--   1           | 135499    | 16.369525
--   2           | 114019    | 15.345989
--   3           | 95373     | 14.948662
--   ...         | ...       | (hasta la hora 23)


-- ============================================================
-- ⚠️ ERRORES / TROPIEZOS DE ESTA LECCIÓN
-- ------------------------------------------------------------
-- 1) Intenté correr el notebook en Google Colab en vez de Kaggle:
--        KaggleApiHTTPError: 400 Bad Request (DownloadDataset)
--    → Colab no tiene las credenciales de Kaggle ni el corrector.
--      Estos ejercicios se hacen DENTRO de Kaggle. (Para guardar el
--      trabajo: File → Download Notebook baja un .ipynb.)
--
-- Ejercicio 5 (CTE) — errores dentro del WITH:
--   2) Repetí trip_start_timestamp y olvidé traer trip_miles.
--      El CTE debe traer las 3 columnas que se usan después:
--      trip_start_timestamp, trip_seconds, trip_miles.
--   3) Fechas sin comillas: BETWEEN 2016-01-01 AND 2016-04-01
--      → sin comillas se interpreta como resta de números.
--      Correcto: '2016-01-01' y '2016-04-01' (con comillas).
--
-- Ejercicio 5 — errores en el SELECT final:
--   4) Faltó el alias AS hour_of_day en EXTRACT(HOUR ...).
--   5) Faltó la 3ª columna avg_mph:
--        3600 * SUM(trip_miles) / SUM(trip_seconds) AS avg_mph
--   6) Coma de más después de num_trips.
--   7) GROUP BY / ORDER BY usaban "HOUR" (no existe). Debe ser el
--      alias: GROUP BY hour_of_day / ORDER BY hour_of_day.
-- ============================================================

-- ============================================================
-- 📝 NOTAS CONCEPTUALES
-- ------------------------------------------------------------
-- • AS solo renombra una columna en el resultado (le pone un alias
--   legible). Sin AS, una agregación sale con un nombre feo como f0_.
--
-- • WITH nombre AS ( ... ) crea un CTE: una "tabla temporal" que existe
--   solo durante la query. Sirve para filtrar/reducir primero y luego
--   trabajar sobre ese subconjunto. El CTE solo SELECCIONA/FILTRA;
--   los cálculos finales van en el SELECT de abajo.
--
-- • EXTRACT(YEAR|MONTH|HOUR FROM timestamp) saca una parte de una fecha.
--
-- • avg_mph = 3600 * SUM(millas) / SUM(segundos):
--     millas/segundos = millas por segundo; x3600 (seg. por hora)
--     lo convierte a millas por hora. Se usan SUM (no promedios sueltos)
--     para ponderar bien: un viaje largo pesa más que uno corto.
-- ============================================================
