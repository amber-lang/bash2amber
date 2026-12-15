#!/usr/bin/env bash
# bash2amber test corpus: every "# === name ===" section below is a separate Bash
# script, converted on its own and compared with the same section in
# ../amber/arithmetic.ab. The scripts were verified in a throwaway container to behave
# exactly like their converted Amber. Some of them touch the filesystem, so this
# file must never be run; the tests only compare the converter output.
exit 1

# === arith10__m03a ===
#!/bin/bash
arr=(a b c d e)
arr[$((1+2))]=Z
echo "${arr[*]}"

# === arith10__m03b ===
#!/bin/bash
arr=(a b c d e)
i=0
arr[$((i+=1))]=Z
echo "${arr[*]} $i"

# === arith10__m03c ===
#!/bin/bash
arr=(a b c d e)
i=0
arr[i+=1]=Z
echo "${arr[*]} $i"

# === arith10__m03d ===
#!/bin/bash
arr=(a b c d e)
i=0
arr[$((i+1))]=Z
echo "${arr[*]} $i"

# === arith10__m03e ===
#!/bin/bash
arr=(a b c d e)
i=0
arr[i++]=Z
echo "${arr[*]} $i"

# === arith10__m03f ===
#!/bin/bash
arr=(a b c d e)
arr[$((j=2))]=Z
echo "${arr[*]} $j"

# === arith10__m03g ===
#!/bin/bash
arr=(a b c d e)
i=1
arr[i]=Z
arr[$((i*2))]=Y
echo "${arr[*]} $i"

# === arith10__r01_expr_ops ===
#!/bin/bash
a=7; b=3
echo "$(expr $a \* $b) $(expr $a / $b) $(expr $a % $b) $(expr $a - $b)"
echo "$(expr length "hello world") $(expr substr "hello" 2 3) $(expr index "hello" l)"

# === arith10__r02_postfix_side_effects ===
#!/bin/bash
i=5
echo "$((i++)) $((i++)) $i"
echo "$((++i)) $((--i)) $i"
x=$((i += 10)); echo "x=$x i=$i"

# === arith10__r03_index_side_effects ===
#!/bin/bash
arr=(a b c d e)
i=0
echo "${arr[i++]} ${arr[i++]} i=$i"
arr[$((i+=1))]=Z
echo "${arr[*]} i=$i"

# === arith10__r04_let_modify_ops ===
#!/bin/bash
i=1; j=5; n=20; k=3
let i++ j--
echo "i=$i j=$j"
let "k <<= 2"
echo "k=$k"
(( n /= 2 )); echo "n=$n"
(( n %= 4 )); echo "n=$n"
(( n *= -3 )); echo "n=$n"

# === arith10__r05_chained_assign ===
#!/bin/bash
(( a = b = 3 ))
echo "a=$a b=$b"
(( c = (d = 4) + 1 ))
echo "c=$c d=$d"
e=f=1 2>/dev/null; echo "e=$e"

# === arith10__r07_unset_vars ===
#!/bin/bash
echo "$((undefined + 1))"
(( u++ )); echo "u=$u"
echo "[$((empty_var * 4))]"

# === arith10__r08_numeric_test_empty ===
#!/bin/bash
n=""
if [ -z "$n" ] || [ "$n" -gt 3 ]; then echo "empty or big"; fi
n=5
if [ -n "$n" ] && [ "$n" -gt 3 ]; then echo "big $n"; fi
[ "$n" -eq 5 ] && [ "$n" -ne 6 ] && echo "five"

# === arith10__r09_arith_case_subject ===
#!/bin/bash
for n in 1 2 3 4 10; do
  case $((n % 2)) in
    0) echo "$n even" ;;
    *) echo "$n odd" ;;
  esac
done

# === arith10__r10_until_arith ===
#!/bin/bash
n=0
until (( n >= 5 )); do
  printf '%d ' "$n"
  (( n++ ))
done
echo "end=$n"

# === arith10__r11_digit_count ===
#!/bin/bash
n=$((2**20))
echo "$n has ${#n} digits"
m=$(( n * 1000 ))
echo "len=${#m} val=$m"

# === arith10__r12_sum_array_loop ===
#!/bin/bash
arr=(3 14 15 92 6)
sum=0
for v in "${arr[@]}"; do sum=$((sum + v)); done
echo "sum=$sum count=${#arr[@]} avg=$((sum / ${#arr[@]}))"

# === arith10__r13_positional_default_arith ===
#!/bin/bash
echo "$(( ${1:-5} * 2 ))"
echo "$(( ${2:-1} + ${3:-0} ))"
set -- 7 8
echo "$(( $1 * $2 ))"

# === arith10__r14_ternary_subscript ===
#!/bin/bash
arr=(zero one two)
i=0
echo "${arr[(i>0)?1:0]} ${arr[(i==0)?2:1]}"
i=3
echo "${arr[i>2 ? 0 : 1]}"

# === arith10__r15_declare_int_plus_eq ===
#!/bin/bash
declare -i total=0
total+=5
total+=$((3))
echo "total=$total"
total=total*2
echo "total=$total"

# === arith10__r16_awk_float_math ===
#!/bin/bash
avg=$(awk 'BEGIN { printf "%.3f", 10/3 }')
echo "avg=$avg"
pct=$(awk -v a=3 -v b=8 'BEGIN { printf "%d%%", a*100/b }')
echo "$pct"
echo "$(( 10 / 4 )) $(echo 'scale=2; 10/4' | awk '{print $0 * 1}')"

# === arith10__r17_printf_numeric_formats ===
#!/bin/bash
printf '%d %d\n' "'A" "'z"
printf '%5.2f|%-6d|%+.1e\n' 3 42 12345
printf '%x %o %X %#x\n' 255 8 255 255
printf '%05.1f %s\n' 2.5 $((2*3))

# === arith10__r18_bitcount_shift_while ===
#!/bin/bash
n=37; c=0
while (( n >>= 1 )); do c=$((c+1)); done
echo "bits_after=$c n=$n"
v=255; ones=0
while (( v )); do (( ones += v & 1, v >>= 1 )); done
echo "ones=$ones"

# === arith10__r19_exit_arith ===
#!/bin/bash
count=0
for f in a b c; do (( count++ )); done
echo "count=$count"
exit $(( count * 2 + 1 ))

# === arith10__r20_neg_array_index ===
#!/bin/bash
arr=(one two three)
echo "${arr[-1]} ${arr[-3]}"
i=-2
echo "${arr[i]}"
arr[-1]=THREE
echo "${arr[*]}"

# === arith10__r21_string_compare_numbers ===
#!/bin/bash
if [[ 10 < 9 ]]; then echo "lex10<9"; else echo "lex10>=9"; fi
if (( 10 < 9 )); then echo "num10<9"; else echo "num10>=9"; fi
a=10; b=9
[[ $a -gt $b ]] && echo "numeric gt"
[[ $a > $b ]] && echo "string gt" || echo "string not gt"

# === arith10__r22_paren_spacing ===
#!/bin/bash
x=$((  (  3  +  4 ) * 2  ))
echo "$x"
y=$(( ( x - 1 ) / ( 2 ) ))
echo "$y"
if (( ( x > 10 ) && ( y < 10 ) )); then echo "both"; fi

# === arith10__r23_test_side_effect ===
#!/bin/bash
n=0
if [ $((n++)) -eq 0 ]; then echo "was zero"; fi
echo "n=$n"
[ $((n += 2)) -eq 3 ] && echo "three n=$n"

# === arith10__r24_redirect_fd_arith ===
#!/bin/bash
fd=$((1 + 1))
echo "to stderr" >&$fd
echo "to stdout" >&$((fd - 1))

# === arith10__r25_nested_cmdsub_arith_loop ===
#!/bin/bash
total=0
for line in $(printf '%s\n' 4 5 6); do
  total=$(( total + $(echo $line | tr -d ' ') * 2 ))
done
echo "total=$total"

# === arith10__r26_bool_arith_values ===
#!/bin/bash
t=$(( 3 > 2 )); f=$(( 3 < 2 ))
echo "t=$t f=$f not=$((!0)) $((!5))"
x=$((t && f)); y=$((t || f)); echo "x=$x y=$y"
echo $(( (t ? 10 : 20) + f ))

# === arith2__b01_func_param_arith ===
#!/bin/bash
add_scaled() {
  local a=$1 b=$2
  echo $(( a * 10 + b ))
}
add_scaled 3 4
x=$(add_scaled 5 6)
echo $(( x + 1 ))
echo "$(( $(add_scaled 1 2) + 1 ))"

# === arith2__b02_func_result_in_arith ===
#!/bin/bash
f() { echo $(( $1 * $1 )); }
echo $(( $(f 3) + 1 ))
echo $(( $(f 2) * $(f 4) ))
total=0
for n in 1 2 3; do
  total=$(( total + $(f $n) ))
done
echo "total=$total"

# === arith2__b03_wc_lines_compare ===
#!/bin/bash
f=$(mktemp)
printf '%s\n' alpha beta gamma delta > "$f"
n=$(wc -l < "$f")
if [ "$n" -gt 3 ]; then
  echo "more than 3: $n"
fi
if (( n == 4 )); then echo "four"; fi
count=$(wc -l < "$f" | tr -d ' ')
echo $((count * 2))
rm -f "$f"

# === arith2__b04_cut_numbers_loop ===
#!/bin/bash
data="10:20:30
4:5:6"
sum=0
while IFS=: read -r a b c; do
  sum=$(( sum + a + b + c ))
done <<< "$data"
echo "sum=$sum"
v=$(echo "7:8" | cut -d: -f2)
echo $(( v * v ))

# === arith2__b05_expr_cmd ===
#!/bin/bash
a=12
b=5
expr $a + $b
expr $a \* $b
r=$(expr $a / $b)
echo "r=$r"
echo "m=$(expr $a % $b)"
if [ $(expr $a - $b) -eq 7 ]; then echo seven; fi
expr 3 '>' 2

# === arith2__b06_bc_calc ===
#!/bin/bash
x=$(echo "2 + 3 * 4" | bc)
echo "$x"
y=$(echo "scale=2; 10 / 4" | bc)
echo "$y"
n=$(echo "17 % 5" | bc)
echo $(( n + 1 ))

# === arith2__b07_legacy_bracket ===
#!/bin/bash
a=4
b=$[ a * 3 + 2 ]
echo "$b"
c=$[ b / 2 ]
echo $c
echo $[ (a + b) * 2 ]

# === arith2__b08_declare_int ===
#!/bin/bash
declare -i count=0
count+=5
count+=2
echo "count=$count"
declare -i prod
prod=6*7
echo "prod=$prod"
val="3+4"
declare -i sum2
sum2=val
echo "sum2=$sum2"

# === arith2__b09_array_elem_arith ===
#!/bin/bash
nums=(3 8 1 9)
echo $(( nums[0] + nums[1] ))
total=0
for i in 0 1 2 3; do
  total=$(( total + nums[i] ))
done
echo "total=$total"
nums[2]=$(( nums[2] * 10 ))
echo "${nums[2]}"
idx=3
echo $(( nums[idx] - nums[idx - 1] ))

# === arith2__b10_nested_ternary ===
#!/bin/bash
classify() {
  local n=$1
  echo $(( n < 0 ? -1 : n == 0 ? 0 : n < 10 ? 1 : 2 ))
}
for v in -5 0 7 42; do
  echo "$v -> $(classify $v)"
done
x=3
echo $(( x > 2 ? (x > 5 ? 100 : 50) : 0 ))

# === arith2__b11_var_text_then_num ===
#!/bin/bash
v=hello
echo "v=$v"
v=12
echo $(( v + 1 ))
v=$(( v * 2 ))
echo "v=$v"
if (( v > 20 )); then echo big; fi
v=abc
echo "v=$v"
v=7
echo $(( v % 4 ))

