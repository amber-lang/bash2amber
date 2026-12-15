#!/bin/bash
items=(alpha beta gamma delta epsilon zeta)
head=("${items[@]:0:3}")
tail=("${items[@]: -2}")
echo "head: ${head[*]}"
echo "tail: ${tail[*]}"
echo "count: ${#head[@]} ${#tail[@]}"
