tmp=$(mktemp)
printf 'a b\n  padded line  \nlast\n' > "$tmp"
while read -r first second; do
  echo "[$first|$second]"
done < "$tmp"
count=0
while read -r line; do
  count=$((count + 1))
  echo "<$line>"
done < "$tmp"
echo "lines: $count"
while IFS= read -r line; do
  echo "<$line>"
done < "$tmp"
rm -f "$tmp"
