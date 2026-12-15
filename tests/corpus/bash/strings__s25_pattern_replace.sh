#!/bin/bash
s="hello vowels here"
echo "${s//[aeiou]/}"
echo "${s//l*/L}"
t="a.b.c"
echo "${t//./-}"
echo "${t/./_}"
