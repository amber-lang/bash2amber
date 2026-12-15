#!/bin/bash
tail_of() { local -a a=("$@"); echo "${a[@]:2}"; }
data=(p q r s t)
tail_of "${data[@]}"
tail_of "${data[@]:3}"
echo "${data[@]: -2}"
