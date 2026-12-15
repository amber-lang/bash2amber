a=0
b=10
until [ "$a" -ge 5 ] || [[ $b -le 3 && -n "$a" ]]; do
  a=$((a + 1))
  b=$((b - 1))
  echo "a=$a b=$b"
done
echo "end a=$a b=$b"
