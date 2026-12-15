#!/bin/bash
x=1
x="$x two"
echo "$x"
y=$x
x=changed
echo "$y|$x"
name=world
greet="hello $name"
name=bob
echo "$greet"
