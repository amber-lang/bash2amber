RESULT=()
collect() {
  RESULT=()
  local i
  for i in "$@"; do
    if [ $((i % 2)) -eq 0 ]; then RESULT+=("even:$i"); fi
  done
}
collect 1 2 3 4 5 6
echo "n=${#RESULT[@]}"
printf '%s\n' "${RESULT[@]}"
