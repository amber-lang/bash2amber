#!/bin/bash
printf 'abc\n-x-\nab\na-b\n' > pat.txt
pat='^a.*b$'
grep -c -- "$pat" pat.txt || true
opt='-v'
grep "$opt" -e 'a' pat.txt
grep -n -e '-x-' pat.txt
grep -q 'zzz' pat.txt; echo "rc=$?"
grep -E 'a(b|-)' pat.txt | wc -l | tr -d ' '
