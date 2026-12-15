#!/usr/bin/env bash
# bash2amber test corpus: every "# === name ===" section below is a separate Bash
# script, converted on its own and compared with the same section in
# ../amber/control_flow.ab. The scripts were verified in a throwaway container to behave
# exactly like their converted Amber. Some of them touch the filesystem, so this
# file must never be run; the tests only compare the converter output.
exit 1

# === control10__c10_01_read_or_nonl ===
#!/bin/bash
n=0
while IFS= read -r line || [[ -n $line ]]; do
  n=$((n+1)); echo "$n:$line"
done < <(printf 'alpha\nbeta\ngamma')
echo "total=$n"

# === control10__c10_02_read_u_fd3 ===
#!/bin/bash
f=$(mktemp); printf '1\n2\n3\n' > "$f"
exec 3< "$f"
sum=0
while read -u 3 v; do
  sum=$((sum + v))
  [ "$v" = 2 ] && continue
  echo "v=$v"
done
exec 3<&-
rm -f "$f"
echo "sum=$sum"

# === control10__c10_03_cat_eats_stdin ===
#!/bin/bash
f=$(mktemp); printf 'a\nb\nc\n' > "$f"
while read -r line; do
  echo "line=$line"
  read -r extra < "$f"
  echo "extra=$extra"
done < "$f"
rm -f "$f"

# === control10__c10_04_fib_recursion_cmdsub ===
#!/bin/bash
fib() {
  local n=$1
  if (( n < 2 )); then
    echo "$n"
    return
  fi
  local a b
  a=$(fib $((n-1)))
  b=$(fib $((n-2)))
  echo $((a + b))
}
for i in 0 1 5 8; do
  echo "fib($i)=$(fib "$i")"
done

# === control10__c10_05_argparse_equals_shift2 ===
#!/bin/bash
name="" count=1 flags=()
while (( $# )); do
  case $1 in
    --name=*) name=${1#*=} ;;
    --count) count=$2; shift ;;
    -f|--force) flags+=("force") ;;
    --) shift; break ;;
    -*) echo "bad option: $1" >&2; exit 2 ;;
    *) break ;;
  esac
  shift
done
echo "name=$name count=$count flags=${flags[*]:-none} rest=$*"

# === control10__c10_06_main_exit_status ===
#!/bin/bash
check() {
  [ "$1" -gt 0 ] || { echo "bad: $1" >&2; return 3; }
  echo "good: $1"
}
main() {
  local v
  for v in 4 0 9; do
    check "$v" || return $?
  done
  echo "all done"
}
main "$@"
exit $?

# === control10__c10_07_glob_nomatch_idiom ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
touch b.log a.log
for f in *.log *.tmp; do
  [ -e "$f" ] || { echo "no match for $f"; continue; }
  echo "found $f"
done
for g in *.none; do
  [ -e "$g" ] || continue
  echo "unexpected $g"
done
echo "end"
cd / && rm -rf "$d"

# === control10__c10_08_cstyle_desc_step ===
#!/bin/bash
for ((i=10; i>0; i-=3)); do
  printf '%02d ' "$i"
  (( i == 4 )) && { echo "stop"; break; }
done
echo
echo "i=$i"
for ((k=0; k<=12; k+=4)) do echo "k=$k"; done

# === control10__c10_09_or_exit_guard ===
#!/bin/bash
need() { command -v "$1" >/dev/null 2>&1 || { echo "missing $1"; return 1; }; }
need bash && echo "have bash"
need no_such_tool_xyz || echo "fallback used"
[ -d /nonexistent_dir_q ] || echo "no dir"
f() { [ "$1" = ok ] || exit 7; echo "f ok"; }
f ok
f bad || echo "not reached?"
echo "unreachable"

# === control10__c10_10_status_case_dollar_q ===
#!/bin/bash
for n in 0 1 2; do
  ( exit "$n" ) 2>/dev/null
  case $? in
    0) echo "zero" ;;
    1) echo "one" ;;
    *) echo "other:$?" ;;
  esac
done
false; r=$?
case "$r" in 1) echo "r is one";; esac

# === control10__c10_11_dash_v_test ===
#!/bin/bash
unset maybe
set_val=""
if [[ -v maybe ]]; then echo "maybe set"; else echo "maybe unset"; fi
if [[ -v set_val ]]; then echo "set_val declared"; fi
for name in maybe set_val; do
  if [[ -z ${!name+x} ]]; then echo "$name: no"; else echo "$name: yes"; fi
done
[[ -z ${maybe:-} ]] && echo "empty-or-unset"

# === control10__c10_12_while_c_arith_argshift ===
#!/bin/bash
set -- 3 1 4 1 5
total=0
while (( $# > 0 )); do
  total=$((total + $1))
  shift
  (( total > 8 )) && break
done
echo "total=$total left=$#"
set -- a b c
while (( $# )); do printf '[%s]' "$1"; shift; done; echo

# === control10__c10_13_array_mutate_in_for ===
#!/bin/bash
queue=(one two three)
for item in "${queue[@]}"; do
  echo "proc $item"
  if [[ $item == two ]]; then
    queue+=(four)
  fi
done
echo "count=${#queue[@]}"
i=0
while (( i < ${#queue[@]} )); do
  [[ ${queue[i]} == three ]] && { queue=("${queue[@]:0:i}" "${queue[@]:i+1}"); continue; }
  ((i++))
done
echo "${queue[*]}"

# === control10__c10_14_group_redirect_loop ===
#!/bin/bash
d=$(mktemp -d)
{
  for i in 1 2 3; do
    echo "row $i"
    [ $i = 2 ] && continue
    echo "row $i end"
  done
} > "$d/out.txt"
while IFS= read -r l; do echo "got: $l"; done < "$d/out.txt"
rm -rf "$d"

# === control10__c10_15_case_ranges_posix_class ===
#!/bin/bash
for c in 7 x _ A 42 ; do
  case $c in
    [[:digit:]]) echo "$c digit" ;;
    [[:upper:]]) echo "$c upper" ;;
    [0-9][0-9]) echo "$c two-digit" ;;
    [[:alpha:]]|_) echo "$c alpha-or-underscore" ;;
  esac
done

# === control10__c10_16_until_break_elif ===
#!/bin/bash
n=0 state=start
until [ "$state" = end ]; do
  n=$((n+1))
  if [ "$state" = start ]; then
    state=mid
  elif [ "$n" -gt 4 ]; then
    state=end
  elif [ "$state" = mid ]; then
    state=late
  else
    break
  fi
  echo "n=$n state=$state"
done
echo "final=$state n=$n"

# === control10__c10_17_or_block_return_value ===
#!/bin/bash
get() { case $1 in a) echo 1 ;; b) return 2 ;; esac; }
val=$(get a) || val=default
echo "val=$val"
val=$(get b) || val=default
echo "val=$val"
val=$(get z); echo "z=[$val] rc=$?"
x=$(get b; echo "rc=$?") ; echo "x=$x"

# === control10__c10_18_while_subshell_pipe_exit ===
#!/bin/bash
found=none
printf 'x\ny\nz\n' | while read -r v; do
  [ "$v" = y ] && { echo "found $v"; exit 5; }
done
echo "pipe rc=$?"
printf 'x\ny\n' | { while read -r v; do [ "$v" = y ] && found=$v; done; echo "in group $found"; }
echo "outer found=$found"

# === control10__c10_19_nested_func_loop_return_code ===
#!/bin/bash
search() {
  local target=$1 row col
  for row in 1 2 3; do
    for col in a b c; do
      if [[ $row$col == "$target" ]]; then
        echo "at $row,$col"
        return 0
      fi
    done
  done
  return 9
}
search 2b; echo "rc=$?"
search 9z; echo "rc=$?"
if search 3c >/dev/null; then echo "3c found"; fi

# === control10__c10_20_trap_return_loop ===
#!/bin/bash
cleanup() { echo "cleanup ran with $?"; }
trap cleanup EXIT
work() {
  local i
  for i in 1 2 3; do
    if (( i == 2 )); then return 4; fi
    echo "step $i"
  done
}
work
echo "work returned $?"
exit 3

# === control10__c10_21_while_true_case_read_here ===
#!/bin/bash
state=idle
while :; do
  read -r cmd <<< "$state"
  case $state in
    idle) state=run ;;
    run) state=pause ;;
    pause) state=stop ;;
    stop) echo "halt"; break ;;
  esac
  echo "now $state (cmd=$cmd)"
done
echo "exit state=$state"

# === control10__c10_22_cond_chain_arith_neg ===
#!/bin/bash
a=3 b=7
if (( a > b )) || (( b - a == 4 )) && [[ $a == 3 ]]; then echo "yes1"; fi
if ! (( a == b )) && ! [ "$a" = "$b" ]; then echo "yes2"; fi
(( a > 10 )) || echo "a small"
(( b % 2 )) && echo "b odd"
(( a == 3 )) && (( b == 7 )) && echo "both"

# === control10__c10_23_for_in_cmdsub_lines_break ===
#!/bin/bash
for pkg in $(printf 'core\nnet\nui\n'); do
  case $pkg in
    net) echo "skip $pkg"; continue ;;
    ui) echo "stop at $pkg"; break ;;
  esac
  echo "build $pkg"
done
echo "last=$pkg"

# === control10__c10_24_select_reply_style_loop ===
#!/bin/bash
opts=(start stop quit)
for reply in 2 9 3; do
  if [[ $reply =~ ^[0-9]+$ ]] && (( reply >= 1 && reply <= ${#opts[@]} )); then
    choice=${opts[reply-1]}
  else
    echo "invalid: $reply"; continue
  fi
  echo "chose $choice"
  [[ $choice == quit ]] && break
done
echo "bye"

# === control10__c10_25_multiline_cond_backslash ===
#!/bin/bash
a="x" b=""
if [ -n "$a" ] \
   && [ -z "$b" ] \
   || false; then
  echo "cond ok"
fi
n=0
while [ "$n" -lt 2 ] &&
      [ "$a" = x ]; do
  n=$((n+1)); echo "n=$n"
done

# === control10__c10_26_case_paren_patterns ===
#!/bin/bash
for opt in -a --all -x help; do
  case $opt in
    (-a|--all) echo "all" ;;
    (-x) echo "x" ;;
    (help|-h) echo "usage" ;;
    (*) echo "?" ;;
  esac
done

# === control10__c10_27_case_double_amp_multi_match ===
#!/bin/bash
for w in apple banana cherry; do
  case $w in
    a*) echo "A-word $w" ;;&
    *an*) echo "has an: $w" ;;&
    c*) echo "C-word $w" ;;
    *) echo "fallback $w" ;;
  esac
done

# === control10__c10_28_brace_range_step_loop ===
#!/bin/bash
for i in {1..10..3}; do echo -n "$i "; done; echo
for c in {a..e}; do [[ $c == c ]] && continue; echo -n "$c"; done; echo
for i in {5..1}; do (( i % 2 == 0 )) || continue; echo "odd-skip $i"; done

# === control10__c10_29_indices_loop_continue ===
#!/bin/bash
names=(zero one "" three)
for i in "${!names[@]}"; do
  if [[ -z ${names[i]} ]]; then
    echo "hole at $i"
    continue
  fi
  echo "$i -> ${names[$i]}"
done
unset 'names[1]'
for i in "${!names[@]}"; do echo "left $i"; done

# === control10__c10_30_return_in_cmdsub_in_loop ===
#!/bin/bash
pick() {
  local x
  for x in red green blue; do
    [[ $x == "$1" ]] && { echo "idx-$x"; return 0; }
  done
  echo "none"
  return 1
}
for c in green pink; do
  r=$(pick "$c") ; rc=$?
  echo "c=$c r=$r rc=$rc"
done

# === control10__c10_31_elif_arith_side_effect ===
#!/bin/bash
n=0
if (( n++ == 1 )); then echo "one"
elif (( n++ == 1 )); then echo "two"
elif (( n++ == 2 )); then echo "three"
else echo "other"; fi
echo "n=$n"

# === control10__c10_32_until_bang_read_heredoc ===
#!/bin/bash
tries=0
until ! [ "$tries" -lt 3 ]; do
  tries=$((tries+1))
  read -r reply <<EOR
attempt $tries
EOR
  echo "$reply"
done
if ! grep -q needle <<< "hay needle"; then echo "no"; else echo "found needle"; fi

# === control2__k01_case_in_func_return ===
classify() {
  case "$1" in
    [0-9]*) echo "number" ;;
    *.txt) echo "text" ;;
    "") echo "empty" ;;
    *) echo "other" ;;
  esac
}
for x in 42 notes.txt "" foo; do
  r=$(classify "$x")
  echo "[$x] -> $r"
done

# === control2__k02_case_sets_global ===
result=none
count=0
for cmd in start stop status bogus; do
  case $cmd in
    start) result=running; count=$((count+1)) ;;
    stop) result=stopped; count=$((count+1)) ;;
    status) result="state=$result" ;;
    *) result=unknown ;;
  esac
  echo "cmd=$cmd result=$result count=$count"
done
echo "final: $result $count"

# === control2__k03_nested_break_n ===
for i in 1 2 3; do
  for j in a b c; do
    for k in x y z; do
      if [ "$i$j$k" = "2bz" ]; then
        echo "breaking 2 at $i$j$k"
        break 2
      fi
      echo -n "$i$j$k "
    done
  done
done
echo
echo done

# === control2__k04_nested_continue_n ===
outer=0
for i in 1 2 3 4; do
  for j in 1 2 3; do
    if (( j == i )); then
      continue 2
    fi
    echo "i=$i j=$j"
  done
  outer=$((outer + 1))
  echo "finished row $i"
done
echo "outer=$outer"

# === control2__k05_while_true_break ===
n=0
total=0
while true; do
  n=$((n + 1))
  if (( n % 2 == 0 )); then
    continue
  fi
  total=$((total + n))
  [ "$total" -gt 20 ] && break
  echo "n=$n total=$total"
