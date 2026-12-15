if true; then echo h; fi
echo "s=$?"
if false; then echo h; fi
echo "s=$?"
while false; do :; done; echo "s=$?"
false && echo h; echo "s=$?"
x=1
if [ $x -eq 1 ]; then grep -q zz /dev/null; fi
echo "s=$?"
