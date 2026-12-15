#!/bin/bash
i=0
f() { echo "$i"; }
i=1
f
echo "i=$i"
