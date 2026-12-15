#!/bin/bash
v='a b'
set -- $v
echo "$#"
w='"quoted"'
echo $w
echo "$w"
q="it's"
echo ${q}
printf '%s\n' ${q/\'/}
