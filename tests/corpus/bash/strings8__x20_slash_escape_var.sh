#!/bin/bash
p="/a/b/c"
q=${p//\//_}
echo "$q"
r=${p////::}
echo "$r"
echo "${p//\//\\}"
