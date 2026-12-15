f() {
  [ -n "$1" ] || return 3
}
f ""
echo "status=$?"
