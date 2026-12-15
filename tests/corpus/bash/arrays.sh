#!/usr/bin/env bash
# bash2amber test corpus: every "# === name ===" section below is a separate Bash
# script, converted on its own and compared with the same section in
# ../amber/arrays.ab. The scripts were verified in a throwaway container to behave
# exactly like their converted Amber. Some of them touch the filesystem, so this
# file must never be run; the tests only compare the converter output.
exit 1

# === arrays10__t01_head_tail_slice ===
#!/bin/bash
items=(alpha beta gamma delta epsilon zeta)
head=("${items[@]:0:3}")
tail=("${items[@]: -2}")
echo "head: ${head[*]}"
echo "tail: ${tail[*]}"
echo "count: ${#head[@]} ${#tail[@]}"

# === arrays10__t02_last_elem_idioms ===
#!/bin/bash
stack=(one two three)
echo "last1: ${stack[-1]}"
echo "last2: ${stack[${#stack[@]}-1]}"
n=${#stack[@]}
echo "last3: ${stack[n-1]}"
unset 'stack[-1]'
echo "after: ${stack[*]} (${#stack[@]})"

# === arrays10__t03_length_of_first_elem ===
#!/bin/bash
words=(hello world)
echo "${#words}"
echo "${#words[1]}"
echo "${#words[@]}"

# === arrays10__t04_set_u_empty_idiom ===
#!/bin/bash
set -u
args=()
for a in ${args[@]+"${args[@]}"}; do echo "arg: $a"; done
args+=(x y)
for a in ${args[@]+"${args[@]}"}; do echo "arg: $a"; done
echo "n=${#args[@]}"

# === arrays10__t05_cond_membership_pattern ===
#!/bin/bash
allowed=(read write exec)
check() {
  if [[ " ${allowed[*]} " == *" $1 "* ]]; then
    echo "$1: yes"
  else
    echo "$1: no"
  fi
}
check write
check delete
check exec
check re

# === arrays10__t06_reverse_c_loop ===
#!/bin/bash
src=(a b c d)
rev=()
for ((i=${#src[@]}-1; i>=0; i--)); do
  rev+=("${src[i]}")
done
printf '%s\n' "${rev[@]}"

# === arrays10__t07_pattern_replace_all ===
#!/bin/bash
paths=(/usr/bin /usr/local/lib /opt/app)
fixed=("${paths[@]/#\/usr/\/mnt}")
echo "${fixed[@]}"
dirs=("${paths[@]//\//_}")
echo "${dirs[@]}"

# === arrays10__t08_upper_all_elems ===
#!/bin/bash
names=(ann bob cy)
echo "${names[@]^}"
echo "${names[@]^^}"
echo "${names[1]^^}"

# === arrays10__t09_elem_is_set ===
#!/bin/bash
sparse=([0]=a [3]=d)
for i in 0 1 2 3; do
  if [[ -v sparse[$i] ]]; then
    echo "$i set: ${sparse[$i]}"
  else
    echo "$i unset"
  fi
done

# === arrays10__t10_shift_rest_into_array ===
#!/bin/bash
main() {
  local cmd=$1
  shift
  local rest=("$@")
  echo "cmd=$cmd count=${#rest[@]}"
  for r in "${rest[@]}"; do echo " - $r"; done
}
main build "app one" two
main ping

# === arrays10__t11_local_arr_from_args ===
#!/bin/bash
show() {
  local -a list=("$@")
  local i
  for i in "${!list[@]}"; do
    echo "$i:${list[$i]}"
  done
}
show x "y z"
show

# === arrays10__t12_printf_pipe_sort ===
#!/bin/bash
fruits=(pear apple fig banana)
printf '%s\n' "${fruits[@]}" | sort | while read -r f; do
  echo "fruit=$f"
done
sorted=($(printf '%s\n' "${fruits[@]}" | sort))
echo "first=${sorted[0]} last=${sorted[-1]}"

# === arrays10__t13_read_ra_comma ===
#!/bin/bash
line="red,green,,blue"
IFS=, read -ra colors <<< "$line"
echo "n=${#colors[@]}"
for c in "${colors[@]}"; do echo "[$c]"; done

# === arrays10__t14_glob_in_cmdsubst_array ===
#!/bin/bash
cd "$(mktemp -d)" || exit 1
touch a.txt b.txt c.log
files=( $(echo *.txt) )
echo "${#files[@]}: ${files[*]}"
logs=( *.log )
echo "${logs[0]}"
none=( *.zip )
echo "${#none[@]} ${none[0]}"

# === arrays10__t15_seq_array_sum ===
#!/bin/bash
nums=($(seq 1 5))
total=0
for n in "${nums[@]}"; do (( total += n )); done
echo "total=$total"
squares=()
for n in "${nums[@]}"; do squares+=($(( n * n ))); done
echo "${squares[*]}"

# === arrays10__t16_array_of_commands ===
#!/bin/bash
cmds=("echo one" "printf '%s\n' two" "echo three")
for c in "${cmds[@]}"; do
  eval "$c"
done

# === arrays10__t17_plus_eq_array_then_index ===
#!/bin/bash
declare -a arr
arr+=(a b)
arr+=("c d")
arr[1]+=X
echo "${#arr[@]}"
printf '[%s]\n' "${arr[@]}"

# === arrays10__t18_assoc_key_from_var ===
#!/bin/bash
declare -A stock
item=apple
stock[$item]=3
stock["$item"]=$(( ${stock[$item]} + 2 ))
stock[pear]=0
echo "apple=${stock[apple]} pear=${stock[pear]}"
for k in $(printf '%s\n' "${!stock[@]}" | sort); do echo "key $k"; done

# === arrays10__t19_default_on_array ===
#!/bin/bash
empty=()
full=(q)
echo "[${empty[@]:-none}]"
echo "[${full[@]:-none}]"
echo "[${empty[0]-unset}]"
echo "[${empty[*]:+has}]"

# === arrays10__t20_map_with_callback_fn ===
#!/bin/bash
map() {
  local fn=$1; shift
  local out=() x
  for x in "$@"; do out+=("$($fn "$x")"); done
  printf '%s\n' "${out[@]}"
}
double() { echo $(( $1 * 2 )); }
map double 1 2 3
wrap() { echo "<$1>"; }
map wrap alpha beta

# === arrays10__t21_array_equality_compare ===
#!/bin/bash
a=(1 2 3)
b=(1 2 3)
c=(1 2 4)
same() {
  local x=("${!1}") y=("${!2}")
  [[ "${x[*]}" == "${y[*]}" ]] && echo "$1 == $2" || echo "$1 != $2"
}
same a b
same a c

# === arrays10__t22_nested_loop_pairs ===
#!/bin/bash
left=(x y)
right=(1 2 3)
pairs=()
for l in "${left[@]}"; do
  for r in "${right[@]}"; do
    pairs+=("$l$r")
  done
done
echo "${#pairs[@]} pairs: ${pairs[*]}"

# === arrays10__t23_declare_p_array ===
#!/bin/bash
colors=(red green)
declare -p colors

# === arrays10__t24_cond_len_on_array ===
#!/bin/bash
queue=(job1 job2)
if [[ ${#queue[@]} -gt 1 ]]; then
  echo "busy: ${#queue[@]}"
fi
[[ -n ${queue[0]} ]] && echo "first=${queue[0]}"

# === arrays10__t25_local_array_v_check ===
#!/bin/bash
check() {
  local -a vals=("$@")
  if [[ -v vals[1] ]]; then echo "has second: ${vals[1]}"; else echo "no second"; fi
}
check a
check a b

# === arrays10_min__m1_v_literal_idx ===
#!/bin/bash
a=(x y)
[[ -v a[1] ]] && echo set1
[[ -v a[5] ]] || echo unset5

# === arrays10_min__m2_v_var_idx ===
#!/bin/bash
a=(x y)
i=1
[[ -v a[$i] ]] && echo set

# === arrays10_min__m3_n_var_idx ===
#!/bin/bash
a=(x y)
i=1
[[ -n ${a[$i]} ]] && echo nonempty

# === arrays10_min__m4_v_assoc_var ===
#!/bin/bash
declare -A m=([k]=1)
key=k
[[ -v m[$key] ]] && echo yes

# === arrays10_min__m5_v_plain_var ===
#!/bin/bash
x=1
[[ -v x ]] && echo xset

# === arrays10_min__n2 ===
#!/bin/bash
a=(x y)
[[ -v a[1] ]] && echo set1
echo "${a[0]}"

# === arrays10_min__n3 ===
#!/bin/bash
a=(x y)
[[ -n ${a[1]} ]] && echo set1

# === arrays10_min__n4 ===
#!/bin/bash
a=(x y)
[[ -v a ]] && echo set1

# === arrays10_min__n5 ===
#!/bin/bash
a=(x y)
[[ -v a[1] ]] && echo set1
echo "${a[@]}"

# === arrays2__x01_append_loop ===
#!/bin/bash
arr=()
for x in apple banana cherry; do
  arr+=("$x")
done
arr+=("date")
echo "count: ${#arr[@]}"
for i in "${!arr[@]}"; do
  echo "$i: ${arr[$i]}"
done

# === arrays2__x02_append_numbers ===
#!/bin/bash
nums=()
i=1
while [ $i -le 5 ]; do
  nums+=($((i * i)))
  i=$((i + 1))
done
total=0
for n in "${nums[@]}"; do
  total=$((total + n))
done
echo "squares: ${nums[*]}"
echo "sum: $total"

# === arrays2__x03_mapfile_lines ===
#!/bin/bash
cat > data.txt <<'DATA'
alpha
beta

gamma
DATA
mapfile -t lines < data.txt
echo "n=${#lines[@]}"
for l in "${lines[@]}"; do
  echo "[$l]"
done

# === arrays2__x04_read_csv_ifs ===
#!/bin/bash
line="red,green,blue,yellow"
IFS=, read -ra colors <<< "$line"
echo "count ${#colors[@]}"
echo "second: ${colors[1]}"
printf '%s\n' "${colors[@]}" | sort

# === arrays2__x05_func_pass_args ===
#!/bin/bash
show_all() {
  local count=$#
  echo "got $count args"
  for a in "$@"; do
    echo "arg: $a"
  done
}
words=(one "two three" four)
show_all "${words[@]}"
show_all "${words[*]}"

# === arrays2__x06_global_modify_func ===
#!/bin/bash
stack=()
push() { stack+=("$1"); }
pop() {
  local n=${#stack[@]}
  if (( n == 0 )); then
    echo "empty"
    return 1
  fi
  unset 'stack[n-1]'
  stack=("${stack[@]}")
}
push a
push b
push c
echo "size ${#stack[@]} top ${stack[-1]}"
pop
echo "size ${#stack[@]} top ${stack[-1]}"
pop; pop
pop || echo "pop failed"

# === arrays2__x07_return_array_echo ===
#!/bin/bash
make_list() {
  local i
  for ((i = 1; i <= $1; i++)); do
    echo "item$i"
  done
}
items=($(make_list 4))
echo "len ${#items[@]}"
echo "last ${items[-1]}"

# === arrays2__x08_bubble_sort ===
#!/bin/bash
arr=(42 7 19 3 88 1)
n=${#arr[@]}
for ((i = 0; i < n - 1; i++)); do
  for ((j = 0; j < n - i - 1; j++)); do
    if (( arr[j] > arr[j+1] )); then
      tmp=${arr[j]}
      arr[j]=${arr[j+1]}
      arr[j+1]=$tmp
    fi
  done
done
echo "${arr[@]}"

# === arrays2__x09_sort_via_command ===
#!/bin/bash
names=(delta alpha charlie bravo)
sorted=($(printf '%s\n' "${names[@]}" | sort))
echo "first=${sorted[0]} last=${sorted[${#sorted[@]}-1]}"
echo "${sorted[*]}"

# === arrays2__x10_search_array ===
#!/bin/bash
fruits=(apple banana cherry date)
find_index() {
  local target=$1 i
  for i in "${!fruits[@]}"; do
    if [[ ${fruits[i]} == "$target" ]]; then
      echo "$i"
      return 0
    fi
  done
  return 1
}
for q in cherry kiwi; do
  if idx=$(find_index "$q"); then
    echo "$q found at $idx"
  else
    echo "$q not found"
  fi
done

# === arrays2__x11_dedup ===
#!/bin/bash
input=(b a c a b d c)
uniq_list=()
for item in "${input[@]}"; do
  seen=0
  for u in "${uniq_list[@]}"; do
    if [ "$u" = "$item" ]; then seen=1; break; fi
  done
  if [ $seen -eq 0 ]; then
    uniq_list+=("$item")
  fi
done
echo "${uniq_list[@]}"
echo "count=${#uniq_list[@]}"

# === arrays2__x12_grid_2d ===
#!/bin/bash
ROWS=3
COLS=4
grid=()
for ((r = 0; r < ROWS; r++)); do
  for ((c = 0; c < COLS; c++)); do
    grid[r * COLS + c]=$((r * 10 + c))
  done
done
for ((r = 0; r < ROWS; r++)); do
  line=""
  for ((c = 0; c < COLS; c++)); do
    line+="${grid[r * COLS + c]} "
  done
  echo "$line"
done
echo "elements: ${#grid[@]}"

# === arrays2__x13_assoc_count ===
#!/bin/bash
declare -A count
words=(the cat the dog a cat the)
for w in "${words[@]}"; do
  (( count[$w]++ ))
done
for k in $(printf '%s\n' "${!count[@]}" | sort); do
  echo "$k=${count[$k]}"
done
echo "keys: ${#count[@]}"

# === arrays2__x14_assoc_iterate ===
#!/bin/bash
declare -A capital=([France]=Paris [Japan]=Tokyo [Peru]=Lima)
for country in France Japan Peru Spain; do
  if [[ -n ${capital[$country]} ]]; then
    echo "$country -> ${capital[$country]}"
  else
    echo "$country -> unknown"
  fi
done
unset 'capital[Japan]'
echo "remaining ${#capital[@]}"

# === arrays2__x15_empty_checks ===
#!/bin/bash
empty=()
if [ ${#empty[@]} -eq 0 ]; then
  echo "empty array"
fi
if [[ -z "${empty[*]}" ]]; then
  echo "joined empty"
fi
for x in "${empty[@]}"; do
  echo "never $x"
done
empty+=(first)
echo "now ${#empty[@]}: ${empty[0]}"

# === arrays2__x16_numeric_vs_string ===
#!/bin/bash
nums=(10 9 100 1)
strs=(10 9 100 1)
echo "nums max:"
m=${nums[0]}
for n in "${nums[@]}"; do (( n > m )) && m=$n; done
echo "$m"
echo "strs max:"
m=${strs[0]}
for s in "${strs[@]}"; do [[ $s > $m ]] && m=$s; done
echo "$m"

# === arrays2__x17_replace_pattern ===
#!/bin/bash
files=(report.txt notes.txt report_old.txt)
echo "${files[@]/report/summary}"
echo "${files[@]/.txt/.md}"
echo "${files[0]/#report/R}"

# === arrays2__x18_custom_ifs_join ===
#!/bin/bash
parts=(usr local bin)
(
  IFS=/
  echo "/${parts[*]}"
)
IFS=:
echo "${parts[*]}"
IFS=$' \t\n'
echo "${parts[*]}"

# === arrays2__x19_printf_array ===
#!/bin/bash
hosts=("web 1" "db primary" "cache")
printf '%s\n' "${hosts[@]}"
printf '[%s]' "${hosts[@]}"
printf '\n'
printf '%-8s|%s\n' "${hosts[0]}" "${hosts[2]}"

# === arrays2__x20_matrix_transpose ===
#!/bin/bash
m=(1 2 3 4 5 6)
rows=2 cols=3
t=()
for ((r = 0; r < rows; r++)); do
  for ((c = 0; c < cols; c++)); do
    t[c * rows + r]=${m[r * cols + c]}
  done
done
for ((c = 0; c < cols; c++)); do
  row=()
  for ((r = 0; r < rows; r++)); do
    row+=("${t[c * rows + r]}")
  done
  echo "${row[*]}"
done

# === arrays2__x21_global_in_func_loop ===
#!/bin/bash
queue=(job1 job2)
add_job() {
  queue+=("$1")
}
process() {
  while [ ${#queue[@]} -gt 0 ]; do
    cur=${queue[0]}
    queue=("${queue[@]:1}")
    echo "processing $cur"
    if [[ $cur == job1 ]]; then add_job job3; fi
  done
}
process
echo "left ${#queue[@]}"

# === arrays2_min__m2 ===
#!/bin/bash
grid=()
r=1
grid[r+1]=7
echo "${#grid[@]} ${grid[2]}"

# === arrays2_min__m3 ===
#!/bin/bash
grid=()
for ((c = 0; c < 3; c++)); do
  grid[c]=$c
done
echo "${#grid[@]}"

# === arrays2_min__m4 ===
#!/bin/bash
m=(1 2 3 4)
r=1
c=0
echo "${m[r * 2 + c]}"

# === arrays2_min__m5 ===
#!/bin/bash
m=(1 2 3 4)
x=$((m[1] + 1))
echo "$x"

# === arrays2_min__n1 ===
#!/bin/bash
grid=()
r=1
grid[r * 4]=7
echo "${grid[1]}"

# === arrays2_min__n3 ===
#!/bin/bash
grid=()
r=1
grid[r * 4]=7
echo "${#grid[@]} ${grid[4]}"

# === arrays2_min__n4 ===
#!/bin/bash
grid=()
grid[2*3]=7
echo "${#grid[@]}"

# === arrays2_min__p1 ===
#!/bin/bash
vals=()
r=1
vals[r * 4]=7
echo "${#vals[@]} ${vals[4]}"

# === arrays2_min__p2 ===
#!/bin/bash
vals=()
r=1
vals[r * 4]=7
echo "${#vals[@]}"
echo "${vals[@]}"

# === arrays2_min__p3 ===
#!/bin/bash
vals=()
r=1
vals[r+4]=7
echo "${#vals[@]} ${vals[5]}"

# === arrays3__b01_sparse_keys ===
#!/bin/bash
a=([0]=x [5]=y [9]=z)
echo "len ${#a[@]}"
for i in "${!a[@]}"; do echo "$i=${a[$i]}"; done
echo "idx ${!a[*]}"

# === arrays3__b02_neg_index_assign ===
#!/bin/bash
v=(a b c d)
echo "last ${v[-1]} second ${v[-2]}"
v[-1]=Z
echo "${v[*]}"

# === arrays3__b03_slice_offsets ===
#!/bin/bash
w=(one two three four five)
echo "${w[@]:2}"
echo "${w[@]: -2}"
echo "${w[@]:1:3}"
echo "${w[*]:0:1}"

# === arrays3__b04_assoc_test_v ===
#!/bin/bash
declare -A cfg=([host]=localhost [port]=8080 [empty]=)
for k in host port empty missing; do
  if [[ -v cfg[$k] ]]; then echo "$k set: '${cfg[$k]}'"; else echo "$k unset"; fi
done

# === arrays3__b05_assoc_keys_sorted ===
#!/bin/bash
declare -A score
score[zed]=3
score[amy]=10
score[bob]=7
for name in $(printf '%s\n' "${!score[@]}" | sort); do
  printf '%-5s %3d\n' "$name" "${score[$name]}"
done

# === arrays3__b06_array_to_func ===
#!/bin/bash
sum_all() {
  local total=0 x
  for x in "$@"; do total=$((total + x)); done
  echo "$total"
}
nums=(4 8 15 16 23 42)
echo "sum=$(sum_all "${nums[@]}")"
echo "first3=$(sum_all "${nums[@]:0:3}")"

# === arrays3__b07_mapfile_callback ===
#!/bin/bash
printf 'beta\nalpha\ngamma\n' > list.txt
mapfile -t -C 'echo' -c 1 items < list.txt 2>/dev/null
mapfile -t items < list.txt
echo "count=${#items[@]}"
printf '%s;' "${items[@]}"; echo

# === arrays3__b08_read_a_stdin ===
#!/bin/bash
read -r -a parts <<< "  alpha   beta	gamma  "
echo "n=${#parts[@]}"
for p in "${parts[@]}"; do echo "<$p>"; done

# === arrays3__b09_cmd_subst_split ===
#!/bin/bash
files=($(printf '%s\n' "one two" "three" | tr ' ' '\n'))
echo "n=${#files[@]}"
echo "${files[1]}"
IFS=$'\n' lines=($(printf '%s\n' "a b" "c d"))
echo "n=${#lines[@]} [${lines[0]}]"

# === arrays3__b10_star_ifs_quoted ===
#!/bin/bash
arr=(x y z)
IFS=-
echo "${arr[*]}"
echo "${arr[@]}"
s="${arr[*]}"
echo "len ${#s}"
unset IFS
echo "${arr[*]}"

# === arrays3__b11_filter_loop ===
#!/bin/bash
all=(apple Banana cherry date Elder fig)
keep=()
for w in "${all[@]}"; do
  case $w in
    [a-z]*) keep+=("$w") ;;
  esac
done
echo "lower: ${keep[*]}"
echo "count: ${#keep[@]}"

# === arrays3__b12_sort_by_length ===
#!/bin/bash
words=(pear fig banana kiwi apple)
n=${#words[@]}
for ((i=0; i<n; i++)); do
  for ((j=i+1; j<n; j++)); do
    if (( ${#words[j]} < ${#words[i]} )); then
      t=${words[i]}; words[i]=${words[j]}; words[j]=$t
    fi
  done
done
printf '%s\n' "${words[@]}"

# === arrays3__b13_2d_flat_rows ===
#!/bin/bash
W=3
board=(. X O X . O O . X)
for row in 0 1 2; do
  out=""
  for col in 0 1 2; do
    out+="${board[row*W+col]}"
    (( col < 2 )) && out+="|"
  done
  echo "$out"
done
echo "cells: ${#board[@]}"

# === arrays3__b14_array_of_arrays_names ===
#!/bin/bash
row0=(1 2 3)
row1=(4 5 6)
rows=(row0 row1)
for r in "${rows[@]}"; do
  declare -n ref=$r
  echo "$r: ${ref[*]} (${#ref[@]})"
done

# === arrays3__b15_unset_then_index ===
#!/bin/bash
a=(p q r s)
unset 'a[1]'
echo "len ${#a[@]}"
echo "keys ${!a[*]}"
echo "vals ${a[*]}"
a+=(t)
echo "last idx ${!a[@]: -1}"
for i in "${!a[@]}"; do printf '%s:%s ' "$i" "${a[i]}"; done; echo

# === arrays3__b16_assoc_default ===
#!/bin/bash
declare -A hits
for ip in 10.0.0.1 10.0.0.2 10.0.0.1 10.0.0.1; do
  hits[$ip]=$(( ${hits[$ip]:-0} + 1 ))
done
for ip in 10.0.0.1 10.0.0.2 10.0.0.9; do
  echo "$ip ${hits[$ip]:-none}"
done

# === arrays3__b17_array_length_in_cond ===
#!/bin/bash
queue=()
while (( ${#queue[@]} < 3 )); do
  queue+=("item${#queue[@]}")
done
echo "${queue[@]}"
if [[ ${#queue[@]} -eq 3 && ${queue[2]} == item2 ]]; then echo yes; fi

# === arrays3__b18_copy_array ===
#!/bin/bash
orig=(one "two words" three)
copy=("${orig[@]}")
copy[1]="changed"
echo "orig: ${orig[1]}"
echo "copy: ${copy[1]}"
combined=("${orig[@]}" "${copy[@]}")
echo "combined ${#combined[@]}"

# === arrays3__b19_unquoted_glob_elems ===
#!/bin/bash
touch a1.txt b2.txt c3.log
pats=('*.txt' '*.log')
for p in "${pats[@]}"; do
  for f in $p; do echo "$p -> $f"; done
done
arr=(*.txt)
echo "n=${#arr[@]} ${arr[*]}"

# === arrays3__b20_quoted_elem_glob ===
#!/bin/bash
touch x1 x2
arr=('x*' 'literal*')
echo "${arr[@]}"
for e in "${arr[@]}"; do echo "[$e]"; done
echo "${arr[0]}" | wc -w

# === arrays3__b21_assoc_nested_keys ===
#!/bin/bash
declare -A m
m["a b"]=1
m[x,y]=2
m[k]=
for k in "a b" x,y k; do echo "<$k>=${m[$k]}"; done
echo "count ${#m[@]}"

# === arrays3__b22_array_in_arith ===
#!/bin/bash
vals=(3 1 4 1 5)
sum=0
for i in ${!vals[*]}; do
  sum=$(( sum + vals[i] * (i + 1) ))
done
echo "weighted $sum"
(( vals[0] += 10 ))
echo "${vals[0]}"
(( vals[1]++ ))
echo "${vals[*]}"

# === arrays3_min__m1 ===
#!/bin/bash
a=(p q r s)
unset 'a[1]'
a+=(t)
echo "${!a[*]}"

# === arrays3_min__m2 ===
#!/bin/bash
a=(p q r s)
unset 'a[1]'
a+=(t)
echo "${a[*]}"
for i in "${!a[@]}"; do echo "$i:${a[i]}"; done

# === arrays3_min__m3 ===
#!/bin/bash
a=(p q r)
a[7]=x
a+=(t)
echo "${!a[*]}"

# === arrays3_min__m4 ===
#!/bin/bash
a=(p q r)
unset 'a[1]'
a+=(t)
echo "${!a[*]}"

# === arrays3_min__m5 ===
#!/bin/bash
a=(p q r)
unset 'a[1]'
a[5]=t
echo "${!a[*]}"

# === arrays3_min__m6 ===
#!/bin/bash
a=(p q r)
unset 'a[2]'
a=("${a[@]}" t)
echo "${!a[*]}"

# === arrays4__d01_modify_in_func_loop ===
#!/bin/bash
items=(alpha beta gamma)
bump() {
  local i
  for i in 0 1 2; do
    items[i]="${items[i]}!"
  done
}
for round in 1 2; do
  bump
  echo "round $round: ${items[*]}"
done
echo "count=${#items[@]}"

# === arrays4__d02_sum_numbers ===
#!/bin/bash
nums=(12 7 -3 40 5)
total=0
for n in "${nums[@]}"; do
  total=$((total + n))
done
echo "sum=$total"
avg=$((total / ${#nums[@]}))
echo "avg=$avg"

# === arrays4__d03_max_min ===
#!/bin/bash
data=(4 19 -2 33 8)
max=${data[0]}
min=${data[0]}
for v in "${data[@]:1}"; do
  (( v > max )) && max=$v
  (( v < min )) && min=$v
done
echo "max=$max min=$min"

# === arrays4__d04_readloop_append ===
#!/bin/bash
f=$(mktemp -d)/data.txt
printf '%s\n' "first line" "second one" "third" > "$f"
lines=()
while IFS= read -r line; do
  lines+=("$line")
done < "$f"
echo "n=${#lines[@]}"
for l in "${lines[@]}"; do echo "[$l]"; done
rm -f "$f"

# === arrays4__d05_transform_to_second ===
#!/bin/bash
src=(apple Banana cherry)
dst=()
for s in "${src[@]}"; do
  dst+=("${s^^}")
done
echo "${dst[@]}"
echo "${#dst[0]} ${#dst[2]}"

# === arrays4__d06_remove_while_iter ===
#!/bin/bash
list=(keep drop keep drop keep)
out=()
for item in "${list[@]}"; do
  if [[ $item == drop ]]; then continue; fi
  out+=("$item")
done
list=("${out[@]}")
echo "left: ${#list[@]} -> ${list[*]}"

# === arrays4__d07_paths_with_spaces ===
#!/bin/bash
paths=("/tmp/my dir/file one.txt" "/tmp/other/two words" "plain")
for p in "${paths[@]}"; do
  base=${p##*/}
  echo "base=[$base] len=${#p}"
done
printf '%s\n' "${paths[0]}"
echo "${paths[1]}" | tr ' ' '_'

# === arrays4__d08_passthrough_layers ===
#!/bin/bash
layer3() { printf '<%s>' "$@"; echo; }
layer2() { layer3 "$@" extra; }
layer1() { local -a copy=("$@"); layer2 "${copy[@]}"; }
words=("a b" c "d e f")
layer1 "${words[@]}"

# === arrays4__d09_copy_compare ===
#!/bin/bash
a=(x y z)
b=("${a[@]}")
if [[ "${a[*]}" == "${b[*]}" ]]; then echo same; else echo differ; fi
b[1]=Q
if [[ "${a[*]}" == "${b[*]}" ]]; then echo same; else echo differ; fi
echo "${a[1]} ${b[1]}"

# === arrays4__d10_len_of_element ===
#!/bin/bash
words=(hi hello "wide word")
for i in 0 1 2; do
  echo "$i: ${#words[i]} ${#words[$i]}"
done
n=1
echo "via var: ${#words[n]}"
echo "arith: $(( ${#words[0]} + ${#words[1]} ))"

# === arrays4__d11_stack_ops ===
#!/bin/bash
stack=()
push() { stack+=("$1"); }
pop() {
  local top=${stack[-1]}
  unset 'stack[-1]'
  echo "$top"
}
push one; push two; push three
pop
pop
echo "depth=${#stack[@]}"
push four
echo "now: ${stack[*]}"

# === arrays4__d12_queue_ops ===
#!/bin/bash
queue=(job1 job2 job3)
while (( ${#queue[@]} > 0 )); do
  head=${queue[0]}
  queue=("${queue[@]:1}")
  echo "processing $head, left ${#queue[@]}"
  if [[ $head == job2 ]]; then queue+=(job4); fi
done

# === arrays4__d13_nested_index ===
#!/bin/bash
arr=(2 0 1)
names=(zero one two)
echo "${arr[arr[0]]}"
echo "${names[arr[1]]}"
echo "${names[${arr[2]}]}"
arr[arr[1]]=9
echo "${arr[*]}"

# === arrays4__d14_local_array_recursion ===
#!/bin/bash
flatten_sum() {
  local -a parts=("$@")
  local depth=$1
  if (( ${#parts[@]} == 0 )); then echo 0; return; fi
  local head=${parts[0]}
  parts=("${parts[@]:1}")
  echo $(( head + $(flatten_sum "${parts[@]}") ))
}
flatten_sum 1 2 3 4

# === arrays4__d15_recursive_local_arr ===
#!/bin/bash
permute() {
  local prefix=$1
  shift
  local -a rest=("$@")
  if (( ${#rest[@]} == 0 )); then
    echo "$prefix"
    return
  fi
  local i
  for i in "${!rest[@]}"; do
    local -a next=("${rest[@]}")
    unset 'next[i]'
    permute "$prefix${rest[i]}" "${next[@]}"
  done
}
permute "" a b c

# === arrays4__d16_index_loop_bump ===
#!/bin/bash
counts=(0 0 0)
add() { counts[$1]=$(( counts[$1] + 1 )); }
for k in 0 2 2 1 2; do add $k; done
echo "${counts[@]}"

# === arrays4__d17_join_with_ifs ===
#!/bin/bash
parts=(one "two three" four)
(IFS=,; echo "${parts[*]}")
(IFS=:; echo "${parts[@]:1}")

# === arrays4__d18_array_arg_return ===
#!/bin/bash
evens() {
  local out=() x
  for x in "$@"; do
    (( x % 2 == 0 )) && out+=("$x")
  done
  printf '%s\n' "${out[@]}"
}
mapfile -t got < <(evens 1 2 3 4 5 6)
echo "got ${#got[@]}: ${got[*]}"

# === arrays4__d19_cmd_lines_to_arr ===
#!/bin/bash
d=$(mktemp -d)
printf 'b.txt\na file.txt\nc.txt\n' > "$d/list"
files=()
while read -r name; do
  files+=("$d/$name")
done < "$d/list"
for f in "${files[@]}"; do echo "${f##*/}"; done
rm -rf "$d"

# === arrays4__d20_array_length_branch ===
#!/bin/bash
q=()
if [ ${#q[@]} -eq 0 ]; then echo empty; fi
q+=(a)
if [ ${#q[@]} -eq 1 ] && [ -n "${q[0]}" ]; then echo one; fi
q+=("")
echo "len=${#q[@]} first=[${q[0]}] second=[${q[1]}]"

# === arrays4__d21_sorted_numeric_copy ===
#!/bin/bash
orig=(30 4 100 7)
sorted=($(printf '%s\n' "${orig[@]}" | sort -n))
echo "orig=${orig[*]}"
echo "sorted=${sorted[*]}"
echo "last=${sorted[-1]} count=${#sorted[@]}"

# === arrays4__d22_unset_then_iterate ===
#!/bin/bash
v=(a b c d)
unset 'v[1]'
for i in "${!v[@]}"; do echo "$i=${v[i]}"; done
v+=(e)
echo "${#v[@]} ${v[-1]}"

# === arrays4__d23_slice_in_func ===
#!/bin/bash
tail_of() { local -a a=("$@"); echo "${a[@]:2}"; }
data=(p q r s t)
tail_of "${data[@]}"
tail_of "${data[@]:3}"
echo "${data[@]: -2}"

# === arrays4__d24_nested_function_array_global ===
#!/bin/bash
results=()
collect() {
  results+=("$1")
  helper "$1-h"
}
helper() { results+=("$1"); }
collect one
collect two
printf '%s|' "${results[@]}"; echo

# === arrays4__m01_procsubst_func ===
#!/bin/bash
gen() { echo one; echo two; }
mapfile -t got < <(gen)
echo "got ${#got[@]}: ${got[*]}"

# === arrays4__m02_procsubst_func_loop ===
#!/bin/bash
gen() {
  local x
  for x in "$@"; do echo "$x"; done
}
mapfile -t got < <(gen a b)
echo "got ${#got[@]}: ${got[*]}"

# === arrays4__m03_procsubst_func_local ===
#!/bin/bash
gen() {
  local out=()
  out+=(a)
  printf '%s\n' "${out[@]}"
}
mapfile -t got < <(gen)
echo "got ${#got[@]}"

# === arrays4__m04_while_procsubst_func ===
#!/bin/bash
gen() { printf '%s\n' x y; }
while read -r l; do echo "[$l]"; done < <(gen)

# === arrays4__m05_plain_cmdsubst_func ===
#!/bin/bash
gen() { printf '%s\n' x y; }
v=$(gen)
echo "$v"

# === arrays5__e01_fill_from_func ===
#!/bin/bash
list_files() {
  printf '%s\n' alpha beta "gamma delta" epsilon
}
lines=()
while IFS= read -r l; do
  lines+=("$l")
done < <(list_files)
echo "count=${#lines[@]}"
for x in "${lines[@]}"; do echo "[$x]"; done

# === arrays5__e02_nums_and_text ===
#!/bin/bash
nums=(3 14 15 92 6)
names=(ann bob cy dee)
sum=0
for n in "${nums[@]}"; do
  sum=$((sum + n))
done
echo "sum=$sum"
echo "names: ${names[*]}"
echo "second name: ${names[1]}, third num: ${nums[2]}"
if (( nums[1] > nums[0] )); then echo "14 beats 3"; fi

# === arrays5__e03_decl_in_if ===
#!/bin/bash
mode=${1:-fast}
if [[ $mode == fast ]]; then
  opts=(-q --no-color)
else
  opts=(-v --color)
fi
echo "opts count: ${#opts[@]}"
printf 'opt=%s\n' "${opts[@]}"

# === arrays5__e04_decl_in_loop ===
#!/bin/bash
for word in one two three; do
  parts=()
  for ((k = 0; k < ${#word}; k++)); do
    parts+=("${word:k:1}")
  done
  last=$word
done
echo "last word: $last"
echo "last parts: ${parts[*]} (${#parts[@]})"

# === arrays5__e05_cstyle_index ===
#!/bin/bash
vals=(10 20 35 50)
for ((i = 0; i < ${#vals[@]} - 1; i++)); do
  d=$(( vals[i+1] - vals[i] ))
  echo "gap $i: ${vals[$i]} -> ${vals[i+1]} = $d"
done

# === arrays5__e06_index_forms ===
#!/bin/bash
arr=(red green blue)
for ((i = 0; i < 3; i++)); do
  echo "a=${arr[$i]} b=${arr[i]} c=${arr[i+1]:-none}"
done

# === arrays5__e07_next_element_bounds ===
#!/bin/bash
steps=(1 4 9 16 25)
i=0
while (( i < ${#steps[@]} )); do
  if (( i + 1 < ${#steps[@]} )); then
    echo "${steps[i]}..${steps[i+1]}"
  else
    echo "last ${steps[i]}"
  fi
  (( i++ ))
done

# === arrays5__e08_pass_return_array ===
#!/bin/bash
double_all() {
  local -a in=("$@")
  local -a out=()
  local x
  for x in "${in[@]}"; do
    out+=($(( x * 2 )))
  done
  printf '%s\n' "${out[@]}"
}
data=(1 2 3 7)
result=($(double_all "${data[@]}"))
echo "result: ${result[*]}"
echo "len: ${#result[@]}"

# === arrays5__e09_global_fill_return_count ===
#!/bin/bash
found=()
collect() {
  found=()
  local f
  for f in *.txt; do
    [[ -e $f ]] && found+=("$f")
  done
  return ${#found[@]}
}
collect
echo "status=$?"
echo "found=${#found[@]}"
echo "tmp files made"
printf 'x' > b.txt; printf 'y' > a.txt
collect
rc=$?
echo "rc=$rc"
echo "found: ${found[*]}"

# === arrays5__e10_local_shadows_global ===
#!/bin/bash
items=(global1 global2)
show() {
  local items=(local1 local2 local3)
  echo "inside: ${#items[@]} ${items[*]}"
}
show
echo "outside: ${#items[@]} ${items[*]}"

# === arrays5__e11_elements_in_arith ===
#!/bin/bash
v=(4 9 2)
total=$(( v[0] + v[1] * v[2] ))
echo "total=$total"
if (( v[2] < v[0] )); then echo "small third"; fi
v[1]=$(( v[1] - 5 ))
echo "now ${v[1]}"
(( v[0]++ ))
echo "v0=${v[0]}"

# === arrays5__e12_elements_in_conditions ===
#!/bin/bash
state=(ok fail ok)
for i in 0 1 2; do
  if [[ ${state[i]} == ok ]]; then
    echo "$i fine"
  elif [ "${state[$i]}" = fail ]; then
    echo "$i broken"
  fi
done
[[ -n ${state[5]} ]] || echo "index 5 empty"

# === arrays5__e13_empty_and_refill ===
#!/bin/bash
q=(a b c)
echo "before: ${#q[@]}"
q=()
echo "emptied: ${#q[@]} [${q[*]}]"
q+=(x)
q+=(y z)
echo "refilled: ${#q[@]} ${q[*]}"

# === arrays5__e14_len_in_while ===
#!/bin/bash
stack=(one two)
while [ ${#stack[@]} -gt 0 ]; do
  top=${stack[-1]}
  unset 'stack[-1]'
  echo "popped $top, left ${#stack[@]}"
  if [ "$top" = two ]; then stack+=(uno); fi
done

# === arrays5__e15_keys_loop_gaps ===
#!/bin/bash
letters=(a b c d e)
unset 'letters[1]'
unset 'letters[3]'
for i in "${!letters[@]}"; do
  echo "$i:${letters[$i]}"
done
echo "count=${#letters[@]}"

# === arrays5__e16_assoc_word_count ===
#!/bin/bash
text="the cat and the hat and the bat"
declare -A count
for w in $text; do
  ((count[$w]++))
done
for k in $(printf '%s\n' "${!count[@]}" | sort); do
  echo "$k=${count[$k]}"
done

# === arrays5__e17_assoc_default_count ===
#!/bin/bash
declare -A freq
words=(apple pear apple fig pear apple)
for w in "${words[@]}"; do
  freq[$w]=$(( ${freq[$w]:-0} + 1 ))
done
echo "apple=${freq[apple]} pear=${freq[pear]} fig=${freq[fig]}"
echo "distinct=${#freq[@]}"

# === arrays5__e18_numeric_sort_loop ===
#!/bin/bash
a=(42 7 19 3 88)
n=${#a[@]}
for ((i = 0; i < n; i++)); do
  for ((j = 0; j < n - i - 1; j++)); do
    if (( a[j] > a[j+1] )); then
      t=${a[j]}; a[j]=${a[j+1]}; a[j+1]=$t
    fi
  done
done
echo "${a[@]}"

# === arrays5__e19_text_with_spaces ===
#!/bin/bash
titles=("war and peace" "dune" "the hobbit")
for t in "${titles[@]}"; do
  printf '%s\n' "$t"
done
echo "${#titles[0]} chars in first; ${#titles[@]} titles"
for t in ${titles[*]}; do echo "word: $t"; done | head -4

# === arrays5__e20_split_func_output ===
#!/bin/bash
get_ids() { echo "7 12 30"; }
ids=($(get_ids))
echo "n=${#ids[@]} max_index=$(( ${#ids[@]} - 1 ))"
i=0
while (( i < ${#ids[@]} )); do
  printf 'id[%d]=%s\n' "$i" "${ids[$i]}"
  ((i++))
done

# === arrays5__e21_negative_index_shift ===
#!/bin/bash
args=(p q r s)
echo "last=${args[-1]} second-last=${args[-2]}"
while [ ${#args[@]} -gt 0 ]; do
  echo "head=${args[0]} n=${#args[@]}"
  args=("${args[@]:1}")
done
echo "done: ${#args[@]}"

# === arrays5__e22_local_array_in_loop_func ===
#!/bin/bash
row_sum() {
  local -a row=("$@")
  local s=0 c
  for c in "${row[@]}"; do (( s += c )); done
  echo "$s"
}
grid=("1 2 3" "4 5 6" "7 8 9")
for line in "${grid[@]}"; do
  row_sum $line
done

# === arrays5__e23_array_from_read_file ===
#!/bin/bash
f=$(mktemp)
printf 'alpha 3\nbeta 11\ngamma 7\n' > "$f"
names=(); sizes=()
while read -r name size; do
  names+=("$name")
  sizes+=("$size")
done < "$f"
rm -f "$f"
for i in "${!names[@]}"; do
  if (( sizes[i] > 5 )); then echo "${names[i]} big"; else echo "${names[i]} small"; fi
done

# === arrays5__e24_pipe_array_fill ===
#!/bin/bash
words=()
printf '%s\n' b a c | while read -r w; do words+=("$w"); done
echo "after pipe: ${#words[@]}"
mapfile -t sorted < <(printf '%s\n' b a c | sort)
echo "sorted: ${sorted[*]}"

# === arrays5__e25_local_array_restore ===
#!/bin/bash
paths=(/usr /var)
scan() {
  local paths=()
  local p
  for p in "$@"; do paths+=("$p/x"); done
  echo "scan sees ${#paths[@]}: ${paths[*]}"
}
scan a b c
echo "global still: ${paths[*]}"

# === arrays5__f01_pattern_replace_elems ===
#!/bin/bash
files=(main.c util.c test.c)
objs=("${files[@]/%.c/.o}")
echo "${objs[*]}"
echo "${#objs[@]}"

# === arrays5__f02_func_modifies_arg_array_by_name ===
#!/bin/bash
add_item() {
  local -n ref=$1
  ref+=("$2")
}
cart=()
add_item cart apple
add_item cart pear
echo "cart: ${cart[*]} (${#cart[@]})"

# === arrays5__f03_cstyle_loop_var_after ===
#!/bin/bash
nums=(5 6 7)
for ((idx = 0; idx < ${#nums[@]}; idx++)); do :; done
echo "idx=$idx"
echo "last=${nums[idx-1]}"

# === arrays5__f04_mixed_quoting_index ===
#!/bin/bash
k=2
arr=(zero one two three)
echo "${arr[k]} ${arr[k-1]} ${arr[$k]} ${arr["$k"]}"
echo "${arr[@]:k:2}"

# === arrays5__f05_assoc_iterate_sorted_values ===
#!/bin/bash
declare -A score=([ann]=7 [bob]=3 [cy]=9)
total=0
for name in "${!score[@]}"; do
  total=$(( total + score[$name] ))
done
echo "total=$total"
best=""; bestv=-1
for name in $(printf '%s\n' "${!score[@]}" | sort); do
  if (( score[$name] > bestv )); then best=$name; bestv=${score[$name]}; fi
done
echo "best=$best ($bestv)"

# === arrays5__f06_array_in_case ===
#!/bin/bash
modes=(start stop)
for m in "${modes[@]}" other; do
  case "${modes[0]}-$m" in
    start-start) echo "s-s";;
    start-*) echo "start then $m";;
    *) echo "none";;
  esac
done

# === arrays5__f07_increment_elem_loop ===
#!/bin/bash
counts=(0 0 0)
for x in 1 2 2 0 1 2 2; do
  ((counts[x]++))
done
for i in 0 1 2; do echo "$i -> ${counts[i]}"; done

# === arrays5__f08_sparse_len_loop ===
#!/bin/bash
a=()
a[3]=x
a[7]=y
echo "len=${#a[@]}"
for i in $(seq 0 7); do
  [[ -n ${a[i]} ]] && echo "$i=${a[i]}"
done
echo "idx: ${!a[*]}"

# === arrays5__f09_array_copy_modify ===
#!/bin/bash
orig=(a b c)
copy=("${orig[@]}")
copy[1]=B
copy+=(d)
echo "${orig[*]} | ${copy[*]}"

# === arrays5__f10_func_returns_via_global_nums ===
#!/bin/bash
evens=()
split() {
  evens=()
  local n odd=0
  for n in "$@"; do
    if (( n % 2 == 0 )); then evens+=("$n"); else ((odd++)); fi
  done
  return "$odd"
}
split 1 2 3 4 6
echo "odd count $?"
echo "evens: ${evens[*]}"

# === arrays6__a01_partition_loop ===
#!/bin/bash
evens=(); odds=()
for n in 3 8 12 7 1 10; do
  if (( n % 2 )); then
    odds+=("$n")
  else
    evens+=("$n")
  fi
done
echo "evens=${evens[*]} (${#evens[@]})"
echo "odds=${odds[*]} (${#odds[@]})"

# === arrays6__a02_filter_conditional_append ===
#!/bin/bash
words=(apple "kiwi fruit" banana "" cherry)
short=()
long=()
for w in "${words[@]}"; do
  [ -z "$w" ] && continue
  if [ "${#w}" -gt 5 ]; then long+=("$w"); else short+=("$w"); fi
done
printf '[%s]\n' "${short[@]}"
echo "long count: ${#long[@]}"
for i in "${!long[@]}"; do echo "$i: ${long[i]}"; done

# === arrays6__a03_rows_as_strings ===
#!/bin/bash
rows=("alice:30:paris" "bob:25:rome" "carol:41:oslo")
for row in "${rows[@]}"; do
  IFS=: read -r name age city <<< "$row"
  echo "$name is $age and lives in $city"
  if (( age > 28 )); then
    echo "  older group"
  fi
done

# === arrays6__a04_global_add_during_loop ===
#!/bin/bash
queue=(one two)
add_item() {
  queue+=("$1")
}
count=0
for item in "${queue[@]}"; do
  count=$((count + 1))
  echo "visit $item"
  if [ "$item" = one ]; then
    add_item three
  fi
done
echo "count=$count total=${#queue[@]}"
echo "last=${queue[-1]}"

# === arrays6__a05_plus_eq_multi_spaces ===
#!/bin/bash
v="x y"
list=(start)
list+=("a b" "c" "$v" d)
list+=("$v" $v)
echo "${#list[@]}"
printf '<%s>\n' "${list[@]}"

# === arrays6__a06_plus_eq_unquoted_split ===
#!/bin/bash
extra="p q"
list=()
list+=($extra "r s")
list+=(t)
echo "count=${#list[@]}"
for e in "${list[@]}"; do echo "[$e]"; done

# === arrays6__a07_read_a_loop ===
#!/bin/bash
data='1,2,3
4,5
6'
total=0
lines=0
while IFS=, read -r -a fields; do
  lines=$((lines + 1))
  echo "line $lines has ${#fields[@]} fields"
  for f in "${fields[@]}"; do
    total=$((total + f))
  done
done <<< "$data"
echo "total=$total lines=$lines"

# === arrays6__a08_index_from_branch ===
#!/bin/bash
arr=(zero one two three four)
mode=$1
if [ -z "$mode" ]; then
  start=1
elif [ "$mode" = wide ]; then
  start=2
fi
idx=$((start + 1))
echo "start=$start idx=$idx val=${arr[idx]}"
echo "next=${arr[start+2]}"

# === arrays6__a09_slice_variable_bounds ===
#!/bin/bash
data=(a b c d e f g h)
from=$(( 2 ))
len=$(( ${#data[@]} - 4 ))
echo "${data[@]:from:len}"
echo "${data[@]: -3:2}"
n=0
echo "${data[@]:n:1}"
echo "${data[@]:from+3}"

# === arrays6__a10_join_printf_ifs ===
#!/bin/bash
parts=(red "dark blue" green)
printf -v csv '%s,' "${parts[@]}"
csv=${csv%,}
echo "$csv"
joined=$(IFS=' | '; echo "${parts[*]}")
echo "$joined"
IFS=:
echo "${parts[*]}"
echo "${parts[@]}"

# === arrays6__a11_dedupe_assoc_set ===
#!/bin/bash
input=(b a b c a d)
declare -A seen
unique=()
for x in "${input[@]}"; do
  if [[ -z ${seen[$x]} ]]; then
    seen[$x]=1
    unique+=("$x")
  fi
done
echo "unique: ${unique[*]}"
echo "distinct keys: ${#seen[@]}"

# === arrays6__a12_membership_func ===
#!/bin/bash
contains() {
  local needle=$1 e
  shift
  for e; do
    [[ $e == "$needle" ]] && return 0
  done
  return 1
}
allowed=(read write "exec mode")
for want in write "exec mode" delete; do
  if contains "$want" "${allowed[@]}"; then
    echo "$want: allowed"
  else
    echo "$want: denied ($?)"
  fi
done

# === arrays6__a13_memo_fib ===
#!/bin/bash
declare -A memo
fib() {
  local n=$1
  if (( n < 2 )); then
    echo "$n"
    return
  fi
  if [[ -n ${memo[$n]} ]]; then
    echo "${memo[$n]}"
    return
  fi
  local a b
  a=$(fib $((n - 1)))
  b=$(fib $((n - 2)))
  memo[$n]=$((a + b))
  echo "${memo[$n]}"
}
fib 20
echo "cached: ${#memo[@]}"

# === arrays6__a14_memo_grid_paths ===
#!/bin/bash
declare -A cache
paths() {
  local r=$1 c=$2 key="$1,$2"
  if (( r == 0 || c == 0 )); then
    echo 1
    return
  fi
  if [[ ${cache[$key]+x} ]]; then
    echo "${cache[$key]}"
    return
  fi
  local up left
  up=$(paths $((r - 1)) "$c")
  left=$(paths "$r" $((c - 1)))
  cache[$key]=$((up + left))
  echo "${cache[$key]}"
}
echo "paths 3x3: $(paths 3 3)"
echo "entries: ${#cache[@]}"

# === arrays6__a15_rows_string_matrix ===
#!/bin/bash
rows=("1 2 3" "4 5 6" "7 8 9")
for r in "${!rows[@]}"; do
  read -r -a cells <<< "${rows[r]}"
  echo "row $r: ${#cells[@]} cells, last=${cells[-1]}"
done
sums=()
for r in "${!rows[@]}"; do
  read -ra cells <<< "${rows[$r]}"
  s=0
  for c in "${cells[@]}"; do s=$((s + c)); done
  sums+=("$s")
done
echo "sums: ${sums[*]}"

# === arrays6__a16_quoted_glob_elems_func ===
#!/bin/bash
kept=()
keep_all() {
  for item; do
    kept+=("$item")
  done
}
files=("*.txt" "my file" "[x]")
keep_all "${files[@]}"
printf '%s\n' "${kept[@]}"
echo "n=${#kept[@]}"

# === arrays6__a17_partition_two_outputs ===
#!/bin/bash
pass=() fail=()
check() {
  if (( $1 >= 50 )); then pass+=("$2"); else fail+=("$2"); fi
}
check 70 alpha
check 20 beta
check 50 gamma
echo "pass: ${pass[*]}"
echo "fail: ${fail[*]}"
echo "counts: ${#pass[@]} ${#fail[@]}"

# === arrays6__a18_cmdsubst_conditional ===
#!/bin/bash
lines=( $(printf '%s\n' keep1 skip keep2 | grep -v skip) )
out=()
for l in "${lines[@]}"; do
  if [[ $l == keep* ]]; then
    out+=("${l^^}")
  fi
done
echo "${out[@]}"
echo "${#out[@]}"

# === arrays6__a19_pop_by_reassign ===
#!/bin/bash
stack=(a b c d)
while (( ${#stack[@]} > 1 )); do
  top=${stack[-1]}
  stack=("${stack[@]:0:${#stack[@]}-1}")
  echo "popped $top, left ${#stack[@]}"
done
echo "bottom=${stack[0]}"

# === arrays6__a20_shift_args_array ===
#!/bin/bash
args=("$@")
while (( ${#args[@]} > 0 )); do
  echo "arg: ${args[0]}"
  args=("${args[@]:1}")
done
echo "done ${#args[@]}"

# === arrays6__a21_read_a_last_elem ===
#!/bin/bash
line="one two  three four"
read -r -a parts <<< "$line"
last=${parts[${#parts[@]}-1]}
echo "last=$last count=${#parts[@]}"
n=0
for p in "${parts[@]}"; do
  n=$((n + ${#p}))
done
echo "chars=$n"

# === arrays6__a22_local_assoc_cache_nested ===
#!/bin/bash
declare -A calls
score() {
  local -A cache=()
  local k
  for k in "$@"; do
    if [[ -z ${cache[$k]} ]]; then
      cache[$k]=${#k}
      calls[$k]=$(( ${calls[$k]:-0} + 1 ))
    fi
  done
  echo "local keys: ${#cache[@]}"
}
score ab cde ab
score cde
echo "calls ab=${calls[ab]} cde=${calls[cde]}"

# === arrays6__a23_mapfile_sort_membership ===
#!/bin/bash
mapfile -t names < <(printf '%s\n' pear apple pear fig | sort -u)
for n in "${names[@]}"; do
  case " ${names[*]} " in
    *" fig "*) echo "has fig" ;;
  esac
  break
done
echo "${names[*]}"
echo "${#names[@]} ${names[-1]}"

# === arrays6__a24_branch_index_in_loop ===
#!/bin/bash
slots=(0 0 0 0)
k=0
for v in 5 6 7 8 9; do
  if (( v % 2 )); then
    k=$((k + 1))
    if (( k >= ${#slots[@]} )); then k=0; fi
  fi
  slots[k]=$((slots[k] + v))
done
echo "${slots[*]}"

# === arrays6__a25_func_copy_array_local ===
#!/bin/bash
orig=(1 2 3)
modify() {
  local -a copy=("${orig[@]}")
  copy+=(4)
  copy[0]=99
  echo "inside: ${copy[*]}"
}
modify
echo "outside: ${orig[*]} (${#orig[@]})"

# === arrays6__a26_global_array_append_in_func_loop ===
#!/bin/bash
results=()
collect() {
  local i
  for i in "$@"; do
    if (( i % 3 == 0 )); then
      results+=("fizz$i")
    fi
  done
}
collect 1 3 6
collect 9 10
for r in "${results[@]}"; do echo "$r"; done
echo "total ${#results[@]}"

# === arrays6__a27_unique_sorted_join ===
#!/bin/bash
declare -A seen
words=()
for w in the cat the hat "a cat" cat; do
  [[ -n ${seen[$w]:-} ]] && continue
  seen[$w]=1
  words+=("$w")
done
IFS=+
echo "${words[*]}"
unset IFS
printf '%s|' "${words[@]}"; echo

# === arrays6_min__m09_printf_v_then_assign ===
#!/bin/bash
printf -v csv "%s" x
csv=y
echo "$csv"

# === arrays6_min__m10_printf_v_then_selfref ===
#!/bin/bash
printf -v csv "%s" x
csv=${csv}y
echo "$csv"

# === arrays6_min__m11_read_then_strip ===
#!/bin/bash
read -r csv <<< "x,"
csv=${csv%,}
echo "$csv"

# === arrays7__r01_fill_in_func_consume_main ===
#!/bin/bash
fill() {
  items=()
  local n
  for n in "$@"; do
    items+=("item-$n")
  done
}
consume() {
  local i=0
  for x in "${items[@]}"; do
    echo "$i: $x"
    ((i++))
  done
}
fill 3 1 4
consume
echo "count=${#items[@]}"

# === arrays7__r02_sorted_bsearch ===
#!/bin/bash
nums=(42 7 19 3 88 23 56 11)
sort_nums() {
  local i j tmp
  for ((i = 0; i < ${#nums[@]}; i++)); do
    for ((j = i + 1; j < ${#nums[@]}; j++)); do
      if (( nums[j] < nums[i] )); then
        tmp=${nums[i]}; nums[i]=${nums[j]}; nums[j]=$tmp
      fi
    done
  done
}
bsearch() {
  local target=$1 lo=0 hi=$(( ${#nums[@]} - 1 )) mid
  while (( lo <= hi )); do
    mid=$(( (lo + hi) / 2 ))
    if (( nums[mid] == target )); then
      echo "$mid"; return 0
    elif (( nums[mid] < target )); then
      lo=$((mid + 1))
    else
      hi=$((mid - 1))
    fi
  done
  echo "-1"; return 1
}
sort_nums
echo "${nums[*]}"
idx=$(bsearch 23); echo "idx23=$idx"
bsearch 50 || echo "missing"

# === arrays7__r03_rebuild_odd_loop ===
#!/bin/bash
arr=(1 2 3 4 5 6 7 8 9)
for round in 1 2; do
  new=()
  for x in "${arr[@]}"; do
    if (( x % 2 )); then
      new+=("$x")
    fi
  done
  arr=("${new[@]}")
  echo "round $round: ${arr[*]} (${#arr[@]})"
done

# === arrays7__r04_csv_roundtrip ===
#!/bin/bash
line="alpha,beta,,gamma"
IFS=, read -ra fields <<< "$line"
echo "n=${#fields[@]}"
for f in "${fields[@]}"; do printf '[%s]' "$f"; done; echo
fields+=("delta")
(IFS=,; echo "${fields[*]}")
joined=$(IFS=';'; echo "${fields[*]}")
echo "$joined"

# === arrays7__r05_histogram_lengths ===
#!/bin/bash
counts=()
for w in a bb ccc dd e fff gggg bb; do
  counts[${#w}]=$(( ${counts[${#w}]:-0} + 1 ))
done
for i in "${!counts[@]}"; do
  echo "len $i -> ${counts[i]}"
done
declare -a hits
hits=()
for n in 2 2 5 2; do
  hits[n]=$(( ${hits[n]:-0} + 1 ))
done
echo "${hits[2]} ${hits[5]} total=${#hits[@]}"

# === arrays7__r06_index_from_text ===
#!/bin/bash
names=(zero one two three four)
text="3"
echo "${names[text]}"
read -r k <<< "1"
names[k]="uno"
echo "${names[k]} ${names[1]}"
key=$(echo "4" | tr -d ' ')
echo "${names[$key]}"
for pos in 0 2; do
  idx="$pos"
  printf '%s|' "${names[idx]}"
done
echo

# === arrays7__r07_mixed_literal ===
#!/bin/bash
mixed=(1 two 3.5 "four five" -6 '' end)
echo "len=${#mixed[@]}"
echo "third=${mixed[2]} fourth=${mixed[3]}"
for i in "${!mixed[@]}"; do
  printf '%d:%s;' "$i" "${mixed[i]}"
done
echo
sum=0
for v in "${mixed[@]}"; do
  if [[ $v =~ ^-?[0-9]+$ ]]; then sum=$((sum + v)); fi
done
echo "sum=$sum"

# === arrays7__r08_counter_mod3 ===
#!/bin/bash
declare -a buckets
buckets=(0 0 0)
for x in 5 8 12 9 14 7 1; do
  buckets[x % 3]+=1
done
echo "buckets: ${buckets[0]} ${buckets[1]} ${buckets[2]}"
buckets[1]+=10
echo "after: ${buckets[*]}"

# === arrays7__r09_ifs_join_restore ===
#!/bin/bash
parts=(10 20 30)
old=$IFS
IFS=:
echo "joined: ${parts[*]}"
IFS=$old
echo "restored: ${parts[*]}"
IFS=-
echo "dash: ${parts[@]}"
IFS=$' \t\n'
echo "again: ${parts[*]}"

# === arrays7__r10_sort_via_subshell ===
#!/bin/bash
IFS=' ' read -ra parts <<< "30 4 100 12"
sorted=($(printf '%s\n' "${parts[@]}" | sort -n))
echo "${sorted[*]}"
echo "first=${sorted[0]} last=${sorted[-1]}"
rsorted=($(printf '%s\n' "${parts[@]}" | sort -rn))
echo "${rsorted[*]:0:2}"

# === arrays7__r11_stack_push_pop ===
#!/bin/bash
stack=()
push() { stack+=("$1"); }
pop() {
  if (( ${#stack[@]} == 0 )); then
    echo "empty" >&2
    return 1
  fi
  top=${stack[-1]}
  unset 'stack[-1]'
}
push 1; push 2; push 3
pop && echo "popped $top"
pop && echo "popped $top"
echo "left: ${stack[*]} n=${#stack[@]}"
pop; pop || echo "pop failed rc=$?"

# === arrays7__r12_max_helper_cmdsubst ===
#!/bin/bash
nums=(17 4 99 23)
max_of() {
  local m=$1 v
  shift
  for v; do
    (( v > m )) && m=$v
  done
  echo "$m"
}
biggest=$(max_of "${nums[@]}")
echo "max=$biggest"
echo "max of two: $(max_of 5 "${nums[1]}")"
echo "none: $(max_of 0)"

# === arrays7__r13_arith_index_square ===
#!/bin/bash
a=(1 2 3 4)
for ((i = 0; i < ${#a[@]}; i++)); do
  a[i]=$((a[i] * a[i]))
done
echo "${a[*]}"
j=1
a[j+1]=$(( a[j] + a[j+2] ))
echo "${a[*]}"
for ((i = ${#a[@]} - 1; i >= 0; i -= 2)); do
  printf '%s ' "${a[i]}"
done
echo

# === arrays7__r14_compact_sparse ===
#!/bin/bash
arr=(a b c d e f)
unset 'arr[1]'
unset 'arr[3]'
echo "keys: ${!arr[*]} count=${#arr[@]}"
packed=()
for k in "${!arr[@]}"; do
  packed+=("${arr[k]}")
done
echo "packed: ${packed[*]} keys: ${!packed[*]}"
arr=("${packed[@]}")
echo "reset: ${arr[*]}"

# === arrays7__r15_contains_helper ===
#!/bin/bash
contains() {
  local needle=$1 x
  shift
  for x; do
    [[ $x == "$needle" ]] && return 0
  done
  return 1
}
allowed=(read write exec)
for op in write delete exec; do
  if contains "$op" "${allowed[@]}"; then
    echo "$op ok"
  else
    echo "$op denied"
  fi
done
contains nope "${allowed[@]}"; echo "rc=$?"

# === arrays7__r16_zip_keys_values ===
#!/bin/bash
keys=(host port user)
vals=(localhost 5432 admin)
declare -A conf
for i in "${!keys[@]}"; do
  conf[${keys[i]}]=${vals[i]}
done
for k in host port user; do
  echo "$k=${conf[$k]}"
done
echo "n=${#conf[@]}"

# === arrays7__r17_word_lengths_text ===
#!/bin/bash
read -ra words <<< "the quick brown fox jumps"
lens=()
for w in "${words[@]}"; do
  lens+=(${#w})
done
echo "lens: ${lens[*]}"
echo "widest index: "
max=0; mi=0
for i in "${!lens[@]}"; do
  if (( lens[i] > max )); then max=${lens[i]}; mi=$i; fi
done
echo "$mi ${words[mi]}"

# === arrays7__r18_while_read_counts ===
#!/bin/bash
declare -a counts
while IFS= read -r line; do
  ((counts[${#line}]++))
done <<'DATA'
abc
de

fghij
kl
DATA
for k in "${!counts[@]}"; do
  echo "$k: ${counts[k]}"
done

# === arrays7__r19_slices_negative ===
#!/bin/bash
arr=(10 20 30 40 50)
echo "${arr[*]:1:2}"
echo "${arr[@]: -2}"
echo "${arr[*]: -3:2}"
n=2
echo "${arr[@]:n}"
echo "${arr[@]:0:n+1}"

# === arrays7__r20_insertion_sort_global ===
#!/bin/bash
data=(5 3 9 1 7 2)
insert_sort() {
  local i j key
  for ((i = 1; i < ${#data[@]}; i++)); do
    key=${data[i]}
    j=$((i - 1))
    while (( j >= 0 && data[j] > key )); do
      data[j+1]=${data[j]}
      ((j--))
    done
    data[j+1]=$key
  done
}
insert_sort
echo "sorted: ${data[*]}"

# === arrays7__r21_empty_elements_count ===
#!/bin/bash
arr=("" "a" "" "b" "")
nonempty=0
for e in "${arr[@]}"; do
  [ -n "$e" ] && ((nonempty++))
done
echo "total=${#arr[@]} nonempty=$nonempty"
printf '[%s]' "${arr[@]}"; echo
for e in ${arr[@]}; do printf '<%s>' "$e"; done; echo

# === arrays7__r22_glob_array_counts ===
#!/bin/bash
touch b.txt a.txt c.log d.txt
txt=(*.txt)
log=(*.log)
echo "txt=${#txt[@]} log=${#log[@]}"
echo "${txt[*]}"
none=(*.zip)
echo "none=${#none[@]} first=${none[0]}"

# === arrays7__r23_func_output_mapfile ===
#!/bin/bash
list_items() {
  echo "pear"
  echo ""
  echo "apple pie"
  echo "fig"
}
mapfile -t items < <(list_items)
echo "n=${#items[@]}"
for i in "${!items[@]}"; do
  echo "$i=[${items[i]}]"
done
mapfile -t short <<< "$(list_items | grep -v '^$')"
echo "short=${#short[@]} ${short[*]}"

# === arrays7__r24_reverse_roundtrip ===
#!/bin/bash
reverse() {
  local -a out=()
  local i
  for ((i = $# ; i >= 1; i--)); do
    out+=("${!i}")
  done
  printf '%s\n' "${out[@]}"
}
orig=(one two three)
IFS=$'\n' read -r -d '' -a rev < <(reverse "${orig[@]}")
echo "${rev[*]}"
echo "${rev[0]} ${#rev[@]}"

# === arrays7__r25_string_vs_numeric_max ===
#!/bin/bash
vals=(10 9 100 9.5)
best_s=""
for v in "${vals[@]}"; do
  if [[ -z $best_s || $v > $best_s ]]; then best_s=$v; fi
done
echo "lexical max: $best_s"
best_n=${vals[0]}
for v in "${vals[@]:1}"; do
  (( v > best_n )) && best_n=$v
done
echo "numeric max: $best_n"

# === arrays7_min__m1_read_then_append ===
#!/bin/bash
IFS=, read -ra f <<< "a,b"
f+=("c")
echo "${f[*]}"

# === arrays7_min__m2_assign_then_append ===
#!/bin/bash
f=(a b)
f+=("c")
echo "${f[*]}"

# === arrays7_min__m3_elem_plus_eq ===
#!/bin/bash
b=(0 0 0)
b[1]+=10
echo "${b[*]}"

# === arrays7_min__m4_elem_plus_eq_str ===
#!/bin/bash
b=(0 0)
b[0]+=1
echo "${b[*]}"

# === arrays7_min__m5_elem_plus_eq_loop ===
#!/bin/bash
b=(0 0)
for x in 1 2; do
  b[x-1]+=5
done
echo "${b[*]}"

# === arrays7_min__m6_elem_assign_ok ===
#!/bin/bash
b=(0 0 0)
b[1]=5
echo "${b[*]}"

# === arrays7_min__m7_read_then_index_assign ===
#!/bin/bash
IFS=, read -ra f <<< "a,b"
f[0]=z
echo "${f[*]}"

# === arrays7_min__m8_read_then_len_plus ===
#!/bin/bash
IFS=, read -ra f <<< "a,b"
echo "${#f[@]}"
f+=("c")
echo "${#f[@]}"

# === arrays7_min__m9_mapfile_then_append ===
#!/bin/bash
mapfile -t f <<< "a
b"
f+=("c")
echo "${f[*]}"

# === arrays8__s01_declare_fill_len ===
#!/bin/bash
declare -a q
for w in alpha beta gamma; do
  q[${#q[@]}]="$w"
done
echo "count=${#q[@]}"
for ((i = 0; i < ${#q[@]}; i++)); do
  echo "$i:${q[i]}"
done

# === arrays8__s02_local_a_return_mapfile ===
#!/bin/bash
gen() {
  local -a out=()
  local n=$1 k
  for ((k = 1; k <= n; k++)); do out+=("row $k"); done
  printf '%s\n' "${out[@]}"
}
mapfile -t rows < <(gen 3)
echo "rows=${#rows[@]}"
echo "last=${rows[-1]}"

# === arrays8__s03_opts_build_pass ===
#!/bin/bash
show() { local i=0; for a in "$@"; do echo "$((i++)): <$a>"; done; }
verbose=1
name="my file"
opts=()
if [ "$verbose" -eq 1 ]; then opts+=(-v); fi
opts+=(--name="$name")
[ -n "" ] && opts+=(--never)
opts+=(-- "x y")
show "${opts[@]}"
echo "n=${#opts[@]}"

# === arrays8__s04_strict_empty_expansion ===
#!/bin/bash
set -u
items=()
count=0
for it in ${items[@]+"${items[@]}"}; do count=$((count + 1)); done
echo "count=$count"
extra=(-q)
printf '[%s]\n' ${extra[@]+"${extra[@]}"} ${items[@]+"${items[@]}"} end
echo "len=${#items[@]}"

# === arrays8__s05_cstyle_reverse ===
#!/bin/bash
src=(one two three four)
for ((i = ${#src[@]} - 1; i >= 0; i--)); do
  printf '%s ' "${src[i]}"
done
echo
rev=()
for ((i = ${#src[@]} - 1; i >= 0; i--)); do rev[${#rev[@]}]=${src[i]}; done
echo "${rev[*]}"

# === arrays8__s06_helpers_share_array ===
#!/bin/bash
queue=()
enqueue() { queue+=("$1"); }
dequeue() {
  if [ ${#queue[@]} -eq 0 ]; then return 1; fi
  DEQ="${queue[0]}"
  queue=("${queue[@]:1}")
}
enqueue job1
enqueue "job two"
enqueue job3
while dequeue; do
  echo "run: $DEQ (left ${#queue[@]})"
  if [ "$DEQ" = job1 ]; then enqueue retry1; fi
done
echo "done ${#queue[@]}"

# === arrays8__s07_wrapper_run_array_cmd ===
#!/bin/bash
run() { "$@"; }
cmd=(env GREETING="hi there")
cmd+=(sh -c 'echo "$GREETING from ${0##*/}"' tool)
run "${cmd[@]}"
args=(-n hello)
echo "${args[@]}"
echo "after"

# === arrays8__s08_local_a_shadow_copy ===
#!/bin/bash
data=(1 2 3)
work() {
  local -a data=("${data[@]}")
  data+=(99)
  echo "inner ${#data[@]} ${data[*]}"
}
work
echo "outer ${#data[@]} ${data[*]}"

# === arrays8__s09_unset_array_then_len ===
#!/bin/bash
temp=(a b c)
unset temp
echo "len=${#temp[@]}"
temp[3]=d
echo "keys=${!temp[*]} len=${#temp[@]}"
declare -a fresh=()
echo "fresh=${#fresh[@]}"

# === arrays8__s10_idx_increment_append ===
#!/bin/bash
out=()
idx=0
put() { out[idx++]="$1"; }
put red; put green; put blue
echo "idx=$idx n=${#out[@]}"
printf '%s|' "${out[@]}"; echo

# === arrays8__s11_read_loop_fill_idx ===
#!/bin/bash
names=()
while IFS=: read -r user uid rest; do
  names[${#names[@]}]="$user"
  [ "$uid" -gt 100 ] && names+=("big:$user")
done <<'DATA'
root:0:x
ann:1001:y
bob:50:z
cy:2000:w
DATA
echo "${#names[@]}"
for n in "${names[@]}"; do echo "- $n"; done

# === arrays8__s12_ifs_local_join ===
#!/bin/bash
join() {
  local IFS=$1
  shift
  echo "$*"
}
parts=(a "b c" d)
join , "${parts[@]}"
join '' "${parts[@]}"
echo "${parts[*]}"

# === arrays8__s13_seq_index_loop ===
#!/bin/bash
vals=(5 3 9 1)
n=${#vals[@]}
for i in $(seq 0 $((n - 1))); do
  for j in $(seq $((i + 1)) $((n - 1))); do
    if [ "${vals[j]}" -lt "${vals[i]}" ]; then
      t=${vals[i]}; vals[i]=${vals[j]}; vals[j]=$t
    fi
  done
done
echo "${vals[*]}"

# === arrays8__s14_local_assoc_in_func ===
#!/bin/bash
tally() {
  local -A seen=()
  local w
  for w in "$@"; do
    seen[$w]=$(( ${seen[$w]:-0} + 1 ))
  done
  for w in $(printf '%s\n' "${!seen[@]}" | sort); do
    echo "$w:${seen[$w]}"
  done
}
tally b a b c a b

# === arrays8__s15_options_array_printf_dash ===
#!/bin/bash
fmt=(-d)
width=5
fmt+=(-w "$width")
flags=()
[[ $width -gt 3 ]] && flags+=(-l)
printf '%s\n' "${fmt[@]}" "${flags[@]}"
printf '[%s]\n' "${#flags[@]}"

# === arrays8__s16_set_u_sparse_elem ===
#!/bin/bash
set -u
sp=()
sp[2]=c
sp[5]=f
for k in "${!sp[@]}"; do echo "$k=${sp[$k]}"; done
echo "len=${#sp[@]}"
echo "d=${sp[3]-missing}"

# === arrays8__s17_stack_arr_ops ===
#!/bin/bash
declare -a stack
push() { stack+=("$@"); }
POPPED=
pop() {
  POPPED=${stack[-1]}
  unset 'stack[-1]'
}
push 1 2
push 3
pop; echo "pop $POPPED"
push 4 5
while (( ${#stack[@]} > 0 )); do
  pop
  echo "pop $POPPED left ${#stack[@]}"
done

# === arrays8__s18_arr_of_strings_glob ===
#!/bin/bash
d=$(mktemp -d)
cd "$d" || exit 1
touch "b file.txt" a.log c.txt
pats=('*.txt' '*.log' '*.none')
for p in "${pats[@]}"; do
  found=(${p})
  echo "$p -> ${#found[@]}: ${found[*]}"
done
for f in *.txt; do printf '<%s>\n' "$f"; done

# === arrays8__s19_nested_assign_from_cmd ===
#!/bin/bash
lines=$(printf '%s\n' "x 1" "y 2" "z 3")
pairs=()
while read -r k v; do
  pairs+=("$k=$v")
done <<< "$lines"
for p in "${pairs[@]}"; do echo "$p"; done
declare -a nums=($(printf '%s\n' "${pairs[@]}" | cut -d= -f2))
echo "sum_len=${#nums[@]} first=${nums[0]}"

# === arrays8__s20_array_copy_and_compare ===
#!/bin/bash
a=(p q r)
b=("${a[@]}")
b[1]=Q
same() {
  local -a x=("${!1}") y=("${!2}")
  [ "${#x[@]}" -eq "${#y[@]}" ] || return 1
  local i
  for i in "${!x[@]}"; do [ "${x[i]}" = "${y[i]}" ] || return 1; done
  return 0
}
if same a b; then echo same; else echo differ; fi
c=("${a[@]}")
if same a c; then echo same; else echo differ; fi

# === arrays8__s21_cmd_array_in_subshell ===
#!/bin/bash
cmd=(printf '%s-%s\n')
pair=(one two)
out=$("${cmd[@]}" "${pair[@]}")
echo "got: $out"
lines=($("${cmd[@]}" a b c d))
echo "n=${#lines[@]} last=${lines[${#lines[@]}-1]}"

# === arrays8__s22_arr_elem_default_strict ===
#!/bin/bash
set -u
names=(ann bob)
idx=5
echo "${names[idx]:-none}"
echo "${names[1]:-none}"
echo "${#names[@]} ${names[*]:-empty}"
e=()
echo "${e[*]:-empty}"

# === arrays8__s23_opt_parse_forward ===
#!/bin/bash
show() { local a; for a in "$@"; do printf '<%s>' "$a"; done; echo; }
flags=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    -v|-q) flags+=("$1") ;;
    -o) flags+=(-o "$2"); shift ;;
    --) shift; break ;;
    *) break ;;
  esac
  shift
done
show "${flags[@]}" "$@"
set -- "${flags[@]}" "$@"
echo "total=$#"

# === arrays8__s24_prefix_replace_opts ===
#!/bin/bash
names=(alpha beta gamma)
echo "${names[@]/#/--}"
echo "${names[@]/%/.txt}"
opts=("${names[@]/#/--with-}")
printf '%s\n' "${opts[@]}"
merged=("${names[@]:0:2}" "${opts[@]: -1}")
echo "${merged[*]}"

# === arrays8__s25_nameref_array_arg ===
#!/bin/bash
append_all() {
  local -n target=$1
  shift
  target+=("$@")
}
fill() {
  local -n dst=$1
  dst=(x y)
}
mine=(a)
append_all mine b "c d"
echo "${#mine[@]}: ${mine[*]}"
fill mine
echo "${mine[*]}"

# === arrays8__s26_merge_and_map ===
#!/bin/bash
a=(one two)
b=(three)
a=("${a[@]}" "${b[@]}" four)
a=("${a[@]//o/0}")
echo "${a[*]}"
a=("${a[@]^^}")
echo "${a[*]}"

# === arrays8__s27_row_local_each_iter ===
#!/bin/bash
rows=("1,2,3" "4,5" "")
for line in "${rows[@]}"; do
  local_row=()
  IFS=, read -ra cells <<< "$line"
  for c in "${cells[@]}"; do
    [[ -n $c ]] && local_row+=("$((c * 10))")
  done
  echo "row(${#local_row[@]}): ${local_row[*]:-none}"
done

# === arrays8__s28_empty_opts_args ===
#!/bin/bash
argv() { echo "$# args"; for x in "$@"; do echo "[$x]"; done; }
o=()
o+=("")
o+=(-k "")
argv "${o[@]}" tail
argv "${o[@]:1}"

# === arrays8__s29_printf_v_join ===
#!/bin/bash
parts=(10 20 30)
printf -v joined '%s,' "${parts[@]}"
joined=${joined%,}
echo "$joined"
printf -v "last" '%s' "${parts[-1]}"
echo "last=$last"

# === arrays8__s30_grid_assoc_keys ===
#!/bin/bash
set -u
declare -A cell
R=2; C=3
for ((r = 0; r < R; r++)); do
  for ((c = 0; c < C; c++)); do
    cell["$r,$c"]=$((r * C + c))
  done
done
sum=0
for k in "${!cell[@]}"; do sum=$((sum + cell[$k])); done
echo "sum=$sum"
echo "mid=${cell[1,1]}"
echo "keys=${#cell[@]}"

# === arrays9__h01_printf_q ===
#!/bin/bash
arr=("a b" 'c$d' "e'f")
printf '%q\n' "${arr[@]}"

# === arrays9__h02_at_Q_transform ===
#!/bin/bash
arr=("a b" x)
echo "${arr[@]@Q}"

# === arrays9__h03_declare_p_indexed ===
#!/bin/bash
arr=(1 "two words" three)
declare -p arr

# === arrays9__h04_declare_p_assoc ===
#!/bin/bash
declare -A m=([k]=v [sp]="a b")
declare -p m

# === arrays9__h05_default_empty_array ===
#!/bin/bash
arr=()
echo "${arr[@]:-none}"
echo "${arr[*]:-none}"
full=(q)
echo "${full[@]:-none}"

# === arrays9__h06_prefix_strip_each ===
#!/bin/bash
files=(/a/x.txt /b/y.txt /c/d/z.log)
echo "${files[@]#/*/}"
echo "${files[@]##*/}"

# === arrays9__h07_mapfile_d_comma ===
#!/bin/bash
f=$(mktemp)
printf 'alpha,beta,gamma' > "$f"
mapfile -d, -t parts < "$f"
rm -f "$f"
echo "${#parts[@]}"
printf '[%s]\n' "${parts[@]}"

# === arrays9__h08_read_d_empty ===
#!/bin/bash
read -r -d '' -a words <<'EOT'
one two
three
EOT
echo "${#words[@]}"
echo "${words[2]}"

# === arrays9__h09_compgen_words ===
#!/bin/bash
hits=($(compgen -W "apple banana avocado cherry" -- a))
echo "${#hits[@]}: ${hits[*]}"

# === arrays9__h10_shopt_nullglob_array ===
#!/bin/bash
shopt -s nullglob
d=$(mktemp -d)
cd "$d" || exit 1
touch b.txt a.txt
files=(*.txt)
echo "${#files[@]} ${files[0]}"
none=(*.zzz)
echo "${#none[@]}"
cd / && rm -rf "$d"

# === arrays9__h11_assoc_value_length ===
#!/bin/bash
declare -A m=([name]="hello world")
echo "${#m[name]}"
echo "${m[missing]:-none}"
echo "${#m[@]}"

# === arrays9__h12_heredoc_array_expand ===
#!/bin/bash
arr=(x y)
cat <<EOF2
items: ${arr[*]}
first: ${arr[0]}
count: ${#arr[@]}
EOF2

# === arrays9__h13_empty_string_elems ===
#!/bin/bash
arr=("" a "" b)
echo "${#arr[@]}"
for x in "${arr[@]}"; do printf '[%s]' "$x"; done
echo
echo "${#arr[0]} ${#arr[2]}"

# === arrays9__h14_elem_substring ===
#!/bin/bash
arr=(hello world)
echo "${arr[0]:1:3}" "${arr[1]: -2}"

# === arrays9__h15_append_index_form ===
#!/bin/bash
arr=(a)
arr+=([5]=f)
echo "${#arr[@]}"
echo "${!arr[@]}"
echo "${arr[5]}"

# === arrays9__h16_self_rebuild ===
#!/bin/bash
arr=(a b)
arr=("${arr[@]}" c)
arr=("${arr[@]:1}")
echo "${arr[*]} ${#arr[@]}"

# === arrays9__h17_set_positional_array ===
#!/bin/bash
arr=(one "two three")
set -- "${arr[@]}"
echo "$#"
echo "$2"

# === arrays9__h18_func_rest_args ===
#!/bin/bash
f() {
  local rest=("${@:2}")
  echo "${#rest[@]} ${rest[*]}"
}
f a b c d

# === arrays9__h19_star_join_compare ===
#!/bin/bash
arr=(a b)
[ "${arr[*]}" = "a b" ] && echo same
[[ ${arr[1]} == b ]] && echo yes
[ "${#arr[@]}" -eq 2 ] || echo bad

# === arrays9__h20_here_string_lines_empty ===
#!/bin/bash
arr=()
while IFS= read -r l; do arr+=("[$l]"); done <<< "$(printf 'x y\n\n z')"
printf '%s\n' "${arr[@]}"

# === arrays9__h21_neg_index_sparse ===
#!/bin/bash
arr=(a b c)
unset 'arr[2]'
echo "${arr[-1]}"
echo "${arr[-2]}"

# === arrays9__h22_assoc_unset_in_loop ===
#!/bin/bash
declare -A m=([a]=1 [b]=2 [c]=3)
for k in "${!m[@]}"; do
  if [ "${m[$k]}" -gt 1 ]; then unset "m[$k]"; fi
done
printf '%s\n' "${!m[@]}" | sort

# === arrays9__h23_printf_reuse_format ===
#!/bin/bash
arr=(a b c)
printf '%s-%s\n' "${arr[@]}"

# === arrays9__h24_nested_subscript_index ===
#!/bin/bash
idx=(2 0 1)
arr=(x y z)
echo "${arr[idx[1]]}"
for i in "${idx[@]}"; do printf '%s ' "${arr[arr[0]==x ? i : 0]}"; done
echo

# === arrays9__h25_assoc_spaced_key_var ===
#!/bin/bash
declare -A m
k="my key"
m["$k"]=1
m[other]=2
echo "${m[$k]}"
echo "${#m[@]}"

# === arrays9__h26_indirect_array_name ===
#!/bin/bash
arr=(p q r)
ref='arr[@]'
echo "${!ref}"
name=arr
echo "${!name}"

# === arrays9__h27_tab_ifs_read_a ===
#!/bin/bash
IFS=$'\t' read -r -a f <<< $'a\tb c\td'
echo "${#f[@]}"
echo "${f[1]}"

# === arrays9__h28_ansi_quoted_elems ===
#!/bin/bash
arr=($'x\ty' $'z\nw')
printf '%s|' "${arr[@]}"
echo
echo "${#arr[1]}"

# === arrays9_min__repro_nested_ternary_subscript ===
#!/bin/bash
arr=(x y z)
i=1
echo "${arr[arr[0]==x ? i : 0]}"

# === arrays__a01_literal ===
arr=(apple banana "cherry pie" date)
echo "${arr[0]}"
echo "${arr[2]}"
echo "${arr[3]}"
echo "len: ${#arr[@]}"

# === arrays__a02_empty_append ===
arr=()
echo "start: ${#arr[@]}"
arr+=("one")
arr+=("two three")
arr+=(four)
echo "${#arr[@]}"
for x in "${arr[@]}"; do echo "[$x]"; done

# === arrays__a03_index_var ===
nums=(10 20 30 40 50)
i=0
while [ $i -lt ${#nums[@]} ]; do
  echo "nums[$i]=${nums[i]}"
  i=$((i + 1))
done
echo "last: ${nums[-1]}"
echo "second last: ${nums[-2]}"

# === arrays__a04_star_vs_at ===
items=("a b" c "d e f")
for x in "${items[*]}"; do echo "star: <$x>"; done
for x in ${items[@]}; do echo "unq: <$x>"; done
echo "joined: ${items[*]}"
echo "count: $(echo ${#items[*]})"

# === arrays__a05_slice ===
letters=(a b c d e f g)
echo "${letters[@]:1:2}"
echo "${letters[@]:4}"
echo "${letters[@]: -2}"
sub=("${letters[@]:2:3}")
echo "${#sub[@]} ${sub[*]}"

# === arrays__a06_indices ===
sparse=(x y z)
unset 'sparse[1]'
echo "count: ${#sparse[@]}"
for i in ${!sparse[@]}; do echo "idx $i = ${sparse[$i]}"; done
sparse[7]=w
echo "keys: ${!sparse[*]}"
echo "len: ${#sparse[@]}"

# === arrays__a07_sum_loop ===
#!/bin/bash
values=(3 17 42 8 -5 100)
total=0
count=0
for v in "${values[@]}"; do
  total=$((total + v))
  count=$((count + 1))
done
echo "total=$total count=$count"
avg=$((total / count))
echo "avg=$avg"

# === arrays__a08_assoc ===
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

# === arrays__a09_word_split ===
text="the quick  brown fox the lazy dog the end"
count=0
for w in $text; do
  if [ "$w" = "the" ]; then count=$((count+1)); fi
done
echo "the appears $count times"
for w in $text; do echo "$w"; done | sort | uniq -c | sort -rn | head -3

# === arrays__a10_ifs ===
data="alice:30:paris;bob:25:london;carol:41:rome"
OLDIFS="$IFS"
IFS=';'
for rec in $data; do
  echo "record: $rec"
done
IFS=':'
set -- alice:30:paris
echo "fields: $# -> $1 | $2 | $3"
IFS="$OLDIFS"
echo "restored"

# === arrays__a11_read_a ===
line="red green  blue"
read -r -a parts <<< "$line"
echo "n=${#parts[@]}"
for p in "${parts[@]}"; do echo "<$p>"; done
echo "second: ${parts[1]}"

# === arrays__a12_mapfile ===
f="$(mktemp -d)/data.txt"
printf '%s\n' "first line" "second" "" "fourth item" > "$f"
mapfile -t lines < "$f"
echo "count=${#lines[@]}"
for i in "${!lines[@]}"; do echo "$i: [${lines[$i]}]"; done
readarray -t rest < <(tail -n 2 "$f")
echo "rest=${#rest[@]} last=${rest[-1]}"
rm -f "$f"

# === arrays__a13_while_read_file ===
tmp=$(mktemp)
cat > "$tmp" <<'DATA'
name,score
ann,90
ben,72
cy,85
DATA
total=0
n=0
while IFS=, read -r name score; do
  [ "$name" = "name" ] && continue
  echo "$name scored $score"
  total=$((total + score))
  n=$((n + 1))
done < "$tmp"
echo "avg: $((total / n))"
rm -f "$tmp"

# === arrays__a14_pipe_while ===
printf '%s\n' 3 1 2 | while read -r n; do
  echo "got $n"
done
echo "after pipe"
printf 'a\nb\n' | { c=0; while read -r l; do c=$((c+1)); done; echo "lines=$c"; }

# === arrays__a15_herestring ===
input="one two three"
while read -r w; do
  echo "word: $w"
done <<< "$input"
count=$(wc -w <<< "$input")
echo "wc=$count"
cat <<< "done here"

# === arrays__a16_heredoc_loop ===
names=$(cat <<'LIST'
delta
alpha
charlie
bravo
LIST
)
sorted=()
while IFS= read -r n; do sorted+=("$n"); done <<< "$names"
echo "unsorted: ${sorted[*]}"
IFS=$'\n' sorted=($(sort <<< "$names"))
for s in "${sorted[@]}"; do echo "sorted: $s"; done

# === arrays__a17_for_ls ===
d=$(mktemp -d)
cd "$d"
touch b.txt a.txt c.log
for f in $(ls *.txt); do echo "file: $f"; done
for f in *.log; do echo "log: $f"; done
n=0
for f in $(ls); do n=$((n+1)); done
echo "n=$n"
cd /
rm -rf "$d"

# === arrays__a18_sort_uniq ===
printf '%s\n' pear apple pear fig apple pear | sort | uniq -c | sort -k1,1nr -k2
printf '%s\n' 5 10 2 | sort -n | tr '\n' ' '; echo
printf 'x y\nx z\n' | cut -d' ' -f1 | uniq

# === arrays__a19_arr_numeric ===
#!/bin/bash
squares=()
for ((i = 1; i <= 6; i++)); do
  squares[i]=$((i * i))
done
sum=0
for s in "${squares[@]}"; do sum=$((sum + s)); done
echo "sum=$sum"
echo "elements=${#squares[@]} first=${squares[1]} idx=${!squares[*]}"

# === arrays__a20_unset_mix ===
stack=(one two three four)
unset 'stack[-1]'
echo "after pop: ${stack[*]} (${#stack[@]})"
stack+=(five)
unset stack
echo "unset: ${#stack[@]}"
stack=("${stack[@]:-none}")
echo "${stack[0]}"

# === arrays__a21_cmdline_loop ===
set -- "a b" c "" d
for arg in "$@"; do echo "arg=[$arg]"; done
args=("$@")
echo "n=${#args[@]}"
echo "${args[2]:-empty}"

# === arrays__m01_unset_elem ===
arr=(x y z)
unset "arr[1]"
echo "${#arr[@]}"

# === arrays__m02_unset_quoted ===
arr=(x y z)
unset 'arr[1]'
echo "${#arr[@]}"

# === arrays__m03_unset_neg ===
arr=(x y z)
unset 'arr[-1]'
echo "${arr[*]}"

# === arrays__m04_empty_indexed ===
a=()
a[1]=5
echo "${a[1]}"

# === arrays__m05_empty_loop_index ===
a=()
for i in 1 2; do a[i]=$i; done
echo "${a[*]}"

# === arrays__m06_sparse_assign ===
a=(p q)
a[5]=z
echo "${!a[*]}"

# === arrays__m07_ifs_loop ===
IFS=";"
d="x;y"
for r in $d; do echo "r=$r"; done

# === arrays__m08_ifs_unquoted ===
IFS=";"
d="x;y"
echo $d
set -- $d
echo $#

# === arrays__m09_ifs_after ===
x="a;b"
IFS=";"
for r in $x; do echo "r=$r"; done

# === arrays__m10_ifs_set ===
x="a:b"
IFS=":"
set -- $x
echo "$1|$2"

# === arrays__n01_for_unquoted_var ===
d="x y"
for r in $d; do echo "r=$r"; done

# === arrays__n02_ifs_value ===
IFS=:
echo "[$IFS]"

# === arrays__n03_ifs_read ===
IFS=:
d="a:b"
read -r -a p <<< "$d"
echo "${#p[@]}"

# === arrays__n04_empty_elem0 ===
a=()
a[0]=x
echo "${a[0]}"

# === arrays__n05_elem_assign_nonempty ===
arr=(x y z)
arr[1]=Q
echo "${arr[*]}"

# === arrays__n06_set_default_ifs ===
d="a b"
set -- $d
echo "$#"

# === arrays__n07_set_ifs ===
IFS=:
d="a:b"
set -- $d
echo "$#"

# === arrays__n08_ifs_plain ===
x=5
IFS=,
echo "$x"

# === arrays__n09_ifs_literal_for ===
IFS=,
for w in a,b; do echo "$w"; done

