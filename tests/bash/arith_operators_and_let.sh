a=10
b=3
echo $((a / b)) $((a % b)) $((a * b - 1))
c=$(( (a + b) * 2 ))
echo "c=$c"
(( c > 20 )) && echo "big"
(( a++ ))
echo "a=$a"
let "d = a * 2"
echo "d=$d"
echo $(( a > b ? a : b ))
flag=$(( a == 11 ))
echo "flag=$flag"
