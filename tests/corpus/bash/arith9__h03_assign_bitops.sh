#!/bin/bash
m=12
n=10
and=$(( m & n ))
or=$(( m | n ))
xor=$(( m ^ n ))
echo "$and $or $xor"
