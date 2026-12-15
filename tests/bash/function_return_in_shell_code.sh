readonly OK=0 E_BAD=10
readonly MAX=3
f() { if [ "$1" -gt $MAX ]; then return $E_BAD; fi; return $OK; }
f 5; echo "s=$?"
f 1; echo "s=$?"
check() { [ "$1" = ok ]; }
run() {
  check "$1" || { echo "bad: $1"; return 4; }
  echo "good: $1"
}
run ok; echo "s=$?"
run no; echo "s=$?"
