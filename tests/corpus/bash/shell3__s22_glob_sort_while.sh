#!/bin/bash
mkdir -p logs && cd logs
touch b.log a.log c.txt
for f in *.log; do echo "log: $f"; done
n=0
for f in *.none; do n=$((n+1)); done
echo "n=$n pattern=$f"
printf '%s\n' *.txt | while IFS= read -r name; do echo "txt: $name"; done
cd ..
