n=5
! (( n < 3 )); echo "rc=$?"
if ! [[ n -lt 3 ]]; then echo "not less"; fi
y=17
(( y &= 0xf ))
w=$(( -0 ))
echo "y=$y w=[$w]"
res=$(case b in a) echo A;; b) echo B;; esac); echo "$res"
select opt in apple banana; do
  echo "got $opt"
  break
done <<< "1"
arr=(x y z)
i=1
echo "${arr[arr[0]==x ? i : 0]}"
