IFS=:
d="a:b"
read -r -a p <<< "$d"
echo "${#p[@]}"
