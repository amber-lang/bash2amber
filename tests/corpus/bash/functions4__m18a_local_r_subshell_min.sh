f() {
  local -r x=5
  (x=9) 2>/dev/null
  echo "rc=$?"
}
f
