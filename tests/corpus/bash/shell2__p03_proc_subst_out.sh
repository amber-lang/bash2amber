#!/bin/bash
echo "hello from tee" | tee >(tr a-z A-Z) > out_plain.txt
sleep 0.2
cat out_plain.txt
