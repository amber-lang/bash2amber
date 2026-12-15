items=("a b" c "d e f")
for x in "${items[*]}"; do echo "star: <$x>"; done
for x in ${items[@]}; do echo "unq: <$x>"; done
echo "joined: ${items[*]}"
echo "count: $(echo ${#items[*]})"
