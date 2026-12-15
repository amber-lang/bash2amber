#!/bin/bash
arr=("a b" 'c$d' "e'f")
printf '%q\n' "${arr[@]}"