done
echo "stopped n=$n total=$total"

# === control2__k06_until_complex ===
a=0
b=10
until [ "$a" -ge 5 ] || [[ $b -le 3 && -n "$a" ]]; do
  a=$((a + 1))
  b=$((b - 1))
  echo "a=$a b=$b"
done
echo "end a=$a b=$b"

# === control2__k07_set_e_if_cond ===
set -e
check() {
  false
  echo "inside check after false"
}
if check; then
  echo "check passed"
else
  echo "check failed"
fi
false || echo "or branch"
false && echo "never"
echo "still running"
(false; echo "subshell continued") || echo "subshell failed"
echo "end"

# === control2__k08_set_e_func_exit ===
set -e
step() {
  echo "step $1"
  [ "$1" -lt 3 ]
  echo "step $1 ok"
}
step 1
step 2
step 3
echo "not reached"

# === control2__k09_trap_exit ===
cleanup() {
  echo "cleanup called with status $?"
}
trap cleanup EXIT
tmp=$(mktemp -d)
echo "work in progress"
if [ -d "$tmp" ]; then
  rmdir "$tmp"
  echo "removed"
fi
exit 3

# === control2__k11_getopts_set_args ===
set -- -a -b val -c file1 file2
verbose=0
all=0
target=""
while getopts "ab:cv" opt; do
  case $opt in
    a) all=1 ;;
    b) target=$OPTARG ;;
    c) echo "flag c" ;;
    v) verbose=1 ;;
    *) echo "bad option" ;;
  esac
done
shift $((OPTIND - 1))
echo "all=$all target=$target verbose=$verbose"
echo "remaining: $# -> $*"
for f in "$@"; do echo "arg: $f"; done

# === control2__k12_menu_case_loop ===
input='add apple
add pear
list
remove apple
list
quit
add ignored'
items=()
while read -r cmd arg; do
  case "$cmd" in
    add)
      items+=("$arg")
      echo "added $arg"
      ;;
    remove)
      new=()
      for it in "${items[@]}"; do
        [[ "$it" != "$arg" ]] && new+=("$it")
      done
      items=("${new[@]}")
      echo "removed $arg"
      ;;
    list)
      echo "items: ${items[*]}"
      ;;
    quit)
      break
      ;;
    *)
      echo "unknown $cmd"
      ;;
  esac
done <<< "$input"
echo "count=${#items[@]}"

# === control2__k13_mixed_condition_chain ===
ok() { return 1; }
x="hello"
y=5
if ok && [[ -n $x ]] || (( y > 2 )); then
  echo "branch A"
else
  echo "branch B"
fi
if ok || [[ -z $x ]] || (( y > 10 )); then
  echo "branch C"
else
  echo "branch D"
fi
if (( y > 3 )) && [[ $x == h* ]] && ! ok; then
  echo "branch E"
fi

# === control2__k14_if_grep_redirect ===
tmp=$(mktemp -d)
cd "$tmp"
printf 'alpha\nbeta\ngamma\n' > words.txt
if grep -q beta words.txt 2>/dev/null; then
  echo "found beta"
fi
if grep -q delta words.txt 2>/dev/null; then
  echo "found delta"
else
  echo "no delta"
fi
if grep -q alpha missing.txt 2>/dev/null; then
  echo "impossible"
else
  echo "missing file handled"
fi
if ! grep -c gamma words.txt >/dev/null; then
  echo "bad"
else
  echo "count ok"
fi

# === control2__k15_nested_first_assign ===
flag=yes
if [ "$flag" = yes ]; then
  for i in 1 2; do
    if (( i == 2 )); then
      inner="from-loop-$i"
    fi
  done
  while [ -z "${later:-}" ]; do
    later=set
    deep=1
  done
fi
echo "inner=${inner:-unset}"
echo "later=${later:-unset} deep=${deep:-unset}"

# === control2__k16_exit_nested_func ===
validate() {
  for item in "$@"; do
    if [[ $item == bad* ]]; then
      echo "invalid item: $item"
      exit 4
    fi
    echo "ok: $item"
  done
}
validate good1 good2
echo "validated first set"
validate good3 bad1 good4
echo "never printed"

# === control2__k17_return_in_loop_func ===
find_first() {
  local want=$1
  shift
  local i=0
  for v in "$@"; do
    i=$((i + 1))
    case $v in
      $want) echo "$i"; return 0 ;;
    esac
  done
  return 1
}
pos=$(find_first c a b c d) && echo "pos=$pos"
if find_first z a b; then
  echo "found"
else
  echo "rc=$? not found"
fi
found=$(find_first b x y b) || true
echo "found=$found"

# === control2__k18_while_arith_cond ===
i=10
while (( i > 0 )); do
  (( i -= 3 ))
  if (( i < 4 && i != 0 )); then
    echo "small i=$i"
  else
    echo "i=$i"
  fi
done
echo "exit loop at $i"

# === control2__k19_pipe_in_if_negated ===
if echo "abc123" | grep -q '[0-9]'; then
  echo "has digit"
fi
if ! printf 'x\n' | grep -q y; then
  echo "no y"
fi
if printf '%s\n' a b c | grep -c . >/dev/null && [[ $? -eq 0 ]]; then
  echo "count pipeline ok"
fi
if ! [[ "abc" == a* ]] || (( 3 > 2 )); then
  echo "mixed negation true"
fi

# === control2__k20_break_in_case_in_loop ===
for w in one two stop three four; do
  case $w in
    stop)
      echo "stopping at $w"
      break
      ;;
    t*)
      echo "t-word $w"
      continue
      ;;
  esac
  echo "after case: $w"
done
echo "done loop"

# === control2__k21_trap_exit_status ===
trap 'echo "bye rc=$?"' EXIT
f() {
  echo "in f"
  return 7
}
f || echo "f returned $?"
false
echo "after false"

# === control2__k22_until_read_counter ===
count=0
until (( count >= 3 )) || [[ "$stop" == yes ]]; do
  count=$((count + 1))
  stop=$( (( count == 2 )) && echo yes || echo no )
  echo "count=$count stop=$stop"
done
echo "final count=$count stop=$stop"

# === control2_min__m01_case_func_capture ===
f() { case $1 in *) echo x ;; esac; }
r=$(f a)
echo "[$r]"

# === control2_min__m02_if_func_capture ===
f() { if [ "$1" = a ]; then echo x; fi; }
r=$(f a)
echo "[$r]"

# === control2_min__m03_case_func_plain ===
f() { case $1 in a) echo x ;; esac; }
f a

# === control2_min__m04_trap_exit_only ===
trap 'echo bye' EXIT
echo hi

# === control2_min__m06_trap_exit_exit_code ===
trap 'echo bye' EXIT
exit 3

# === control2_min__m07_trap_exit_func ===
cleanup() { echo bye; }
trap cleanup EXIT
echo hi

# === control2_min__m08_case_func_nested_capture ===
f() {
  case "$1" in
    a) echo x ;;
  esac
}
r=$(f a)
echo "[$r]"

# === control2_min__m09_case_oneliner_word ===
f() { case $1 in a) echo x ;; esac; }
r=$(f a)
echo "[$r]"

# === control2_min__m10_case_multiline_star ===
f() {
  case $1 in
    *) echo x ;;
  esac
}
r=$(f a)
echo "[$r]"

# === control2_min__m11_case_oneliner_quoted ===
f() { case "$1" in a) echo x ;; esac; }
r=$(f a)
echo "[$r]"

# === control2_min__m12_func_in_capture_bare_echo ===
f() { echo x; }
r=$(f a)
echo "[$r]"

# === control2_min__m13_case_star_second ===
f() { case $1 in a) echo x ;; *) echo y ;; esac; }
r=$(f b)
echo "[$r]"

# === control3__a01_if_mixed_tests ===
#!/bin/bash
x=5; s="abc"
if [ "$x" -gt 3 ] && [[ $s == a* ]]; then echo "one"
elif [ -z "$s" ]; then echo "two"
elif [[ $x == 5 || $s == zzz ]]; then echo "three"
else echo "four"; fi
if [ "$x" -eq 1 ]; then echo "no"; elif ls /nonexistent_dir_xyz 2>/dev/null; then echo "no2"; else echo "else-cmd"; fi

# === control3__a02_andor_status ===
#!/bin/bash
false || echo "a"
true && echo "b" || echo "c"
false && echo "d" || echo "e"
true || echo "f" && echo "g"
false || false && echo "h"; echo "status=$?"
! true || echo "i"

# === control3__a03_case_fallthrough_mixed ===
#!/bin/bash
for v in apple banana cherry 7 zz; do
  case $v in
    apple) echo "A"; ;&
    banana) echo "B"; ;;
    cherry|[0-9]) echo "C-or-digit";& 
    z*) echo "Z-fall";;
    *) echo "default $v";;
  esac
done

# === control3__a04_case_testall ===
#!/bin/bash
v=hello
case $v in
  h*) echo "h-match" ;;&
  *l*) echo "has-l" ;;&
  hello) echo "exact" ;;&
  x*) echo "never" ;;
  *) echo "star" ;;
esac
case "a b" in
  "a b") echo "quoted ok";;
esac

# === control3__a05_break_continue_n ===
#!/bin/bash
for i in 1 2 3; do
  for j in a b c; do
    if [ "$j" = b ]; then continue 2; fi
    echo "$i$j"
  done
  echo "not-reached $i"
done
for i in 1 2 3; do
  while true; do
    echo "w$i"; break 2
  done
  echo "after-while $i"
done
echo end

# === control3__a06_until_complex ===
#!/bin/bash
n=0; m=10
until [ "$n" -ge 3 ] || [[ $m -lt 0 ]]; do
  n=$((n+1)); m=$((m-4))
  echo "n=$n m=$m"
done
until ! [ "$n" -lt 5 ]; do n=$((n+1)); done
echo "final $n"

# === control3__a07_while_complex_cond ===
#!/bin/bash
i=0; limit=4; flag=yes
while [ $i -lt $limit ] && { [ "$flag" = yes ] || false; } ; do
  i=$((i+1))
  [ $i -eq 3 ] && flag=no
  echo "iter $i flag=$flag"
done
echo "done $i"

# === control3__a08_set_e_and_or ===
#!/bin/bash
set -e
false || echo "recovered"
false && echo "skipped"
echo "still alive"
if false; then echo x; fi
echo "after if"
false
echo "never"

# === control3__a09_set_e_subshell_pipe ===
#!/bin/bash
set -e
( false; echo "in subshell not reached" ) || echo "subshell failed caught"
x=$(false) || echo "cmdsub caught"
echo "ok after"
f() { return 3; }
f || echo "f returned $?"
echo "done"

# === control3__a10_pipefail ===
#!/bin/bash
set -o pipefail
false | true
echo "rc1=$?"
echo hi | cat | grep -q hi
echo "rc2=$?"
set +o pipefail
false | true
echo "rc3=$?"

# === control3__a11_set_u_defaults ===
#!/bin/bash
set -u
: "${UNSET_A:=fallback}"
echo "$UNSET_A"
v=${MAYBE-none}
echo "$v"
echo "${#UNSET_A}"
set +u
echo "[$UNSET_B]"

# === control3__a12_negation_pipeline ===
#!/bin/bash
! grep -q zzz <<< "abc"; echo "neg1=$?"
! [ 1 -eq 2 ]; echo "neg2=$?"
if ! [[ "abc" =~ ^a ]]; then echo bad; else echo good; fi
! echo x | grep -q y && echo "neg-pipe-ok"
! false; echo "neg3=$?"

# === control3__a13_subshell_vars ===
#!/bin/bash
x=1
( x=2; y=9; echo "in $x $y" )
echo "out $x ${y:-unset}"
( cd /; cnt=0; for i in 1 2 3; do cnt=$((cnt+i)); done; echo "sub cnt=$cnt" )
echo "cnt=${cnt:-none}"

# === control3__a14_group_redirect ===
#!/bin/bash
{ echo one; echo two; } > out.txt
{ echo three; echo four; } >> out.txt
{ read a; read b; echo "got $a $b"; } < out.txt
cat out.txt
{ echo err1 >&2; echo out1; } 2>/dev/null
{ echo "x"; echo "y" >&2; } 2>&1 | sort

# === control3__a15_exit_in_loop ===
#!/bin/bash
for i in 1 2 3 4; do
  if [ "$i" -eq 3 ]; then echo "exiting at $i"; exit 7; fi
  echo "i=$i"
done
echo "unreachable"

# === control3__a16_exit_in_func ===
#!/bin/bash
check() {
  local v=$1
  if [ "$v" = bad ]; then
    echo "bad value" >&2
    exit 4
  fi
  echo "ok $v"
}
check good
check bad
echo "not reached"

# === control3__a17_exit_status_compound ===
#!/bin/bash
{ true; false; }; echo "grp=$?"
( true; false ); echo "sub=$?"
if { false; }; then echo y; else echo "ifgrp=$?"; fi
while false; do :; done; echo "while=$?"
for i in; do :; done; echo "for-empty=$?"
case x in y) ;; esac; echo "case-nomatch=$?"
[[ -n "" ]]; echo "dbl=$?"

# === control3__a18_func_loop_return ===
#!/bin/bash
find_first() {
  local target=$1; shift
  for item in "$@"; do
    if [[ $item == "$target"* ]]; then
      echo "$item"
      return 0
    fi
  done
  return 1
}
find_first ban apple banana cherry
echo "rc=$?"
find_first zz apple banana
echo "rc=$?"

# === control3__a19_nested_until_break ===
#!/bin/bash
i=0
until [ $i -ge 5 ]; do
  i=$((i+1))
  j=0
  while :; do
    j=$((j+1))
    [ $j -gt $i ] && break
    [ $((j % 2)) -eq 0 ] && continue
    printf '%d.%d ' $i $j
  done
  [ $i -eq 4 ] && break
done
echo
echo "i=$i"

