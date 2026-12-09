-- ============================================================
-- DataLemur | Page With No Likes
-- Fuente     : Facebook | Dificultad: Easy
-- Motor      : PostgreSQL 14
-- Conceptos  : LEFT JOIN, IS NULL (vs = NULL)
-- URL        : https://datalemur.com/questions/sql-page-with-no-likes
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Dadas dos tablas (paginas y sus likes), devolver los IDs de
--   las paginas de Facebook que tienen CERO likes.
--   Ordenar ascendente por page_id.
--
-- ESQUEMA:
--   pages(page_id INTEGER, page_name VARCHAR)
--   page_likes(user_id INTEGER, page_id INTEGER, liked_date DATETIME)
-- ============================================================

-- Solucion:
SELECT p.page_id
FROM pages AS p
LEFT JOIN page_likes AS pl
    ON p.page_id = pl.page_id
WHERE pl.page_id IS NULL
ORDER BY p.page_id;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "Toma TODAS las paginas (tabla izquierda) y pegales su
--   informacion de likes cuando exista coincidencia de page_id.
--   Las paginas sin ningun like quedaran con las columnas de
--   page_likes en NULL. Quedate solo con esas (pl.page_id IS NULL)
--   y ordenalas por page_id ascendente."
--
-- RAZONAMIENTO / LECCION CLAVE:
--   - Una pagina "sin likes" NO tiene una fila con COUNT = 0 en
--     page_likes: simplemente NO EXISTE ahi. Es una AUSENCIA.
--     Por eso COUNT sobre page_likes nunca la veria.
--   - LEFT JOIN conserva TODAS las filas de la izquierda (pages)
--     aunque no haya pareja en la derecha; cuando no hay pareja,
--     rellena la derecha con NULL. Ese NULL = "sin likes".
--   - REGLA DE ORO: NUNCA usar "= NULL". En SQL, NULL es "desconocido",
--     y cualquier comparacion con = contra NULL da UNKNOWN (ni TRUE
--     ni FALSE). El WHERE solo deja pasar TRUE, asi que "= NULL"
--     descarta TODO -> 0 filas. Se usa "IS NULL" (prueba de nulidad).
--   - Ordenar por p.page_id (la columna con valor real), no por
--     pl.page_id (que aqui siempre es NULL).
--
--   PATRON DE RIESGO: detectar ausencias (cliente sin transacciones,
--   cuenta sin garantia) se hace comparando contra el universo
--   completo con LEFT JOIN + IS NULL, no contando.
-- ============================================================
