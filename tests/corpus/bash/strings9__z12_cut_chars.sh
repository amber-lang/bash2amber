#!/bin/bash
word="abcdefgh"
echo "$word" | cut -c2-4
echo "$word" | cut -c1,8
x=$(echo "$word" | cut -c3)
echo "got:$x"
