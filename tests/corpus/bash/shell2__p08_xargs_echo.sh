#!/bin/bash
printf '%s\n' one two three | xargs echo items:
printf 'a b c' | xargs -n1 echo "[" "]"
