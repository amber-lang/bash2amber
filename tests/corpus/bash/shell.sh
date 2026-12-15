#!/usr/bin/env bash
# bash2amber test corpus: every "# === name ===" section below is a separate Bash
# script, converted on its own and compared with the same section in
# ../amber/shell.ab. The scripts were verified in a throwaway container to behave
# exactly like their converted Amber. Some of them touch the filesystem, so this
# file must never be run; the tests only compare the converter output.
exit 1

# === 01_bslash ===
v=x
echo '\'
echo '\'"$v"'\'

# === 02_heredoc_q ===
name=bob
cat <<EOF
say \"hi\" $name \$HOME
EOF

# === 03_echo_opt ===
v=-e
echo "$v"
w="-n"
echo "$w" x

# === 04_case_fn ===
kind() {
  case "$1" in
    *.txt) echo text ;;
    [0-9]*) echo num ;;
    *) echo other ;;
  esac
}
r=$(kind a.txt)
echo "got $r"
echo "got $(kind 5x)"

# === 05_trap ===
cleanup() { echo "cleanup"; }
trap cleanup EXIT
echo main

# === 06_while_not ===
n=0
while ! [ -f done.flag ]; do
  n=$((n+1))
  if [ $n -ge 3 ]; then touch done.flag; fi
done
echo $n

# === 07_local_dyn ===
inner() { echo "x=$x"; }
outer() { local x=5; inner; }
x=1
outer
echo "x=$x"

# === 08_nested_fn ===
if true; then
  greet() { echo "hi $1"; }
fi
greet bob
setup() {
  helper() { echo helper; }
}
setup
helper

# === 09_arr_star ===
r=2
arr[r * 4]=x
arr[1]=y
echo "${arr[8]} ${arr[1]} ${#arr[@]}"

# === 10_semicolon ===
mkdir d; touch d/a d/b
find d -type f -exec echo found {} \; | sort
echo a\;b

# === 11_procsub ===
while read -r l; do
  echo "line $l"
done < <(printf 'a\nb\n')

# === 12_extglob ===
shopt -s extglob
touch a.c b.h c.o
for f in *.@(c|h); do echo $f; done

# === 13_comment ===
echo hi # it's
echo a\ b $'x\'y'

# === a1_readonly ===
readonly OK=0 E_BAD=10
readonly MAX=3
f() { if [ "$1" -gt $MAX ]; then return $E_BAD; fi; return $OK; }
f 5; echo "s=$?"
f 1; echo "s=$?"
echo "$MAX $E_BAD"

# === a2_return_in_or ===
check() { [ "$1" = ok ]; }
run() {
  check "$1" || { echo "bad: $1"; return 4; }
  echo "good: $1"
}
run ok; echo "s=$?"
run no; echo "s=$?"

# === a3_return_var ===
CODE=7
f() { return $CODE; }
f; echo "s=$?"

# === b1 ===
case apple in
  apple) echo "A"; ;&
  banana) echo "B";;
esac
r=$( (echo hi) ); echo "r=$r"

# === c01_pipestatus ===
false | cat
echo "ps=${PIPESTATUS[0]}"
f() { return 4; }
f | cat
echo "ps=${PIPESTATUS[*]}"

# === c02_sparse ===
a=(p q r)
unset 'a[1]'
a+=(t)
echo "${!a[*]} ${a[*]}"
b=(p q r); b[7]=x; b+=(t)
echo "${!b[*]}"

# === c03_type ===
f() { :; }
type -t f
command -v f

# === c04_printf_arr ===
arr=()
printf -v arr[0] "%s" zero
printf -v 'arr[1]' "%s" one
echo "${arr[0]} ${arr[1]}"

# === c05_tilde ===
echo a=~/bin
echo x:~/y

# === c06_status_compound ===
if true; then echo h; fi
echo "s=$?"
if false; then echo h; fi
echo "s=$?"
while false; do :; done; echo "s=$?"
false && echo h; echo "s=$?"
x=1
if [ $x -eq 1 ]; then grep -q zz /dev/null; fi
echo "s=$?"

# === c07_subshell_sub ===
r=$( (echo hi) ); echo "r=$r"

# === c08_line ===
line="42 apples"
count=${line%% *}
echo "count=$count" ${line#* }

# === c10_fn_by_name ===
f() { echo hi; }
g() { "$@"; }
g f
h() { local fn=f; "$fn"; }
h

# === c11_trap_var ===
work=abc
trap 'echo "bye $work"' EXIT
echo main

# === c12_case_fall ===
for x in apple banana; do
case $x in
  apple) echo "A"; ;&
  banana) echo "B";;
esac
done

# === commands__c01_grep_sort_uniq ===
#!/bin/bash
d=$(mktemp -d)
printf 'apple\nbanana\napple\ncherry\nbanana\napple\n' > "$d/fruits.txt"
grep -v cherry "$d/fruits.txt" | sort | uniq -c | sed 's/^ *//'
rm -rf "$d"

# === commands__c02_wc_cut_tr ===
#!/bin/bash
line="alpha:beta:gamma:delta"
echo "$line" | cut -d: -f2 | tr a-z A-Z
echo "$line" | tr ':' '\n' | wc -l | tr -d ' '
echo "$line" | cut -d: -f1,3

# === commands__c03_awk_head_pipeline ===
#!/bin/bash
data=$(printf '%s\n' 5 3 9 1 7 2)
echo "$data" | sort -n | head -n 3 | awk '{ sum += $1 } END { print "sum=" sum }'

# === commands__c04_redirect_append ===
#!/bin/bash
d=$(mktemp -d)
cd "$d" || exit 1
echo first > out.txt
echo second >> out.txt
echo third >>out.txt
cat out.txt
wc -l < out.txt
cd /
rm -rf "$d"

# === commands__c05_stderr_redirect ===
#!/bin/bash
ls /definitely/not/here 2>/dev/null
echo "status=$?"
ls /definitely/not/here 2> err.log || true
cat err.log > /dev/null
echo "logged=$(wc -c < err.log | tr -d ' ')"
rm -f err.log

# === commands__c06_both_streams ===
#!/bin/bash
f=$(mktemp)
{ echo out-line; echo err-line >&2; } > "$f" 2>&1
cat "$f"
ls /nope_nope > "$f" 2>&1
echo "rc=$?"
grep -c nope "$f"
rm -f "$f"

# === commands__c07_amp_redirect ===
#!/bin/bash
ls /nope_zzz &>/dev/null
echo "rc=$?"
echo visible &> /dev/null
echo "after"

# === commands__c08_devnull_input ===
#!/bin/bash
d=$(mktemp -d)
printf 'b\na\nc\n' > "$d/in.txt"
sort < "$d/in.txt" > "$d/sorted.txt"
cat "$d/sorted.txt"
read -r first < "$d/in.txt"
echo "first=$first"
rm -rf "$d"

# === commands__c09_heredoc_unquoted ===
#!/bin/bash
name="World"
count=3
cat <<EOT
Hello, $name!
Count: $count
Literal: \$name
EOT

# === commands__c10_heredoc_quoted_tabs ===
#!/bin/bash
name="World"
cat <<'EOF_RAW'
Raw $name and $(echo no)
EOF_RAW
cat <<-EOT
	indented $name
	second line
	EOT

# === commands__c11_heredoc_pipe ===
#!/bin/bash
cat <<EOF | tr a-z A-Z | sort
banana
apple
cherry
EOF

# === commands__c12_cmdsubst_heredoc ===
#!/bin/bash
text=$(cat <<EOF
line one
line two
EOF
)
echo "got: $text"
echo "lines: $(echo "$text" | wc -l | tr -d ' ')"

# === commands__c13_herestring ===
#!/bin/bash
read -r a b <<< "hello world"
echo "$b $a"
tr 'o' '0' <<< "foo boo"

# === commands__c14_subshell_redirect ===
#!/bin/bash
d=$(mktemp -d)
(
  cd "$d"
  echo "in subshell: $(pwd | sed 's|.*/||' | wc -c)"
  echo hello > greet.txt
)
echo "outer pwd is not changed: $([ "$PWD" = "$d" ] && echo same || echo different)"
cat "$d/greet.txt"
rm -rf "$d"

# === commands__c15_group_redirect ===
#!/bin/bash
d=$(mktemp -d)
{
  echo alpha
  echo beta
  echo gamma
} > "$d/group.txt"
{ read -r x; read -r y; } < "$d/group.txt"
echo "x=$x y=$y"
{ echo to-stderr; } 1>&2 2>/dev/null
echo done
rm -rf "$d"

# === commands__c16_nested_cmdsubst ===
#!/bin/bash
d=$(mktemp -d)
touch "$d/a.txt" "$d/b.log"
echo "count: $(ls "$d" | grep "$(echo txt)" | wc -l | tr -d ' ')"
echo "outer: $(echo "inner: $(echo deep)")"
rm -rf "$d"

# === commands__c17_backticks ===
#!/bin/bash
today_user=`echo root-like`
echo "user=$today_user"
n=`printf '%s' abc | wc -c | tr -d ' '`
echo "n=$n"

# === commands__c18_set_e ===
#!/bin/bash
set -e
d=$(mktemp -d)
cd "$d"
echo one > f.txt
cp f.txt g.txt
mv g.txt h.txt
ls h.txt
rm h.txt f.txt
cd /
rmdir "$d"
echo "end"
false
echo "never printed"

# === commands__c19_pipefail ===
#!/bin/bash
set -o pipefail
echo "x" | grep -q nomatch | cat
echo "rc=$?"
set +o pipefail
echo "x" | grep -q nomatch | cat
echo "rc2=$?"

# === commands__c20_set_u ===
#!/bin/bash
set -u
greeting="hi"
echo "$greeting"
echo "${missing:-default}"
echo "$undefined_var"
echo "not reached"

# === commands__c21_exit_from_fn ===
#!/bin/bash
check() {
  if [ "$1" -gt 5 ]; then
    echo "too big: $1" >&2
    exit 3
  fi
  echo "ok: $1"
}
check 2
check 9
echo "not reached"

# === commands__c22_background_wait ===
#!/bin/bash
d=$(mktemp -d)
(sleep 0; echo job1 > "$d/1.txt") &
(sleep 0; echo job2 > "$d/2.txt") &
wait
cat "$d/1.txt" "$d/2.txt"
rm -rf "$d"
echo "all done"

# === commands__c23_dollar_question ===
#!/bin/bash
true
echo "a=$?"
false
echo "b=$?"
grep -q zzz /dev/null
echo "c=$?"
(exit 7)
echo "d=$?"

# === commands__c24_printf_formats ===
#!/bin/bash
printf '%s|%5s|%-5s|\n' abc ab ab
printf '%d items at %.2f each\n' 3 1.5
printf '%x %o %c\n' 255 8 65
printf '%s\n' one two
printf -v msg 'val=%03d' 7
echo "$msg"

# === commands__c25_command_v_type ===
#!/bin/bash
if command -v ls >/dev/null; then echo "ls found"; fi
if ! command -v definitely_not_a_cmd_xyz >/dev/null 2>&1; then echo "missing ok"; fi
type -t cd
type -t ls

# === commands__c26_tempdir_fileops ===
#!/bin/bash
work=$(mktemp -d)
cd "$work" || exit 1
mkdir -p a/b/c
touch a/b/c/file1.txt a/file2.txt
cp a/file2.txt a/copy.txt
mv a/copy.txt a/moved.txt
ls a
ls a/b/c
rm -rf a
[ -e a ] && echo "still there" || echo "removed"
cd /
rm -rf "$work"

# === commands_min__m06_rmdir_var_noset ===
#!/bin/bash
d=/tmp
rmdir "$d"
echo "rc=$?"

# === commands_min__m07_rmdir_mktemp ===
#!/bin/bash
d=$(mktemp -d)
rmdir "$d"
echo "rc=$?"
ls -d "$d" 2>/dev/null || echo gone

# === commands_min__m09_var_in_cmd_args ===
#!/bin/bash
d=$(mktemp -d)
mkdir "$d/sub"
touch "$d/sub/f"
ls "$d/sub"
rm -rf "$d"
echo done

# === commands_min__m10_rmdir_mktemp_sep ===
#!/bin/bash
d=$(mktemp -d)
rmdir "$d"; echo "rc=$?"
rm -rf "$d"

# === commands_min__m11_rmdir_mktemp_nodir ===
#!/bin/bash
d=$(mktemp -d)
rmdir "$d"
echo "rc=$?"
rm -rf "$d"

# === commands_min__m12_literal_var_mkdir ===
#!/bin/bash
d=/tmp/zz_r1_lit
mkdir "$d"
ls -d "$d"
rmdir "$d"; echo "rc=$?"

# === commands_min__m13_literal_var_mkdir_only ===
#!/bin/bash
d=/tmp/zz_r1_lit2
mkdir "$d"
echo "rc=$?"
rm -rf "$d"

# === shell10__t01_dollar_lt_cmdsubst_file ===
#!/bin/bash
d=$(mktemp -d)
printf 'hello\nworld\n' > "$d/g.txt"
content=$(< "$d/g.txt")
echo "[$content]"
echo "${content//$'\n'/,}"

# === shell10__t02_tac_sed_hold ===
#!/bin/bash
printf '1\n2\n3\n' | sed '1!G;h;$!d'
printf 'a\nb\nc\n' | sed '$d'
printf 'x y z\n' | cut -d' ' -f2-

# === shell10__t03_read_braced_group_file ===
#!/bin/bash
d=$(mktemp -d)
printf 'name=bob\nage=7\n' > "$d/cfg"
{ read -r k1; read -r k2; } < "$d/cfg"
echo "$k1 / $k2"

