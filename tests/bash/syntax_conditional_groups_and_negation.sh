s=a
a=3
[[ $s == b || ( $s == a ) ]]; echo "x=$?"
if [[ $a -gt 2 && ( $s == x || $a -eq 3 ) ]]; then echo both; fi
if [[ ! -n $s && $a -eq 3 ]]; then echo no; else echo yes; fi
! { false; }; echo "n=$?"
echo x >| clobber.txt; cat clobber.txt; rm clobber.txt
let "y = 0"; echo "let=$?"
f() { local v=$(false); echo "rc=$?"; }
f
printf 'a\nb\nc\n' > words.txt
while read -r w; do
  if [ "$w" = b ]; then break; fi
done < words.txt
rm words.txt
echo "last=$w"
