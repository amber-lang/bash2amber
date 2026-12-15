#!/bin/bash
# tokenizer state machine for a tiny expression language
input='foo = 12 + bar*3 ;  "str lit" x'
state=start
tokens=()
buf=""
flush() {
    if [[ -n $buf ]]; then
        tokens+=("$1:$buf")
        buf=""
    fi
}
i=0
len=${#input}
while (( i < len )); do
    c=${input:i:1}
    case $state in
        start)
            case $c in
                [[:space:]]) ;;
                [A-Za-z_]) buf=$c; state=ident ;;
                [0-9]) buf=$c; state=number ;;
                '"') state=string ;;
                *) tokens+=("op:$c") ;;
            esac ;;
        ident)
            if [[ $c == [A-Za-z0-9_] ]]; then buf+=$c
            else flush ident; state=start; continue; fi ;;
        number)
            if [[ $c =~ [0-9] ]]; then buf+=$c
            else flush num; state=start; continue; fi ;;
        string)
            if [[ $c == '"' ]]; then
                tokens+=("str:[$buf]"); buf=""; state=start
            else buf+=$c; fi ;;
    esac
    (( i++ ))
done
flush ident
[[ $state == ident ]] && flush ident
printf '%s\n' "${tokens[@]}"
echo "total=${#tokens[@]} final_state=$state"
