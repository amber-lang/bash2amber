#!/usr/bin/env bash
# bash2amber test corpus: every "# === name ===" section below is a separate Bash
# script, converted on its own and compared with the same section in
# ../amber/strings.ab. The scripts were verified in a throwaway container to behave
# exactly like their converted Amber. Some of them touch the filesystem, so this
# file must never be run; the tests only compare the converter output.
exit 1

# === strings10__a01_csv_ifs_array_last ===
#!/bin/bash
line="alpha,beta,,gamma"
IFS=',' read -ra parts <<< "$line"
echo "count=${#parts[@]}"
echo "last=${parts[-1]}"
for p in "${parts[@]}"; do
  printf '[%s]\n' "$p"
done

# === strings10__a02_prefix_replace ===
#!/bin/bash
path="/usr/local/bin/tool"
echo "${path/#\/usr/\/opt}"
name="foo.tar.gz"
echo "${name/%.gz/.xz}"
echo "${name//./_}"

# === strings10__a03_word_count_pipeline ===
#!/bin/bash
text="the quick brown fox
jumps over the lazy dog"
words=$(echo "$text" | wc -w)
lines=$(printf '%s\n' "$text" | wc -l)
echo "words: $words"
echo "lines: $lines"

# === strings10__a04_regex_var_match ===
#!/bin/bash
re='^([a-z_]+)[[:space:]]*=[[:space:]]*(.*)$'
while IFS= read -r line; do
  if [[ $line =~ $re ]]; then
    echo "key=${BASH_REMATCH[1]} val=${BASH_REMATCH[2]}"
  else
    echo "skip: $line"
  fi
done <<'CONF'
name = demo
  bad line
path=/tmp/x y
CONF

# === strings10__a05_first_char_case ===
#!/bin/bash
s="hello world"
echo "${s^}"
echo "${s^^}"
t="HELLO"
echo "${t,}"
echo "${t,,}"

# === strings10__a06_numeric_validate_case ===
#!/bin/bash
check() {
  case "$1" in
    ''|*[!0-9]*) echo "'$1' not numeric" ;;
    *) echo "'$1' ok" ;;
  esac
}
check ""
check "123"
check "12a"
check "-5"

# === strings10__a07_awk_var_passing ===
#!/bin/bash
sep=":"
data="root:x:0:0
user:x:1000:1000
nobody:x:65534:65534"
echo "$data" | awk -F "$sep" -v min=1000 '$3 >= min { printf "%-8s %s\n", $1, $3 }'

# === strings10__a08_sed_line_range ===
#!/bin/bash
text=$'one\ntwo\nthree\nfour\nfive'
sed -n '2,4p' <<< "$text"
echo "---"
sed 's/^/> /' <<< "$text" | tail -n 2

# === strings10__a09_tr_strip_cr ===
#!/bin/bash
raw=$'line one\r\nline two\r\n'
clean=$(printf '%s' "$raw" | tr -d '\r')
printf '%s\n' "$clean" | while read -r l; do
  echo "<$l>"
done
echo "${#clean}"

# === strings10__a10_last_word_array ===
#!/bin/bash
sentence="  many   spaces  here  "
read -ra words <<< "$sentence"
echo "${#words[@]}: ${words[*]}"
echo "last: ${words[${#words[@]}-1]}"
echo "first: ${words[0]}"

# === strings10__a11_quoted_glob_words ===
#!/bin/bash
cd "$(mktemp -d)" || exit 1
touch a.txt b.txt
pattern="*.txt"
for f in $pattern; do echo "unquoted: $f"; done
for f in "$pattern"; do echo "quoted: $f"; done

# === strings10__a12_multiline_length ===
#!/bin/bash
msg="abc
defg"
echo "len=${#msg}"
echo "${msg:2:4}" | od -c | head -n 2
echo "tail=${msg: -3}"

# === strings10__a13_empty_trailing_newline_capture ===
#!/bin/bash
d=$(mktemp -d)
printf 'x\n\n\n' > "$d/f"
v=$(cat "$d/f")
echo "[$v]"
w=$(cat "$d/f"; echo .)
echo "[$w]"
echo "${#v}"
rm -rf "$d"

# === strings10__a14_readarray_process_sub ===
#!/bin/bash
readarray -t items < <(printf '%s\n' "pear" "apple" "fig")
sorted=$(printf '%s\n' "${items[@]}" | sort)
echo "$sorted"
echo "n=${#items[*]}"
echo "${items[1]^^}"

# === strings10__a15_string_equal_func_status ===
#!/bin/bash
same() { [ "$1" = "$2" ]; }
if same "abc" "abc"; then echo "yes1"; fi
if same "abc" "ABC"; then echo "yes2"; else echo "no2"; fi
same "x" "y"
echo "status=$?"

# === strings10__a16_printf_table_loop ===
#!/bin/bash
rows=("apple:1.5:3" "kiwi:0.25:12" "melon:3:1")
printf '%-8s|%6s|%4s\n' NAME PRICE QTY
for r in "${rows[@]}"; do
  IFS=: read -r n p q <<< "$r"
  printf '%-8s|%6.2f|%4d\n' "$n" "$p" "$q"
done

