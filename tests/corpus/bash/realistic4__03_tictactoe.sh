#!/bin/bash
# Referee for a fixed tic-tac-toe move list
board=(. . . . . . . . .)
winner=""

render() {
    local r c line
    for r in 0 1 2; do
        line=""
        for c in 0 1 2; do
            line+=" ${board[r*3+c]}"
        done
        echo "$line"
    done
}

check_win() {
    local p=$1 i
    local -a lines=(0,1,2 3,4,5 6,7,8 0,3,6 1,4,7 2,5,8 0,4,8 2,4,6)
    for ln in "${lines[@]}"; do
        IFS=, read -r a b c <<< "$ln"
        if [[ ${board[a]} == "$p" && ${board[b]} == "$p" && ${board[c]} == "$p" ]]; then
            winner=$p
            return 0
        fi
    done
    return 1
}

moves="X:0 O:4 X:2 O:6 X:1 O:3 X:5 O:8 X:7"
turn=0
for m in $moves; do
    player=${m%%:*}
    pos=${m##*:}
    if [[ -n $winner ]]; then
        echo "game already over, ignoring $m"
        continue
    fi
    if [ "${board[pos]}" != "." ]; then
        echo "illegal move $m: cell taken"
        continue
    fi
    board[pos]=$player
    turn=$((turn + 1))
    if check_win "$player"; then
        echo "after move $turn: $player wins"
    fi
done
render
echo "winner='${winner:-none}' moves=$turn"
[ -n "$winner" ] && exit 0
exit 1
