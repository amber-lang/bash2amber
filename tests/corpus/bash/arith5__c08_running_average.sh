#!/bin/bash
sum=0; n=0
for x in 10 7 3 22 9 4; do
    sum=$(( sum + x ))
    n=$(( n + 1 ))
    avg=$(( sum / n ))
    rem=$(( sum % n ))
    printf 'after %d: sum=%d avg=%d rem=%d\n' "$n" "$sum" "$avg" "$rem"
done
echo "final: $((sum/n)).$(( (sum % n) * 100 / n ))"