# === strings10__a17_substring_from_end ===
#!/bin/bash
f="report-final.pdf"
ext=${f##*.}
base=${f%.*}
echo "$base / $ext"
echo "${f:(-3)}"
echo "${f:0:6}"
echo "${f: -4:2}"

# === strings10__a18_var_regex_bang ===
#!/bin/bash
pat='^[A-Z]{3}-[0-9]+$'
for id in ABC-12 abc-12 XYZ-7; do
  if [[ $id =~ $pat ]]; then echo "valid $id"; else echo "invalid $id"; fi
done

# === strings10__a19_heredoc_var_concat_trailing ===
#!/bin/bash
name="World"
out=$(cat <<EOT
Hello, $name!
  Indented line
EOT
)
echo "$out" | cat -n
echo "len=${#out}"

# === strings10__a20_join_with_ifs_star ===
#!/bin/bash
items=(one two three)
(
  IFS=', '
  echo "joined: ${items[*]}"
)
IFS=-
echo "after: ${items[*]}"
unset IFS
echo "reset: ${items[*]}"

# === strings10__a21_grep_count_var ===
#!/bin/bash
log="ERROR disk
INFO ok
ERROR net
WARN slow"
n=$(grep -c '^ERROR' <<< "$log")
echo "errors=$n"
if grep -q WARN <<< "$log"; then echo "has warn"; fi
grep -v INFO <<< "$log" | while read -r l; do echo "kept: $l"; done

# === strings10__a22_ansi_colored_strip ===
#!/bin/bash
RED=$'\033[31m'
RESET=$'\033[0m'
msg="${RED}failed${RESET} step"
plain=${msg//$RED/}
plain=${plain//$RESET/}
echo "$plain"
echo "${#msg} ${#plain}"

# === strings10__a23_default_in_text_pipeline ===
#!/bin/bash
get_name() { echo "$1"; }
name=$(get_name "")
echo "name=${name:-anonymous}"
greeting="Hi ${name:+, $name}"
echo "$greeting"
echo "${undefined_var:-x}${undefined_var:+y}"

# === strings10__a24_cut_fields_loop ===
#!/bin/bash
data="id;name;score
1;ann;90
2;bob;75"
tail -n +2 <<< "$data" | while IFS=';' read -r id name score; do
  echo "$name:$score"
done
echo "$(cut -d';' -f2 <<< "$data" | head -n 1)"

# === strings2__t01_concat_loop ===
#!/bin/bash
build() {
  local out=""
  local i
  for i in a b c; do
    out+="[$i]"
    out+=-
  done
  echo "$out"
}
build
r=$(build)
echo "len=${#r}"

# === strings2__t02_loop_literal_concat ===
#!/bin/bash
fmt() {
  s="item"
  n=0
  while [ $n -lt 3 ]; do
    s="$s-$n"
    n=$((n+1))
  done
  echo "$s"
}
fmt
x=$(fmt)
echo "got: $x"

# === strings2__t03_capture_multiline ===
#!/bin/bash
gen() {
  printf 'line one\nline two\n\nline four\n'
}
text=$(gen)
echo "$text"
count=0
for w in $text; do count=$((count+1)); done
echo "words=$count"

# === strings2__t04_func_returns_text ===
#!/bin/bash
greet() {
  local who="$1"
  echo "Hello, $who!"
}
msg=$(greet "World")
echo "[$msg]"
upper=$(echo "$msg" | tr a-z A-Z)
echo "$upper"
nested=$(greet "$(greet inner)")
echo "$nested"

# === strings2__t05_heredoc_in_func ===
#!/bin/bash
show() {
  local name=$1 n=$2
  cat <<END
Name: $name
Count: $n
Sum: $((n * 2))
Cmd: $(echo nested)
END
}
show alice 4
show "bob smith" 10

# === strings2__t06_heredoc_quoted_delim ===
#!/bin/bash
v=VALUE
cat <<'RAW'
literal $v and $(echo no) and \n stays
back\slash "quotes" 'single'
RAW
cat <<"RAW2"
also $v \t
RAW2

# === strings2__t07_heredoc_loop_escapes ===
#!/bin/bash
for i in 1 2; do
  cat <<EOF2
row $i: \$HOME is not expanded, but $i is
path=\\tmp \"q\"
EOF2
done

# === strings2__t08_herestring_loop ===
#!/bin/bash
data="alpha beta
gamma"
for k in 1 2; do
  read -r first rest <<< "$data"
  echo "$k: first=$first rest=$rest"
done
x="with spaces  and tabs"
read -r a b c <<< "$x"
echo "a=$a b=$b c=${c:-empty}"

# === strings2__t09_printf_multi_args ===
#!/bin/bash
printf '%s|%d|%5s|%-10s|%05d\n' hi 42 right left 7
printf '%x %X %o\n' 255 255 64
printf '[%-8s][%8s]\n' abc abc
printf '%s\n' one two three
printf '%d-%d\n' 1 2 3

# === strings2__t10_printf_in_loop ===
#!/bin/bash
names=(apple banana kiwi)
for n in "${names[@]}"; do
  printf '%-10s:%3d\n' "$n" "${#n}"
done
total=0
for n in "${names[@]}"; do total=$((total + ${#n})); done
printf 'total=%04d\n' "$total"

# === strings2__t11_echo_dashes ===
#!/bin/bash
echo "-n is not a flag here: -n"
echo -- "--help"
v="-e"
echo "$v"
echo -E "keep\tbackslash"
echo "tabs	inside	here"
echo "trailing spaces   "
echo "[end]"

# === strings2__t12_special_values ===
#!/bin/bash
a='{braces}'
b='dollar $HOME'
c='back\slash'
d='star * and ?'
e='tilde ~ and "dq" and '"'"'sq'"'"
echo "$a"
echo "$b"
echo "$c"
echo "$d"
echo "$e"
echo $d
printf '%s\n' "$a" "$b" "$c" "$d" "$e"

# === strings2__t13_special_in_loop ===
#!/bin/bash
items=('x*y' 'a?b' '{1,2}' '$v' 'q"t' 'b\s')
for it in "${items[@]}"; do
  copy="$it"
  copy="<$copy>"
  echo "$copy"
done

# === strings2__t14_case_convert_func ===
#!/bin/bash
shout() {
  local s="$1"
  echo "${s^^}"
}
whisper() {
  local s="$1"
  echo "${s,,}"
}
first() {
  local s="$1"
  echo "${s^}"
}
shout "hello World"
whisper "HELLO World"
first "single"
x=$(shout "mixed Case")
echo "x=$x"

# === strings2__t15_trim_func ===
#!/bin/bash
trim() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  echo "$s"
}
t=$(trim "   padded text   ")
echo "[$t]"
for raw in "	tab	" "none" "  "; do
  echo "[$(trim "$raw")]"
done

# === strings2__t16_strcmp_brackets ===
#!/bin/bash
cmp() {
  local a="$1" b="$2"
  if [[ "$a" < "$b" ]]; then
    echo "$a < $b"
  elif [[ "$a" > "$b" ]]; then
    echo "$a > $b"
  else
    echo "$a == $b"
  fi
}
cmp apple banana
cmp zebra ant
cmp same same
cmp "" x
cmp B a

# === strings2__t17_strlen_check ===
#!/bin/bash
check() {
  local s="$1"
  if [ -z "$s" ]; then
    echo "empty"
  elif [ ${#s} -gt 5 ]; then
    echo "long:${#s}"
  else
    echo "short:${#s}"
  fi
}
check ""
check "abc"
check "abcdefgh"
check "  "

# === strings2__t18_substring_loop ===
#!/bin/bash
s="abcdef"
for ((i=0; i<${#s}; i++)); do
  printf '%s,' "${s:i:1}"
done
echo
rev=""
for ((i=${#s}-1; i>=0; i--)); do
  rev+="${s:i:1}"
done
echo "$rev"

# === strings2__t19_substring_func_count ===
#!/bin/bash
count_char() {
  local str="$1" ch="$2" n=0 i
  for ((i=0; i<${#str}; i++)); do
    [[ "${str:i:1}" == "$ch" ]] && n=$((n+1))
  done
  echo "$n"
}
count_char "banana" a
count_char "mississippi" s
count_char "" x

# === strings2__t20_text_pipeline_func ===
#!/bin/bash
words() {
  local text="$1"
  for w in $text; do
    echo "$w"
  done
}
sample="the quick  brown
fox"
words "$sample" | sort | uniq -c | sed 's/^ *//'
out=""
while IFS= read -r line; do
  out="$out<$line>"
done <<EOF2
one
two words
EOF2
echo "$out"

# === strings2__t21_quote_var_in_func ===
#!/bin/bash
wrap() {
  local v="$1"
  printf '%s\n' "\"$v\""
  printf '%s\n' '\'"$v"'\'
  echo "'$v'"
}
wrap 'a b'
wrap 'x\y'

# === strings2__t22_printf_char_pad_loop ===
#!/bin/bash
for row in 1 2 3; do
  line=""
  for ((c=1; c<=row; c++)); do
    line+="*"
  done
  printf '%-5s|%03d\n' "$line" "$row"
done

# === strings2_min__m01_echo_dash_e_var ===
#!/bin/bash
v=-e
echo "$v"

# === strings2_min__m02_heredoc_bs_dq ===
#!/bin/bash
cat <<EOF
path=\"q\"
EOF

# === strings2_min__m03_heredoc_bs_dq_loop ===
#!/bin/bash
for i in 1; do
cat <<EOF
\"q\"
EOF
done

# === strings2_min__m04_sq_bs_var_toplevel ===
#!/bin/bash
v=X
printf "%s\n" '\'"$v"'\'

# === strings2_min__m05_sq_bs_var_func ===
#!/bin/bash
wrap() {
  local v="$1"
  printf "%s\n" '\'"$v"'\'
}
wrap "a b"

# === strings2_min__m06_sq_bs_var_noprintf ===
#!/bin/bash
v="a b"
echo '\'"$v"'\'

# === strings2_min__m07_sq_bs_var_no_trailing_sq ===
#!/bin/bash
v=X
printf "%s\n" '\'"$v"

# === strings2_min__m08_sq_bs_var_trailing_lit ===
#!/bin/bash
v=X
printf "%s\n" '\'"$v"'x'

# === strings2_min__m09_sq_plain_var ===
#!/bin/bash
v=X
printf "%s\n" 'a'"$v"'a'

# === strings2_min__m10_sq_bs_alone ===
#!/bin/bash
echo '\'
echo done

# === strings2_min__m11_sq_bs_then_var ===
#!/bin/bash
v=X
echo '\'"$v"

# === strings2_min__m12_sq_bs_then_lit ===
#!/bin/bash
echo '\'x

# === strings2_min__m13_printf_sq_bs_var_sq_bs ===
#!/bin/bash
v=X
printf '%s\n' '\'"$v"'\'

# === strings2_min__m15_echo_sq_bs_var_sq_bs ===
#!/bin/bash
v=X
echo '\'"$v"'\'

# === strings3__r01_read_ifs_split ===
#!/bin/bash
line="alpha:beta:gamma:delta"
IFS=: read -r a b c <<< "$line"
echo "a=$a b=$b c=$c"

# === strings3__r02_read_rest ===
#!/bin/bash
read first rest <<< "one two   three four"
echo "[$first]"
echo "[$rest]"

# === strings3__r03_read_loop_here ===
#!/bin/bash
data="name=alice
age=30
city=paris"
while IFS='=' read -r key val; do
  echo "$key -> $val"
done <<< "$data"

# === strings3__r04_printf_width ===
#!/bin/bash
printf '%-10s|%5s|\n' apple pear
printf '%05d %x %o\n' 42 255 8
printf '%.3s|\n' abcdef
printf '%s %s\n' one two three four

# === strings3__r05_printf_float ===
#!/bin/bash
x=3.14159
printf '%.2f\n' "$x"
printf '%8.3f|\n' 2.5
printf '%e\n' 12345
printf '%%literal %s\n' ok

# === strings3__r06_ansic_escapes ===
#!/bin/bash
s=$'tab\there\nnewline \x41 \101 end'
echo "$s"
printf '%s\n' $'quote\'s'
echo ${#s}

# === strings3__r07_nested_quotes_subst ===
#!/bin/bash
name="world"
echo "outer $(echo "inner $name") done"
echo "$(printf '%s' "a b") c"
x="$(echo 'single "dq" inside')"
echo "$x"

# === strings3__r08_multiline_var ===
#!/bin/bash
text="line one
line two
line three"
echo "$text"
count=0
while IFS= read -r l; do
  count=$((count + 1))
  echo "$count: $l"
done <<< "$text"
echo "lines=$count"

# === strings3__r09_heredoc_vars_indent ===
#!/bin/bash
user=bob
n=3
cat <<-END
	Hello $user
	Count: $n
	Path: $HOME_NOT_SET_X
	END
echo done

# === strings3__r10_here_string_cmd ===
#!/bin/bash
words=$(printf 'b\na\nc\n')
sort <<< "$words"
wc -l <<< "$words"
tr 'a-z' 'A-Z' <<< "hello there"

# === strings3__r11_comparison_strings ===
#!/bin/bash
a="apple"
b="banana"
if [[ "$a" < "$b" ]]; then echo "a<b"; fi
if [[ "$b" > "$a" ]]; then echo "b>a"; fi
if [ "$a" = "apple" ] && [ "$b" != "apple" ]; then echo "eq ok"; fi
if [[ -z "" && -n "x" ]]; then echo "empty tests ok"; fi
if [[ "abc" == a* ]]; then echo "glob match"; fi
if [[ "abc" =~ ^a(b)c$ ]]; then echo "re ${BASH_REMATCH[1]}"; fi

# === strings3__r12_plus_default_spaces ===
#!/bin/bash
v="  padded  "
echo "[${v:+yes}]"
u=""
echo "[${u:+yes}]"
echo "[${u:-  spaced default  }]"
echo "[${v}]"

# === strings3__r13_replace_classes ===
#!/bin/bash
s="hello world 123"
echo "${s//[aeiou]/}"
echo "${s//[0-9]/#}"
echo "${s//o/0}"
echo "${s/l*/L}"

# === strings3__r14_strip_paths ===
#!/bin/bash
p="/usr/local/lib/libfoo.so.1.2"
echo "dir=${p%/*}"
echo "base=${p##*/}"
echo "noext=${p%.so*}"
echo "stem=${p%%.*}"
echo "tail=${p#*local/}"

# === strings3__r15_case_var ===
#!/bin/bash
w="mIxEd"
echo "${w^^}"
echo "${w,,}"
echo "${w^}"
echo "${w~~}"

# === strings3__r16_len_arr_str ===
#!/bin/bash
words=(one three seven)
s="${words[*]}"
echo "${#s}"
echo "${#words[@]} ${#words[1]}"
echo "${#words[@]}:${words[-1]}"

# === strings3__r17_concat_loop_join ===
#!/bin/bash
list=""
sep=""
for f in red green "dark blue"; do
  list="$list$sep$f"
  sep=", "
done
echo "$list"

# === strings3__r18_append_in_func ===
#!/bin/bash
buf=""
append() {
  buf+="$1"$'\n'
}
append "first"
append "second item"
printf '%s' "$buf"
echo "len=${#buf}"

# === strings3__r19_printf_v_reuse ===
#!/bin/bash
printf -v code '%03d-%s' 7 abc
echo "$code"
printf -v line '%*s' 5 x
echo "[$line]"

# === strings3__r20_quote_removal_var ===
#!/bin/bash
q='"quoted"'
echo $q
echo "$q"
eval "echo $q"
s="it's"
echo "$s"
printf '%s\n' "a'b" 'c"d'

# === strings3__r21_echo_escape_flag ===
#!/bin/bash
echo -e 'a\tb\nc'
echo -E 'x\ty'
echo -ne 'no newline'
echo
echo "tail"

# === strings3__r22_brace_in_string ===
#!/bin/bash
n=5
echo "${n}th item ${n}s"
echo "item-${n}-end"
echo "$n-$n"
p=pre
echo "${p}_fix ${p}x"

# === strings3__r23_substring_offsets_var ===
#!/bin/bash
s="0123456789"
for i in 0 4 8; do
  echo "${s:i:2}"
done
len=3
echo "${s: -len}"
echo "${s:2:len}"

# === strings3__r24_read_multi_default ===
#!/bin/bash
read a b c <<< "only"
echo "a=$a b=[$b] c=[$c]"
read x y <<< "p q r s t"
echo "x=$x y=$y"

# === strings3__r25_text_compare_case ===
#!/bin/bash
for s in Yes yes NO no maybe; do
  case "${s,,}" in
    yes|y) echo "$s: affirm" ;;
    no|n)  echo "$s: deny" ;;
    *)     echo "$s: unknown" ;;
  esac
done

# === strings3__r26_replace_slash_var ===
#!/bin/bash
p="a/b/c/d"
echo "${p//\//-}"
pat="/"
echo "${p//$pat/_}"
echo "${p//\//}"

# === strings3__r27_read_array_ifs ===
#!/bin/bash
IFS=',' read -ra parts <<< "x,,y,z,"
echo "${#parts[@]}"
for p in "${parts[@]}"; do echo "[$p]"; done

# === strings3__r28_printf_q_b ===
#!/bin/bash
printf '%b\n' 'a\tb\\n'
printf '%q\n' "hello world"
printf '%s|%s\n' "$(printf '%q' 'it works')" done

# === strings3__r29_err_expansion ===
#!/bin/bash
v=ok
echo "${v:?unset}"
echo "${w:-fallback}" "${v:+set}"
(echo "${w:?missing var}") 2>/dev/null
echo "rc=$?"

# === strings3__r30_multiline_continuation ===
#!/bin/bash
msg="first part \
second part"
echo "$msg"
s='no \
continuation'
echo "$s"
echo "a" \
  "b" \
  "c"

# === strings3__r31_case_glob_text ===
#!/bin/bash
f() {
  local s="$1"
  case "$s" in
    *.txt|*.md) echo "doc: $s" ;;
    [0-9]*) echo "num: $s" ;;
    "") echo "empty" ;;
    *) echo "other: $s" ;;
  esac
}
f "notes.md"
f "7up"
f ""
f "x y"

# === strings4__q01_capture_func_build ===
#!/bin/bash
build_row() {
  local out=""
  for w in "$@"; do
    out+="[$w]"
  done
  echo "$out"
}
r=$(build_row alpha beta gamma)
echo "row=$r"
echo "len=${#r}"

# === strings4__q02_capture_multiline_count ===
#!/bin/bash
gen() {
  local i
  for i in 1 2 3; do
    printf 'line %s\n' "$i"
  done
}
text=$(gen)
n=0
while IFS= read -r l; do
  n=$((n+1))
  echo "$n: $l"
done <<< "$text"
echo "total=$n"

# === strings4__q03_text_num_cond ===
#!/bin/bash
check() {
  local v="$1"
  if [[ "$v" == "10" ]]; then echo "str-ten"; fi
  if [ "$v" -eq 10 ] 2>/dev/null; then echo "num-ten"; fi
  if [[ "$v" > "9" ]]; then echo "gt9-lex"; else echo "le9-lex"; fi
  if (( v > 9 )); then echo "gt9-num"; fi
}
check 10
check 9

# === strings4__q04_herestring_read_loop ===
#!/bin/bash
data="name=ann
age=31
city=oslo"
while IFS='=' read -r key val; do
  case "$key" in
    name) echo "N:${val^^}" ;;
    age) echo "A:$((val+1))" ;;
    *) echo "other:$key:$val" ;;
  esac
done <<< "$data"

# === strings4__q05_read_herestring_func ===
#!/bin/bash
parse() {
  local a b rest
  read -r a b rest <<< "$1"
  echo "a=[$a] b=[$b] rest=[$rest]"
}
parse "one two three four"
parse "  solo  "
parse ""

# === strings4__q06_printf_arr_repeat ===
#!/bin/bash
items=(apple banana cherry)
printf '%s\n' "${items[@]}"
printf '%s-' "${items[@]}"; echo
printf '[%s]' "${items[@]}" "${items[0]}"; echo
printf '%s %s\n' "${items[@]}"

# === strings4__q07_case_conv_array ===
#!/bin/bash
arr=(alpha Beta gamma)
up=("${arr[@]^^}")
echo "${up[@]}"
echo "${arr[@]^}"
echo "${arr[@],,}"
echo "${arr[0]^^}"

# === strings4__q08_replace_array ===
#!/bin/bash
files=(a.txt b.log c.txt)
echo "${files[@]/txt/md}"
echo "${files[@]//./_}"
echo "${files[@]/#/dir/}"
echo "${files[@]/%/.bak}"

# === strings4__q09_quote_op_Q ===
#!/bin/bash
v="it's a \"test\""
echo "${v@Q}"
x="tab	here"
printf '%s\n' "${x@E}"
echo "${v@U}"
echo "${v@L}"

# === strings4__q10_quote_op_array ===
#!/bin/bash
arr=("one two" three)
echo "${arr[@]@Q}"
echo "${arr[0]@Q}"
declare -p arr >/dev/null && echo "ok"

# === strings4__q11_local_shadow_text ===
#!/bin/bash
name="global"
inner() {
  local name="inner"
  echo "inner sees $name"
  outer2
}
outer2() {
  echo "outer2 sees $name"
}
outer() {
  local name="outer"
  inner
  echo "outer after inner: $name"
}
outer
echo "global: $name"

# === strings4__q12_local_text_nested ===
#!/bin/bash
f2() { local s="deep"; echo "f2:$s"; }
f1() { local s="mid"; f2; echo "f1:$s"; }
s="top"
f1
echo "top:$s"

# === strings4__q13_multiline_newline_acc ===
#!/bin/bash
acc=""
for w in red green blue; do
  acc+="$w"$'\n'
done
acc+=$'end\tmark\n'
printf '%s' "$acc"
echo "---"
echo "${#acc}"
lines=$(printf '%s' "$acc" | wc -l)
echo "lines=$lines"

# === strings4__q14_ifs_split_func ===
#!/bin/bash
split_on() {
  local IFS="$1"
  local -a parts
  read -ra parts <<< "$2"
  local p
  for p in "${parts[@]}"; do echo "<$p>"; done
}
split_on ":" "a:b::c"
split_on "," "x,y"
echo "after: [${IFS@Q}]"

# === strings4__q15_ifs_func_word_split ===
#!/bin/bash
words="one,two,three"
show() {
  local IFS=,
  set -- $1
  echo "count=$#"
  echo "2nd=$2"
}
show "$words"
IFS=" " 
show "$words"

# === strings4__q16_while_str_cmp ===
#!/bin/bash
s="abc"
i=0
while [[ "$s" != "abcd" && $i -lt 3 ]]; do
  echo "iter $i s=$s"
  s+="d"
  i=$((i+1))
done
echo "final=$s"

# === strings4__q17_while_str_test ===
#!/bin/bash
q="go"
n=0
while [ "$q" = "go" ]; do
  n=$((n+1))
  if [ $n -ge 2 ]; then q="stop"; fi
done
echo "n=$n q=$q"

# === strings4__q18_while_str_lt ===
#!/bin/bash
a=apple
b=banana
i=0
while [[ $a < $b && $i -lt 4 ]]; do
  echo "$a < $b"
  a=${a}z
  b=${b:0:2}
  i=$((i+1))
done
echo "done $a $b"

# === strings4__q19_printf_v_arr_func ===
#!/bin/bash
fmt_list() {
  local -a out=()
  local x
  for x in "$@"; do
    printf -v line '%-6s|' "$x"
    out+=("$line")
  done
  printf '%s\n' "${out[@]}"
}
fmt_list ab cde

# === strings4__q20_replace_in_loop_text ===
#!/bin/bash
tpl="Hello NAME, you are AGE"
for pair in "NAME:Ann" "AGE:30"; do
  key=${pair%%:*}
  val=${pair#*:}
  tpl=${tpl/$key/$val}
done
echo "$tpl"
s="a.b.c"
echo "${s//./-}"
echo "${s//\./+}"

# === strings4__q21_substring_arr_elems ===
#!/bin/bash
words=(strawberry kiwi)
for w in "${words[@]}"; do
  echo "${w:0:3}|${w: -2}|${#w}"
done
echo "${words[@]:1}"

# === strings4__q22_text_default_in_func ===
#!/bin/bash
greet() {
  local who="${1:-world}" suffix="${2:+!}"
  printf 'hi %s%s\n' "$who" "$suffix"
  echo "${3-unset}"
}
x=$(greet)
echo "[$x]"
y=$(greet bob yes)
echo "[$y]"

# === strings4__q23_printf_pad_rep ===
#!/bin/bash
w=12
printf '%*s\n' "$w" "right"
printf '%-*s|\n' 8 "left"
printf '%s\n' "$(printf '=%.0s' {1..10})"

# === strings4__q24_read_ifs_loop_cmp ===
#!/bin/bash
rows="x 1
y 22
z 333"
count=0
while read -r name num; do
  if [[ ${#num} -gt 1 && $name != "y" ]]; then
    echo "long $name $num"
  elif [ "$num" = "1" ]; then
    echo "one $name"
  fi
  count=$((count + 1))
done <<< "$rows"
echo "count=$count"

# === strings4_min__m1 ===
#!/bin/bash
f() {
  local IFS=":"
  read -ra parts <<< "$1"
  echo "${#parts[@]}"
}
f "a:b:c"

# === strings4_min__m2 ===
#!/bin/bash
IFS=":"
read -ra parts <<< "a:b:c"
echo "${#parts[@]}"

# === strings4_min__m3 ===
#!/bin/bash
f() {
  local -a parts
  IFS=":" read -ra parts <<< "$1"
  echo "${#parts[@]}"
}
f "a:b:c"

# === strings4_min__m4 ===
#!/bin/bash
f() {
  local IFS=":"
  local -a parts
  read -ra parts <<< "$1"
  for p in "${parts[@]}"; do echo "<$p>"; done
}
f "a:b:c"

# === strings4_min__m5 ===
#!/bin/bash
f() {
  local IFS=":"
  local p
  for p in $1; do echo "<$p>"; done
}
f "a:b:c"

# === strings4_min__m6 ===
#!/bin/bash
f() {
  local -a parts
  read -ra parts <<< "$1"
  echo "${#parts[@]}"
}
f "a b c"

# === strings4_min__n2 ===
#!/bin/bash
split_on() {
  local IFS="$1"
  read -ra parts <<< "$2"
  echo "${#parts[@]}"
}
split_on ":" "a:b:c"
echo done

# === strings4_min__n3 ===
#!/bin/bash
f() {
  local IFS=":"
  read -ra parts <<< "$2"
  echo "${#parts[@]}"
}
f x "a:b:c"

# === strings4_min__n4 ===
#!/bin/bash
f() {
  local IFS="$1"
  echo "[$IFS]"
  local -a parts
  read -ra parts <<< "$2"
  echo "${#parts[@]}"
}
f ":" "a:b:c"

# === strings4_min__n5 ===
#!/bin/bash
f() {
  local sep="$1"
  local IFS="$sep"
  read -ra parts <<< "$2"
  echo "${#parts[@]}"
}
f ":" "a:b:c"

# === strings4_min__p1 ===
#!/bin/bash
f() {
  local name="$1"
  echo "[$2]"
  echo "$name"
}
f "ann" "bob"

# === strings4_min__p2 ===
#!/bin/bash
f() {
  local PATH="$1"
  echo "$2"
  echo "${#PATH}"
}
f "/x/y" "bob"

# === strings5__u01_loop_build_pass ===
#!/bin/bash
out=""
for w in alpha beta "gamma delta"; do
  out="$out[$w]"
done
show() { echo "got: $1"; }
show "$out"

# === strings5__u02_special_through_args ===
#!/bin/bash
show() { printf '%s\n' "$1" "$2"; }
a='$HOME {x} \back "q" *star*'
show "$a" 'tab	here'
b="new
line"
show "$b" "end"

# === strings5__u03_special_array ===
#!/bin/bash
arr=('$x' '{a,b}' 'back\slash' '"dq"' '*' 'sp ace')
for item in "${arr[@]}"; do
  echo "[$item]"
done
echo "${#arr[2]} ${arr[4]}"

# === strings5__u04_herestring_special ===
#!/bin/bash
msg='costs $5 & {braces}'
read -r first rest <<< "$msg"
echo "first=$first"
echo "rest=$rest"
cat <<< "$msg"

# === strings5__u05_cmdsubst_special ===
#!/bin/bash
v=$(printf 'a\tb\\c $d "e"\n')
echo "$v"
printf '%s|\n' "$v"
n=$(echo '*.txt')
echo "$n"

# === strings5__u06_interp_all_kinds ===
#!/bin/bash
name=World
arr=(x y z)
declare -A m=([k]=val)
set -- one two
echo "hi $name! ${name:-d} ${#name} ${arr[1]} ${arr[@]} ${m[k]} $1 $# ${name^^}"
echo "end: ${name%ld} ${name/Wor/Ba} ${undefined-fallback} $((2+3)) $(echo sub)"

# === strings5__u07_interp_positional_at ===
#!/bin/bash
set -- "a b" c "d  e"
echo "args: $*"
echo "count: $#"
for x in "$@"; do echo "<$x>"; done
echo "joined: ${*}|${@:2}|${@:1:1}"

# === strings5__u08_compare_sort_strings ===
#!/bin/bash
words=(pear Apple banana apple Cherry)
sorted=$(printf '%s\n' "${words[@]}" | sort)
echo "$sorted"
if [[ "apple" < "banana" ]]; then echo "lt ok"; fi
if [ "Zed" \> "apple" ]; then echo "gt ok"; else echo "gt no"; fi
x="abc"; y="abd"
[[ $x < $y ]] && echo "xy" || echo "not"

# === strings5__u09_case_insens_match ===
#!/bin/bash
shopt -s nocasematch
for s in Hello HELLO hElLo world; do
  case "$s" in
    hello) echo "$s matches" ;;
    *) echo "$s no" ;;
  esac
done
if [[ "FOO.txt" == *.TXT ]]; then echo yes; fi

# === strings5__u10_printf_b_escapes ===
#!/bin/bash
s='a\tb\nc\\d'
printf '%b\n' "$s"
printf '%s\n' "$s"
printf '%b|%b\n' 'x\x41y' '\101'

# === strings5__u11_printf_c_width ===
#!/bin/bash
printf '%c%c%c\n' 65 66 67
printf '%c\n' Hello
printf '[%-10s|]\n' abc
printf '[%10s|]\n' abc
printf '[%-5s|%5s|]\n' "a b" "$HOME_X"

# === strings5__u12_printf_loop_table ===
#!/bin/bash
rows=("name:alice" "role:admin" "empty:")
for r in "${rows[@]}"; do
  key=${r%%:*}
  val=${r#*:}
  printf '%-8s|%-6s|\n' "$key" "${val:-none}"
done

# === strings5__u13_trim_idioms ===
#!/bin/bash
trim() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf '%s' "$s"
}
t=$(trim "   hello world  ")
echo "[$t]"
t2=$(trim $'\t x \t')
echo "[$t2]"

# === strings5__u14_trim_loop_lines ===
#!/bin/bash
text=$'  one  \n\ttwo\t\n three'
while IFS= read -r line; do
  line="${line#"${line%%[![:space:]]*}"}"
  line="${line%"${line##*[![:space:]]}"}"
  echo "<$line>"
done <<< "$text"

# === strings5__u15_build_passed_func ===
#!/bin/bash
add_line() { local -n buf=$1; buf+="$2"$'\n'; }
report=""
add_line report "first"
add_line report "second item"
printf '%s' "$report"
echo "len=${#report}"

# === strings5__u16_nested_quotes_subst ===
#!/bin/bash
x="inner \"q\" and \$lit"
echo "outer: $(echo "$x" | sed 's/inner/INNER/')"
y=$(printf '%s' "a'b")
echo "$y"
echo "$(echo "nested $(echo "deep $x")")"

# === strings5__u17_star_in_string_ops ===
#!/bin/bash
p='*.sh'
s='a*b*c'
echo "${s//\*/-}"
echo "${s//\*/}"
echo "${p}" "$p"
case "x*y" in *'*'*) echo star ;; esac
echo "${s#*\*}" "${s%\*c}"

# === strings5__u18_newline_tab_vars ===
#!/bin/bash
nl=$'\n'
tb=$'\t'
s="a${nl}b${tb}c"
echo "$s" | od -c | head -2
echo "lines: $(printf '%s' "$s" | wc -l)"
IFS=$'\n' read -r -d '' -a parts <<< "$s"
echo "${#parts[@]}"

# === strings5__u19_quote_removal_expansions ===
#!/bin/bash
v='a b'
set -- $v
echo "$#"
w='"quoted"'
echo $w
echo "$w"
q="it's"
echo ${q}
printf '%s\n' ${q/\'/}

# === strings5__u20_text_func_return_ops ===
#!/bin/bash
upper() { local s=$1; echo "${s^^}"; }
lower() { local s=$1; echo "${s,,}"; }
greet() { echo "Hello, $(upper "$1") and $(lower "$2")!"; }
greet "Bob" "ALICE"
r=$(greet "x" "Y")
echo "$r" | tr 'a-z' 'A-Z'

# === strings5__u21_ifs_join_text ===
#!/bin/bash
items=(a "b c" d)
IFS=,
joined="${items[*]}"
unset IFS
echo "$joined"
echo "${items[*]:0:2}"
s="x:y::z"
IFS=: read -r -a f <<< "$s"
echo "${#f[@]} [${f[2]}]"

# === strings5__u22_accum_escape_heredoc ===
#!/bin/bash
buf=""
for name in "A" 'B$' "C\\D"; do
  buf+=$(printf '%s=%q;' "$name" "$name")
done
echo "$buf"
cat <<EOT
result: $buf
literal: \$buf
EOT

# === strings5__u23_sprintf_padding_loop ===
#!/bin/bash
line=""
for i in 1 2 3; do
  pad=$(printf '%-*s' $((i*2)) "x")
  line="$line$pad|"
done
echo "$line"
printf -v row '%5.2s|' "hello"
echo "$row"

# === strings5__u24_string_compare_case_func ===
#!/bin/bash
is_yes() {
  case "${1,,}" in
    y|yes|true) return 0 ;;
    *) return 1 ;;
  esac
}
for a in YES n True maybe; do
  if is_yes "$a"; then echo "$a: yes"; else echo "$a: no"; fi
done

# === strings5__v01_printf_q_roundtrip ===
#!/bin/bash
s='it'"'"'s $a "b" `c`'
q=$(printf '%q' "$s")
echo "$q"
eval "back=$q"
echo "$back"

# === strings5__v02_printf_fmt_from_var ===
#!/bin/bash
fmt='%s is %d%%\n'
printf "$fmt" pct 42
printf "$fmt" "rate" 7

# === strings5__v03_default_braces_text ===
#!/bin/bash
unset x
echo "${x:-a}b}"
echo "${x:-{}}"
y=""
echo "${y:-'quoted default'}"
echo "${x:+alt}|${y-none}|"

# === strings5__v04_offsets_negative ===
#!/bin/bash
s="hello world"
echo "${s: -5}"
echo "${s:0:-6}"
echo "${s: -5:3}"
t=abc
echo "${t:1}${t:(-1)}"

# === strings5__v05_pattern_quoted_compare ===
#!/bin/bash
s='a*'
if [[ $s == "a*" ]]; then echo quoted-literal; fi
if [[ abc == "$s" ]]; then echo bad; else echo ok-no; fi
if [[ abc == a* ]]; then echo glob-yes; fi
p='a?c'
[[ abc == $p ]] && echo var-glob || echo var-nomatch
[[ abc == "$p" ]] && echo quoted-glob || echo quoted-nomatch

# === strings5__v06_array_pattern_ops ===
#!/bin/bash
fruits=(apple banana cherry)
echo "${fruits[@]/#/pre-}"
echo "${fruits[@]/%/.txt}"
echo "${fruits[@]//a/A}"
echo "${fruits[@]^}"
printf '%s,' "${fruits[@]:1}"; echo

# === strings5__v07_first_char_case ===
#!/bin/bash
w="hELLO wORLD"
echo "${w^}"
echo "${w^^[aeiou]}"
echo "${w,}"
echo "${w~~}"

# === strings5__v08_heredoc_in_cmdsubst ===
#!/bin/bash
name="box"
block="$(cat <<EOF2
Name: $name
  indented \$literal
EOF2
)"
echo "$block"
echo "lines=$(printf '%s\n' "$block" | wc -l)"

# === strings5__v09_multiline_acc_func ===
#!/bin/bash
emit() {
  local prefix=$1; shift
  local item
  for item in "$@"; do
    printf '%s%s\n' "$prefix" "$item"
  done
}
out=$(emit "- " "one" "two words" '$three')
echo "$out"
count=$(echo "$out" | grep -c .)
echo "count=$count"

# === strings5__v10_vowel_strip ===
#!/bin/bash
s="Programming Language"
echo "${s//[aeiouAEIOU]/}"
echo "${s//[[:space:]]/_}"
echo "${s//[^a-z]/}"
echo "${s//g/G}" "${s//[gr]/}"

# === strings5__v11_string_building_fmt ===
#!/bin/bash
acc=""
add() { acc+="$(printf '%03d' "$1")"; [[ -n $2 ]] && acc+="$2"; }
add 7 ,
add 42 ,
add 100
echo "$acc"
echo "${acc//,/;}"

# === strings5__v12_echo_special_vars ===
#!/bin/bash
s="a\nb"
echo "$s"
echo -e "$s"
echo -e 'x\ty'
echo -n "no-nl" ; echo "|"
echo -- "-dash"

# === strings5__v13_read_split_quotes ===
#!/bin/bash
line='one "two three" four\ five'
eval "set -- $line"
for a in "$@"; do echo "<$a>"; done
read -r a b c <<< "$line"
echo "$a|$b|$c"

# === strings5__v14_case_fallthrough_text ===
#!/bin/bash
classify() {
  case "$1" in
    [0-9]*) echo "starts-digit" ;;
    *[[:upper:]]*) echo "has-upper" ;;
    "") echo "empty" ;;
    *\ *) echo "has-space" ;;
    *) echo "other:$1" ;;
  esac
}
for v in 9lives ABC "" "a b" plain; do classify "$v"; done

# === strings5__v15_length_and_unicode_ascii ===
#!/bin/bash
s="tab	and \"q\""
echo ${#s}
n=${#s}
echo "n=$n last=${s:n-1}"
e=""
echo "${#e} [${e:0:3}]"

# === strings5__v16_ansi_c_and_printf_mix ===
#!/bin/bash
s=$'bell\there\x21 \101\\'
printf '%s|\n' "$s"
printf '%q\n' "$s"
printf '%s\n' $'a\\nb'

# === strings5__v17_quote_op_at ===
#!/bin/bash
v="x y'z"
echo "${v@Q}"
echo "${v@U}"
echo "${v@u}"

# === strings5__v18_concat_mixed_quotes ===
#!/bin/bash
a=foo
s='single'"double $a"\ esc$'\x41'"$(echo cmd)"
echo "$s"
t=pre"fix"-"${a}"'-post'
echo "$t"
echo "$a""$a"'$a'

# === strings5__v19_ifs_newline_array ===
#!/bin/bash
data=$'x y\nz  w\n\nq'
arr=( $data )
echo "${#arr[@]}"
echo "${arr[*]}"
readarray -t lines <<< "$data"
echo "${#lines[@]} [${lines[2]}]"

# === strings5__v20_string_in_assoc ===
#!/bin/bash
declare -A env
env[path with spaces]="/usr/bin:/bin"
env['key*']='star $x'
for k in "${!env[@]}"; do
  printf '%s => %s\n' "$k" "${env[$k]}" | sort
done | sort
echo "${env[key*]}"

# === strings5__v21_str_eq_numeric_text ===
#!/bin/bash
a="10"; b="9"
[[ $a > $b ]] && echo strgt || echo strle
[ "$a" -gt "$b" ] && echo numgt
[[ "1e3" == 1000 ]] || echo notsame
[[ -z "" && -n "x" ]] && echo zn

# === strings5__w01_ansi_q_escape ===
#!/bin/bash
s=$'x\\y\tz'
printf '%s|\n' "$s"
echo "$s"

# === strings5__w02_ansi_quote_in_func ===
#!/bin/bash
show() { printf '[%s]\n' "$1"; }
show $'it\'s'
show $'a\x41\101\e[0m' | od -c | head -1

# === strings5__w03_ansi_c_in_var_concat ===
#!/bin/bash
nl=$'\n'
s="one${nl}two"
printf '%s\n' "$s"

# === strings5__w04_ansi_dollar_cmd ===
#!/bin/bash
x=$'dollar\x24sign'
echo "$x"
y=$'brace\x7bx\x7d'
echo "$y"

# === strings5__x01_pattern_ansi_tab ===
#!/bin/bash
s=$'col1\tcol2\tcol3'
echo "${s//$'\t'/ | }"
echo "${s%%$'\t'*}"
first=$'head\nbody'
echo "${first%%$'\n'*}"

# === strings5__x02_replace_dollar_backslash ===
#!/bin/bash
s='C:\dir\$x'
echo "${s//\\/\/}"
echo "${s//\$/D}"
t='a$b'
echo "${t//\$/\$\$}"

# === strings5__x03_dash_text_test ===
#!/bin/bash
for x in -n -e "" "--" "a=b"; do
  if [ "$x" = "-n" ]; then echo "is-n"
  elif [ "$x" != "" ]; then echo "other:$x"
  else echo "empty"; fi
done
test "x" != "" && echo ne

# === strings5__x04_case_var_pattern ===
#!/bin/bash
pat='foo*'
for s in foobar bar "foo*"; do
  case $s in
    "$pat") echo "literal:$s" ;;
    $pat) echo "glob:$s" ;;
  esac
done

# === strings5__x05_default_cmd_subst ===
#!/bin/bash
unset v
echo "${v:-$(echo fallback text)}"
w=""
echo "${w:-"quoted $(printf '%s' 'x')"}"

# === strings5__x07_text_plus_equals_cond ===
#!/bin/bash
list=""
for n in 1 2 3; do
  if [[ -z $list ]]; then list="$n"; else list+=", $n"; fi
done
echo "$list"
if [[ $list == *"2"* ]]; then echo "has 2"; fi
echo "${list//[^0-9]/}"

# === strings5__x08_tr_in_subst_parens ===
#!/bin/bash
up=$(echo "mixed Case (text)" | tr '[:lower:]' '[:upper:]')
echo "$up"
x=$(echo "a-b_c" | tr -d '_-')
echo "$x"
echo "$(echo "$x" | tr 'a-c' 'A-C')"

# === strings5__x09_brace_text_expand ===
#!/bin/bash
p=pre
echo {a,b}$p
echo "{a,b}$p"
echo ${p}{1..3}
x='{x,y}'
echo $x

# === strings5__x10_read_backslash_text ===
#!/bin/bash
read line <<< 'a\tb \\ end'
echo "$line"
read -r line <<< 'a\tb \\ end'
echo "$line"
printf '%s\n' "${line//\\/SL}"

# === strings5__y01_printf_b_stop_c ===
#!/bin/bash
printf '%b' 'one\ntwo\c'
printf 'after\n'
printf '%b\n' 'a\0101b'

# === strings5__y02_star_join_ifs ===
#!/bin/bash
f() { IFS='|'; echo "$*"; }
f "a b" c
g() { local IFS=-; echo "$*" "$@"; }
g x "y z"

# === strings5__y03_printf_v_loop_text ===
#!/bin/bash
for w in foo "bar baz"; do
  printf -v tmp '<%s>' "$w"
  out+=$tmp
done
echo "$out"
printf '%s\n' "${out@Q}"

# === strings5__y04_var_prefix_names ===
#!/bin/bash
name_a=1; name_b=2; other=3
for v in "${!name_@}"; do echo "$v=${!v}"; done
echo "${!name_*}"

# === strings5__y05_substr_loop_reverse ===
#!/bin/bash
rev() {
  local s=$1 out="" i
  for ((i=${#s}-1; i>=0; i--)); do out+=${s:i:1}; done
  printf '%s' "$out"
}
rev "ab c\$d"; echo
r=$(rev "xyz"); echo "$r"

# === strings5__y06_append_uninit_in_loop ===
#!/bin/bash
for w in a b c; do
  out+=$w
done
echo "$out"

# === strings5__y07_append_uninit_in_loop_printf ===
#!/bin/bash
for w in a b; do
  printf -v tmp '<%s>' "$w"
  out+=$tmp
done
echo "$out"

# === strings5__y08_append_uninit_plain ===
#!/bin/bash
out+=x
echo "$out"

# === strings5__y09_append_uninit_loop_nonappend ===
#!/bin/bash
for w in a b c; do
  out=$out$w
done
echo "$out"

# === strings5__y10_append_uninit_printf_only ===
#!/bin/bash
printf -v tmp '<%s>' "x"
echo "$tmp"

# === strings5__y11_append_init_loop ===
#!/bin/bash
out=""
for w in a b c; do
  out+=$w
done
echo "$out"

# === strings5__y12_append_uninit_echo_in_loop ===
#!/bin/bash
for w in a b c; do
  out+=$w
  echo "$out"
done

# === strings6__a01_slugify ===
#!/bin/bash
slugify() {
  local s="$1"
  s="${s,,}"
  s="${s// /-}"
  s="${s//[^a-z0-9-]/}"
  while [[ "$s" == *--* ]]; do s="${s//--/-}"; done
  echo "$s"
}
slugify "Hello World  From Bash!"
slugify "  Multiple   Spaces--and_Symbols?? "

# === strings6__a02_word_wrap ===
#!/bin/bash
text="the quick brown fox jumps over the lazy dog and keeps running far away"
width=16
line=""
for word in $text; do
  if (( ${#line} + ${#word} + 1 > width )) && [ -n "$line" ]; then
    echo "$line"
    line="$word"
  elif [ -z "$line" ]; then
    line="$word"
  else
    line="$line $word"
  fi
done
[ -n "$line" ] && echo "$line"

# === strings6__a03_center_pad ===
#!/bin/bash
center() {
  local text=$1 width=$2 fill=${3:- }
  local total=$(( width - ${#text} ))
  local left=$(( total / 2 )) right=$(( total - total / 2 ))
  local out=""
  printf -v out '%*s' "$left" ''
  out=${out// /$fill}
  local r=""
  printf -v r '%*s' "$right" ''
  r=${r// /$fill}
  printf '[%s%s%s]\n' "$out" "$text" "$r"
}
center "title" 11
center "ab" 9 '*'
center "odd" 8 '.'

# === strings6__a04_title_case ===
#!/bin/bash
title() {
  local out="" w first rest
  for w in $1; do
    first=${w:0:1}
    rest=${w:1}
    out+="${first^^}${rest,,} "
  done
  printf '%s\n' "${out% }"
}
title "the GREAT gatsby of  westEgg"
s=$(title "a b")
echo "<$s>"

# === strings6__a05_reverse_words ===
#!/bin/bash
reverse_words() {
  local -a words=($1)
  local i res=""
  for (( i=${#words[@]}-1; i>=0; i-- )); do
    res+="${words[i]}"
    (( i > 0 )) && res+=" "
  done
  echo "$res"
}
reverse_words "one two three four"
reverse_words "single"

# === strings6__a06_count_vowels ===
#!/bin/bash
text="Programming in Bash is Fun, isn't it?"
count=0
vowels=aeiouAEIOU
for (( i=0; i<${#text}; i++ )); do
  ch=${text:i:1}
  case "$vowels" in
    *"$ch"*) (( count++ )) ;;
  esac
done
echo "vowels: $count"
stripped=${text//[^aeiouAEIOU]/}
echo "stripped: $stripped ${#stripped}"

# === strings6__a07_caesar ===
#!/bin/bash
caesar() {
  local input=$1 shift_n=$2 out="" c i
  local upper=ABCDEFGHIJKLMNOPQRSTUVWXYZ lower=abcdefghijklmnopqrstuvwxyz
  for (( i=0; i<${#input}; i++ )); do
    c=${input:i:1}
    if [[ $c == [A-Z] ]]; then
      idx=$(( ( $(printf '%d' "'$c") - 65 + shift_n ) % 26 ))
      out+=${upper:idx:1}
    elif [[ $c == [a-z] ]]; then
      idx=$(( ( $(printf '%d' "'$c") - 97 + shift_n ) % 26 ))
      out+=${lower:idx:1}
    else
      out+=$c
    fi
  done
  echo "$out"
}
enc=$(caesar "Hello, World!" 3)
echo "$enc"
caesar "$enc" 23

# === strings6__a08_palindrome ===
#!/bin/bash
is_pal() {
  local s=${1//[^[:alnum:]]/}
  s=${s,,}
  local n=${#s} i
  for (( i=0; i<n/2; i++ )); do
    if [[ ${s:i:1} != "${s:n-1-i:1}" ]]; then
      return 1
    fi
  done
  return 0
}
for p in "A man, a plan, a canal: Panama" "Bash" "racecar" "ab-ba" ""; do
  if is_pal "$p"; then echo "yes: '$p'"; else echo "no: '$p'"; fi
done

# === strings6__a09_headers ===
#!/bin/bash
headers='Content-Type: text/html
X-Count:  42  
X-Note: a: b: c
Empty:
bad line without colon
Accept-Language:en'
declare -A h
while IFS= read -r line; do
  [[ $line != *:* ]] && { echo "skip: $line"; continue; }
  key=${line%%:*}
  val=${line#*:}
  val=${val#"${val%%[![:space:]]*}"}
  val=${val%"${val##*[![:space:]]}"}
  h[$key]=$val
done <<< "$headers"
for k in Content-Type X-Count X-Note Empty Accept-Language; do
  echo "$k=[${h[$k]}]"
done

# === strings6__a10_extract_numbers ===
#!/bin/bash
text="Order 12 has 3 items costing 45.50 and -7 credits, id=ab99x"
nums=()
tmp=$text
while [[ $tmp =~ (-?[0-9]+(\.[0-9]+)?) ]]; do
  nums+=("${BASH_REMATCH[1]}")
  tmp=${tmp#*"${BASH_REMATCH[1]}"}
done
printf '%s\n' "${nums[@]}"
echo "count=${#nums[@]}"

# === strings6__a11_loop_mutate_cond ===
#!/bin/bash
s="aaa:bbb:ccc"
n=0
while [[ $s == *:* ]]; do
  s=${s#*:}
  (( n++ ))
  echo "rest=$s n=$n"
done
if [[ -z $s ]]; then echo "empty"; else echo "left: $s"; fi
word="x"
for i in 1 2 3; do
  word+=$i
  if [[ $word == x12 ]]; then echo "match at $i"; fi
done
echo "final $word"

# === strings6__a12_printf_v_build ===
#!/bin/bash
buf=""
for i in 1 2 3; do
  printf -v piece '%02d:%s;' "$i" "item$i"
  buf+=$piece
done
echo "$buf"
printf -v table '%-6s|%6s\n' name value
printf -v table2 '%s%s' "$table" "x-y"
printf '%s' "$table2"
echo
echo "len ${#table2}"

# === strings6__a13_special_compare ===
#!/bin/bash
a='*'
b='a b'
c='$x'
if [[ $a == '*' ]]; then echo "star eq"; fi
if [[ "$b" == "a b" ]]; then echo "space eq"; fi
if [ "$c" = '$x' ]; then echo "dollar eq"; fi
if [ "$a" = "*" ]; then echo "star2"; fi
if [[ 'x\y' == 'x\y' ]]; then echo "bs eq"; fi
if [[ "a]b" == a\]b ]]; then echo "bracket eq"; fi
if [[ "-n" == "-n" ]]; then echo "dash eq"; fi
[ "~" = "~" ] && echo "tilde eq"
[[ "a|b" != "a" ]] && echo "pipe neq"

# === strings6__a14_multichar_split ===
#!/bin/bash
data="alpha::beta::::gamma::delta"
sep="::"
rest=$data
parts=()
while [[ $rest == *"$sep"* ]]; do
  parts+=("${rest%%"$sep"*}")
  rest=${rest#*"$sep"}
done
parts+=("$rest")
for p in "${parts[@]}"; do echo "<$p>"; done
echo "n=${#parts[@]}"

# === strings6__a15_split_multichar_func ===
#!/bin/bash
split_on() {
  local str=$1 delim=$2 item
  local -a out=()
  while [[ -n $str ]]; do
    if [[ $str == *"$delim"* ]]; then
      item=${str%%"$delim"*}
      str=${str#*"$delim"}
    else
      item=$str
      str=""
    fi
    out+=("$item")
  done
  printf '%s\n' "${out[@]}"
}
split_on "a->b->c" "->"
echo ---
split_on "x--" "--"

# === strings6__a16_text_join_sep ===
#!/bin/bash
join() {
  local sep=$1; shift
  local out="" first=1 x
  for x in "$@"; do
    if (( first )); then out=$x; first=0; else out+="$sep$x"; fi
  done
  printf '%s' "$out"
}
join ", " apple "big pear" cherry; echo
join "|" ; echo "[empty]"
join "" a b c; echo

# === strings6__a17_cmd_text_loop_cond ===
#!/bin/bash
lines=$(printf 'ok\nerror: disk\nok\nwarn: cpu\nerror: net')
errors=""
count=0
while IFS= read -r l; do
  case $l in
    error:*) errors+="${l#error: }, "; (( count++ )) ;;
  esac
done <<< "$lines"
errors=${errors%, }
echo "$count errors: $errors"
if [[ $errors == *disk* && $count -eq 2 ]]; then echo "both"; fi

# === strings6__a18_ifs_text_func ===
#!/bin/bash
csv_field() {
  local IFS=,
  set -- $1
  echo "${!2}"
}
row="name,age,city"
csv_field "$row" 3
x=$(csv_field "a,b,c" 1)
echo "got $x"

# === strings6__a19_char_ops ===
#!/bin/bash
s="Hello"
for (( i=0; i<${#s}; i++ )); do
  printf '%s:%d ' "${s:i:1}" "'${s:i:1}"
done
echo
first=${s:0:1}; last=${s: -1}
echo "$first$last ${s:1:-1} ${s::2}"
rev=""
for (( i=${#s}-1; i>=0; i-- )); do rev+=${s:i:1}; done
echo "$rev"

# === strings6__a20_repeat_build ===
#!/bin/bash
repeat() {
  local str=$1 n=$2 out=""
  while (( n-- > 0 )); do out+=$str; done
  echo "$out"
}
bar=$(repeat "=-" 5)
echo "$bar"
line=$(repeat "_" 0)
echo "[$line]"
box() {
  local w=$1 top
  top="+$(repeat - "$w")+"
  echo "$top"
  printf '|%-*s|\n' "$w" "hi"
  echo "$top"
}
box 6

# === strings6__a22_numbers_in_text_pipeline ===
#!/bin/bash
sum=0
while read -r n; do
  sum=$(( sum + n ))
done < <(echo "v1 10 x 20 y30" | tr ' ' '\n' | grep -E '^[0-9]+$')
echo "sum=$sum"
s=$(printf '%s' "abc123def45" | tr -cd '0-9')
echo "digits=$s len=${#s}"

# === strings6__a23_str_lines_accum ===
#!/bin/bash
out=""
i=0
while (( i < 3 )); do
  printf -v line 'row %d\t[%s]' "$i" "${i//[0-9]/x}"
  out+="$line"$'\n'
  (( i++ ))
done
printf '%s' "$out" | cat -A
if [[ $out == *"row 1"* ]]; then echo found; fi

# === strings6__a24_quoted_glob_text ===
#!/bin/bash
pat="*.log"
names=("a.log" "b.txt" "*.log")
for n in "${names[@]}"; do
  if [[ $n == $pat ]]; then echo "glob: $n"; fi
  if [[ $n == "$pat" ]]; then echo "literal: $n"; fi
done

# === strings6_min__repro_and_last ===
#!/bin/bash
s=abc
[[ $s == z ]] && echo "yes"

# === strings6_min__v1 ===
#!/bin/bash
s=abc
[ "$s" = "x" ] && echo "yes"
echo "after"

# === strings6_min__v3 ===
#!/bin/bash
s=abc
[ "$s" = x ] && echo yes
exit

# === strings6_min__v4 ===
#!/bin/bash
s=abc
[ "$s" = x ] && echo yes
echo "rc=$?"

# === strings6_min__v5 ===
#!/bin/bash
s=abc
if [ "$s" = x ]; then echo yes; fi

# === strings7__b01_hop_three_vars ===
#!/bin/bash
a="hello"
b="$a world"
c=$b
d="[$c]"
e=${d//o/0}
echo "$e"
printf '%s\n' "$c" "$d"

# === strings7__b02_func_returns_via_var ===
#!/bin/bash
make_greet() {
    local name="$1"
    greeting="Hi, $name!  "
}
make_greet "Ann Lee"
echo "[$greeting]"
make_greet "$greeting"
echo "[$greeting]"

# === strings7__b03_func_capture_quoted_spaces ===
#!/bin/bash
join() {
    local IFS=,
    echo "$*"
}
items=("a b" "c" "")
r=$(join "${items[@]}")
echo "<$r>"
echo "len=${#r}"

# === strings7__b04_capture_then_substring ===
#!/bin/bash
get_path() { echo "/usr/local/share/doc/readme.txt"; }
p=$(get_path)
echo "${p##*/} ${p%/*} ${p:5:5} ${#p}"
echo "${p%%/*}|${p#*/}"

# === strings7__b05_template_fill ===
#!/bin/bash
tmpl='Dear NAME, your order ORDER ships on DATE.'
NAME="Bob"; ORDER="#42"; DATE="Monday"
out=$tmpl
out=${out/NAME/$NAME}
out=${out/ORDER/$ORDER}
out=${out/DATE/$DATE}
echo "$out"

# === strings7__b06_template_loop_keys ===
#!/bin/bash
T="x={X} y={Y} z={Z}"
X=1; Y=two; Z="three words"
keys=(X Y Z)
for k in "${keys[@]}"; do
    val=${!k}
    T=${T//\{$k\}/$val}
done
echo "$T"

# === strings7__b07_read_ir_transform ===
#!/bin/bash
src=$'  alpha  \n\tbeta\n gamma \n'
out=""
while IFS= read -r line; do
    t=${line#"${line%%[![:space:]]*}"}
    t=${t%"${t##*[![:space:]]}"}
    out+="<$t>"$'\n'
done <<< "$src"
printf '%s' "$out"

# === strings7__b08_read_ir_accumulate_count ===
#!/bin/bash
data="one
two two
three three three"
n=0; joined=""
while IFS= read -r ln; do
    n=$((n+1))
    joined="$joined|$ln"
done <<EOT
$data
EOT
echo "$n: $joined"

# === strings7__b09_read_ir_backslashes ===
#!/bin/bash
printf '%s\n' 'C:\new\tab' 'a\\b' > in.txt
res=()
while IFS= read -r line; do
    res+=("[$line]")
done < in.txt
echo "${res[*]}"
echo "${#res[0]} ${res[1]}"

# === strings7__b10_sort_strings_loop ===
#!/bin/bash
words=(pear Apple banana apple Cherry)
sorted=$(printf '%s\n' "${words[@]}" | sort)
echo "$sorted"
best=""
for w in "${words[@]}"; do
    if [[ -z $best || $w > $best ]]; then best=$w; fi
done
echo "max=$best"

# === strings7__b11_compare_in_loop_min ===
#!/bin/bash
min="zzz"
for s in mango kiwi "fig" apple; do
    [ "$s" \< "$min" ] && min=$s
done
echo "min=$min"

# === strings7__b12_func_return_string_in_expansion ===
#!/bin/bash
label() {
    case $1 in
        1) echo "one" ;;
        2) echo "two words" ;;
        *) echo "" ;;
    esac
}
echo "A:${x:-$(label 1)}"
echo "B:${x:-$(label 3)}:"
echo "C:$(label 2 | tr ' ' _)"
echo "D:${#$(label 2)}" 2>/dev/null
echo "E:$(label 2)$(label 1)"

# === strings7__b13_nested_cmdsubst_quotes ===
#!/bin/bash
v=$(printf '%s' "it's \"quoted\"")
echo "$v"
w=$(echo "$v" | sed "s/'/Q/g")
echo "$w"
echo "$(echo "$(echo "deep $v")")"

# === strings7__b14_heredoc_template_var_fn ===
#!/bin/bash
title() { printf '%s' "${1^}"; }
name="widget"
cat <<END
Title: $(title "$name")
Count: ${#name}
Quote: "$name" 'literal'
END

# === strings7__b15_multiline_var_line_numbers ===
#!/bin/bash
text=$'first\nsecond line\n\nfourth'
n=0
while IFS= read -r l; do
    n=$((n+1))
    printf '%02d|%-12s|%d\n' "$n" "$l" "${#l}"
done <<< "$text"
echo "lines=$(printf '%s\n' "$text" | wc -l)"

# === strings7__b16_split_on_delim_read_ifs ===
#!/bin/bash
rec="name:Ann Lee:42::x"
IFS=: read -r f1 f2 f3 f4 f5 <<< "$rec"
echo "[$f1][$f2][$f3][$f4][$f5]"
f2="changed $f2"
echo "[$f2] ${f2#changed }"

# === strings7__b17_append_to_text_in_func_return ===
#!/bin/bash
build() {
    local acc="$1"
    shift
    for p in "$@"; do
        acc="$acc/$p"
    done
    result=$acc
}
build "" usr local bin
echo "$result"
build "$result" "x y"
echo "$result"

# === strings7__b18_printf_format_from_text ===
#!/bin/bash
fmt='%s=%s\n'
pairs=("a 1" "bb 22" "ccc 333")
for p in "${pairs[@]}"; do
    set -- $p
    printf "$fmt" "$1" "$2"
done
printf "$fmt" "k" "v with % sign"

# === strings7__b19_string_eq_ops_var_rhs ===
#!/bin/bash
expect="a b"
got="a  b"
if [[ "$got" == "$expect" ]]; then echo same; else echo differ; fi
if [[ "$got" == "a  b" ]]; then echo literal-match; fi
pat="a*"
if [[ "$expect" == $pat ]]; then echo glob-match; fi
if [[ "$expect" == "$pat" ]]; then echo quoted-match; else echo quoted-nomatch; fi

# === strings7__b20_func_text_pipeline_loop ===
#!/bin/bash
upper() { tr 'a-z' 'A-Z'; }
rev_words() {
    local w out=""
    for w in $1; do out="$w $out"; done
    echo "${out% }"
}
s="the quick fox"
t=$(rev_words "$s")
echo "$t" | upper
echo "$(upper <<< "$t")"

# === strings7__b21_default_assign_from_func ===
#!/bin/bash
cfg() { echo "${CFG_HOME:-/etc/app}"; }
: "${LABEL:=$(cfg)-main}"
echo "$LABEL"
unset LABEL
LABEL=${LABEL:-"none given"}
echo "[$LABEL]"

# === strings7__b22_accumulate_escaped_lines ===
#!/bin/bash
out=""
for f in 'a"b' "c'd" 'e$f' 'g`h`'; do
    out+=$(printf '%q' "$f")" "
done
echo "$out"
eval "set -- $out"
for x in "$@"; do echo "<$x>"; done

# === strings7__b23_printf_v_from_func ===
#!/bin/bash
fill() {
    printf -v "$1" '%s-%s' "$2" "${3:-none}"
}
fill out1 x
fill out2 y "two parts"
echo "$out1 / $out2"

# === strings7__b24_sorted_loop_join ===
#!/bin/bash
list="delta alpha charlie bravo"
sorted_str=""
for w in $(printf '%s ' $list | tr ' ' '\n' | sort); do
    sorted_str+="${sorted_str:+, }$w"
done
echo "$sorted_str"

# === strings7__b25_text_fields_quoted_assign ===
#!/bin/bash
name='O"Brien'
title="The \$5 'Bill'"
line="$name|$title|${name//\"/\\\"}"
echo "$line"
IFS='|' read -r a b c <<< "$line"
echo "$a ## $b ## $c"

# === strings7__m16c_ifs_read_reassign ===
#!/bin/bash
IFS=: read -r a b <<< "x:y"
b="new $b"
echo "[$b]"

# === strings7__m16d_read_multi_reassign ===
#!/bin/bash
read -r a b <<< "x y"
b="new $b"
echo "[$b]"

# === strings7__m16e_ifs_read_no_reassign ===
#!/bin/bash
IFS=: read -r a b <<< "x:y"
echo "[$b]"

# === strings8__x01_read_d_empty ===
#!/bin/bash
printf 'alpha\nbeta\ngamma\n' > data.txt
IFS= read -r -d '' whole < data.txt
printf '[%s]\n' "$whole"
echo "len=${#whole}"

# === strings8__x02_mapfile_d_nul ===
#!/bin/bash
printf 'one\0two\0three' > nul.bin
mapfile -d '' -t parts < nul.bin
echo "count=${#parts[@]}"
for p in "${parts[@]}"; do echo "<$p>"; done

# === strings8__x03_prompt_transform_P ===
#!/bin/bash
name='hello\nworld'
echo "${name@P}"
x=$'tab\there'
echo "${x@E}"
echo "${x@Q}"

# === strings8__x04_upper_attr_local ===
#!/bin/bash
f() {
  local -u up="$1"
  local -l low
  low="$1"
  printf '%s %s\n' "$up" "$low"
}
f "MixEd case"
f "abc-XYZ"

# === strings8__x05_declare_u_array ===
#!/bin/bash
declare -u words=(alpha beta)
words+=(gamma)
echo "${words[*]}"
words[0]=zeta
echo "${words[0]} ${#words[@]}"

# === strings8__x06_printf_pad_empty ===
#!/bin/bash
n=0
while (( n < 4 )); do
  printf '%*s%s\n' $((4 - n)) "" "*"
  printf "%-6s|\n" "row$n"
  n=$((n + 1))
done
printf '%5s|%-5s|\n' ab cd

# === strings8__x07_unicode_escape ===
#!/bin/bash
s=$'été'
echo "${#s}"
printf '%s\n' "$s"
echo -e 'A\x42\103'

# === strings8__x08_anchored_replace ===
#!/bin/bash
path="/usr/local/bin/tool"
echo "${path/#\/usr/OPT}"
echo "${path/%tool/app}"
s="xx xx xx"
echo "${s//x/y}" "${s/#xx/Q}" "${s/%xx/Z}"

# === strings8__x09_space_class_strip ===
#!/bin/bash
t=$'  a \t b\n  '
u=${t//[[:space:]]/}
echo "[$u]"
v=${t#"${t%%[![:space:]]*}"}
v=${v%"${v##*[![:space:]]}"}
echo "[$v]"

# === strings8__x10_neg_offset_space ===
#!/bin/bash
s="filename.tar.gz"
echo "${s: -3}"
echo "${s: -7:4}"
echo "${s:0:-3}"
n=5
echo "${s:n:-n}"

# === strings8__x11_alt_and_error ===
#!/bin/bash
v=""
echo "[${v:+set}] [${v+set}] [${v:-none}]"
w="x"
echo "[${w:+yes}]"
echo "${v:?must be set}" 2>/dev/null
echo "rc=$?"
echo "after"

# === strings8__x12_array_slice_quoted ===
#!/bin/bash
arr=(one two three four five)
printf '%s,' "${arr[@]:1:2}"; echo
printf '[%s]\n' "${arr[@]: -2}"
set -- a b c d
printf '<%s>' "${@:2}"; echo

# === strings8__x13_bash_rematch_groups ===
#!/bin/bash
for line in "key1=val_a" "bad line" "k2 = v2"; do
  if [[ $line =~ ^([a-z0-9]+)[[:space:]]*=[[:space:]]*(.*)$ ]]; then
    echo "k=${BASH_REMATCH[1]} v=${BASH_REMATCH[2]}"
  else
    echo "no match: $line"
  fi
done

# === strings8__x14_numeric_check_case ===
#!/bin/bash
is_int() {
  case $1 in
    ''|*[!0-9]*) return 1 ;;
    *) return 0 ;;
  esac
}
for v in 42 "" 4x -7 007; do
  if is_int "$v"; then echo "int: $v"; else echo "not: '$v'"; fi
done

# === strings8__x15_capitalize_chain ===
#!/bin/bash
cap() { local w=$1; printf '%s%s\n' "${w:0:1}" "${w:1}"; }
cap hello
cap "éclair"
s="the quick brown fox"
out=""
for w in $s; do out+="$(cap "$w") "; done
echo "${out% }"

# === strings8__x16_heredoc_dash_tabs ===
#!/bin/bash
f() {
	cat <<-EOT
		indented $1
		  keep two
		done
	EOT
}
f one
f two | wc -l

# === strings8__x17_echo_c_stop ===
#!/bin/bash
echo -e "first\csecond"
echo "never"
echo -ne 'a\tb\n'
printf '%s\n' "end"

# === strings8__x18_wc_here_newline ===
#!/bin/bash
s="abc"
wc -c <<< "$s"
printf %s "$s" | wc -c
n=$(wc -l <<< "$(printf 'x\ny\n')")
echo "lines=${n// /}"

# === strings8__x19_printf_char_codes ===
#!/bin/bash
printf -v hex '%x %X %o' 255 255 8
echo "$hex"
printf '%c%c%c\n' 72 105 33
printf '%08.3f|%+d|%e\n' 3.14159 5 1234.5

# === strings8__x20_slash_escape_var ===
#!/bin/bash
p="/a/b/c"
q=${p//\//_}
echo "$q"
r=${p////::}
echo "$r"
echo "${p//\//\\}"

# === strings8__x21_local_string_ops_func ===
#!/bin/bash
trim_all() {
  local IFS=' ' out="" word
  for word in $1; do out="$out${out:+,}${word,,}"; done
  printf '%s\n' "$out"
}
trim_all "  Alpha   BETA gamma "
trim_all ""

# === strings8__x22_terse_oneliners ===
#!/bin/bash
s=a:b:c; IFS=: ; set -- $s; unset IFS; echo "$# $2"
x=hello; echo ${x^^} ${x^} ${x:1:3}
a=(x y z); echo ${a[@]/y/Y}; echo "${#a[*]}"

# === strings8__x23_defensive_quoting ===
#!/bin/bash
set -u
greet() {
  local name="${1:-stranger}" greeting="${2:-Hello}"
  printf '%s, %s!\n' "$greeting" "$name"
}
greet
greet "Ann Lee" "Hi"
names=("x y" "z")
for n in "${names[@]}"; do greet "$n"; done
echo "${UNSET_VAR:-default}"

# === strings8__x24_at_q_array_quote ===
#!/bin/bash
arr=("a b" 'c"d' "e'f" '$HOME')
printf '%s\n' "${arr[@]@Q}"
echo "${arr[1]@Q}"

# === strings8_min__m01_declare_u_scalar ===
declare -u w=abc; echo "$w"

# === strings8_min__m02_declare_u_later ===
declare -u w; w=abc; echo "$w"

# === strings8_min__m03_declare_l_scalar ===
declare -l w=ABC; echo "$w"

# === strings8_min__m04_local_u_func ===
f(){ local -u w="$1"; echo "$w"; }; f abc

# === strings8_min__m05_local_l_func ===
f(){ local -l w; w="$1"; echo "$w"; }; f ABC

# === strings8_min__m06_declare_u_array ===
declare -u a=(x y); echo "${a[*]}"

# === strings8_min__m07_declare_u_reassign ===
declare -u w=abc; w=def; echo "$w"

# === strings8_min__m08_declare_u_append ===
declare -u w=abc; w+=xyz; echo "$w"

# === strings8_min__m09_declare_u_expand ===
declare -u w=abc; echo "${w}"; echo $w

# === strings9__x01_dollar_escapes_in_strings ===
#!/bin/bash
v=7
echo "\$v is \$v and cost \\$v"
echo "brace \${v} and back\\slash"
echo '$v "quoted" \n'

# === strings9__x02_attr_a_and_arr_Q ===
#!/bin/bash
declare -a arr=("x y" 'q"z')
printf '%s\n' "${arr[@]@Q}"
echo "${arr[0]@a}"

# === strings9__x03_unicode_escape_printf ===
#!/bin/bash
printf 'Aé\n'
s=$'B'
echo "$s"

# === strings9__x05_assign_concat_quotes_mixed ===
#!/bin/bash
a='x"y'
b="'z"
c=$a$b'"\'
echo "$c" "${#c}"
printf '%s\n' "$c" | od -c | head -1

# === strings9__x06_substr_in_func_positional ===
#!/bin/bash
mid() { local s=$1; echo "${s:${2}:${3}}"; }
mid "abcdefghij" 2 3
mid "abcdefghij" 7

# === strings9__y01_nested_default_expansion ===
#!/bin/bash
a=""; b=""; c="deep"
echo "${a:-${b:-$c}}"
echo "${a:-${b:-}}end"

# === strings9__y02_vowel_class_pattern_var ===
#!/bin/bash
pat='[aeiou]'
s="education"
echo "${s//$pat/}"
echo "${s//[[:upper:]]/}"

# === strings9__y03_regex_bash_rematch_loop ===
#!/bin/bash
re='^([a-z]+)=([0-9]+)$'
for line in "x=1" "yy=22" "bad"; do
  if [[ $line =~ $re ]]; then echo "${BASH_REMATCH[1]} -> ${BASH_REMATCH[2]}"; else echo "no: $line"; fi
done

# === strings9__y04_read_n_here ===
#!/bin/bash
read -r -n 3 first <<< "abcdef"
echo "first=$first"

# === strings9__y05_read_d_empty_delim ===
#!/bin/bash
IFS= read -r -d '' doc <<'EOF2'
line one
line two
EOF2
echo "[$doc]"

# === strings9__y06_newline_replace_pattern ===
#!/bin/bash
s=$'a\nb\nc'
echo "${s//$'\n'/ }"
echo "${s//$'\n'/,}" | cat -A

# === strings9__y07_prefix_suffix_anchor ===
#!/bin/bash
f="pre_name_pre"
echo "${f/#pre_/}"
echo "${f/%_pre/}"
echo "${f/#name/X}"

# === strings9__y08_case_pattern_constrained ===
#!/bin/bash
s="hello aeiou world"
echo "${s,,[AEIOU]}"
echo "${s^^[hw]}"

# === strings9__y09_negative_length_substr ===
#!/bin/bash
s="abcdefgh"
echo "${s:0:-3}"
echo "${s: -4:-1}"
echo "${s:2:-6}|"

# === strings9__y10_positional_slice_join ===
#!/bin/bash
set -- one two three four
echo "${@:2}"
echo "${*:3:1}"
shift 2
echo "$# [$*]"

# === strings9__y11_ifs_empty_star ===
#!/bin/bash
set -- a b c
IFS=
echo "$*"
IFS=' '
echo "$*"

# === strings9__y12_base_convert_strings ===
#!/bin/bash
h="ff"
echo $((16#$h)) $((8#17)) $((2#1010))
printf '%o %X %x\n' 64 255 4096
printf '%c%c\n' 65 66

# === strings9__y13_suffix_var_pattern ===
#!/bin/bash
suf=".log"
for f in app.log app.txt server.log.log; do
  echo "${f%$suf}"
  [[ $f == *"$suf" ]] && echo "  ends-with-log"
done

# === strings9__y14_trim_space_class ===
#!/bin/bash
s="   padded text   "
t=${s##*[![:space:]]}
t=${s%%[[:space:]]*}
u=${s#"${s%%[![:space:]]*}"}
u=${u%"${u##*[![:space:]]}"}
echo "[$u]"
blank="   "
if [[ -z ${blank// /} ]]; then echo "blank"; fi

# === strings9__y15_nocasematch_glob ===
#!/bin/bash
shopt -s nocasematch
for w in ABC abc AbC xyz; do
  if [[ $w == abc ]]; then echo "$w matches"; else echo "$w no"; fi
done

# === strings9__y16_quoted_sub_in_pattern ===
#!/bin/bash
hay="the quick brown fox"
needle="quick*"
if [[ $hay == *"quick"* ]]; then echo "found1"; fi
if [[ $hay == *$needle ]]; then echo "found2"; else echo "nf2"; fi
if [[ $hay == *"$needle"* ]]; then echo "found3"; else echo "nf3"; fi

# === strings9__y17_file_slurp_subst ===
#!/bin/bash
printf 'alpha\nbeta\n\n\n' > data.txt
c=$(<data.txt)
echo "[$c]"
echo "words=$(wc -w < data.txt)"

# === strings9__y18_dash_printf_arg ===
#!/bin/bash
x="-v"
printf -- '%s\n' "$x"
printf '%s\n' "-n" "-e"
echo "--" "x"

# === strings9__y19_heredoc_cmdsubst_trailing ===
#!/bin/bash
t=$(cat <<'EOT'
first

last
EOT
)
echo "[$t]"
echo "${#t}"

# === strings9__y20_ansi_escape_strings ===
#!/bin/bash
bold=$'\e[1m'
reset=$'\e[0m'
s="${bold}title${reset}"
echo "$s" | cat -v
echo "${#s}"

# === strings9__y21_append_array_strings ===
#!/bin/bash
names=()
names+=("Ann Lee")
names+=("O'Neil")
names+=(plain)
for n in "${names[@]}"; do printf '<%s>' "$n"; done; echo
echo "${names[@]//e/E}"

# === strings9__y22_string_in_func_case_default ===
#!/bin/bash
classify() {
  case ${1:-} in
    "") echo "empty";;
    *[!0-9]*) echo "text:$1";;
    *) echo "num:$1";;
  esac
}
classify ""
classify 42
classify "4x"
classify

# === strings9__y23_printf_float_string_mix ===
#!/bin/bash
v=$(printf '%5.2f|%-6s|%+d' 3.14159 ok 7)
echo "$v"
printf '%s\n' "${v//|/ }"

# === strings9__y24_echo_e_c_escape ===
#!/bin/bash
echo -e "one\ttwo\\nthree"
echo -e "stop\cafter"
echo "done"

# === strings9__z01_printf_q_array ===
#!/bin/bash
args=("hello world" "a'b" 'x$y')
printf '%q\n' "${args[@]}"

# === strings9__z02_at_Q_expansion ===
#!/bin/bash
v="it's here"
echo "${v@Q}"
printf '%s\n' "${v@U}"

# === strings9__z03_plus_alt_empty ===
#!/bin/bash
flag=""
name=bob
echo "[${flag:+-f $flag}]" "[${name:+-n $name}]"

# === strings9__z04_prefix_names ===
#!/bin/bash
my_one=1
my_two=2
other=3
for n in "${!my_@}"; do echo "$n=${!n}"; done

# === strings9__z05_reverse_chars ===
#!/bin/bash
s="stressed"
r=""
for ((i=${#s}-1; i>=0; i--)); do r+="${s:i:1}"; done
echo "$r"

# === strings9__z06_case_range_class ===
#!/bin/bash
for c in a Z 5 _ '-'; do
  case $c in
    [a-z]) echo "$c lower";;
    [A-Z]) echo "$c upper";;
    [0-9]) echo "$c digit";;
    *) echo "$c other";;
  esac
done

# === strings9__z07_printf_star_width ===
#!/bin/bash
w=6
printf '[%*s]\n' "$w" abc
printf '[%-*s]\n' 4 xy
printf '[%.*s]\n' 2 hello

# === strings9__z08_printf_repeat_trick ===
#!/bin/bash
n=5
line=$(printf '%.0s=' $(seq 1 $n))
echo "$line"
printf '%*s\n' 3 '' | tr ' ' '*'

# === strings9__z09_read_a_array ===
#!/bin/bash
read -r -a parts <<< "one two  three"
echo "${#parts[@]}"
printf '<%s>\n' "${parts[@]}"

# === strings9__z10_read_csv_fields ===
#!/bin/bash
while IFS=, read -r name qty price; do
  total=$((qty * price))
  echo "$name: $total"
done <<< "apple,3,4
pear,10,2
kiwi,0,9"

# === strings9__z11_tr_ranges ===
#!/bin/bash
s="Hello, World 42"
echo "$s" | tr 'a-zA-Z' 'n-za-mN-ZA-M'
echo "$s" | tr -d '[:punct:]'
echo "$s" | tr -s ' ' '_'

# === strings9__z12_cut_chars ===
#!/bin/bash
word="abcdefgh"
echo "$word" | cut -c2-4
echo "$word" | cut -c1,8
x=$(echo "$word" | cut -c3)
echo "got:$x"

# === strings9__z13_hex_escapes ===
#!/bin/bash
s=$'\x41\x42\x43'
echo "$s"
printf '%s\n' $'\x7e' $'a\x20b'
echo "len=${#s}"

# === strings9__z14_heredoc_tab_dash_func ===
#!/bin/bash
show() {
	cat <<-EOF
		name: $1
		count: $2
	EOF
}
show alpha 3

# === strings9__z15_assoc_string_values ===
#!/bin/bash
declare -A greet
greet[en]="Hello there"
greet[fr]="Bonjour le monde"
for k in en fr; do echo "$k -> ${greet[$k]} (${#greet[$k]})"; done
echo "${greet[de]:-missing}"

# === strings9__z16_indices_string_loop ===
#!/bin/bash
arr=(alpha beta gamma)
for i in "${!arr[@]}"; do echo "$i:${arr[i]^}"; done
echo "${arr[*]: -2}"

# === strings9__z17_ansi_concat_printf_b ===
#!/bin/bash
msg='a\tb\\n'
printf '%b|\n' "$msg"
printf "%s\n" "${msg@E}"

# === strings9__z18_multi_substitution_chain ===
#!/bin/bash
path="/usr/local/lib/some-file.tar.gz"
base=${path##*/}
stem=${base%%.*}
ext=${base#*.}
dir=${path%/*}
echo "$base|$stem|$ext|$dir"

# === strings9__z19_numeric_string_compare ===
#!/bin/bash
a="10"; b="9"
if [[ $a > $b ]]; then echo "str-greater"; else echo "str-less"; fi
if (( a > b )); then echo "num-greater"; fi
if [ "$a" \> "$b" ]; then echo "bracket-greater"; fi

# === strings9__z20_join_with_printf_v ===
#!/bin/bash
items=(x y z)
printf -v joined '%s,' "${items[@]}"
joined=${joined%,}
echo "[$joined]"

# === strings9__z21_sed_like_loop_var ===
#!/bin/bash
text="foo=1;bar=22;baz=333"
IFS=';' read -ra pairs <<< "$text"
for p in "${pairs[@]}"; do
  k=${p%=*}; v=${p#*=}
  printf '%-5s|%4s|\n' "$k" "$v"
done

# === strings9__z22_func_string_out_quoted ===
#!/bin/bash
pad() { local s=$1 n=$2; printf '%s%s' "$s" "$(printf '%*s' $((n - ${#s})) '')"; }
echo "[$(pad ab 5)]"
echo "[$(pad toolongvalue 3)]"

# === strings9__z23_lowercase_each_word ===
#!/bin/bash
sentence="THE quick BROWN fox"
out=""
for w in $sentence; do out+="${w,,} "; done
echo "${out% }"
echo "${sentence,,}" "${sentence^^}"

# === strings9__z24_brace_expand_text ===
#!/bin/bash
for f in file_{a,b}.{txt,md}; do echo "$f"; done
echo {x,y}{1..3} | tr ' ' '\n' | wc -l

# === strings__s01_single_quotes ===
#!/bin/bash
x='hello $USER "world" \n tab\t'
echo "$x"
echo 'single \\ backslash'
echo ''
echo 'a' 'b' 'c'

# === strings__s02_double_escapes ===
#!/bin/bash
v=42
echo "dollar: \$v value: $v"
echo "quote: \" and backslash: \\"
echo "back: \`echo hi\`"
echo "brace: \${v}"

# === strings__s03_concat ===
#!/bin/bash
a=foo
echo "a"b'c'$a
echo "$a"'-'"$a"
x="pre"suf
echo "$x"

# === strings__s04_special_chars ===
#!/bin/bash
echo "braces { } and {a,b}"
echo 'bang ! and hash # and tilde ~'
echo "unicode: héllo wörld ✓ 日本"
echo "backtick ` inside"
s='semi; pipe | amp & gt > lt <'
echo "$s"

# === strings__s05_empty ===
#!/bin/bash
e=""
echo "[$e]"
echo "[${e}]"
echo "[" "]"
n=$(echo "")
echo "len=${#n}"
set -- "" x ""
echo "$#"
echo "[$1][$2][$3]"

# === strings__s06_unquoted_spaces ===
#!/bin/bash
v="a   b    c"
echo $v
echo "$v"
set -- $v
echo "$#"

# === strings__s07_globs ===
#!/bin/bash
mkdir -p gdir
touch gdir/a.txt gdir/b.txt gdir/c.log
p='gdir/*.txt'
echo "$p"
echo $p
echo "gdir/*.log"
echo gdir/*.log

# === strings__s08_default_expansion ===
#!/bin/bash
unset u
e=""
echo "${u:-def1}"
echo "${e:-def2}"
echo "${e-def3}"
x=val
echo "${x:-def4}" "${x:+alt}" "${u:+alt}"
echo "[${u:-}]"

# === strings__s09_assign_default ===
#!/bin/bash
unset u
echo "${u:=assigned}"
echo "u=$u"
e=""
echo "${e:=filled}"
echo "e=$e"

# === strings__s10_length ===
#!/bin/bash
s="hello world"
echo "${#s}"
e=""
echo "${#e}"
t="héllo"
echo "${#t}"

# === strings__s11_substring ===
#!/bin/bash
s="abcdefgh"
echo "${s:2}"
echo "${s:1:3}"
echo "${s: -3}"
echo "${s:0:-2}"

# === strings__s12_replace ===
#!/bin/bash
s="foo bar foo baz"
echo "${s/foo/X}"
echo "${s//foo/X}"
echo "${s/#foo/Y}"
echo "${s/%baz/Z}"

# === strings__s13_case ===
#!/bin/bash
s="Hello World"
echo "${s^^}"
echo "${s,,}"
echo "${s^}"
echo "${s,}"

# === strings__s14_trim ===
#!/bin/bash
f="/home/user/archive.tar.gz"
echo "${f%.*}"
echo "${f%%.*}"
echo "${f##*/}"
echo "${f#*/}"
echo "${f%/*}"

# === strings__s15_append ===
#!/bin/bash
s="a"
s+="b"
s+=" c"
echo "$s"
arr=()
out=""
for i in 1 2 3; do
  out+="$i,"
done
echo "$out"

# === strings__s16_reassign ===
#!/bin/bash
x=1
x="$x two"
echo "$x"
y=$x
x=changed
echo "$y|$x"
name=world
greet="hello $name"
name=bob
echo "$greet"

# === strings__s17_echo_flags ===
#!/bin/bash
echo -n "no newline"
echo
echo -e "tab\there"
echo -e "line1\nline2"
echo -ne "x\ty\n"
echo -e 'back\\slash'
echo "plain\tno-e"

# === strings__s18_echo_multi ===
#!/bin/bash
echo one two   three
echo "one two   three"
echo a "" b
echo -- dashdash
echo -n -n x
echo

# === strings__s19_printf ===
#!/bin/bash
printf '%s\n' hello world
printf '%d items\n' 5
printf '%5s|%-5s|\n' ab cd
printf '%05.2f\n' 3.14159
printf '%x %o %%\n' 255 8
printf 'a\tb\n'
printf '%s-%s\n' 1 2 3 4

# === strings__s20_printf_v ===
#!/bin/bash
printf -v msg 'value=%03d' 7
echo "$msg"
printf -v s '%s %s' foo bar
echo "[$s]"
printf '%q\n' "a b"

# === strings__s21_quoted_var_names ===
#!/bin/bash
name=alpha
echo "${name}_suffix"
echo "$name""_x"
echo "$name_x"
echo "${name}[0]"

# === strings__s22_ansi_c_quote ===
#!/bin/bash
echo $'tab\there\nnewline'
printf '%s\n' $'single\'quote'
echo $'\x41\x42'

# === strings__s23_indirect ===
#!/bin/bash
target=hello
ref=target
echo "${!ref}"

# === strings__s24_printf_b_echo_E ===
#!/bin/bash
printf '%b\n' 'a\tb\nc'
echo -E 'no\tescape'
printf '%s\n' "$(printf 'x%.0s' 1 2 3)"

# === strings__s25_pattern_replace ===
#!/bin/bash
s="hello vowels here"
echo "${s//[aeiou]/}"
echo "${s//l*/L}"
t="a.b.c"
echo "${t//./-}"
echo "${t/./_}"

# === strings__s26_quoted_dollar_at ===
#!/bin/bash
set -- "one two" three
echo "args: $*"
echo "count: $#"
for a in "$@"; do echo "[$a]"; done
echo "joined: ${*}x"

# === strings__s27_substr_var_offset ===
#!/bin/bash
s="0123456789"
n=3
echo "${s:n}"
echo "${s:n:n}"
echo "${s:$n-1:2}"

# === strings_min__m01_indirect_dq ===
a=hi
r=a
echo "${!r}"

# === strings_min__m02_indirect_unq ===
a=hi
r=a
echo ${!r}

# === strings_min__m04_offset_var_dq ===
s=0123456789
n=3
echo "${s:n}"

# === strings_min__m05_offset_var_unq ===
s=0123456789
n=3
echo ${s:n}

# === strings_min__m06_offset_literal_control ===
s=0123456789
echo "${s:3}"

# === strings_min__m07_length_var ===
s=0123456789
n=3
echo "${s:0:n}"

# === strings_min__m08_offset_dollar ===
s=0123456789
n=3
echo "${s:$n}"

# === strings_min__m09_offset_expr ===
s=0123456789
echo "${s:1+2}"

