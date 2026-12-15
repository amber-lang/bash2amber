#!/bin/bash
f() { echo 3; }
x=$(( $(f) * 2 + 1 ))
echo $x
