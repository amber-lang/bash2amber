validate() {
  for item in "$@"; do
    if [[ $item == bad* ]]; then
      echo "invalid item: $item"
      exit 4
    fi
    echo "ok: $item"
  done
}
validate good1 good2
echo "validated first set"
validate good3 bad1 good4
echo "never printed"
