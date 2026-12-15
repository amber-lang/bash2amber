classify() {
  case "$1" in
    [0-9]*) echo number ;;
    *.txt) echo text ;;
    pre*) echo prefixed ;;
    *mid*) echo middle ;;
    *) echo other ;;
  esac
}
only() { case $1 in *) echo "any $1" ;; esac; }
for x in 42 notes.txt prefix amidst foo; do
  r=$(classify "$x")
  echo "$x -> $r"
done
r=$(only a)
echo "[$r]"
