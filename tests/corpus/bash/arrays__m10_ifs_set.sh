x="a:b"
IFS=":"
set -- $x
echo "$1|$2"
