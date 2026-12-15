#!/bin/bash
read a b c <<< "6 7 8"
echo "product: $(( a * b * c ))"
read -r x y <<< "10 3"
echo "div=$(( x / y )) mod=$(( x % y )) pow=$(( y ** 3 ))"
total=0
while read -r n; do
    total=$(( total + n ))
done <<EOT
5
15
-2
EOT
echo "total=$total"
