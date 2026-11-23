# CP4 – Query Performance and Execution Plan Report

## 1. Environment
- Database: PostgreSQL
- Database name: learnhub_ap
- Dataset: Synthetic benchmark dataset
- Measurement: EXPLAIN (ANALYZE, BUFFERS)
- Python PostgreSQL driver: psycopg 3.3.9

## 2. Database Structure
The database contains 8 tables:
users, courses, lessons, enrollments, payments, reviews,
learning_progress, and the associated relational constraints.

Six additional indexes were created in the schema.

## 3. Dataset Size

| Table | Rows |
|---|---:|
| users | 2,000 |
| courses | 300 |
| lessons | 6,000 |
| enrollments | 5,000 |
| payments | 5,000 |
| reviews | 1,667 |
| learning_progress | 5,000 |
| **Total** | **24,967** |

All records are synthetic and were generated for benchmarking.

## 4. Measured Query Timings

Ten parameter-free READ queries were executed.

| Query | Execution time (ms) |
|---|---:|
| R3 | 1.496 |
| R5 | 0.843 |
| R6 | 12.943 |
| R9 | 0.271 |
| R31 | 1.140 |
| R36 | 2.001 |
| R37 | 1.851 |
| R38 | 0.978 |
| R53 | 60.294 |
| R55 | 1.200 |

These are individual execution measurements, not multi-run averages.

## 5. Execution Plans

Raw execution plans are stored in `dbms/plans/`.

The timing CSV is available at `dbms/plans/timings.csv`.

## 6. Benchmark Coverage

The workload contains:
- 58 READ queries (R1–R58)
- 30 WRITE queries (W1–W30)
- 88 queries in total

At the time of this report, 10 READ queries have measured execution plans.
The remaining 48 READ queries and all 30 WRITE queries are pending.

## 7. Observations

- R9 was the fastest measured query at 0.271 ms.
- R53 was the slowest measured query at 60.294 ms.
- R6 took 12.943 ms.
- Dashboard/catalog-style query R53 is a candidate for further query-plan analysis.
- Further repeated measurements are required before drawing definitive performance conclusions.

## 8. Limitations

The dataset is synthetic and relatively small.
Only ten parameter-free queries were measured.
No multi-run averages or full workload comparison are available yet.
Results should not be interpreted as production-scale performance.

## 9. Conclusion

The LearnHub database schema and synthetic benchmark dataset were
successfully initialized. Ten READ query execution plans and timings
were collected. Further benchmarking is required to complete CP4
performance coverage.
