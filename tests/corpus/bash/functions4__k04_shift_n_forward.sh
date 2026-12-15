skip_and_join() {
  shift 3
  local IFS=,
  echo "rest=$*"
  echo "left=$#"
}
skip_and_join one two three four five
skip_and_join 1 2
echo "status=$?"
