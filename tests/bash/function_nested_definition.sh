if true; then
  greet() { echo "hi $1"; }
fi
greet bob
setup() {
  helper() { echo helper; }
}
setup
helper
function named() { echo named; }
named
