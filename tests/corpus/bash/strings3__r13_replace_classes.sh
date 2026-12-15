#!/bin/bash
s="hello world 123"
echo "${s//[aeiou]/}"
echo "${s//[0-9]/#}"
echo "${s//o/0}"
echo "${s/l*/L}"
