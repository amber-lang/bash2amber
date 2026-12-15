#!/bin/bash
step_a() { echo "a"; }
step_b() { echo "b" >&2; return 1; }
step_c() { echo "c"; return 1; }
failures=()
for step in step_a step_b step_c; do
  "$step" || failures+=("$step")
done
echo "failed: ${failures[*]:-none}"
(( ${#failures[@]} == 0 ))
echo "exit follows"