# === control3__a20_and_or_assign_cmdsub ===
#!/bin/bash
count=$(echo abc | wc -c) && echo "count=$count"
val=$(false) || val=default
echo "val=$val"
[ -n "$HOME_NOPE" ] || HOME_NOPE=filled
echo "$HOME_NOPE"
test -d /nonexistent_zz && echo yes || echo no

# === control3__a21_case_in_while_read ===
#!/bin/bash
cat > cmds.txt <<'IN'
start
stop
status extra
bogus
IN
while read -r cmd arg; do
  case "$cmd" in
    start|stop) echo "action $cmd";;
    status) echo "status with ${arg:-none}"; continue;;
    *) echo "unknown $cmd"; break;;
  esac
  echo "post $cmd"
done < cmds.txt
echo "lines done"

# === control3__a22_if_set_e_pipeline_neg ===
#!/bin/bash
set -e
if ! grep -q nothing <<< "abc"; then echo "no match"; fi
! false
echo "after negated"
x=0
(( x++ )) || echo "arith zero"
echo "x=$x"
true && false || echo "chain ok"
echo "end"

# === control3__a23_exit_trap_status ===
#!/bin/bash
f() { ( exit 5 ); return $?; }
f; echo "f=$?"
g() { false || return 2; }
g; echo "g=$?"
h() { [ 1 -eq 2 ] && return 0; }
h; echo "h=$?"
exit $((3 + 4))

# === control3__a24_func_set_e_exit_in_if ===
#!/bin/bash
set -e
risky() { if [ "$1" = yes ]; then return 1; fi; echo "fine"; }
risky no
risky yes || echo "caught yes"
risky yes
echo "not reached"

# === control3_min__m02_andor_status ===
#!/bin/bash
false || false && echo h; echo "status=$?"

# === control3_min__m03_andor_status_b ===
#!/bin/bash
false && echo h; echo "status=$?"

# === control3_min__m04_case_fallthrough_var ===
#!/bin/bash
v=apple
case $v in
  apple) echo "A"; ;&
  banana) echo "B";;
esac

# === control3_min__m05_case_fallthrough_lit ===
#!/bin/bash
case apple in
  apple) echo "A"; ;&
  banana) echo "B";;
esac

# === control3_min__m06_case_fallthrough_var_loop ===
#!/bin/bash
for v in apple; do
case $v in
  apple) echo "A"; ;&
  banana) echo "B";;
esac
done

# === control3_min__m07_case_var_nomatch_star ===
#!/bin/bash
v=apple
case $v in
  banana) echo "B";;
  *) echo "default $v";;
esac

# === control3_min__m10_if_false_status_only ===
#!/bin/bash
if false; then echo h; fi
echo "s=$?"

# === control3_min__m11_if_true_status ===
#!/bin/bash
if true; then echo h; fi
echo "s=$?"

# === control4__d01_status_after_case ===
#!/bin/bash
v=x
case $v in
  x) false ;;
  *) true ;;
esac
echo "case1=$?"
case $v in
  y) echo no ;;
esac
echo "case2=$?"
case $v in
  x) (exit 9) ;;
esac
echo "case3=$?"

# === control4__d02_status_after_for ===
#!/bin/bash
for i in 1 2; do
  [ "$i" -eq 2 ] && false
done
echo "for1=$?"
for i in 1 2; do
  :
  test "$i" = 3
done
echo "for2=$?"
for i in a b; do false; done; echo "for3=$?"

# === control4__d03_status_after_func_tail ===
#!/bin/bash
f1() { echo hi; [ 1 -eq 2 ]; }
f1 >/dev/null
echo "f1=$?"
f2() { if [ -n "x" ]; then return 5; fi; echo never; }
f2
echo "f2=$?"
f3() { for i in 1 2; do [ $i -eq 2 ] && return 6; done; return 0; }
f3; echo "f3=$?"
f4() { :; }
f4; echo "f4=$?"

# === control4__d04_status_after_group_neg ===
#!/bin/bash
! { true; }; echo "n1=$?"
! { false; }; echo "n2=$?"
{ false; true; } || echo "grp-or"
! ( exit 3 ); echo "n3=$?"
{ ! false; }; echo "n4=$?"

# === control4__d05_local_cmdsub_status ===
#!/bin/bash
f() {
  local x=$(false)
  echo "rc=$? x=[$x]"
  local y
  y=$(printf 'abc\n'; exit 4)
  echo "rc2=$? y=[$y]"
}
f

# === control4__d06_assign_cmdsub_status ===
#!/bin/bash
x=$(echo hi; exit 2)
echo "a=$? [$x]"
y=`ls /nonexistent_qq 2>/dev/null`
echo "b=$? [$y]"
z=$(true) w=$(false)
echo "c=$? [$z][$w]"
declare q=$(exit 3)
echo "d=$?"

# === control4__d07_set_e_func_in_if_chain ===
#!/bin/bash
set -e
check() { [ "$1" -gt 2 ]; echo "check $1 passed"; }
if check 1; then echo "yes1"; else echo "no1"; fi
if check 3; then echo "yes3"; fi
check 5 && echo "and-ok"
check 0 || echo "or-caught"
echo "tail"
check 0
echo "unreached"

# === control4__d08_set_e_subshell_or ===
#!/bin/bash
set -e
r=$( { echo a; false; echo b; } ; echo c )
echo "r=[$r]"
( set -e; false; echo "inner-unreached" ) || echo "sub-or"
(
  false
  echo "not reached in subshell"
) || echo "group-or $?"
echo "end"

# === control4__d09_exit_nested_subshell_func ===
#!/bin/bash
inner() { exit 12; }
middle() { ( inner ); echo "middle after subshell rc=$?"; return 3; }
outer() { middle; echo "outer rc=$?"; }
outer
echo "main rc=$?"
out=$(inner; echo "still here")
echo "out=[$out]"
exit 1

# === control4__d10_while_read_break_after ===
#!/bin/bash
printf '%s\n' alpha beta STOP gamma delta > words.txt
count=0
while IFS= read -r w; do
  count=$((count+1))
  if [ "$w" = STOP ]; then break; fi
  echo "word:$w"
done < words.txt
echo "count=$count last=$w"
while read -r w; do
  [ "$w" = beta ] && break
done < words.txt
echo "after second: $w"

# === control4__d11_dbl_bracket_paren_neg ===
#!/bin/bash
a=3; b=""; s="foo.txt"
if [[ ( $a -gt 2 && -z $b ) || ! ( $s == *.md ) ]]; then echo one; fi
if [[ ! -n $b && ( $s == *.txt || $a -eq 9 ) ]]; then echo two; fi
if ! [[ -z $b ]] && [[ $a -lt 10 ]]; then echo three; fi
[[ $s == f* && ( $a -eq 1 || $a -eq 3 ) ]]; echo "four=$?"
[[ -n $b || ! ( -e $s ) ]]; echo "five=$?"

# === control4__d12_case_in_loop_in_func_output ===
#!/bin/bash
classify() {
  local item
  for item in "$@"; do
    case "$item" in
      [0-9]*) printf 'num:%s\n' "$item" ;;
      *.txt|*.md) printf 'doc:%s\n' "$item"; continue ;;
      -*) printf 'opt:%s\n' "${item#-}" ;;
      *) printf 'other:%s\n' "$item"; break ;;
    esac
    printf 'seen\n'
  done
  printf 'end\n'
}
res=$(classify 1x a.txt -v zed 9 b)
echo "$res"
lines=$(classify -q)
echo "[$lines]"

# === control4__d13_loop_var_defined_in_body ===
#!/bin/bash
for f in one two three; do
  if [ "$f" = two ]; then found=$f; fi
  last=$f
done
echo "found=${found:-none} last=$last"
n=0
while [ $n -lt 3 ]; do
  n=$((n+1))
  tag="t$n"
done
echo "tag=$tag n=$n"
for x in a; do
  unset_me=1
done
unset unset_me
echo "u=${unset_me-gone}"

# === control4__d14_deep_nest_break_continue ===
#!/bin/bash
for a in 1 2 3; do
  for b in x y z; do
    case "$b" in
      y)
        for c in 1 2 3; do
          [ "$c" = 2 ] && continue
          [ "$a$c" = 33 ] && break 3
          if [ "$a" = 2 ]; then continue 3; fi
          echo "$a$b$c"
        done
        ;;
      z)
        [ "$a" = 1 ] && break
        echo "z$a"
        ;;
      *) echo "x$a"; continue ;;
    esac
    echo "post-case $a$b"
  done
  echo "post-b $a"
done
echo "done"

# === control4__d15_until_status_loop ===
#!/bin/bash
i=0
until false; do
  i=$((i+1))
  [ $i -lt 3 ] && continue
  break
done
echo "until=$? i=$i"
until [ $i -eq 0 ]; do i=$((i-1)); done; echo "u2=$?"
while [ $i -lt 2 ]; do i=$((i+1)); false; done; echo "w=$?"

# === control4__d16_func_return_through_cmdsub_if ===
#!/bin/bash
get() {
  case "$1" in
    ok) echo "value"; return 0 ;;
    warn) echo "partial"; return 2 ;;
    *) return 1 ;;
  esac
}
if v=$(get ok); then echo "ok:$v"; fi
if v=$(get warn); then echo "bad"; else echo "warn-branch rc=$? v=$v"; fi
v=$(get none) || echo "none-branch"
get warn; echo "direct=$?"

# === control4__d17_status_after_redirect_fail ===
#!/bin/bash
echo hi > /nonexistent_dir_zz/out.txt 2>/dev/null
echo "r1=$?"
{ echo a; } > /nonexistent_dir_zz/x 2>/dev/null || echo "r2 caught"
cat < /nonexistent_dir_zz/in 2>/dev/null; echo "r3=$?"

# === control4__d18_set_e_func_and_chain ===
#!/bin/bash
set -e
step() { echo "step $1"; [ "$1" != fail ]; }
step one && step two
echo "a"
step fail && echo "not printed"
echo "b"

# === control4__d19_exit_in_cmdsub_in_loop ===
#!/bin/bash
for i in 1 2 3; do
  v=$(if [ $i -eq 2 ]; then exit 5; fi; echo "v$i")
  echo "i=$i st=$? v=$v"
done
echo "end"

# === control4__d20_case_return_inside_while_read ===
#!/bin/bash
parse() {
  while IFS=: read -r key val; do
    case $key in
      name) name=$val ;;
      stop) return 7 ;;
      skip) continue ;;
      *) echo "unk:$key" ;;
    esac
    echo "got $key"
  done
  return 0
}
printf '%s\n' name:bob skip:x foo:1 stop:now name:never > conf.txt
parse < conf.txt
echo "rc=$? name=$name"

# === control4__d21_bracket_chain_assign ===
#!/bin/bash
n=5
[ $n -gt 3 ] && res=big || res=small
echo "res=$res"
[ $n -gt 9 ] && res2=big || res2=small
echo "res2=$res2"
[ -d /nonexistent_qq ] || [ $n -eq 5 ] && flag=1
echo "flag=${flag:-0}"

