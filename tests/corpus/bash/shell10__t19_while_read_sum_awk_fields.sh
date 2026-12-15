#!/bin/bash
d=$(mktemp -d)
printf 'sku1 4 2.50\nsku2 1 10.00\nsku3 3 0.75\n' > "$d/order"
total=0
while read -r sku qty price; do
  line=$(awk -v q="$qty" -v p="$price" 'BEGIN { printf "%.2f", q * p }')
  echo "$sku $line"
  total=$(awk -v t="$total" -v l="$line" 'BEGIN { printf "%.2f", t + l }')
done < "$d/order"
echo "total=$total"
