grep -q nothing /dev/null
count=1
echo "after assignment: $?"
false
echo "after false: $?"
echo "after echo: $?"
f() {
  local -a items=()
  local a b=2
  items+=("$b")
  echo "${#items[@]} $b"
}
f
