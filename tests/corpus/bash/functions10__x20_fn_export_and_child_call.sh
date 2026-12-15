#!/bin/bash
greet() { echo "hi $1"; }
export -f greet
bash -c 'greet child'
