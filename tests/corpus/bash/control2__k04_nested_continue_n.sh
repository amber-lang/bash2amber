outer=0
for i in 1 2 3 4; do
  for j in 1 2 3; do
    if (( j == i )); then
      continue 2
    fi
    echo "i=$i j=$j"
  done
  outer=$((outer + 1))
  echo "finished row $i"
done
echo "outer=$outer"
