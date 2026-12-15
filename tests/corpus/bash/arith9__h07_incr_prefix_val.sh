#!/bin/bash
i=5
j=$(( ++i ))
k=$(( i-- ))
l=$(( --i ))
echo "$i $j $k $l"
