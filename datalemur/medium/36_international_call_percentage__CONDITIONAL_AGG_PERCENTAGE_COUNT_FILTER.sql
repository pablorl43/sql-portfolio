-- ============================================================
-- DataLemur | International Call Percentage
-- Fuente     : Verizon | Dificultad: MEDIUM
-- Motor      : PostgreSQL 14
-- Conceptos  : porcentaje con agregacion condicional (SUM(CASE)/COUNT(*)),
--              doble self-join a phone_info (caller y receiver), 100.0 para
--              division real, ROUND; alternativas oficiales: CASE..ELSE NULL,
--              COUNT(*) FILTER, y CTE con el filtro en el WHERE
-- URL        : https://datalemur.com/questions/international-call-percentage
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Una llamada es INTERNACIONAL cuando quien llama esta en un pais DISTINTO
--   al de quien recibe. Que % de las llamadas son internacionales?
--   Redondear a 1 decimal. Supuesto: phone_info.caller_id sirve tanto para
--   el que llama como para el que recibe (es la tabla de "info de personas").
--
-- ESQUEMA:
--   phone_calls(caller_id INT, receiver_id INT, call_time TIMESTAMP)
--   phone_info(caller_id INT, country_id INT, network INT, phone_number VARCHAR)
-- ============================================================

-- SOLUCION 1 (la mia): agregacion condicional, SUM(CASE)/COUNT(*)
SELECT
    ROUND(
        SUM(CASE WHEN c_country_id != r_country_id THEN 1 ELSE 0 END) * 100.0
        / COUNT(*)
    , 1) AS international_calls_pct
FROM (
    SELECT
        phi.caller_id,
        phc.receiver_id,
        phi.country_id  AS c_country_id,   -- pais del que LLAMA
        phi2.country_id AS r_country_id    -- pais del que RECIBE
    FROM phone_calls AS phc
    JOIN phone_info AS phi  ON phc.caller_id   = phi.caller_id
    JOIN phone_info AS phi2 ON phc.receiver_id = phi2.caller_id
) AS sub;

-- SOLUCION 2 (oficial #1): CASE ... THEN 1 ELSE NULL (dos LEFT JOIN, sin subconsulta)
-- SELECT ROUND(
--     100.0 * SUM(CASE WHEN caller.country_id <> receiver.country_id THEN 1 ELSE NULL END)
--     / COUNT(*)
-- , 1) AS international_call_pct
-- FROM phone_calls AS calls
-- LEFT JOIN phone_info AS caller   ON calls.caller_id   = caller.caller_id
-- LEFT JOIN phone_info AS receiver ON calls.receiver_id = receiver.caller_id;

-- SOLUCION 3 (oficial #2): COUNT(*) FILTER (WHERE ...)
-- SELECT ROUND(
--     100.0 * COUNT(*) FILTER (WHERE caller.country_id <> receiver.country_id)
--     / COUNT(*)
-- , 1) AS international_calls_pct
-- FROM phone_calls AS calls
-- LEFT JOIN phone_info AS caller   ON calls.caller_id   = caller.caller_id
-- LEFT JOIN phone_info AS receiver ON calls.receiver_id = receiver.caller_id;

-- SOLUCION 4 (oficial #3): CTE + filtro en el WHERE (numerador y denominador separados)
-- WITH international_calls AS (
--     SELECT caller.caller_id, caller.country_id,
--            receiver.caller_id, receiver.country_id
--     FROM phone_calls AS calls
--     LEFT JOIN phone_info AS caller   ON calls.caller_id   = caller.caller_id
--     LEFT JOIN phone_info AS receiver ON calls.receiver_id = receiver.caller_id
--     WHERE caller.country_id <> receiver.country_id      -- solo internacionales
-- )
-- SELECT ROUND(
--     100.0 * COUNT(*) / (SELECT COUNT(*) FROM phone_calls)  -- total completo
-- , 1) AS international_call_pct
-- FROM international_calls;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   SOL 1: "Para cada llamada, trae el pais del que llama y el pais del que
--   recibe (uniendo dos veces a phone_info). Recorre TODAS las filas: suma 1
--   cada vez que los paises difieren, 0 si no. Divide esas internacionales
--   entre el total de filas (COUNT(*)) por 100, redondea a 1 decimal."
--   SOL 4: "Primero QUEDATE solo con las internacionales (WHERE en la CTE),
--   cuentalas, y divide entre el total de llamadas (subconsulta aparte, porque
--   dentro de la CTE ya botaste las domesticas)."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - INTERNACIONAL = paises DISTINTOS -> "!=" / "<>". (Al revés, "=", cuenta
--     las DOMESTICAS: el error clasico de leer el enunciado a la ligera.)
--   - % = (parte / total) * 100. Clave del ejercicio: NO filtrar con WHERE si
--     en la MISMA consulta necesitas el total, porque WHERE BORRA filas y te
--     quedas sin denominador. Solucion: CLASIFICAR en vez de filtrar ->
--     agregacion condicional SUM(CASE WHEN ... THEN 1 ELSE 0 END).
--   - DENOMINADOR = COUNT(*), NO SUM(caller_id). Un id es una ETIQUETA, no una
--     magnitud; sumar/promediar ids no significa nada. "Cuantos registros hay"
--     SIEMPRE es COUNT. (Error que cometi: SUM(caller_id) daba 2.88 en vez de
--     54.5 porque sumaba los numeros de id, una cifra inflada.)
--   - 100.0 (con decimal) fuerza DIVISION REAL. Con 100 entero, Postgres hace
--     division entera y trunca -> 0. Multiplicar por 100.0 ANTES de dividir.
--   - ROUND(x, 1): el enunciado pide 1 decimal (54.5, no 54.538...).
--
--   ELSE 0 vs ELSE NULL (SOL 1 vs SOL 2) - matiz fino pero importante:
--     Con SUM() dan LO MISMO: SUM ignora los NULL, asi que "ELSE 0" y
--     "ELSE NULL" suman igual (0 no aporta; NULL se ignora).
--     PERO con COUNT() NO: COUNT(col) cuenta los NO-nulos. Por eso el truco
--     "CASE ... ELSE NULL" + COUNT(col) tambien sirve para contar condicional,
--     mientras que "ELSE 0" + COUNT contaria TODO (0 no es null). Regla mental:
--     SUM necesita numeros (1/0); COUNT de condicional necesita NULL en el else.
--
--   COUNT(*) FILTER (SOL 3) - la forma mas limpia y moderna en Postgres:
--     COUNT(*) FILTER (WHERE condicion) cuenta solo las filas que cumplen, SIN
--     borrar las demas. Es el equivalente legible de SUM(CASE WHEN...THEN 1).
--     Mismo patron que use en Odd/Even (#29). Preferible por claridad.
--
--   TRES caminos al mismo 54.5: (1) SUM(CASE)/COUNT(*) en una pasada,
--   (2) COUNT(*) FILTER/COUNT(*), (3) separar parte y total (CTE con WHERE +
--   subconsulta para el total). Los tres validos; FILTER es el mas elegante.
--
--   NOTA (criterio): la subconsulta de mi version trae un "ORDER BY caller_id
--   ASC" INUTIL. Ordenar filas que despues solo se agregan (SUM/COUNT) es
--   trabajo tirado: el motor puede ordenar miles de filas para nada. En un
--   resultado final el ORDER BY importa; dentro de una subconsulta que se va a
--   contar, no. (En las soluciones oficiales no esta.)
-- ============================================================
