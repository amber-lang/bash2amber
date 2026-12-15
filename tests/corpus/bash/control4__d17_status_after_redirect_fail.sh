#!/bin/bash
echo hi > /nonexistent_dir_zz/out.txt 2>/dev/null
echo "r1=$?"
{ echo a; } > /nonexistent_dir_zz/x 2>/dev/null || echo "r2 caught"
cat < /nonexistent_dir_zz/in 2>/dev/null; echo "r3=$?"
