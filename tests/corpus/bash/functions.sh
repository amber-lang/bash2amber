#!/usr/bin/env bash
# bash2amber test corpus: every "# === name ===" section below is a separate Bash
# script, converted on its own and compared with the same section in
# ../amber/functions.ab. The scripts were verified in a throwaway container to behave
# exactly like their converted Amber. Some of them touch the filesystem, so this
# file must never be run; the tests only compare the converter output.
exit 1

# === functions10__x01_join_subshell_ifs ===
#!/bin/bash
join() { (IFS=,; echo "$*"); }
out=$(join a b "c d" e)
echo "$out"
echo "$(join x)"

# === functions10__x02_test_last_status_fn ===
#!/bin/bash
is_admin() { [[ $1 == root ]]; }
if is_admin "$1"; then echo yes; else echo no; fi
is_admin bob; echo "rc=$?"
is_admin root; echo "rc=$?"

# === functions10__x03_case_multi_pattern_return ===
#!/bin/bash
kind() {
    case $1 in
        -h|--help) return 0 ;;
        -v|--verbose|--debug) return 3 ;;
        *) return 1 ;;
    esac
}
for a in -h --debug foo; do
    kind "$a"
    echo "$a -> $?"
done

# === functions10__x04_lowercase_init_reverse ===
#!/bin/bash
reverse() {
    local s=$1 out="" i
    for (( i=${#s}-1; i>=0; i-- )); do
        out+=${s:i:1}
    done
    printf '%s\n' "$out"
}
capitalize() {
    local w=$1
    echo "${w^}"
}
reverse "hello"
capitalize "world"

# === functions10__x05_argcount_guard ===
#!/bin/bash
copy_file() {
    (( $# < 2 )) && { echo "usage: copy_file SRC DST" >&2; return 1; }
    local src=$1 dst=$2
    echo "copying $src to $dst"
}
copy_file a.txt
echo "rc=$?"
copy_file a.txt b.txt
echo "rc=$?"

# === functions10__x06_glob_nullglob_count ===
#!/bin/bash
count_files() {
    shopt -s nullglob
    local files=("$1"/*)
    shopt -u nullglob
    echo "${#files[@]}"
}
mkdir -p d1 && touch d1/a d1/b
echo "d1: $(count_files d1)"
mkdir -p d2
echo "d2: $(count_files d2)"

# === functions10__x07_cstyle_loop_local_i ===
#!/bin/bash
i=100
triangle() {
    local i n=$1 total=0
    for (( i=1; i<=n; i++ )); do
        total=$(( total + i ))
    done
    echo "$total"
}
triangle 4
echo "i after: $i"

# === functions10__x08_read_d_heredoc_fn ===
#!/bin/bash
read_block() {
    local line block=""
    while IFS= read -r line; do
        block+="[$line]"
    done
    printf '%s' "$block"
}
result=$(read_block <<'EOT'
first line
second line
EOT
)
echo "$result"

# === functions10__x09_sanitize_digits ===
#!/bin/bash
digits_only() { local v=${1//[^0-9]/}; echo "${v:-0}"; }
echo "$(digits_only 'abc-12-3x')"
echo "$(digits_only 'none')"
port=$(digits_only " 8080 ")
echo "port=$port"

# === functions10__x10_alt_value_expansion ===
#!/bin/bash
flags() {
    local verbose=$1
    echo "cmd${verbose:+ -v}${2:+ --name=$2} end"
}
flags ""
flags 1
flags "" bob
flags 1 bob

# === functions10__x11_array_joined_star_fn ===
#!/bin/bash
list_items() {
    local IFS=' | '
    echo "items: ${*}"
    echo "arr: ${items[*]}"
}
items=(one "two three" four)
list_items "${items[@]}"

# === functions10__x12_sort_pipeline_in_fn ===
#!/bin/bash
sorted_unique() {
    printf '%s\n' "$@" | sort -u
}
names=(pear apple pear banana apple)
sorted_unique "${names[@]}"
echo "count: $(sorted_unique "${names[@]}" | wc -l)"

# === functions10__x13_fn_bool_in_while ===
#!/bin/bash
has_more() { (( $1 > 0 )); }
n=3
while has_more "$n"; do
    echo "n=$n"
    n=$(( n - 1 ))
done
echo "done n=$n"

# === functions10__x14_return_from_for_in_pipeline_status ===
#!/bin/bash
find_first_even() {
    local x
    for x in "$@"; do
        if (( x % 2 == 0 )); then
            echo "$x"
            return 0
        fi
    done
    return 1
}
find_first_even 1 3 6 8
echo "rc=$?"
find_first_even 1 3 5 || echo "none found"

# === functions10__x15_underscore_names ===
#!/bin/bash
_log() { echo "[log] $*"; }
_fmt2() { printf '%02d' "$1"; }
fn2() { _log "fn2 got $(_fmt2 "$1")"; }
fn2 7
fn2 12

# === functions10__x16_nested_local_arrays_defaults ===
#!/bin/bash
outer() {
    local -a items=("$@")
    inner "${items[@]}"
    echo "outer has ${#items[@]} items"
}
inner() {
    local -a items=()
    local x
    for x in "$@"; do items+=("<$x>"); done
    echo "inner: ${items[*]}"
}
outer a b c

# === functions10__x17_set_u_optional_args ===
#!/bin/bash
set -u
greet() {
    local name=${1-world}
    local suffix=${2-}
    echo "hello $name$suffix"
}
greet
greet bob
greet bob "!"

# === functions10__x18_heredoc_usage_return_stderr ===
#!/bin/bash
usage() {
    cat <<-USAGE
	Usage: tool [-f] FILE
	  -f  force
	USAGE
}
main() {
    if [[ $# -eq 0 ]]; then
        usage >&2
        return 2
    fi
    echo "file=$1"
}
main
echo "rc=$?"
main x.txt

# === functions10__x19_while_read_fn_stdin_status ===
#!/bin/bash
check_line() {
    [[ $1 == ok* ]]
}
printf '%s\n' ok1 bad ok2 | while IFS= read -r line; do
    if check_line "$line"; then
        echo "pass $line"
    else
        echo "fail $line"
    fi
done
echo "end"

# === functions10__x20_fn_export_and_child_call ===
#!/bin/bash
greet() { echo "hi $1"; }
export -f greet
bash -c 'greet child'

# === functions10__x21_counter_global_via_helper_set_e ===
#!/bin/bash
set -e
errors=0
note_error() { errors=$((errors + 1)); echo "error #$errors: $*" >&2; }
check() { [[ -n $1 ]] || note_error "empty value"; }
check "a"
check ""
check ""
echo "total errors: $errors"

# === functions10__x22_string_builder_local_ifs_echo ===
#!/bin/bash
csv_row() {
    local out="" field
    for field in "$@"; do
        out+="${out:+,}$field"
    done
    printf '%s\n' "$out"
}
csv_row name "age" "city, state" 42
csv_row

# === functions10__x23_function_ternary_status_var ===
#!/bin/bash
ok() { return $(( $1 > 5 ? 0 : 1 )); }
ok 9; echo "a=$?"
ok 2; echo "b=$?"

# === functions10__x24_mapfile_from_fn_nul ===
#!/bin/bash
emit() { printf '%s\0' "one" "two words" "three"; }
mapfile -d '' -t parts < <(emit)
echo "n=${#parts[@]}"
for p in "${parts[@]}"; do echo "[$p]"; done

# === functions10_min__m20a_export_only ===
#!/bin/bash
greet() { echo "hi $1"; }
export -f greet
echo done

# === functions10_min__m20b_export_only_unused_fn ===
#!/bin/bash
greet() { echo "hi"; }
export -f greet

# === functions10_min__m20c_declare_fx ===
#!/bin/bash
greet() { echo "hi"; }
declare -fx greet
echo done

# === functions10_min__m20d_export_fn_also_called ===
#!/bin/bash
greet() { echo "hi"; }
greet
export -f greet

# === functions2__g01_capture_early_return ===
#!/bin/bash
pick() {
  if [ "$1" = "a" ]; then
    echo "alpha"
    return 0
  fi
  echo "other"
  return 1
}
x=$(pick a)
echo "x=$x"
y=$(pick b)
echo "y=$y status=$?"

# === functions2__g02_case_return ===
#!/bin/bash
kind() {
  case "$1" in
    *.txt) echo "text"; return 0 ;;
    *.sh)  echo "script"; return 0 ;;
    [0-9]*) echo "numeric" ;;
    *) echo "unknown"; return 2 ;;
  esac
}
for f in notes.txt run.sh 42x data.bin; do
  k=$(kind "$f"); rc=$?
  echo "$f -> $k ($rc)"
done

# === functions2__g03_elif_else_return ===
#!/bin/bash
grade() {
  local n=$1
  if (( n >= 90 )); then
    echo A
  elif (( n >= 80 )); then
    echo B
  elif (( n >= 70 )); then
    return 3
  else
    echo F
    return 9
  fi
}
for s in 95 85 75 10; do
  g=$(grade $s)
  echo "score $s grade=[$g] rc=$?"
done
grade 75; echo "rc75=$?"

# === functions2__g04_loop_before_echo ===
#!/bin/bash
sum_upto() {
  local i total=0
  for (( i = 1; i <= $1; i++ )); do
    total=$(( total + i ))
  done
  echo "$total"
}
echo "sum=$(sum_upto 10)"
r=$(sum_upto 4)
echo "r=$r"

# === functions2__g05_nested_capture ===
#!/bin/bash
wrap() { echo "[$1]"; }
inner() { echo "in-$1"; }
out=$(wrap "$(inner x)")
echo "$out"
echo "$(wrap "$(wrap "$(inner deep)")")"

# === functions2__g06_capture_and_statement ===
#!/bin/bash
greet() {
  echo "hello $1"
}
greet one
v=$(greet two)
echo "captured: $v"
greet three
echo "end"

# === functions2__g07_while_not_status ===
#!/bin/bash
n=0
ready() {
  n=$((n + 1))
  [ "$n" -ge 3 ]
}
while ! ready; do
  echo "not yet n=$n"
done
echo "ready at n=$n"

# === functions2__g08_return_dollar_question ===
#!/bin/bash
check() {
  grep -q "$2" <<< "$1"
}
wrapper() {
  check "$1" "$2"
  local rc=$?
  echo "checked rc=$rc"
  return $rc
}
wrapper "hello world" "world"; echo "a=$?"
wrapper "hello world" "xyz"; echo "b=$?"

# === functions2__g09_return_arith ===
#!/bin/bash
code() {
  local x=$1
  return $((x * 2 + 1))
}
code 0; echo "c0=$?"
code 3; echo "c3=$?"
code 10; echo "c10=$?"

# === functions2__g10_global_counter_array ===
#!/bin/bash
count=0
items=()
add_item() {
  items+=("$1")
  count=$((count + 1))
}
add_item apple
add_item "red pear"
add_item cherry
echo "count=$count"
echo "n=${#items[@]}"
for it in "${items[@]}"; do echo "- $it"; done

# === functions2__g11_local_shadow_global ===
#!/bin/bash
name="global"
show() {
  local name="local"
  echo "inside: $name"
  inner
}
inner() {
  echo "inner sees: $name"
}
show
echo "outside: $name"

# === functions2__g12_default_and_required ===
#!/bin/bash
greet() {
  local who=${1:-world}
  local greeting=${2:-Hello}
  echo "$greeting, $who"
}
greet
greet Ann
greet Bo Hi
need() {
  echo "first=${1:?first arg required}"
}
need yes
echo "done"

# === functions2__g13_required_missing ===
#!/bin/bash
must() {
  echo "a=${1:?missing a}"
  echo "b=${2:?missing b}"
}
must x y
must x
echo "unreachable"

# === functions2__g14_forward_all_args ===
#!/bin/bash
target() {
  echo "count=$#"
  for a in "$@"; do echo "<$a>"; done
}
forward() {
  echo "forwarding $#"
  target "$@"
  target "x" "$@"
}
forward "a b" c "" d

# === functions2__g15_hanoi ===
#!/bin/bash
moves=0
hanoi() {
  local n=$1 from=$2 to=$3 via=$4
  if (( n == 0 )); then
    return
  fi
  hanoi $((n - 1)) "$from" "$via" "$to"
  moves=$((moves + 1))
  if (( n == 3 )); then echo "move disk $n $from->$to"; fi
  hanoi $((n - 1)) "$via" "$to" "$from"
}
hanoi 3 A C B
echo "total moves: $moves"

# === functions2__g16_permutations ===
#!/bin/bash
permute() {
  local prefix=$1 rest=$2
  if [ -z "$rest" ]; then
    echo "$prefix"
    return
  fi
  local i c
  for (( i = 0; i < ${#rest}; i++ )); do
    c=${rest:i:1}
    permute "$prefix$c" "${rest:0:i}${rest:i+1}"
  done
}
permute "" abc

# === functions2__g17_binary_search ===
#!/bin/bash
bsearch() {
  local -a arr=(1 3 5 7 9 11 13)
  local target=$1 lo=0 hi=$(( ${#arr[@]} - 1 )) mid
  while (( lo <= hi )); do
    mid=$(( (lo + hi) / 2 ))
    if (( arr[mid] == target )); then
      echo "$mid"
      return 0
    elif (( arr[mid] < target )); then
      lo=$(( mid + 1 ))
    else
      hi=$(( mid - 1 ))
    fi
  done
  echo "-1"
  return 1
}
for t in 7 4 13; do
  idx=$(bsearch "$t")
  echo "search $t -> $idx"
done

# === functions2__g18_nested_definition ===
#!/bin/bash
if [ "1" = "1" ]; then
  early() { echo "early defined"; }
fi
early
outer() {
  inner_fn() { echo "inner from outer"; }
  inner_fn
}
outer
inner_fn

# === functions2__g19_subshell_pipeline_bg ===
#!/bin/bash
gen() {
  echo "$1-1"
  echo "$1-2"
}
( gen sub )
gen pipe | tr a-z A-Z | sort -r
gen bg &
wait
echo "done"

# === functions2__g20_exit_inside_fn ===
#!/bin/bash
die() {
  echo "fatal: $1" >&2
  exit "${2:-4}"
}
check_val() {
  [ "$1" -gt 0 ] || die "value $1 not positive" 7
  echo "ok $1"
}
check_val 3
check_val 0
echo "never"

# === functions2__g21_exit_in_capture ===
#!/bin/bash
fail_out() {
  echo "partial"
  exit 5
}
out=$(fail_out)
echo "got [$out] rc=$?"
echo "after"

# === functions2__g22_counter_while_status ===
#!/bin/bash
tries=0
attempt() {
  tries=$((tries + 1))
  return $(( tries < 4 ))
}
until attempt; do
  echo "try $tries failed"
done
echo "succeeded after $tries"

# === functions2__g23_dollar_at_wrapper_capture ===
#!/bin/bash
join() {
  local sep=$1; shift
  local out="" first=1 x
  for x in "$@"; do
    if (( first )); then out=$x; first=0; else out="$out$sep$x"; fi
  done
  printf '%s' "$out"
}
line=$(join ", " alpha beta "gamma delta")
echo "[$line]"
echo "[$(join - 1 2 3)]"

# === functions2__g24_recursive_local_scope ===
#!/bin/bash
depth_report() {
  local depth=$1
  local label="d$depth"
  if (( depth < 3 )); then
    depth_report $((depth + 1))
  fi
  echo "$label after child, depth=$depth"
}
label="top"
depth_report 0
echo "label=$label"

# === functions2_min__m07a_negated_status_loop ===
#!/bin/bash
while ! false; do
  echo "in loop"
  break
done
echo end

# === functions2_min__m07b_while_not_fn ===
#!/bin/bash
f() { return 1; }
while ! f; do
  echo "in loop"
  break
done
echo end

# === functions2_min__m07c_if_not_fn ===
#!/bin/bash
f() { return 1; }
if ! f; then echo "negated true"; fi

# === functions2_min__m07d_while_not_cmd ===
#!/bin/bash
while ! grep -q zzz /dev/null; do
  echo "in loop"
  break
done
echo end

# === functions2_min__m07e_while_not_fn_rc0 ===
#!/bin/bash
f() { return 0; }
while ! f; do
  echo "should not run"
  break
done
echo end

# === functions2_min__m11_local_dynamic ===
#!/bin/bash
x=global
show() { local x=local; inner; }
inner() { echo "$x"; }
show

# === functions2_min__m18_fn_in_if ===
#!/bin/bash
if true; then
  f() { echo x; }
fi
f

# === functions2_min__m18b_fn_in_fn ===
#!/bin/bash
outer() {
  inner_fn() { echo "inner"; }
  inner_fn
}
outer

# === functions3__h01_interp_capture ===
#!/bin/bash
greet() { echo "hello $1"; }
echo "result: $(greet bob)"
msg="out=$(greet amy)!"
echo "$msg"

# === functions3__h02_local_array ===
#!/bin/bash
build() {
  local -a items=("$@")
  local i
  for i in "${!items[@]}"; do
    echo "$i:${items[$i]}"
  done
  echo "count=${#items[@]}"
}
build apple "big pear" cherry

# === functions3__h03_noparen_function ===
#!/bin/bash
function show {
  echo "args=$#"
  echo "first=$1"
}
function other
{
  show "$@" extra
}
other one two

# === functions3__h04_dollar_star_ifs ===
#!/bin/bash
join() {
  local IFS=,
  echo "$*"
  echo "$@"
}
join a b "c d"

# === functions3__h05_shift_loop ===
#!/bin/bash
sum_all() {
  local total=0
  while [ $# -gt 0 ]; do
    total=$((total + $1))
    shift
  done
  echo "$total"
}
x=$(sum_all 1 2 3 4)
echo "sum: $x"
echo "direct: $(sum_all 10 20)"

# === functions3__h06_fn_in_pipeline_right ===
#!/bin/bash
upper() {
  tr 'a-z' 'A-Z'
}
count_lines() {
  wc -l | tr -d ' '
}
printf 'one\ntwo\nthree\n' | upper | count_lines
printf 'abc\n' | upper

# === functions3__h07_fn_output_while_read ===
#!/bin/bash
list_items() {
  echo "red"
  echo "green"
  echo "blue"
}
n=0
list_items | while read -r item; do
  n=$((n + 1))
  echo "$n: $item"
done
echo "done"

# === functions3__h08_nested_capture_args ===
#!/bin/bash
double() { echo $(( $1 * 2 )); }
add() { echo $(( $1 + $2 )); }
r=$(add "$(double 3)" "$(double 4)")
echo "r=$r"
echo "chain: $(double $(add 1 2))"

# === functions3__h09_local_capture_status ===
#!/bin/bash
check() {
  if [ "$1" -gt 5 ]; then
    echo "big"
    return 0
  fi
  echo "small"
  return 3
}
f() {
  local out
  out=$(check "$1")
  local rc=$?
  echo "out=$out rc=$rc"
  return $rc
}
f 2
f 9
echo "last=$?"

# === functions3__h10_set_inside_fn ===
#!/bin/bash
show_pos() {
  echo "before: $# [$*]"
  set -- x y z
  echo "after: $# [$*]"
}
set -- outer1 outer2
show_pos a b c
echo "global: $# [$*]"

# === functions3__h11_default_args ===
#!/bin/bash
connect() {
  local host=${1:-localhost}
  local port=${2:-8080}
  local mode=${3:-"tcp mode"}
  echo "$host:$port ($mode)"
}
connect
connect example.org
connect "" 443
connect a b c
name=$(connect dev)
echo "[$name]"

# === functions3__h12_recursion_array_global ===
#!/bin/bash
result=()
walk() {
  local depth=$1
  if (( depth == 0 )); then
    return
  fi
  result+=("d$depth")
  walk $((depth - 1))
  result+=("u$depth")
}
walk 3
echo "${result[*]}"
echo "n=${#result[@]}"

# === functions3__h13_fn_in_condition_loop ===
#!/bin/bash
counter=0
more() {
  counter=$((counter + 1))
  [ "$counter" -le 3 ]
}
while more; do
  echo "iter $counter"
done
if ! more; then echo "stopped at $counter"; fi

# === functions3__h14_case_on_capture ===
#!/bin/bash
kind() {
  case "$1" in
    *.txt) echo text ;;
    *.sh) echo script ;;
    *) echo other ;;
  esac
}
for f in notes.txt run.sh img.png; do
  case "$(kind "$f")" in
    text) echo "$f is text" ;;
    script) echo "$f is script" ;;
    *) echo "$f unknown" ;;
  esac
done

# === functions3__h15_arith_on_capture ===
#!/bin/bash
get_count() { echo 7; }
n=$(get_count)
echo $((n * 6))
echo "$(( $(get_count) + 1 ))"
if (( $(get_count) > 5 )); then echo big; fi

# === functions3__h16_fn_or_fallback ===
#!/bin/bash
find_key() {
  case "$1" in
    a) echo "alpha" ;;
    *) return 1 ;;
  esac
}
val=$(find_key z) || val="default"
echo "val=$val"
find_key a || echo "missing a"
find_key q || echo "missing q"

# === functions3__h17_array_arg_passing ===
#!/bin/bash
show_all() {
  echo "n=$#"
  for item in "$@"; do
    echo "[$item]"
  done
}
fruits=("apple pie" banana "cherry")
show_all "${fruits[@]}"
show_all "${fruits[@]:1}"
show_all ${fruits[@]}

# === functions3__h18_stdin_heredoc_fn ===
#!/bin/bash
emit() {
  cat
  echo "end of input"
}
emit <<'END'
line one
line two
END
x=$(emit <<EOT
inline $HOME_NOT_SET_X
EOT
)
echo "$x"

# === functions3__h19_fn_name_dynamic_call ===
#!/bin/bash
alpha() { echo "A:$1"; }
beta() { echo "B:$1"; }
for name in alpha beta; do
  $name "item"
done
out=$(alpha x)$(beta y)
echo "$out"

# === functions3__h20_return_count ===
#!/bin/bash
count_matches() {
  local pat=$1; shift
  local n=0 w
  for w in "$@"; do
    [[ $w == $pat ]] && n=$((n + 1))
  done
  return $n
}
count_matches "a*" apple avocado berry
echo "rc=$?"
count_matches "z*" apple
echo "rc=$?"

# === functions3__h21_exit_in_subshell_fn ===
#!/bin/bash
risky() {
  echo "partial"
  exit 4
}
out=$(risky)
echo "captured=[$out] status=$?"
risky | cat
echo "pipeline status=${PIPESTATUS[0]}"

# === functions3__h22_unset_local_scope ===
#!/bin/bash
val=global
outer() {
  local val=outer
  inner
  echo "outer sees: $val"
}
inner() {
  echo "inner sees: $val"
  val=changed
}
outer
echo "global now: $val"

# === functions3__h23_fn_echo_and_status ===
#!/bin/bash
validate() {
  if [[ -z "$1" ]]; then
    echo "error: empty" >&2
    return 2
  fi
  echo "ok:$1"
}
for v in "" hi; do
  res=$(validate "$v" 2>&1)
  echo "res=$res code=$?"
done
validate "" 2>/dev/null; echo "code=$?"

# === functions3__h24_fn_shift_default ===
#!/bin/bash
parse() {
  local cmd=${1:-help}
  shift 2>/dev/null || true
  echo "cmd=$cmd rest=$#"
  echo "rest=${*:-none}"
}
parse
parse run a b

# === functions3__h25_fn_pipe_status_exit ===
#!/bin/bash
f() { echo x; return 5; }
f | cat
echo "rc=$?"

# === functions3__m21a_pipestatus_min ===
#!/bin/bash
false | cat
echo "ps=${PIPESTATUS[0]}"

# === functions3__m21b_pipestatus_fn ===
#!/bin/bash
f() { return 4; }
f | cat
echo "ps=${PIPESTATUS[0]}"

# === functions4__k01_capture_sets_global ===
counter=0
bump() { counter=$((counter + 1)); echo "value-$counter"; }
out=$(bump)
echo "out=$out counter=$counter"
bump >/dev/null
echo "counter=$counter"

# === functions4__k02_mutual_recursion ===
is_even() {
  if [ "$1" -eq 0 ]; then echo yes; return 0; fi
  is_odd $(( $1 - 1 ))
}
is_odd() {
  if [ "$1" -eq 0 ]; then echo no; return 1; fi
  is_even $(( $1 - 1 ))
}
for n in 0 3 4 7 10; do
  printf '%s: %s\n' "$n" "$(is_even "$n")"
done

# === functions4__k03_many_args ===
show() {
  echo "count=$#"
  echo "first=$1 tenth=${10} last=${!#}"
  echo "all=$*"
}
show a b c d e f g h i j k l
show "x y" "" z

# === functions4__k04_shift_n_forward ===
skip_and_join() {
  shift 3
  local IFS=,
  echo "rest=$*"
  echo "left=$#"
}
skip_and_join one two three four five
skip_and_join 1 2
echo "status=$?"

# === functions4__k05_array_via_echo_read ===
words() {
  echo "alpha beta gamma delta"
}
read -ra parts <<< "$(words)"
echo "count=${#parts[@]}"
for p in "${parts[@]}"; do echo "[$p]"; done

# === functions4__k06_array_via_global ===
RESULT=()
collect() {
  RESULT=()
  local i
  for i in "$@"; do
    if [ $((i % 2)) -eq 0 ]; then RESULT+=("even:$i"); fi
  done
}
collect 1 2 3 4 5 6
echo "n=${#RESULT[@]}"
printf '%s\n' "${RESULT[@]}"

# === functions4__k07_callback_by_name ===
apply_each() {
  local fn=$1; shift
  for item in "$@"; do
    "$fn" "$item"
  done
}
double() { echo $(( $1 * 2 )); }
shout() { echo "${1^^}!"; }
apply_each double 1 2 3
apply_each shout hello world

# === functions4__k08_hook_variable ===
on_start() { echo "start: $1"; }
on_done() { echo "done: $1 after ${2:-?}s"; }
hook_start=on_start
hook_done=on_done
run_job() {
  $hook_start "$1"
  sleep 0
  $hook_done "$1" 3
}
run_job build
hook_done=missing_hook
run_job test 2>/dev/null
echo "status=$?"

# === functions4__k09_conditional_definition ===
if [ "${MODE:-fast}" = fast ]; then
  helper() { echo "fast helper $1"; }
else
  helper() { echo "slow helper $1"; }
fi
helper one
MODE=slow
if [ "$MODE" = slow ]; then
  helper() { echo "slow helper $1"; }
fi
helper two

# === functions4__k10_return_from_loop ===
find_index() {
  local target=$1 i=0
  for item in apple banana cherry date; do
    if [ "$item" = "$target" ]; then
      echo "$i"
      return 0
    fi
    i=$((i + 1))
  done
  echo "none"
  return 1
}
idx=$(find_index cherry); echo "cherry->$idx"
idx=$(find_index fig); st=$?; echo "fig->$idx st=$st"

# === functions4__k11_return_in_case_in_while ===
classify() {
  local n=0 item
  for item in "$@"; do
    n=$((n + 1))
    case "$item" in
      stop*) echo "stopped at $n"; return 3 ;;
      skip*) continue ;;
      *) break ;;
    esac
  done
  echo "plain $item after $n"
  return 0
}
classify skip_a skip_b stop_now; echo "rc=$?"
classify skip_me word; echo "rc=$?"
classify word; echo "rc=$?"

# === functions4__k12_pipe_into_while_read ===
emit() {
  printf '%s\n' one two three
}
count=0
emit | while read -r w; do
  count=$((count + 1))
  echo "saw $w"
done
echo "count=$count"

# === functions4__k13_fn_in_arith ===
square() { echo $(( $1 * $1 )); }
offset() { echo 10; }
total=$(( $(square 4) + $(offset) * 2 ))
echo "total=$total"
echo $(( $(square 3) - $(square 2) ))

# === functions4__k14_fn_in_double_bracket ===
status_of() { echo "$1" | tr a-z A-Z; }
if [[ $(status_of ok) == OK ]]; then echo match; fi
if [[ $(status_of no) != OK* ]]; then echo nomatch; fi
[[ -n $(status_of "") ]] || echo empty

# === functions4__k15_for_in_capture ===
list_files() {
  echo "red green"
  echo "blue"
}
for color in $(list_files); do
  echo "color:$color"
done
for word in $(list_files | tr ' ' '\n' | sort -r); do
  printf '<%s>' "$word"
done
echo

# === functions4__k16_default_optional_params ===
greet() {
  local name=${1:-world}
  local punct=${2:-!}
  local greeting="${GREETING-Hello}"
  echo "$greeting, $name$punct"
}
greet
greet Ann
greet Bob ?
name_from_env="x"
greet "" .

# === functions4__k17_funcname_stack ===
inner() { echo "inner called by ${FUNCNAME[1]} (depth ${#FUNCNAME[@]})"; }
outer() { echo "in ${FUNCNAME[0]}"; inner; }
outer
inner

# === functions4__k18_local_readonly ===
show_const() {
  local -r limit=5
  echo "limit=$limit"
  (limit=9) 2>/dev/null
  echo "after subshell try: $?"
  local -r -a fruits=(apple pear)
  echo "fruits=${fruits[*]} n=${#fruits[@]}"
}
show_const
echo "outside limit='${limit-unset}'"

# === functions4__k19_wrapper_forward_args ===
log_run() {
  echo "[run] $*"
  "$@"
  local rc=$?
  echo "[rc=$rc]"
  return $rc
}
log_run printf '%s|' "a b" "c"; echo
log_run ls /nonexistent_dir_xyz_42 2>/dev/null
log_run echo "quoted  spaces" "  end"

# === functions4__k20_nested_wrapper_capture ===
inner_val() { echo "inner:$*"; }
wrap() { inner_val "$@" | tr ':' '='; }
res=$(wrap x "y z")
echo "res=$res"
outer() { local v; v=$(wrap "$@"); echo "outer got [$v]"; }
outer 1 2

# === functions4__k21_return_count_and_global_list ===
FOUND=()
scan() {
  FOUND=()
  local f
  for f in "$@"; do
    case $f in
      *.txt) FOUND+=("$f") ;;
    esac
  done
  return ${#FOUND[@]}
}
scan a.txt b.md c.txt d
echo "rc=$? found=${FOUND[*]}"
scan
echo "rc=$? found=${#FOUND[@]}"

# === functions4__k22_recursive_tree_depth ===
walk() {
  local depth=$1; shift
  local node
  for node in "$@"; do
    printf '%*s%s\n' $((depth * 2)) '' "$node"
  done
  if (( depth < 2 )); then
    walk $((depth + 1)) "${node}_a" "${node}_b"
  fi
}
walk 0 root

# === functions4__k23_fn_output_in_heredoc ===
banner() { echo "== $1 =="; }
cat <<EOT
$(banner Title)
body $(banner Inner)
EOT

# === functions4__k24_fn_consumes_stdin ===
sum_lines() {
  local total=0 line
  while IFS= read -r line; do
    total=$((total + line))
  done
  echo "total=$total"
}
sum_lines <<'DATA'
10
20
12
DATA
printf '5\n6\n' | sum_lines

# === functions4__k25_cmd_in_var_dispatch ===
cmd_add() { echo $(( $1 + $2 )); }
cmd_mul() { echo $(( $1 * $2 )); }
dispatch() {
  local op=$1; shift
  if declare -F "cmd_$op" >/dev/null; then
    "cmd_$op" "$@"
  else
    echo "unknown op: $op" >&2
    return 2
  fi
}
dispatch add 2 3
dispatch mul 4 5
dispatch pow 2 3
echo "rc=$?"

# === functions4__m09b_cond_def_test ===
MODE=fast
if [ "$MODE" = fast ]; then
  helper() { echo "fast"; }
fi
helper

# === functions4__m09c_cond_def_else ===
if true; then
  helper() { echo "fast"; }
else
  helper() { echo "slow"; }
fi
helper

# === functions4__m09d_cond_def_inside_test ===
x=1
if [ "$x" -eq 1 ]; then
  helper() { echo "one"; }
fi
helper

# === functions4__m09e_else_branch_fn ===
if [ 1 = 1 ]; then
  echo a
else
  helper() { echo "slow"; }
fi
helper

# === functions4__m09f_else_only_fn ===
if [ 1 = 2 ]; then
  echo a
else
  helper() { echo "slow"; }
fi
helper

# === functions4__m17a_funcname_min ===
outer() { echo "in ${FUNCNAME[0]}"; }
outer

# === functions4__m18a_local_r_subshell_min ===
f() {
  local -r x=5
  (x=9) 2>/dev/null
  echo "rc=$?"
}
f

# === functions4__m18b_readonly_subshell_min ===
readonly x=5
(x=9) 2>/dev/null
echo "rc=$?"

# === functions4__m25a_declare_f_min ===
cmd_add() { echo $(( $1 + $2 )); }
if declare -F cmd_add >/dev/null; then echo found; else echo missing; fi

# === functions4__m25b_dyn_name_min ===
cmd_add() { echo "added"; }
op=add
"cmd_$op"

# === functions4__m25c_declare_f_in_fn ===
cmd_add() { echo "added"; }
check() { if declare -F "cmd_$1" >/dev/null; then echo found; else echo missing; fi; }
check add

# === functions4__m26_unused_fn_by_name ===
hello() { echo "hi from hello"; }
name=hello
"$name"

# === functions4__m27_unused_fn_declare ===
hello() { echo "hi from hello"; }
if declare -F hello >/dev/null; then echo yes; fi

# === functions4__m28_name_built_from_parts ===
cmd_add() { echo "added"; }
p=cmd
"${p}_add"

# === functions4__m29_name_built_from_parts_in_fn ===
cmd_add() { echo "added"; }
run_op() { "cmd_$1"; }
run_op add

# === functions4__m30_dispatch_names_in_array ===
greet_en() { echo "hello"; }
greet_fr() { echo "bonjour"; }
for lang in en fr; do
  "greet_$lang"
done

# === functions5__m01_status_in_cmdsub ===
#!/bin/bash
echo $(false; echo $?)

# === functions5__m02_status_in_cmdsub_fn ===
#!/bin/bash
f() { return 3; }
echo "got $(f; echo $?)"

# === functions5__m03_heredoc_cmdsub_dquote ===
#!/bin/bash
cat <<EOT
$(echo "hi")
EOT

# === functions5__m04_heredoc_cmdsub_var_dquote ===
#!/bin/bash
x=hi
cat <<EOT
$(echo "$x")
EOT

# === functions5__m05_heredoc_cmdsub_plain ===
#!/bin/bash
x=hi
cat <<EOT
$(echo x)
EOT

# === functions5__m06_while_compound_min ===
#!/bin/bash
while true; [ 1 -eq 0 ]; do echo x; done
echo ok

# === functions5__m07_for_noin_top ===
#!/bin/bash
for v; do echo "$v"; done

# === functions5__p01_log_levels ===
#!/bin/bash
LOG_LEVEL=2
declare_levels() { :; }
log() {
  local lvl=$1; shift
  local num=0
  case $lvl in
    DEBUG) num=0 ;;
    INFO) num=1 ;;
    WARN) num=2 ;;
    ERROR) num=3 ;;
  esac
  if (( num >= LOG_LEVEL )); then
    printf '[%-5s] %s\n' "$lvl" "$*"
  fi
}
log DEBUG "hidden"
log INFO "also hidden"
log WARN "shown $LOG_LEVEL"
log ERROR "boom: $(echo nested)"
LOG_LEVEL=0
log DEBUG "now visible"

# === functions5__p02_validate_status ===
#!/bin/bash
is_number() {
  case $1 in
    ''|*[!0-9]*) return 1 ;;
  esac
  return 0
}
is_in_range() {
  is_number "$1" || return 2
  [ "$1" -ge "$2" ] && [ "$1" -le "$3" ]
}
for v in 5 abc 42 -1 99; do
  if is_in_range "$v" 1 50; then
    echo "$v: in range"
  else
    echo "$v: rc=$?"
  fi
done

# === functions5__p03_format_text_cond ===
#!/bin/bash
fmt_money() {
  local cents=$1
  printf '$%d.%02d' $((cents / 100)) $((cents % 100))
}
fmt_pad() { printf '%-8s|' "$1"; }
total=0
for amt in 250 1999 5; do
  total=$((total + amt))
  if [ "$(fmt_money "$amt")" = '$2.50' ]; then
    echo "exact match for 250"
  fi
done
echo "total: $(fmt_money $total)"
[ -n "$(fmt_pad x)" ] && echo "padded: $(fmt_pad ab)"

# === functions5__p04_capture_or_handle ===
#!/bin/bash
handle() { echo "handler got status $1" >&2; echo "fallback"; }
lookup() {
  case $1 in
    alpha) echo "A1" ;;
    beta) echo "B2" ;;
    *) return 4 ;;
  esac
}
for k in alpha gamma beta; do
  out=$(lookup "$k") || out=$(handle $?)
  echo "$k => $out"
done
val=$(lookup zeta) || echo "failed with $?"
echo "val='$val'"

# === functions5__p05_capture_rc_both ===
#!/bin/bash
count_files() {
  local n=0 f
  for f in "$@"; do
    [ -e "$f" ] && n=$((n + 1))
  done
  echo "$n"
  [ "$n" -gt 0 ]
}
out=$(count_files /nonexistent_a /nonexistent_b); rc=$?
echo "out=[$out] rc=$rc"
out=$(count_files /bin/sh /nonexistent_b /); rc=$?
echo "out=[$out] rc=$rc"
if out=$(count_files /tmp /etc/hostname_nope); then echo "yes $out"; else echo "no $out"; fi

# === functions5__p06_global_in_loop ===
#!/bin/bash
total=0
count=0
last=""
bump() {
  total=$((total + $1))
  count=$((count + 1))
  last="item$1"
}
for n in 3 4 5; do
  bump "$n"
  echo "after $n: total=$total count=$count last=$last"
done
for n in 10 20; do bump $n; done
echo "final $total $count $last"

# === functions5__p07_arith_args ===
#!/bin/bash
square() { result=$(( $1 * $1 )); }
add3() { local a=$1 b=$2 c=$3; echo $((a + b + c)); }
for i in 1 2 3; do
  square $((i + 1))
  echo "square of $((i + 1)) = $result"
done
x=7
echo "add3: $(add3 $((x * 2)) $((x - 10)) $((x % 4)))"
neg=$(( -x ))
echo "neg=$neg"
square "$((neg))"
echo "result=$result"

# === functions5__p08_self_recursion_args ===
#!/bin/bash
sum_to() {
  local n=$1 acc=${2:-0}
  if [ "$n" -le 0 ]; then
    echo "$acc"
    return
  fi
  sum_to $((n - 1)) $((acc + n))
}
sum_to 5
sum_to 10
digits() {
  local n=$1 out=$2
  if (( n < 10 )); then
    echo "$n$out"
  else
    digits "$((n / 10))" "$((n % 10))$out"
  fi
}
digits 90817
digits 7

# === functions5__p09_heredoc_usage ===
#!/bin/bash
PROG=tool
usage() {
  cat <<EOT
Usage: $PROG [options] <file>
  -v    verbose (level ${LEVEL:-1})
  -h    show help
EOT
}
show() {
  local label=$1
  cat <<-EOF
	== $label ==
	value: ${2:-none}
	EOF
}
usage
show first
show second "given value"

# === functions5__p10_heredoc_write_read ===
#!/bin/bash
write_conf() {
  local name=$1 port=$2
  cat > "$3" <<CONF
[server]
name = $name
port = $((port + 1))
path = /fixed
CONF
}
tmp=$(mktemp -d)
write_conf alpha 8000 "$tmp/a.conf"
while IFS= read -r line; do
  echo "conf: $line" | sed "s#$tmp#TMP#"
done < "$tmp/a.conf"
rm -rf "$tmp"

# === functions5__p11_exit_die_or ===
#!/bin/bash
die() {
  echo "fatal: $*" >&2
  exit 3
}
need() {
  [ -n "$1" ] || die "missing value for $2"
  echo "ok $2=$1"
}
need hello greeting
need "" name
echo "not reached"

# === functions5__p12_name_log_var ===
#!/bin/bash
log=/dev/null
log() {
  echo "LOG: $*"
}
log "one"
echo "var log is $log"
log=5
log "two $log"
cnt=0
max() {
  local best=$1; shift
  for v; do
    if [ "$v" -gt "$best" ]; then best=$v; fi
  done
  echo "$best"
}
nums=(4 19 7)
echo "max=$(max "${nums[@]}")"
echo "max2=$(max 2 3)"

# === functions5__p13_name_test_fn ===
#!/bin/bash
test() {
  echo "my test called with $# args: $1"
  return 0
}
test alpha
if [ 1 -eq 1 ]; then echo "builtin still works"; fi
test beta
echo "rc=$?"

# === functions5__p14_words_in_for ===
#!/bin/bash
split_words() {
  local s=$1
  for w in $s; do
    echo "$w"
  done
}
for w in $(split_words "the quick  brown"); do
  echo "word:$w"
done
count=0
while read -r t; do
  count=$((count + 1))
  echo "tok$count=$t"
done <<< "$(split_words 'x y z')"

# === functions5__p15_text_while_cond ===
#!/bin/bash
tokens=(one two END three)
pos=0
tok=""
next_token() {
  tok=${tokens[$pos]}
  pos=$((pos + 1))
}
while next_token; [ "$tok" != END ]; do
  echo "seen $tok at pos $pos"
  if (( pos > 10 )); then break; fi
done
echo "stopped at $pos"

# === functions5__p16_status_case_helper ===
#!/bin/bash
classify() {
  case "$1" in
    *.txt|*.md) return 0 ;;
    *.sh) return 1 ;;
    *) return 2 ;;
  esac
}
for f in notes.txt run.sh image.png readme.md; do
  classify "$f"
  rc=$?
  case $rc in
    0) echo "$f: text" ;;
    1) echo "$f: script" ;;
    *) echo "$f: other ($rc)" ;;
  esac
done

# === functions5__p17_helper_library ===
#!/bin/bash
trim() {
  local s=$1
  s=${s#"${s%%[![:space:]]*}"}
  s=${s%"${s##*[![:space:]]}"}
  printf '%s' "$s"
}
upper() { printf '%s' "$1" | tr '[:lower:]' '[:upper:]'; }
join() {
  local sep=$1; shift
  local out="" first=1 item
  for item in "$@"; do
    if (( first )); then out=$item; first=0; else out+="$sep$item"; fi
  done
  printf '%s' "$out"
}
name=$(trim "   alice smith  ")
echo "[$(upper "$name")]"
echo "[$(join ', ' "$name" bob "$(trim ' carol ')")]"
echo "[$(join '-')]"

# === functions5__p18_fn_output_array ===
#!/bin/bash
list_items() {
  echo "red"
  echo "green"
  echo "blue"
}
items=($(list_items))
echo "count=${#items[@]}"
echo "second=${items[1]}"
lines=()
while IFS= read -r l; do lines+=("$l:${#l}"); done < <(list_items)
printf '%s\n' "${lines[@]}"

# === functions5__p19_fn_default_pad ===
#!/bin/bash
pad() {
  local width=${2:-4} val=$1
  printf '%0*d\n' "$width" "$val"
}
pad 7
pad $((6 * 7))
pad $((2 ** 3)) 6
w=3
pad "$((w * 2))" "$((w + 1))"

# === functions5__p20_counter_subshell ===
#!/bin/bash
n=0
bump() { n=$((n + 1)); echo "$n"; }
a=$(bump)
echo "a=$a n=$n"
bump >/dev/null
echo "n=$n"
for i in 1 2; do
  bump > /dev/null
done
echo "after loop n=$n"
{ bump; bump; } | cat
echo "after pipe n=$n"

# === functions5__p21_predicate_chain ===
#!/bin/bash
is_num() { [[ $1 =~ ^-?[0-9]+$ ]]; }
is_pos() { (( $1 > 0 )); }
for x in 4 -2 zz; do
  is_num "$x" && is_pos "$x" && echo "$x positive" || echo "$x not positive"
done
check_all() {
  local v
  for v in "$@"; do
    is_num "$v" || { echo "bad: $v"; return 1; }
  done
  echo "all good"
}
check_all 1 2 3; echo "rc=$?"
check_all 1 x 3; echo "rc=$?"

# === functions5__p22_first_match_return ===
#!/bin/bash
find_first() {
  local needle=$1; shift
  local i=0 x
  for x in "$@"; do
    i=$((i + 1))
    if [[ $x == "$needle"* ]]; then
      echo "$i:$x"
      return 0
    fi
  done
  return 1
}
hit=$(find_first ap apple banana apricot) && echo "hit $hit"
miss=$(find_first zz apple) || echo "miss rc=$?"
echo "miss=[$miss]"

# === functions5__p23_recursive_array_arg ===
#!/bin/bash
depth_sum() {
  local total=0 item
  for item in "$@"; do
    if [[ $item == *,* ]]; then
      IFS=, read -ra parts <<< "$item"
      total=$((total + $(depth_sum "${parts[@]}")))
    else
      total=$((total + item))
    fi
  done
  echo "$total"
}
echo "flat: $(depth_sum 1 2 3)"
echo "nested: $(depth_sum 1 4,5 2)"

# === functions5__p24_message_fmt_args ===
#!/bin/bash
log() {
  local lvl=$1; shift
  printf '%s %s\n' "$lvl" "$*"
}
x="a b"
log INFO "x=$x" 'q"uote' "tab	here"
log WARN "pct 100% \$HOME"
log ERROR

# === functions5__p25_log_with_stdout_stderr ===
#!/bin/bash
info() { echo "info: $*"; }
warn() { echo "warn: $*" >&2; }
run_step() {
  local name=$1
  info "start $name"
  if [ "$name" = bad ]; then
    warn "step $name failed"
    return 1
  fi
  info "done $name"
}
run_step good
run_step bad 2>/dev/null; echo "rc=$?"
run_step bad 2>&1 | sed 's/^/> /'

# === functions5__p26_heredoc_fn_body_pipe ===
#!/bin/bash
emit_csv() {
  local rows=$1
  cat <<CSV
id,name,score
$(for i in $(seq 1 "$rows"); do echo "$i,item$i,$((i * 10))"; done)
CSV
}
emit_csv 3 | awk -F, 'NR>1 { s += $3 } END { print "total", s }'
emit_csv 2 | head -n 2

# === functions5__p27_fn_exit_in_capture ===
#!/bin/bash
parse() {
  case $1 in
    [0-9]*) echo "$(( $1 * 2 ))" ;;
    *) echo "bad input: $1" >&2; exit 5 ;;
  esac
}
v=$(parse 21); echo "v=$v"
w=$(parse x); echo "w=$w"
echo "not reached"

# === functions5__p28_fn_name_shadow_cmd ===
#!/bin/bash
printf() { echo "custom printf: $*"; }
printf "hello %s" world
echo "still echo"
cd() { echo "cd is $1"; }
cd /tmp
unset -f printf
printf "%s\n" "back to builtin"

# === functions5__p29_fn_counter_arith_global ===
#!/bin/bash
declare -i hits=0
mark() { hits+=$1; }
for n in 2 5 1; do
  mark "$n"
  echo "hits=$hits"
done
mark $((hits * 2))
echo "final=$hits"

# === functions5__p30_fn_returns_empty_string ===
#!/bin/bash
maybe() { if [ "$1" = yes ]; then echo "value"; fi; }
r=$(maybe no)
if [ -z "$r" ]; then echo "empty result"; fi
if [ -n "$(maybe yes)" ]; then echo "nonempty result"; fi
for t in $(maybe no) $(maybe yes); do echo "tok=$t"; done

# === functions5__p31_fn_status_in_arith ===
#!/bin/bash
check() { [ "$1" -gt 3 ]; }
score=0
for i in 1 5 7; do
  check $i && score=$((score + i))
  echo "i=$i score=$score"
done
echo $(( $(check 2; echo $?) + 10 ))

# === functions5__p32_fn_dollar_at_join ===
#!/bin/bash
show() {
  echo "n=$# all=[$*]"
  printf '<%s>' "$@"; echo
}
show "a b" c
show
args=("x y" z)
show "${args[@]}"
show ${args[@]}

# === functions5__q01_for_no_in ===
#!/bin/bash
f() { for v; do echo "$v"; done; }
f a b

# === functions5__q02_min_test_for_noin ===
#!/bin/bash
g() {
  for x; do
    echo "item $x"
  done
}
g one two

# === functions5__q03_shift_no_arg_loop ===
#!/bin/bash
sum() {
  local t=0
  for n; do t=$((t + n)); done
  echo "$t"
}
sum 1 2 3
sum

# === functions5__r02_for_noin_in_fn_args ===
#!/bin/bash
show() { for a; do echo "[$a]"; done; }
show x y

# === functions5__r03_while_compound_cond ===
#!/bin/bash
n=0
step() { n=$((n + 1)); }
while step; [ "$n" -lt 3 ]; do echo "n=$n"; done
echo "end $n"

# === functions5__r04_cmdsub_rc_in_arith ===
#!/bin/bash
check() { [ "$1" -gt 3 ]; }
echo $(( $(check 2; echo $?) + 10 ))
x=$(check 9; echo $?); echo "x=$x"

# === functions5__r05_heredoc_cmdsub_fnarg ===
#!/bin/bash
gen() {
  local rows=$1
  cat <<CSV
$(for i in $(seq 1 "$rows"); do echo "$i"; done)
CSV
}
gen 3

# === functions5__r06_heredoc_cmdsub_plain ===
#!/bin/bash
n=2
cat <<EOT
$(echo "v=$n")
EOT

# === functions5__r07_seq_quoted_arg ===
#!/bin/bash
rows=3
for i in $(seq 1 "$rows"); do echo "$i"; done

# === functions6__s01_local_multi_decl ===
#!/bin/bash
f() {
  local a=1 b="two words" c
  local -i n=5*2
  c="$a-$b-$n"
  echo "$c"
}
f
f

# === functions6__s02_printf_v_outvar ===
#!/bin/bash
mkresult() {
  printf -v "$1" '%s-%s' "$2" "$3"
}
mkresult res alpha beta
echo "res=$res"
mkresult other x y
echo "other=$other"

# === functions6__s03_outvar_chain ===
#!/bin/bash
upper() { printf -v "$2" '%s' "${1^^}"; }
wrap() { local tmp; upper "$1" tmp; printf -v "$2" '[%s]' "$tmp"; }
wrap "hello" out
echo "$out"

# === functions6__s04_chain_pass_output ===
#!/bin/bash
double() { echo $(( $1 * 2 )); }
addone() { echo $(( $1 + 1 )); }
pipeline() {
  local v
  v=$(double "$1")
  v=$(addone "$v")
  echo "final: $v"
}
pipeline 5
pipeline 10

# === functions6__s05_recursive_reverse ===
#!/bin/bash
rev() {
  local s=$1
  if [ ${#s} -le 1 ]; then
    echo "$s"
    return
  fi
  local rest=${s:1}
  echo "$(rev "$rest")${s:0:1}"
}
rev "abcdef"
rev "x"
rev ""

# === functions6__s06_tree_depth ===
#!/bin/bash
declare -A kids
kids[root]="a b"
kids[a]="c"
kids[b]=""
kids[c]="d"
kids[d]=""
depth() {
  local node=$1 max=0 child d
  for child in ${kids[$node]}; do
    d=$(depth "$child")
    (( d > max )) && max=$d
  done
  return $(( max + 1 ))
}
depth root
echo "depth=$?"

# === functions6__s07_return_arith ===
#!/bin/bash
sq() { return $(( $1 * $1 )); }
sq 3
echo "rc=$?"
sq 12
echo "rc=$?"

# === functions6__s08_function_keyword_brace ===
#!/bin/bash
function greet {
  echo "hi $1"
}
function shout() {
  echo "HI $1"
}
greet bob
shout bob

# === functions6__s09_shadow_builtin_echo ===
#!/bin/bash
cd() { echo "fake cd to $1"; }
printf() { echo "fake printf: $*"; }
cd /tmp
printf "%s\n" hi
builtin printf "%s\n" real

# === functions6__s10_shadow_test ===
#!/bin/bash
test() { echo "my test $*"; return 0; }
test -f /nonexistent
echo "rc=$?"
[ 1 -eq 2 ]
echo "bracket rc=$?"

# === functions6__s11_stdout_stderr_mix ===
#!/bin/bash
log_err() { echo "ERROR: $*" >&2; }
check() {
  if [ "$1" -lt 0 ]; then
    log_err "negative: $1"
    echo "bad"
    return 1
  fi
  echo "good $1"
}
check 4
check -2
echo "rc=$?"

# === functions6__s13_call_before_define ===
#!/bin/bash
outer() {
  echo "outer start"
  inner "$1"
  echo "outer end"
}
inner() {
  echo "inner got $1"
}
outer 7

# === functions6__s14_main_call_before_helpers ===
#!/bin/bash
main() {
  local x
  x=$(compute 6)
  show "$x"
}
compute() { echo $(( $1 * 7 )); }
show() { printf 'value=%s\n' "$1"; }
main "$@"

# === functions6__s15_fn_name_logging ===
#!/bin/bash
log() {
  local level=$1; shift
  printf '[%s] %s\n' "$level" "$*"
}
step_one() { log INFO "starting"; log WARN "careful $1"; }
step_one 42
log DEBUG "done"

# === functions6__s16_arith_return_expr ===
#!/bin/bash
score() {
  local a=$1 b=$2
  return $(( (a + b) % 256 ))
}
score 100 200
echo "rc=$?"
score 1 2
echo "rc=$?"

# === functions6__s17_local_mixed_array ===
#!/bin/bash
collect() {
  local -a items=(one two) && local label="set" count=${#items[@]}
  items+=("three")
  echo "$label:${#items[@]}:${items[*]}"
  echo "count=$count"
}
collect

# === functions6__s18_outvar_array ===
#!/bin/bash
split_into() {
  local IFS=,
  read -ra "$1" <<< "$2"
}
split_into parts "a,b,c"
echo "${#parts[@]} ${parts[1]}"

# === functions6__s19_outvar_default_name ===
#!/bin/bash
get_val() {
  local __out=${1:-RESULT}
  printf -v "$__out" '%s' "computed"
}
get_val
echo "RESULT=$RESULT"
get_val MYVAR
echo "MYVAR=$MYVAR"

# === functions6__s20_recursive_collect_stdout ===
#!/bin/bash
perms() {
  local prefix=$1 rest=$2
  if [ -z "$rest" ]; then
    echo "$prefix"
    return
  fi
  local i
  for ((i = 0; i < ${#rest}; i++)); do
    perms "$prefix${rest:i:1}" "${rest:0:i}${rest:i+1}"
  done
}
perms "" "abc" | paste -sd' '

# === functions6__s21_fn_echo_then_stderr_status ===
#!/bin/bash
fetch() {
  if [[ "$1" == bad ]]; then
    echo "fail: $1" >&2
    return 3
  fi
  echo "data:$1"
}
out=$(fetch good); echo "got $out rc=$?"
out=$(fetch bad 2>/dev/null); echo "got '$out' rc=$?"
fetch bad
echo "last rc=$?"

# === functions6__s22_nested_fn_def_in_main ===
#!/bin/bash
main() {
  helper() { echo "helper $1"; }
  helper one
  helper two
}
main

# === functions6__s23_return_from_nested_loops ===
#!/bin/bash
find_pair() {
  local target=$1 i j
  for ((i = 1; i <= 5; i++)); do
    for ((j = i; j <= 5; j++)); do
      if (( i * j == target )); then
        echo "$i $j"
        return 0
      fi
    done
  done
  return 1
}
find_pair 12
find_pair 49 || echo "none"

# === functions6__s24_outvar_in_loop_accumulate ===
#!/bin/bash
add_item() { printf -v "$1" '%s%s;' "${!1}" "$2"; }
acc=""
for w in x y z; do
  add_item acc "$w"
done
echo "$acc"

# === functions6_min__m03a_upper_direct ===
#!/bin/bash
upper() { printf -v "$2" '%s' "${1^^}"; }
upper "hello" out
echo "$out"

# === functions6_min__m03b_outvar_pass_local_name ===
#!/bin/bash
set_it() { printf -v "$1" '%s' "val"; }
relay() { local tmp; set_it "$1"; echo "tmp=[$tmp]"; }
relay tmp
echo "[$tmp]"

# === functions6_min__m03c_outvar_fwd ===
#!/bin/bash
set_it() { printf -v "$1" '%s' "val"; }
relay() { set_it "$1"; }
relay out
echo "[$out]"

# === functions6_min__m03d_outvar_fwd_local ===
#!/bin/bash
set_it() { printf -v "$2" '%s' "val"; }
relay() { local tmp; set_it x tmp; printf -v "$2" '<%s>' "$tmp"; }
relay "" out
echo "[$out]"

# === functions6_min__m03e_printf_local_same_fn ===
#!/bin/bash
f() { local t; printf -v t '%s' "val"; echo "[$t]"; }
f

# === functions6_min__m03f_printf_local_then_callee ===
#!/bin/bash
set_it() { printf -v "$1" '%s' "val"; }
f() { local t; set_it t; echo "[$t]"; }
f

# === functions6_min__m03g_printf_global_callee_local_reader ===
#!/bin/bash
set_it() { printf -v "$1" '%s' "val"; }
f() { local t=old; set_it t; echo "[$t]"; }
f

# === functions6_min__m17a_local_arr_and ===
#!/bin/bash
f() {
  local -a items=(one two) && echo "${#items[@]}"
  items+=("three")
  echo "${#items[@]}"
}
f

# === functions6_min__m17b_local_arr_plain ===
#!/bin/bash
f() {
  local -a items=(one two)
  items+=("three")
  echo "${#items[@]}"
}
f

# === functions6_min__m17c_global_arr_and ===
#!/bin/bash
items=(one two) && echo "${#items[@]}"
items+=("three")
echo "${#items[@]}"

# === functions6_min__m17d_local_and_nonarr ===
#!/bin/bash
f() {
  local x=1 && echo "x=$x"
  echo "$x"
}
f

# === functions6_min__m17f_local_arr_semicolon ===
#!/bin/bash
f() {
  local -a items=(one two); echo "${#items[@]}"
}
f

# === functions7__t01_progress_and_global ===
#!/bin/bash
RESULT=""
process() {
  local item
  for item in "$@"; do
    echo "processing $item..."
    RESULT+="[$item]"
  done
  echo "done"
}
process a b c
echo "result=$RESULT"

# === functions7__t02_array_by_name_push ===
#!/bin/bash
push() {
  local -n _arr=$1
  _arr+=("$2")
}
fruits=(apple)
push fruits banana
push fruits "cherry pie"
echo "${#fruits[@]}"
printf '<%s>\n' "${fruits[@]}"

# === functions7__t03_here_string_arg_read ===
#!/bin/bash
split_pair() {
  local first second
  read -r first second <<< "$1"
  echo "first=$first second=$second"
}
split_pair "key   value with spaces"
split_pair "single"
split_pair "  lead trail  "

# === functions7__t04_arith_helper ===
#!/bin/bash
square() { echo $(( $1 * $1 )); }
offset=$(( $(square 3) + 1 ))
echo "offset=$offset"
total=0
for i in 1 2 3; do
  total=$(( total + $(square "$i") ))
done
echo "total=$total"

# === functions7__t05_helper_in_dbl_bracket ===
#!/bin/bash
trim() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf '%s' "$s"
}
for v in "  abc  " "x" "  "; do
  if [[ $(trim "$v") == abc ]]; then
    echo "match: [$v]"
  elif [[ -n $(trim "$v") ]]; then
    echo "other: [$v]"
  else
    echo "blank"
  fi
done

# === functions7__t06_case_on_helper ===
#!/bin/bash
kind_of() {
  case "$1" in
    *.sh) echo script ;;
    *.txt|*.md) echo text ;;
    *) echo unknown ;;
  esac
}
for f in run.sh notes.md photo.png; do
  case $(kind_of "$f") in
    script) echo "$f: run it" ;;
    text) echo "$f: read it" ;;
    *) echo "$f: skip" ;;
  esac
done

# === functions7__t07_for_list_from_helper ===
#!/bin/bash
words() {
  local IFS=,
  echo $1
}
for w in $(words "x,y,z") tail; do
  echo "w=$w"
done

# === functions7__t08_multi_return_read ===
#!/bin/bash
minmax() {
  local min=$1 max=$1 v
  for v in "$@"; do
    (( v < min )) && min=$v
    (( v > max )) && max=$v
  done
  echo "$min $max"
}
read -r lo hi <<< "$(minmax 7 3 9 4)"
echo "lo=$lo hi=$hi"
read -r lo hi <<< "$(minmax 1)"
echo "lo=$lo hi=$hi"

# === functions7__t09_library_order ===
#!/bin/bash
main() {
  greet_all "$@"
  log "finished with ${#NAMES[@]} names"
}
greet_all() {
  NAMES=("$@")
  local n
  for n in "${NAMES[@]}"; do
    greet "$n"
  done
}
greet() { log "hello $(upper "$1")"; }
upper() { echo "${1^^}"; }
log() { echo "[log] $*"; }
main ann bob

# === functions7__t10_eval_push_by_name ===
#!/bin/bash
add_to() {
  eval "$1+=(\"\$2\")"
}
items=()
add_to items "one"
add_to items "two words"
for i in "${!items[@]}"; do
  echo "$i:${items[i]}"
done

# === functions7__t11_split_into_array_by_name ===
#!/bin/bash
split_csv() {
  local -n _out=$2
  IFS=, read -r -a _out <<< "$1"
}
split_csv "alpha,beta,,gamma" parts
echo "n=${#parts[@]}"
for p in "${parts[@]}"; do echo "[$p]"; done

# === functions7__t12_predicate_in_arith_cond ===
#!/bin/bash
is_even() { (( $1 % 2 == 0 )); }
count=0
for n in 1 2 3 4 5 6; do
  if is_even "$n"; then
    count=$((count + 1))
  fi
done
echo "evens=$count"
while ! is_even "$count"; do
  count=$((count + 1))
done
echo "final=$count"

# === functions7__t13_set_positional_in_fn ===
#!/bin/bash
reset_args() {
  set -- x y z
  echo "inside: $# $*"
}
set -- a b
reset_args
echo "outside: $# $*"

# === functions7__t14_option_parser_shift ===
#!/bin/bash
parse() {
  verbose=0; out=""; rest=()
  while [[ $# -gt 0 ]]; do
    case $1 in
      -v|--verbose) verbose=1; shift ;;
      -o) out=$2; shift 2 ;;
      --) shift; rest+=("$@"); break ;;
      -*) echo "unknown: $1"; return 2 ;;
      *) rest+=("$1"); shift ;;
    esac
  done
}
parse -v -o file.txt one -- -two three
echo "verbose=$verbose out=$out rest=${rest[*]}"
parse -x; echo "status=$?"

# === functions7__t15_progress_stdout_capture ===
#!/bin/bash
COUNT=0
count_lines() {
  local line
  while IFS= read -r line; do
    COUNT=$((COUNT + 1))
    echo "seen $COUNT"
  done
  echo "total $COUNT"
}
printf 'a\nb\n' | count_lines
out=$(printf 'x\ny\nz\n' | count_lines)
echo "captured: $out"
echo "global=$COUNT"

# === functions7__t16_stdin_consumer_fn_heredoc ===
#!/bin/bash
read_config() {
  local key val
  while read -r key val; do
    [[ -z $key || $key == \#* ]] && continue
    printf '%s=%s\n' "${key,,}" "$val"
  done
}
read_config <<'CFG'
# comment
NAME Alice
  AGE 30
CFG

# === functions7__t17_fn_word_list_in_case ===
#!/bin/bash
classify() {
  local w
  for w in "$@"; do
    case $w in
      [0-9]*) echo "num:$w" ;;
      -*) echo "flag:$w" ;;
      *) echo "word:$w" ;;
    esac
  done
}
classify 42 -v hello 7x

# === functions7__t18_nested_capture_arith_args ===
#!/bin/bash
inc() { echo $(( $1 + 1 )); }
double() { echo $(( $1 * 2 )); }
v=$(double "$(inc 4)")
echo "v=$v"
echo "w=$(( $(double 3) + $(inc $(double 2)) ))"

# === functions7__t19_return_status_helper_in_loop_cond ===
#!/bin/bash
has_entry() {
  [[ " $LIST " == *" $1 "* ]]
}
LIST="red green blue"
for c in green pink blue; do
  if has_entry "$c"; then echo "$c yes"; else echo "$c no"; fi
done
until has_entry "pink"; do
  LIST+=" pink"
  echo "added"
done
echo "$LIST"

# === functions7__t20_fn_output_mapfile ===
#!/bin/bash
list() {
  local i
  for i in 3 1 2; do
    echo "item-$i"
  done
}
mapfile -t items < <(list)
echo "count=${#items[@]}"
sorted=$(printf '%s\n' "${items[@]}" | sort)
echo "$sorted"

# === functions7__t21_read_default_ifs_here ===
#!/bin/bash
first_and_rest() {
  local first rest
  read -r first rest <<< "$1"
  printf 'first=[%s] rest=[%s]\n' "$first" "$rest"
}
first_and_rest "  one   two  three "
first_and_rest ""
first_and_rest "solo"

# === functions7__t22_fn_name_in_dollar_at ===
#!/bin/bash
join() {
  local sep=$1; shift
  local out="" first=1 x
  for x in "$@"; do
    if (( first )); then out=$x; first=0; else out+="$sep$x"; fi
  done
  printf '%s' "$out"
}
echo "$(join ', ' a 'b c' d)"
echo "$(join - $(join : 1 2 3) end)"

# === functions7__t23_outvar_status_pipeline ===
#!/bin/bash
parse_num() {
  local -n _res=$2
  if [[ $1 =~ ^[0-9]+$ ]]; then
    _res=$(( $1 * 10 ))
    return 0
  fi
  _res=-1
  return 1
}
parse_num 12 a && echo "a=$a"
parse_num x b || echo "b=$b"

# === functions7__t24_fn_in_case_pattern_dispatch ===
#!/bin/bash
suffix() { echo "${1##*.}"; }
handle() {
  case "$(suffix "$1")" in
    tar|gz) echo "archive $1" ;;
    jpg|png) echo "image $1" ;;
    *) echo "plain $1" ;;
  esac
}
for f in a.tar.gz pic.png notes; do handle "$f"; done

# === functions7__t25_helper_pipeline_read_loop ===
#!/bin/bash
emit() { printf '%s\n' "$@"; }
upcase() { tr '[:lower:]' '[:upper:]'; }
count=0
emit alpha beta | upcase | while read -r w; do
  count=$((count + 1))
  echo "$count:$w"
done
echo "count=$count"

# === functions7_min__case_subst_space_min ===
#!/bin/bash
case $(echo a) in
  *) echo y ;;
esac

# === functions7_min__m1 ===
#!/bin/bash
f() { echo x; }
case $(f) in
  x) echo yes ;;
esac

# === functions7_min__m2 ===
#!/bin/bash
case $(echo a) in
  a) echo yes ;;
esac

# === functions7_min__m3 ===
#!/bin/bash
k() {
  case "$1" in
    *.sh) echo script ;;
    *) echo unknown ;;
  esac
}
echo "$(k a)"

# === functions7_min__m4 ===
#!/bin/bash
f() { echo x; }
case $(f "$1") in
  x) echo yes ;;
esac

# === functions7_min__m5 ===
#!/bin/bash
f() { echo x; }
case $(f) in
  x) echo yes ;;
  *) echo no ;;
esac

# === functions7_min__n1 ===
#!/bin/bash
case $(echo a b) in
  *) echo y ;;
esac

# === functions7_min__n3 ===
#!/bin/bash
case $(echo a)x in
  *) echo y ;;
esac

# === functions7_min__n4 ===
#!/bin/bash
case "$(echo a b)" in
  *) echo y ;;
esac

# === functions7_min__n5 ===
#!/bin/bash
x=$(echo a)
case $x in
  *) echo y ;;
esac

# === functions7_min__n6 ===
#!/bin/bash
case $(echo a) in a) echo y ;; esac

# === functions8__u03_bool_predicates_if_not ===
#!/bin/bash
is_even() {
  (( $1 % 2 == 0 ))
}
is_word() {
  case "$1" in
    *[!a-zA-Z]*|'') return 1 ;;
    *) return 0 ;;
  esac
}
has_prefix() {
  [[ $1 == "$2"* ]]
}
for v in 4 7 10; do
  if ! is_even "$v"; then
    echo "$v is odd"
  else
    echo "$v is even"
  fi
done
for w in abc a1 ''; do
  if is_word "$w"; then echo "word:$w"; else echo "nonword:[$w]"; fi
done
if ! has_prefix hello he && has_prefix hello hel; then
  echo "prefix ok"
fi

# === functions8__u04_pure_fn_pipeline ===
#!/bin/bash
trim() {
  local s="$*"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf '%s\n' "$s"
}
upper() { tr 'a-z' 'A-Z'; }
strip_dups() { awk '!seen[$0]++'; }

printf '  apple \n  apple\n banana  \n' | while IFS= read -r l; do trim "$l"; done | strip_dups | upper
echo "---"
trim "   spaced out   " | upper

# === functions8__u05_capture_many_times ===
#!/bin/bash
counter=0
next_id() {
  counter=$((counter + 1))
  echo "id$counter"
}
wrap() { echo "[$1]"; }
line="$(next_id)-$(next_id)-$(wrap "$(next_id)")"
echo "$line"
echo "counter=$counter"
joined="$(wrap "$(wrap x)")$(next_id)"
echo "$joined"
echo "counter=$counter"

# === functions8__u06_global_config_top ===
#!/bin/bash
PREFIX="app"
SEP=":"
LEVEL=2
declare -a TAGS=(alpha beta)

make_key() {
  local name=$1
  echo "${PREFIX}${SEP}${name}${SEP}${LEVEL}"
}
tag_list() {
  local IFS=,
  echo "${TAGS[*]}"
}
show() {
  local k
  k=$(make_key "$1")
  echo "key=$k tags=$(tag_list)"
}
show users
LEVEL=5
show orders

# === functions8__u07_strict_mode_predicates ===
#!/bin/bash
set -euo pipefail

is_ready() {
  [[ -f "$1" ]]
}

check_all() {
  local f
  for f in "$@"; do
    if is_ready "$f"; then
      echo "ready"
    else
      echo "not ready"
    fi
  done
}

tmpf="$(mktemp)"
trap 'rm -f "$tmpf"' EXIT
check_all "$tmpf" /nonexistent/zzz
echo "done"

# === functions8__u08_strict_capture_rc ===
#!/bin/bash
set -euo pipefail

probe() {
  echo "probe:$1"
  return "$2"
}

value="$(probe a 0)"
echo "value=$value"
rc=0
out="$(probe b 3)" || rc=$?
echo "out=$out rc=$rc"
if probe c 1 >/dev/null; then
  echo "unexpected"
else
  echo "c failed as expected"
fi
probe d 0
echo "after d"

# === functions8__u09_err_exit_main ===
#!/bin/bash
err() { printf 'error: %s\n' "$*" >&2; }
die() { err "$@"; exit 3; }

parse() {
  local arg
  for arg in "$@"; do
    case $arg in
      --fail) return 4 ;;
      --die) die "fatal flag seen" ;;
      *) echo "arg=$arg" ;;
    esac
  done
}

main() {
  parse a b
  parse --fail
  echo "unreachable?"
}

main "$@"
echo "exit should not print"

# === functions8__u10_required_param_expansion ===
#!/bin/bash
need_file() {
  local path=${1:?"need a path argument"}
  echo "path=$path"
}
need_file /etc/hostname-ish
need_file ""
echo "after"

# === functions8__u11_defaults_shift_fn ===
#!/bin/bash
connect() {
  local host=${1:-localhost}
  local port=${2:-8080}
  shift 2 2>/dev/null || shift $#
  echo "host=$host port=$port extra=$#:$*"
}
connect
connect example.org
connect example.org 443 x y z
connect a b

# === functions8__u12_arith_return_predicate ===
#!/bin/bash
bigger() {
  return $(( $1 > $2 ? 0 : 1 ))
}
max_of() {
  local best=$1 x
  shift
  for x in "$@"; do
    if bigger "$x" "$best"; then best=$x; fi
  done
  echo "$best"
}
m=$(max_of 3 9 4 7)
echo "max=$m"
if bigger 2 5; then echo "yes"; else echo "no $?"; fi

# === functions8__u13_multi_local_with_subst ===
#!/bin/bash
host_name() { echo "node-7"; }
uptime_label() { echo "up"; }
report() {
  local host="$(host_name)" label="$(uptime_label)" both="$(host_name)/$(uptime_label)"
  echo "$host|$label|$both"
}
report
report

# === functions8__u14_global_array_readonly_cfg ===
#!/bin/bash
readonly -a EXCLUDES=(".git" "tmp" "build")
MAX_DEPTH=3

is_excluded() {
  local item=$1 e
  for e in "${EXCLUDES[@]}"; do
    [[ $item == "$e" ]] && return 0
  done
  return 1
}
walk() {
  local depth=$1 item
  shift
  for item in "$@"; do
    if is_excluded "$item"; then
      echo "skip $item"
    elif (( depth < MAX_DEPTH )); then
      echo "visit $item at $depth"
    fi
  done
}
walk 1 src .git build docs tmp
walk 3 x y

# === functions8__u15_pipefail_fn_middle ===
#!/bin/bash
set -o pipefail
emit() { echo "one"; echo "two"; }
fail_mid() { cat >/dev/null; return 5; }
emit | fail_mid
echo "status=$?"
emit | sed 's/o/0/g' | tr a-z A-Z
echo "status=$?"

# === functions8__u16_usage_heredoc_stderr_exit ===
#!/bin/bash
usage() {
  cat >&2 <<EOT
usage: $(basename "$0") [-v] [-n count] NAME
EOT
  exit 2
}
count=1
verbose=0
parse_opts() {
  local opt
  while getopts ":vn:" opt; do
    case $opt in
      v) verbose=1 ;;
      n) count=$OPTARG ;;
      *) usage ;;
    esac
  done
  shift $((OPTIND - 1))
  echo "verbose=$verbose count=$count rest=$*"
}
parse_opts -v -n 4 bob
parse_opts -n 2 -q
echo "not reached"

# === functions8__u17_cond_on_capture_glob ===
#!/bin/bash
banner() { echo "build-2026-release-candidate"; }
status_word() { echo "pending"; }
if [[ $(banner) == *release* ]]; then echo "release build"; fi
if [ "$(status_word)" = pending ] && [[ -n $(banner) ]]; then echo "waiting"; fi
case "$(status_word)" in
  pen*) echo "glob-case hit" ;;
  *) echo "miss" ;;
esac

# === functions8__u18_recursive_lists_local ===
#!/bin/bash
flatten() {
  local item
  local -a out=()
  for item in "$@"; do
    if [[ $item == \(* ]]; then
      echo "group"
    else
      out+=("$item")
    fi
  done
  printf '%s ' "${out[@]}"
  echo
}
range_list() {
  local n=$1
  if (( n == 0 )); then return 0; fi
  range_list $((n - 1))
  printf '%d\n' "$n"
}
flatten a '(b' c
range_list 3 | paste -sd+ -

# === functions8__u19_nameref_helper ===
#!/bin/bash
set_result() {
  local -n target=$1
  target="value-from-$2"
}
set_result RES alpha
echo "RES=$RES"
caller() {
  local out
  set_result out beta
  echo "out=$out"
}
caller

# === functions8__u20_read_split_fn_output ===
#!/bin/bash
fields() { echo "10 20 30"; }
sum_args() {
  local total=0 x
  for x in "$@"; do total=$((total + x)); done
  echo "$total"
}
read -ra parts <<< "$(fields)"
echo "n=${#parts[@]} first=${parts[0]}"
echo "sum=$(sum_args "${parts[@]}")"
total=$(sum_args ${parts[*]} 5)
echo "total=$total"

# === functions8__u21_lazy_default_fn ===
#!/bin/bash
fallback() { echo "computed"; }
note() { echo "note-called" >&2; }
val=${OVERRIDE:-$(fallback)}
echo "val=$val"
OVERRIDE=given
val=${OVERRIDE:-$(fallback)}
echo "val=$val"

# === functions8__u22_trap_exit_cleanup_fn ===
#!/bin/bash
set -e
WORK=""
cleanup() {
  local rc=$?
  echo "cleanup rc=$rc" 
  [ -n "$WORK" ] && echo "work=$WORK" 
  return 0
}
trap cleanup EXIT
make_work() {
  WORK="scratch-dir"
  echo "making $WORK"
}
run() {
  make_work
  false_cmd() { return 1; }
  false_cmd
  echo "never"
}
run

# === functions8__u23_counter_in_set_e ===
#!/bin/bash
set -euo pipefail
count=0
bump() {
  count=$((count + 1))
  [[ $count -lt 3 ]]
}
while bump; do
  echo "tick $count"
done
echo "final $count"

# === functions8__v01_status_named_fn ===
#!/bin/bash
status() {
  echo "status: $1"
  return "${2:-0}"
}
status ok
status bad 7
rc=$?
echo "rc=$rc"

# === functions8__v02_usage_guard_and_or ===
#!/bin/bash
need_args() {
  [ $# -lt 1 ] && { echo "need args" >&2; return 2; }
  echo "got $# args: $*"
}
need_args || echo "rc=$?"
need_args x y || echo "rc=$?"

# === functions8__v03_set_e_inside_fn_in_if ===
#!/bin/bash
set -e
check_inner() {
  set -e
  false
  echo "inner continued"
  return 0
}
if check_inner; then
  echo "if-branch taken"
fi
check_inner || echo "fallback"
echo "end"

# === functions8__v04_return_inside_for_cmdsub ===
#!/bin/bash
first_even() {
  local n
  for n in $(seq 1 9); do
    if (( n % 2 == 0 )); then
      echo "$n"
      return 0
    fi
  done
  return 1
}
hit=$(first_even)
echo "hit=$hit"
first_even >/dev/null && echo "found"

# === functions8__v05_local_then_default_echo ===
#!/bin/bash
lookup() {
  case $1 in
    red) echo "#f00" ;;
  esac
}
show() {
  local color
  color=$(lookup "$1")
  echo "${color:-none}"
  local other="${color:+set}"
  echo "other=${other:-unset}"
}
show red
show blue

# === functions8__v06_array_nonempty_predicate ===
#!/bin/bash
ITEMS=()
has_items() { [ "${#ITEMS[@]}" -gt 0 ]; }
report() {
  if has_items; then
    echo "have ${#ITEMS[@]}"
  else
    echo "empty"
  fi
}
report
ITEMS+=(one two)
report

# === functions8__v07_bash_source_guard ===
#!/bin/bash
main() {
  local name=${1:-world}
  echo "hello $name"
  helper_done
}
helper_done() { echo "helper done"; }
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  main "$@"
fi

# === functions8__v08_source_lib_in_cwd ===
#!/bin/bash
cat > lib_strings.sh <<'LIB'
shout() { printf '%s!\n' "${1^^}"; }
pad() { printf '[%-6s]\n' "$1"; }
LIB
. ./lib_strings.sh
shout hey
pad ab
rm -f lib_strings.sh

# === functions8__v09_local_array_name_shadows_arg ===
#!/bin/bash
second() {
  set -- x y z
  local 1st=$1
  echo "2nd=$2 n=$#"
  echo "first=$1"
}
second a b

# === functions8__v10_local_A_assoc ===
#!/bin/bash
count_words() {
  local -A seen=()
  local w
  for w in "$@"; do
    seen[$w]=$(( ${seen[$w]:-0} + 1 ))
  done
  for w in "${!seen[@]}"; do
    echo "$w=${seen[$w]}" 
  done | sort
}
count_words a b a c a

# === functions8__v11_arith_leading_zero_cap ===
#!/bin/bash
read_num() { echo "009"; }
next_val() {
  local n
  n=$(read_num)
  echo $(( 10#$n + 1 ))
}
v=$(next_val)
echo "v=$v"

# === functions8__v12_printf_q_args_capture ===
#!/bin/bash
quote_all() {
  printf '%q ' "$@"
}
line=$(quote_all "a b" 'c$d' "e'f")
echo "[$line]"
eval "set -- $line"
echo "count=$#"
echo "2nd=$2"

# === functions8__v13_command_v_dispatch ===
#!/bin/bash
hello() { echo "hello from fn"; }
run_if_exists() {
  if command -v "$1" >/dev/null 2>&1; then
    "$@"
  else
    echo "no $1"
    return 127
  fi
}
run_if_exists hello
run_if_exists nosuchthing_xyz
echo "rc=$?"

# === functions8__v14_fn_redirect_stderr_call ===
#!/bin/bash
noisy() {
  echo "to out"
  echo "to err" >&2
  return 0
}
noisy 2>/dev/null
echo "---"
out=$(noisy 2>&1)
echo "captured=[$out]"
noisy >/dev/null

# === functions8__v15_fn_reads_file_arg_loop ===
#!/bin/bash
printf 'alpha 1\nbeta 2\n' > data.txt
sum_file() {
  local name val total=0
  while read -r name val; do
    echo "row $name"
    total=$((total + val))
  done < "$1"
  echo "total=$total"
}
sum_file data.txt
rm -f data.txt

# === functions8__v16_set_e_local_cmdsub ===
#!/bin/bash
set -e
grab() {
  local x=$(echo ok; false)
  echo "x=$x"
}
grab
echo "after grab"

# === functions8__v17_fn_negated_pipeline ===
#!/bin/bash
gen() { printf '%s\n' a b c; }
has_b() { grep -q b; }
if ! gen | has_b; then echo "no b"; else echo "has b"; fi
! gen | has_b && echo "bang-ok"

# === functions8__v18_function_keyword_brace_newline ===
#!/bin/bash
function greet_user
{
  local who="$1"
  echo "hi $who"
}
function   farewell () {
  echo "bye $1"
}
greet_user kim
farewell kim

# === functions8__v19_stdin_loop_in_fn_file_arg ===
#!/bin/bash
read_config() {
  local key value
  while IFS='=' read -r key value; do
    case $key in
      ''|\#*) continue ;;
    esac
    printf '%s -> %s\n' "$key" "$value"
  done < "$1"
}
cat > cfg.ini <<'CFG'
# comment
host=example
port=8080

CFG
read_config cfg.ini
rm -f cfg.ini

# === functions8__v20_collect_failures_then_exit ===
#!/bin/bash
step_a() { echo "a"; }
step_b() { echo "b" >&2; return 1; }
step_c() { echo "c"; return 1; }
failures=()
for step in step_a step_b step_c; do
  "$step" || failures+=("$step")
done
echo "failed: ${failures[*]:-none}"
(( ${#failures[@]} == 0 ))
echo "exit follows"

# === functions8__v21_forward_double_dash ===
#!/bin/bash
run_tool() {
  shift
  printf 'arg:[%s]\n' "$@"
}
wrapper() {
  run_tool "$@" -- --literal
}
wrapper -x "a b" c

# === functions8__v22_set_e_pipefail_status_fn ===
#!/bin/bash
set -euo pipefail
producer() { printf 'x\ny\n'; return 3; }
consume() { wc -l; }
n=$(producer | consume)
echo "n=$n"
echo "unreachable"

# === functions8_min__m01_setpos_min ===
#!/bin/bash
f() { set -- x y; echo "$1"; }
f a

# === functions8_min__m01b_setpos_local_min ===
#!/bin/bash
f() { set -- x y; local z=$1; echo "$z"; }
f a

# === functions8_min__m02_arith_nameof_min ===
#!/bin/bash
g() { echo "009"; }
f() { local n; n=$(g); echo $(( 10#$n + 1 )); }
f

# === functions8_min__m02b_arith_plain_min ===
#!/bin/bash
f() { local n=5; echo $(( n + 1 )); }
f

# === functions8_min__m02c_arith_dollar_min ===
#!/bin/bash
f() { local n=5; echo $(( $n + 1 )); }
f

# === functions8_min__m03_local_masks_set_e_min ===
#!/bin/bash
set -e
f() { local x=$(false); echo "x=[$x]"; }
f
echo after

# === functions8_min__m03b_plain_assign_set_e_min ===
#!/bin/bash
set -e
f() { x=$(false); echo "x=[$x]"; }
f
echo after

# === functions8_min__m03c_local_masks_no_fn_min ===
#!/bin/bash
set -e
local_top() { local x; x=$(false); echo "x=[$x]"; }
local_top
echo after

# === functions8_min__m04_capture_arith_echo_min ===
#!/bin/bash
f() { echo $(( 1 + 1 )); }
v=$(f)
echo "v=$v"

# === functions8_min__m04b_capture_arith_echo_dq_min ===
#!/bin/bash
f() { echo "$(( 1 + 1 ))"; }
v=$(f)
echo "v=$v"

# === functions8_min__m04c_capture_arith_var_min ===
#!/bin/bash
f() { local n=1; echo $(( n + 1 )); }
v=$(f)
echo "v=$v"

# === functions8_min__m04d_capture_echo_arith_later_min ===
#!/bin/bash
f() { local n=1; echo $(( n + 1 )); echo done; }
v=$(f)
echo "v=$v"

# === functions8_min__m05_setpos_then_dollar_min ===
#!/bin/bash
f() { set -- x; echo "$1"; }
f

# === functions8_min__m05b_setpos_top_min ===
#!/bin/bash
set -- x
echo "$1"

# === functions8_min__m07_capture_nameof_min ===
#!/bin/bash
g() { echo "009"; }
f() { local n; n=$(g); echo $(( 10#$n + 1 )); }
v=$(f)
echo "v=$v"

# === functions8_min__m07b_capture_nameof_plain_min ===
#!/bin/bash
f() { local n=9; echo $(( 10#$n + 1 )); }
v=$(f)
echo "v=$v"

# === functions8_min__m07c_capture_nameof_local_min ===
#!/bin/bash
f() { local n=9; echo $(( $n + 1 )); }
v=$(f)
echo "v=$v"

# === functions8_min__m07d_capture_nameof_nonlocal_min ===
#!/bin/bash
g() { echo "009"; }
f() { n=$(g); echo $(( 10#$n + 1 )); }
v=$(f)
echo "v=$v"

# === functions8_min__m08_base_literal_min ===
#!/bin/bash
f() { echo $(( 10#1 + 1 )); }
v=$(f)
echo "v=$v"

# === functions8_min__m08b_base_var_min ===
#!/bin/bash
f() { n=9; echo $(( 10#$n )); }
v=$(f)
echo "v=$v"

# === functions8_min__m08c_base_only_min ===
#!/bin/bash
f() { echo $(( 10#9 )); }
v=$(f)
echo "v=$v"

# === functions8_min__m08d_base_global_min ===
#!/bin/bash
n=9
f() { echo $(( 10#$n )); }
v=$(f)
echo "v=$v"

# === functions8_min__m08e_base_var_nocapture_min ===
#!/bin/bash
f() { n=9; echo $(( 10#$n )); }
f

# === functions9__w01_subshell_body ===
#!/bin/bash
inc() ( x=$1; echo $((x+1)) )
y=$(inc 4)
echo "y=$y"
x=10
inc 1
echo "x=$x"

# === functions9__w02_unset_f ===
#!/bin/bash
greet() { echo "hello $1"; }
greet one
unset -f greet
if greet two 2>/dev/null; then echo "still there"; else echo "gone"; fi
greet() { echo "redefined $1"; }
greet three

# === functions9__w03_trap_return ===
#!/bin/bash
work() {
    trap 'echo "leaving work"' RETURN
    echo "inside work $1"
    return 3
}
work a
echo "rc=$?"

# === functions9__w04_last_arg_forms ===
#!/bin/bash
show() {
    echo "last=${!#}"
    echo "tail1=${@: -1}"
    echo "second=${@:2:1}"
    echo "count=${#}"
}
show alpha beta gamma

# === functions9__w05_shift_too_far ===
#!/bin/bash
f() {
    shift 3
    echo "rest=$# first=$1"
}
f a b
echo "rc=$?"
f a b c d
echo "rc=$?"

# === functions9__w06_break_n_in_fn ===
#!/bin/bash
find_pair() {
    local i j
    for i in 1 2 3 4; do
        for j in 1 2 3 4; do
            if (( i * j == $1 )); then
                echo "found $i x $j"
                break 2
            fi
            if (( j > i )); then continue 2; fi
        done
    done
    echo "end"
}
find_pair 6
find_pair 12

# === functions9__w07_return_large_values ===
#!/bin/bash
big() { return 300; }
neg() { return -1; }
big; echo "big=$?"
neg; echo "neg=$?"

# === functions9__w08_command_prefix_wrapper ===
#!/bin/bash
D=$(mktemp -d)
cd "$D"
touch b.txt a.txt c.log
ls() { command ls -1 "$@"; }
ls
echo "---"
ls *.txt

# === functions9__w09_read_into_local_array ===
#!/bin/bash
split_csv() {
    local -a parts
    IFS=, read -ra parts <<< "$1"
    echo "n=${#parts[@]} second=${parts[1]}"
}
split_csv "x,y,z"
split_csv "one"

# === functions9__w10_exec_fd_in_fn ===
#!/bin/bash
exec 3>&1
log() { echo "[log] $*" >&3; }
report() { log "start"; echo "plain $1"; log "end"; }
report 42 | cat
exec 3>&-

# === functions9__w11_array_slice_args ===
#!/bin/bash
sum() {
    local t=0 n
    for n in "$@"; do (( t += n )); done
    echo "$t"
}
arr=(1 2 3 4 5)
sum "${arr[@]:1:3}"
sum "${arr[@]: -2}"

# === functions9__w12_ternary_idiom ===
#!/bin/bash
pick() { [[ $1 ]] && echo "$2" || echo "$3"; }
x=$(pick "" yes no)
y=$(pick "set" yes no)
echo "$x $y"

# === functions9__w13_declare_F ===
#!/bin/bash
helper() { echo h; }
declare -F helper
declare -F nope || echo "no such"

# === functions9__w14_redefine_fn ===
#!/bin/bash
step() { echo "version one"; }
step
step() { echo "version two $1"; }
step 2

# === functions9__w15_default_array_param ===
#!/bin/bash
f() {
    local -a items=("${@:-none}")
    printf '%s\n' "${items[@]}"
    echo "n=${#items[@]}"
}
f
f a "b c"

# === functions9__w16_palindrome_recursion ===
#!/bin/bash
is_pal() {
    local s=$1
    if (( ${#s} < 2 )); then return 0; fi
    if [ "${s:0:1}" != "${s: -1}" ]; then return 1; fi
    is_pal "${s:1:${#s}-2}"
}
for w in racecar hello abba x ""; do
    if is_pal "$w"; then echo "$w: yes"; else echo "$w: no"; fi
done

# === functions9__w17_gcd_local_loop ===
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
echo "$(gcd 48 18) $(gcd 17 5) $(gcd 0 9)"

# === functions9__w18_or_chain_status ===
#!/bin/bash
try_a() { echo "a"; return 1; }
try_b() { echo "b"; return 0; }
try_c() { echo "c"; return 5; }
try_a || try_b || try_c
echo "status=$?"
try_a || try_c || try_b
echo "status=$?"

# === functions9__w19_fn_def_with_redirect ===
#!/bin/bash
noisy() { echo "out"; echo "err" >&2; } 2>/dev/null
noisy
echo "rc=$?"

# === functions9__w20_bg_subshell_wait ===
#!/bin/bash
worker() { echo "worker $1 done"; }
( worker 1 > o1.txt ) &
( worker 2 > o2.txt ) &
wait
cat o1.txt o2.txt
echo "all done"

# === functions9__w21_set_u_in_fn ===
#!/bin/bash
set -u
show() { echo "val=$1"; echo "opt=$opt"; }
show x
echo "after"

# === functions9__w22_hyphen_fn_name ===
#!/bin/bash
log-msg() { echo "LOG: $*"; }
log-msg hello world

# === functions9__w23_ns_fn_name ===
#!/bin/bash
util::join() {
    local IFS=$1; shift
    echo "$*"
}
util::join - a b c

# === functions9__w24_empty_string_args ===
#!/bin/bash
count() { echo "argc=$# [$1][$2]"; }
count "" ""
count
count "" x

# === functions9__w25_fn_pipe_status_wrap ===
#!/bin/bash
gen() { echo "x"; return 4; }
wrap() { gen | tr x y; return "${PIPESTATUS[0]}"; }
wrap
echo "rc=$?"

# === functions9_min2__m23f_plain_name_dash_min ===
join() {
    local IFS=$1; shift
    echo "$*"
}
join - a b c

# === functions9_min2__m23g_colon_name_noargs_min ===
util::join() {
    local IFS=-
    echo "$*"
}
util::join a b c

# === functions9_min2__m23h_colon_name_shift_min ===
util::join() {
    shift
    echo "$*"
}
util::join a b c

# === functions9_min2__m23i_colon_dash_arg_min ===
util::join() { echo "$1"; }
util::join -

# === functions9_min2__m23j_colon_name_ifs_min ===
util::join() { local IFS=$1; echo "$*"; }
util::join - a b c

# === functions9_min3__m07d_exit_neg_top_min ===
echo start
exit -1

# === functions9_min3__m07e_return_neg_plain_min ===
f() { return -2; }
f
echo "rc=$?"

# === functions9_min3__m19c_fn_stdout_redirect_empty_min ===
f() { echo "lost"; } >/dev/null
f

# === functions9_min3__m23k_colon_multiline_min ===
util::hi() {
    echo hi
}
util::hi

# === functions9_min3__m23l_colon_multiline_under_min ===
util_hi() {
    echo hi
}
util_hi

# === functions9_min__m01_subshell_min ===
f() ( echo hi )
f

# === functions9_min__m01b_subshell_brace_min ===
f() ( x=1; echo $x )
f

# === functions9_min__m07c_exit_neg_min ===
neg() { return -1; }
neg
echo "neg=$?"

# === functions9_min__m19a_fn_redirect_min ===
noisy() { echo "err" >&2; } 2>/dev/null
noisy
echo done

# === functions9_min__m19b_fn_redirect_out_min ===
noisy() { echo "out"; } >/dev/null
noisy
echo done

# === functions9_min__m23a_colon_name_min ===
util::join() { echo "$*"; }
util::join a b

# === functions9_min__m23c_local_ifs_shift_min ===
join() {
    local IFS=-
    echo "$*"
}
join a b c

# === functions9_min__m23d_ifs_arg_min ===
join() {
    local IFS=$1
    echo "$*"
}
join - a b c

# === functions__f01_basic_paren ===
#!/bin/bash
greet() {
  echo "Hello, $1!"
}
greet World
greet Amber

# === functions__f02_function_keyword ===
#!/bin/bash
function add {
  echo $(( $1 + $2 ))
}
add 3 4
add 10 -2

# === functions__f03_positional_many ===
#!/bin/bash
show() {
  echo "count=$#"
  echo "1=$1 2=$2 3=$3"
  echo "all=$*"
}
show a b c
show x
show

# === functions__f04_dollar_at_loop ===
#!/bin/bash
list_items() {
  for item in "$@"; do
    echo "item: $item"
  done
}
list_items apple banana "cherry pie"

# === functions__f05_shift ===
#!/bin/bash
consume() {
  while [ $# -gt 0 ]; do
    echo "arg: $1"
    shift
  done
  echo "left: $#"
}
consume one two three

# === functions__f06_default_values ===
#!/bin/bash
hello() {
  local name=${1:-stranger}
  local punct=${2:-!}
  echo "hi $name$punct"
}
hello
hello Bob
hello Eve ?

# === functions__f07_local_vars ===
#!/bin/bash
x=outer
f() {
  local x=inner
  echo "in f: $x"
}
f
echo "after f: $x"

# === functions__f08_global_modified ===
#!/bin/bash
counter=0
bump() {
  counter=$((counter + 1))
}
bump
bump
bump
echo "counter=$counter"

# === functions__f09_return_codes ===
#!/bin/bash
is_even() {
  if (( $1 % 2 == 0 )); then
    return 0
  fi
  return 1
}
if is_even 4; then echo "4 even"; fi
if ! is_even 5; then echo "5 odd"; fi
is_even 8 && echo "8 ok"
is_even 7 || echo "7 not even"

# === functions__f10_capture_output ===
#!/bin/bash
make_name() {
  echo "user_$1"
}
name=$(make_name 42)
echo "got: $name"
echo "inline: $(make_name 7)"

# === functions__f11_multiline_output ===
#!/bin/bash
report() {
  echo "line one"
  echo "line two"
  printf '%s\n' "line three"
}
report
out=$(report)
echo "captured lines: $(echo "$out" | wc -l)"

# === functions__f12_recursive_factorial ===
#!/bin/bash
fact() {
  if [ "$1" -le 1 ]; then
    echo 1
    return
  fi
  local prev
  prev=$(fact $(( $1 - 1 )))
  echo $(( $1 * prev ))
}
echo "5! = $(fact 5)"
echo "6! = $(fact 6)"

# === functions__f13_recursive_fib ===
#!/bin/bash
fib() {
  local n=$1
  if (( n < 2 )); then
    echo "$n"
    return 0
  fi
  echo $(( $(fib $((n-1))) + $(fib $((n-2))) ))
}
for i in 0 1 2 3 7 10; do
  echo "fib($i)=$(fib $i)"
done

# === functions__f14_countdown ===
#!/bin/bash
countdown() {
  echo "$1"
  if [ "$1" -gt 0 ]; then
    countdown $(( $1 - 1 ))
  fi
}
countdown 4

# === functions__f15_call_other_fn ===
#!/bin/bash
double() { echo $(( $1 * 2 )); }
quad() { echo $(( $(double $1) * 2 )); }
echo "quad 3 = $(quad 3)"
double 21

# === functions__f16_forward_reference ===
#!/bin/bash
main() {
  helper "from main"
  echo "main done"
}
helper() {
  echo "helper got: $1"
}
main

# === functions__f17_pipeline_fn ===
#!/bin/bash
upper() {
  tr 'a-z' 'A-Z'
}
emit() {
  echo "first"
  echo "second"
}
emit | upper
printf 'abc\n' | upper

# === functions__f18_var_same_name ===
#!/bin/bash
value=5
value() {
  echo "function value called with $1"
}
value 9
echo "variable value=$value"

# === functions__f19_keyword_names ===
#!/bin/bash
len() {
  echo "len of $1 is ${#1}"
}
status() {
  echo "status: $1"
}
echo_it() {
  echo "$*"
}
len hello
status ok
echo_it a b c

# === functions__f20_ls_pwd_names ===
#!/bin/bash
ls() {
  echo "fake ls: $*"
}
pwd() {
  echo "/fake/path"
}
ls -la /tmp
pwd

# === functions__f21_dollar_star_and_hash_mixed ===
#!/bin/bash
info() {
  echo "n=$# first=$1 last=${!#}"
  echo "joined=$*"
}
info "a b" c "d e f"

# === functions__f22_return_value_in_var_and_exit ===
#!/bin/bash
check() {
  [ -n "$1" ] || return 3
  echo "ok $1"
}
check "x"
check ""
echo "status=$?"

# === functions__f23_function_in_condition_capture ===
#!/bin/bash
get_mode() {
  if [ "$1" = "fast" ]; then echo "F"; return 0; fi
  echo "S"
  return 2
}
mode=`get_mode slow`
rc=$?
echo "mode=$mode rc=$rc"
while read -r l; do echo "read $l"; done <<< "$(get_mode fast)"

# === functions__f24_global_array_fn ===
#!/bin/bash
items=()
add_item() {
  items+=("$1")
}
add_item one
add_item "two words"
for it in "${items[@]}"; do echo "[$it]"; done
echo "count ${#items[@]}"

# === functions_min__m18a_var_fn_same ===
v=5
v() {
  echo hi
}
v
echo "$v"

# === functions_min__m18e_control_diff_names ===
v=5
w() {
  echo hi
}
echo "$v"

# === functions_min__m22a_return_plain ===
f() { return 3; }
f
echo "status=$?"

# === functions_min__m22b_return_multiline ===
f() {
  return 3
}
f
echo "status=$?"

# === functions_min__m22d_return_zero ===
f() {
  return 0
}
f
echo "status=$?"

# === functions_min__m22e_or_return ===
f() {
  false || return 3
}
f
echo "status=$?"

# === functions_min__m22f_return_after_echo ===
f() {
  echo hi
  return 4
}
f
echo "status=$?"

# === functions_min__s1_builtin_status ===
false
echo "status=$?"

# === functions_min__s2_fn_in_if ===
f() {
  return 3
}
if f; then echo yes; else echo "no $?"; fi

# === functions_min__s3_fn_or ===
f() {
  return 3
}
f || echo "failed $?"

# === functions_min__s4_fn_rc_var ===
f() {
  return 3
}
f
rc=$?
echo "rc=$rc"

