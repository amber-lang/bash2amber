n=0
total=0
while true; do
  n=$((n + 1))
  if (( n % 2 == 0 )); then
    continue
  fi
  total=$((total + n))
  [ "$total" -gt 20 ] && break
  echo "n=$n total=$total"
done
echo "stopped n=$n total=$total"
