#!/bin/bash
d=/tmp/zz_r1_lit
mkdir "$d"
ls -d "$d"
rmdir "$d"; echo "rc=$?"
