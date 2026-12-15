#!/bin/bash
steps() {
    local n=$1 s=0
    while (( n != 1 )); do
        if (( n % 2 )); then
            n=$(( 3 * n + 1 ))
        else
            n=$(( n / 2 ))
        fi
        s=$(( s + 1 ))
    done
    echo $s
}
best=0; bestn=0
for n in 1 6 7 27 97; do
    s=$(steps $n)
    echo "$n: $s"
    if [ "$s" -gt "$best" ]; then best=$s; bestn=$n; fi
done
echo "best $bestn with $best steps"
