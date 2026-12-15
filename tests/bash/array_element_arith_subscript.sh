m=(1 2 3 4 5 6)
rows=2 cols=3
t=()
for ((r = 0; r < rows; r++)); do
  for ((c = 0; c < cols; c++)); do
    t[c * rows + r]=${m[r * cols + c]}
  done
done
echo "${t[*]}"
