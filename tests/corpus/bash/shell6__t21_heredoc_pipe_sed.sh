#!/bin/bash
name="report"
count=3
cat <<EOF2 | sed 's/^/> /' | tr -s ' '
name: $name
count:   $count
total: $(( count * 2 ))
EOF2
sed -e "s/$name/R/" <<END
$name is $name
END
