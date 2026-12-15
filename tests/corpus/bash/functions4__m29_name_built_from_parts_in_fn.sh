cmd_add() { echo "added"; }
run_op() { "cmd_$1"; }
run_op add
