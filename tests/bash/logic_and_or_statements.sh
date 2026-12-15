x=5
[ $x -gt 3 ] && echo "gt3"
[ $x -lt 3 ] || echo "not lt3"
[[ -n "$x" && $x -eq 5 ]] && echo "five"
if [ -d /tmp ] && [ $x -eq 5 ]; then echo "both"; fi
v=""
[ -z "$v" ] && v="filled"
echo "$v"
