i=10
while (( i > 0 )); do
  (( i -= 3 ))
  if (( i < 4 && i != 0 )); then
    echo "small i=$i"
  else
    echo "i=$i"
  fi
done
echo "exit loop at $i"