# === control4__d22_while_cond_side_effect ===
#!/bin/bash
q=(a b c)
while [[ ${#q[@]} -gt 0 ]]; do
  item=${q[0]}
  q=("${q[@]:1}")
  echo "item=$item left=${#q[@]}"
  [[ $item == b ]] && q+=(d)
done
echo "final=${#q[@]}"

# === control4__d23_func_status_in_for_and_or ===
#!/bin/bash
pass() { return 0; }
fail() { return 1; }
for t in pass fail pass; do
  $t && echo "$t yes" || echo "$t no"
done
fail; r=$?
pass && fail || echo "rc=$? r=$r"

# === control4__d24_nested_if_case_status ===
#!/bin/bash
x=3
if [ $x -gt 1 ]; then
  case $x in
    3) if false; then echo a; fi ;;
    *) echo b ;;
  esac
  echo "inner=$?"
else
  echo else
fi
echo "outer=$?"

# === control4_min2__v01_and_paren_end ===
#!/bin/bash
a=3
[[ $a -gt 2 && ( $a -eq 3 ) ]]; echo "x=$?"

# === control4_min2__v02_paren_first ===
#!/bin/bash
a=3
[[ ( $a -eq 3 ) && $a -gt 2 ]]; echo "x=$?"

# === control4_min2__v03_and_paren_str ===
#!/bin/bash
s=a
[[ $s == a && ( $s == b || $s == a ) ]]; echo "x=$?"

# === control4_min2__v04_or_paren_str ===
#!/bin/bash
s=a
[[ $s == b || ( $s == a ) ]]; echo "x=$?"

# === control4_min2__v05_and_paren_neg ===
#!/bin/bash
s=a
[[ $s == a && ! ( $s == b ) ]]; echo "x=$?"

# === control4_min2__v06_read_loopvar ===
#!/bin/bash
printf 'a\nb\nc\n' > words.txt
while read -r w; do
  :
done < words.txt
echo "last=$w"

# === control4_min2__v07_read_loopvar_break ===
#!/bin/bash
printf 'a\nb\nc\n' > words.txt
while read -r w; do
  [ "$w" = b ] && break
done < words.txt
echo "last=$w"

# === control4_min2__v08_while_read_pipe_var ===
#!/bin/bash
printf 'a\nb\nc\n' | while read -r w; do
  :
done
echo "last=${w:-none}"

# === control4_min2__v09_set_e_f_if_then ===
#!/bin/bash
set -e
check() { [ "$1" -gt 2 ]; echo "check $1 passed"; }
if check 1; then echo "yes1"; fi
check 0
echo unreached

# === control4_min2__v10_set_e_f_or ===
#!/bin/bash
set -e
check() { [ "$1" -gt 2 ]; echo "check $1 passed"; }
check 0 || echo "or"
check 0
echo unreached

# === control4_min2__v11_set_e_f_and_then ===
#!/bin/bash
set -e
check() { [ "$1" -gt 2 ]; echo "check $1 passed"; }
check 5 && echo "and-ok"
check 0
echo unreached

# === control4_min2__v12_set_e_f_prior_call ===
#!/bin/bash
set -e
check() { [ "$1" -gt 2 ]; echo "check $1 passed"; }
check 5
check 0
echo unreached

# === control4_min3__w01_if_dbl_paren_or ===
#!/bin/bash
s=a
if [[ $s == b || ( $s == a ) ]]; then echo y; fi

# === control4_min3__w02_dbl_neg_and_paren_conv ===
#!/bin/bash
s=a
[[ ! -n $s && ( $s == x ) ]]; echo "x=$?"

# === control4_min3__w03_export_cmdsub ===
#!/bin/bash
export X=$(false)
echo "rc=$?"

# === control4_min3__w04_readonly_cmdsub ===
#!/bin/bash
readonly R=$(false)
echo "rc=$?"

# === control4_min3__w05_neg_group_true ===
#!/bin/bash
! { true; }; echo "rc=$?"

# === control4_min3__w06_set_e_fn_prior_if ===
#!/bin/bash
set -e
check() { [ "$1" -gt 2 ]; echo "check $1 passed"; }
if check 1; then echo "yes"; fi
check 0
echo unreached

# === control4_min3__w07_set_e_fn_prior_or_noecho ===
#!/bin/bash
set -e
check() { [ "$1" -gt 2 ]; }
check 0 || echo "or"
check 0
echo unreached

# === control4_min3__w08_read_break_var ===
#!/bin/bash
printf 'a\nb\nc\n' > words.txt
while read -r w; do
  if [ "$w" = b ]; then break; fi
done < words.txt
echo "last=$w"

# === control4_min3__w09_local_cmdsub_ok ===
#!/bin/bash
f() { local x; x=$(false); echo "rc=$?"; }
f

# === control4_min__m02_local_cmdsub ===
#!/bin/bash
f() { local x=$(false); echo "rc=$?"; }
f

# === control4_min__m04_set_e_func_nonlast ===
#!/bin/bash
set -e
f() { [ 0 -gt 2 ]; echo inside; }
f
echo unreached

# === control4_min__m06_neg_dbl_paren ===
#!/bin/bash
s=a; a=3; b=""
if [[ ! -n $b && ( $s == x || $a -eq 9 ) ]]; then echo two; fi

# === control4_min__m07_dbl_paren_or ===
#!/bin/bash
a=3
[[ ( $a -gt 2 ) || $a -eq 9 ]]; echo "x=$?"

# === control4_min__m09_dbl_neg_paren ===
#!/bin/bash
a=3
[[ ! ( $a -eq 3 ) ]]; echo "x=$?"

# === control4_min__m10_dbl_bang_var ===
#!/bin/bash
b=""
[[ ! -n $b ]]; echo "x=$?"

# === control5__c5_01_if_first_assign ===
#!/bin/bash
mode=$1
if [ "$mode" = fast ]; then
  speed=10
  label="quick"
elif [ "$mode" = slow ]; then
  speed=2
fi
echo "speed=${speed:-unset} label=${label:-none}"

# === control5__c5_02_case_first_assign ===
#!/bin/bash
for kind in red green blue; do
  case $kind in
    red) hex=ff0000 ;;
    green) hex=00ff00 ;;
  esac
  echo "$kind -> ${hex-missing}"
done

# === control5__c5_03_loop_assign_after ===
#!/bin/bash
for it in "$@"; do
  last=$it
  count=$(( ${count:-0} + 1 ))
done
echo "count=${count:-0} last=${last:-none}"

# === control5__c5_04_nested3_break_continue ===
#!/bin/bash
out=""
for i in 1 2 3; do
  for j in 1 2 3; do
    for k in 1 2 3; do
      if [ $k -eq 2 ]; then continue 2; fi
      if [ $j -eq 3 ]; then break 2; fi
      out="$out$i$j$k "
    done
    out="$out| "
  done
  out="$out# "
done
echo "$out"

# === control5__c5_05_case_many_patterns_fallthrough ===
#!/bin/bash
classify() {
  case "$1" in
    a|e|i|o|u) echo vowel; ;&
    y) echo maybe ;;
    b|c|d|f|g) echo cons-early ;;&
    [h-z]*) echo late-letter ;;
    *) echo other ;;
  esac
}
classify a
classify y
classify g
classify hello
classify 9

# === control5__c5_06_until_compound ===
#!/bin/bash
i=0; stop=""
until [ $i -ge 10 ] || [ -n "$stop" ] && [ $i -gt 0 ]; do
  i=$((i+1))
  if [ $i -eq 4 ]; then stop=yes; fi
  echo "i=$i"
done
echo "final i=$i stop=$stop"

# === control5__c5_07_while_cond_mutate ===
#!/bin/bash
n=5
while [ "$n" -gt 0 ] && n=$((n - 2)); do
  echo "n now $n"
done
echo "end n=$n"
q=3
while (( q-- > 0 )); do echo "q=$q"; done
echo "after q=$q"

# === control5__c5_08_deep_exit_code ===
#!/bin/bash
check() {
  local v=$1
  if [ "$v" -gt 0 ]; then
    while true; do
      for x in a b; do
        if [ "$x" = b ] && [ "$v" -gt 1 ]; then
          echo "bailing at $x/$v"
          return 7
        fi
      done
      break
    done
  fi
  return 0
}
check 1; echo "rc1=$?"
check 2; echo "rc2=$?"
(check 3); echo "rc3=$?"
check 2 || exit 42
echo "not reached"

# === control5__c5_09_andor_side_effects ===
#!/bin/bash
cnt=0
tmp=$(mktemp -d)
touch "$tmp/present"
[ -f "$tmp/present" ] && cnt=$((cnt+1)) || cnt=$((cnt-1))
[ -f "$tmp/absent" ] && cnt=$((cnt+10)) || cnt=$((cnt+100))
[ -d "$tmp" ] && [ -f "$tmp/present" ] && cnt=$((cnt*2))
echo "cnt=$cnt"
rm -rf "$tmp"

# === control5__c5_10_if_grep_q_heredoc ===
#!/bin/bash
log=$(cat <<'LOG'
INFO start
WARN disk low
ERROR failed
LOG
)
if echo "$log" | grep -q ERROR; then
  echo "has error"
fi
if ! grep -q PANIC <<< "$log"; then
  echo "no panic"
fi
if grep -qi warn <<<"$log" && grep -q start <<<"$log"; then
  echo "warn and start"
fi

# === control5__c5_11_if_cmdsub_eq ===
#!/bin/bash
if [ "$(echo hello | tr a-z A-Z)" = "HELLO" ]; then echo upper-ok; fi
if [ "$(printf '')" = "" ]; then echo empty-ok; fi
if [ "$(echo 3)" -gt 2 ]; then echo num-ok; fi
x=`echo  spaced  `
if [ "$x" = "spaced" ]; then echo bt-ok; else echo "bt-no [$x]"; fi
if [ $(echo a b) = "a b" ]; then echo unquoted-ok; else echo unquoted-no; fi

# === control5__c5_12_if_assign_cmdsub ===
#!/bin/bash
if out=$(printf 'line1\nline2\n' | wc -l); then
  echo "lines:$out"
fi
if val=$(false); then echo "bad"; else echo "failed val=[$val]"; fi
if name=$(echo bob) && [ "$name" = bob ]; then echo "name=$name"; fi
if ! res=$(ls /nonexistent_zz 2>/dev/null); then echo "res=[$res]"; fi

# === control5__c5_13_while_assign_cond ===
#!/bin/bash
lines=$'alpha\nbeta\n\ngamma'
i=0
while line=$(echo "$lines" | sed -n "$((i+1))p") && [ -n "$line" ]; do
  i=$((i+1))
  echo "$i:$line"
done
echo "stopped at i=$i line=[$line]"

# === control5__c5_14_case_func_return_loop ===
#!/bin/bash
probe() {
  for f in "$@"; do
    case $f in
      *.log|*.txt)
        return 3 ;;
      -h|--help|-?)
        echo "help-for $f"
        ;;
      *)
        echo "skip $f"
        ;;
    esac
  done
  return 0
}
probe -h x; echo "r=$?"
probe a -? b; echo "r=$?"
probe a b.log c; echo "r=$?"
probe a b || echo "or-path $?"

# === control5__c5_15_nested_if_case_continue ===
#!/bin/bash
for n in 1 2 3 4 5 6; do
  if [ $((n % 2)) -eq 0 ]; then
    case $n in
      2|4) echo "even small $n"; continue ;;
    esac
    echo "even big $n"
  else
    case "$n" in
      1) echo "odd one" ;;
      *) if [ "$n" -gt 4 ]; then break; fi; echo "odd other $n" ;;
    esac
  fi
  echo "bottom $n"
done
echo "done n=$n"

# === control5__c5_16_break_in_while_in_case_in_for ===
#!/bin/bash
for tag in alpha beta; do
  case $tag in
    alpha)
      k=0
      while :; do
        k=$((k+1))
        [ $k -ge 3 ] && break
      done
      echo "alpha k=$k"
      ;;
    beta)
      while read -r w; do
        [ "$w" = stop ] && break
        echo "beta:$w"
      done <<'IN'
one
stop
two
IN
      echo "beta done"
      ;;
  esac
done

# === control5__c5_17_pipe_while_var_after ===
#!/bin/bash
total=0
printf '3\n4\n5\n' | while read -r v; do
  total=$((total + v))
done
echo "piped total=$total"
found=none
while read -r v; do
  if [ "$v" -eq 4 ]; then found=$v; fi
done <<'IN'
3
4
5
IN
echo "found=$found"

# === control5__c5_18_negated_pipeline_if ===
#!/bin/bash
if ! echo abc | grep -q z; then echo "no z"; fi
if echo abc | grep -q b && ! echo abc | grep -q c; then echo "b-not-c"; else echo "b-and-c"; fi
if ! ! true; then echo "double-neg"; fi

# === control5__c5_19_while_colon_counter ===
#!/bin/bash
ticks=0
while :; do
  ticks=$((ticks+1))
  if [ "$ticks" -eq 2 ]; then
    flag=done
  fi
  if [ "${flag:-}" = done ]; then break; fi
done
echo "ticks=$ticks flag=$flag"

# === control5__c5_20_until_heredoc_break ===
#!/bin/bash
count=0
until [ "$count" -ge 100 ]; do
  read -r cmd || break
  count=$((count+1))
  case "$cmd" in
    skip) continue ;;
    quit) echo "quit at $count"; break ;;
  esac
  echo "cmd $count: $cmd"
done <<'IN'
go
skip
go
quit
never
IN
echo "count=$count"

# === control5__c5_21_case_empty_and_empty_pattern ===
#!/bin/bash
for v in "" x "  "; do
  case $v in
    "") echo "empty" ;;
    x|"") echo "x-or-empty" ;;
    *) echo "other [$v]" ;;
  esac
done
unset u
case ${u:-} in ""|nil) echo "unset->empty" ;; esac

# === control5__c5_22_elif_side_effect ===
#!/bin/bash
calls=0
probe() { calls=$((calls+1)); [ "$1" -eq "$2" ]; }
v=3
if probe $v 1; then echo one
elif probe $v 2; then echo two
elif probe $v 3; then echo three
else echo none
fi
echo "calls=$calls"

# === control5__c5_23_set_args_in_loop ===
#!/bin/bash
set -- a b c d
while [ $# -gt 0 ]; do
  case $1 in
    b) shift; echo "skipped-after-b $1" ;;
    d) break ;;
  esac
  echo "arg $1 rest=$#"
  shift
done
echo "left: $*"

# === control5__c5_24_test_ao_compound ===
#!/bin/bash
x=5; e=""
if [ "$x" -gt 3 -a -z "$e" ] || [ "$x" -eq 0 ]; then echo a1; fi
if [ ! -z "$e" -o "$x" = 5 ]; then echo a2; fi
if test ! -n "$e" -a "$x" -lt 10; then echo a3; fi
[ "$x" -gt 3 -a "$x" -lt 4 ]; echo "a4=$?"

# === control5__c5_25_for_break_status_chain ===
#!/bin/bash
find_first() {
  local want=$1; shift
  local i=0
  for item in "$@"; do
    i=$((i+1))
    [ "$item" = "$want" ] && { echo "$i"; return 0; }
  done
  return 1
}
pos=$(find_first c a b c d) && echo "pos=$pos"
find_first z a b || echo "missing rc=$?"
if idx=$(find_first b a b); then echo "idx=$idx"; fi

# === control5_min__m5_01_if_only_unset ===
#!/bin/bash
if [ "$1" = fast ]; then x=1; fi
echo "x=${x-unset}"

# === control5_min__m5_02_loop_if_stale ===
#!/bin/bash
for k in a b; do
  if [ "$k" = a ]; then h=1; fi
  echo "k=$k h=${h-missing}"
done

# === control5_min__m5_03_loop_case_stale ===
#!/bin/bash
for k in a b; do
  case $k in a) h=1 ;; esac
  echo "h=${h-missing}"
done

# === control5_min__m5_04_if_else_unset_test ===
#!/bin/bash
if [ "$1" = fast ]; then x=1; else y=2; fi
if [ -z "${x+set}" ]; then echo "x not set"; fi

# === control5_min__m5_05_if_only_default_test ===
#!/bin/bash
if [ -n "$1" ]; then name=$1; fi
echo "name=[${name:-anon}]"

# === control6__r6_01_retry_counter ===
#!/bin/bash
attempts=0
max=4
flaky() {
  attempts=$((attempts + 1))
  [ "$attempts" -ge 3 ]
}
until flaky; do
  echo "attempt $attempts failed"
  if [ "$attempts" -ge "$max" ]; then echo "giving up"; break; fi
done
echo "done after $attempts"

