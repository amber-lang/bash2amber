printf '%s\n' 3 1 2 | while read -r n; do
  echo "got $n"
done
echo "after pipe"
printf 'a\nb\n' | { c=0; while read -r l; do c=$((c+1)); done; echo "lines=$c"; }
