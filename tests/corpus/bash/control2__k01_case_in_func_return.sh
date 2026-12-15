classify() {
  case "$1" in
    [0-9]*) echo "number" ;;
    *.txt) echo "text" ;;
    "") echo "empty" ;;
    *) echo "other" ;;
  esac
}
for x in 42 notes.txt "" foo; do
  r=$(classify "$x")
  echo "[$x] -> $r"
done
