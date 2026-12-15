#!/bin/bash
name="world"
echo "outer $(echo "inner $name") done"
echo "$(printf '%s' "a b") c"
x="$(echo 'single "dq" inside')"
echo "$x"
