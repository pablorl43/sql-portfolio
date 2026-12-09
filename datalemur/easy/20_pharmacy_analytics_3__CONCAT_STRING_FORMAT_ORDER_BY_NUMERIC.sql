-- ============================================================
-- DataLemur | Pharmacy Analytics (Part 3)
-- Fuente     : CVS Health | Dificultad: Easy
-- Motor      : PostgreSQL 14
-- Conceptos  : Concatenacion de strings (CONCAT / ||), formateo de
--              numeros como texto, ROUND al millon, ORDER BY por el
--              numero (no por el texto), desempate alfabetico
-- URL        : https://datalemur.com/questions/total-drugs-sales
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Ventas totales por manufacturer, redondeadas al millon mas cercano,
--   en orden descendente de ventas; en caso de empate, alfabetico por
--   manufacturer. Formato de salida como texto: "$36 million".
--
-- ESQUEMA:
--   pharmacy_sales(product_id, units_sold, total_sales DECIMAL,
--       cogs DECIMAL, manufacturer VARCHAR, drug VARCHAR)
-- ============================================================

-- Solucion:
SELECT
    manufacturer,
    CONCAT('$', ROUND(SUM(total_sales) / 1000000), ' million') AS sales_mil
FROM pharmacy_sales
GROUP BY manufacturer
ORDER BY SUM(total_sales) DESC, manufacturer;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "Agrupa por manufacturer y suma sus ventas. Convierte esa suma a
--   millones (divide entre 1.000.000) y redondea. Arma un texto pegando
--   '$', ese numero, y ' million'. Ordena de mayor a menor por las ventas
--   reales; si hay empate, alfabetico por manufacturer."
--
-- RAZONAMIENTO / LECCIONES CLAVE:
--   - CONCAT('$', numero, ' million') (o '$' || numero || ' million')
--     pega pedazos de texto y numeros en una sola cadena -> "$114 million".
--     Es formateo para dashboards/reportes.
--   - ROUND(SUM(total_sales) / 1000000): redondear "al millon" = dividir
--     entre un millon y redondear -> da el numero de millones.
--   - ORDER BY POR EL NUMERO, no por el texto (LECCION CLAVE):
--     una vez que la columna es texto ("$4 million", "$70 million"), el
--     ORDER BY sobre ella ordena ALFABETICAMENTE, no por valor:
--     "$4..." quedaria mal ubicado frente a "$70...". Hay que ordenar por
--     la expresion numerica original: ORDER BY SUM(total_sales) DESC.
--     "Corre pero miente": el numero se ve bien pero el orden esta roto.
--   - Segundo criterio de orden (, manufacturer) para el desempate
--     alfabetico que pide el enunciado.
--
--   NOTA: la solucion oficial tambien muestra una version con CTE
--   (WITH drug_sales AS (...)), que nombra la subconsulta y hace la query
--   mas legible. Mismo resultado, sintaxis mas limpia — tema a estudiar.
-- ============================================================