# === shell10__t04_ifs_newline_glob_star ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
touch 'a*b' ab
IFS=$'\n'
files=$(printf '%s\n' 'x y' 'z')
set -f
for f in $files; do echo "<$f>"; done
set +f
unset IFS
echo "${files//$'\n'/|}"

# === shell10__t05_nullglob_loop ===
#!/bin/bash
shopt -s nullglob
d=$(mktemp -d); cd "$d" || exit 1
for f in *.md; do echo "md $f"; done
arr=(*.md)
echo "n=${#arr[@]}"
touch z.md y.md
arr=(*.md)
echo "n=${#arr[@]} first=${arr[0]}"

# === shell10__t06_star_vs_at_ifs ===
#!/bin/bash
show() { local IFS=-; echo "star: $*"; echo "at: $*" ; }
show a b c
set -- "x y" z
IFS=:
echo "$*"
echo "$@"

# === shell10__t07_trap_exit_output_status ===
#!/bin/bash
cleanup() { echo "cleanup rc=$?"; }
trap cleanup EXIT
work() { echo "working"; return 3; }
work
echo "after work"
exit 5

# === shell10__t08_last_arg_bang ===
#!/bin/bash
f() { echo "last=${!#} count=$#"; }
f one two "three four"
args=(a b c)
echo "${args[${#args[@]}-1]}"

# === shell10__t09_read_n1_stdin_here ===
#!/bin/bash
read -r -n 3 first <<< "abcdef"
echo "first=$first"
read -r -n 2 second <<< "xy"
echo "second=$second"

# === shell10__t10_nl_cat_n_expand ===
#!/bin/bash
d=$(mktemp -d)
printf 'a\tb\nccc\td\n' > "$d/t"
nl -ba "$d/t" | sed 's/^ *//'
cat -n "$d/t" | head -1 | tr -s ' '
printf 'x\ty\n' | expand -t 4 | od -An -c | tr -s ' '

# === shell10__t11_mktemp_template_suffix ===
#!/bin/bash
f=$(mktemp "${TMPDIR:-/tmp}/demo.XXXXXX.txt")
case "$f" in
  *.txt) echo "suffix ok" ;;
  *) echo "bad" ;;
esac
rm -f "$f"
[ -e "$f" ] && echo "still" || echo "gone"

# === shell10__t12_while_pipeline_return ===
#!/bin/bash
total=0
seq 1 4 | while read -r n; do
  [ "$n" -eq 3 ] && break
  total=$((total + n))
done
echo "total=$total"
printf 'b\na\n' | sort | { read -r first; echo "first=$first"; }

# === shell10__t13_heredoc_in_if_else ===
#!/bin/bash
mode=${1:-verbose}
if [ "$mode" = verbose ]; then
  cat <<MSG
Mode: $mode
Args: $#
MSG
else
  cat <<'MSG'
Mode: $mode (literal $#)
MSG
fi

# === shell10__t14_printf_b_percent_escapes ===
#!/bin/bash
printf '%b|%s\n' 'tab\there' 'raw\there'
printf '100%%\n'
printf -- '-%s-\n' flag
printf '%5.1f%%\n' 42.25

# === shell10__t15_echo_dash_dash_and_options ===
#!/bin/bash
msg="-n is literal here"
echo -- "$msg"
echo "no newline" && echo "next"
echo -e "a\tb" | od -An -c | tr -s ' '

# === shell10__t16_pipefail_while_exit ===
#!/bin/bash
set -o pipefail
out=$(printf 'ok\n' | grep ok | wc -l)
echo "matched=$out"
if printf 'x\n' | grep -q nomatch; then echo yes; else echo "no match rc=$?"; fi
printf 'a\n' | grep a | sort >/dev/null && echo "pipe ok"

# === shell10__t17_fn_stdin_passthrough ===
#!/bin/bash
upper() { tr '[:lower:]' '[:upper:]'; }
prefix() { local p=$1; while IFS= read -r line; do printf '%s%s\n' "$p" "$line"; done; }
printf 'one\ntwo\n' | upper | prefix '> '
echo "hi there" | prefix '# ' | upper

# === shell10__t18_tee_multiple_fd ===
#!/bin/bash
d=$(mktemp -d)
{ echo out1; echo err1 >&2; } 2> "$d/err" | tee "$d/out" >/dev/null
echo "out=$(cat "$d/out") err=$(cat "$d/err")"

# === shell10__t19_while_read_sum_awk_fields ===
#!/bin/bash
d=$(mktemp -d)
printf 'sku1 4 2.50\nsku2 1 10.00\nsku3 3 0.75\n' > "$d/order"
total=0
while read -r sku qty price; do
  line=$(awk -v q="$qty" -v p="$price" 'BEGIN { printf "%.2f", q * p }')
  echo "$sku $line"
  total=$(awk -v t="$total" -v l="$line" 'BEGIN { printf "%.2f", t + l }')
done < "$d/order"
echo "total=$total"

# === shell10__t20_sort_unique_join_multi ===
#!/bin/bash
d=$(mktemp -d)
printf 'b 2\na 1\nb 3\n' | sort -k1,1 -s > "$d/x"
printf 'a red\nb blue\n' > "$d/y"
join "$d/x" "$d/y" | awk '{print $1, $2, $3}'
sort -u <<< "$(printf 'z\ny\nz\n')"

# === shell10__t21_eval_builder_redirect ===
#!/bin/bash
d=$(mktemp -d)
cmd="echo built > '$d/b.txt'"
eval "$cmd"
cat "$d/b.txt"
run() { "$@" 2>&1; }
run ls /nonexistent_dir_xyz_123 | grep -c 'No such' || true

# === shell10__t22_dd_cmp_identical ===
#!/bin/bash
d=$(mktemp -d)
printf 'abcdefgh' > "$d/src"
dd if="$d/src" of="$d/dst" bs=2 count=3 2>/dev/null
cat "$d/dst"; echo
cmp -s "$d/src" "$d/dst" && echo same || echo differ
cmp -s "$d/src" <(printf 'abcdefgh') && echo proc-same

# === shell10__t23_cd_pwd_logical_subshell ===
#!/bin/bash
d=$(mktemp -d); mkdir -p "$d/a/b"
(cd "$d/a" && cd b && basename "$PWD")
basename "$PWD" | grep -c .
cd "$d/a" || exit 1
basename "$(pwd)"

# === shell10__t24_here_string_while_array ===
#!/bin/bash
declare -a stack=()
while IFS= read -r item; do
  stack+=("$item")
done <<< "$(printf 'x\n y \n\nz')"
echo "n=${#stack[@]}"
printf '[%s]' "${stack[@]}"; echo

# === shell10__t25_exit_status_from_read_pipeline ===
#!/bin/bash
f() { printf 'a\nb\n' | while read -r l; do [ "$l" = b ] && return 4; done; return 0; }
f; echo "f=$?"
g() { false | true; }
g; echo "g=$?"
h() { ! grep -q z <<< abc; }
h; echo "h=$?"

# === shell10_u__u01_devstdin_cat ===
#!/bin/bash
echo "piped data" | cat /dev/stdin
echo "to stderr" > /dev/stderr
echo "to fd" >&2

# === shell10_u__u02_fd_variable_write ===
#!/bin/bash
d=$(mktemp -d)
exec 5>"$d/v.txt"
fd=5
printf 'via fd var\n' >&"$fd"
echo "second" 1>&$fd
exec 5>&-
cat "$d/v.txt"

# === shell10_u__u05_cmd_v_or_brace_exit ===
#!/bin/bash
command -v definitely_not_a_cmd_zz >/dev/null || { echo "missing tool"; }
command -v sh >/dev/null && echo "have sh"
need() { command -v "$1" >/dev/null 2>&1 || { echo "need $1" >&2; return 1; }; }
need zz_nope; echo "rc=$?"
need printf; echo "rc=$?"

# === shell10_u__u06_cat_heredoc_pipe_grep ===
#!/bin/bash
cat <<EOF2 | grep -n 'b' | sed 's/^/> /'
apple
banana
cherry
EOF2

# === shell10_u__u07_continue_outer_label ===
#!/bin/bash
for i in 1 2 3; do
  for j in a b c; do
    [ "$j" = b ] && continue 2
    echo "$i$j"
  done
  echo "never"
done

# === shell10_u__u08_break_n_while ===
#!/bin/bash
i=0
while true; do
  i=$((i+1))
  for k in x y; do
    [ "$i" -ge 2 ] && break 2
    echo "$i $k"
  done
done
echo "i=$i"

# === shell10_u__u09_process_sub_out_tee ===
#!/bin/bash
d=$(mktemp -d)
printf 'data\n' | tee >(wc -c > "$d/count") > "$d/copy"
sleep 0
cat "$d/copy"
cat "$d/count" | tr -d ' '

# === shell10_u__u10_exec_log_redirect_all ===
#!/bin/bash
d=$(mktemp -d)
exec > "$d/run.log" 2>&1
echo "stdout line"
echo "stderr line" >&2
ls /definitely/not/here 2>/dev/null
exec >/dev/tty 2>/dev/null || true
cat "$d/run.log" | sed 's/^/log: /'

# === shell10_u__u11_printf_args_to_file_mapfile ===
#!/bin/bash
d=$(mktemp -d)
printf '%s\n' "first arg" "second" "" "fourth" > "$d/args"
mapfile -t got < "$d/args"
echo "n=${#got[@]}"
for ((i=0; i<${#got[@]}; i++)); do echo "$i:[${got[i]}]"; done

# === shell10_u__u12_subshell_exit_vs_return ===
#!/bin/bash
f() { ( exit 7 ); echo "in f: $?"; return 2; }
f; echo "rc=$?"
out=$( (echo partial; exit 3) )
echo "out=$out rc=$?"

# === shell10_u__u13_heredoc_var_quoting_mix ===
#!/bin/bash
name="World"
f="${TMPDIR:-/tmp}/x.$$"
cat > "$f" <<EOF
Hello $name
Literal: \$name
Cmd: $(echo nested "$name")
EOF
cat "$f"; rm -f "$f"

# === shell10_u__u14_wc_stdin_multiple_numbers ===
#!/bin/bash
d=$(mktemp -d)
printf 'a b\nc\n' > "$d/one"
printf 'x\n' > "$d/two"
read -r lines words chars < <(cat "$d/one" "$d/two" | wc -lwc)
echo "lines=$lines words=$words chars=$chars"

# === shell10_u__u15_while_read_here_multiline_var ===
#!/bin/bash
cfg='# comment
key1 = value one
   
key2=two
'
while IFS='=' read -r k v; do
  case "$k" in
    ''|\#*) continue ;;
  esac
  k=${k// /}; v=${v# }
  echo "[$k]=[$v]"
done <<< "$cfg"

# === shell10_u__u16_grep_f_patterns_file ===
#!/bin/bash
d=$(mktemp -d)
printf 'ERROR\nWARN\n' > "$d/pats"
printf 'info ok\nERROR disk\nWARN cpu\ndebug\n' | grep -f "$d/pats" -n
printf 'x\n' | grep -F -e '' -c

# === shell10_u__u17_sed_multi_e_addr ===
#!/bin/bash
printf 'a\nb\nc\nd\n' | sed -e '2,3d' -e 's/a/A/' -e '$a\' -e 'END'
printf 'k=v\n' | sed 's/\(.*\)=\(.*\)/\2=\1/'

# === shell10_u__u18_awk_getline_file ===
#!/bin/bash
d=$(mktemp -d)
printf '1 one\n2 two\n' > "$d/lookup"
printf '2\n3\n1\n' | awk -v f="$d/lookup" '
  BEGIN { while ((getline line < f) > 0) { split(line, a, " "); name[a[1]] = a[2] } }
  { print $1, (($1 in name) ? name[$1] : "?") }'

# === shell10_u__u19_printf_newline_in_var_loop ===
#!/bin/bash
list=$(printf 'z\ny\nx')
n=0
for item in $list; do n=$((n+1)); done
echo "items=$n"
while IFS= read -r item; do echo "<$item>"; done < <(printf '%s\n' "$list")

# === shell10_u__u20_read_ere_backslash_escape ===
#!/bin/bash
printf 'a\\nb c\n' | while read line; do echo "raw=[$line]"; done
printf 'a\\nb c\n' | while read -r line; do echo "r=[$line]"; done

# === shell10_v__v01_long_opts_equals ===
#!/bin/bash
set -- --name=bob --verbose -- --literal extra
while [[ $# -gt 0 ]]; do
  case "$1" in
    --name=*) name="${1#*=}" ;;
    --verbose) verbose=1 ;;
    --) shift; break ;;
    *) echo "unknown $1" ;;
  esac
  shift
done
echo "name=$name verbose=$verbose rest=$*"

# === shell10_v__v02_slices_at_positional ===
#!/bin/bash
set -- a b c d e
echo "${@:2}"
echo "${@: -1}"
echo "${*:2:2}"
printf '[%s]' "${@:1:2}"; echo

# === shell10_v__v03_getopts_shift_optind ===
#!/bin/bash
set -- -v -o out.txt file1 file2
verbose=0 out=""
while getopts "vo:" opt; do
  case $opt in
    v) verbose=1 ;;
    o) out=$OPTARG ;;
    *) exit 2 ;;
  esac
done
shift $((OPTIND - 1))
echo "v=$verbose o=$out files=$#:$1,$2"

# === shell10_v__v04_set_word_split_cmd ===
#!/bin/bash
set -- $(printf '%s ' one two three)
echo "$# args, last=$3"
set -- $(echo "a:b:c" | tr ':' ' ')
echo "$2"

# === shell10_v__v05_param_default_alt ===
#!/bin/bash
unset a; b=""; c=val
echo "[${a:+alt}] [${b:+alt}] [${c:+alt}] [${a:-d}]"
echo "[${c:=newc}] [$c]"
[[ -v a ]] && echo set || echo unset
[[ -v c ]] && echo csetr

