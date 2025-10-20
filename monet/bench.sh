#!/usr/bin/env bash
# Usage: ./bench.sh [N] "<SQL statement>"
# Example: ./bench.sh 50 "SELECT * FROM users;"

set -euo pipefail

MDBHOST=${MDBHOST:-localhost}
MDBPORT=${MDBPORT:-50000}
MDBDB=${MDBDB:-cbde}

N=${1:-10}
shift || true

if [[ $# -eq 0 ]]; then
  echo "Usage: $0 [N] <SQL statement>"
  echo "Example: $0 100 \"SELECT COUNT(*) FROM \\\"View\\\" WHERE CUSTID = 1;\""
  exit 1
fi

SQL="$*"

printf "Running %s times...\n" "$N"

total_clk=0
have_count=0

extract_label() {
  local label="$1" data
  data="$(printf '%s' "$2" | grep -oE "${label}[: ]*[0-9]+(\.[0-9]+)?[[:space:]]*ms" || true)"
  if [[ -n "$data" ]]; then
    printf '%s' "$data" | sed -E "s/.*${label}[: ]*([0-9]+(\\.[0-9]+)?).*/\\1/"
  else
    printf ''
  fi
}

for i in $(seq 1 "$N"); do
  out="$(mclient -h "$MDBHOST" -p "$MDBPORT" -d "$MDBDB" -t performance -s "$SQL" 2>&1 || true)"

  clk=$(extract_label 'clk' "$out")

  if [[ -z "$clk" ]]; then
    clk=$(printf '%s' "$out" | grep -oE 'clock[: ]*[0-9]+(\.[0-9]+)?[[:space:]]*ms' || true)
    if [[ -n "$clk" ]]; then
      clk=$(printf '%s' "$clk" | sed -E 's/.*[: ]*([0-9]+(\.[0-9]+)?).*/\1/')
    fi
  fi

  if [[ -n "$clk" ]]; then
    clk_val="$clk"
    printf "Run #%d: clk = %.3f ms\n" "$i" "$clk_val"
    total_clk=$(awk -v a="$total_clk" -v b="$clk_val" 'BEGIN{printf "%.6f", a+b}')
    have_count=$((have_count + 1))
  fi
done

avg_clk=$(awk -v s="$total_clk" -v n="$have_count" 'BEGIN{printf "%.3f", s/n}')
printf "Average clk: %s ms (from %d runs)\n" "$avg_clk" "$have_count"
