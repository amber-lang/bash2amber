line="red green  blue"
read -r -a parts <<< "$line"
echo "n=${#parts[@]}"
for p in "${parts[@]}"; do echo "<$p>"; done
echo "second: ${parts[1]}"
