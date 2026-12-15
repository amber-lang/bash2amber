#!/bin/bash
CSV=$(mktemp)
printf '%s\n' "name,dept,salary" "alice,eng,120" "bob,ops,90" "carol,eng,130" "dave,sales,70" > "$CSV"
total=0
rows=0
header=1
while IFS=, read -r name dept salary; do
    if [[ $header -eq 1 ]]; then header=0; continue; fi
    rows=$((rows + 1))
    total=$((total + salary))
    echo "${name^} works in ${dept^^}"
done < "$CSV"
echo "rows=$rows total=$total"
avg=$(( total / rows ))
echo "average=$avg"
echo "by dept:"
tail -n +2 "$CSV" | cut -d, -f2 | sort | uniq -c | while read -r cnt d; do
    echo "  $d: $cnt"
done
awk -F, 'NR>1 && $3>100 {print $1}' "$CSV"
rm -f "$CSV"
