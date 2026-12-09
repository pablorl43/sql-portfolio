-- ============================================================
-- INTRO TO SQL (Kaggle) — LECCIÓN 1: SELECT, FROM & WHERE
-- Tabla: global_air_quality (dataset: openaq) — mediciones de contaminación
-- ------------------------------------------------------------
-- Columnas usadas:
--   location   TEXT      -- nombre del sitio de medición
--   city       TEXT      -- ciudad
--   country    TEXT      -- país (ej: 'US', 'PL')
--   pollutant  TEXT      -- contaminante (ej: 'bc')
--   value      FLOAT     -- valor medido
--   unit       TEXT      -- unidad (ej: 'µg/m³', 'ppm')
--   timestamp  TIMESTAMP -- fecha/hora de la medición
--
-- Filas de ejemplo (reales del preview):
--   location               | city    | country | pollutant | value   | unit  | timestamp
--   Borówiec, ul. Drapałka | Borówiec| PL      | bc        | 0.85217 | µg/m³ | 2022-04-28 07:00:00
--   Kraków, ul. Bulwarowa  | Kraków  | PL      | bc        | 0.91284 | µg/m³ | 2022-04-27 23:00:00
-- ============================================================


-- ------------------------------------------------------------
-- PLANTILLA: cómo se ejecuta una query en Kaggle (patrón fijo)
-- El SQL de abajo es solo el texto de la consulta. En el notebook
-- de Kaggle, cada query se envuelve SIEMPRE en este mismo patrón
-- de Python. Lo que cambia es el nombre de las variables.
-- ------------------------------------------------------------
--   query = """
--           SELECT ...
--           FROM `...`
--           WHERE ...
--           """
--   # limita el gasto de datos (cancela si excede la cuota)
--   safe_config = bigquery.QueryJobConfig(maximum_bytes_billed=10**10)
--   query_job   = client.query(query, job_config=safe_config)  # manda la query
--   results     = query_job.to_dataframe()   # convierte el resultado en DataFrame
--   print(results.head())                     # muestra las primeras filas
--   q_1.check()                               # el corrector valida tu respuesta
-- ------------------------------------------------------------


-- Explorar la tabla:
SELECT *
FROM `bigquery-public-data.openaq.global_air_quality`
LIMIT 10;

-- Ejemplo del tutorial: la ciudad de las filas donde el país es 'US'
SELECT city
FROM `bigquery-public-data.openaq.global_air_quality`
WHERE country = 'US';
-- Resultado: (no capturé el output; forma esperada: una columna 'city'
--             con los nombres de ciudades de EE.UU.)

-- Ejercicio 1: ¿qué países reportan en unidades "ppm"?
SELECT country
FROM `bigquery-public-data.openaq.global_air_quality`
WHERE unit = 'ppm';
-- Resultado (real, primeras filas — salen con duplicados):
--   country
--   AR
--   AR
--   AR
--   AR
--   CO
--   (Argentina y Colombia entre los que reportan en ppm. Aparecen repetidos;
--    con SELECT DISTINCT country saldría cada país una sola vez.)

-- Ejercicio 2: todas las columnas de las filas con contaminación = 0
SELECT *
FROM `bigquery-public-data.openaq.global_air_quality`
WHERE value = 0;
-- Resultado (real, primeras filas):
--   location                              | city                | country | pollutant | value | unit  | timestamp
--   Koszalin, ul. Armii Krajowej          | Koszalin            | PL      | bc        | 0.0   | µg/m³ | 2022-05-05 01:00:00
--   Żary, ul. Szymanowskiego 8            | Żary                | PL      | bc        | 0.0   | µg/m³ | 2022-05-02 12:00:00
--   Kraków, ul. Bulwarowa                 | Kraków              | PL      | bc        | 0.0   | µg/m³ | 2022-04-08 04:00:00
--   Gorzów Wlkp. ul. Kosynierów Gdyńskich | Gorzów Wielkopolski | PL      | bc        | 0.0   | µg/m³ | 2022-05-12 16:00:00
--   Zielonka, Bory Tucholskie             | Zielonka            | PL      | bc        | 0.0   | µg/m³ | 2022-04-16 04:00:00

-- Bonus: SELECT DISTINCT elimina duplicados (cada país una sola vez)
SELECT DISTINCT country
FROM `bigquery-public-data.openaq.global_air_quality`
WHERE unit = 'ppm';


-- ============================================================
-- ⚠️ ERRORES QUE COMETÍ AQUÍ (y cómo se corrigen)
-- ------------------------------------------------------------
-- 1) Escribí el SQL como si fuera código Python suelto:
--        first_query = SELECT country FROM table WHERE unit = "ppm"
--    → SyntaxError. El SQL debe ir DENTRO de un string, entre comillas
--      triples:
--        first_query = """
--                      SELECT country
--                      FROM `...`
--                      WHERE unit = "ppm"
--                      """
--
-- 2) Dejé el "=" solo al final de la línea y el """ en la línea de abajo:
--        first_query =
--        """ ...
--    → SyntaxError. El "= \"\"\"" debe quedar en la MISMA línea:
--        first_query = """
--
-- 3) Dejé el hueco ____ sin llenar:
--        zero_pollution_results = ____   # Your code goes here
--    → Luego .head() explota con AttributeError, porque ____ no es
--      un DataFrame. Hay que completar:
--        zero_pollution_results = query_job.to_dataframe()
-- ============================================================

-- ============================================================
-- 📝 NOTAS CONCEPTUALES
-- ------------------------------------------------------------
-- • El nombre de la tabla en el FROM va con la RUTA COMPLETA entre
--   backticks: `proyecto.dataset.tabla`.
--   Ej: `bigquery-public-data.openaq.global_air_quality`
--   (No basta con poner "table" ni solo el nombre corto.)
--
-- • Las comillas triples """ permiten escribir la query en varias
--   líneas y usar comillas dobles adentro sin conflicto.
--
-- • SELECT columna  → muestra los valores de esa columna, fila por fila.
--   SELECT *         → muestra todas las columnas.
--   SELECT DISTINCT  → elimina filas duplicadas del resultado.
--
-- • WHERE filtra filas ANTES de mostrarlas. Los textos van entre
--   comillas ('ppm'); los números no (value = 0).
-- ============================================================
