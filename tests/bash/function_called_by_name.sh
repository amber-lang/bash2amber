f() { echo hi; }
g() { "$@"; }
g f
h() { local fn=f; "$fn"; }
h
type -t f
work=abc
trap 'echo "bye $work"' EXIT
for x in apple banana; do
  case $x in
    apple) echo "A"; ;&
    banana) echo "B";;
  esac
done
