#!/bin/bash
x=2
y=3
z=4
echo $((x + y * z))
echo $(((x + y) * z))
echo $((x * y + z * 2 - 1))
echo $((10 - 4 - 3))
echo $((2 * 3 % 4))
