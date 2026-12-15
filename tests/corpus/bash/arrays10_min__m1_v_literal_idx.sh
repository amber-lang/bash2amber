#!/bin/bash
a=(x y)
[[ -v a[1] ]] && echo set1
[[ -v a[5] ]] || echo unset5
