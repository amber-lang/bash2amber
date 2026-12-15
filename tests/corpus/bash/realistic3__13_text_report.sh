#!/bin/bash
# fixed-width table report with printf, here-doc, and arithmetic summary
records=(
"alice:engineering:120000:3"
"bob:marketing:85000:1"
"carol:engineering:134500:5"
"dan:sales:70250:2"
)
print_row() { printf '| %-8s | %-12s | %10s | %3s |\n' "$@"; }
line=$(printf '%.0s-' {1..43})
echo "$line"
print_row NAME DEPT SALARY YRS
echo "$line"
sum=0; max=0; maxname=
for rec in "${records[@]}"; do
    IFS=: read -r name dept sal yrs <<< "$rec"
    print_row "$name" "$dept" "$sal" "$yrs"
    sum=$((sum + sal))
    if (( sal > max )); then max=$sal; maxname=$name; fi
done
echo "$line"
cat <<SUMMARY
count:   ${#records[@]}
total:   $sum
average: $((sum / ${#records[@]}))
top:     $maxname ($max)
SUMMARY
