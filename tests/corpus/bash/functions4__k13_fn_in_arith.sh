square() { echo $(( $1 * $1 )); }
offset() { echo 10; }
total=$(( $(square 4) + $(offset) * 2 ))
echo "total=$total"
echo $(( $(square 3) - $(square 2) ))
