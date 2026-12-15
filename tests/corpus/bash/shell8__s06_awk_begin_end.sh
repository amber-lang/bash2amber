#!/bin/bash
data='east 10 3
west 5 2
east 7 1'
printf '%s\n' "$data" | awk '
BEGIN { total = 0; print "start" }
{ sum[$1] += $2; cnt[$1]++; total += $3 }
END {
  for (k in sum) printf "%s avg=%.2f\n", k, sum[k] / cnt[k] | "sort"
  close("sort")
  print "total=" total
}'
