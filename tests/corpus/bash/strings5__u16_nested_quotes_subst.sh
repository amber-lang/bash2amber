#!/bin/bash
x="inner \"q\" and \$lit"
echo "outer: $(echo "$x" | sed 's/inner/INNER/')"
y=$(printf '%s' "a'b")
echo "$y"
echo "$(echo "nested $(echo "deep $x")")"
