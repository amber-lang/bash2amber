#!/bin/bash
W=6
H=5
gen=0

cell_get() {
    local -n _g=$1
    local x=$2 y=$3
    (( x < 0 || y < 0 || x >= W || y >= H )) && { echo 0; return; }
    echo "${_g[y * W + x]}"
}

step() {
    local -n src=$1 dst=$2
    local x y n dx dy alive
    for (( y = 0; y < H; y++ )); do
        for (( x = 0; x < W; x++ )); do
            n=0
            for dy in -1 0 1; do
                for dx in -1 0 1; do
                    (( dx == 0 && dy == 0 )) && continue
                    alive=$(cell_get "$1" $(( x + dx )) $(( y + dy )))
                    (( n += alive ))
                done
            done
            cur=${src[y * W + x]}
            if (( cur && (n == 2 || n == 3) )) || (( !cur && n == 3 )); then
                dst[y * W + x]=1
            else
                dst[y * W + x]=0
            fi
        done
    done
}

show() {
    local -n _s=$1
    local x y row
    for (( y = 0; y < H; y++ )); do
        row=""
        for (( x = 0; x < W; x++ )); do
            if (( _s[y * W + x] )); then row+="#"; else row+="."; fi
        done
        printf '%s\n' "$row"
    done
}

grid_a=(0 0 0 0 0 0
        0 0 1 0 0 0
        0 0 0 1 0 0
        0 1 1 1 0 0
        0 0 0 0 0 0)
grid_b=()
for (( i = 0; i < W * H; i++ )); do grid_b[i]=0; done

echo "gen 0"
show grid_a
for g in 1 2; do
    if (( g % 2 )); then
        step grid_a grid_b
        echo "gen $g"; show grid_b
    else
        step grid_b grid_a
        echo "gen $g"; show grid_a
    fi
done
alive=0
for v in "${grid_a[@]}"; do (( alive += v )); done
echo "alive after 2 gens: $alive"
