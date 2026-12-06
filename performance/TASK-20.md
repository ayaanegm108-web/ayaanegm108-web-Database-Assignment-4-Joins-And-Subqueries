# Task 20 — Developer A vs. Developer B

## 1. Same result?
Rows returned by A: 15,044  Rows returned by B: 15,044
How I proved they are identical: using EXCEPT in both directions (A EXCEPT B, and B EXCEPT A). Both returned 0 rows, and the row counts are equal, so the result sets are identical.

- Developer A: `SELECT DISTINCT s.Id, s.StudentNumber FROM [identity].StudentProfiles s INNER JOIN delivery.Enrollments e ON e.StudentId = s.Id ORDER BY s.StudentNumber, s.Id`
- Developer B: `SELECT s.Id, s.StudentNumber FROM [identity].StudentProfiles s WHERE EXISTS (SELECT 1 FROM delivery.Enrollments e WHERE e.StudentId = s.Id) ORDER BY s.StudentNumber, s.Id`

## 2. Actual execution plans
![Developer A plan](screenshots/01-dev-a-actual-plan.jpg)
![Developer B plan](screenshots/02-dev-b-actual-plan.jpg)

## 3. Operators            (every operator: what it does, why SQL Server chose it)
Both plans have the same shape (read right to left):

| Operator | What it does | Why SQL Server chose it |
|---|---|---|
| Index Scan (NonClustered) on Enrollments (IX_Enrollment…) | Reads all 388,780 index rows, ordered by StudentId | There is no filter, so every enrollment must be read. A narrow nonclustered index is cheaper than the base table, and it returns rows already sorted by StudentId. |
| Stream Aggregate | Collapses the 388,780 rows into 15,044 distinct StudentIds | The input is already sorted by StudentId, so no hash table or extra sort is needed. |
| Index Scan (NonClustered) on StudentProfiles (UQ_Student…) | Reads all 85,000 students | The unique index covers Id and StudentNumber, which are the only columns needed. |
| Hash Match (Inner Join) | Joins the 85,000 students with the 15,044 distinct StudentIds | The inputs are not sorted on the same key, so Merge Join would need an extra sort. Nested Loops would need 85,000 seeks. |
| Sort | Orders the 15,044 rows by StudentNumber, Id | Hash Match does not preserve order, so ORDER BY needs an explicit sort. |
| SELECT | Returns the rows | — |

## 4. Duplicate enrollments (where each plan removes them)
- Developer A (DISTINCT + JOIN): the Stream Aggregate on Enrollments removes the duplicates before the join (388,780 rows become 15,044). The optimizer pushed the DISTINCT below the join.
- Developer B (EXISTS): EXISTS is a semi-join and never produces duplicates. SQL Server implemented it with the same Stream Aggregate on Enrollments before the join.

Both plans remove the duplicates at the same place.

## 5. Seek / Scan / Sort / Aggregate (which ones, on which table)
- Seek: none in either plan.
- Scan: Index Scan on Enrollments (62% of cost) and Index Scan on StudentProfiles (9%).
- Aggregate: one Stream Aggregate on Enrollments (4%).
- Sort: one final Sort (12%), caused by ORDER BY.
- Join: Hash Match (14%).

## 6. STATISTICS IO and TIME
![Developer A statistics](screenshots/03-dev-a-statistics-io-time.jpg)
![Developer B statistics](screenshots/04-dev-b-statistics-io-time.jpg)

| Table | A logical | A physical | B logical | B physical |
|---|---|---|---|---|
| StudentProfiles | 557 | 3 | 557 | 3 |
| Enrollments | 4,095 | 254 | 4,095 | 372 |
| Worktable / Workfile | 0 | 0 | 0 | 0 |

Logical reads are identical. Physical reads depend on buffer cache state, not on the query: Developer A's Enrollments physical reads ranged from 0 to 1,319 across runs of the same query. There is no spill (Worktable and Workfile are 0).

## 7. Five runs after warm-up
Run 1 of each query (A: 7,820 ms with 1,319 physical reads; B: 583 ms with 362 physical reads) was a cold-cache warm-up and is excluded from the averages.

| Run | Order  | A elapsed (ms) | B elapsed (ms) |
|-----|--------|----------------|----------------|
| 1   | A → B  | 200 | 214 |
| 2   | B → A  | 208 | 325 |
| 3   | A → B  | 146 | 241 |
| 4   | B → A  | 139 | 240 |
| 5   | A → B  | 237 | 368 |
| Avg |        | 186.0 | 277.6 |

Note: the runs were executed in two blocks (all of A, then all of B) instead of alternating, and Developer B still had physical reads on Enrollments in every run (157 to 665), while A had zero physical reads in two runs (146 and 139 ms). The elapsed gap therefore reflects cache state, not the query text.

CPU times (ms), runs 1 to 5: A = 94, 94, 15, 31, 47 (avg 56.2); B = 62, 94, 141, 94, 78 (avg 93.8).

## 8. Comparison
| Metric                    | Developer A | Developer B |
|---------------------------|-------------|-------------|
| Returned rows             | 15,044 | 15,044 |
| Logical reads             | 4,652 (557 + 4,095) | 4,652 (557 + 4,095) |
| Physical reads            | Enrollments avg 54.4 (0 to 266) | Enrollments avg 359.8 (157 to 665) |
| Average CPU time (ms)     | 56.2 | 93.8 |
| Average elapsed time (ms) | 186.0 | 277.6 |
| Main logical operators    | Index Scan, Aggregate, Inner Join, Sort | Index Scan, Aggregate, Inner Join, Sort |
| Main physical operators   | Index Scan (NC) x2, Stream Aggregate, Hash Match, Sort | Index Scan (NC) x2, Stream Aggregate, Hash Match, Sort |
| Estimated subtree cost    |  |  |
| Final conclusion          | Same plan, same logical I/O | Same plan, same logical I/O |

## 9. Conclusion
The two queries are equivalent: same result, same plan shape, and same logical reads (4,652). B's higher averages (277.6 vs 186.0 ms elapsed, 93.8 vs 56.2 ms CPU) coincide with B reading more pages from disk in every run (avg 359.8 vs 54.4 physical reads on Enrollments). A's two cleanest runs (0 physical reads) took 146 and 139 ms, which B never reached because its cache was never fully warm. Since the plans are identical, I attribute the gap to buffer cache state and measurement noise, not to the query text. A fair comparison would need alternating runs until both show 0 physical reads.

I prefer Developer B (EXISTS) because it states the intent directly ("students who have at least one enrollment"). It cannot produce duplicates by definition and does not depend on the optimizer pushing DISTINCT below the join.

It could flip if:
- The index on Enrollments(StudentId) is dropped. The aggregate would then need a Hash Aggregate or a Sort, and the two forms could be costed differently.
- A selective filter or TOP is added on StudentProfiles. EXISTS could then use a Nested Loops semi-join that stops at the first match, while DISTINCT must still de-duplicate.
- Most students have only one enrollment. The aggregate would remove almost nothing, and the DISTINCT form would just add work.
- Statistics become stale or skewed. The estimate is already off (10,416 estimated vs 15,044 actual, 144%), which could change the join choice or cause a memory-grant spill as data grows.