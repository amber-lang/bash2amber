#!/bin/bash
check_line() {
    [[ $1 == ok* ]]
}
printf '%s\n' ok1 bad ok2 | while IFS= read -r line; do
    if check_line "$line"; then
        echo "pass $line"
    else
        echo "fail $line"
    fi
done
echo "end"
