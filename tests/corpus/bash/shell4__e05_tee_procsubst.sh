#!/bin/bash
echo "hello world" | tee >(tr a-z A-Z > upper.txt) >(wc -c > count.txt) > plain.txt
sleep 0.2
cat plain.txt
cat upper.txt
cat count.txt
