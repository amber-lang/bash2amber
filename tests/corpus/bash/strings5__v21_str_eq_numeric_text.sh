#!/bin/bash
a="10"; b="9"
[[ $a > $b ]] && echo strgt || echo strle
[ "$a" -gt "$b" ] && echo numgt
[[ "1e3" == 1000 ]] || echo notsame
[[ -z "" && -n "x" ]] && echo zn
