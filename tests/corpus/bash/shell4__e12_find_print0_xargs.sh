#!/bin/bash
mkdir -p tree/a tree/b
touch "tree/a/one file.txt" "tree/b/two.txt" tree/a/three.log
find tree -name '*.txt' -print0 | sort -z | xargs -0 -n1 printf '[%s]\n'
find tree -type f -print0 | xargs -0 -I{} basename {} | sort
