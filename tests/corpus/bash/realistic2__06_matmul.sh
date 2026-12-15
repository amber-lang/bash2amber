#!/bin/bash
# Matrix multiplication using flat arrays
ROWS_A=0; COLS_A=0
ROWS_B=0; COLS_B=0
declare -a A B C

load_matrix() {
    local name=$1 r=0 c=0 line val
    local -n target=$name
    target=()
    while read -r line; do
        c=0
        for val in $line; do
            target[r * 100 + c]=$val
            c=$((c+1))
        done
        r=$((r+1))
        if [ $c -gt 0 ] && [ "$name" = A ]; then COLS_A=$c; fi
        if [ "$name" = B ]; then COLS_B=$c; fi
    done
    if [ "$name" = A ]; then ROWS_A=$r; else ROWS_B=$r; fi
}

multiply() {
    if [ "$COLS_A" -ne "$ROWS_B" ]; then
        echo "dimension mismatch: ${COLS_A}x${ROWS_B}" >&2
        return 1
    fi
    local i j k sum
    for ((i = 0; i < ROWS_A; i++)); do
        for ((j = 0; j < COLS_B; j++)); do
            sum=0
            for ((k = 0; k < COLS_A; k++)); do
                sum=$(( sum + A[i*100+k] * B[k*100+j] ))
            done
            C[i*100+j]=$sum
        done
    done
}

show() {
    local rows=$1 cols=$2 name=$3 i j line
    local -n m=$name
    for ((i = 0; i < rows; i++)); do
        line=""
        for ((j = 0; j < cols; j++)); do
            line+=$(printf '%4s' "${m[i*100+j]}")
        done
        echo "$line"
    done
}

load_matrix A <<'EOF_A'
1 2 3
4 5 6
EOF_A
load_matrix B <<'EOF_B'
7 8
9 10
11 12
EOF_B

echo "A is ${ROWS_A}x${COLS_A}, B is ${ROWS_B}x${COLS_B}"
multiply
show "$ROWS_A" "$COLS_B" C
trace=0
for ((i = 0; i < ROWS_A; i++)); do
    trace=$(( trace + C[i*100+i] ))
done
echo "trace(C) = $trace"

ROWS_B=5
multiply || echo "multiply failed with $?"
