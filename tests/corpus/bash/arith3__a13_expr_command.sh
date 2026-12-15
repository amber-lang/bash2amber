#!/bin/bash
x=7
expr "$x" + 3
expr $x \* 2 + 1
s=$(expr length "hello world")
echo "len=$s"
expr substr hello 2 3
expr 10 - 4 - 3
expr "$x" = 7
