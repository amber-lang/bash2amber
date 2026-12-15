apply_each() {
  local fn=$1; shift
  for item in "$@"; do
    "$fn" "$item"
  done
}
double() { echo $(( $1 * 2 )); }
shout() { echo "${1^^}!"; }
apply_each double 1 2 3
apply_each shout hello world
