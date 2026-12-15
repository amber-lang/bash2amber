inner() { echo "x=$x"; }
outer() { local x=5; inner; }
x=1
outer
echo "x=$x"
