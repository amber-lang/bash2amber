#!/bin/bash
s=a; a=3; b=""
if [[ ! -n $b && ( $s == x || $a -eq 9 ) ]]; then echo two; fi
