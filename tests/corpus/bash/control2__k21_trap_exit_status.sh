trap 'echo "bye rc=$?"' EXIT
f() {
  echo "in f"
  return 7
}
f || echo "f returned $?"
false
echo "after false"