# === shell10_v__v06_brace_seq_and_list ===
#!/bin/bash
echo {1..4}
echo {a,b}{x,y}
for i in {03..05}; do printf '%s ' "$i"; done; echo
echo file{1..2}.txt

# === shell10_v__v07_read_from_cmdsubst_array ===
#!/bin/bash
IFS=$' \t\n' read -r -a fields <<< "$(echo  one   two three)"
echo "n=${#fields[@]} f1=${fields[1]}"
read -r -a nums <<< "$(seq 3)"
echo "sum=$(( nums[0] + nums[1] + nums[2] ))"

# === shell10_v__v08_printf_dash_v_and_str ===
#!/bin/bash
printf -v hdr '%-5s|%s' id name
printf '%s\n' "$hdr"
printf -v row '%05d:%s' 42 "x y"
echo "$row"
printf '%s\n' "${#row}"

# === shell10_v__v09_heredoc_to_fn_stdin ===
#!/bin/bash
count_words() {
  local n=0 line
  while IFS= read -r line; do
    set -- $line
    n=$((n + $#))
  done
  echo "$n"
}
count_words <<'TXT'
the quick brown
fox
TXT

# === shell10_v__v10_args_to_function_quoted ===
#!/bin/bash
show() { printf '<%s>' "$@"; echo; }
args=("a b" "" "c")
show "${args[@]}"
show ${args[@]}
show "${args[*]}"

# === shell10_v__v11_exit_code_names ===
#!/bin/bash
check() {
  case $1 in
    ok) return 0 ;;
    warn) return 1 ;;
    *) return 127 ;;
  esac
}
for s in ok warn bogus; do
  check "$s"; rc=$?
  echo "$s -> $rc"
done

# === shell10_v__v12_dollar_dash_and_hyphen ===
#!/bin/bash
case $- in
  *e*) echo "errexit on" ;;
  *) echo "errexit off" ;;
esac
set -eu
case $- in *e*) echo "now e";; esac

# === shell10_v__v13_test_multiple_and_str_cmp ===
#!/bin/bash
x=10; y=9
if [ "$x" -gt "$y" ] && [ -n "$x" ] || false; then echo gt; fi
[ "$x" \> "$y" ] && echo "string gt" || echo "string le"
[[ $x > $y ]] && echo "dbl gt" || echo "dbl le"
test "$x" -eq 10 -a "$y" -eq 9 && echo both

