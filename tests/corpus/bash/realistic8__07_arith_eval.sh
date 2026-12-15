#!/bin/bash
# Tokenizer + recursive-descent evaluator for integer arithmetic with parens
set -u
tokens=()
pos=0

tokenize() {
    local s=$1 c num
    tokens=()
    while [[ -n $s ]]; do
        c=${s:0:1}
        case $c in
            ' ') s=${s:1} ;;
            [0-9])
                num=${s%%[!0-9]*}
                tokens+=("$num")
                s=${s:${#num}}
                ;;
            '+'|'-'|'*'|'/'|'%'|'('|')') tokens+=("$c"); s=${s:1} ;;
            *) echo "bad char '$c'" >&2; return 1 ;;
        esac
    done
}

peek() { printf '%s' "${tokens[pos]:-EOF}"; }
advance() { pos=$((pos + 1)); }

parse_expr() {
    local left right op
    parse_term; left=$RESULT
    while [[ $(peek) == [+-] ]]; do
        op=$(peek); advance
        parse_term; right=$RESULT
        if [[ $op == + ]]; then left=$((left + right)); else left=$((left - right)); fi
    done
    RESULT=$left
}

parse_term() {
    local left right op
    parse_factor; left=$RESULT
    while [[ $(peek) == [*/%] ]]; do
        op=$(peek); advance
        parse_factor; right=$RESULT
        case $op in
            '*') left=$((left * right)) ;;
            '/') (( right == 0 )) && { echo "division by zero" >&2; return 1; }; left=$((left / right)) ;;
            '%') left=$((left % right)) ;;
        esac
    done
    RESULT=$left
}

parse_factor() {
    local t
    t=$(peek)
    if [[ $t == '(' ]]; then
        advance; parse_expr; advance
    elif [[ $t == '-' ]]; then
        advance; parse_factor; RESULT=$((-RESULT))
    else
        RESULT=$t; advance
    fi
}

for expr in "1 + 2 * 3" "(1 + 2) * 3" "10 / (5 - 5)" "-4 + 10 % 4" "2 * (3 + 4) * 5" "7 / 2 + x"; do
    if ! tokenize "$expr"; then
        echo "$expr => tokenize error"
        continue
    fi
    pos=0
    if parse_expr 2>/dev/null; then
        echo "$expr => $RESULT"
    else
        echo "$expr => error"
    fi
done
