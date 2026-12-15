#!/bin/bash
state=0
transitions=(1 2 0 3 1 2 2 0)
step() {
    local in=$1
    case $state in
        0) (( in > 1 )) && state=1 || state=0 ;;
        1) state=$(( (state + in) % 4 )) ;;
        2) state=$(( in * 2 )) ;;
        *) state=0 ;;
    esac
}
for t in "${transitions[@]}"; do
    step "$t"
    echo "in=$t state=$state"
done
echo "final=$state"
