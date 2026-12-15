cmd_add() { echo $(( $1 + $2 )); }
if declare -F cmd_add >/dev/null; then echo found; else echo missing; fi
