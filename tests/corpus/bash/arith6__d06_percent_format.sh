#!/bin/bash
hits=37
total=120
pct100=$(( hits * 10000 / total ))
printf 'hits: %d of %d\n' "$hits" "$total"
printf 'pct: %d.%02d%%\n' $(( pct100 / 100 )) $(( pct100 % 100 ))
printf 'rounded: %d%%\n' $(( (hits * 100 + total / 2) / total ))
bar=$(( hits * 20 / total ))
printf '[%-20s]\n' "$(printf '#%.0s' $(seq 1 $bar))"
