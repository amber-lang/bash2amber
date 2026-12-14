greet() {
  echo "Hi $1"
}
greet Bob
add() { echo $(( $1 + $2 )); }
r=$(add 2 3)
echo "r=$r"
