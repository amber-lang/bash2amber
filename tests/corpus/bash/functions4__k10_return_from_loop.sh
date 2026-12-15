find_index() {
  local target=$1 i=0
  for item in apple banana cherry date; do
    if [ "$item" = "$target" ]; then
      echo "$i"
      return 0
    fi
    i=$((i + 1))
  done
  echo "none"
  return 1
}
idx=$(find_index cherry); echo "cherry->$idx"
idx=$(find_index fig); st=$?; echo "fig->$idx st=$st"
