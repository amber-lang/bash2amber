words() {
  echo "alpha beta gamma delta"
}
read -ra parts <<< "$(words)"
echo "count=${#parts[@]}"
for p in "${parts[@]}"; do echo "[$p]"; done
