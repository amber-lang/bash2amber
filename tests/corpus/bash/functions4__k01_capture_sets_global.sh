counter=0
bump() { counter=$((counter + 1)); echo "value-$counter"; }
out=$(bump)
echo "out=$out counter=$counter"
bump >/dev/null
echo "counter=$counter"
