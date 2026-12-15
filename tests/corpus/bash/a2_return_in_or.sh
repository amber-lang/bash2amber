check() { [ "$1" = ok ]; }
run() {
  check "$1" || { echo "bad: $1"; return 4; }
  echo "good: $1"
}
run ok; echo "s=$?"
run no; echo "s=$?"
