FOUND=()
scan() {
  FOUND=()
  local f
  for f in "$@"; do
    case $f in
      *.txt) FOUND+=("$f") ;;
    esac
  done
  return ${#FOUND[@]}
}
scan a.txt b.md c.txt d
echo "rc=$? found=${FOUND[*]}"
scan
echo "rc=$? found=${#FOUND[@]}"
