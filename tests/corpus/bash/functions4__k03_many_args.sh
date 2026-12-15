show() {
  echo "count=$#"
  echo "first=$1 tenth=${10} last=${!#}"
  echo "all=$*"
}
show a b c d e f g h i j k l
show "x y" "" z
