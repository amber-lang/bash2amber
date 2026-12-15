#!/bin/bash
# Shortest path through a text maze using BFS over a flat queue array
maze=(
"S.#....."
".##.###."
"....#..."
"##.##.#."
"...#..#E"
)
rows=${#maze[@]}
cols=${#maze[0]}

cell() { echo "${maze[$1]:$2:1}"; }

find_char() {
    local ch=$1 r c
    for (( r = 0; r < rows; r++ )); do
        for (( c = 0; c < cols; c++ )); do
            if [[ $(cell "$r" "$c") == "$ch" ]]; then
                echo "$r $c"
                return 0
            fi
        done
    done
    return 1
}

read -r sr sc < <(find_char S)
read -r er ec < <(find_char E)

declare -A dist
declare -a queue=("$sr,$sc")
dist["$sr,$sc"]=0
head=0
dirs=("-1 0" "1 0" "0 -1" "0 1")

while (( head < ${#queue[@]} )); do
    cur=${queue[head]}; (( head++ ))
    r=${cur%,*}; c=${cur#*,}
    if (( r == er && c == ec )); then
        break
    fi
    for d in "${dirs[@]}"; do
        read -r dr dc <<< "$d"
        nr=$(( r + dr )); nc=$(( c + dc ))
        (( nr < 0 || nr >= rows || nc < 0 || nc >= cols )) && continue
        [[ $(cell "$nr" "$nc") == "#" ]] && continue
        key="$nr,$nc"
        [[ -n ${dist[$key]:-} ]] && continue
        dist[$key]=$(( dist[$cur] + 1 ))
        queue+=("$key")
    done
done

if [[ -n ${dist["$er,$ec"]:-} ]]; then
    echo "shortest path: ${dist["$er,$ec"]} steps"
else
    echo "no path"
fi
echo "visited: ${#dist[@]} cells"
