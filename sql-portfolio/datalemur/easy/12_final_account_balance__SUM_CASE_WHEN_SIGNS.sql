-- ============================================================
-- DataLemur | Final Account Balance
-- Fuente     : PayPal | Dificultad: Easy
-- Motor      : PostgreSQL 14
-- Conceptos  : Agregacion condicional con signos - SUM(CASE WHEN),
--              GROUP BY
-- URL        : https://datalemur.com/questions/final-account-balance
-- ------------------------------------------------------------
-- ENUNCIADO:
--   Calcular el balance final de cada cuenta considerando todas las
--   transacciones. Balance = total depositado - total retirado.
--
-- ESQUEMA:
--   transactions(transaction_id INTEGER, account_id INTEGER,
--                amount DECIMAL, transaction_type VARCHAR)
--   -- transaction_type in ('Deposit','Withdrawal')
-- ============================================================

-- Solucion (Forma A: un solo SUM con un CASE de dos ramas):
SELECT
    account_id,
    SUM(CASE WHEN transaction_type = 'Deposit'    THEN amount
             WHEN transaction_type = 'Withdrawal' THEN -amount
        END) AS final_balance
FROM transactions
GROUP BY account_id;

-- ------------------------------------------------------------
-- EN LENGUAJE NATURAL:
--   "De la tabla transactions, agrupa por cuenta. Para cada cuenta,
--   recorre sus transacciones: si es deposito toma el monto en
--   positivo, si es retiro toma el monto en negativo, y suma todo.
--   Ese total es el balance final de la cuenta."
--
-- RAZONAMIENTO / LECCION CLAVE:
--   - Depositos y retiros estan MEZCLADOS en la misma columna (amount);
--     los distingue transaction_type. No se puede SUM(amount) a secas
--     (sumaria depositos Y retiros juntos). Hay que sumar depositos como
--     positivos y retiros como negativos -> AGREGACION CONDICIONAL.
--   - Mismo patron que Laptop vs Mobile (SUM(CASE WHEN)), aplicado a un
--     problema que parece distinto. Reconocer el patron > memorizar.
--   - ANATOMIA correcta del CASE (error comun mezclar formas):
--       UN SUM( ... )  con  UN CASE  que tiene DOS WHEN  y UN END.
--       SUM(CASE WHEN ... THEN ... WHEN ... THEN ... END)
--     NO existe "SUM con dos CASE adentro". Eso da syntax error.
--   - Forma B equivalente (dos SUM restados, cada uno su CASE):
--       SUM(CASE WHEN transaction_type='Deposit'    THEN amount ELSE 0 END)
--     - SUM(CASE WHEN transaction_type='Withdrawal' THEN amount ELSE 0 END)
--     Elegir UNA forma, no mezclarlas.
--   - GROUP BY account_id: un resultado por cuenta.
-- ============================================================
