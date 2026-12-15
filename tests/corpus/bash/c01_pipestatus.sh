false | cat
echo "ps=${PIPESTATUS[0]}"
f() { return 4; }
f | cat
echo "ps=${PIPESTATUS[*]}"
