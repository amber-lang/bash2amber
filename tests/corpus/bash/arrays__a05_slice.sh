letters=(a b c d e f g)
echo "${letters[@]:1:2}"
echo "${letters[@]:4}"
echo "${letters[@]: -2}"
sub=("${letters[@]:2:3}")
echo "${#sub[@]} ${sub[*]}"
