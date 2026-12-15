#!/bin/bash
i=5
echo "$((i++)) $((i++)) $i"
echo "$((++i)) $((--i)) $i"
x=$((i += 10)); echo "x=$x i=$i"