# === shell10_v__v14_shift_loop_accum ===
#!/bin/bash
set -- 1 2 3 4
sum=0
while (( $# )); do
  sum=$(( sum + $1 ))
  shift 2 2>/dev/null || shift
done
echo "sum=$sum left=$#"

# === shell10_v__v15_export_child_env_prefix ===
#!/bin/bash
export GREET=hi
sh -c 'echo "child=$GREET"'
FOO=bar sh -c 'echo "prefix=$FOO"'
echo "parent FOO=${FOO-unset}"

# === shell10_v__v16_array_printf_join_ifs ===
#!/bin/bash
parts=(x y z)
(IFS=,; echo "${parts[*]}")
joined=$(IFS=-; printf '%s' "${parts[*]}")
echo "$joined"

# === shell10_v__v17_while_getline_style_fd ===
#!/bin/bash
d=$(mktemp -d)
printf 'l1\nl2\nl3\n' > "$d/f"
exec 6< "$d/f"
read -r a <&6
read -r b <&6
exec 6<&-
echo "$a $b"

# === shell10_v__v18_numeric_string_compare_pad ===
#!/bin/bash
for n in 7 42 100; do
  printf -v padded '%03d' "$n"
  [ "$padded" \< "050" ] && echo "$padded less" || echo "$padded notless"
done

# === shell10_v__v19_ternary_chain_arith_out ===
#!/bin/bash
for n in 3 15 9; do
  r=$(( n % 15 == 0 ? 0 : n % 3 == 0 ? 3 : n % 5 == 0 ? 5 : n ))
  echo "$n:$r"
done

# === shell10_v__v20_quoted_heredoc_fn_def_write ===
#!/bin/bash
d=$(mktemp -d)
cat > "$d/lib.sh" <<'LIB'
greet() { echo "hello $1"; }
LIB
source "$d/lib.sh"
greet world
. "$d/lib.sh" && greet again

# === shell10_w__w01_fn_reads_file_loop_redirect ===
#!/bin/bash
d=$(mktemp -d)
printf 'a 1\nb 2\n' > "$d/in"
sum_col2() {
  local total=0 k v
  while read -r k v; do total=$((total + v)); done < "$1"
  echo "$total"
}
echo "sum=$(sum_col2 "$d/in")"

# === shell10_w__w02_fn_log_tee_append ===
#!/bin/bash
d=$(mktemp -d); LOG="$d/app.log"
log() { echo "[app] $*" | tee -a "$LOG"; }
log start
log "second entry"
wc -l < "$LOG" | tr -d ' '

# === shell10_w__w03_cmd_output_capture_rc ===
#!/bin/bash
out=$(ls /no/such/dir_qq 2>&1)
rc=$?
echo "rc=$rc"
echo "has msg: $([[ $out == *"No such"* ]] && echo yes || echo no)"
if ! res=$(grep -c x /dev/null 2>/dev/null); then echo "grep failed"; fi
echo "res=[$res]"

# === shell10_w__w04_printf_user_format ===
#!/bin/bash
fmt='%s=%d\n'
printf "$fmt" width 80
printf "$fmt" height 24
printf '%s\n' "$fmt"

# === shell10_w__w05_fn_stdin_consumed_by_cmd ===
#!/bin/bash
first_line() { head -n1; }
printf 'one\ntwo\nthree\n' | { first_line; echo "rest:"; cat; }

# === shell10_w__w06_heredoc_cmdsubst_fn ===
#!/bin/bash
report() {
  local host=box1
  cat <<REPORT
host: $host
files: $(ls -1 /dev/null | wc -l)
time-less: ok
REPORT
}
report | sed 's/:/ ->/'

# === shell10_w__w07_pipe_out_of_fn_into_while_count ===
#!/bin/bash
emit() { for i in 1 2 3 4; do echo "item$i"; done; }
emit | grep -v 2 | while read -r item; do
  echo "got $item"
done
emit | wc -l

# === shell10_w__w08_local_fd_and_cmd_status ===
#!/bin/bash
check_disk() {
  local out
  out=$(printf 'x\n' | grep -q y; echo $?)
  echo "$out"
}
check_disk

# === shell10_w__w09_tr_delete_range_pipeline ===
#!/bin/bash
s='Hello, World! 123'
echo "$s" | tr -d '[:punct:][:digit:]'
echo "$s" | tr -cd '[:alpha:]\n' | tr 'A-Z' 'a-z'
echo "$s" | tr -s ' ' '_'

# === shell10_w__w10_sort_by_length_awk ===
#!/bin/bash
printf 'ccc\na\nbb\n' | awk '{ print length($0) "\t" $0 }' | sort -n | cut -f2

# === shell10_w__w11_read_timeout_absent_stdin ===
#!/bin/bash
if read -t 1 -r line; then echo "got $line"; else echo "no input rc=$?"; fi

# === shell10_w__w12_fn_return_array_via_printf ===
#!/bin/bash
list_users() { printf '%s\n' carol alice bob; }
mapfile -t users < <(list_users | sort)
echo "${users[*]}"
echo "first=${users[0]} count=${#users[@]}"

# === shell10_w__w13_exit_in_fn_with_trap_out ===
#!/bin/bash
trap 'echo "bye $?"' EXIT
fail() { echo "failing: $1" >&2; exit "${2:-3}"; }
fail "disk" 9
echo "unreachable"

# === shell10_w__w14_multi_redir_loop_done_file ===
#!/bin/bash
d=$(mktemp -d)
for n in 1 2 3; do
  echo "row $n"
  [ "$n" -eq 2 ] && echo "err $n" >&2
done > "$d/out" 2> "$d/err"
echo "out=$(wc -l < "$d/out") err=$(cat "$d/err")"

# === shell10_w__w15_grep_pipe_cut_fn_return ===
#!/bin/bash
get_port() {
  grep -E '^port=' <<< "$1" | cut -d= -f2
}
p=$(get_port "$(printf 'host=x\nport=8080\n')")
echo "port=$p"
get_port "nothing" || echo "fallback"

# === shell10_w__w16_xargs_placeholder_sh ===
#!/bin/bash
printf 'a.txt\nb.txt\n' | xargs -I{} sh -c 'echo "file: {}"'
printf '1 2 3\n' | xargs -d' ' -n1 echo item:

# === shell10_w__w17_dash_as_arg_and_redirect_order ===
#!/bin/bash
d=$(mktemp -d)
echo "x" > "$d/a"
cat "$d/a" - < /dev/null | head -n 5
printf 'piped\n' | cat "$d/a" -

# === shell10_w__w18_arith_in_redirect_filename ===
#!/bin/bash
d=$(mktemp -d)
i=2
echo "shard $i" > "$d/part-$((i * 10)).txt"
ls "$d" | sed 's/[0-9]/N/g'
cat "$d/part-20.txt"

# === shell10_w__w19_pipe_fn_stdin_ignored ===
#!/bin/bash
noin() { echo "fixed"; }
echo "ignored" | noin
noin < /dev/null

# === shell10_w__w20_cmd_not_found_pipeline_rc ===
#!/bin/bash
nosuch_cmd_qq | cat
echo "rc=$?"
echo ok | nosuch_cmd_qq 2>/dev/null
echo "rc2=$?"

# === shell2__p01_proc_subst_read ===
#!/bin/bash
while IFS= read -r line; do
  echo "got: $line"
done < <(printf '%s\n' alpha beta gamma)

# === shell2__p02_proc_subst_diff_args ===
#!/bin/bash
printf 'a\nb\nc\n' > left.txt
printf 'a\nx\nc\n' > right.txt
cat <(sort left.txt) <(sort -r right.txt)

# === shell2__p03_proc_subst_out ===
#!/bin/bash
echo "hello from tee" | tee >(tr a-z A-Z) > out_plain.txt
sleep 0.2
cat out_plain.txt

# === shell2__p04_exec_redirect_log ===
#!/bin/bash
exec >log.txt 2>&1
echo "first"
echo "second" >&2
ls log.txt >/dev/null

# === shell2__p05_exec_fd3 ===
#!/bin/bash
exec 3>data.txt
echo "one" >&3
echo "two" >&3
exec 3>&-
cat data.txt

# === shell2__p06_fd_dup_stderr ===
#!/bin/bash
f() { echo "out"; echo "err" >&2; }
f 2>&1 | sort
f >both.txt 2>&1
wc -l < both.txt

# === shell2__p07_tee_append ===
#!/bin/bash
echo first | tee t.txt >/dev/null
echo second | tee -a t.txt
cat t.txt

# === shell2__p08_xargs_echo ===
#!/bin/bash
printf '%s\n' one two three | xargs echo items:
printf 'a b c' | xargs -n1 echo "[" "]"

# === shell2__p09_find_exec_tmp ===
#!/bin/bash
d=$(mktemp -d)
cd "$d" || exit 1
mkdir sub
echo hi > sub/a.log
echo yo > b.log
find . -name '*.log' -type f -exec wc -c {} \; | sort
rm -rf "$d"

# === shell2__p10_source_generated ===
#!/bin/bash
cat > gen.sh <<'INNER'
GREETING="hi there"
COUNT=3
greet() { echo "greet $1"; }
INNER
. ./gen.sh
greet "$GREETING"
echo "count=$COUNT"

# === shell2__p11_readonly_var ===
#!/bin/bash
readonly LIMIT=10
echo "limit is $LIMIT"
readonly -p | grep -c LIMIT

# === shell2__p12_declare_int_upper ===
#!/bin/bash
declare -i total=0
declare -u name='hello'
declare -l lower='MiXeD'
total+=5
total+=7
echo "$total $name $lower"

# === shell2__p13_local_array ===
#!/bin/bash
fill() {
  local -a items=(x y z)
  items+=(w)
  echo "${#items[@]} ${items[*]}"
}
fill
fill

# === shell2__p14_printf_v ===
#!/bin/bash
printf -v msg '%s-%03d' code 7
echo "$msg"
printf -v arr_str '%5s|' ab
echo "[$arr_str]"

# === shell2__p15_nullglob_empty ===
#!/bin/bash
shopt -s nullglob
files=(*.nothere)
echo "count=${#files[@]}"
for f in *.zzz; do echo "never $f"; done
echo done

# === shell2__p16_glob_classes ===
#!/bin/bash
touch apple.txt banana.txt cherry.txt ab.md a1.md
echo *.txt
echo [ab]*
echo ?????.txt
echo a?.md

# === shell2__p17_extglob ===
#!/bin/bash
shopt -s extglob
touch x.c x.h x.o
for f in *.@(c|h); do echo "src: $f"; done
echo "not c: $(ls !(*.c) 2>/dev/null)"

# === shell2__p18_brace_expand ===
#!/bin/bash
mkdir -p d/{a,b}/{1..2}
echo {1..3}{a,b}
find d -type d | sort
echo file{_x,_y}.txt

# === shell2__p19_cd_dash_pushd ===
#!/bin/bash
base=$(mktemp -d)
mkdir "$base/one" "$base/two"
cd "$base/one" || exit 1
cd "$base/two" || exit 1
cd - >/dev/null
echo "now: $(basename "$PWD")"
pushd "$base/one" >/dev/null
echo "stack depth: $(dirs -v | wc -l)"
popd >/dev/null
echo "back: $(basename "$PWD") old: $(basename "$OLDPWD")"
rm -rf "$base"

# === shell2__p20_wait_bg_deterministic ===
#!/bin/bash
(sleep 0.1; echo "job1 done") &
pid1=$!
(exit 3) &
pid2=$!
wait "$pid2"
echo "rc2=$?"
wait "$pid1"
echo "rc1=$?"

# === shell2__p21_command_builtin ===
#!/bin/bash
echo() { printf 'wrapped: %s\n' "$*"; }
echo one
command echo two
builtin echo three

# === shell2__p22_alias_expand ===
#!/bin/bash
shopt -s expand_aliases
alias greet='echo hello'
greet world
alias ll='ls -1 /dev/null'
ll

# === shell2__p23_env_export_child ===
#!/bin/bash
export SHARED_V=abc
LOCAL_V=xyz
env GREETING=hey sh -c 'echo "$GREETING"'
bash -c 'echo "shared=$SHARED_V local=[$LOCAL_V]"'

# === shell2_min__j1 ===
#!/bin/bash
echo x \; | cat

# === shell2_min__j2 ===
#!/bin/bash
find . -exec echo {} \; | sort

# === shell2_min__j3 ===
#!/bin/bash
echo x \;

# === shell2_min__j4 ===
#!/bin/bash
find . -exec echo {} \;

# === shell2_min__k1 ===
#!/bin/bash
while read -r l; do echo hi; done < <(echo alpha)

# === shell2_min__k2 ===
#!/bin/bash
while read -r l; do echo "$l"; done < <(echo alpha)

# === shell2_min__k3 ===
#!/bin/bash
while read -r l; do echo hi; done < <(cat /dev/null)

# === shell2_min__k4 ===
#!/bin/bash
printf "%s\n" a

# === shell2_min__k5 ===
#!/bin/bash
echo "a\nb"

# === shell2_min__m01a ===
#!/bin/bash
while read -r line; do echo "got: $line"; done < <(echo alpha)

# === shell2_min__m01b ===
#!/bin/bash
cat < <(printf '%s\n' alpha beta)

# === shell2_min__m01c ===
#!/bin/bash
cat < <(echo alpha beta)

# === shell2_min__m09a ===
#!/bin/bash
find . -type f -exec wc -c {} \;

# === shell2_min__m09c ===
#!/bin/bash
echo {} \;

# === shell2_min__m17a ===
#!/bin/bash
shopt -s extglob
touch x.c x.h
echo *.@(c|h)

# === shell2_min__m17b ===
#!/bin/bash
shopt -s extglob
touch x.c x.h
echo *.@(c)

# === shell2_min__m17c ===
#!/bin/bash
shopt -s extglob
touch x.c x.h
echo @(x.c|x.h)

# === shell2_min__n01 ===
#!/bin/bash
while true; do break; done < <(echo alpha)

# === shell2_min__n04 ===
#!/bin/bash
shopt -s extglob
for f in *.@(c|h); do echo "src: $f"; done
echo "x" >/dev/null

# === shell2_min__n05 ===
#!/bin/bash
shopt -s extglob
for f in *.@(c|h); do echo "src: $f"; done
echo done

# === shell2_min__n06 ===
#!/bin/bash
shopt -s extglob
touch x.c x.h
for f in *.@(c|h); do echo "src: $f"; done

# === shell2_min__n08 ===
#!/bin/bash
while read -r line; do echo "got: $line"; done < <(printf '%s\n' alpha)

# === shell2_min__n09 ===
#!/bin/bash
cat < <(echo alpha)

# === shell3__s01_heredoc_dash_tabs ===
#!/bin/bash
name="world"
cat <<-EOT
	hello $name
		indented once
	done
EOT

# === shell3__s02_heredoc_quoted_cmdsubst ===
#!/bin/bash
v=abc
cat <<'EOT'
literal $v $(echo no) `echo no`
EOT
cat <<EOT
expanded $v $(echo yes) `echo tick`
EOT

# === shell3__s03_cmdsubst_nested ===
#!/bin/bash
x=$(echo "outer [$(echo "inner $(printf '%s' deep)")]")
echo "$x"
y=`echo "a \`echo b\` c"`
echo "$y"

# === shell3__s04_pipeline_grep_sed_sort ===
#!/bin/bash
printf '%s\n' 'error: disk full' 'info: ok' 'error: timeout' 'warn: slow' > log.txt
grep 'error' log.txt | sed 's/^error: //' | sort -r
grep -v info log.txt | wc -l

# === shell3__s05_awk_uniq_count ===
#!/bin/bash
printf '%s\n' apple pear apple fig pear apple > fruits.txt
sort fruits.txt | uniq -c | sort -rn | head -2
awk '{ total[$1]++ } END { for (k in total) print k, total[k] | "sort" }' fruits.txt

# === shell3__s06_cut_tr_pipeline ===
#!/bin/bash
line="alice:x:1001:admin,staff"
echo "$line" | cut -d: -f1,3 | tr ':' '='
echo "$line" | tr -d ':,' | wc -c
echo "HELLO" | tr 'A-Z' 'a-z'

# === shell3__s07_redir_append_both ===
#!/bin/bash
echo one > out.txt
echo two >> out.txt
ls nope_missing_file >> out.txt 2>&1
cat out.txt
ls nope_missing_file &>> out.txt
echo "lines: $(wc -l < out.txt)"

# === shell3__s08_amp_redirect_both_fresh ===
#!/bin/bash
f() { echo "to stdout"; echo "to stderr" >&2; }
f &> combined.txt
echo "content:"
cat combined.txt
f 2>/dev/null
echo "exit=$?"

# === shell3__s09_stdout_to_stderr ===
#!/bin/bash
warn() { echo "warning: $*" >&2; }
warn "first"
{ echo "block out"; echo "block err" >&2; } 2>/dev/null
echo "visible" 1>&2
echo "stdout line"

# === shell3__s10_fd3_read_write ===
#!/bin/bash
printf 'x1\nx2\nx3\n' > src.txt
exec 3<src.txt
read -r a <&3
read -r b <&3
echo "a=$a b=$b"
exec 3<&-
exec 4>result.txt
echo "to fd4" >&4
exec 4>&-
cat result.txt

# === shell3__s11_stdin_redirect_wc ===
#!/bin/bash
printf 'one two\nthree\n' > words.txt
wc -w < words.txt
count=$(wc -l <words.txt)
echo "lines=$count"
read -r first < words.txt
echo "first=[$first]"

# === shell3__s12_mkdir_cp_mv_rm ===
#!/bin/bash
mkdir -p base/a/b/c
echo data > base/a/file.txt
cp -r base copy
mv copy/a/file.txt copy/moved.txt
rm -f copy/moved.txt nothing_here
ls -R copy | head -20
test -d copy/a/b && echo "dir ok"

# === shell3__s13_test_file_ops ===
#!/bin/bash
touch empty.txt
echo hi > full.txt
mkdir d
[ -f empty.txt ] && echo "f1"
[ -s empty.txt ] || echo "empty"
[ -s full.txt ] && echo "nonempty"
[ -d d ] && echo "d1"
[ -e missing ] || echo "missing"
if test -x /bin/sh; then echo "exec"; fi
[[ -f full.txt && ! -d full.txt ]] && echo "regular"

# === shell3__s14_cd_pushd_popd ===
#!/bin/bash
root=$(mktemp -d)
mkdir -p "$root/one/two"
pushd "$root/one" >/dev/null
pushd two >/dev/null
echo "depth: $(dirs -v | wc -l)"
basename "$PWD"
popd >/dev/null
basename "$PWD"
popd >/dev/null
[ "$PWD" = "$OLDPWD" ] && echo "back"
rm -rf "$root"

# === shell3__s15_cd_fail_or ===
#!/bin/bash
cd /no/such/dir/here 2>/dev/null || echo "cd failed"
cd "$(mktemp -d)" && pwd >/dev/null && echo "moved"
cd / && echo "root: $(pwd)"

# === shell3__s16_brace_expansion ===
#!/bin/bash
echo {a,b,c}{1,2}
echo {1..5}
echo {05..10..2}
echo pre{x,y}post
for f in file{1..3}.txt; do echo "$f"; done
mkdir -p dir/{alpha,beta}/sub
ls dir

# === shell3__s17_tilde_home_expand ===
#!/bin/bash
HOME=/tmp/fakehome
echo ~
echo ~/docs
x=~
echo "$x"
echo "~ is not expanded"
echo a=~/bin

# === shell3__s18_command_v_type ===
#!/bin/bash
if command -v ls >/dev/null; then echo "ls found"; fi
command -v no_such_cmd_xyz || echo "not found"
type -t echo
type -t if
f() { :; }
type -t f
command -v f

# === shell3__s19_xargs_tee ===
#!/bin/bash
printf '%s\n' a b c d | xargs -n 2 echo pair:
printf '1 2 3\n' | xargs -I{} echo "item={}"
echo hello | tee copy1.txt copy2.txt >/dev/null
cat copy1.txt copy2.txt
echo more | tee -a copy1.txt | wc -l

# === shell3__s20_printf_v_array_index ===
#!/bin/bash
printf -v row '%-6s|%4d' name 42
echo "[$row]"
printf -v "dyn" '%s' "dynamic"
echo "$dyn"
arr=()
printf -v arr[0] '%s' zero
echo "${arr[0]}"

# === shell3__s21_bg_wait_collect ===
#!/bin/bash
work() { sleep 0.1; echo "job $1 done"; }
work 1 > j1.txt &
p1=$!
work 2 > j2.txt &
wait "$p1"
echo "p1 rc=$?"
wait
cat j1.txt j2.txt

# === shell3__s22_glob_sort_while ===
#!/bin/bash
mkdir -p logs && cd logs
touch b.log a.log c.txt
for f in *.log; do echo "log: $f"; done
n=0
for f in *.none; do n=$((n+1)); done
echo "n=$n pattern=$f"
printf '%s\n' *.txt | while IFS= read -r name; do echo "txt: $name"; done
cd ..

# === shell3_min3__m02_command_v_func ===
f() { :; }
command -v f
echo "rc=$?"

# === shell3_min3__m04_printf_v_array_elem ===
arr=()
printf -v arr[0] "%s" zero
echo "${arr[0]}"

# === shell3_min3__m05_type_used_func ===
f() { :; }
f
echo "$(type -t f)"

# === shell4__e01_exec_read_u3 ===
#!/bin/bash
printf 'alpha\nbeta\ngamma\n' > in.txt
exec 3< in.txt
read -u 3 first
read -u 3 second
echo "first=$first second=$second"
exec 3<&-

# === shell4__e02_exec_out_restore ===
#!/bin/bash
exec 5>&1
exec >out.txt
echo "captured line"
exec 1>&5 5>&-
echo "back on stdout"
cat out.txt

# === shell4__e03_while_read_procsubst_here ===
#!/bin/bash
while IFS=: read -r user _ uid _; do
  echo "$user -> $uid"
done <<< "root:x:0:0
daemon:x:1:1
bob:x:1000:1000"

# === shell4__e04_while_read_procsubst_sort ===
#!/bin/bash
printf '%s\n' pear apple fig > words.txt
count=0
while read -r w; do
  count=$((count + 1))
  echo "$count:$w"
done < <(sort words.txt)
echo "total=$count"

# === shell4__e05_tee_procsubst ===
#!/bin/bash
echo "hello world" | tee >(tr a-z A-Z > upper.txt) >(wc -c > count.txt) > plain.txt
sleep 0.2
cat plain.txt
cat upper.txt
cat count.txt

# === shell4__e06_fn_redirect ===
#!/bin/bash
emit() {
  echo "out: $1"
  echo "err: $1" >&2
}
emit one > fo.txt 2> fe.txt
emit two >> fo.txt 2>> fe.txt
cat fo.txt
cat fe.txt

# === shell4__e07_group_redirect_pipe ===
#!/bin/bash
{
  echo "line b"
  echo "line a"
  echo "line c"
} | sort > sorted.txt
cat sorted.txt
{ echo err1; echo err2; } 2>&1 >/dev/null | wc -l

# === shell4__e08_cmdsubst_2redir ===
#!/bin/bash
result=$(ls /nonexistent_dir_xyz 2>&1 | head -n 1 | wc -c)
echo "len nonzero: $([ "$result" -gt 0 ] && echo yes || echo no)"
out=$(echo visible; echo hidden >&2 2>/dev/null)
echo "out=[$out]"

# === shell4__e09_noclobber ===
#!/bin/bash
set -o noclobber
echo first > nc.txt
echo second > nc.txt 2>/dev/null
echo "rc=$?"
echo third >| nc.txt
cat nc.txt
set +o noclobber
echo fourth > nc.txt
cat nc.txt

# === shell4__e10_readwrite_fd ===
#!/bin/bash
printf 'seed\n' > rw.txt
exec 3<> rw.txt
read -r -u 3 line
echo "read: $line"
printf 'appended\n' >&3
exec 3>&-
cat rw.txt

# === shell4__e11_cd_in_function ===
#!/bin/bash
mkdir -p sub/deep
enter() {
  cd "$1" || return 1
  pwd -P | sed 's#.*/sub#sub#'
}
enter sub/deep
echo "after fn: $(basename "$PWD")"
( cd .. && echo "in subshell: $(basename "$PWD")" )
echo "still: $(basename "$PWD")"

# === shell4__e12_find_print0_xargs ===
#!/bin/bash
mkdir -p tree/a tree/b
touch "tree/a/one file.txt" "tree/b/two.txt" tree/a/three.log
find tree -name '*.txt' -print0 | sort -z | xargs -0 -n1 printf '[%s]\n'
find tree -type f -print0 | xargs -0 -I{} basename {} | sort

# === shell4__e13_sort_t_k ===
#!/bin/bash
cat > paths.txt <<'DATA'
/usr/bin/zip
/etc/hosts
/usr/lib/aaa
/bin/sh
DATA
sort -t/ -k3,3 paths.txt
echo ---
sort -t / -k2 -r paths.txt

# === shell4__e14_awk_v_var ===
#!/bin/bash
sep=":"
min=2
printf 'a:1\nb:5\nc:3\nd:0\n' > kv.txt
awk -v sep="$sep" -v min="$min" -F"$sep" '$2 >= min { print $1 sep $2 }' kv.txt
awk -v label=total '{ s += $2 } END { print label, s }' FS=: kv.txt

# === shell4__e15_sed_inplace_tmp ===
#!/bin/bash
printf 'debug=1\nname=old\n' > conf.ini
tmp=$(mktemp)
sed 's/old/new/' conf.ini > "$tmp" && mv "$tmp" conf.ini
sed -i.bak 's/debug=1/debug=0/' conf.ini
cat conf.ini
ls conf.ini.bak >/dev/null && echo "backup ok"

# === shell4__e16_mktemp_trap_cleanup ===
#!/bin/bash
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"; echo cleaned' EXIT
echo data > "$tmpdir/f"
cat "$tmpdir/f"
[ -d "$tmpdir" ] && echo "exists before exit"

# === shell4__e17_trap_return ===
#!/bin/bash
helper() {
  trap 'echo "return trap fired"' RETURN
  echo "in helper"
}
helper
echo "after helper"
trap - RETURN
echo "done"

# === shell4__e18_trap_int_not_fired ===
#!/bin/bash
trap 'echo "got INT"' INT
trap 'echo "got TERM"' TERM
echo "no signals sent"
trap - INT
echo "trap reset"

# === shell4__e19_printf_q ===
#!/bin/bash
val="it's a \"test\" \$HOME"
printf '%q\n' "$val"
printf '%q\n' "plain"
printf '%q ' one "two words" 'x*y'; echo

# === shell4__e20_getopts_loop ===
#!/bin/bash
verbose=0
name=""
while getopts "vn:" opt; do
  case $opt in
    v) verbose=1 ;;
    n) name="$OPTARG" ;;
    *) echo "bad option" ;;
  esac
