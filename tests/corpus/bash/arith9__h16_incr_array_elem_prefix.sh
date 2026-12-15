#!/bin/bash
c=(0 0 0)
i=1
r=$(( ++c[i] ))
echo "$r ${c[*]}"
