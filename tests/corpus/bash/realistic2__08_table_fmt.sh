#!/bin/bash
# Table formatter using printf widths
declare -a HEADERS=(Name Qty Price Total)
declare -a ROWS=()
WIDTHS=()

add_row() {
    ROWS+=("$1|$2|$3")
}

calc_widths() {
    local i w
    for i in "${!HEADERS[@]}"; do
        WIDTHS[$i]=${#HEADERS[$i]}
    done
    local row cells idx
    for row in "${ROWS[@]}"; do
        IFS='|' read -r -a cells <<< "$row"
        cells+=("$(( cells[1] * cells[2] ))")
        for idx in "${!cells[@]}"; do
            w=${#cells[$idx]}
            if (( w > WIDTHS[idx] )); then
                WIDTHS[$idx]=$w
            fi
        done
    done
}

print_line() {
    local i
    for i in "${!WIDTHS[@]}"; do
        printf '+'
        printf '%*s' $((WIDTHS[i] + 2)) '' | tr ' ' '-'
    done
    printf '+\n'
}

print_row() {
    local i=0 cell
    for cell in "$@"; do
        if [ $i -eq 0 ]; then
            printf '| %-*s ' "${WIDTHS[i]}" "$cell"
        else
            printf '| %*s ' "${WIDTHS[i]}" "$cell"
        fi
        i=$((i+1))
    done
    printf '|\n'
}

add_row apple 3 12
add_row melon 1 250
add_row kiwi 12 7
add_row "dragon fruit" 2 1999

calc_widths
print_line
print_row "${HEADERS[@]}"
print_line
for row in "${ROWS[@]}"; do
    IFS='|' read -r name qty price <<< "$row"
    print_row "$name" "$qty" "$price" "$(( qty * price ))"
done
print_line

printf '%05.1f|%-5s|%+d\n' 3.14159 ab 42
printf '[%*d]\n' 6 -17
printf '[%-8.3s]\n' abcdef
