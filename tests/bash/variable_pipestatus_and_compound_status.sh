false | cat
echo "ps=${PIPESTATUS[0]}"
if true; then echo h; fi
echo "s=$?"
while false; do :; done; echo "s=$?"
false && echo h; echo "s=$?"
x=1
if [ $x -eq 1 ]; then grep -q zz /dev/null; fi
echo "s=$?"
r=$( (echo sub) ); echo "r=$r"
