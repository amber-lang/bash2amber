#!/bin/bash
# Quiz runner over a fixed list of questions and answers, simulated answers from a heredoc
questions=(
    "Capital of France?|paris"
    "2 + 2?|4"
    "Color of grass?|green"
    "Largest planet?|jupiter"
)
responses=$(cat <<'ANS'
Paris
5
  GREEN  
Jupiter
ANS
)

score=0
total=${#questions[@]}
idx=0
while IFS= read -r reply; do
    (( idx >= total )) && break
    IFS='|' read -r prompt answer <<< "${questions[idx]}"
    reply=${reply//[[:space:]]/}
    reply=${reply,,}
    if [[ $reply == "$answer" ]]; then
        (( score++ ))
        result=correct
    else
        result="wrong (expected $answer)"
    fi
    printf 'Q%d %-22s -> %s\n' $((idx + 1)) "$prompt" "$result"
    idx=$((idx + 1))
done <<< "$responses"

echo "score: $score/$total"
pct=$(( 100 * score / total ))
case $pct in
    100) echo "perfect" ;;
    [5-9]?) echo "passed" ;;
    *) echo "failed at ${pct}%" ;;
esac
[[ $score -eq $total ]]
echo "exit check: $?"
