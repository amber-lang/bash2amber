#!/bin/bash
x=5; s="hi"
if ((x > 3)) && [[ $s == h* ]] || [ -z "$s" ]; then echo a; fi
if ! ((x < 3)) && [ "$s" != "" ]; then echo b; fi
if (( x )) && [ -n "$s" ]; then echo c; fi
if [[ -n ${missing:-} ]] || (( x == 5 )); then echo d; fi
