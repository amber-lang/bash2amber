IFS=";"
d="x;y"
echo $d
set -- $d
echo $#
