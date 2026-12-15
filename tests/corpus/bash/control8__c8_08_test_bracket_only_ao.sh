#!/bin/bash
a=5; b=""
if test "$a" -gt 3 -a -z "$b"; then echo "t1"; fi
if [ "$a" -lt 3 -o -n "$b" ]; then echo "t2"; else echo "f2"; fi
if [ ! -e /nonexistent/zzz ] && [ "$a" = 5 ]; then echo "t3"; fi
if [ "$a" != 6 -a "$a" != 7 ]; then echo "t4"; fi
