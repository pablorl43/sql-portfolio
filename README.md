# SQL Portfolio — Pablo Rengifo

Documented SQL solutions written while preparing for **financial data analyst, data analyst and risk** roles.
Industrial Engineer (Universidad de los Andes) focused on finance and operations research.

- **37 interview-style problems** from [DataLemur](https://datalemur.com) (21 Easy, 16 Medium), PostgreSQL 14.
  Problems originally asked at companies such as JPMorgan, Robinhood, PayPal, Bloomberg, Amazon and Google.
- **Kaggle Intro to SQL** course (Google BigQuery): every lesson with real outputs, my mistakes and their fixes.

Each solution file contains the problem statement, the table schema, the final query,
a plain-language translation of the query and a reasoning block with the key lesson.
*Comments inside the files are in Spanish; English translations are in progress.*

## What this portfolio shows

| Skill | Where to look |
|---|---|
| Window functions (`ROW_NUMBER`, `RANK`, `DENSE_RANK`, rolling `AVG ... ROWS BETWEEN`) | Medium #22, #23, #25, #26, #32, #35 |
| Top-N per group and the **argmax pattern** | Medium #26, #31, #32 |
| Conditional aggregation and percentages (`SUM(CASE WHEN)`, `COUNT(*) FILTER`) | Easy #04, #12, #14 · Medium #24, #36, #37 |
| Full JOIN family (`INNER`, `LEFT`, `FULL OUTER`, `SELF`, `CROSS`) | Easy #02, #11, #13 · Medium #27, #30, #33 |
| CTEs and subqueries | Easy #05, #21 · Medium #26, #28 |
| Date arithmetic and formatting (`::date`, `MAKE_DATE`, `TO_CHAR`) | Easy #06, #16 · Medium #31, #35 |
| Three-valued logic and `NULL` handling | Easy #02, #03 · Medium #37 |
| Finance-flavoured data (trades, balances, card issuance, stock prices) | Easy #08, #12, #15 · Medium #31, #35 |

## Critical thinking: "it runs, but it lies"

The notes focus on queries that execute without error but return the wrong answer:

- `= NULL` / `OR NULL` instead of `IS NULL`: in #37 the wrong logic returned **3.0**; the correct value was **5.5**.
- Integer division truncating percentages; `ROW_NUMBER` vs `DENSE_RANK` with ties; `EXTRACT(DAY)` across month boundaries.
- Hard-coded thresholds vs dynamic subqueries (#28).
- An official solution that passes the grader but is logically wrong because it does not match rows by user (#33). My version fixes it.

## Repository structure

```
sql-portfolio/
├── README.md
├── datalemur/
│   ├── easy/      # 21 problems + README_es.md (concept summary)
│   └── medium/    # 16 problems + README_es.md (window functions summary)
├── kaggle-intro-to-sql/   # 5 lessons + full reference with glossary
└── notes/
    └── sql_execution_order_es.md   # why aliases work in ORDER BY but not WHERE
```

## Related project

**Hedging Oil Price and FX Risk at Ecopetrol: a Monte Carlo evaluation of derivative strategies**
(Python, NumPy, pandas: correlated simulation, Black-76, Garman-Kohlhagen, Cash Flow at Risk). Link coming soon.
