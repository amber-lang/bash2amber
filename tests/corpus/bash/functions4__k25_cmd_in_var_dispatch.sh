cmd_add() { echo $(( $1 + $2 )); }
cmd_mul() { echo $(( $1 * $2 )); }
dispatch() {
  local op=$1; shift
  if declare -F "cmd_$op" >/dev/null; then
    "cmd_$op" "$@"
  else
    echo "unknown op: $op" >&2
    return 2
  fi
}
dispatch add 2 3
dispatch mul 4 5
dispatch pow 2 3
echo "rc=$?"
