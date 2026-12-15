#!/bin/bash
total=100
spend() {
    total=$(( total - $1 ))
    if (( total < 0 )); then
        echo "overdraft by $(( -total ))"
        return 1
    fi
    echo "left $total"
}
spend 30 && spend 50
spend 40 || echo "failed with $?"
(( total *= 2 ))
echo "doubled=$total"
