#!/bin/bash
echo one > out.txt
echo two >> out.txt
ls nope_missing_file >> out.txt 2>&1
cat out.txt
ls nope_missing_file &>> out.txt
echo "lines: $(wc -l < out.txt)"
