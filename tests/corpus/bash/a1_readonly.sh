readonly OK=0 E_BAD=10
readonly MAX=3
f() { if [ "$1" -gt $MAX ]; then return $E_BAD; fi; return $OK; }
f 5; echo "s=$?"
f 1; echo "s=$?"
echo "$MAX $E_BAD"
