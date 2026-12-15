#!/bin/bash
a=3; b=10
expr $a \< $b
echo "lt=$?"
expr $a = $b
echo "eq=$?"
expr $a \* $b
expr $b / $a
expr $b % $a
expr length "hello world"
