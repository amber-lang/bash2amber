#!/bin/bash
cat > table.txt <<'EOT'
id name score
1 ann 90
2 ben 75
3 cy 62
EOT
n=0
while read -r id name score; do
  n=$((n+1))
  [ "$n" -eq 1 ] && { echo "header: $id/$name/$score"; continue; }
  if (( score >= 70 )); then
    echo "$id $name pass"
  else
    echo "$id $name fail"
  fi
done < table.txt
echo "rows=$n"