# === control6__r6_02_retry_status_check ===
#!/bin/bash
tries=0
status=1
while [ "$status" -ne 0 ] && [ "$tries" -lt 5 ]; do
  tries=$((tries+1))
  case $tries in
    2) status=0 ;;
    *) status=1 ;;
  esac
  echo "try=$tries status=$status"
done
echo "final status=$status tries=$tries"

# === control6__r6_03_menu_heredoc_dispatch ===
#!/bin/bash
total=0
while read -r cmd arg; do
  case "$cmd" in
    add) total=$((total + arg)); echo "added $arg" ;;
    sub) total=$((total - arg)) ;;
    show) echo "total=$total" ;;
    quit) echo "bye"; break ;;
    "") continue ;;
    *) echo "unknown: $cmd" ;;
  esac
done <<CMDS
add 5
add 10

sub 3
show
bogus
quit
add 100
CMDS
echo "after loop total=$total"

# === control6__r6_04_guard_clauses ===
#!/bin/bash
check_arg() {
  [ -z "$1" ] && { echo "empty"; return 1; }
  [ "${#1}" -gt 5 ] && return 2
  echo "ok: $1"
}
for v in "" abc toolongvalue; do
  check_arg "$v"
  rc=$?
  echo "rc=$rc"
done

# === control6__r6_05_guard_and_return_nested ===
#!/bin/bash
find_pair() {
  local target=$1 n
  for n in 1 2 3 4 5; do
    for m in 1 2 3 4 5; do
      [ $((n * m)) -eq "$target" ] || continue
      echo "$n x $m"
      return 0
    done
  done
  echo "none"
  return 3
}
find_pair 12
find_pair 7
echo "last=$?"

# === control6__r6_06_while_read_cmdout ===
#!/bin/bash
count=0
names=""
while IFS= read -r line; do
  count=$((count + 1))
  case $line in
    *"  "*) echo "spaced: [$line]" ;;
    \#*) continue ;;
    *) names="$names|$line" ;;
  esac
done < <(printf '%s\n' 'alpha' '# comment' '  indented' 'beta gamma' '')
echo "count=$count"
echo "names=$names"

# === control6__r6_07_loop_build_state ===
#!/bin/bash
list=()
acc=""
for f in one two three four; do
  if [ "${#f}" -gt 3 ]; then
    list+=("$f")
    acc="$acc,$f"
  elif [ "$f" = "two" ]; then
    acc="${acc}[two]"
  fi
done
echo "n=${#list[@]} first=${list[0]} last=${list[-1]}"
echo "acc=$acc"

# === control6__r6_08_case_while_break_continue ===
#!/bin/bash
i=0
while true; do
  i=$((i + 1))
  case $i in
    1|3) continue ;;
    2) echo "two" ;;
    5) echo "five then stop"; break ;;
    *) echo "other $i" ;;
  esac
  echo "end-iter $i"
done
echo "i=$i"

# === control6__r6_09_arith_string_elif ===
#!/bin/bash
classify() {
  local v=$1
  if [ -z "$v" ]; then
    echo empty
  elif [ "$v" = "0" ]; then
    echo zero
  elif (( v < 0 )); then
    echo negative
  elif [[ $v == *[!0-9]* ]]; then
    echo notnum
  elif (( v % 2 == 0 )) && [ "$v" != "8" ]; then
    echo even
  else
    echo odd-or-eight
  fi
}
for x in "" 0 -3 abc 4 7 8; do
  printf '%s -> %s\n' "[$x]" "$(classify "$x")"
done

# === control6__r6_11_status_after_while_false ===
#!/bin/bash
n=0
while [ "$n" -lt 3 ]; do
  n=$((n+1))
  echo "n=$n"
done
[ "$n" -eq 99 ]

# === control6__r6_12_set_u_defaults ===
#!/bin/bash
set -u
mode=${MODE:-fast}
level=${LEVEL:-}
echo "mode=$mode level=[$level]"
if [ -z "${EXTRA:-}" ]; then
  echo "no extra"
fi
count=${COUNT:-0}
for ((i = 0; i < count + 2; i++)); do
  echo "i=$i"
done
echo "${USERNAME-unset-ok}"

# === control6__r6_13_set_u_loop_default ===
#!/bin/bash
set -u
items=(a b c)
idx=0
while [ "$idx" -lt "${#items[@]}" ]; do
  echo "item ${items[$idx]}"
  idx=$((idx+1))
done
printf '%s\n' "${items[@]:-none}"
x=${undefined_var:-fallback}
echo "x=$x"

# === control6__r6_14_retry_backoff_delays ===
#!/bin/bash
delay=1
attempt=0
ok_on=4
while :; do
  attempt=$((attempt + 1))
  if (( attempt == ok_on )); then
    echo "success at $attempt delay=$delay"
    break
  fi
  echo "fail $attempt, next delay $delay"
  delay=$((delay * 2))
  if (( delay > 6 )); then
    echo "delay cap"
    delay=6
  fi
done
echo "attempts=$attempt"

# === control6__r6_15_func_return_in_while_read_loop ===
#!/bin/bash
first_long() {
  while IFS= read -r line; do
    if [ "${#line}" -ge 4 ]; then
      printf '%s\n' "$line"
      return 0
    fi
  done
  return 1
}
first_long <<'DATA'
ab
abc
abcdef
xyz
DATA
echo "rc1=$?"
first_long <<'DATA'
a
bb
DATA
echo "rc2=$?"

# === control6__r6_16_menu_select_loop_status ===
#!/bin/bash
choices=(start stop status exit)
pick=0
run() {
  case "$1" in
    start) echo "starting"; return 0 ;;
    stop) echo "stopping"; return 4 ;;
    status) echo "running=no"; return 0 ;;
    exit) return 9 ;;
    *) echo "bad choice"; return 2 ;;
  esac
}
for c in "${choices[@]}"; do
  run "$c" || echo "run $c -> $?"
  pick=$((pick + 1))
done
run exit
echo "exit status $?, picks $pick"

# === control6__r6_17_nested_loops_flag_break ===
#!/bin/bash
found=0
for row in 1 2 3; do
  for col in a b c; do
    if [ "$row$col" = "2b" ]; then
      found=1
      break
    fi
    echo -n "$row$col "
  done
  [ "$found" -eq 1 ] && break
done
echo
echo "found=$found row=$row col=$col"

# === control6__r6_18_while_cmdsub_lines_counter ===
#!/bin/bash
total=0
lines=$(printf '3\n5\nx\n7\n')
while IFS= read -r v; do
  if [[ $v =~ ^[0-9]+$ ]]; then
    total=$((total + v))
  elif [ "$v" = "x" ]; then
    echo "skip x"
    continue
  fi
done <<< "$lines"
echo "total=$total"

# === control6__r6_19_elif_chain_mixed_return ===
#!/bin/bash
grade() {
  local score=$1 letter
  if (( score >= 90 )); then letter=A
  elif (( score >= 80 )); then letter=B
  elif [[ -z $score ]]; then return 5
  elif (( score >= 70 )); then letter=C
  else letter=F; fi
  echo "$letter"
}
for s in 95 81 70 12; do
  grade "$s"
done
grade ""
echo "rc=$?"

# === control6__r6_20_until_status_var_after ===
#!/bin/bash
state=start
until [ "$state" = done ]; do
  case $state in
    start) state=middle ;;
    middle) state=done ;;
  esac
  echo "state=$state"
done
echo "final=$state"

# === control6__r6_21_cmdout_loop_break_status ===
#!/bin/bash
seen=""
while read -r word; do
  seen+="$word "
  [ "$word" = stop ] && break
done < <(printf 'go\nrun\nstop\nnever\n')
echo "seen: $seen"
echo "rc=$?"

# === control6__r6_22_guard_set_e_loop ===
#!/bin/bash
set -e
process() {
  local f=$1
  [[ -n $f ]] || return 0
  echo "processing $f"
}
for item in a "" b; do
  process "$item"
done
count=0
(( count++ )) || true
echo "count=$count"

# === control6_min__n1_top_true_and_false ===
#!/bin/bash
true && false

# === control6_min__n2_top_or_false ===
#!/bin/bash
false || false

# === control6_min__n3_top_and_after_assign ===
#!/bin/bash
x=1
[ "$x" -eq 2 ] && echo no

# === control6_min__n5_if_false_no_branch ===
#!/bin/bash
if false; then echo a; fi

# === control6_min__n6_group_false ===
#!/bin/bash
{ false; }

# === control6_min__n7_subshell_false ===
#!/bin/bash
(false)

# === control7__c7_01_state_machine_case_loop ===
#!/bin/bash
state=start
out=""
inputs="a b c x d e"
for tok in $inputs; do
  case $state in
    start)
      if [ "$tok" = a ]; then state=mid; else state=start; fi ;;
    mid)
      case $tok in
        b) state=mid2 ;;
        x) state=err ;;
        *) state=start ;;
      esac ;;
    mid2)
      if [ "$tok" = c ]; then state=done; else state=start; fi ;;
    err)
      out="$out E"; break ;;
  esac
  out="$out $state"
done
echo "final=$state out=[$out]"
exit 0

# === control7__c7_02_validate_pipeline_continue ===
#!/bin/bash
fails=0
ok=0
for rec in "alice:30" "bob:" ":5" "carol:x" "dan:41" "eve:-1"; do
  name=${rec%%:*}
  age=${rec#*:}
  if [ -z "$name" ]; then
    echo "skip: no name"
    fails=$((fails + 1))
    continue
  fi
  if [ -z "$age" ]; then
    echo "skip $name: no age"; fails=$((fails+1)); continue
  fi
  case $age in
    *[!0-9]*) echo "bad age for $name: $age"; fails=$((fails+1)); continue ;;
  esac
  if [ "$age" -gt 40 ]; then
    echo "$name senior"
  else
    echo "$name ok"
  fi
  ok=$((ok+1))
done
echo "ok=$ok fails=$fails"
exit "$fails"

# === control7__c7_03_nested_if_in_case_in_for ===
#!/bin/bash
for n in 1 2 3 4 5 6 7 8; do
  case $((n % 4)) in
    0)
      if [ "$n" -gt 6 ]; then
        echo "big zero $n"
        break
      else
        echo "zero $n"
      fi
      ;;
    1|3)
      if [ $((n % 2)) -eq 1 ]; then
        echo "odd $n"
      fi
      ;;
    *)
      echo "two-ish $n"
      ;;
  esac
done
echo "stopped at $n"

# === control7__c7_04_seq_break_computed ===
#!/bin/bash
sum=0
for i in $(seq 1 20); do
  sq=$((i * i))
  if (( sq > 50 )); then
    echo "break at i=$i sq=$sq"
    break
  fi
  sum=$((sum + sq))
done
echo "sum=$sum i=$i"

# === control7__c7_05_brace_range_break_status ===
#!/bin/bash
found=
for k in {10..1}; do
  if [ $((100 % k)) -eq 0 ] && [ "$k" -lt 8 ]; then
    found=$k
    break
  fi
done
echo "found=$found k=$k"
[ -n "$found" ]
echo "status=$?"

# === control7__c7_06_while_multi_cond_and_or ===
#!/bin/bash
i=0
j=10
stop=
force=1
while [ "$i" -lt 5 ] && [ -z "$stop" ] || [ "$force" = 1 ] && [ "$j" -gt 7 ]; do
  i=$((i + 1))
  j=$((j - 1))
  if [ "$i" -eq 3 ]; then stop=yes; fi
  echo "i=$i j=$j stop=$stop"
  if [ "$i" -gt 6 ]; then break; fi
done
echo "end i=$i j=$j"

# === control7__c7_07_conditional_var_later_cond ===
#!/bin/bash
for mode in fast slow none; do
  case $mode in
    fast) limit=3 ;;
    slow) limit=1 ;;
  esac
  if [ -n "${limit+set}" ] && [ "$limit" -gt 2 ]; then
    echo "$mode: limit set and large ($limit)"
  elif [ -n "${limit+set}" ]; then
    echo "$mode: limit set small ($limit)"
  else
    echo "$mode: no limit"
  fi
  unset limit
done

# === control7__c7_08_exit_after_case_nomatch ===
#!/bin/bash
v=zzz
case $v in
  a) echo a ;;
  b) echo b ;;
esac
if [ "$?" -eq 0 ]; then
  echo "case no match gives zero"
fi
x=$(printf 'abc' | grep -c q)
echo "count=$x"
exit $?

# === control7__c7_09_until_or_computed_break ===
#!/bin/bash
n=1
steps=0
until [ "$n" -ge 100 ] || [ "$steps" -eq 5 ]; do
  n=$((n * 3))
  steps=$((steps + 1))
  case $((n % 2)) in
    0) echo "even $n" ;;
    *) echo "odd $n"
       if (( n > 50 )); then break; fi ;;
  esac
done
echo "n=$n steps=$steps"

# === control7__c7_10_for_glob_case_continue_nested ===
#!/bin/bash
d=$(mktemp -d)
cd "$d" || exit 1
touch a.txt b.log c.txt d.md e.log
count=0
for f in *; do
  case "$f" in
    *.log)
      echo "log: $f"
      continue ;;
    *.txt)
      if [ "$f" = "c.txt" ]; then
        echo "skipping $f"
        continue
      fi
      ;;
  esac
  count=$((count + 1))
  echo "kept $f"
done
echo "count=$count"
cd / && rm -rf "$d"

# === control7__c7_11_state_while_read_here ===
#!/bin/bash
mode=idle
depth=0
while IFS= read -r line; do
  case "$mode:$line" in
    idle:BEGIN*)
      mode=body; depth=0 ;;
    body:OPEN)
      depth=$((depth + 1)) ;;
    body:CLOSE)
      if [ "$depth" -eq 0 ]; then
        mode=idle
      else
        depth=$((depth - 1))
      fi ;;
    body:END)
      mode=done; break ;;
    *)
      echo "ignored [$mode] $line" ;;
  esac
  echo "after [$line] mode=$mode depth=$depth"
