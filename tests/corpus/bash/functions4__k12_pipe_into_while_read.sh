emit() {
  printf '%s\n' one two three
}
count=0
emit | while read -r w; do
  count=$((count + 1))
  echo "saw $w"
done
echo "count=$count"
