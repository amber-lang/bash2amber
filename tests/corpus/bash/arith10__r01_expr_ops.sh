#!/bin/bash
a=7; b=3
echo "$(expr $a \* $b) $(expr $a / $b) $(expr $a % $b) $(expr $a - $b)"
echo "$(expr length "hello world") $(expr substr "hello" 2 3) $(expr index "hello" l)"
