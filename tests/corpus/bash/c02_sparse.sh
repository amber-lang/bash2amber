a=(p q r)
unset 'a[1]'
a+=(t)
echo "${!a[*]} ${a[*]}"
b=(p q r); b[7]=x; b+=(t)
echo "${!b[*]}"
