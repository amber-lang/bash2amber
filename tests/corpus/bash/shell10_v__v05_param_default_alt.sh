#!/bin/bash
unset a; b=""; c=val
echo "[${a:+alt}] [${b:+alt}] [${c:+alt}] [${a:-d}]"
echo "[${c:=newc}] [$c]"
[[ -v a ]] && echo set || echo unset
[[ -v c ]] && echo csetr
