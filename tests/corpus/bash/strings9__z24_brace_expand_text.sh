#!/bin/bash
for f in file_{a,b}.{txt,md}; do echo "$f"; done
echo {x,y}{1..3} | tr ' ' '\n' | wc -l
