#!/bin/bash
s='it'"'"'s $a "b" `c`'
q=$(printf '%q' "$s")
echo "$q"
eval "back=$q"
echo "$back"
