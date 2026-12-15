#!/bin/bash
greet() {
    local name=${1:-world}
    echo "Hello, $name!"
}
count_words() {
    local -a words
    read -ra words <<< "$1"
    echo "${#words[@]}"
}
join_by() {
    local IFS="$1"
    shift
    echo "$*"
}
greet
greet Alice
echo "words: $(count_words 'the quick brown fox')"
join_by , a b c
echo "path base: $(basename /usr/local/bin/tool.sh .sh)"
s="Hello World"
echo "lower: ${s,,}"
echo "replaced: ${s/World/Bash}"
echo "length: ${#s}"