# === arith2__b12_while_complex_cond ===
#!/bin/bash
arr=(4 9 13 20 25)
i=0
found=0
n=20
while (( i < ${#arr[@]} && found == 0 )); do
  if (( arr[i] == n )); then
    found=1
    echo "found at $i"
  fi
  i=$(( i + 1 ))
done
echo "found=$found i=$i"

# === arith2__b13_cfor_var_bounds ===
#!/bin/bash
lo=2
hi=$(( lo * 3 ))
for (( i = lo; i <= hi; i++ )); do
  printf '%d ' "$i"
done
echo
for (( j = hi * 2; j > lo; j -= 2 )); do
  printf '%d ' "$j"
done
echo

# === arith2__b14_countdown_decr ===
#!/bin/bash
n=5
while (( n-- > 0 )); do
  echo -n "$n "
done
echo
k=10
until (( k <= 7 )); do
  k=$(( k - 1 ))
  echo "k=$k"
done

# === arith2__b15_break_numeric ===
#!/bin/bash
sum=0
for (( i = 1; ; i++ )); do
  sum=$(( sum + i * i ))
  if (( sum > 50 )); then
    break
  fi
done
echo "i=$i sum=$sum"
c=0
while true; do
  c=$((c + 3))
  [ "$c" -ge 12 ] && break
done
echo "c=$c"

# === arith2__b16_prime_sieve ===
#!/bin/bash
limit=30
declare -a composite
for (( i = 2; i <= limit; i++ )); do
  if [[ -z ${composite[i]} ]]; then
    printf '%d ' "$i"
    for (( j = i * i; j <= limit; j += i )); do
      composite[j]=1
    done
  fi
done
echo

# === arith2__b17_gcd_lcm ===
#!/bin/bash
gcd() {
  local a=$1 b=$2 t
  while (( b != 0 )); do
    t=$(( b ))
    b=$(( a % b ))
    a=$t
  done
  echo $a
}
lcm() {
  local g
  g=$(gcd "$1" "$2")
  echo $(( $1 * $2 / g ))
}
echo "gcd=$(gcd 48 18)"
echo "lcm=$(lcm 4 6)"
echo $(( $(gcd 100 75) + 1 ))

# === arith2__b18_base_convert ===
#!/bin/bash
n=255
echo "hex=$(printf '%x' $n) oct=$(printf '%o' $n)"
echo "bin:"
s=""
m=$n
while (( m > 0 )); do
  s="$(( m % 2 ))$s"
  m=$(( m / 2 ))
done
echo "$s"
echo $(( 16#ff + 2#101 ))
echo $(( 0x1F ))
echo $(( 8#17 ))

# === arith2__b19_digit_sum ===
#!/bin/bash
digit_sum() {
  local n=$1 s=0
  while (( n > 0 )); do
    s=$(( s + n % 10 ))
    n=$(( n / 10 ))
  done
  echo "$s"
}
echo "$(digit_sum 98765)"
echo "$(digit_sum 1000)"
num=4096
echo "sum of $num = $(digit_sum $num)"

# === arith2__b20_number_format ===
#!/bin/bash
for n in 5 42 1234567; do
  printf '%08d|%-6d|%+d\n' "$n" "$n" "$n"
done
x=7
printf -v padded '%03d' $(( x * 3 ))
echo "$padded"
echo "$(printf '%.2f' 3)"
w=$(( 1000000 / 3 ))
echo "$w"

# === arith2_min__m07c ===
#!/bin/bash
a=4
echo $[a*3]

# === arith2_min__m07d ===
#!/bin/bash
a=4
echo $((a*3))

# === arith2_min__m07f ===
#!/bin/bash
x=4
echo $[ 2 * 3 ]

# === arith2_min__m08 ===
#!/bin/bash
x=4
echo $[ x * 3 ]
echo $((x * 3))

# === arith2_min__m10 ===
#!/bin/bash
x=4
echo $[ x ]

# === arith2_min__m11 ===
#!/bin/bash
val="3+4"
declare -i n
n=val
echo "n=$n"

# === arith2_min__m12 ===
#!/bin/bash
val="3+4"
declare -i n
n=$val
echo "n=$n"

# === arith2_min__m13 ===
#!/bin/bash
declare -i n
n=x
x=5
echo "n=$n"

# === arith2_min__m14 ===
#!/bin/bash
val=2
declare -i n=val
echo "n=$n"

# === arith2_min__m16 ===
#!/bin/bash
x=4
echo $x

# === arith2_min__m17 ===
#!/bin/bash
x=4
echo $(( x * 3 ))

# === arith3__a01_power_ops ===
#!/bin/bash
echo $(( 2 ** 10 ))
echo $(( 3 ** 0 ))
b=2; e=5
echo $(( b ** e + 1 ))
echo $(( (-2) ** 3 ))
echo $(( 2 ** 3 ** 2 ))

# === arith3__a02_mod_negative ===
#!/bin/bash
a=-7
b=3
echo $(( a % b ))
echo $(( 7 % -3 ))
echo $(( -7 % -3 ))
echo $(( a / b ))
echo $(( -a / b ))
echo $(( 7 / -2 ))

# === arith3__a03_bitops ===
#!/bin/bash
x=12; y=10
echo $(( x & y ))
echo $(( x | y ))
echo $(( x ^ y ))
echo $(( ~x ))
echo $(( x << 3 ))
echo $(( 1024 >> 4 ))
echo $(( -16 >> 2 ))
mask=$(( (1 << 5) - 1 ))
echo "mask=$mask"
echo $(( 0xff & 0x0f ))

# === arith3__a04_hex_octal_base ===
#!/bin/bash
echo $(( 0x1F ))
echo $(( 017 ))
echo $(( 2#1011 ))
echo $(( 16#ff ))
echo $(( 36#zz ))
h=0x10
echo $(( h + 1 ))
echo $(( 8#777 + 0 ))

# === arith3__a05_incr_decr ===
#!/bin/bash
i=5
echo $(( i++ ))
echo $i
echo $(( ++i ))
echo $i
echo $(( i-- - --i ))
echo $i

# === arith3__a06_comma_ternary ===
#!/bin/bash
x=$(( a = 3, b = 4, a * b ))
echo "x=$x a=$a b=$b"
m=$(( a > b ? a : b ))
echo "max=$m"
(( c = a + b, d = c * 2 ))
echo "c=$c d=$d"

# === arith3__a07_let_builtin ===
#!/bin/bash
let "n = 4 * 5"
echo "n=$n"
let n+=2 m=n/3
echo "n=$n m=$m"
let "k = n % 7" && echo "k=$k"
let x=0 || echo "x is zero"

# === arith3__a08_arith_conditions ===
#!/bin/bash
v=0
if (( v )); then echo nonzero; else echo zero; fi
(( v == 0 )) && echo "v is 0"
(( v > 3 )) || echo "not greater"
w=-1
if (( w < 0 )); then echo "neg"; fi
while (( w < 2 )); do w=$(( w + 1 )); done
echo "w=$w"

# === arith3__a09_numeric_test_ops ===
#!/bin/bash
a=10; b=9; s=-3
[ $a -gt $b ] && echo "a>b"
[ $b -ge 9 ] && echo "b>=9"
[ $s -lt 0 ] && echo "s<0"
[ $a -ne 10 ] || echo "eq"
if [ "$a" -le "$b" ]; then echo le; else echo gt; fi
[ "007" -eq 7 ] && echo "leading zeros equal"

# === arith3__a10_text_numbers ===
#!/bin/bash
line="42 apples"
count=${line%% *}
echo $(( count * 2 ))
ver="3.14"
major=${ver%%.*}
echo $(( major + 1 ))
str="  17"
echo $(( str + 1 ))

# === arith3__a11_array_elem_incr ===
#!/bin/bash
counts=(0 0 0)
for i in 0 1 2 1 1; do
  counts[i]=$(( counts[i] + 1 ))
done
echo "${counts[@]}"
(( counts[0] += 10 ))
echo "${counts[0]}"
(( counts[2]++ ))
echo "${counts[2]}"

# === arith3__a12_assoc_like_arith ===
#!/bin/bash
declare -a grid
W=4
for r in 0 1; do
  for c in 0 1 2 3; do
    grid[r * W + c]=$(( r * 10 + c ))
  done
done
echo "${grid[5]} ${grid[7]}"
echo $(( grid[1 * W + 2] + 1 ))

# === arith3__a13_expr_command ===
#!/bin/bash
x=7
expr "$x" + 3
expr $x \* 2 + 1
s=$(expr length "hello world")
echo "len=$s"
expr substr hello 2 3
expr 10 - 4 - 3
expr "$x" = 7

# === arith3__a14_bc_vars ===
#!/bin/bash
r=5
area=$(echo "scale=3; 3.14159 * $r * $r" | bc)
echo "area=$area"
q=$(echo "100 / 7" | bc)
echo "q=$q"
echo "2^16 = $(echo '2^16' | bc)"
p=$(bc <<< "17 * 3")
echo $(( p - 1 ))

# === arith3__a15_loop_counters ===
#!/bin/bash
total=0; evens=0
for ((i = 0; i < 20; i += 3)); do
  total=$((total + i))
  if (( i % 2 == 0 )); then evens=$((evens + 1)); fi
done
echo "total=$total evens=$evens"
n=100
steps=0
while (( n > 1 )); do
  if (( n % 2 )); then n=$(( 3 * n + 1 )); else n=$(( n / 2 )); fi
  steps=$((steps + 1))
done
echo "steps=$steps"

# === arith3__a16_nested_parens_prec ===
#!/bin/bash
echo $(( 2 + 3 * 4 - 6 / 2 ))
echo $(( (2 + 3) * (4 - 6) / 2 ))
echo $(( 1 + 2 == 3 && 4 > 5 || 0 ))
echo $(( !0 + !5 ))
echo $(( -(-4) ))
echo $(( 5 - -3 ))
echo $(( 10 - 2 - 3 ))

# === arith3__a17_arith_in_string_args ===
#!/bin/bash
show() { printf '%s=%d\n' "$1" "$2"; }
a=6
show "double" $(( a * 2 ))
show "neg" $(( -a ))
show "mod" $(( a % 4 ))
echo "pct: $(( a * 100 / 8 ))%"

# === arith3__a18_shift_overflow_compare ===
#!/bin/bash
x=1
for i in 1 2 3 4 5; do x=$(( x << i )); done
echo "x=$x"
echo $(( 1 << 62 ))
big=9000000000
echo $(( big * 3 ))
echo $(( big / 1000 ))

# === arith3__a19_arith_default_vars ===
#!/bin/bash
echo $(( unset_var + 5 ))
echo $(( missing * 2 ))
(( undefined_counter++ ))
echo "uc=$undefined_counter"
echo $(( ${EMPTY_V:-3} + 1 ))

# === arith3__a20_ternary_nested_fn ===
#!/bin/bash
sign() { local n=$1; echo $(( n > 0 ? 1 : n < 0 ? -1 : 0 )); }
for v in 4 -9 0; do echo "$v:$(sign $v)"; done
pick() { echo $(( $1 ? $2 : $3 )); }
pick 1 100 200
pick 0 100 200

# === arith3__a21_declare_i_array ===
#!/bin/bash
declare -i acc
acc=0
for w in 3 5 7; do acc+=w; done
echo "acc=$acc"
declare -ia vals=(1 2 3)
vals[1]+=40
echo "${vals[1]} ${vals[@]}"

# === arith3__a22_arith_string_ops ===
#!/bin/bash
s="abc"
echo $(( ${#s} * 3 ))
n=0
for f in a b c d; do n=$((n+1)); done
echo "n=$n"
printf -v pad "%05d" $((n * 7))
echo "$pad"
printf '%x %o\n' $(( 255 )) 8

# === arith3__a23_text_field_arith ===
#!/bin/bash
rec="alice:31:140"
age=${rec#*:}
age=${age%%:*}
echo $(( age + 1 ))
line="7 files changed"
n=${line%% *}
echo $(( n * 3 ))

# === arith3__a24_let_array_elems ===
#!/bin/bash
vals=(5 10 15)
let "vals[0] *= 2" "vals[2] -= 1"
echo "${vals[@]}"
idx=1
let vals[idx]++
echo "${vals[1]}"

# === arith3__a25_loop_sum_declare ===
#!/bin/bash
declare -i total=0
for n in 4 6 9; do
  total=total+n
done
echo "total=$total"
declare -i prod=1
for x in 2 3; do prod=prod*x; done
echo "prod=$prod"

# === arith3_min__m10a ===
#!/bin/bash
line="42 apples"
count=${line%% *}
echo "$count"

# === arith3_min__m10b ===
#!/bin/bash
line="42 apples"
echo "${line%% *}"

# === arith3_min__m21b ===
#!/bin/bash
declare -i acc=0
w=3
acc+=w
echo "acc=$acc"

# === arith3_min__m21c ===
#!/bin/bash
declare -i acc=0
for w in 3 5 7; do acc+=$w; done
echo "acc=$acc"

# === arith3_min__m21d ===
#!/bin/bash
acc=0
for w in 3 5 7; do acc+=w; done
echo "acc=$acc"

# === arith3_min__m21e ===
#!/bin/bash
declare -i acc=0
acc+=3
acc+=4
echo "acc=$acc"

# === arith3_min__n01 ===
#!/bin/bash
line="42 apples"
count=$line
echo "$count"

# === arith3_min__n02 ===
#!/bin/bash
line="42 apples"
count=${line%% *}
echo "count=$count"

# === arith3_min__n03 ===
#!/bin/bash
acc=0
for w in 3 5 7; do (( acc += w )); done
echo "acc=$acc"

# === arith3_min__n04 ===
#!/bin/bash
for w in 3 5 7; do x=$(( x + w )); done
echo "x=$x"

# === arith3_min__n05 ===
#!/bin/bash
declare -i acc=0
for w in 3 5 7; do acc=acc+w; done
echo "acc=$acc"

# === arith3_min__n06 ===
#!/bin/bash
declare -i acc=0
for w in 3 5 7; do (( acc += w )); done
echo "acc=$acc"

# === arith3_min__n07 ===
#!/bin/bash
declare -i acc=0
for w in 3 5 7; do acc+=w; done
echo "acc=$acc"

# === arith3_min__n08 ===
#!/bin/bash
declare -i acc=0
w=4
acc+=w
echo "acc=$acc"

# === arith3_min__n09 ===
#!/bin/bash
line="42 apples"
count=${line}
echo "count=$count"

# === arith4__b01_func_echo_sum ===
#!/bin/bash
double() { echo $(( $1 * 2 )); }
total=0
for n in 3 5 7; do
  r=$(double "$n")
  total=$((total + r))
done
echo "total=$total"

# === arith4__b02_return_code_arith ===
#!/bin/bash
f() { return $(( $1 + 4 )); }
f 1
echo "code=$?"
echo "next=$(( $? * 10 ))"
f 10; x=$?
echo "x=$x"

# === arith4__b03_loop_cond_fn ===
#!/bin/bash
ctr=$(mktemp)
echo 0 > "$ctr"
next() { local v; v=$(cat "$ctr"); echo $(( v + 1 )) > "$ctr"; echo "$v"; }
while (( $(next) < 4 )); do
  echo "iter"
done
echo "final $(cat "$ctr")"
rm -f "$ctr"

# === arith4__b04_here_string_sum ===
#!/bin/bash
sum=0
while read -r v; do
  sum=$((sum + v))
done <<< "10
20
30"
echo "sum=$sum"

# === arith4__b05_file_numbers_sum ===
#!/bin/bash
tmp=$(mktemp -d)
printf '%s\n' 4 8 15 16 23 42 > "$tmp/nums.txt"
total=0
count=0
while IFS= read -r line; do
  total=$(( total + line ))
  count=$(( count + 1 ))
done < "$tmp/nums.txt"
echo "total=$total count=$count avg=$(( total / count ))"
rm -rf "$tmp"

# === arith4__b06_type_change ===
#!/bin/bash
v=5
echo $(( v + 1 ))
v="abc"
echo "v=$v"
v=$(( ${#v} * 2 ))
echo "v=$v"
v+=7
echo "v=$v"
echo $(( v + 1 ))

# === arith4__b07_array_len_index ===
#!/bin/bash
show_last() {
  local arr=("$@")
  local last=$(( ${#arr[@]} - 1 ))
  echo "last index $last value ${arr[last]}"
  echo "mid ${arr[$(( last / 2 ))]}"
}
show_last red green blue yellow pink

# === arith4__b08_dparen_chain ===
#!/bin/bash
x=3
(( x > 2 )) && echo "big" || echo "small"
(( x < 2 )) || (( x == 3 )) && echo "chain ok"
(( x++ )) && echo "post-incr x=$x"
(( x-- > 100 )) || echo "x=$x"

# === arith4__b09_let_multi ===
#!/bin/bash
let "a = 2 + 3" "b = a * 2" "c = b - a"
echo "$a $b $c"
let a+=1 b-=1
echo "$a $b"
let "z = 0" || echo "let returned nonzero"
let "d = 9" && echo "d=$d"

# === arith4__b10_big_numbers ===
#!/bin/bash
big=9223372036854775807
echo $(( big / 1000 ))
echo $(( 1000000 * 1000000 ))
echo $(( 2 ** 40 ))
echo $(( 123456789 * 987654321 ))

# === arith4__b11_nested_in_string ===
#!/bin/bash
i=2
s="abcdefgh"
echo "pair: ${s:$((i+1)):2}"
echo "len: $((${#s} * 2)) chars"
msg="index $((i*3)) of $s"
echo "$msg"
echo "${s:i:$((i*2))}"

# === arith4__b12_while_read_accum ===
#!/bin/bash
total=0
lines=0
while read -r name qty price; do
  total=$(( total + qty * price ))
  lines=$(( lines + 1 ))
  echo "$name: $(( qty * price ))"
done <<EOT
apple 3 10
pear 2 7
melon 1 25
EOT
echo "lines=$lines total=$total"

# === arith4__b13_leading_zeros ===
#!/bin/bash
a=007
b=08
echo $(( a + 1 ))
echo $(( 10#$b + 1 ))
if (( a == 7 )); then echo "a equals 7"; fi
if [[ $a -eq 7 ]]; then echo "test eq ok"; fi
c=" 12 "
echo $(( c + 1 ))

# === arith4__b14_spaces_compare ===
#!/bin/bash
v="  42  "
if [ "$v" -eq 42 ]; then echo "eq42"; else echo "not42"; fi
w="042"
if [[ $w == 42 ]]; then echo "str eq"; else echo "str neq"; fi
if (( w == 42 )); then echo "arith eq"; fi

# === arith4__b15_fn_return_in_cond ===
#!/bin/bash
sq() { local n=$1; echo $(( n * n )); }
for i in 1 2 3; do
  if [ "$(sq $i)" -gt 3 ]; then
    echo "$i squared is big: $(sq $i)"
  fi
done

# === arith4__b16_incr_in_fn_array ===
#!/bin/bash
declare -a counts=(0 0 0)
bump() { counts[$1]=$(( counts[$1] + $2 )); }
bump 0 5
bump 2 3
bump 2 4
echo "${counts[@]}"
echo "idx sum: $(( counts[0] + counts[2] ))"

# === arith4__b17_ternary_fn_result ===
#!/bin/bash
val() { echo $(( $1 % 3 )); }
for n in 4 5 6; do
  r=$(val $n)
  echo "$n -> $(( r == 0 ? 100 : r * 10 ))"
done

# === arith4__b18_and_or_arith_assign ===
#!/bin/bash
n=0
(( n += 5 )) && echo "n now $n"
(( n > 10 )) && echo "huge" || (( n -= 1 )) && echo "n=$n"
m=$(( n * 2 )) && echo "m=$m"

# === arith4__b19_countdown_fn_sub ===
#!/bin/bash
get_limit() { echo 3; }
i=$(get_limit)
while (( i > 0 )); do
  echo "tick $i"
  i=$(( i - 1 ))
done
echo "done at $i"

# === arith4__b20_declare_int_from_fn ===
#!/bin/bash
declare -i acc=0
add() { acc+=$1; }
add 4
add 6
echo "acc=$acc"
acc=acc*2
echo "acc=$acc"

# === arith4__b21_sum_fields_cut ===
#!/bin/bash
data="x:3:7
y:4:1
z:10:2"
s=0
for line in $data; do
  IFS=: read -r _ a b <<< "$line"
  s=$(( s + a * b ))
done
echo "s=$s"

# === arith4__b22_string_num_fn ===
#!/bin/bash
get_count() { printf '%s' "17"; }
n=$(get_count)
echo "$(( n + 1 ))"
if (( n >= 10 )) && (( n < 20 )); then
  echo "teen-ish"
fi
let "n = n / 2" && echo "half=$n"

# === arith4__b23_nested_dollar_paren_fn ===
#!/bin/bash
inc() { echo $(( $1 + 1 )); }
echo "$(inc $(inc $(inc 0)))"
x=$(( $(inc 4) * $(inc 1) ))
echo "x=$x"

# === arith4__b24_cond_fn_code_counter ===
#!/bin/bash
count=0
more() { (( count++ < 3 )); }
while more; do
  echo "count=$count"
done
echo "end=$count"

# === arith4__b25_arith_file_counter ===
#!/bin/bash
f=$(mktemp)
echo 0 > "$f"
while (( $(< "$f") < 3 )); do
  n=$(( $(< "$f") + 1 ))
  echo "$n" > "$f"
  echo "wrote $n"
done
rm -f "$f"

# === arith4__b26_local_arr_idx_fn ===
#!/bin/bash
pick() {
  local -a items=("$@")
  local idx=$(( ${#items[@]} / 2 ))
  echo "${items[idx]} ${items[$(( idx - 1 ))]}"
}
pick a b c d e f
pick x y z

# === arith4__b27_pipeline_read_sum ===
#!/bin/bash
sum=0
printf '%s\n' 5 10 | while read -r n; do
  sum=$(( sum + n ))
done
echo "sum in pipe=$sum"
total=0
for n in $(printf '%s\n' 5 10); do total=$(( total + n )); done
echo "total=$total"

# === arith4__b28_let_status_chain ===
#!/bin/bash
let "x = 0"
echo "st=$?"
let "x = 5 % 3"; echo "x=$x st=$?"
if let "x == 2"; then echo "two"; fi
let "y = x << 3" "w = y >> 1"
echo "$y $w"

# === arith4__b29_ternary_return_code ===
#!/bin/bash
check() { return $(( $1 > 5 ? 0 : 1 )); }
for v in 3 9; do
  if check "$v"; then echo "$v ok"; else echo "$v small"; fi
done
echo "rc=$(( $? + 10 ))"

# === arith4__b30_leading_zero_loop ===
#!/bin/bash
for n in 08 09 10; do
  echo "$n -> $(( 10#$n * 2 ))"
done
x=010
echo "$((x + 0))"

# === arith4__m28b_let_zero_status_direct ===
#!/bin/bash
let "x = 0"
echo "st=$?"
let "x = 1"
echo "st=$?"

# === arith4__m28c_let_zero_if ===
#!/bin/bash
let "x = 0" || echo "zero is failure"

# === arith5__c01_fib_shared_counter ===
#!/bin/bash
calls=0
fib() {
    calls=$((calls + 1))
    local n=$1
    if (( n < 2 )); then
        echo "$n"
        return
    fi
    local a b
    a=$(fib $((n - 1)))
    b=$(fib $((n - 2)))
    echo $((a + b))
}
for i in 0 1 5 8; do
    echo "fib($i)=$(fib $i)"
done
echo "calls=$calls"

# === arith5__c02_primes_sieve_loop ===
#!/bin/bash
is_prime() {
    local n=$1 d=2
    (( n < 2 )) && return 1
    while (( d * d <= n )); do
        (( n % d == 0 )) && return 1
        ((d++))
    done
    return 0
}
found=()
for ((x = 1; x <= 30; x++)); do
    if is_prime $x; then
        found+=("$x")
    fi
done
echo "${found[*]}"
echo "count=${#found[@]} last=${found[-1]}"

# === arith5__c03_collatz_steps ===
#!/bin/bash
steps() {
    local n=$1 s=0
    while (( n != 1 )); do
        if (( n % 2 )); then
            n=$(( 3 * n + 1 ))
        else
            n=$(( n / 2 ))
        fi
        s=$(( s + 1 ))
    done
    echo $s
}
best=0; bestn=0
for n in 1 6 7 27 97; do
    s=$(steps $n)
    echo "$n: $s"
    if [ "$s" -gt "$best" ]; then best=$s; bestn=$n; fi
done
echo "best $bestn with $best steps"

# === arith5__c04_digit_reverse ===
#!/bin/bash
reverse_num() {
    local n=$1 r=0
    while [ "$n" -gt 0 ]; do
        r=$(( r * 10 + n % 10 ))
        n=$(( n / 10 ))
    done
    echo "$r"
}
for v in 12345 1200 7 9081726354; do
    echo "$v -> $(reverse_num $v)"
done
s="4096"
rev=""
for ((i=${#s}-1; i>=0; i--)); do
    rev+=${s:i:1}
done
echo "string reverse: $rev"

# === arith5__c05_base_convert ===
#!/bin/bash
to_base() {
    local n=$1 b=$2 out="" digits=0123456789ABCDEF
    if (( n == 0 )); then echo 0; return; fi
    while (( n > 0 )); do
        out="${digits:$(( n % b )):1}$out"
        n=$(( n / b ))
    done
    echo "$out"
}
echo "$(to_base 255 2) $(to_base 255 16) $(to_base 255 8)"
echo "$(to_base 0 2) $(to_base 1000 7)"
echo "back: $(( 2#11111111 )) $(( 16#ff )) $(( 8#377 ))"

# === arith5__c06_binary_search ===
#!/bin/bash
bsearch() {
    local -a arr=(2 3 5 7 11 13 17 19 23)
    local target=$1 lo=0 hi=$(( ${#arr[@]} - 1 )) mid
    while (( lo <= hi )); do
        mid=$(( (lo + hi) / 2 ))
        if (( arr[mid] == target )); then
            echo "found at $mid"
            return 0
        elif (( arr[mid] < target )); then
            lo=$(( mid + 1 ))
        else
            hi=$(( mid - 1 ))
        fi
    done
    echo "not found (lo=$lo)"
    return 1
}
bsearch 13; echo "rc=$?"
bsearch 4; echo "rc=$?"
bsearch 23; echo "rc=$?"

# === arith5__c07_bubble_sort_nums ===
#!/bin/bash
nums=(42 -3 17 8 0 17 -10)
n=${#nums[@]}
swaps=0
for ((i = 0; i < n - 1; i++)); do
    for ((j = 0; j < n - i - 1; j++)); do
        if (( nums[j] > nums[j+1] )); then
            tmp=${nums[j]}
            nums[j]=${nums[j+1]}
            nums[j+1]=$tmp
            ((swaps++))
        fi
    done
done
echo "sorted: ${nums[*]}"
echo "swaps: $swaps"

# === arith5__c08_running_average ===
#!/bin/bash
sum=0; n=0
for x in 10 7 3 22 9 4; do
    sum=$(( sum + x ))
    n=$(( n + 1 ))
    avg=$(( sum / n ))
    rem=$(( sum % n ))
    printf 'after %d: sum=%d avg=%d rem=%d\n' "$n" "$sum" "$avg" "$rem"
done
echo "final: $((sum/n)).$(( (sum % n) * 100 / n ))"

# === arith5__c09_parse_numbers_pe ===
#!/bin/bash
line="size=1024 width=80x24 depth=-3"
size=${line#size=}; size=${size%% *}
w=${line#*width=}; w=${w%% *}
cols=${w%x*}; rows=${w#*x}
depth=${line##*depth=}
echo "size*2=$(( size * 2 ))"
echo "area=$(( cols * rows ))"
echo "depth abs=$(( depth < 0 ? -depth : depth ))"
digits=${line//[^0-9]/}
echo "all digits: $digits"
echo "digit sum of 1024: $(( ${size:0:1} + ${size:1:1} + ${size:2:1} + ${size:3:1} ))"

# === arith5__c10_read_arith ===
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

# === arith5__c11_dparen_status ===
#!/bin/bash
x=0
(( x ))
echo "status of (( 0 )): $?"
(( x++ ))
echo "status of (( x++ )) with x=0: $? x=$x"
(( x += 5 ))
echo "status of (( x += 5 )): $? x=$x"
(( x > 100 ))
echo "status of (( x > 100 )): $?"
if (( x == 6 )) && (( x < 10 )); then
    echo "range ok"
fi

# === arith5__c12_mixed_test_cmp ===
#!/bin/bash
n=7
if [ $((n * 2)) -eq 14 ]; then echo "A"; fi
if [[ $n -gt 3 && $((n % 2)) -eq 1 ]]; then echo "B"; fi
if (( n > 5 )) && [ "$n" -lt 10 ]; then echo "C"; fi
if [[ $((n + 1)) == 8 ]]; then echo "D"; fi
if [ "$((n))" = "7" ]; then echo "E"; fi
[[ n -eq 7 ]] && echo "F"
[ $n -eq 7 ] || echo "not F"

# === arith5__c13_string_plus_arith ===
#!/bin/bash
a=3; b=4
msg="sum is $((a + b)) and product is $((a * b))"
echo "$msg"
label="item-$((a))-of-$((b))"
echo "$label"
tag=$(( a * 10 ))px
echo "tag=$tag"
echo "pad:$(printf '%03d' $((a * 7)))"
s="n=$((a))$((b))"
echo "$s"

# === arith5__c14_positional_arith ===
#!/bin/bash
add_one() {
    echo $(( $1 + 1 ))
}
scale() {
    local factor=$1; shift
    local out=()
    for v in "$@"; do
        out+=($(( v * factor )))
    done
    echo "${out[*]}"
}
add_one 41
scale 3 1 2 -4
echo "count args: $(( $# + 0 ))"

# === arith5__c15_for_dparen_break ===
#!/bin/bash
for ((;;)); do
    ((k++))
    for ((j = 0; ; j++)); do
        if (( j == 2 )); then break 2; fi
    done
done
echo "k=$k j=$j"
for ((i = 10; i > 0; i -= 3)); do
    printf '%d ' "$i"
done
echo

# === arith5__c16_gcd_lcm_fn ===
#!/bin/bash
gcd() {
    local a=$1 b=$2 t
    while (( b != 0 )); do
        t=$(( a % b ))
        a=$b
        b=$t
    done
    echo "$a"
}
lcm() {
    local g
    g=$(gcd "$1" "$2")
    echo $(( $1 / g * $2 ))
}
echo "gcd=$(gcd 84 36) lcm=$(lcm 4 6)"
echo "gcd neg: $(gcd -12 18)"
echo "lcm 7 13: $(lcm 7 13)"

# === arith5__c17_factorial_overflow_ish ===
#!/bin/bash
fact() {
    local n=$1 r=1 i
    for (( i = 2; i <= n; i++ )); do
        r=$(( r * i ))
    done
    printf '%s\n' "$r"
}
for n in 0 5 10 15 20 21; do
    printf '%2d! = %s\n' "$n" "$(fact $n)"
done

# === arith5__c18_digit_sum_loop ===
#!/bin/bash
digit_sum() {
    local s=$1 total=0 i
    for ((i = 0; i < ${#s}; i++)); do
        total=$(( total + ${s:i:1} ))
    done
    echo $total
}
echo "$(digit_sum 98765)"
echo "$(digit_sum 0009)"
n=2025
until (( n < 10 )); do
    n=$(digit_sum $n)
done
echo "root=$n"

# === arith5__c19_increment_array_counts ===
#!/bin/bash
counts=(0 0 0 0)
for v in 1 3 3 0 2 3 1; do
    (( counts[v]++ ))
done
echo "${counts[@]}"
idx=2
(( counts[idx] += 10 ))
echo "${counts[idx]} ${counts[-1]}"
n=${#counts[@]}
(( n-- ))
echo "n=$n"

# === arith5__c20_ternary_assign_max ===
#!/bin/bash
max_of() {
    local m=$1; shift
    for v in "$@"; do
        (( v > m )) && m=$v
    done
    echo $m
}
max_of 3 9 -2 7
max_of -5 -9 -2
a=12; b=30
(( big = a > b ? a : b ))
echo "big=$big"
echo "min=$(( a < b ? a : b ))"

# === arith5__c21_numeric_string_compare ===
#!/bin/bash
v1="010"; v2="10"
if (( v1 == v2 )); then echo "arith equal"; fi
if [[ $v1 == "$v2" ]]; then echo "string equal"; else echo "string differ"; fi
if [ "$v1" -eq "$v2" ]; then echo "test equal"; fi
x=" 5 "
echo "x+1=$(( x + 1 ))"
y=08
echo "y+1=$(( 10#$y + 1 ))"

# === arith5__c22_let_multi_status ===
#!/bin/bash
let "a = 5 * 2" "b = a - 3"
echo "a=$a b=$b"
let "c = 0"
echo "let status: $?"
if let "a > 8"; then echo "a big"; fi
let "d = a++ + ++a"
echo "d=$d a=$a"

# === arith5__c23_running_total_file ===
#!/bin/bash
f=$(mktemp -d)/data.txt
printf 'alpha 4\nbeta 9\ngamma -2\n' > "$f"
total=0
count=0
while read -r name val; do
    total=$(( total + val ))
    count=$(( count + 1 ))
    echo "$name: running=$total"
done < "$f"
echo "count=$count total=$total"

# === arith5__c25_arith_sign_ops ===
#!/bin/bash
x=-7
echo "$(( x / 2 )) $(( x % 3 )) $(( -x )) $(( !x )) $(( ~x ))"
echo "$(( 7 / -2 )) $(( 7 % -3 )) $(( -7 >> 1 ))"
y=$(( x << 3 | 1 ))
echo "y=$y"
echo "$(( 1 + 2 * 3 - 4 / 2 % 3 ))"
echo "$(( (1 << 4) ^ 0x0F ))"

# === arith5__c26_compound_assign_fn ===
#!/bin/bash
total=100
spend() {
    total=$(( total - $1 ))
    if (( total < 0 )); then
        echo "overdraft by $(( -total ))"
        return 1
    fi
    echo "left $total"
}
spend 30 && spend 50
spend 40 || echo "failed with $?"
(( total *= 2 ))
echo "doubled=$total"

# === arith5_min__m12a ===
n=7
[[ $n -gt 3 && $((n % 2)) -eq 1 ]] && echo B

# === arith5_min__m12b ===
n=7
[[ n -eq 7 ]] && echo F

# === arith5_min__m12c ===
n=7
[[ $((n + 1)) == 8 ]] && echo D

# === arith5_min__m12d ===
n=7
if [[ $n -gt 3 && $n -lt 9 ]]; then echo B; fi

# === arith5_min__m12e ===
n=7
if [[ $((n + 1)) == 8 ]]; then echo D; fi

# === arith5_min__m12f ===
n=7
if [[ n -eq 7 ]]; then echo F; fi

# === arith5_min__m12g ===
n=7
if [[ $n -eq 7 ]] && echo G; then :; fi

# === arith5_min__m12h ===
n=7
[[ $n -eq 7 ]] && echo H

# === arith5_min__m15a ===
for ((j = 0; ; j++)); do
    if (( j == 2 )); then break; fi
done
echo "j=$j"

# === arith5_min__m15b ===
for ((j = 0; j < 5; j++)); do
    if (( j == 2 )); then break; fi
done
echo "j=$j"

# === arith5_min__m15c ===
for ((i = 0; i < 3; i++)); do
  for ((j = 0; j < 3; j++)); do :; done
done
echo "j=$j"

# === arith5_min__m15d ===
for ((;;)); do
    for ((j = 0; ; j++)); do
        if (( j == 2 )); then break 2; fi
    done
done
echo "j=$j"

# === arith5_min__m15e ===
for i in 0 1; do
  for j in 0 1; do :; done
  for k in 5 6; do :; done
done
echo "k=$k"

# === arith5_min__m15f ===
for i in 0 1; do
  for ((j = 0; j < 3; j++)); do :; done
done
echo "j=$j"

# === arith5_min__m15g ===
for ((i = 0; i < 2; i++)); do
  j=7
done
echo "j=$j i=$i"

# === arith6__d01_state_machine ===
#!/bin/bash
state=0
transitions=(1 2 0 3 1 2 2 0)
step() {
    local in=$1
    case $state in
        0) (( in > 1 )) && state=1 || state=0 ;;
        1) state=$(( (state + in) % 4 )) ;;
        2) state=$(( in * 2 )) ;;
        *) state=0 ;;
    esac
}
for t in "${transitions[@]}"; do
    step "$t"
    echo "in=$t state=$state"
done
echo "final=$state"

# === arith6__d02_counter_across_fns ===
#!/bin/bash
ok=0
fail=0
record() {
    if [ "$1" -eq 0 ]; then
        ((ok++))
    else
        ((fail += $1))
    fi
}
check() { return $(( $1 % 3 )); }
for n in 3 4 5 6 7 9 10; do
    check "$n"
    record $?
done
echo "ok=$ok fail=$fail"

# === arith6__d03_abs_min_max_clamp ===
#!/bin/bash
abs() { local v=$1; (( v < 0 )) && v=$(( -v )); REPLY=$v; }
min() { (( $1 < $2 )) && REPLY=$1 || REPLY=$2; }
max() { if (( $1 > $2 )); then REPLY=$1; else REPLY=$2; fi; }
clamp() {
    local v=$1 lo=$2 hi=$3
    (( v < lo )) && v=$lo
    (( v > hi )) && v=$hi
    REPLY=$v
}
for v in -15 -1 0 7 42; do
    abs "$v"; a=$REPLY
    clamp "$v" 0 10; c=$REPLY
    min "$a" 20; m=$REPLY
    max "$c" 3; x=$REPLY
    echo "v=$v abs=$a clamp=$c min=$m max=$x"
done

# === arith6__d04_modpow ===
#!/bin/bash
modpow() {
    local base=$1 exp=$2 mod=$3 result=1
    base=$(( base % mod ))
    while (( exp > 0 )); do
        if (( exp & 1 )); then
            result=$(( result * base % mod ))
        fi
        base=$(( base * base % mod ))
        exp=$(( exp >> 1 ))
    done
    echo "$result"
}
echo "2^10 mod 1000 = $(modpow 2 10 1000)"
echo "3^200 mod 1009 = $(modpow 3 200 1009)"
echo "7^0 mod 13 = $(modpow 7 0 13)"
echo "12345^67 mod 99991 = $(modpow 12345 67 99991)"

# === arith6__d05_isqrt_newton ===
#!/bin/bash
isqrt() {
    local n=$1
    if (( n < 2 )); then
        echo "$n"
        return
    fi
    local x=$n y=$(( (n + 1) / 2 ))
    while (( y < x )); do
        x=$y
        y=$(( (x + n / x) / 2 ))
    done
    echo "$x"
}
for n in 0 1 2 15 16 17 1000000 99999999; do
    printf 'isqrt(%d)=%d\n' "$n" "$(isqrt "$n")"
done

# === arith6__d06_percent_format ===
#!/bin/bash
hits=37
total=120
pct100=$(( hits * 10000 / total ))
printf 'hits: %d of %d\n' "$hits" "$total"
printf 'pct: %d.%02d%%\n' $(( pct100 / 100 )) $(( pct100 % 100 ))
printf 'rounded: %d%%\n' $(( (hits * 100 + total / 2) / total ))
bar=$(( hits * 20 / total ))
printf '[%-20s]\n' "$(printf '#%.0s' $(seq 1 $bar))"

# === arith6__d07_fixed_point ===
#!/bin/bash
prices=(199 5 1050 0 7)
sum=0
for p in "${prices[@]}"; do
    sum=$(( sum + p ))
    printf '%6d | %4d.%02d | %-6s|\n' "$p" $(( p / 100 )) $(( p % 100 )) "$p"
done
printf 'total: $%d.%02d\n' $(( sum / 100 )) $(( sum % 100 ))
printf '%05d %+d %x %o\n' 42 42 255 8

# === arith6__d08_wc_numbers ===
#!/bin/bash
f=$(mktemp)
for i in $(seq 1 12); do echo "line $i words here"; done > "$f"
lines=$(wc -l < "$f")
words=$(wc -w < "$f")
half=$(( lines / 2 ))
echo "lines=$lines words=$words half=$half"
if (( words > lines * 3 )); then echo "dense"; else echo "sparse"; fi
rm -f "$f"

# === arith6__d09_seq_bound_fn ===
#!/bin/bash
count_items() { echo 4; }
limit() { local n; n=$(count_items); echo $(( n * 2 - 1 )); }
for i in $(seq 1 "$(limit)"); do
    printf '%s ' "$i"
done
echo
total=0
for j in $(seq 10 -3 1); do
    total=$(( total + j ))
done
echo "total=$total"

# === arith6__d10_regex_numeric ===
#!/bin/bash
for v in 42 -17 +3 3.14 abc 007 "" "1 2" 0x1F; do
    if [[ $v =~ ^[+-]?[0-9]+$ ]]; then
        echo "'$v' int $(( v + 0 ))" 2>/dev/null || echo "'$v' arith-error"
    else
        echo "'$v' not-int"
    fi
done

# === arith6__d11_case_numeric ===
#!/bin/bash
classify() {
    case $1 in
        '') echo empty ;;
        -[0-9]*) echo "negative $(( $1 * -1 ))" ;;
        *[!0-9]*) echo "junk" ;;
        0?*) echo "leading-zero $(( 10#$1 ))" ;;
        *) echo "plain $(( $1 * 2 ))" ;;
    esac
}
for v in "" -5 12 abc 007 0 99; do
    classify "$v"
done

# === arith6__d12_assign_in_branch ===
#!/bin/bash
mode=${1:-fast}
if [[ $mode == fast ]]; then
    base=10
    mult=3
fi
echo "base+1=$(( base + 1 ))"
echo "mult*2=$(( mult * 2 ))"
for k in 1 2; do
    if (( k == 2 )); then
        last=$(( k * 100 ))
    fi
done
echo "last=$(( last + 1 ))"

# === arith6__d13_loop_first_assign ===
#!/bin/bash
nums="4 9 16 25"
for n in $nums; do
    root=$n
    (( root = root * 0 + 1 ))
done
echo "root=$root"
sum=0
for n in $nums; do
    sq=$(( n * n ))
    sum=$(( sum + sq ))
done
echo "sq=$sq sum=$sum"

# === arith6__d14_bound_from_fn_while ===
#!/bin/bash
depth() { echo $(( $1 / 3 )); }
i=0
while (( i < $(depth 30) )); do
    echo "i=$i"
    (( i++ ))
done
n=$(depth 100)
until (( n <= 0 )); do
    n=$(( n - 10 ))
done
echo "n=$n i=$i"

# === arith6__d15_unset_vars_arith ===
#!/bin/bash
echo "a=$(( undefined_var + 3 ))"
echo "b=$(( undefined_var * 2 ))"
unset maybe
echo "c=$(( ${maybe:-7} + 1 ))"
x=
echo "d=$(( x ))"
(( y = 5 ))
echo "y=$y"
echo "e=$(( y++ + ++y ))"
echo "y=$y"

# === arith6__d16_whitespace_and_plus ===
#!/bin/bash
x=" 5 "
echo "a=$(( x + 1 ))"
y="+8"
echo "b=$(( y * 2 ))"
z="-0"
echo "c=$(( z - 1 ))"
w="0x10"
echo "d=$(( w + 1 ))"
if [ "$x" -eq 5 ]; then echo "test ok"; fi
if [ "$y" -eq 8 ]; then echo "plus test ok"; fi

# === arith6__d17_compound_ops ===
#!/bin/bash
x=3
(( x <<= 2 ))
echo "x=$x"
(( x |= 1 ))
echo "x=$x"
(( x ^= 6 ))
echo "x=$x"
(( x %= 7 ))
echo "x=$x"
(( x -= 10 ))
echo "x=$x"
(( x *= -3 ))
echo "x=$x"
(( x >>= 1 ))
echo "x=$x"
x=$(( x / 2 ))
echo "x=$x"

# === arith6__d18_base_literals ===
#!/bin/bash
echo "$((16#ff)) $((8#17)) $((2#1011)) $((36#zz))"
echo "$((0x1F + 010)) $((0b101))"
hex=1A
echo "$((16#$hex + 1))"
oct=017
echo "$((8#$oct)) $((10#$oct))"

# === arith6__d19_counts_array_idx ===
#!/bin/bash
counts=(0 0 0)
for n in 1 2 3 4 5 6 7 8; do
    counts[$(( n % 3 ))]=$(( counts[n % 3] + n ))
done
echo "${counts[@]}"
declare -a hist
for n in 5 5 2 9 5; do
    (( hist[n]++ ))
done
echo "5 seen ${hist[5]} times, 2 seen ${hist[2]}"

# === arith6__d20_expr_command ===
#!/bin/bash
a=7; b=3
expr $a + $b
expr $a \* $b
expr $a - $a
r=$?
echo "status=$r"
n=$(expr $a / $b)
echo "q=$n"
expr 10 % 4
echo "len=$(expr length "hello world")"

# === arith6__d21_cmdsub_arith ===
#!/bin/bash
echo "$(( $(echo 3) * $(echo 4) + 1 ))"
v=$(( $(printf '%d' 10) / 3 ))
echo "v=$v"
total=$(( $(printf '5\n6\n' | wc -l) * 10 ))
echo "total=$total"

# === arith6__d22_fn_arith_args ===
#!/bin/bash
mul() { echo $(( $1 * $2 )); }
add() { echo $(( $1 + $2 )); }
clamp_neg() { echo $(( $1 < 0 ? 0 : $1 )); }
echo "$(add $(mul 2 3) 4)"
echo "$(clamp_neg $(add -10 3))"
echo "$(clamp_neg $(add -1 3))"
echo "$(mul "$(add 1 1)" "$(add 2 2)")"

# === arith6__d23_let_status_chain ===
#!/bin/bash
count=0
bump() { let "count += $1"; }
bump 0 && echo "zero bump ok" || echo "zero bump status=$?"
bump 2 && echo "two bump ok"
let "count = count * 5" || echo "nope"
echo "count=$count"
let count-- ; echo "after dec status=$? count=$count"

# === arith6__d24_fixed_decimal_ops ===
#!/bin/bash
to_cents() {
    local whole=${1%%.*} frac=${1#*.}
    frac=${frac}00
    frac=${frac:0:2}
    REPLY=$(( whole * 100 + 10#$frac ))
}
to_cents "12.5"; a=$REPLY
to_cents "0.07"; b=$REPLY
to_cents "3"; c=$REPLY
total=$(( a + b + c ))
printf 'a=%d b=%d c=%d\n' "$a" "$b" "$c"
printf 'total=%d.%02d\n' $(( total / 100 )) $(( total % 100 ))

# === arith6__d25_break_n_bounds ===
#!/bin/bash
limit() { echo 5; }
for ((i = 10; i > 0; i -= 3)); do
    for ((j = 0; j < $(limit); j++)); do
        if (( j * i > 12 )); then
            echo "break outer at i=$i j=$j"
            break 2
        fi
        (( j == 2 )) && continue
        echo "i=$i j=$j"
    done
done
echo "done i=$i"

# === arith6__d26_ternary_max_fn ===
#!/bin/bash
max_of() {
    local -i best=$1; shift
    for v in "$@"; do
        best=$(( v > best ? v : best ))
    done
    echo "$best"
}
echo "max=$(max_of 3 9 -2 7)"
echo "max=$(max_of -5 -9 -2)"
echo "max=$(max_of 0)"

# === arith6_min__m03_empty_var_arith2 ===
x=
y=$((x + 1))
echo "$y"

# === arith6_min__m04_or_assign_status ===
x=3
(( x |= 1 ))

# === arith7__e01_mean_median_int ===
#!/bin/bash
data=(7 3 9 1 4 12 8)
sorted=($(printf '%s\n' "${data[@]}" | sort -n))
n=${#sorted[@]}
sum=0
for x in "${data[@]}"; do sum=$((sum + x)); done
echo "n=$n sum=$sum mean=$((sum / n)) rem=$((sum % n))"
if (( n % 2 )); then
  median=${sorted[n/2]}
else
  median=$(( (sorted[n/2-1] + sorted[n/2]) / 2 ))
fi
echo "median=$median"

# === arith7__e02_mode_counts ===
#!/bin/bash
values="2 3 3 5 2 3 8 5"
declare -A count
for v in $values; do
  count[$v]=$(( ${count[$v]:-0} + 1 ))
done
best=0; mode=
for k in "${!count[@]}"; do
  c=${count[$k]}
  if (( c > best )); then best=$c; mode=$k; fi
done
echo "mode=$mode times=$best"

# === arith7__e03_thousands_sep ===
#!/bin/bash
commas() {
  local n=$1 out="" neg=""
  if (( n < 0 )); then neg="-"; n=$(( -n )); fi
  while (( n >= 1000 )); do
    out=$(printf ',%03d' $(( n % 1000 )))$out
    n=$(( n / 1000 ))
  done
  echo "$neg$n$out"
}
for v in 0 999 1000 12345 -987654 1234567890; do
  echo "$v -> $(commas "$v")"
done

# === arith7__e04_pad_columns ===
#!/bin/bash
width=8
for n in 5 42 -17 1024; do
  s=$n
  pad=$(( width - ${#s} ))
  line=""
  for (( i = 0; i < pad; i++ )); do line+=" "; done
  echo "[${line}${s}]"
done
zeros=$(printf '%06d' 37)
echo "zeros=$zeros"
echo "padded=$(printf '%-6s|' 37)"

# === arith7__e05_lcg_sim ===
#!/bin/bash
seed=12345
next_rand() {
  seed=$(( (seed * 1103515245 + 12345) & 0x7fffffff ))
  echo $(( seed % 100 ))
}
hits=0
for i in $(seq 1 20); do
  r=$(next_rand)
  if (( r < 30 )); then hits=$((hits + 1)); fi
  printf '%2d:%3d ' "$i" "$r"
  (( i % 5 == 0 )) && echo
done
echo "hits=$hits seed=$seed"

# === arith7__e06_lcg_inline ===
#!/bin/bash
state=42
rolls=()
for ((i = 0; i < 10; i++)); do
  state=$(( (state * 6364136223 % 2147483647 + 1) ))
  rolls+=( $(( state % 6 + 1 )) )
done
echo "${rolls[*]}"
total=0
for r in "${rolls[@]}"; do total=$(( total + r )); done
echo "total=$total state=$state"

# === arith7__e07_bitcount_helper ===
#!/bin/bash
popcount() {
  local x=$1 c=0
  while (( x != 0 )); do
    (( c += x & 1 ))
    (( x >>= 1 ))
  done
  echo "$c"
}
for v in 0 1 7 255 1023 4096; do
  echo "popcount($v)=$(popcount "$v")"
done

# === arith7__e08_bit_flags ===
#!/bin/bash
READ=4; WRITE=2; EXEC=1
perm=0
perm=$(( perm | READ | EXEC ))
echo "perm=$perm"
if (( perm & WRITE )); then echo "writable"; else echo "read-only"; fi
perm=$(( perm ^ EXEC ))
echo "toggled=$perm"
perm=$(( perm & ~READ ))
echo "cleared=$perm"
printf 'bin=%s\n' "$(echo "obase=2; $perm" | bc 2>/dev/null || echo n/a)"
for bit in 0 1 2 3; do
  echo -n $(( (13 >> bit) & 1 ))
done
echo

# === arith7__e09_parse_size_units ===
#!/bin/bash
to_bytes() {
  local v=$1
  case $v in
    *kb) echo $(( ${v%kb} * 1024 )) ;;
    *mb) echo $(( ${v%mb} * 1024 * 1024 )) ;;
    *[0-9]) echo "$v" ;;
    *) echo "bad:$v" ;;
  esac
}
for s in 12kb 3mb 512 7gb; do
  echo "$s => $(to_bytes "$s")"
done

# === arith7__e10_parse_decimal ===
#!/bin/bash
parse() {
  local s=$1
  if [[ $s =~ ^([0-9]+)\.([0-9]+)$ ]]; then
    whole=${BASH_REMATCH[1]}; frac=${BASH_REMATCH[2]}
    echo "int=$whole frac=$frac scaled=$(( whole * 10 + 10#${frac:0:1} ))"
  elif [[ $s =~ ^[0-9]+$ ]]; then
    echo "int=$s"
  else
    echo "invalid '$s'"
  fi
}
parse 3.5
parse 42
parse 7.25
parse abc

# === arith7__e11_counter_nested_fn ===
#!/bin/bash
count=0
bump() { count=$(( count + $1 )); }
walk() {
  local depth=$1
  if (( depth == 0 )); then bump 1; return; fi
  walk $(( depth - 1 ))
  bump 10
  walk $(( depth - 1 ))
}
walk 3
echo "count=$count"
for i in 1 2 3; do bump "$i"; done
echo "after loop count=$count"

# === arith7__e13_text_then_num ===
#!/bin/bash
v=abc
echo "v=$v"
v=$(( 5 * 3 ))
echo "v=$v"
v=$v.5
echo "v=$v"
w=10
w+=5
echo "w=$w"
(( w += 2 ))
echo "w=$w"
w=$w"0"
echo "w=$w"
echo "sum=$(( w + 1 ))"

# === arith7__e14_text_num_compare ===
#!/bin/bash
a="10"; b="9"
if [[ $a > $b ]]; then echo "str: 10 > 9"; else echo "str: 10 <= 9"; fi
if (( a > b )); then echo "num: 10 > 9"; else echo "num: 10 <= 9"; fi
x="0x1F"
echo "hex=$(( x ))" 2>/dev/null || echo "no hex"
y="010"
echo "oct=$(( 10#$y ))"
echo "plain=$(( y + 1 ))"
z=" 7 "
echo "z=$(( ${z// /} * 2 ))"

# === arith7__e15_avg_rounding ===
#!/bin/bash
avg_round() {
  local total=$1 count=$2
  echo $(( (total * 2 + count) / (2 * count) ))
}
avg_floor() { echo $(( $1 / $2 )); }
scores=(91 78 85 60 99 73)
t=0
for s in "${scores[@]}"; do t=$((t + s)); done
echo "floor=$(avg_floor $t ${#scores[@]}) round=$(avg_round $t ${#scores[@]})"
neg=-7
echo "neg/2=$(( neg / 2 )) neg%2=$(( neg % 2 )) rounding=$(avg_round -7 2)"

# === arith7__e16_stats_stddev_int ===
#!/bin/bash
nums=(2 4 4 4 5 5 7 9)
n=${#nums[@]}
sum=0
for x in "${nums[@]}"; do (( sum += x )); done
mean=$(( sum / n ))
sq=0
for x in "${nums[@]}"; do
  d=$(( x - mean ))
  (( sq += d * d ))
done
var=$(( sq / n ))
sd=0
while (( (sd + 1) * (sd + 1) <= var )); do (( sd++ )); done
echo "mean=$mean var=$var sd~=$sd"

# === arith7__e17_fixed_seed_shuffle ===
#!/bin/bash
rand_state=7
rnd() {
  rand_state=$(( (rand_state * 75 + 74) % 65537 ))
  RET=$rand_state
}
deck=(A B C D E F G H)
for (( i = ${#deck[@]} - 1; i > 0; i-- )); do
  rnd
  j=$(( RET % (i + 1) ))
  tmp=${deck[i]}; deck[i]=${deck[j]}; deck[j]=$tmp
done
echo "${deck[*]}"

# === arith7__e18_base_convert_fn ===
#!/bin/bash
to_base() {
  local n=$1 b=$2 digits=0123456789ABCDEF out=""
  if (( n == 0 )); then echo 0; return; fi
  while (( n > 0 )); do
    out=${digits:n % b:1}$out
    n=$(( n / b ))
  done
  echo "$out"
}
echo "$(to_base 255 16) $(to_base 255 2) $(to_base 8 8) $(to_base 0 7) $(to_base 1000 36)"

# === arith7__e19_overflow_wrap ===
#!/bin/bash
x=9223372036854775807
echo "max=$x"
y=$(( x + 1 ))
echo "wrap=$y"
z=$(( 1 << 62 ))
echo "shl=$z"
echo "mul=$(( 3037000500 * 3037000500 ))"
echo "neg=$(( -9223372036854775807 - 1 ))"

# === arith7__e20_nested_arith_subst ===
#!/bin/bash
get() { echo $(( $1 * 2 )); }
v=$(( $(get 3) + $(get $(get 2)) ))
echo "v=$v"
arr=(10 20 30)
idx=1
echo "elem=$(( arr[idx] + arr[idx+1] ))"
echo "cnt=$(( ${#arr[@]} * 100 + ${#arr[0]} ))"

# === arith7__e21_ternary_chain_float_free ===
#!/bin/bash
classify() {
  local n=$1
  echo $(( n < 0 ? -1 : n == 0 ? 0 : 1 ))
}
for v in -5 0 12; do echo "$v:$(classify $v)"; done
clamp() { local v=$1 lo=$2 hi=$3; (( v < lo )) && v=$lo; (( v > hi )) && v=$hi; echo "$v"; }
echo "$(clamp 15 0 10) $(clamp -3 0 10) $(clamp 4 0 10)"

# === arith7__e22_read_numbers_stats ===
#!/bin/bash
min= max= total=0 count=0
while read -r v unit; do
  [[ -z $v ]] && continue
  if [[ -z $min ]] || (( v < min )); then min=$v; fi
  if [[ -z $max ]] || (( v > max )); then max=$v; fi
  total=$(( total + v ))
  count=$(( count + 1 ))
done <<'DATA'
15 kb
-3 kb

40 mb
8 kb
DATA
echo "count=$count min=$min max=$max total=$total avg=$(( total / count ))"

# === arith7__e23_gcd_fraction ===
#!/bin/bash
gcd() { local a=$1 b=$2 t; while (( b )); do t=$(( a % b )); a=$b; b=$t; done; echo "$a"; }
simplify() {
  local n=$1 d=$2 g
  g=$(gcd "$n" "$d")
  n=$(( n / g )); d=$(( d / g ))
  if (( d < 0 )); then n=$(( -n )); d=$(( -d )); fi
  echo "$n/$d"
}
simplify 84 -36
simplify 0 5
simplify 13 1
simplify -10 4

# === arith7__m12t_min_no_fn_mod ===
#!/bin/bash
i=0
f() { echo "$i"; }
i=1
f
echo "i=$i"

# === arith7__m12u_min_fn_reads ===
#!/bin/bash
i=0
f() { echo "in f: $i"; }
i=1
f

# === arith8__f01_expr_legacy_counter ===
#!/bin/bash
i=0
total=0
while [ "$i" -lt 6 ]; do
  i=$(expr $i + 1)
  if [ $(expr $i % 2) -eq 0 ]; then
    total=$(expr $total + $i \* 3)
  fi
done
echo "i=$i total=$total"

# === arith8__f02_let_heavy ===
#!/bin/bash
let i=0
let "sum = 0"
for w in 4 7 9; do
  let sum+=w
  let i++
done
let "prod = sum * i"
echo "$i $sum $prod"
let "sum -= 2" "sum *= 2"
echo "$sum"

# === arith8__f03_dparen_mixed_test ===
#!/bin/bash
n=10
for ((k=0; k<n; k+=3)); do
  if [ "$k" -gt 3 ] && (( k < 9 )); then
    echo "mid $k"
  elif (( k >= 9 )); then
    echo "late $k"
  else
    echo "early $k"
  fi
done

# === arith8__f04_dollar_bracket_chain ===
#!/bin/bash
a=5
b=$[ a * 2 + 1 ]
c=$[b - a]
echo "$a $b $c $[ (a + b) * c ]"
arr=(1 2 3)
echo "$[ arr[1] + arr[2] ]"

# === arith8__f05_declare_i_string_eval ===
#!/bin/bash
declare -i n
n="3+4"
echo "$n"
n+=5
echo "$n"
declare -i m=n*2
echo "$m"
m=m/3
echo "$m"

# === arith8__f06_declare_ia_array ===
#!/bin/bash
declare -ia nums=(1+1 2*3 10/4)
nums[3]="7-2"
nums+=(4*4)
for x in "${nums[@]}"; do echo -n "$x "; done
echo
echo "${#nums[@]} ${nums[-1]}"

# === arith8__f07_post_incr_status ===
#!/bin/bash
x=0
(( x++ ))
echo "status1=$? x=$x"
(( x++ )) || echo "zero-status-branch"
echo "x=$x"
y=$(( x++ ))
echo "y=$y x=$x"
z=$(( ++x ))
echo "z=$z x=$x"

# === arith8__f08_chained_assign_expr ===
#!/bin/bash
(( a = b = 5 ))
echo "$a $b"
(( c = d += 2 ))
echo "$c $d"
if (( (e = a * 3) > 10 )); then echo "e=$e big"; fi
echo "e now $e"

# === arith8__f09_pipeline_subshell_sum ===
#!/bin/bash
sum=0
printf '%s\n' 4 5 6 | while read -r n; do
  sum=$((sum + n))
done
echo "pipe sum=$sum"
count=0
for n in 4 5 6; do ((count+=n)); done
echo "loop count=$count"

# === arith8__f10_positional_numbers ===
#!/bin/bash
calc() {
  local acc=0
  for v in "$@"; do
    acc=$(( acc + v ))
  done
  echo $acc
}
set -- 3 4 5
echo "sum=$(calc "$@")"
shift
echo "after shift: $(( $1 * $2 ))"
echo "rest: $(calc "$@")"
echo "count=$(( $# + 1 ))"

# === arith8__f11_while_postdec_guard ===
#!/bin/bash
n=4
while (( n-- > 0 )); do
  printf 'tick %d\n' "$n"
done
echo "final n=$n"
until (( n >= 3 )); do (( n += 1 )); done
echo "n=$n"

# === arith8__f12_func_return_arith ===
#!/bin/bash
square() { return $(( $1 * $1 )); }
square 7
r=$?
echo "r=$r"
square 20
echo "r=$? "
half() { echo $(( $1 / 2 )); }
v=$(half 9)
(( v == 4 )) && echo "half ok $v"

# === arith8__f13_cmdsub_counter_lost ===
#!/bin/bash
count=0
out=$(for i in 1 2 3; do count=$((count+1)); echo x; done)
echo "count=$count"
echo "$out" | wc -l
(( count += 10 ))
echo "count=$count"

# === arith8__f14_expr_cmp_status ===
#!/bin/bash
a=3; b=10
expr $a \< $b
echo "lt=$?"
expr $a = $b
echo "eq=$?"
expr $a \* $b
expr $b / $a
expr $b % $a
expr length "hello world"

# === arith8__f15_string_length_math ===
#!/bin/bash
s="abcdefg"
n=$(( ${#s} * 2 ))
echo "$n"
m=$(expr ${#s} - 3)
echo "$m"
if [ ${#s} -gt 5 ] && (( ${#s} % 2 == 1 )); then
  echo "odd long"
fi

# === arith8__f16_array_index_loop_arith ===
#!/bin/bash
arr=()
for ((i=0; i<4; i++)); do
  arr[i*2]=$((i*i))
done
echo "${!arr[@]}"
echo "${arr[@]}"
echo "${#arr[@]}"
let "last = ${#arr[@]} - 1"
echo "${arr[last]}"

# === arith8__f17_read_numbers_index ===
#!/bin/bash
read -r -a nums <<< "12 7 30 2"
best=0
for idx in "${!nums[@]}"; do
  if (( nums[idx] > nums[best] )); then best=$idx; fi
done
echo "best index=$best value=$(( nums[best] ))"
[ "${nums[1]}" -lt "${nums[0]}" ] && echo "7 < 12"

# === arith8__f18_mixed_string_numeric_cmp ===
#!/bin/bash
a="10"; b="9"
if [[ $a > $b ]]; then echo "str gt"; fi
if [ "$a" -gt "$b" ]; then echo "num gt"; fi
if (( a > b )); then echo "arith gt"; fi
x="abc"
(( x == 0 )) && echo "abc is zero"
echo "done"

# === arith8__f19_base_literals_printf ===
#!/bin/bash
echo $((010)) $((0x1F)) $((2#101)) $((8#17)) $((036))
printf '%d %d\n' 0x10 010
printf '%d\n' "'A"
v=$((16#ff))
printf 'v=%d hex=%x oct=%o\n' "$v" "$v" "$v"

# === arith8__f20_ternary_fn_nested ===
#!/bin/bash
pick() { echo $(( $1 > $2 ? $1 : $2 )); }
m=$(pick 4 9)
n=$(pick $m 6)
echo "m=$m n=$n"
echo $(( n > 5 ? (n - 5) * 2 : -1 ))

# === arith8__f21_heredoc_arith_multiline ===
#!/bin/bash
w=3
h=4
cat <<END
area: $(( w *
  h ))
perim: $((2 * (w + h)))
END

# === arith8__f22_let_status_loop ===
#!/bin/bash
n=5
let "n = n - 1" && echo "a $n"
let "n = n - 4" || echo "b $n"
let "0" ; echo "let0=$?"
let "n" ; echo "letn=$?"
let "z = 2 * 0" ; echo "z=$z st=$?"

# === arith8__f23_local_int_accum ===
#!/bin/bash
tally() {
  local -i total=0 k
  for k in "$@"; do
    total+=k
    total+=$(( k * 10 ))
  done
  echo "$total"
}
t=$(tally 1 2 3)
echo "t=$t"
echo "k=${k-unset}"

# === arith8__f24_counter_in_case ===
#!/bin/bash
hits=0 misses=0
for w in apple 42 pear 7 kiwi; do
  case $w in
    [0-9]*) hits=$((hits + 1)) ;;
    *) misses=$((misses + 1)) ;;
  esac
done
echo "hits=$hits misses=$misses"
score=$(( hits * 100 + misses ))
echo "score=$score"

# === arith9__g01_unary_prec ===
#!/bin/bash
x=-3
echo $(( -x * 2 )) $(( - -x )) $(( +x )) $(( !x )) $(( !0 ))
echo $(( ~x )) $(( -~x )) $(( ~-x ))

# === arith9__g02_pow_assoc ===
#!/bin/bash
echo $(( 2 ** 3 ** 2 ))
echo $(( -2 ** 2 ))
echo $(( (-2) ** 3 ))
b=3; e=4
echo $(( b ** e - 1 ))

# === arith9__g03_bitwise_prec ===
#!/bin/bash
echo $(( 5 & 3 | 8 ^ 1 ))
echo $(( 1 | 2 & 3 ))
echo $(( 1 << 2 + 1 ))
echo $(( 16 >> 1 << 2 ))
echo $(( 6 ^ 3 & 5 ))

# === arith9__g04_chain_compare ===
#!/bin/bash
echo $(( 1 < 2 < 3 ))
echo $(( 3 > 2 > 1 ))
echo $(( 1 == 1 == 1 ))
echo $(( 2 + 3 == 5 && 4 != 4 || 7 >= 7 ))

# === arith9__g05_comma_op ===
#!/bin/bash
(( a = 1, b = 2 ))
echo "a=$a b=$b"
v=$(( a = 5, a * 2 ))
echo "v=$v a=$a"
for (( i = 0, j = 10; i < j; i += 3, j -= 3 )); do
  echo "i=$i j=$j"
done

# === arith9__g06_ternary_assign ===
#!/bin/bash
c=1
(( x = c ? 10 : 20 ))
echo "x=$x"
c=0
(( y = c ? 10 : 20 ))
echo "y=$y"
z=$(( c ? 1 : c + 5 ))
echo "z=$z"

# === arith9__g07_default_arith ===
#!/bin/bash
unset n
echo "${n:-$(( 3 * 4 ))}"
m=0
echo "${m:-$((7 + 1))}"
echo "${n:=$((2 + 2))} $n"

# === arith9__g08_test_arith_expansion ===
#!/bin/bash
a=3
if [ $((a * 2)) -eq 6 ]; then echo "six"; fi
if [ "$((a + 1))" = "4" ]; then echo "four"; fi
[ $(( a % 2 )) -eq 1 ] && echo "odd"
[[ $(( a << 2 )) -gt 10 ]] && echo "big"

# === arith9__g09_div_guard ===
#!/bin/bash
for pair in "10 2" "7 0" "9 -4"; do
  set -- $pair
  n=$1; d=$2
  if (( d != 0 )); then
    echo "$n/$d=$(( n / d )) r=$(( n % d ))"
  else
    echo "skip $n/0"
  fi
done

# === arith9__g10_cmdsub_in_arith ===
#!/bin/bash
echo "lines: $(( $(printf 'a\nb\nc\n' | wc -l) + 1 ))"
n=$(( $(echo 4) * $(echo 5) ))
echo "n=$n"
if (( $(printf 7) > 6 )); then echo "gt6"; fi

# === arith9__g11_shift_args ===
#!/bin/bash
set -- a b c d e f
k=2
shift $(( k ))
echo "$1 $#"
shift $(( $# - 2 ))
echo "$* $#"

# === arith9__g12_seq_head_args ===
#!/bin/bash
n=4
seq 1 $(( n * 2 )) | head -n $(( n - 1 ))
for i in $(seq 0 $((n - 2))); do echo -n "$i,"; done; echo

# === arith9__g13_arith_index_default ===
#!/bin/bash
arr=(alpha beta gamma delta)
i=1
echo "${arr[$((i + 1))]} ${arr[i-1]} ${arr[ i*3 - 3 ]}"
echo "${arr[$(( ${#arr[@]} - 1 ))]}"

# === arith9__g14_dec_base_leading0 ===
#!/bin/bash
for n in 08 09 010 0011; do
  echo "$(( 10#$n )) $(( 10#$n + 1 ))"
done
printf '%03d|%+d|% d\n' 7 5 3

# === arith9__g15_while_strlen_index ===
#!/bin/bash
s="a1b22c"
i=0; digits=0
while (( i < ${#s} )); do
  c=${s:i:1}
  case $c in
    [0-9]) digits=$(( digits + 1 )) ;;
  esac
  i=$(( i + 1 ))
done
echo "digits=$digits len=${#s} last=$i"

# === arith9__g16_arith_status_pipeline ===
#!/bin/bash
x=0
(( x )) || echo "x false"
(( x + 1 )) && echo "x+1 true"
(( 0 )); echo "st=$?"
(( 2 > 1 )); echo "st=$?"
! (( x == 0 )) && echo "negated"

# === arith9__g17_infinite_for_break ===
#!/bin/bash
n=0
for (( ;; )); do
  n=$(( n + 3 ))
  (( n > 10 )) && break
done
echo "n=$n"

# === arith9__g18_local_arith_counter ===
#!/bin/bash
next_id() {
  local id=${1:-0}
  id=$(( id + 1 ))
  echo "$id"
}
a=$(next_id)
b=$(next_id "$a")
c=$(next_id "$b")
echo "$a $b $c"

# === arith9__g19_expr_colon_match ===
#!/bin/bash
v="file123.txt"
n=$(expr "$v" : '[a-z]*\([0-9]*\)')
echo "num=$n"
expr "$v" : '.*\.txt' 
echo "st=$?"
expr 12 : '[0-9]*'

# === arith9__g20_printf_arith_fmt ===
#!/bin/bash
total=$(( 1234 * 5 ))
printf '%d items at %5.1f\n' "$total" 3
printf '%-8d|%08.3f|\n' $(( total / 7 )) 2
printf '%x %o %X\n' $(( total )) $(( total )) $(( total ))

# === arith9__g21_neg_shift_div ===
#!/bin/bash
echo $(( -7 >> 1 )) $(( -8 >> 2 )) $(( -7 / 2 )) $(( -7 % 3 )) $(( 7 % -3 ))
x=-1
echo $(( x << 3 )) $(( x & 0xff ))

# === arith9__g22_inc_array_status ===
#!/bin/bash
declare -a hits
hits[0]=0; hits[2]=5
idx=2
(( hits[idx]++ ))
(( hits[1] += hits[2] * 2 ))
echo "${hits[*]}"
echo "st=$?"
(( hits[7] = 3 )) ; echo "${#hits[@]} ${hits[7]}"

# === arith9__g23_let_assign_forms ===
#!/bin/bash
let x=0x10 y=010 z=2#11
echo "$x $y $z"
let "w = x + y" "v = w / 4"
echo "$w $v"
let x++ y--
echo "$x $y"

# === arith9__g24_arith_eq_empty ===
#!/bin/bash
e=""
(( e == 0 )) && echo "empty is 0"
echo "$(( e + 5 ))"
if [ -z "$e" ] || (( e > 3 )); then echo "guard ok"; fi

# === arith9__h01_assign_unary ===
#!/bin/bash
x=-3
y=$(( -x ))
z=$(( ~x ))
w=$(( !x ))
echo "$y $z $w"

# === arith9__h02_assign_shift_neg ===
#!/bin/bash
a=-9
b=$(( a >> 2 ))
c=$(( a << 1 ))
d=$(( a / 4 ))
e=$(( a % 4 ))
echo "$b $c $d $e"

# === arith9__h03_assign_bitops ===
#!/bin/bash
m=12
n=10
and=$(( m & n ))
or=$(( m | n ))
xor=$(( m ^ n ))
echo "$and $or $xor"

# === arith9__h04_assign_compare_val ===
#!/bin/bash
a=4
r=$(( a > 3 ))
s=$(( a == 5 ))
t=$(( a != 5 && a < 10 ))
echo "$r $s $t"

# === arith9__h05_assign_ternary_nested ===
#!/bin/bash
v=7
k=$(( v > 10 ? 3 : v > 5 ? 2 : 1 ))
echo "k=$k"

# === arith9__h06_assign_pow ===
#!/bin/bash
base=2
p=$(( base ** 10 ))
q=$(( base ** -0 ))
echo "$p $q"

# === arith9__h07_incr_prefix_val ===
#!/bin/bash
i=5
j=$(( ++i ))
k=$(( i-- ))
l=$(( --i ))
echo "$i $j $k $l"

# === arith9__h08_assign_comma ===
#!/bin/bash
p=$(( q = 4, q * q ))
echo "$p $q"

# === arith9__h09_assign_leading_zero_var ===
#!/bin/bash
n=007
m=$(( n + 1 ))
echo "$m"

# === arith9__h10_assign_plus_space ===
#!/bin/bash
a=+5
b=$(( a + +2 ))
c=$(( a - -2 ))
echo "$b $c"

# === arith9__h11_assign_hex_var ===
#!/bin/bash
h=0xff
o=$(( h + 1 ))
echo "$o"

# === arith9__h12_assign_string_num ===
#!/bin/bash
s="  42  "
t=$(( s + 1 ))
echo "$t"

# === arith9__h13_cond_dparen_bitwise ===
#!/bin/bash
flags=6
if (( flags & 2 )); then echo "b1"; fi
if (( flags & 1 )); then echo "b0"; else echo "no b0"; fi

# === arith9__h14_cond_neg_mod ===
#!/bin/bash
n=-4
if (( n % 2 == 0 )); then echo "even"; fi
if (( n < 0 && -n > 3 )); then echo "neg big"; fi

# === arith9__h15_let_assign_neg ===
#!/bin/bash
v=5
let "u = -v"
let "t = v << 2"
echo "$u $t"

# === arith9__h16_incr_array_elem_prefix ===
#!/bin/bash
c=(0 0 0)
i=1
r=$(( ++c[i] ))
echo "$r ${c[*]}"

# === arith9__h17_assign_cmd_arith_mixed ===
#!/bin/bash
f() { echo 3; }
x=$(( $(f) * 2 + 1 ))
echo $x

# === arith9__h18_loop_neg_step ===
#!/bin/bash
for (( i = 10; i > 0; i -= 4 )); do echo -n "$i "; done; echo
for (( i = -2; i <= 2; i++ )); do echo -n "$i "; done; echo

# === arith9__h19_while_decr_compound ===
#!/bin/bash
n=20
steps=0
while (( n > 1 )); do
  if (( n % 2 == 0 )); then (( n /= 2 )); else (( n = n * 3 + 1 )); fi
  (( steps++ ))
done
echo "steps=$steps n=$n"

# === arith9__h20_assign_bitshift_var ===
#!/bin/bash
bits=3
mask=$(( (1 << bits) - 1 ))
val=$(( 45 & mask ))
echo "mask=$mask val=$val"

# === arith9__h21_mod_assign_compound ===
#!/bin/bash
x=17
(( x %= 5 ))
y=$x
(( y <<= 3 ))
(( y |= 1 ))
(( y &= 0xf ))
echo "x=$x y=$y"

# === arith9__h22_neg_zero_compare ===
#!/bin/bash
z=-0
if (( z == 0 )); then echo "zero"; fi
w=$(( -0 ))
echo "w=$w"

# === arith9__h23_assign_div_trunc ===
#!/bin/bash
a=-7
b=$(( a / 2 ))
c=$(( 7 / -2 ))
d=$(( a % -2 ))
echo "$b $c $d"

# === arith9__h24_multi_assign_arith_line ===
#!/bin/bash
x=1 y=$((x+1)) z=$((y*y))
echo "$x $y $z"

# === arith9__m01_and_assign_min ===
#!/bin/bash
y=17
(( y &= 0xf ))
echo "y=$y"

# === arith9__m02_neg_zero_min ===
#!/bin/bash
w=$(( -0 ))
echo "w=$w"

# === arith9__m03_xor_assign ===
#!/bin/bash
y=17
(( y ^= 3 ))
echo "y=$y"

# === arith9__m04_shr_assign ===
#!/bin/bash
y=17
(( y >>= 2 ))
echo "y=$y"

# === arith9__m05_or_assign_min ===
#!/bin/bash
y=16
(( y |= 1 ))
echo "y=$y"

# === arith9__m06_and_assign_plain_var ===
#!/bin/bash
y=17
m=15
(( y &= m ))
echo "y=$y"

# === arith9__m07_and_assign_let ===
#!/bin/bash
y=17
let "y &= 0xf"
echo "y=$y"

# === arith9__m08_neg_zero_expr_var ===
#!/bin/bash
n=5
w=$(( 0 * -n ))
echo "w=$w"

# === arith9__m10_neg_zero_sub ===
#!/bin/bash
w=$(( 3 - 3 ))
x=$(( -3 + 3 ))
echo "w=$w x=$x"

# === arith9__m11_and_assign_in_loop ===
#!/bin/bash
v=255
for m in 15 3; do
  (( v &= m ))
done
echo "v=$v"

# === arith9__m12_and_assign_fn ===
#!/bin/bash
mask() { local v=$1; (( v &= 0x7 )); echo "$v"; }
mask 29

# === arith9__n01_neg_zero_bare ===
#!/bin/bash
w=$(( -0 ))
echo "[$w]"

# === arith9__n02_neg_zero_double ===
#!/bin/bash
w=$(( -00 ))
echo "[$w]"

# === arith9__n03_neg_zero_paren ===
#!/bin/bash
w=$(( -(0) ))
echo "[$w]"

# === arith9__n04_neg_one_plus ===
#!/bin/bash
w=$(( -1 + 1 ))
echo "[$w]"

# === arith9__n05_zero_minus ===
#!/bin/bash
w=$(( 0 - 0 ))
echo "[$w]"

# === arith9__n06_neg_zero_nospace ===
#!/bin/bash
w=$((-0))
echo "[$w]"

# === arith__a01_basic_arith ===
#!/bin/bash
a=7
b=3
echo $((a + b))
echo $((a - b))
echo $((a * b))
echo $((a / b))
echo $((a % b))
echo $(( a ** 2 ))

# === arith__a02_precedence ===
#!/bin/bash
x=2
y=3
z=4
echo $((x + y * z))
echo $(((x + y) * z))
echo $((x * y + z * 2 - 1))
echo $((10 - 4 - 3))
echo $((2 * 3 % 4))

# === arith__a03_negatives ===
#!/bin/bash
n=-7
echo $n
echo $((n))
echo $((-n))
echo $((n * -2))
echo $((0 - n))
echo $((n / 2))
echo $((n % 3))

# === arith__a04_div_mod_neg ===
#!/bin/bash
a=-17
b=5
echo "$((a / b)) $((a % b))"
echo "$((17 / -5)) $((17 % -5))"
echo "$((-17 / -5)) $((-17 % -5))"

# === arith__a05_dparen_stmt ===
#!/bin/bash
i=5
(( i = i * 2 ))
echo "$i"
(( i += 3 ))
echo "$i"
(( i -= 1 ))
(( i *= 2 ))
echo "$i"
(( i /= 3 ))
echo "$i"
(( i %= 4 ))
echo "$i"

# === arith__a06_incr_decr ===
#!/bin/bash
c=0
((c++))
((c++))
((++c))
echo "c=$c"
((c--))
((--c))
echo "c=$c"
echo $((c++))
echo "after=$c"
echo $((++c))

# === arith__a07_cond_dparen ===
#!/bin/bash
a=3
b=10
if (( a < b )); then
  echo "a less"
fi
if (( a >= b )); then
  echo "wrong"
else
  echo "a not >= b"
fi
if (( a == 3 && b != 4 )); then echo both; fi
if (( a > 5 || b > 5 )); then echo either; fi
if (( !(a > 5) )); then echo notbig; fi
(( a <= 3 )) && echo "le ok"
(( b > 100 )) || echo "not gt 100"

# === arith__a08_test_numeric ===
#!/bin/bash
x=5
y=10
if [ "$x" -lt "$y" ]; then echo lt; fi
if [ $x -eq 5 ]; then echo eq5; fi
if [ $x -ne $y ]; then echo ne; fi
if [ $x -le 5 ]; then echo le; fi
if [ $y -gt 20 ]; then echo wrong; else echo gt-no; fi
if [ $y -ge 10 ]; then echo ge; fi
if [[ $x -lt 3 ]]; then echo wrong; elif [[ $x -eq 5 ]]; then echo elif-ok; fi

# === arith__a09_let ===
#!/bin/bash
let "a = 4 + 5"
echo $a
let b=a*2
echo $b
let a+=1 b-=10
echo "$a $b"
let "c = a > b ? a : b"
echo $c
let x=0
echo "x=$x"

# === arith__a10_ternary ===
#!/bin/bash
a=4
b=9
echo $(( a > b ? a : b ))
echo $(( a < b ? a * 10 : b * 10 ))
m=$(( a == 4 ? 100 : 200 ))
echo "$m"

# === arith__a11_logic_ops ===
#!/bin/bash
t=1
f=0
echo $(( t && f ))
echo $(( t || f ))
echo $(( !t ))
echo $(( !f ))
echo $(( !(3 > 2) ))
echo $(( 5 > 3 && 2 > 1 ))
echo $(( 0 || 0 ))
echo $(( 2 & 6 ))
echo $(( 2 | 4 ))
echo $(( 6 ^ 3 ))
echo $(( ~5 ))
echo $(( 1 << 4 ))
echo $(( 64 >> 3 ))

# === arith__a12_text_numbers ===
#!/bin/bash
count=$(printf '%s\n' a b c d | wc -l)
echo "count=$count"
total=$((count * 2 + 1))
echo "total=$total"
n=$(echo "  42  " | tr -d ' ')
echo $((n + 8))
if (( n > 40 )); then echo big; fi

# === arith__a13_mixed_text ===
#!/bin/bash
name=bob
num=12
echo $((num + 1))
str="abc"
echo "${str}"
v=$((num * 3))
echo "$v"
x="0010"
echo $((x + 1))
y=" 7"
echo $((y * 2))

# === arith__a14_cfor_basic ===
#!/bin/bash
for ((i = 0; i < 5; i++)); do
  echo "i=$i"
done
for ((j = 10; j > 0; j -= 3)); do
  printf '%d ' "$j"
done
echo

# === arith__a15_cfor_multi ===
#!/bin/bash
for ((i = 0, j = 10; i < j; i++, j--)); do
  echo "$i $j"
done
sum=0
for ((k = 1; k <= 100; k += 7)); do
  sum=$((sum + k))
done
echo "sum=$sum"

# === arith__a16_cfor_empty ===
#!/bin/bash
for ((i = 5; i < 3; i++)); do
  echo "never $i"
done
echo "after empty"
for ((;;)); do
  break
done
n=0
for ((; n < 3; )); do
  n=$((n + 1))
done
echo "n=$n"

# === arith__a17_countdown ===
#!/bin/bash
for ((i = 3; i >= 1; i--)); do
  echo "T-$i"
done
echo liftoff
for ((x = -2; x <= 2; x++)); do echo -n "$x "; done; echo

# === arith__a18_accumulate ===
#!/bin/bash
total=0
prod=1
evens=0
for n in 1 2 3 4 5 6; do
  total=$((total + n))
  prod=$((prod * n))
  if (( n % 2 == 0 )); then
    evens=$((evens + 1))
  fi
done
echo "total=$total prod=$prod evens=$evens"
i=0
while (( i < 4 )); do
  i=$((i + 1))
done
echo "i=$i"
until (( i == 0 )); do
  (( i-- ))
done
echo "i=$i"

# === arith__a19_fact_fib ===
#!/bin/bash
fact() {
  local n=$1
  if (( n <= 1 )); then
    echo 1
    return
  fi
  local sub
  sub=$(fact $((n - 1)))
  echo $((n * sub))
}
echo "5! = $(fact 5)"
a=0; b=1
for ((i = 0; i < 10; i++)); do
  t=$((a + b)); a=$b; b=$t
done
echo "fib=$a"

# === arith__a20_mixed_cmp_arith ===
#!/bin/bash
x=-3
y=0
if [ $x -lt $y ]; then echo "neg"; fi
if (( x < y )); then echo "neg2"; fi
if (( x * x == 9 )); then echo "sq9"; fi
r=$(( x > 0 ? 1 : (x < 0 ? -1 : 0) ))
echo "sign=$r"
echo $(( (x + 10) % 4 ))
echo $(( -x ** 2 ))
echo $(( 2 ** 3 ** 2 ))

# === arith__a21_arith_array_index ===
#!/bin/bash
arr=(10 20 30 40)
i=1
echo "${arr[i+1]}"
echo "${arr[$((i*2))]}"
arr[i]=$((arr[i] + 5))
echo "${arr[1]}"
idx=0
while (( idx < ${#arr[@]} )); do
  echo "$idx:${arr[idx]}"
  ((idx++))
done

# === arith_min__m1_arr_assign_literal ===
#!/bin/bash
arr=(10 20 30)
arr[1]=25
echo "${arr[1]}"

# === arith_min__m2_arr_assign_var_idx ===
#!/bin/bash
arr=(10 20 30)
i=1
arr[i]=25
echo "${arr[1]}"

# === arith_min__m3_arr_assign_arith_read ===
#!/bin/bash
arr=(10 20 30)
arr[1]=$((arr[1] + 5))
echo "${arr[1]}"

# === arith_min__m4_arr_assign_plain_val ===
#!/bin/bash
arr=(10 20 30)
x=7
arr[1]=$x
echo "${arr[1]}"

# === arith_min__m5_arr_arith_read_only ===
#!/bin/bash
arr=(10 20 30)
echo $((arr[1] + 5))

