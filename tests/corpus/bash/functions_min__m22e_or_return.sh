f() {
  false || return 3
}
f
echo "status=$?"