done <<'IN'
junk
BEGIN one
OPEN
CLOSE
CLOSE
BEGIN two
OPEN
END
tail
IN
echo "mode=$mode depth=$depth"

# === control7__c7_12_func_break_in_case_status ===
#!/bin/bash
find_first() {
  local want=$1 item
  for item in apple banana cherry date; do
    case $item in
      b*)
        if [ "$item" = "$want" ]; then
          echo "$item"
          return 0
        fi ;;
      c*|d*)
        if [ "$item" = "$want" ]; then
          echo "$item"
          return 3
        fi
        break ;;
    esac
  done
  return 1
}
for w in banana cherry date kiwi; do
  r=$(find_first "$w")
  s=$?
  echo "want=$w got=[$r] status=$s"
done

# === control7__c7_13_multi_flag_break2 ===
#!/bin/bash
hits=""
for a in 1 2 3; do
  for b in 4 5 6; do
    case "$a$b" in
      25)
        hits="$hits x$a$b"
        continue ;;
      36)
        hits="$hits y$a$b"
        break 2 ;;
    esac
    hits="$hits z$a$b"
  done
  hits="$hits end$a"
done
echo "$hits"

# === control7__c7_14_arith_while_and_or ===
#!/bin/bash
i=0; j=0
while (( i < 10 && j < 4 || i == 0 )); do
  (( i += 2 ))
  if (( i % 3 == 0 )) || (( i > 7 )); then
    (( j++ ))
  fi
  echo "i=$i j=$j"
done
echo "done i=$i j=$j"

# === control7__c7_15_default_chain_loop ===
#!/bin/bash
for opt in "" "x" "" "y"; do
  [ -z "$opt" ] && val=default || val="got-$opt"
  case $val in
    default) echo "using default" ;;
    *) echo "value: $val" ;;
  esac
done
echo "last val=$val"

# === control7__c7_16_seq_continue_case_default ===
#!/bin/bash
total=0
for i in $(seq 0 9); do
  case $i in
    0|5) continue ;;
    7) echo "seven"; break ;;
    *) total=$((total + i)) ;;
  esac
  echo "i=$i total=$total"
done
echo "final total=$total"
exit $((total % 256))

# === control7__c7_17_elif_var_from_cmdsub ===
#!/bin/bash
x=7
if [ "$x" -lt 5 ]; then
  kind=small
elif kind=$(echo medium) && [ "$kind" = medium ]; then
  echo "medium via $kind"
elif [ "$kind" = large ]; then
  echo never
fi
echo "kind=$kind"

# === control7__c7_18_exit_in_case_in_while_func ===
#!/bin/bash
process() {
  local n=0
  while true; do
    n=$((n + 1))
    case $n in
      1|2) echo "step $n" ;;
      3) false; echo "pipeline status $?" ;;
      4) return $((n * 10)) ;;
    esac
  done
}
process
echo "returned $?"
exit 5

# === control7__c7_19_case_fallthrough_test_status ===
#!/bin/bash
for v in 1 two 3 ""; do
  case $v in
    [0-9]) [ "$v" -gt 2 ]; echo "numeric $v status=$?" ;;
    t*) test -n "$v"; echo "t-word status=$?" ;;
    "") echo "empty"; ! true; echo "neg=$?" ;;
    *) echo "other $v" ;;
  esac
done

# === control7__c7_20_ifs_word_state_loop ===
#!/bin/bash
line="set width 10 ; set height 20 ; bogus ; set depth 3"
w=0
IFS=';'
for cmd in $line; do
  IFS=' '
  set -- $cmd
  cmd_name=$1
  if [ "$cmd_name" = set ] && [ -n "$2" ]; then
    case $2 in
      width) w=$3 ;;
      height) h=$3 ;;
      *) echo "unknown key $2" ;;
    esac
  elif [ "$cmd_name" != set ]; then
    echo "not a set: $cmd_name"
    continue
  fi
  echo "after $2: w=$w h=${h:-unset}"
  IFS=';'
done
echo "w=$w h=$h"

# === control7__c7_21_while_counter_last_status ===
#!/bin/bash
tries=0
while [ "$tries" -lt 3 ]; do
  tries=$((tries + 1))
  if [ "$tries" -eq 2 ]; then
    echo "retrying"
    continue
  fi
  echo "attempt $tries"
done
[ "$tries" -eq 3 ] && echo "three" || echo "not three"
echo "rc=$?"

# === control7__c7_22_nested_until_case_return ===
#!/bin/bash
check() {
  local v=$1
  until [ "$v" -le 1 ]; do
    case $((v % 2)) in
      0) v=$((v / 2)) ;;
      1) v=$((3 * v + 1)) ;;
    esac
    if [ "$v" -eq 4 ]; then
      return 7
    fi
  done
  return 0
}
for s in 2 3 6 8; do
  check $s
  echo "s=$s rc=$?"
done

# === control7__c7_23_ternary_chain_loop_exit ===
#!/bin/bash
grade() {
  local s=$1
  [ "$s" -ge 90 ] && { echo A; return; }
  [ "$s" -ge 80 ] && { echo B; return; }
  [ "$s" -ge 70 ] || { echo F; return 1; }
  echo C
}
bad=0
for s in 95 85 72 40; do
  g=$(grade "$s") || bad=$((bad + 1))
  echo "$s -> $g"
done
exit "$bad"

# === control7__c7_24_case_patterns_from_var_loop ===
#!/bin/bash
pats="a* b?"
for w in apple bx cat; do
  for p in $pats; do
    case $w in
      $p) echo "$w matches $p"; break ;;
    esac
  done
  echo "checked $w p=$p"
done

# === control7__c7_25_fallthrough_and_chain_exit ===
#!/bin/bash
step=0
run() {
  step=$((step + 1))
  case $1 in
    init) [ -d /nonexistent_dir_x ] && echo found || echo "no dir" ;;
    build) true ;;
    test) false ;;
  esac
}
for st in init build test; do
  run $st && echo "ok $st" || echo "fail $st"
done
echo "steps=$step"
run build; exit $?

# === control7__c7_26_nested_if_case_nospace ===
#!/bin/bash
for n in 1 2 3 4 5 6 7 8; do
  case $((n%4)) in
    0)
      if [ "$n" -gt 6 ]; then
        echo "big zero $n"
        break
      else
        echo "zero $n"
      fi
      ;;
    1|3)
      if [ $((n % 2)) -eq 1 ]; then
        echo "odd $n"
      fi
      ;;
    *)
      echo "two-ish $n"
      ;;
  esac
done
echo "stopped at $n"

# === control7__c7_27_until_or_case_nospace ===
#!/bin/bash
n=1
steps=0
until [ "$n" -ge 100 ] || [ "$steps" -eq 5 ]; do
  n=$((n * 3))
  steps=$((steps + 1))
  case $((n%2)) in
    0) echo "even $n" ;;
    *) echo "odd $n"
       if (( n>50 )); then break; fi ;;
  esac
done
echo "n=$n steps=$steps"

# === control7__c7_28_until_case_return_nospace ===
#!/bin/bash
check() {
  local v=$1
  until [ "$v" -le 1 ]; do
    case $((v%2)) in
      0) v=$((v / 2)) ;;
      1) v=$((3*v+1)) ;;
    esac
    if [ "$v" -eq 4 ]; then
      return 7
    fi
  done
  return 0
}
for s in 2 3 6 8; do
  check $s
  echo "s=$s rc=$?"
done

# === control7_min__m1_plus_space ===
n=4
case $((n + 1)) in
  5) echo five ;;
esac

# === control7_min__m2_mod_nospace ===
n=4
case $((n%2)) in
  0) echo zero ;;
esac

# === control7_min__m4_mul ===
n=4
case $((n * 2)) in
  8) echo eight ;;
esac

# === control7_min__m5_plain ===
n=4
case $n in
  4) echo four ;;
esac

# === control7_min__m7_div ===
n=4
case $(( n / 2 )) in
  2) echo two ;;
esac

# === control7_min__m8_parens_only ===
n=4
case $((n)) in
  4) echo four ;;
esac

# === control7_min__m9_assign_first ===
n=4
x=$((n % 2))
case $x in
  0) echo zero ;;
esac

# === control7_min__n1_nospace_plus ===
n=4
case $((n+1)) in
  5) echo five ;;
esac

# === control7_min__n2_quoted_var ===
n=4
case "$n" in
  4) echo four ;;
esac

# === control7_min__n3_dbl_spaces ===
n=4
echo $((n + 1))
case $(( n + 1 )) in
  5) echo five ;;
esac

# === control7_min__n4_brace ===
n=4
case ${n} in
  4) echo four ;;
esac

# === control7_min__n5_plain_plus ===
n=4
case $n+1 in
  4+1) echo four ;;
esac

# === control7_min__q1_quoted_nospace ===
n=4
case "$((n%2))" in
  0) echo zero ;;
esac

# === control7_min__q2_assign_space_ok ===
n=4
x=$((n + 2))
echo "$x"

# === control7_min__q3_test_space_ok ===
n=4
if [ $((n + 2)) -eq 6 ]; then echo six; fi

# === control8__c8_01_strict_mode_dbl_brackets ===
#!/bin/bash
set -euo pipefail
check_range() {
  local n=$1 lo=$2 hi=$3
  if [[ $n =~ ^-?[0-9]+$ ]] && [[ $n -ge $lo && $n -le $hi ]]; then
    echo "in: $n"
    return 0
  fi
  echo "out: $n"
  return 1
}
check_range 5 1 10
check_range 50 1 10 || echo "rejected 50"
check_range abc 1 10 || echo "rejected abc"
echo "done"

# === control8__c8_02_oneline_if_elif ===
#!/bin/bash
for x in 1 5 9 12; do
  if [ "$x" -gt 10 ]; then echo "$x big"; elif [ "$x" -gt 4 ]; then echo "$x mid"; else echo "$x small"; fi
done
v=""; if [ -z "$v" ]; then echo empty; fi

# === control8__c8_03_andor_only_no_if ===
#!/bin/bash
f=$(mktemp -d)/x.txt
[ -f "$f" ] && echo "exists" || echo "missing"
touch "$f"
[ -f "$f" ] && echo "exists" || echo "missing"
[ -s "$f" ] || echo "zero-size"
[ -d "$f" ] && echo dir || { echo "not dir"; rm -f "$f"; }
[ -e "$f" ] || echo "gone"

# === control8__c8_04_colon_infinite_loop ===
#!/bin/bash
n=0
while :; do
  n=$((n + 1))
  [ $((n % 2)) -eq 0 ] && continue
  echo "odd $n"
  if [ "$n" -ge 7 ]; then break; fi
done
echo "final $n"

# === control8__c8_05_until_false ===
#!/bin/bash
i=0
until false; do
  i=$((i+1))
  case $i in
    2) continue ;;
    4) echo "four"; break ;;
  esac
  echo "i=$i"
done
echo "after $i"

# === control8__c8_06_nested_flags_no_breakn ===
#!/bin/bash
found=""
for a in 1 2 3; do
  stop=0
  for b in x y z; do
    for c in 0 1; do
      if [ "$a$b$c" = "2y1" ]; then found="$a/$b/$c"; stop=1; break; fi
    done
    [ "$stop" -eq 1 ] && break
  done
  [ "$stop" -eq 1 ] && break
done
echo "found=$found"

# === control8__c8_07_menu_case_continue_complex ===
#!/bin/bash
inputs=$'add 3\nskip\nadd 4\nbogus\nquit\nadd 100'
total=0
while IFS= read -r cmd; do
  set -- $cmd
  case "$1" in
    add)
      if [ -z "${2:-}" ]; then echo "need arg"; continue; fi
      if [ "$2" -gt 50 ]; then echo "too big: $2"; continue; fi
      total=$((total + $2))
      echo "total now $total"
      ;;
    skip) continue ;;
    quit) break ;;
    *) echo "unknown: $1" ;;
  esac
  echo "after case $1"
done <<< "$inputs"
echo "final $total"

# === control8__c8_08_test_bracket_only_ao ===
#!/bin/bash
a=5; b=""
if test "$a" -gt 3 -a -z "$b"; then echo "t1"; fi
if [ "$a" -lt 3 -o -n "$b" ]; then echo "t2"; else echo "f2"; fi
if [ ! -e /nonexistent/zzz ] && [ "$a" = 5 ]; then echo "t3"; fi
if [ "$a" != 6 -a "$a" != 7 ]; then echo "t4"; fi

# === control8__c8_09_dbl_bracket_multiline_mixed ===
#!/bin/bash
name="report_2024.csv"
size=120
if [[ $name == *.csv ]] &&
   [[ $size -gt 100 ]] ||
   [[ $name == *.txt ]]
then
  echo "match A"
fi
if [[ ! $name =~ ^rep ]]; then
  echo "no rep"
elif [[ $name =~ ^(rep)_([0-9]+) ]]; then
  echo "rep ${BASH_REMATCH[2]}"
fi

# === control8__c8_10_for_array_continue_body ===
#!/bin/bash
files=(alpha.log beta.tmp gamma.log delta.bak epsilon.log)
kept=()
count=0
for f in "${files[@]}"; do
  case "$f" in
    *.tmp|*.bak)
      echo "skip $f"
      continue
      ;;
  esac
  base=${f%.log}
  kept+=("$base")
  count=$((count + 1))
  if (( count % 2 == 0 )); then
    echo "even at $base"
    continue
  fi
  echo "odd at $base"
done
echo "kept: ${kept[*]}"

# === control8__c8_11_cstyle_for_nested_continue ===
#!/bin/bash
out=""
for ((i=0; i<4; i++)); do
  for ((j=0; j<4; j++)); do
    (( j == i )) && continue
    (( i + j > 4 )) && break
    out+="$i$j "
  done
done
echo "$out"

# === control8__c8_12_group_as_condition ===
#!/bin/bash
if { echo one; false; }; then
  echo "yes"
else
  echo "group failed"
