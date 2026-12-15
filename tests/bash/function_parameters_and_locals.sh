f() { set -- x y; echo "$1 $#"; }
f a
g() { echo $(( 10#09 + 1 )); }
v=$(g)
echo "v=$v"
book=G
h() {
  local book=L other=$book
  echo "other=$other book=$book"
}
h
declare -u up
up=abc
echo "$up"
k(){ echo compact; }
k
echo out |& cat
