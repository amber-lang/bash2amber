declare -A color
color[apple]=red
color[banana]=yellow
color["green pepper"]=green
echo "${color[apple]}"
echo "${color[green pepper]}"
for k in apple banana; do echo "$k -> ${color[$k]}"; done
echo "size: ${#color[@]}"
unset color[banana]
echo "keys: ${!color[*]}" | tr ' ' '\n' | sort