fi
if ( cd /tmp && [ -d . ] ); then echo "subshell ok"; fi
if ! { [ 1 -eq 2 ]; }; then echo "negated group"; fi

# === control8__c8_13_arith_cond_oneline_else ===
#!/bin/bash
x=7
if (( x > 5 )); then echo "gt5"; else echo "le5"; fi
if (( x % 2 )); then echo odd; else echo even; fi
while (( x > 0 )); do x=$((x - 3)); done; echo "x=$x"
until (( x >= 4 )); do x=$((x + 2)); done; echo "x=$x"

# === control8__c8_14_or_continue_in_loop ===
#!/bin/bash
for f in /nonexistent_a /etc/hostname_zz /nonexistent_b; do
  [ -e "$f" ] || { echo "no $f"; continue; }
  echo "has $f"
done
for n in 1 2 3; do
  test "$n" -ne 2 || continue
  echo "n=$n"
done

# === control8__c8_15_menu_here_dispatch_return ===
#!/bin/bash
handle() {
  case $1 in
    start|go) echo "starting"; return 0 ;;
    stop) echo "stopping"; return 3 ;;
    *) echo "bad $1"; return 1 ;;
  esac
}
for opt in start stop zap; do
  handle "$opt" || echo "status for $opt was $?"
done
handle stop; rc=$?
echo "rc=$rc"

# === control8__c8_16_ifs_read_loop_break_status ===
#!/bin/bash
data=$'a:1\nb:2\n#c:3\nd:4\n'
seen=0
while IFS=: read -r key val; do
  [[ $key == \#* ]] && continue
  seen=$((seen+1))
  if [[ $val -ge 4 ]]; then
    echo "stop at $key"
    break
  fi
  echo "$key=$val"
done <<< "$data"
echo "seen=$seen"

# === control8__c8_17_strict_func_exit_loop ===
#!/bin/bash
set -eu
process() {
  local item=$1
  while :; do
    if [ "$item" = retry ]; then
      echo "retrying"
      item=ok
      continue
    fi
    if [ "$item" = ok ]; then echo "ok done"; return 0; fi
    echo "unreachable"; return 9
  done
}
process retry
process ok
process bad || echo "bad rc=$?"

# === control8__c8_18_case_double_semicolon_amp ===
#!/bin/bash
for v in apple banana cherry; do
  case $v in
    a*) echo "A:$v" ;;&
    *an*) echo "AN:$v" ;;&
    c*) echo "C:$v" ;;
    *) echo "other" ;;
  esac
done

# === control8__c8_19_for_in_until_return_func ===
#!/bin/bash
search() {
  local target=$1 i=0
  until [ $i -ge 5 ]; do
    i=$((i+1))
    for w in red green blue; do
      if [ "$w" = "$target" ] && [ "$i" -eq 3 ]; then
        echo "found $w at $i"
        return 0
      fi
    done
  done
  echo "not found"
  return 2
}
search blue
search pink; echo "rc=$?"

# === control8__c8_20_cond_assign_ternary ===
#!/bin/bash
n=4
[[ $n -gt 3 ]] && size=big || size=small
echo "$size"
[[ $n -gt 9 ]] && size2=big || size2=small
echo "$size2"
flag=""
[ -n "$flag" ] && flag="set" || flag="unset"
echo "$flag"

# === control8__c8_21_dbl_bracket_v_test ===
#!/bin/bash
set -u
declared=1
if [[ -v declared ]]; then echo "declared set"; fi
if [[ ! -v undeclared_zz ]]; then echo "undeclared unset"; fi
x=""
if [[ -z ${x:-} ]]; then echo "x empty"; fi

# === control8__c8_22_while_cond_pipeline_break ===
#!/bin/bash
i=0
while printf '%s\n' "$i" | grep -q '^[0-3]$'; do
  i=$((i+1))
  if [ "$i" -eq 2 ]; then echo "skip two"; continue; fi
  echo "i=$i"
done
echo "end i=$i"

# === control8__c8_23_nested_while_flag_retry ===
#!/bin/bash
attempts=0
outer=0
while [ "$outer" -lt 3 ]; do
  outer=$((outer+1))
  inner_ok=0
  j=0
  while [ "$j" -lt 3 ]; do
    j=$((j+1))
    attempts=$((attempts+1))
    if [ "$outer$j" = "23" ]; then inner_ok=1; break; fi
  done
  if [ "$inner_ok" -eq 1 ]; then
    echo "ok at $outer,$j"
    break
  fi
done
echo "attempts=$attempts"

# === control8__c8_24_set_e_and_chain_loop ===
#!/bin/bash
set -e
count=0
for f in a b c; do
  count=$((count+1)) && echo "item $f $count"
  [ "$f" = b ] || echo "not b"
done
echo "still alive"
false || echo "or branch"
echo "end"

# === control8__c8_25_argparse_shift_while ===
#!/bin/bash
verbose=0; names=()
while [ $# -gt 0 ]; do
  case $1 in
    -v) verbose=1 ;;
    -n) shift; names+=("$1") ;;
    --) shift; break ;;
    -*) echo "unknown $1" ;;
    *) names+=("$1") ;;
  esac
  shift
done
echo "verbose=$verbose names=${names[*]} rest=$*"

# === control8__c8_26_getopts_case_flags ===
#!/bin/bash
set -- -a -b val -c extra
while getopts "ab:c" opt; do
  case $opt in
    a) echo "A" ;;
    b) echo "B=$OPTARG" ;;
    c) echo "C"; continue ;;
    \?) echo "bad"; break ;;
  esac
  echo "after $opt"
done
echo "optind=$OPTIND"
shift $((OPTIND - 1))
echo "left: $*"

# === control8__c8_27_for_arg_loop_return_while ===
#!/bin/bash
first_num() {
  for arg; do
    local n=0
    while [ -n "$arg" ]; do
      case $arg in
        [0-9]*) echo "num $arg"; return 0 ;;
      esac
      arg=${arg#?}
      n=$((n+1))
      [ $n -gt 3 ] && break
    done
  done
  return 1
}
first_num ab 7x zz; echo "rc=$?"
first_num none; echo "rc=$?"

# === control8__c8_28_read_status_loop_eof ===
#!/bin/bash
text=$'one\ntwo'
n=0
while read -r line; do
  n=$((n+1))
  echo "[$n] $line"
done <<< "$text"
echo "lines=$n"
if read -r nothing <<< ""; then echo "read ok"; else echo "read empty rc=$?"; fi

# === control8__c8_29_shrink_string_loop ===
#!/bin/bash
s="hello"
out=""
while [[ -n $s ]]; do
  out="${s: -1}$out"
  s=${s%?}
  [[ ${#s} -eq 2 ]] && { echo "half"; continue; }
done
echo "$out"

# === control8__c8_30_break_from_for_in_func_nested_case ===
#!/bin/bash
scan() {
  local items="$1" hit=""
  for it in $items; do
    case $it in
      skip*) continue ;;
      stop*) hit=$it; break ;;
    esac
    echo "saw $it"
  done
  echo "hit=[${hit:-none}]"
}
scan "a skip1 b stop c d"
scan "x y"

# === control8__c8_31_if_comment_then_next_line ===
#!/bin/bash
val=3
if [ "$val" -eq 3 ] # compare
then
  # inside
  echo "three"
elif [ "$val" -eq 4 ]
then
  echo "four"
fi
while [ "$val" -gt 0 ] # loop
do
  val=$((val-1))
done
echo "val=$val"

# === control8__c8_32_case_in_cond_negated_and ===
#!/bin/bash
check() {
  case $1 in
    yes|y) return 0 ;;
    *) return 1 ;;
  esac
}
for w in yes no y maybe; do
  if ! check "$w" && [ "$w" != maybe ]; then
    echo "$w rejected"
  elif check "$w"; then
    echo "$w accepted"
  else
    echo "$w unsure"
  fi
done

# === control8__c8_33_while_read_exit_in_pipeline ===
#!/bin/bash
printf '%s\n' 3 1 2 | while read -r v; do
  [ "$v" -eq 1 ] && continue
  echo "v=$v"
done
echo "pipeline done"

# === control8__c8_34_until_with_read_counter ===
#!/bin/bash
queue="job1 job2 SKIP job3 HALT job4"
set -- $queue
done_n=0
until [ $# -eq 0 ]; do
  j=$1; shift
  [ "$j" = SKIP ] && continue
  [ "$j" = HALT ] && break
  done_n=$((done_n+1))
  echo "ran $j"
done
echo "done=$done_n left=$#"

# === control8__c8_35_nested_if_return_codes_chain ===
#!/bin/bash
classify() {
  if [ -z "$1" ]; then return 4
  elif [[ $1 == *[!0-9]* ]]; then return 5
  else
    if (( $1 > 100 )); then return 6; fi
    return 0
  fi
}
for v in "" 12 x9 500 42; do
  classify "$v"
  echo "[$v] -> $?"
done

# === control8__c8_36_for_in_cmdsub_break_status ===
#!/bin/bash
first=$(for x in p q r; do [ "$x" = q ] && break; echo "$x"; done)
echo "first=$first"
second=$(while true; do echo hi; break; done; echo "rc=$?")
echo "$second"

# === control9__c9_01_continue2_from_case ===
#!/bin/bash
for a in x1 skip y2 z3; do
  for b in 1 2; do
    case $a in
      skip) continue 2 ;;
      *) echo "$a-$b" ;;
    esac
  done
  echo "end $a"
done

# === control9__c9_02_shift_loop_double_dash ===
#!/bin/bash
verbose=0
while [ $# -gt 0 ]; do
  case "$1" in
    -v) verbose=1 ;;
    --) shift; break ;;
    -*) echo "unknown $1" ;;
    *) echo "arg $1" ;;
  esac
  shift
done
echo "verbose=$verbose rest=$#"
for r; do echo "r:$r"; done

# === control9__c9_03_cstyle_comma_loop ===
#!/bin/bash
for ((i=0, j=5; i<j; i++, j--)); do
  echo "i=$i j=$j"
done
echo "final $i $j"

# === control9__c9_04_while_or_fallback ===
#!/bin/bash
n=0
while [ "$n" -lt 3 ]; do
  n=$((n + 1))
  [ "$n" -eq 2 ] && continue
  echo "n=$n"
done || echo "never"
until [ "$n" -gt 5 ]; do n=$((n+2)); done && echo "reached $n" || echo "fail"

# === control9__c9_05_case_in_cmdsub ===
#!/bin/bash
v=beta
res=$(case $v in alpha) echo A;; beta|gamma) echo BG;; *) echo other;; esac)
echo "res=$res"
echo "x: $(case 3 in [0-9]) echo digit;; esac)"

# === control9__c9_06_case_ranges_negated ===
#!/bin/bash
for s in 42 abc _x 7q ""; do
  case $s in
    [0-9]*) kind=starts-digit ;;
    [!a-z]*) kind=not-lower ;;
    "") kind=empty ;;
    *) kind=other ;;
  esac
  echo "[$s] $kind"
done

# === control9__c9_07_nullglob_loop ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
shopt -s nullglob
touch b.txt a.txt
cnt=0
for f in *.txt *.md; do cnt=$((cnt+1)); echo "file $f"; done
echo "count $cnt"
shopt -u nullglob
for g in *.zip; do echo "lit $g"; done
rm -rf "$d"

# === control9__c9_08_group_break_in_loop ===
#!/bin/bash
for i in 1 2 3 4; do
  { echo "try $i"; [ "$i" = 3 ] && break; } 
  echo "after $i"
done
echo done

# === control9__c9_09_read_null_delim ===
#!/bin/bash
data=$(printf 'one\0two words\0three\0')
while IFS= read -r -d '' item; do
  echo "<$item>"
done < <(printf '%s' "$data")
echo "rc=$?"

# === control9__c9_10_func_loop_return_pipeline ===
#!/bin/bash
find_first() {
  local want=$1 x
  for x in alpha beta gamma; do
    [ "$x" = "$want" ] && { echo "found:$x"; return 0; }
  done
  echo "missing:$want"
  return 4
}
find_first beta && echo "ok1"
find_first delta || echo "rc=$?"
find_first gamma | tr a-z A-Z

# === control9__c9_11_infinite_for_break_nested_while ===
#!/bin/bash
for ((;;)); do
  k=0
  while :; do
    k=$((k+1))
    if ((k == 3)); then break; fi
  done
  echo "k=$k"
  ((k >= 3)) && break
done
echo "out"

# === control9__c9_12_test_and_arith_mixed_if ===
#!/bin/bash
x=5; s="hi"
if ((x > 3)) && [[ $s == h* ]] || [ -z "$s" ]; then echo a; fi
if ! ((x < 3)) && [ "$s" != "" ]; then echo b; fi
if (( x )) && [ -n "$s" ]; then echo c; fi
if [[ -n ${missing:-} ]] || (( x == 5 )); then echo d; fi

# === control9__c9_13_pre_increment_loop_status ===
#!/bin/bash
i=0
while (( ++i < 4 )); do echo "i=$i"; done
echo "after i=$i status=$?"
j=0
while (( j++ < 2 )); do echo "j=$j"; done
echo "j=$j"

# === control9__c9_14_heredoc_in_while_break ===
#!/bin/bash
count=0
while read -r cmd; do
  count=$((count+1))
  case "$cmd" in
    stop) echo "stopping at $count"; break ;;
    *) echo "run: $cmd" ;;
  esac
done <<'LIST'
ls-like
ping
stop
never
LIST
echo "lines=$count"

# === control9__c9_15_loop_array_mutation_break2 ===
#!/bin/bash
items=(a b c d)
for x in "${items[@]}"; do
  for y in "${items[@]}"; do
    if [[ $x == c && $y == b ]]; then break 2; fi
    printf '%s%s ' "$x" "$y"
  done
done
echo
echo "n=${#items[@]}"

