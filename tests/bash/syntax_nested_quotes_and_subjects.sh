echo "$(echo "a;b")"
echo "a=$(echo xyz | sed "s|x|Q|")"
n=4
case $((n + 1)) in
  5) echo five ;;
esac
case $(echo a b) in
  "a b") echo spaced ;;
esac
IFS=: read -r first second <<< "x:y"
second="new $second"
echo "[$second]"
mapfile -t lines <<< "a
b"
lines+=("c")
echo "${lines[*]}"
b=(0 0)
for x in 1 2; do b[x-1]+=5; done
echo "${b[*]}"
escape_html() { local s=$1; s=${s//&/and}; s=${s//</[}; s=${s// /_}; echo "$s"; }
escape_html "a & <b> c"
