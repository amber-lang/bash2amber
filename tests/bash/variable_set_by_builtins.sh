printf -v csv "%s" x
csv=${csv}y
echo "$csv"
read -r line <<< "x,"
line=${line%,}
echo "$line"
f() {
  local -a items=(one two) && echo "${#items[@]}"
  items+=("three")
  echo "${#items[@]}"
}
f
x=3
(( x |= 4 ))
e=
echo "x=$x e=$(( e ))"
[[ $x == 0 ]] && echo never
