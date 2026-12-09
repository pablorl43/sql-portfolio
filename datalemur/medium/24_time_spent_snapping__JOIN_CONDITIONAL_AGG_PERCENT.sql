-- ============================================================
-- DataLemur | Time Spent Snapping (Snaps vs Opens por edad)
-- Fuente     : Snapchat | Dificultad: MEDIUM
-- Motor      : PostgreSQL 14
-- Conceptos  : JOIN + agregacion condicional SUM(CASE WHEN), porcentaje
--              sin division entera (*100.0), ROUND, filtrar con WHERE
-- URL        : https://datalemur.com/questions/time-spent-snaps
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Porcentaje de tiempo enviando (send) vs abriendo (open) snaps, sobre
--   el total de esas dos actividades, agrupado por grupo de edad.
--   Redondear a 2 decimales.
--     send_perc = tiempo send / (tiempo send + tiempo open) * 100
--     open_perc = tiempo open / (tiempo send + tiempo open) * 100
--
-- ESQUEMA:
--   activities(activity_id, user_id, activity_type VARCHAR, time_spent FLOAT,
--              activity_date DATETIME)   -- activity_type in ('send','open','chat')
--   age_breakdown(user_id INTEGER, age_bucket VARCHAR)
-- ============================================================

-- Solucion:
SELECT
    ab.age_bucket,
    ROUND(SUM(CASE WHEN a.activity_type = 'send' THEN a.time_spent ELSE 0 END) * 100.0
          / SUM(a.time_spent), 2) AS send_perc,
    ROUND(SUM(CASE WHEN a.activity_type = 'open' THEN a.time_spent ELSE 0 END) * 100.0
          / SUM(a.time_spent), 2) AS open_perc
FROM activities AS a
JOIN age_breakdown AS ab ON a.user_id = ab.user_id
WHERE a.activity_type IN ('send', 'open')
GROUP BY ab.age_bucket;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "Une activities con age_breakdown por user_id para pegarle a cada
--   actividad el grupo de edad del usuario. Quedate solo con send y open.
--   Agrupa por grupo de edad. Para send_perc: suma el tiempo de 'send',
--   divide entre el tiempo total (send+open), por 100. Igual para open.
--   Redondea a 2 decimales."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - AGREGACION CONDICIONAL con time_spent (no 1): dentro del SUM va
--     CASE WHEN ... THEN a.time_spent, porque sumas TIEMPO, no cuentas
--     eventos. Con ELSE 0 (regla: SUM va con ELSE 0).
--   - Denominador SUM(a.time_spent): como el WHERE ya dejo solo send/open,
--     ese total es send+open. Por eso se filtra 'chat' con WHERE: si no,
--     'chat' inflaria el denominador y los % saldrian mal ("corre pero miente").
--   - WHERE para el subconjunto: como TODA la query gira sobre send/open,
--     WHERE ... IN ('send','open') es mas limpio que meter chat en los CASE.
--   - *100.0 (no *100): evita la division entera que truncaria decimales.
--   - ROUND(..., 2): el enunciado pide 2 decimales.
--
--   NOTA: la solucion oficial uso FILTER en vez de CASE WHEN:
--     SUM(time_spent) FILTER (WHERE activity_type = 'send')
--   Es equivalente pero FILTER es SOLO PostgreSQL; CASE WHEN es universal
--   (portable a MySQL, SQL Server). Buena eleccion usar CASE WHEN.
-- ============================================================
