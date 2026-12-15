#!/bin/bash
v=(a b c d)
echo "last ${v[-1]} second ${v[-2]}"
v[-1]=Z
echo "${v[*]}"
