#!/bin/bash
n=4
seq 1 $(( n * 2 )) | head -n $(( n - 1 ))
for i in $(seq 0 $((n - 2))); do echo -n "$i,"; done; echo
