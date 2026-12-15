#!/bin/bash
printf 'k=v\n' | { IFS== read -r k v; echo "$k->$v"; }
printf 'name: ann bob\n' | { read -r key rest; echo "[$key] [$rest]"; }
printf 'a:b:c\n' | IFS=: read -r p q r
echo "p=$p q=$q r=$r"
read -r first rest < <(printf 'one two three\n')
echo "$first | $rest"
