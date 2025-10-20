#!/usr/bin/env bash
# Run an EXPLAIN (ANALYZE) query N times and print per-run Planning, Execution, Total and averages.

set -euo pipefail

PGHOST=${PGHOST:-localhost}
PGPORT=${PGPORT:-5432}
PGDB=${PGDB:-cbde}
PGUSER=${PGUSER:-$USER}

N=${1:-10}    # number of iterations (default 10). Usage: ./bench.sh 100
shift || true

if [[ $# -eq 0 ]]; then
  echo "Usage: $0 [N] <SQL statement>"
  echo "Example: $0 100 \"EXPLAIN ANALYZE (SELECT DISTINCT SERIESID FROM VIEW WHERE CUSTID = 1);\""
  exit 1
fi

SQL="$*"

printf "Running %s iterations for query:\n%s\n\n" "$N" "$SQL"

total_plan=0
total_exec=0
total_tot=0

for i in $(seq 1 $N); do
  out=$(psql -h "$PGHOST" -p "$PGPORT" -d "$PGDB" -U "$PGUSER" -c "$SQL" 2>/dev/null)
  plan=$(printf '%s\n' "$out" | grep -m1 'Planning Time:' | awk '{print $(NF-1)}') || plan=0
  exec=$(printf '%s\n' "$out" | grep -m1 'Execution Time:' | awk '{print $(NF-1)}') || exec=0
  if [[ -z "$plan" && -z "$exec" ]]; then
    tot=$(printf '%s\n' "$out" | grep -m1 'Total Time:' | awk '{print $(NF-1)}') || tot=0
    plan=0
    exec=$tot
  fi
  total=$(awk -v p="$plan" -v e="$exec" 'BEGIN{printf "%.3f", (p+e)}')
  printf "run %3d: plan=%7s ms  exec=%7s ms  total=%7s ms\n" "$i" "$plan" "$exec" "$total"
  total_plan=$(awk -v a="$total_plan" -v b="$plan" 'BEGIN{printf "%.6f", a+b}')
  total_exec=$(awk -v a="$total_exec" -v b="$exec" 'BEGIN{printf "%.6f", a+b}')
  total_tot=$(awk -v a="$total_tot" -v b="$total" 'BEGIN{printf "%.6f", a+b}')
done

avg_plan=$(awk -v s="$total_plan" -v n="$N" 'BEGIN{printf "%.3f", s/n}')
avg_exec=$(awk -v s="$total_exec" -v n="$N" 'BEGIN{printf "%.3f", s/n}')
avg_tot=$(awk -v s="$total_tot" -v n="$N" 'BEGIN{printf "%.3f", s/n}')

echo
echo "Averages over $N runs:"
printf "    avg planning time = %s ms\n" "$avg_plan"
printf "    avg execution time = %s ms\n" "$avg_exec"
printf "    avg total time = %s ms\n" "$avg_tot"
