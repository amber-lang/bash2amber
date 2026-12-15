#!/bin/bash
expr="s/'/\"/g"
echo "it's Bob's" | sed "$expr"
line='a/b/c'
echo "$line" | sed "s|/|::|g"
pat="[0-9]\{2\}"
printf 'x12y\nz3\n' | sed -n "/$pat/p"