# === control9__c9_16_until_read_here_string ===
#!/bin/bash
line=""
until [[ $line == done ]]; do
  read -r line <<< "tok_${RANDOM_FIXED:-x}"
  echo "got $line"
  line=done
done
read -r a b <<< "left right"
echo "$b $a"

# === control9__c9_17_if_elif_func_neg_args ===
#!/bin/bash
is_even() { (( $1 % 2 == 0 )); }
classify() {
  if ! is_even "$1"; then echo "$1 odd"
  elif [ "$1" -gt 10 ]; then echo "$1 big-even"
  else echo "$1 small-even"; fi
}
for n in 3 8 12; do classify "$n"; done

# === control9__c9_18_case_pattern_dollar_var_multi ===
#!/bin/bash
pat1='*.log'
pat2='err?'
for f in app.log err1 notes.txt; do
  case $f in
    $pat1|$pat2) echo "match $f" ;;
    *.txt|*.md) echo "doc $f" ;;
    *) echo "none $f" ;;
  esac
done

# === control9__c9_19_status_chain_loop_exit ===
#!/bin/bash
fails=0
for step in one two three; do
  case $step in
    two) false ;;
    *) true ;;
  esac || { fails=$((fails+1)); echo "fail at $step"; continue; }
  echo "pass $step"
done
echo "fails=$fails"
exit "$fails"

# === control9__c9_20_while_subshell_counter_lost ===
#!/bin/bash
total=0
printf '1\n2\n3\n' | while read -r v; do total=$((total+v)); done
echo "total=$total"
(( total == 0 )) && echo "zero"

# === control9__c9_21_select_like_numbered_menu ===
#!/bin/bash
opts=(red green blue)
i=1
for o in "${opts[@]}"; do printf '%d) %s\n' "$i" "$o"; i=$((i+1)); done
choice=2
case $choice in
  [1-3]) picked=${opts[choice-1]} ;;
  *) picked=none ;;
esac
echo "picked=$picked"

# === control9__c9_22_nested_func_case_status_loop ===
#!/bin/bash
check() {
  case $1 in
    ok) return 0 ;;
    warn) return 1 ;;
    *) return 2 ;;
  esac
}
for s in ok warn bad; do
  check "$s"
  rc=$?
  if [ $rc -eq 0 ]; then echo "$s good"; elif [ $rc -eq 1 ]; then echo "$s meh"; else echo "$s rc=$rc"; fi
done
check bad; echo "last=$?"

# === control9__c9_23_for_in_if_in_while_read_file ===
#!/bin/bash
f=$(mktemp); printf 'a b\nc d e\n\nf\n' > "$f"
n=0
while read -r -a words; do
  n=$((n+1))
  if [ ${#words[@]} -eq 0 ]; then continue; fi
  for w in "${words[@]}"; do
    if [[ $w == d ]]; then echo "found d on $n"; break 2; fi
  done
done < "$f"
rm -f "$f"
echo "n=$n"

# === control9_min__m01_cmdsub_case_pipe_pattern ===
res=$(case beta in beta|gamma) echo BG;; esac); echo "$res"

# === control9_min__m02_cmdsub_case_pipe_var ===
v=beta; res=$(case $v in beta|gamma) echo BG;; *) echo o;; esac); echo "$res"

# === control9_min__m03_neg_arith_if ===
x=5; if ! ((x < 3)); then echo b; fi

# === control9_min__m04_neg_arith_and ===
x=5; if ! ((x < 3)) && true; then echo b; fi

# === control9_min__m05_neg_test_and ===
if ! [ 1 -eq 2 ] && true; then echo b; fi

# === control9_min__m06_neg_arith_andlist ===
x=5; ! ((x < 3)) && echo b

# === control9_min__m07_neg_arith_rc ===
x=5; ! (( x < 3 )); echo "rc=$?"

# === control9_min__m08_case_oneline_ok ===
case 3 in 3) echo ok;; esac

# === control9_min__m10_cmdsub_case_oneline ===
echo "$(case 3 in 3) echo d;; esac)"

# === control9_min__m11_cmdsub_case_two_clauses ===
res=$(case b in a) echo A;; b) echo B;; esac); echo "$res"

# === control9_min__m12_cmdsub_case_default ===
res=$(case b in a) echo A;; *) echo B;; esac); echo "$res"

# === control9_min__m13_cmdsub_case_two_clauses_spaced ===
res=$(case b in a) echo A ;; b) echo B ;; esac); echo "$res"

# === control9_min__m14_neg_arith_zero ===
! (( 0 )); echo "rc=$?"

# === control9_min__m15_neg_arith_one ===
! (( 1 )); echo "rc=$?"

# === control9_min__m16_neg_arith_and_var ===
x=5; ! (( x < 3 )) && echo yes

# === control9_min__m18_neg_dbl_bracket ===
x=5; ! [[ x -lt 3 ]]; echo "rc=$?"

# === control9_min__m19_arith_status_var_only ===
x=5; (( x < 3 )); echo "rc=$?"

# === control9_min__m20_neg_arith_var_echo ===
x=5; ! (( x < 3 )); echo "rc=$?"; echo "x=$x"

# === control9_min__m21_neg_arith_var_echo2 ===
x=5; ! (( x < 3 )); echo "rc=$?"; echo "$x"

# === control__c01_if_elif_else ===
#!/bin/bash
for n in 1 5 10 -3; do
  if [ "$n" -lt 0 ]; then
    echo "$n negative"
  elif [ "$n" -eq 1 ]; then
    echo "$n one"
  elif [ "$n" -gt 5 ]; then
    echo "$n big"
  else
    echo "$n small"
  fi
done

# === control__c02_nested_if ===
#!/bin/bash
a=3; b=7
if [ $a -gt 1 ]; then
  if [ $b -gt 5 ]; then
    echo "both"
    if [ $a -eq 3 ]; then echo "deep"; fi
  else
    echo "only a"
  fi
fi

# === control__c03_while_loop ===
#!/bin/bash
i=0
sum=0
while [ $i -lt 5 ]; do
  i=$((i + 1))
  sum=$((sum + i))
done
echo "i=$i sum=$sum"

# === control__c04_until_loop ===
#!/bin/bash
count=3
until [ "$count" -eq 0 ]; do
  echo "count: $count"
  count=$((count - 1))
done
echo done

# === control__c05_for_words ===
#!/bin/bash
fruits="apple banana cherry"
for f in $fruits; do
  echo "fruit=$f"
done
for w in one "two three" four; do
  echo "[$w]"
done

# === control__c06_for_brace_range ===
#!/bin/bash
for i in {1..5}; do
  printf '%s ' "$i"
done
echo
for c in {a..d}; do echo -n "$c"; done
echo
for x in {x,y,z}; do echo "item-$x"; done

# === control__c07_for_glob ===
#!/bin/bash
dir=$(mktemp -d)
cd "$dir" || exit 1
touch b.txt a.txt c.log
for f in *.txt; do
  echo "file: $f"
done
echo "count: $(ls *.txt | wc -l)"
cd / && rm -rf "$dir"

# === control__c08_break_continue ===
#!/bin/bash
for i in 1 2 3 4 5 6 7 8; do
  if (( i % 2 == 0 )); then continue; fi
  if [ "$i" -eq 7 ]; then break; fi
  echo "odd $i"
done
echo "after: $i"

# === control__c09_break_n ===
#!/bin/bash
for i in 1 2 3; do
  for j in a b c; do
    if [ "$j" = b ]; then continue 2; fi
    echo "$i$j"
  done
  echo "never $i"
done
for i in 1 2 3; do
  for j in x y; do
    echo "$i$j"
    if [ "$j" = y ] && [ "$i" = 2 ]; then break 2; fi
  done
done
echo end

# === control__c10_case_basic ===
#!/bin/bash
for opt in start stop restart status foo; do
  case "$opt" in
    start|begin)
      echo "starting" ;;
    stop)
      echo "stopping" ;;
    re*)
      echo "restart-like" ;;
    *)
      echo "unknown: $opt" ;;
  esac
done

# === control__c11_case_fallthrough ===
#!/bin/bash
x=b
case $x in
  a) echo "A" ;;
  b) echo "B"
     ;&
  c) echo "C (fell through)"
     ;;
  d) echo "D" ;;
esac
y=apple
case $y in
  a*) echo "starts with a"
      ;;&
  *le) echo "ends with le"
      ;;&
  *) echo "default-ish" ;;
esac

# === control__c12_case_quoted_patterns ===
#!/bin/bash
v="hello world"
case "$v" in
  "hello world") echo "exact quoted" ;;
  *) echo "no" ;;
esac
p='*.sh'
case "file.sh" in
  $p) echo "glob var matched" ;;
  *) echo "no match" ;;
esac
case "a*b" in
  "a*b") echo "literal star" ;;
  a*b) echo "glob" ;;
esac

# === control__c13_and_or_chains ===
#!/bin/bash
true && echo "one"
false && echo "two"
false || echo "three"
true || echo "four"
[ -d /nonexistent_dir_xyz ] && echo "dir" || echo "no dir"
false || false || echo "chained"
true && false || echo "fallback"

# === control__c14_negation ===
#!/bin/bash
if ! [ -f /nonexistent_file_abc ]; then echo "missing"; fi
! false && echo "neg false is true"
if ! true; then echo "bad"; else echo "good"; fi
x=""
if [ ! -n "$x" ]; then echo "empty"; fi
! grep -q zzz <<< "abc"; echo "status=$?"

# === control__c15_test_brackets_strings ===
#!/bin/bash
a="abc"; b="abd"; e=""
[ "$a" = "abc" ] && echo "eq"
[ "$a" != "$b" ] && echo "ne"
[ -z "$e" ] && echo "z"
[ -n "$a" ] && echo "n"
[ "$a" \< "$b" ] && echo "lt"
[ -z "$a" ] || echo "not z"
test "$a" = abc && echo "test cmd"
test -n "" || echo "test empty false"

# === control__c16_dbl_brackets ===
#!/bin/bash
a="hello"
if [[ $a == h* ]]; then echo "glob prefix"; fi
if [[ $a == "hel"lo ]]; then echo "quoted part"; fi
if [[ $a != world ]]; then echo "not world"; fi
if [[ "abc" < "abd" ]]; then echo "lt"; fi
if [[ -z "" && -n "x" ]]; then echo "zn"; fi
pat="h*o"
if [[ $a == $pat ]]; then echo "var glob"; fi
if [[ $a == "$pat" ]]; then echo "bad quoted"; else echo "quoted literal"; fi

# === control__c17_file_tests ===
#!/bin/bash
t=$(mktemp -d)
f="$t/file.txt"; d="$t/sub"
echo data > "$f"; mkdir "$d"
[ -f "$f" ] && echo "regular"
[ -d "$d" ] && echo "dir"
[ -e "$t/none" ] || echo "no such"
[[ -e $f && -s $f ]] && echo "exists and nonempty"
[ -d "$f" ] || echo "file is not dir"
rm -rf "$t"

# === control__c18_regex_bash_rematch ===
#!/bin/bash
s="key=value42"
if [[ $s =~ ^([a-z]+)=([a-z]+)([0-9]+)$ ]]; then
  echo "full: ${BASH_REMATCH[0]}"
  echo "k: ${BASH_REMATCH[1]}"
  echo "v: ${BASH_REMATCH[2]}"
  echo "n: ${BASH_REMATCH[3]}"
fi
re='^[0-9]+$'
for x in 12 ab; do
  if [[ $x =~ $re ]]; then echo "$x numeric"; else echo "$x not"; fi
done
if [[ "no" =~ ^yes$ ]]; then echo bad; else echo "no match ok"; fi

# === control__c19_while_read_vars ===
#!/bin/bash
t=$(mktemp)
printf 'alpha 1\nbeta 2\ngamma 3\n' > "$t"
total=0
last=""
while read -r name val; do
  total=$((total + val))
  last=$name
done < "$t"
echo "total=$total last=$last"
rm -f "$t"

# === control__c20_vars_in_branches ===
#!/bin/bash
mode=${1:-fast}
if [ "$mode" = fast ]; then
  result="quick"
  level=1
else
  result="slow"
  level=9
fi
echo "result=$result level=$level"
found=""
for item in a b c d; do
  if [ "$item" = c ]; then
    found=$item
    break
  fi
done
echo "found=$found item=$item"

# === control__c21_true_false_colon ===
#!/bin/bash
: ${X:=default}
echo "X=$X"
if :; then echo "colon true"; fi
true; echo "true=$?"
false; echo "false=$?"
while false; do echo never; done
if true; then echo yes; fi
x=$(false || echo fallback); echo "$x"

# === control__c22_while_true_break ===
#!/bin/bash
n=0
while true; do
  n=$((n+1))
  case $n in
    4) break ;;
    *) echo "n=$n" ;;
  esac
done
echo "stopped at $n"

# === control_min__m01_loop_var_after ===
#!/bin/bash
for i in 1 2 3; do
  :
done
echo "after: $i"

# === control_min__m02_loop_var_after_break ===
#!/bin/bash
for i in 1 2 3; do
  if [ "$i" = 2 ]; then break; fi
done
echo "after: $i"

# === control_min__m03_case_var_pattern ===
#!/bin/bash
p='*.sh'
case "file.sh" in
  $p) echo "matched" ;;
  *) echo "no match" ;;
esac

# === control_min__m04_dbl_bracket_var_pattern ===
#!/bin/bash
pat='h*o'
if [[ hello == $pat ]]; then echo "matched"; else echo "no"; fi

# === control_min__m05_dbl_bracket_var_pattern_lit ===
#!/bin/bash
pat='h*'
a=hello
if [[ $a == $pat ]]; then echo "matched"; else echo "no"; fi

# === control_min__m06_case_var_pattern_only_star ===
#!/bin/bash
p='h*'
case hello in
  $p) echo "matched" ;;
esac

# === control_min__m07_while_var_after ===
#!/bin/bash
i=0
for x in a b; do i=$x; done
echo "x=$x i=$i"

