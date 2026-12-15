show_const() {
  local -r limit=5
  echo "limit=$limit"
  (limit=9) 2>/dev/null
  echo "after subshell try: $?"
  local -r -a fruits=(apple pear)
  echo "fruits=${fruits[*]} n=${#fruits[@]}"
}
show_const
echo "outside limit='${limit-unset}'"
