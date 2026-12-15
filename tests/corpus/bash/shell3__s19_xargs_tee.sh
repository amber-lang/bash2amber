#!/bin/bash
printf '%s\n' a b c d | xargs -n 2 echo pair:
printf '1 2 3\n' | xargs -I{} echo "item={}"
echo hello | tee copy1.txt copy2.txt >/dev/null
cat copy1.txt copy2.txt
echo more | tee -a copy1.txt | wc -l
