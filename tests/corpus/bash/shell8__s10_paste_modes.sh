#!/bin/bash
printf 'a\nb\nc\nd\n' > col.txt
paste -sd, col.txt
paste - - < col.txt
paste -d'|' col.txt <(printf '1\n2\n3\n4\n')
rm -f col.txt
