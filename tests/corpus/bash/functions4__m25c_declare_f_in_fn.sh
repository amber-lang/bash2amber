cmd_add() { echo "added"; }
check() { if declare -F "cmd_$1" >/dev/null; then echo found; else echo missing; fi; }
check add
