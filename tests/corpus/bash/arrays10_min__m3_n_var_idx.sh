#!/bin/bash
a=(x y)
i=1
[[ -n ${a[$i]} ]] && echo nonempty
