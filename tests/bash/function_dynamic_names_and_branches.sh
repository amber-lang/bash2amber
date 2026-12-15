greet_en() { echo "hello"; }
greet_fr() { echo "bonjour"; }
for lang in en fr; do
  "greet_$lang"
done
run() { for t in "$@"; do $t; done; }
run greet_en
if [ 1 = 1 ]; then
  helper() { echo "fast"; }
else
  helper() { echo "slow"; }
fi
helper
split_on() {
  local IFS="$1"
  read -ra parts <<< "$2"
  echo "${#parts[@]}"
}
split_on ":" "a:b:c"
gen() { echo one; echo two; }
mapfile -t got < <(gen)
echo "got ${#got[@]}"
