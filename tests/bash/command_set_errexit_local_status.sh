set -e
f() { local x=$(false); echo "x=[$x]"; }
f
check() { [ "$1" -gt 2 ]; echo "check $1 passed"; }
if check 1; then echo yes; fi
check 0
echo unreached
