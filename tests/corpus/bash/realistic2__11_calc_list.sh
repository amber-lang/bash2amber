#!/bin/bash
# Calculator that parses expressions from a list
RESULTS=()
ERRORS=0
LAST=0

tokenize() {
    local expr="$1" tok
    TOKENS=()
    while [[ -n "$expr" ]]; do
        expr="${expr#"${expr%%[! ]*}"}"
        [[ -z "$expr" ]] && break
        if [[ "$expr" =~ ^([0-9]+) ]]; then
            TOKENS+=("${BASH_REMATCH[1]}")
        elif [[ "$expr" =~ ^([-+*/()]) ]]; then
            TOKENS+=("${BASH_REMATCH[1]}")
        else
            echo "bad char: ${expr:0:1}" >&2
            return 1
        fi
        expr="${expr:${#BASH_REMATCH[1]}}"
    done
    return 0
}

eval_rpn_like() {
    local -a stack=()
    local t a b
    for t in "$@"; do
        case $t in
            [0-9]*) stack+=("$t") ;;
            [-+*/])
                b=${stack[-1]}; unset 'stack[-1]'
                a=${stack[-1]}; unset 'stack[-1]'
                case $t in
                    +) stack+=($((a + b))) ;;
                    -) stack+=($((a - b))) ;;
                    '*') stack+=($((a * b))) ;;
                    /) if [ "$b" -eq 0 ]; then echo "div by zero" >&2; return 2; fi
                       stack+=($((a / b))) ;;
                esac
                ;;
        esac
    done
    LAST=${stack[0]}
}

to_rpn() {
    local -a out=() ops=()
    local t
    for t in "${TOKENS[@]}"; do
        case $t in
            [0-9]*) out+=("$t") ;;
            '(') ops+=("$t") ;;
            ')')
                while [ ${#ops[@]} -gt 0 ] && [ "${ops[-1]}" != "(" ]; do
                    out+=("${ops[-1]}"); unset 'ops[-1]'
                done
                unset 'ops[-1]' ;;
            *)
                while [ ${#ops[@]} -gt 0 ] && [ "${ops[-1]}" != "(" ]; do
                    out+=("${ops[-1]}"); unset 'ops[-1]'
                done
                ops+=("$t") ;;
        esac
    done
    while [ ${#ops[@]} -gt 0 ]; do
        out+=("${ops[-1]}"); unset 'ops[-1]'
    done
    RPN=("${out[@]}")
}

evaluate() {
    local expr="$1"
    if ! tokenize "$expr"; then
        return 1
    fi
    to_rpn
    eval_rpn_like "${RPN[@]}" || return $?
    echo "$LAST"
}

EXPRS=(
    "1 + 2 * 3"
    "(1 + 2) * 3"
    "10 / (4 - 4)"
    "7 - 2 - 1"
    "2 * (3 + 4) * 5"
    "8 / 2 / 2"
    "3 # 4"
)

for e in "${EXPRS[@]}"; do
    if out=$(evaluate "$e" 2>&1); then
        RESULTS+=("$e = $out")
    else
        ERRORS=$((ERRORS + 1))
        RESULTS+=("$e : error $?")
    fi
done

printf '%s\n' "${RESULTS[@]}"
echo "errors: $ERRORS"
exit $ERRORS
