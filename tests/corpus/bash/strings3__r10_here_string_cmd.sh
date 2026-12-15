#!/bin/bash
words=$(printf 'b\na\nc\n')
sort <<< "$words"
wc -l <<< "$words"
tr 'a-z' 'A-Z' <<< "hello there"
