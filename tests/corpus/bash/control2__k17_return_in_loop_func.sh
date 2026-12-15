find_first() {
  local want=$1
  shift
  local i=0
  for v in "$@"; do
    i=$((i + 1))
    case $v in
      $want) echo "$i"; return 0 ;;
    esac
  done
  return 1
}
pos=$(find_first c a b c d) && echo "pos=$pos"
if find_first z a b; then
  echo "found"
else
  echo "rc=$? not found"
fi
found=$(find_first b x y b) || true
echo "found=$found"
