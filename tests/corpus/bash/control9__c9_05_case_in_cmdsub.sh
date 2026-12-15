#!/bin/bash
v=beta
res=$(case $v in alpha) echo A;; beta|gamma) echo BG;; *) echo other;; esac)
echo "res=$res"
echo "x: $(case 3 in [0-9]) echo digit;; esac)"
