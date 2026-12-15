#!/bin/bash
printf '1\n2\n3\n' | sed '1!G;h;$!d'
printf 'a\nb\nc\n' | sed '$d'
printf 'x y z\n' | cut -d' ' -f2-
