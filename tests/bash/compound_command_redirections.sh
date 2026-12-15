dir=$(mktemp -d)
x=1
if [ "$x" -eq 1 ]; then echo "in if $x"; fi > "$dir/log.txt"
for i in 1 2; do echo "n$i"; done >> "$dir/log.txt"
{ echo "g$x"; } >> "$dir/log.txt"
echo "stdout $x"
count=0
while read -r line; do
  count=$((count + 1))
done < "$dir/log.txt"
echo "$count"
cat "$dir/log.txt"
rm -rf "$dir"
