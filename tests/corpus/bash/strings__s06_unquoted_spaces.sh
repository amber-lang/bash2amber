#!/bin/bash
v="a   b    c"
echo $v
echo "$v"
set -- $v
echo "$#"
