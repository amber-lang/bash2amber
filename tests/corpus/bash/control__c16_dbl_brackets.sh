#!/bin/bash
a="hello"
if [[ $a == h* ]]; then echo "glob prefix"; fi
if [[ $a == "hel"lo ]]; then echo "quoted part"; fi
if [[ $a != world ]]; then echo "not world"; fi
if [[ "abc" < "abd" ]]; then echo "lt"; fi
if [[ -z "" && -n "x" ]]; then echo "zn"; fi
pat="h*o"
if [[ $a == $pat ]]; then echo "var glob"; fi
if [[ $a == "$pat" ]]; then echo "bad quoted"; else echo "quoted literal"; fi
