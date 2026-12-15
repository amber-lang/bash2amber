#!/bin/bash
READ=4; WRITE=2; EXEC=1
perm=0
perm=$(( perm | READ | EXEC ))
echo "perm=$perm"
if (( perm & WRITE )); then echo "writable"; else echo "read-only"; fi
perm=$(( perm ^ EXEC ))
echo "toggled=$perm"
perm=$(( perm & ~READ ))
echo "cleared=$perm"
printf 'bin=%s\n' "$(echo "obase=2; $perm" | bc 2>/dev/null || echo n/a)"
for bit in 0 1 2 3; do
  echo -n $(( (13 >> bit) & 1 ))
done
echo
