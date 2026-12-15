#!/bin/bash
mkdir -p d/{a,b}/{1..2}
echo {1..3}{a,b}
find d -type d | sort
echo file{_x,_y}.txt
