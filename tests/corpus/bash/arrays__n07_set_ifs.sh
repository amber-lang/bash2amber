IFS=:
d="a:b"
set -- $d
echo "$#"
