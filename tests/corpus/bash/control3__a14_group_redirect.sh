#!/bin/bash
{ echo one; echo two; } > out.txt
{ echo three; echo four; } >> out.txt
{ read a; read b; echo "got $a $b"; } < out.txt
cat out.txt
{ echo err1 >&2; echo out1; } 2>/dev/null
{ echo "x"; echo "y" >&2; } 2>&1 | sort