done
shift $((OPTIND - 1))
echo "verbose=$verbose name=$name rest=$*"

# === shell4__e21_umask_mode ===
#!/bin/bash
old=$(umask)
umask 027
touch perm.txt
mkdir pdir
echo "umask now $(umask)"
stat -c '%a' perm.txt pdir 2>/dev/null || ls -ld pdir | cut -c1-10
umask "$old"

# === shell4__e22_test_nt_ot ===
#!/bin/bash
echo old > older.txt
sleep 1
echo new > newer.txt
if [ newer.txt -nt older.txt ]; then echo "newer is newer"; fi
if [ older.txt -ot newer.txt ]; then echo "older is older"; fi
if [ missing.txt -nt older.txt ]; then echo "bad"; else echo "missing not newer"; fi

# === shell4__e23_menu_case_here ===
#!/bin/bash
show_menu() {
  echo "1) list"
  echo "2) quit"
}
while read -r choice; do
  case "$choice" in
    1) echo "listing" ;;
    2) echo "bye"; break ;;
    *) echo "invalid: $choice" ;;
  esac
done <<EOM
1
x
2
1
EOM
show_menu

# === shell4__e24_noclobber_redirect_fn ===
#!/bin/bash
set -C
save() { echo "$1" > "$2"; }
save alpha target.txt
save beta target.txt 2>/dev/null || echo "refused"
cat target.txt
save gamma target.txt >| /dev/null
echo "$(cat target.txt)"

# === shell4__e25_rw_fd_redirect_group ===
#!/bin/bash
{ read -r a; read -r b; echo "a=$a b=$b"; } < <(printf 'one\ntwo\n')
exec 4< <(printf 'p\nq\n')
read -r x <&4
echo "x=$x"
exec 4<&-

# === shell4_min__m01_clobber_pipe_only ===
#!/bin/bash
echo x >| f.txt
cat f.txt

# === shell4_min__m03_clobber_in_fn_nopipe ===
#!/bin/bash
set -C
echo first > nc.txt
echo second > nc.txt 2>/dev/null || echo refused
cat nc.txt

# === shell5__s01_fn_pipeline_count ===
#!/bin/bash
data=$(mktemp -d)/in.txt
printf 'apple 3\nbanana 5\ncherry 2\n' > "$data"
process() {
  local total=0 n
  while read -r name qty; do
    total=$((total + qty))
    echo "item=$name qty=$qty"
  done < "$1"
  echo "total=$total"
}
process "$data"

