inner_val() { echo "inner:$*"; }
wrap() { inner_val "$@" | tr ':' '='; }
res=$(wrap x "y z")
echo "res=$res"
outer() { local v; v=$(wrap "$@"); echo "outer got [$v]"; }
outer 1 2
