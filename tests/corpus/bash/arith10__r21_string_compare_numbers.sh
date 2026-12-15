#!/bin/bash
if [[ 10 < 9 ]]; then echo "lex10<9"; else echo "lex10>=9"; fi
if (( 10 < 9 )); then echo "num10<9"; else echo "num10>=9"; fi
a=10; b=9
[[ $a -gt $b ]] && echo "numeric gt"
[[ $a > $b ]] && echo "string gt" || echo "string not gt"
