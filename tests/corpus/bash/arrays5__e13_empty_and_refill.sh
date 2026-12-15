#!/bin/bash
q=(a b c)
echo "before: ${#q[@]}"
q=()
echo "emptied: ${#q[@]} [${q[*]}]"
q+=(x)
q+=(y z)
echo "refilled: ${#q[@]} ${q[*]}"