# === shell5__s02_conf_ifs_colon ===
#!/bin/bash
cat > conf.txt <<CONF
# comment
user:alice:/home/alice:bash
user:bob:/home/bob:zsh
CONF
while IFS=: read -r kind name home shell; do
  [[ $kind == \#* ]] && continue
  echo "$name lives in $home using ${shell:-sh}"
done < conf.txt

# === shell5__s03_heredoc_write_readback ===
#!/bin/bash
cat > table.txt <<'EOT'
id name score
1 ann 90
2 ben 75
3 cy 62
EOT
n=0
while read -r id name score; do
  n=$((n+1))
  [ "$n" -eq 1 ] && { echo "header: $id/$name/$score"; continue; }
  if (( score >= 70 )); then
    echo "$id $name pass"
  else
    echo "$id $name fail"
  fi
done < table.txt
echo "rows=$n"

# === shell5__s04_heredoc_fn_arith ===
#!/bin/bash
width=4
show() {
  local x=$1
  cat <<EOF
x=$x
double=$((x * 2))
square=$((x ** 2 + width))
half=$(( x / 2 ))
EOF
}
show 7
show 10

# === shell5__s05_dollar_lt_file ===
#!/bin/bash
printf 'first line\nsecond\n' > note.txt
content=$(< note.txt)
echo "[$content]"
echo "len=${#content}"
lines=$(< note.txt wc -l)
echo "wc=$lines"

# === shell5__s06_wc_numbers_used ===
#!/bin/bash
printf 'one two three\nfour five\nsix\n' > words.txt
lines=$(wc -l < words.txt)
words=$(wc -w < words.txt)
echo "lines=$lines words=$words"
avg=$(( words / lines ))
echo "avg=$avg"
if [ "$lines" -gt 2 ]; then echo "big"; fi

# === shell5__s07_mktemp_cleanup ===
#!/bin/bash
tmp=$(mktemp)
echo "scratch data" > "$tmp"
if [ -s "$tmp" ]; then echo "non-empty"; fi
cat "$tmp"
rm -f "$tmp"
if [ -e "$tmp" ]; then echo "still there"; else echo "removed"; fi

# === shell5__s08_test_file_ops ===
#!/bin/bash
touch empty.txt
printf 'x' > full.txt
mkdir sub
for f in empty.txt full.txt sub missing.txt; do
  [ -e "$f" ] || { echo "$f: missing"; continue; }
  [ -f "$f" ] && echo "$f: regular"
  [ -d "$f" ] && echo "$f: directory"
  [ -s "$f" ] && echo "$f: has size"
  [ -z "$(cat "$f" 2>/dev/null)" ] && echo "$f: empty content"
done
[ full.txt -nt empty.txt ] && echo "full newer" || echo "not newer"

# === shell5__s09_basename_dirname_expand ===
#!/bin/bash
path="/srv/data/reports/2024.summary.csv"
file=${path##*/}
dir=${path%/*}
stem=${file%.*}
ext=${file##*.}
echo "file=$file dir=$dir stem=$stem ext=$ext"
echo "base=$(basename "$path" .csv) parent=$(dirname "$path")"
short=${dir##*/}
echo "$short"

# === shell5__s10_redirect_whole_loop ===
#!/bin/bash
for i in 1 2 3; do
  echo "line $i"
  echo "err $i" >&2
done > out.txt 2> err.txt
echo "out:"; cat out.txt
echo "err:"; cat err.txt

# === shell5__s11_fn_redirect_file ===
#!/bin/bash
report() {
  local name=$1
  printf 'report for %s\n' "$name"
  printf 'status: %s\n' ok
}
report alpha > r1.txt
report beta >> r1.txt
wc -l < r1.txt
sed -n '2p' r1.txt

# === shell5__s12_exec_redirect_rest ===
#!/bin/bash
echo "before"
exec > session.log 2>&1
echo "inside log"
ls -d session.log
echo "more inside"
exec 1>&2
cat session.log

# === shell5__s13_pipe_loop_fields ===
#!/bin/bash
printf 'web 10 ok\ndb 3 fail\ncache 7 ok\n' | while read -r svc cnt st; do
  printf '%-6s %3d %s\n' "$svc" "$cnt" "$st"
done

# === shell5__s14_ifs_tab_read ===
#!/bin/bash
printf 'a b\tc\n d\te f\n' > tabs.txt
while IFS=$'\t' read -r c1 c2 c3; do
  echo "[$c1|$c2|$c3]"
done < tabs.txt

# === shell5__s15_wc_c_threshold ===
#!/bin/bash
printf 'abcdefghij' > blob.bin
size=$(wc -c < blob.bin)
size=${size// /}
echo "size=$size"
if (( size > 5 )); then echo "large"; fi
printf '%s\n' $((size * 1024))

# === shell5__s16_trap_exit_cleanup_dir ===
#!/bin/bash
work=$(mktemp -d)
cleanup() {
  rm -rf "$work"
  echo "cleaned"
}
trap cleanup EXIT
echo "a" > "$work/one"
echo "b" > "$work/two"
ls "$work" | wc -l

# === shell5__s17_heredoc_sed_roundtrip ===
#!/bin/bash
name=world
count=3
cat > tpl.txt <<TPL
hello ${name}
count is $((count + 1))
path is $(echo ok)
TPL
sed 's/hello/bye/' tpl.txt > final.txt
cat final.txt
while IFS= read -r l; do echo "> $l"; done < final.txt

# === shell5__s18_exec_fd_restore ===
#!/bin/bash
exec 3>&1
exec > captured.txt
echo "hidden one"
echo "hidden two"
exec 1>&3 3>&-
echo "visible"
while read -r l; do echo "got: $l"; done < captured.txt

# === shell5__s19_subshell_var_lost ===
#!/bin/bash
count=0
printf 'a\nb\nc\n' | while read -r _; do
  count=$((count + 1))
done
echo "count=$count"
printf 'a\nb\nc\n' > src.txt
while read -r _; do count=$((count + 1)); done < src.txt
echo "count=$count"

# === shell5__s20_read_array_herestring ===
#!/bin/bash
line="alpha,beta,,gamma"
IFS=, read -ra parts <<< "$line"
echo "n=${#parts[@]}"
for p in "${parts[@]}"; do echo "<$p>"; done
read -r first rest <<< "one two three"
echo "$first|$rest"

# === shell5__s21_sort_uniq_count_read ===
#!/bin/bash
printf 'b\na\nb\nc\nb\na\n' > items.txt
sort items.txt | uniq -c | while read -r cnt word; do
  echo "$word appears $cnt"
  [ "$cnt" -ge 2 ] && echo "  (repeated)"
done

# === shell5__s22_cmdsubst_heredoc_var ===
#!/bin/bash
label() { echo "L$1"; }
msg=$(cat <<EOF
header: $(label 1)
sum: $((3 + 4))
EOF
)
echo "$msg"
echo "lines: $(printf '%s\n' "$msg" | wc -l)"

# === shell5__s23_read_d_delim ===
#!/bin/bash
IFS=: read -r -d '' a b c <<< "x:y:z"
echo "a=$a b=$b c=$c"
rec="k1=v1;k2=v2;"
while IFS= read -r -d ';' pair; do
  echo "pair: ${pair%%=*} -> ${pair#*=}"
done <<< "$rec"

# === shell5__s24_file_loop_count_fn ===
#!/bin/bash
printf 'x 1\ny 22\nz 333\n' > nums.txt
sum_col() {
  local file=$1 col=$2 total=0 val
  while read -r -a f; do
    val=${f[col]}
    total=$(( total + ${#val} ))
  done < "$file"
  echo "$total"
}
sum_col nums.txt 1

# === shell5__s25_missing_file_dollar_lt ===
#!/bin/bash
data=$(< nosuch.txt)
echo "status=$? data=[$data]"
if [ ! -r nosuch.txt ]; then echo "unreadable"; fi

# === shell6__t01_tree_sizes ===
#!/bin/bash
root=$(mktemp -d)
mkdir -p "$root/src/lib" "$root/docs"
head -c 10 /dev/zero | tr '\0' a > "$root/src/main.c"
head -c 25 /dev/zero | tr '\0' b > "$root/src/lib/util.c"
head -c 3 /dev/zero | tr '\0' c > "$root/docs/readme.txt"
cd "$root" || exit 1
find . -type f | sort | while read -r f; do
  printf '%-22s %4s\n' "$f" "$(wc -c < "$f" | tr -d ' ')"
done
total=$(find . -type f -exec cat {} + | wc -c)
echo "total=$total"
rm -rf "$root"

# === shell6__t02_find_xargs_wc ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
for n in one two three four; do
  printf '%s\n' "$n" "line2" > "$n.log"
done
printf 'x' > skip.dat
find . -name '*.log' | sort | xargs wc -l | tail -n 1
find . -name '*.log' -print0 | sort -z | xargs -0 -n 2 sh -c 'echo "pair: $1 $2"' sh
find . -name '*.log' | sort | xargs -I{} basename {} .log | tr '\n' ' '; echo
rm -rf "$d"

# === shell6__t03_du_known_sizes ===
#!/bin/bash
d=$(mktemp -d)
cd "$d" || exit 1
mkdir data
head -c 1000 /dev/zero > data/a.bin
head -c 2500 /dev/zero > data/b.bin
head -c 500 /dev/zero > data/c.bin
size=$(du -sb data | cut -f1)
echo "bytes=$size"
if [ "$size" -ge 4000 ]; then echo "big dir"; fi
du -sb data/* | sort -n | awk '{ print $2, $1 }'
rm -rf "$d"

# === shell6__t04_pipeline_var_filter ===
#!/bin/bash
filter='grep -v skip | sort -r'
printf 'beta\nskip me\nalpha\ngamma\n' | $filter
count_cmd="wc -l"
n=$(printf 'a\nb\n' | $count_cmd)
echo "n=${n// /}"

# === shell6__t05_log_awk_var ===
#!/bin/bash
log=$(printf '%s\n' \
  '10.0.0.1 GET /index 200' \
  '10.0.0.2 POST /api 500' \
  '10.0.0.1 GET /api 200' \
  '10.0.0.3 GET /missing 404')
code=500
errs=$(awk -v c="$code" '$4 == c { n++ } END { print n + 0 }' <<< "$log")
echo "errors($code)=$errs"
awk '{ hits[$1]++ } END { for (ip in hits) print ip, hits[ip] }' <<< "$log" | sort
fmt='{ printf "%-10s %s\n", $1, $3 }'
awk "$fmt" <<< "$log" | head -n 2

# === shell6__t06_sed_quote_var ===
#!/bin/bash
expr="s/'/\"/g"
echo "it's Bob's" | sed "$expr"
line='a/b/c'
echo "$line" | sed "s|/|::|g"
pat="[0-9]\{2\}"
printf 'x12y\nz3\n' | sed -n "/$pat/p"

# === shell6__t07_cmdsubst_quotes ===
#!/bin/bash
v="two words"
out=$(printf '%s\n' "$v" "c" | sort -r | tr '\n' ',')
echo "out=${out%,}"
up=$(printf '%s' "$v" | tr 'a-z' 'A-Z')
echo "[$up]"
joined="$(printf '%s-' 1 2 3)"
echo "${joined%-}"
if [ "$(printf 'ab' | wc -c | tr -d ' ')" -eq 2 ]; then echo "two bytes"; fi

# === shell6__t08_pipe_while_count ===
#!/bin/bash
n=0
printf 'a\nb\nc\n' | while read -r x; do
  n=$((n + 1))
  echo "got $x n=$n"
done
echo "after pipe n=$n"
n=0
while read -r x; do n=$((n + 1)); done < <(printf 'p\nq\n')
echo "after proc n=$n"

# === shell6__t09_tee_append ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
echo "start" | tee log.txt > /dev/null
echo "second" | tee -a log.txt
printf 'third\n' | tee -a log.txt log2.txt | wc -l
echo "--- log.txt"; cat log.txt
echo "--- log2.txt"; cat log2.txt
rm -rf "$d"

# === shell6__t10_herestring_vars ===
#!/bin/bash
first="John"
last="Smith Jr"
read -r a b <<< "$first $last"
echo "a=$a b=$b"
tr 'a-z' 'A-Z' <<< "$first"
x='quoted "x" here'
wc -w <<< "$x" | tr -d ' '
IFS=, read -ra parts <<< "$first,$last,z"
echo "n=${#parts[@]} last=${parts[-1]}"

# === shell6__t11_func_extcmd_capture ===
#!/bin/bash
size_of() {
  wc -c < "$1" | tr -d ' '
}
count_matches() {
  local f=$1 p=$2
  grep -c -- "$p" "$f"
}
d=$(mktemp -d); cd "$d" || exit 1
printf 'hello\nworld\nhello again\n' > words.txt
s=$(size_of words.txt)
m=$(count_matches words.txt hello)
echo "size=$s matches=$m"
if m2=$(count_matches words.txt nope); then echo "found"; else echo "none rc=$?"; fi
cd /; rm -rf "$d"

# === shell6__t12_pipefail_exit ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
printf 'a\n' > f.txt
set -o pipefail
grep zzz f.txt | wc -l
echo "rc1=$?"
cat f.txt | head -n 1
echo "rc2=$?"
false | true
echo "rc3=$?"
set +o pipefail
false | true
echo "rc4=$?"
rm -rf "$d"

# === shell6__t13_and_or_external ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
echo "alpha" > present.txt
grep -q alpha present.txt && echo "found alpha" || echo "no alpha"
grep -q omega present.txt && echo "found omega" || echo "no omega"
cp nosuch.txt copy.txt 2>/dev/null && echo "copied" || echo "copy failed"
mkdir sub && cd sub && echo "in sub" || echo "mkdir failed"
pwd | grep -c sub
cd /; rm -rf "$d"

# === shell6__t14_command_v_tools ===
#!/bin/bash
for t in bash sed awk nosuchtool_zz; do
  if command -v "$t" >/dev/null 2>&1; then
    echo "$t: yes"
  else
    echo "$t: no"
  fi
done
have() { command -v "$1" > /dev/null; }
have awk && echo "awk ok"
have nosuchtool_zz || echo "fallback"
if ! command -v nosuchtool_zz > /dev/null 2>&1; then
  echo "missing tool"
fi

# === shell6__t15_xargs_n_echo ===
#!/bin/bash
printf '%s\n' a b c d e | xargs -n 2 echo
printf '%s ' 1 2 3 4 | xargs echo "nums:"
printf 'x y z' | xargs -t echo > /dev/null
printf 'one\ntwo\n' | xargs -I % sh -c 'echo "item=%"'

# === shell6__t16_find_size_filter ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
head -c 5 /dev/zero | tr '\0' x > small.dat
head -c 50 /dev/zero | tr '\0' x > big.dat
mkdir nested
head -c 20 /dev/zero | tr '\0' y > nested/mid.dat
find . -type f -size +10c | sort
find . -type f -size -10c -name '*.dat' | sort
find . -type f -name '*.dat' -exec wc -c {} + | sort -k2 | head -n 3
cd /; rm -rf "$d"

# === shell6__t17_sed_line_var ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
printf 'l1\nl2\nl3\nl4\n' > f.txt
n=2
sed -n "${n}p" f.txt
sed -n "$((n + 1)),\$p" f.txt
sed "${n}d" f.txt | tr '\n' ' '; echo
sed -i.bak "s/l3/L3/" f.txt
cat f.txt | tr '\n' ' '; echo
ls f.txt.bak >/dev/null && echo "backup made"
cd /; rm -rf "$d"

# === shell6__t18_grep_pattern_var ===
#!/bin/bash
printf 'abc\n-x-\nab\na-b\n' > pat.txt
pat='^a.*b$'
grep -c -- "$pat" pat.txt || true
opt='-v'
grep "$opt" -e 'a' pat.txt
grep -n -e '-x-' pat.txt
grep -q 'zzz' pat.txt; echo "rc=$?"
grep -E 'a(b|-)' pat.txt | wc -l | tr -d ' '

# === shell6__t19_read_pipe_ifs_group ===
#!/bin/bash
printf 'k=v\n' | { IFS== read -r k v; echo "$k->$v"; }
printf 'name: ann bob\n' | { read -r key rest; echo "[$key] [$rest]"; }
printf 'a:b:c\n' | IFS=: read -r p q r
echo "p=$p q=$q r=$r"
read -r first rest < <(printf 'one two three\n')
echo "$first | $rest"

# === shell6__t20_func_status_capture ===
#!/bin/bash
probe() {
  grep -q needle "$1" 2>/dev/null
  return $?
}
f() {
  grep x nosuch_zz 2>/dev/null
  return 2
}
out=$(f)
echo "rc=$? out=[$out]"
if probe /etc/hostname_nope; then echo "yes"; else echo "probe rc=$?"; fi
local_test() {
  local res
  res=$(printf 'abc' | tr a A) || echo "failed"
  echo "res=$res"
}
local_test

# === shell6__t21_heredoc_pipe_sed ===
#!/bin/bash
name="report"
count=3
cat <<EOF2 | sed 's/^/> /' | tr -s ' '
name: $name
count:   $count
total: $(( count * 2 ))
EOF2
sed -e "s/$name/R/" <<END
$name is $name
END

# === shell6__t22_printf_q_escape ===
#!/bin/bash
printf '%q\n' "a b" 'c$d' plain
s=$(printf '%q' "x y")
echo "s=$s"
printf '%s\n' "$s"
printf '[%5s][%-5s][%05d]\n' ab cd 42

# === shell6__t23_mapfile_herestring ===
#!/bin/bash
text=$'alpha\nbeta\n\ngamma'
mapfile -t lines <<< "$text"
echo "count=${#lines[@]}"
for l in "${lines[@]}"; do echo "<$l>"; done
d=$(mktemp -d); cd "$d" || exit 1
printf '3\n1\n2\n' > nums
mapfile -t sorted < <(sort -n nums)
echo "${sorted[*]}"
cd /; rm -rf "$d"

# === shell6__t24_uniq_count_pipeline ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
printf 'red\nblue\nred\ngreen\nred\nblue\n' > colors.txt
top=$(sort colors.txt | uniq -c | sort -rn | head -n 2)
echo "$top"
first=$(echo "$top" | head -n 1 | awk '{ print $2 }')
echo "first=$first"
if [ "$(sort -u colors.txt | wc -l)" -eq 3 ]; then echo "three colors"; fi
cd /; rm -rf "$d"

# === shell6__t25_cut_tr_chain_var ===
#!/bin/bash
rec='id=7;name=Ann Lee;tags=x,y'
name=$(echo "$rec" | cut -d';' -f2 | cut -d= -f2)
echo "name=[$name]"
tags=$(printf '%s' "$rec" | tr ';' '\n' | grep '^tags=' | cut -d= -f2 | tr ',' ' ')
echo "tags=[$tags]"
echo "$rec" | awk -F';' '{ split($2, kv, "="); print kv[1] ":" kv[2] }'

# === shell7__q01_num_arg_from_var ===
#!/bin/bash
n=3
printf '%s\n' "$n" | head -n "$n"
count=2
seq 1 10 | tail -n $count

# === shell7__q02_array_as_args ===
#!/bin/bash
files=(-l -a -d)
args=("one two" "three")
printf '[%s]\n' "${args[@]}"
printf '<%s>' "${files[@]}"; echo
printf '%s|' "${#files[@]}" "${args[0]}"; echo

# === shell7__q03_string_with_spaces_cmd ===
#!/bin/bash
msg="hello   big world"
echo $msg
echo "$msg"
printf '%s\n' $msg
printf '%s\n' "$msg" | wc -w

# === shell7__q04_redirect_to_var_target ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
out="result.txt"
echo "first" > "$out"
echo "second" >> "$out"
cat "$out"
err=err.log
ls nosuchfile_zz 2> "$err"
echo "errlines=$(wc -l < "$err" | tr -d ' ')"
cd /; rm -rf "$d"

# === shell7__q05_redirect_var_fd_dup ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
target=combined.txt
{ echo out; echo err >&2; } > "$target" 2>&1
sort "$target"
cd /; rm -rf "$d"

# === shell7__q06_pipe_in_func_capture ===
#!/bin/bash
list_names() {
  printf '%s\n' banana apple cherry | sort | head -n 2
}
result=$(list_names | tr '\n' ' ')
echo "result=[$result]"
count=$(list_names | wc -l)
echo "count=$((count * 10))"

# === shell7__q07_pipe_func_var_arg ===
#!/bin/bash
filter() {
  local pat=$1
  grep -- "$pat" | sed 's/^/> /'
}
text=$'alpha\nbeta\ngamma'
out=$(printf '%s\n' "$text" | filter a)
echo "$out"
pat="^b"
printf '%s\n' "$text" | filter "$pat"

# === shell7__q08_if_pipe_grep_q ===
#!/bin/bash
key=needle
data="hay needle stack
other line"
if printf '%s\n' "$data" | grep -q "$key"; then
  echo "found $key"
else
  echo "missing $key"
fi
if printf '%s\n' "$data" | grep -q zzz; then echo yes; else echo "no zzz"; fi

# === shell7__q09_if_cmd_pipe_status_fn ===
#!/bin/bash
check() {
  ls /nonexistent_dir_zz 2>/dev/null | grep -q .
}
if check; then echo "has entries"; else echo "empty or missing"; fi
if ! echo "abc" | grep -q b; then echo "no b"; else echo "has b"; fi

# === shell7__q10_while_read_counter_stdin ===
#!/bin/bash
total=0
blank=0
while IFS= read -r line; do
  if [ -z "$line" ]; then
    blank=$((blank + 1))
    continue
  fi
  total=$((total + ${#line}))
done <<< "$(printf 'abc\n\nhello\n\n')"
echo "total=$total blank=$blank"

# === shell7__q11_while_read_cmd_out_sum ===
#!/bin/bash
sum=0
count=0
printf '%s\n' 4 10 7 | while read -r v; do
  sum=$((sum + v))
  count=$((count + 1))
done
echo "sum=$sum count=$count"
d=$(mktemp -d); cd "$d" || exit 1
printf 'a 1\nb 22\nc 333\n' > data.txt
bytes=0
while read -r name size; do
  bytes=$((bytes + size))
  echo "$name:$size"
done < data.txt
echo "bytes=$bytes"
cd /; rm -rf "$d"

# === shell7__q12_file_test_var_path ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
mkdir -p "sub dir"
printf 'x' > "sub dir/file one.txt"
dir="sub dir"
f="$dir/file one.txt"
if [ -d "$dir" ]; then echo "dir ok"; fi
if [ -f "$f" ]; then echo "file ok size=$(wc -c < "$f" | tr -d ' ')"; fi
[[ -e "$dir/missing" ]] || echo "missing absent"
[ -s "$f" ] && echo "non-empty"
cd /; rm -rf "$d"

# === shell7__q13_cd_var_then_relative ===
#!/bin/bash
base=$(mktemp -d)
mkdir -p "$base/a b/c"
echo hi > "$base/a b/c/note.txt"
target="$base/a b"
cd "$target" || exit 1
cd c
pwd | sed "s|$base|BASE|"
cat note.txt
cd ../.. && pwd | sed "s|$base|BASE|"
rm -rf "$base"

# === shell7__q14_cd_var_fail_relative ===
#!/bin/bash
d=$(mktemp -d)
mkdir "$d/real"
touch "$d/real/marker"
dest="$d/real/nothere"
if cd "$dest" 2>/dev/null; then
  echo "entered"
else
  echo "cd failed"
fi
cd "$d/real" && ls
rm -rf "$d"

# === shell7__q15_cmd_var_with_args_string ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
printf 'a\nb\n' > in.txt
cmd="sort -r"
flags="-n"
$cmd in.txt
$cmd $flags in.txt
cd /; rm -rf "$d"

# === shell7__q16_numeric_var_in_head_tail ===
#!/bin/bash
lines=$(printf '%s\n' 1 2 3 4 5 6)
n=2
echo "$lines" | head -"$n"
echo "---"
echo "$lines" | tail -n +$((n + 3))

# === shell7__q17_out_var_subst_numbers ===
#!/bin/bash
width=6
printf "%0${width}d\n" 42
printf '%-*s|\n' "$width" ab
x=$(printf '%s' 007 | sed 's/^0*//')
echo "x=$x"
seq -s, 1 "$(echo 4)"

# === shell7__q18_fn_pipeline_status_capture ===
#!/bin/bash
count_errors() {
  grep -c ERROR "$1"
}
d=$(mktemp -d)
printf 'ERROR a\nok\nERROR b\n' > "$d/log"
n=$(count_errors "$d/log")
echo "errors=$n"
if errs=$(count_errors "$d/none" 2>/dev/null); then echo "ok $errs"; else echo "failed rc=$? errs=[$errs]"; fi
rm -rf "$d"

# === shell7__q19_redirect_in_loop_var_file ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
for i in 1 2 3; do
  f="part_$i.txt"
  printf 'line %s\n' "$i" > "$f"
done
for f in part_*.txt; do
  read -r first < "$f"
  echo "$f -> $first"
done
cat part_1.txt part_3.txt > "merged.txt"
wc -l < merged.txt
cd /; rm -rf "$d"

# === shell7__q20_wc_arith_with_fn_output ===
#!/bin/bash
nums() { printf '%s\n' 5 12 9; }
total=0
max=0
while read -r n; do
  total=$((total + n))
  (( n > max )) && max=$n
done < <(nums)
echo "total=$total max=$max"
avg=$(( total / $(nums | wc -l) ))
echo "avg=$avg"

# === shell7__q21_cmd_subst_in_arith_and_test ===
#!/bin/bash
if [ "$(printf 'abc' | wc -c)" -gt 2 ]; then echo "long"; fi
if (( $(printf '7\n' | head -1) > 5 )); then echo "big"; fi
limit=$(echo 3)
for i in $(seq 1 "$limit"); do echo "i=$i"; done

# === shell7__q22_tee_var_file_counter ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
logf="run.log"
written=0
for w in alpha beta gamma; do
  echo "$w" | tee -a "$logf" > /dev/null
  written=$((written + 1))
done
echo "written=$written lines=$(wc -l < "$logf" | tr -d ' ')"
cat "$logf" | while IFS= read -r l; do printf '%s;' "${l^^}"; done; echo
cd /; rm -rf "$d"

# === shell7__q23_cd_in_cmdsubst_scoped ===
#!/bin/bash
d=$(mktemp -d); mkdir "$d/inner dir"
start=$PWD
cd "$d" || exit 1
inner=$(cd "inner dir" && pwd | sed "s|$d|D|")
echo "inner=$inner"
echo "after=$(pwd | sed "s|$d|D|")"
cd "$start"; rm -rf "$d"

# === shell7__q24_cd_dash_var_path ===
#!/bin/bash
d=$(mktemp -d); mkdir "$d/x y" "$d/z"
src="$d/x y"
cd "$src" && cd "$d/z"
cd - >/dev/null && pwd | sed "s|$d|D|"
cd "$d" && cd "x y" && echo "in: $(basename "$PWD")"
cd /; rm -rf "$d"

# === shell7__q25_glob_in_var_dir_loop ===
#!/bin/bash
d=$(mktemp -d)
mkdir "$d/my docs"
printf 'a' > "$d/my docs/one.txt"
printf 'bb' > "$d/my docs/two.txt"
printf 'x' > "$d/my docs/skip.md"
dir="$d/my docs"
n=0
size=0
for f in "$dir"/*.txt; do
  n=$((n + 1))
  size=$((size + $(wc -c < "$f")))
  echo "file ${f##*/}"
done
echo "n=$n size=$size"
rm -rf "$d"

# === shell7__q26_wc_count_test_empty ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
: > empty.txt
printf 'one\ntwo\n' > two.txt
for f in empty.txt two.txt; do
  if [ "$(wc -l < "$f")" -eq 0 ]; then
    echo "$f: empty"
  elif [ "$(wc -l < "$f")" -gt 1 ]; then
    echo "$f: many"
  fi
done
cnt=$(grep -c . two.txt empty.txt 2>/dev/null | tail -n 1)
echo "cnt=$cnt"
cd /; rm -rf "$d"

# === shell7_min7__m1 ===
#!/bin/bash
echo "a=$(echo xyz | sed "s|x|Q|")"

# === shell7_min7__m2 ===
#!/bin/bash
echo "a=$(echo xyz | sed 's|x|Q|')"

# === shell7_min7__m3 ===
#!/bin/bash
echo "a=$(echo xyz | tr x Q)"

# === shell7_min7__m4 ===
#!/bin/bash
echo "a=$(echo xyz | sed "s/x/Q/")"

# === shell7_min7__m5 ===
#!/bin/bash
x="$(echo xyz | sed "s|x|Q|")"
echo "$x"

# === shell7_min7__m6 ===
#!/bin/bash
echo "$(echo "a|b")"

# === shell7_min7__m7 ===
#!/bin/bash
echo "$(echo "a;b")"

# === shell8__s01_strict_file_count ===
#!/bin/bash
set -euo pipefail
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
printf 'ERROR a\nINFO b\nERROR c\n' > app.log
errs=$(grep -c ERROR app.log)
echo "errors=$errs"
infos=$(grep -c INFO app.log || true)
echo "infos=$infos"
none=$(grep -c WARN app.log || true)
echo "warns=$none"

# === shell8__s02_array_cmdline_build ===
#!/bin/bash
args=()
args+=(-n)
verbose=1
if [ "$verbose" -eq 1 ]; then
  args+=(-v)
fi
args+=("two words" "x")
printf '<%s>\n' "${args[@]}"
echo "count=${#args[@]}"
printf '%s ' "${args[@]:1:2}"; echo

# === shell8__s03_xargs_I_braces ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
printf 'alpha\nbeta gamma\n' > list.txt
xargs -I{} echo "item: {}" < list.txt
xargs -I{} sh -c 'echo "len=${#1}" ' _ {} < list.txt
cat list.txt | xargs -I [] printf '[%s]\n' []
cd /; rm -rf "$d"

# === shell8__s04_find_exec_plus ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
mkdir sub
printf 'a\nb\n' > sub/one.txt
printf 'c\n' > two.txt
find . -type f -name '*.txt' -exec wc -l {} + | sort -k2
find . -type f -exec cat {} + | sort | tr '\n' ' '; echo
cd /; rm -rf "$d"

# === shell8__s05_sort_uniq_c_rn ===
#!/bin/bash
words="apple pear apple fig pear apple"
printf '%s\n' $words | sort | uniq -c | sort -rn
printf '%s\n' $words | sort | uniq -c | sort -rn | head -n 1 | awk '{print $2 "=" $1}'
printf '%s\n' $words | sort -u | wc -l

# === shell8__s06_awk_begin_end ===
#!/bin/bash
data='east 10 3
west 5 2
east 7 1'
printf '%s\n' "$data" | awk '
BEGIN { total = 0; print "start" }
{ sum[$1] += $2; cnt[$1]++; total += $3 }
END {
  for (k in sum) printf "%s avg=%.2f\n", k, sum[k] / cnt[k] | "sort"
  close("sort")
  print "total=" total
}'

# === shell8__s07_sed_range_regex ===
#!/bin/bash
cat > conf.txt <<'CONF'
[alpha]
x=1
[beta]
y=2
z=3
[gamma]
w=4
CONF
sed -n '/^\[beta\]/,/^\[gamma\]/p' conf.txt
sed -n '/y=/p' conf.txt
sed -n '/^\[/!p' conf.txt | tr '\n' ' '; echo
rm -f conf.txt

# === shell8__s08_grep_c_nomatch ===
#!/bin/bash
printf 'one\ntwo\nthree\n' > nums.txt
n=$(grep -c 'o' nums.txt)
echo "o-lines=$n"
m=$(grep -c 'zzz' nums.txt 2>/dev/null)
rc=$?
echo "zzz=$m rc=$rc"
grep -c -v 'o' nums.txt
rm -f nums.txt

# === shell8__s09_cut_fields_delim ===
#!/bin/bash
passwd='root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr:/usr/sbin/nologin
alice:x:1000:1000:Alice A:/home/alice:/bin/zsh'
printf '%s\n' "$passwd" | cut -d: -f1,7
printf '%s\n' "$passwd" | cut -d: -f5 | cut -c1-5
printf '%s\n' "$passwd" | cut -d: -f3-4 --output-delimiter=,

# === shell8__s10_paste_modes ===
#!/bin/bash
printf 'a\nb\nc\nd\n' > col.txt
paste -sd, col.txt
paste - - < col.txt
paste -d'|' col.txt <(printf '1\n2\n3\n4\n')
rm -f col.txt

# === shell8__s11_join_sorted ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
printf '1 alice\n2 bob\n3 carol\n' > names.txt
printf '2 90\n3 75\n4 60\n' > scores.txt
join names.txt scores.txt
echo "--- unpaired"
join -a1 names.txt scores.txt
join -v2 names.txt scores.txt
cd /; rm -rf "$d"

# === shell8__s12_comm_temp_files ===
#!/bin/bash
a=$(mktemp); b=$(mktemp)
printf '%s\n' apple banana cherry date > "$a"
printf '%s\n' banana date fig > "$b"
echo "only-first:"; comm -23 "$a" "$b"
echo "common:"; comm -12 "$a" "$b" | paste -sd' ' -
echo "only-second: $(comm -13 "$a" "$b" | wc -l | tr -d ' ')"
rm -f "$a" "$b"

# === shell8__s13_tr_squeeze ===
#!/bin/bash
s="  too    many   spaces  here "
echo "[$(printf '%s' "$s" | tr -s ' ')]"
printf 'aabbccdd\n' | tr -s 'a-c'
printf 'hello world\n' | tr 'a-z' 'A-Z' | tr -d 'O'
printf 'x\t\ty\n' | tr -s '\t' ' '

# === shell8__s14_fold_width ===
#!/bin/bash
text="the quick brown fox jumps over the lazy dog"
printf '%s\n' "$text" | fold -w 12
printf '%s\n' "$text" | fold -s -w 15
printf '%s\n' "$text" | fold -w 10 | wc -l

# === shell8__s15_column_table ===
#!/bin/bash
printf 'name size\nfoo 10\nbarbaz 2000\n' | column -t
printf 'a:b:c\nlonger:x:y\n' | column -t -s:

# === shell8__s16_pipe_stderr_amp ===
#!/bin/bash
{ echo out; echo err >&2; } |& sed 's/^/got: /' | sort
ls /nonexistent_zz |& cat | wc -l
bash -c 'echo e1 >&2; echo o1' |& tr a-z A-Z

# === shell8__s17_devnull_pipeline_fail ===
#!/bin/bash
out=$(ls /no/such/dir_zz 2>/dev/null | sort)
echo "out=[$out]"
ls /no/such/dir_zz 2>/dev/null || echo "ls failed"
cat /no/such/file_zz 2>/dev/null; echo "rc=$?"

# === shell8__s18_awk_fs_printf ===
#!/bin/bash
csv='id,name,price
1,widget,3.5
2,gadget,12
3,doohickey,0.25'
printf '%s\n' "$csv" | awk -F, 'NR > 1 { printf "%-10s %6.2f\n", $2, $3; s += $3 } END { printf "sum=%.2f\n", s }'
printf '%s\n' "$csv" | awk -F, -v min=1 'NR>1 && $3+0 > min { n++ } END { print n+0 }'

# === shell8__s19_xargs_sh_c_args ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
printf 'a b\nc\n' | xargs -n1 sh -c 'printf "<%s>\n" "$0"'
printf '1 2 3 4\n' | xargs -n 2 echo pair:
printf 'x\n' | xargs -t echo 2>/dev/null
cd /; rm -rf "$d"

# === shell8__s20_sed_n_linenum ===
#!/bin/bash
seq 1 12 > nums.txt
sed -n '3,5p' nums.txt | paste -sd+ - | bc 2>/dev/null || sed -n '3,5p' nums.txt | tr '\n' ' '; echo
sed -n '$p' nums.txt
sed -n '2~4p' nums.txt | tr '\n' ,; echo
sed -n -e '/^1$/{p;q}' nums.txt
rm -f nums.txt

# === shell8__s21_pipefail_grep_nomatch ===
#!/bin/bash
set -o pipefail
printf 'a\nb\n' > f.txt
if printf '%s\n' "$(cat f.txt)" | grep -q zz; then echo found; else echo "not found rc=$?"; fi
cnt=$(cat f.txt | grep zz | wc -l)
echo "cnt=$cnt"
cat f.txt | grep zz | wc -l; echo "st=${PIPESTATUS[*]}"
rm -f f.txt

# === shell8__s22_proc_subst_awk_file ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
printf 'k1 5\nk2 7\n' > left.txt
printf 'k1 x\nk3 y\n' > right.txt
awk 'NR==FNR { a[$1]=$2; next } ($1 in a) { print $1, a[$1], $2 }' left.txt right.txt
diff <(sort left.txt) <(sort right.txt) | grep -c '^[<>]'
cd /; rm -rf "$d"

# === shell8__s23_wc_cut_sum_loop ===
#!/bin/bash
total=0
for f in "$(printf 'a\nb\n')" "$(printf 'x\n')"; do
  n=$(printf '%s\n' "$f" | wc -l)
  total=$((total + n))
done
echo "total=$total"
printf '%s\n' 3 1 2 | sort -n | while IFS= read -r v; do printf '%d;' "$v"; done; echo

# === shell8__s24_strict_fn_dispatch_redir ===
#!/bin/bash
set -eu
log() { printf '%s\n' "$*" >> "$LOGFILE"; }
LOGFILE=$(mktemp)
run_step() {
  local name=$1; shift
  log "start $name"
  "$@" > /dev/null 2>&1 || { log "fail $name"; return 0; }
  log "ok $name"
}
run_step a true
run_step b false
run_step c ls /nonexistent_zz
sort "$LOGFILE" | uniq -c | sed 's/^ *//'
rm -f "$LOGFILE"

# === shell8__s25_sort_k_numeric_head ===
#!/bin/bash
printf '%s\n' 'bob 30 nyc' 'amy 25 sf' 'cat 30 la' 'dan 9 ny' > people.txt
sort -k2,2nr -k1,1 people.txt | head -n 3 | awk '{ printf "%s(%s) ", $1, $2 } END { print "" }'
sort -t' ' -k3 people.txt | cut -d' ' -f1 | paste -sd' ' -
rm -f people.txt

# === shell8_min__m1 ===
echo out |& cat

# === shell8_min__m3 ===
echo a |& tr a-z A-Z

# === shell8_min__m4 ===
echo e >&2 |& cat

# === shell8_min__m5 ===
{ echo out; } |& cat

# === shell8_min__ok ===
echo a 2>&1 | cat

# === shell9__a01_lastpipe_read ===
#!/bin/bash
shopt -s lastpipe
count=0
printf 'a\nb\nc\n' | while IFS= read -r line; do count=$((count+1)); done
echo "count=$count"
printf 'x y\n' | read first second
echo "first=[$first] second=[$second]"

# === shell9__a02_exec_stdout_procsubst ===
#!/bin/bash
exec > >(sed 's/^/LOG: /')
echo "one"
echo "two" >&2
printf 'three\n'

# === shell9__a03_group_read_file ===
#!/bin/bash
f=$(mktemp); trap 'rm -f "$f"' EXIT
printf 'first line\nsecond line\nthird\n' > "$f"
{ read -r a; read -r b; } < "$f"
echo "a=$a b=$b"
exec 0< "$f"
read -r c
echo "c=$c"

# === shell9__a04_read_remainder ===
#!/bin/bash
read a b rest <<< "x    y   z  w  "
echo "a=[$a] b=[$b] rest=[$rest]"
IFS=, read -ra parts <<< "p,,q,r,"
echo "n=${#parts[@]}"
for p in "${parts[@]}"; do printf '<%s>' "$p"; done; echo
echo "last=${parts[-1]}"

# === shell9__a05_sigpipe_yes_head ===
#!/bin/bash
set -o pipefail
yes | head -n 3
echo "rc=$?"
seq 1 5 | head -n 2 | cat
echo "rc2=${PIPESTATUS[*]}"

# === shell9__a06_redir_order ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
{ ls /no/such_q 2>&1 >out.txt; } 2>err.txt
echo "out:[$(cat out.txt)]"
echo "err-lines:$(wc -l < err.txt | tr -d ' ')"
cd /; rm -rf "$d"

# === shell9__a07_stderr_devstderr ===
#!/bin/bash
echo "to-stderr" > /dev/stderr
echo "to-stdout"
echo "via-fd2" >/dev/fd/2
printf 'fd3\n' 3>&1 >&2 1>&3 | cat

# === shell9__a08_close_fd ===
#!/bin/bash
exec 3>&1
{ echo "visible"; echo "hidden" >&- ; } 2>/dev/null
echo "after" >&3
exec 3>&-
echo "done"

# === shell9__a09_ansic_hex_escapes ===
#!/bin/bash
s=$'\x41\x42\103\t|\e[0m|'
printf '%s\n' "$s" | od -An -c | tr -s ' '
echo $'bell\a' | wc -c
printf '%s\n' $'it\'s' "a\\b"

# === shell9__a10_arith_bases ===
#!/bin/bash
echo $((0x1F)) $((010)) $((2#1011)) $((8#17)) $((036))
n=0xff
echo $((n + 1)) $((16#$(printf 'ff')))
printf '%d %i %o %x %X\n' 0x10 010 64 255 255

# === shell9__a11_printf_reuse_and_width ===
#!/bin/bash
printf '%s-%s\n' a b c d e
printf '[%-*d]\n' 5 42
printf '[%*s]\n' 6 abc
printf '%c%c%c\n' 72 105 33
printf '[%.3s]\n' abcdef
printf '%s\n'

# === shell9__a12_echo_e_c ===
#!/bin/bash
echo -e 'one\ttwo\nthree\c'
echo " <-- no newline above"
echo -ne 'a\x41\n'
echo -n "n-flag " && echo "x"
echo -- -dash-arg
printf -- '-n\n'

# === shell9__a13_nameref_local ===
#!/bin/bash
fill() { local -n ref=$1; ref=(alpha beta); ref+=(gamma); }
fill mylist
echo "n=${#mylist[@]} last=${mylist[-1]}"
setx() { local -n target=$1; target="$2"; }
setx out_var "hello world"
echo "out=[$out_var]"

# === shell9__a14_eval_redirect ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
target="result.log"
cmd="printf 'evaluated\n' > $target"
eval "$cmd"
cat "$target"
name=greeting; val=hi
eval "$name=\$val-there"
echo "$greeting"
eval "echo \${$name}"
cd /; rm -rf "$d"

# === shell9__a15_slurp_nul_find ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
mkdir -p 'dir one'
printf 'x' > 'dir one/a file.txt'
printf 'y' > 'b.txt'
content=$(cat 'dir one/a file.txt'; cat b.txt)
echo "content=$content"
IFS= read -r -d '' all < b.txt; echo "all=[$all]"
find . -name '*.txt' -print0 | sort -z | while IFS= read -r -d '' f; do echo "f=[$f]"; done
cd /; rm -rf "$d"

# === shell9__a16_dd_od_bytes ===
#!/bin/bash
printf 'ABCDEFGH' | dd bs=1 skip=2 count=3 2>/dev/null; echo
printf '\x00\x01\xff' | od -An -tx1 | tr -s ' '
printf 'hi' | od -An -c | tr -s ' '

# === shell9__a17_cat_dash_stdin ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
printf 'file-line\n' > f.txt
printf 'stdin-line\n' | cat f.txt - f.txt
printf 'piped\n' | cat -n - | sed 's/ *//'
cd /; rm -rf "$d"

# === shell9__a18_case_fallthrough_test ===
#!/bin/bash
classify() {
  case "$1" in
    [0-9]*) echo "digit" ;;&
    *[aA]*) echo "has-a" ;;&
    *) echo "other" ;;
  esac
}
classify 1a
classify xyz
classify A

# === shell9__a19_tty_and_ptr ===
#!/bin/bash
if [[ -t 0 ]]; then echo "tty"; else echo "notty"; fi
if read -t 0; then echo "readable"; else echo "nothing"; fi
[[ -t 1 ]] || echo "stdout-not-tty"

# === shell9__a20_prefix_and_transform ===
#!/bin/bash
MY_ALPHA=1; MY_BETA=2; OTHER=3
echo "${!MY_*}"
arr=(one "two words")
echo "${arr[*]@Q}"
v="hello"
echo "${v@U} ${v@u} ${v^}"
declare -p v | sed 's/declare -- //'

# === shell9__a21_group_pipe_sort_status ===
#!/bin/bash
set -o pipefail
{ echo b; echo a; false; } | sort
echo "rc=$?"
{ echo b; echo a; } | sort | head -1
echo "rc2=$?"

# === shell9__a22_cmdsubst_exit_in_sub ===
#!/bin/bash
out=$(echo partial; exit 3; echo never)
echo "rc=$? out=[$out]"
val=$(printf 'a\nb\n' | sed -n 2p)
echo "val=$val"
x=$(false) || echo "fallback"
echo "x=[$x]"

# === shell9__a23_command_builtin_p ===
#!/bin/bash
command -p printf 'pfx %s\n' ok
builtin echo "builtin-echo"
command echo "command-echo" | tr a-z A-Z
echo_fn() { echo "fn:$*"; }
command echo_fn 2>/dev/null || echo "no-fn-via-command"

# === shell9__a24_read_timeout_loop ===
#!/bin/bash
i=0
while read -r -t 1 line; do
  i=$((i+1)); echo "[$i] $line"
  [ "$line" = stop ] && break
done <<'IN'
go
stop
after
IN
echo "total=$i"

# === shell9__b01_named_fd_alloc ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
exec {out}>log.txt
echo "via named fd" >&$out
exec {out}>&-
cat log.txt
cd /; rm -rf "$d"

# === shell9__b02_select_menu_here ===
#!/bin/bash
select opt in apple banana cherry; do
  case $opt in
    banana) echo "picked banana ($REPLY)"; break ;;
    *) echo "other: [$REPLY]"; ;;
  esac
done <<< "1
2"
echo "end"

# === shell9__b03_read_n_chars ===
#!/bin/bash
read -r -n 3 first <<< "abcdef"
echo "first=$first"
IFS= read -r -n 2 two <<< "xy"
echo "two=$two"

# === shell9__b04_param_error_exit ===
#!/bin/bash
name=""
echo "before"
echo "${name:?name is required}" 2>/dev/null
echo "rc=$?"
echo "${other:-$(echo default-from-cmd)}"
set -u
echo "${undefined_var-unset-ok}"
echo "${undefined_var?must-be-set}" 2>/dev/null
echo "rc2=$?"

# === shell9__b05_append_both ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
echo first &> all.log
echo second &>> all.log
ls /no/such_dir_q &>> all.log
echo "lines=$(wc -l < all.log | tr -d ' ')"
grep -c second all.log
cd /; rm -rf "$d"

# === shell9__b06_read_prompt_devnull ===
#!/bin/bash
read -r -p "Enter name: " name < /dev/null
echo "name=[${name:-none}]"
read -r -p "Other: " other <<< "given"
echo "other=$other"

# === shell9__b07_printf_b_escapes ===
#!/bin/bash
printf '%b|%s\n' 'a\tb\nc' 'raw\tx'
printf '%b' 'no-newline'; echo
v='\x41\x42'
printf '%b\n' "$v"
printf '%q\n' "it's here" 'a$b' ''

# === shell9__b08_heredoc_dash_in_fn ===
#!/bin/bash
emit() {
	cat <<-EOT
		indented $1
		  keeps two
		EOT
}
text=$(emit one)
echo "$text" | sed -n '2p' | od -c | head -1 | tr -s ' '
echo "$text" | head -1

# === shell9__b09_here_multiline_var_loop ===
#!/bin/bash
rows=$'name=ann\nage=31\n\nname=bob\nage=27'
n=0
while IFS='=' read -r key val; do
  [[ -z $key ]] && { n=$((n+1)); continue; }
  printf '%s:%s;' "$key" "$val"
done <<< "$rows"
echo; echo "blank-seen=$n"

# === shell9__b10_trap_debug_free ===
#!/bin/bash
tmp=$(mktemp)
trap 'rm -f "$tmp"; echo "cleanup $?"' EXIT
echo data > "$tmp"
exec 4< "$tmp"
read -r -u 4 got
echo "got=$got"
exec 4<&-
exit 4

# === shell9__b11_printf_unicode_len ===
#!/bin/bash
s=abc
echo "${#s} ${s:1:1} ${s: -1}"
printf '%5s|%-5s|\n' ab cd
printf '%05.1f %+d %e\n' 3.14159 7 12345

# === shell9__b12_coproc_free_pipes ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
mkfifo pipe1
(printf 'through fifo\n' > pipe1) &
read -r msg < pipe1
wait
echo "msg=$msg"
cd /; rm -rf "$d"

# === shell9__b13_stdin_loop_consumes ===
#!/bin/bash
printf '1\n2\n3\n4\n' | {
  while read -r x; do
    if [ "$x" -eq 2 ]; then
      read -r y; echo "skipped-to=$y"
    fi
    echo "x=$x"
  done
}

# === shell9__b14_cat_multi_redir_tee ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
printf 'hello\n' | tee a.txt b.txt > /dev/null
printf 'more\n' | tee -a a.txt | wc -l
cat a.txt b.txt | sort | uniq -c | awk '{print $1, $2}'
cd /; rm -rf "$d"

# === shell9__b15_output_var_fd_array ===
#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
fds=()
for i in 1 2 3; do
  exec {fd}> "f$i.txt"
  fds+=("$fd")
done
for fd in "${fds[@]}"; do echo "to $fd" >&"$fd"; done
for fd in "${fds[@]}"; do exec {fd}>&-; done
cat f1.txt f2.txt f3.txt
cd /; rm -rf "$d"

# === shell9__m01_select_min ===
#!/bin/bash
select opt in apple banana; do
  echo "got $opt"
  break
done <<< "1"

# === shell9__m02_select_nohere ===
#!/bin/bash
select opt in apple banana; do
  echo "got $opt"
  break
done < /dev/null
echo end

# === shell9__m03_param_err_min ===
#!/bin/bash
name=""
echo "${name:?name is required}"

# === shell9__m04_param_err_set_var ===
#!/bin/bash
x=""
echo "${x:?}"

