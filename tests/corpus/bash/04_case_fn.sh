kind() {
  case "$1" in
    *.txt) echo text ;;
    [0-9]*) echo num ;;
    *) echo other ;;
  esac
}
r=$(kind a.txt)
echo "got $r"
echo "got $(kind 5x)"
