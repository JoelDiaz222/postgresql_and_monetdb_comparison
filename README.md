# PostgreSQL and MonetDB Comparison

This repository contains the files used to compare the performance and internal execution behavior of **PostgreSQL (row-oriented)** and **MonetDB (column-oriented)** database systems.

The experiments evaluate several SQL queries across both systems, analyzing how data storage orientation, indexing, and query planning impact execution time and efficiency.

---

## 📜 File Descriptions

### Root Directory
- **`common_schema.sql`**  
  Schema definition used by both DBMSs.  
  > ⚠️ In MonetDB, the table `View` must be renamed to `"View"` (quoted) to avoid conflicts with the reserved `VIEW` keyword.

- **`queries.sql`**  
  Contains the SQL queries used for benchmarking and execution plan analysis.

### MonetDB and PostgreSQL Directories
Each directory (`monet/`, `postgres/`) includes:
- **`generate_rows.sql`** – Script for generating and inserting sample rows.  
- **`queries_get_execution_plan.sql`** – SQL file used to extract execution plans for each query.  
- **`query_N_execution_plan.txt`** – Execution plan output for Query *N*.  
- **`execution_times.txt`** – Average execution times for 100 runs per query.  
- **`bench.sh`** – Bash script that automates the execution of all benchmark queries and averages results.

### PostgreSQL (with index)
The `postgres/with_view_custid_index/` directory includes:
- **`index_creation.sql`** – SQL statement that creates an index on the `custId` attribute of the `View` table.
- Corresponding execution times and plans for each query after the index is applied.
