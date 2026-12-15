#!/bin/bash
# Run a fixed job list respecting dependencies, sequentially, with a status table
declare -A deps=(
  [fetch]=""
  [compile]="fetch"
  [lint]="fetch"
  [test]="compile"
  [package]="test lint"
)
order=(fetch compile lint test package)
declare -A status

run_job() {
  local job=$1 d
  for d in ${deps[$job]}; do
    if [[ ${status[$d]} != done ]]; then
      echo "  $job blocked by $d"
      status[$job]=blocked
      return 1
    fi
  done
  if [[ $job == lint ]]; then
    echo "  lint: warnings=2"
  fi
  if [[ $job == test ]]; then
    echo "  test: 3 passed"
  fi
  status[$job]=done
  return 0
}

round=0
pending=${#order[@]}
while (( pending > 0 && round < 10 )); do
  round=$((round + 1))
  pending=0
  for job in "${order[@]}"; do
    [[ ${status[$job]:-} == done ]] && continue
    pending=$((pending + 1))
    echo "round $round: $job"
    run_job "$job"
  done
done

echo "rounds=$round"
for job in "${order[@]}"; do
  printf '%-8s %s\n' "$job" "${status[$job]:-none}"
done
