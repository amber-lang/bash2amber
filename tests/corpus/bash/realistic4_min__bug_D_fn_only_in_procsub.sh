f() { echo hi; }
mapfile -t l < <(f)
echo "n=${#l[@]}"
