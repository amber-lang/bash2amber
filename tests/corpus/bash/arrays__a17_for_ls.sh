d=$(mktemp -d)
cd "$d"
touch b.txt a.txt c.log
for f in $(ls *.txt); do echo "file: $f"; done
for f in *.log; do echo "log: $f"; done
n=0
for f in $(ls); do n=$((n+1)); done
echo "n=$n"
cd /
rm -rf "$d"
