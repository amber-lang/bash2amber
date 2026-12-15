#!/bin/bash
f() { echo "out"; echo "err" >&2; }
f 2>&1 | sort
f >both.txt 2>&1
wc -l < both.txt
