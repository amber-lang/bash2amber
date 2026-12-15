list_files() {
  echo "red green"
  echo "blue"
}
for color in $(list_files); do
  echo "color:$color"
done
for word in $(list_files | tr ' ' '\n' | sort -r); do
  printf '<%s>' "$word"
done
echo
