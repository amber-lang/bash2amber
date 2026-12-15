#!/usr/bin/env bash
# bash2amber test corpus: every "# === name ===" section below is a separate Bash
# script, converted on its own and compared with the same section in
# ../amber/realistic.ab. The scripts were verified in a throwaway container to behave
# exactly like their converted Amber. Some of them touch the filesystem, so this
# file must never be run; the tests only compare the converter output.
exit 1

# === realistic10__01_scaffold_render ===
#!/bin/bash
set -u
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
cd "$root" || exit 1

declare -A vars=([name]="widget-svc" [port]=8080 [owner]="ops team")
tmpl="$root/templates"
mkdir -p "$tmpl/src" "$tmpl/conf"

cat > "$tmpl/README.tpl" <<'TPL'
# {{name}}
Owner: {{owner}}
Port: {{port}}
TPL
cat > "$tmpl/conf/app.conf.tpl" <<'TPL'
[server]
name = {{name}}
listen = :{{port}}
TPL
printf 'echo "starting {{name}}"\n' > "$tmpl/src/main.sh.tpl"

render() {
    local content key
    content=$(<"$1")
    for key in $(printf '%s\n' "${!vars[@]}" | sort); do
        content=${content//"{{$key}}"/${vars[$key]}}
    done
    printf '%s\n' "$content"
}

out="$root/out/${vars[name]}"
mkdir -p "$out"
count=0
shopt -s nullglob
for tpl in "$tmpl"/*.tpl "$tmpl"/*/*.tpl; do
    rel=${tpl#"$tmpl"/}
    dest="$out/${rel%.tpl}"
    mkdir -p "$(dirname "$dest")"
    render "$tpl" > "$dest"
    [[ $dest == *.sh ]] && chmod +x "$dest"
    (( count++ ))
done

echo "rendered $count templates"
find "$out" -type f | sort | sed "s|$root/||"
for f in $(find "$out" -type f | sort); do
    echo "--- ${f#"$root"/}"
    cat "$f"
    [[ -x $f ]] && echo "(executable)"
done
left=$(grep -l '{{' -r "$out" | wc -l)
echo "unresolved placeholders in $left files"
exit "$left"

# === realistic10__02_size_report ===
#!/bin/bash
human() {
    local bytes=$1 unit=0 whole frac=0
    local -a units=(B KiB MiB GiB)
    whole=$bytes
    while (( whole >= 1024 && unit < ${#units[@]} - 1 )); do
        frac=$(( (whole % 1024) * 10 / 1024 ))
        whole=$(( whole / 1024 ))
        (( unit++ ))
    done
    if (( unit == 0 )); then
        printf '%d %s' "$whole" "${units[unit]}"
    else
        printf '%d.%d %s' "$whole" "$frac" "${units[unit]}"
    fi
}

data=$(cat <<'EOF'
assets.tar       1536000
logs             52428800
cache.db         987
build-output     3221225472
readme.txt       12
media            73400321
EOF
)

width=0
while read -r name _; do
    (( ${#name} > width )) && width=${#name}
done <<< "$data"

total=0
printf '%-*s  %12s  %s\n' "$width" "NAME" "SIZE" "HUMAN"
sorted=$(sort -k2,2 -n -r <<< "$data")
while read -r name bytes; do
    printf -v row '%-*s  %12d  %s' "$width" "$name" "$bytes" "$(human "$bytes")"
    echo "$row"
    total=$(( total + bytes ))
done <<< "$sorted"
printf '%s\n' "$(printf '%.0s-' $(seq 1 $((width + 30))))"
printf '%-*s  %12d  %s\n' "$width" "TOTAL" "$total" "$(human "$total")"
count=$(wc -l <<< "$data")
echo "files: ${count// /}"
big=()
while read -r name bytes; do
    if (( bytes > 100 * 1024 * 1024 )); then big+=("$name"); fi
done <<< "$data"
echo "over 100MiB: ${big[*]:-none}"

# === realistic10__03_contacts_cleanup ===
#!/bin/bash
input=$(cat <<'EOF'
  Alice   Smith ,ALICE@Example.COM,  555-0101
bob jones,bob@example,555 0202
,nobody@example.com,
Carol White,carol@example.org,(555) 030-3
dave,DAVE.L+work@mail.example.co.uk,5550404
Erin Q,erin@example.net
EOF
)
email_re='^[a-z0-9._+-]+@[a-z0-9-]+(\.[a-z0-9-]+)*\.[a-z]{2,}$'
valid=0
invalid=0
out=()
trim() {
    local s=$1
    s=${s#"${s%%[![:space:]]*}"}
    s=${s%"${s##*[![:space:]]}"}
    printf '%s' "$s"
}
while IFS=, read -r name email phone; do
    name=$(trim "$name")
    read -ra parts <<< "$name"
    name="${parts[*]}"
    email=$(trim "$email")
    email=${email,,}
    digits=${phone//[^0-9]/}
    if [[ -z $name ]]; then
        echo "skip: no name for $email" >&2
        (( invalid++ ))
        continue
    fi
    if [[ ! $email =~ $email_re ]]; then
        echo "bad email for '$name': '$email'" >&2
        (( invalid++ ))
        continue
    fi
    if (( ${#digits} == 7 )); then
        digits="555-${digits:0:3}-${digits:3}"
    elif [[ -z $digits ]]; then
        digits="n/a"
    fi
    out+=("$name <$email> $digits")
    (( valid++ ))
done <<< "$input"

printf '%s\n' "${out[@]}"
echo "valid=$valid invalid=$invalid"
exit $(( invalid > 0 ))

# === realistic10__04_batch_rename ===
#!/bin/bash
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work" || exit 1
for f in "IMG 001.JPG" "img 002.jpeg" "Trip Notes.TXT" "IMG 003.JPG" "clip.Mov"; do
    : > "$f"
done
DRY=${DRY:-1}
n=0
shopt -s nullglob nocaseglob
declare -a plan=()
for f in *.jpg *.jpeg *.txt *.mov; do
    base=${f%.*}
    ext=${f##*.}
    (( n++ ))
    printf -v new 'photo_%03d.%s' "$n" "${ext,,}"
    case ${base,,} in
        trip*) new="${base// /_}.${ext,,}"; new=${new,,} ;;
        clip*) new="video_$n.${ext,,}" ;;
    esac
    if [[ -e $new ]]; then
        echo "collision: $new" >&2
        continue
    fi
    plan+=("$f|$new")
done
shopt -u nocaseglob

for entry in "${plan[@]}"; do
    old=${entry%%|*}
    new=${entry#*|}
    if (( DRY )); then
        printf 'would rename: %-16s -> %s\n' "$old" "$new"
    else
        mv -- "$old" "$new" && printf 'renamed: %s\n' "$new"
    fi
done
echo "planned: ${#plan[@]}"
echo "--- listing after run (dry=$DRY)"
ls -1 | sort
unset DRY
DRY=0
for entry in "${plan[@]}"; do
    old=${entry%%|*}
    new=${entry#*|}
    [[ -e $old ]] && mv -- "$old" "$new"
done
echo "--- now:"
ls -1 | sort

# === realistic10__05_csv_quoted ===
#!/bin/bash
parse_csv_line() {
    local line=$1 field="" inq=0 i c next
    local -a out=()
    for (( i = 0; i < ${#line}; i++ )); do
        c=${line:i:1}
        if (( inq )); then
            if [[ $c == '"' ]]; then
                next=${line:i+1:1}
                if [[ $next == '"' ]]; then
                    field+='"'
                    (( i++ ))
                else
                    inq=0
                fi
            else
                field+=$c
            fi
        else
            case $c in
                '"') inq=1 ;;
                ,) out+=("$field"); field="" ;;
                *) field+=$c ;;
            esac
        fi
    done
    out+=("$field")
    CSV_FIELDS=("${out[@]}")
}

lineno=0
while IFS= read -r line; do
    (( lineno++ ))
    [[ -z $line || $line == \#* ]] && continue
    parse_csv_line "$line"
    printf 'row %d: %d fields\n' "$lineno" "${#CSV_FIELDS[@]}"
    idx=0
    for f in "${CSV_FIELDS[@]}"; do
        printf '  [%d]=<%s>\n' "$idx" "$f"
        (( idx++ ))
    done
done <<'CSV'
id,name,note
1,"Smith, Ann","said ""hi"""
# comment line

2,Bob,"multi word, with comma"
3,"",end
CSV

# === realistic10__06_md_links ===
#!/bin/bash
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
mkdir -p "$root/docs/guide" "$root/img"
touch "$root/docs/index.md" "$root/docs/guide/setup.md" "$root/img/logo.png"

cat > "$root/docs/index.md" <<'MD'
# Index
See [setup](guide/setup.md) and [the logo](../img/logo.png).
Broken: [gone](guide/removed.md), also [x](missing.md#anchor).
External [site](https://example.com/a(b)) is skipped.
MD

link_re='\[([^]]*)\]\(([^)]*)\)'
checked=0
broken=0
while IFS= read -r line; do
    rest=$line
    while [[ $rest =~ $link_re ]]; do
        label=${BASH_REMATCH[1]}
        target=${BASH_REMATCH[2]}
        rest=${rest#*"${BASH_REMATCH[0]}"}
        case $target in
            http*|mailto:*) continue ;;
        esac
        target=${target%%#*}
        (( checked++ ))
        path="$root/docs/$target"
        if [[ -e $path ]]; then
            printf 'ok     %-12s %s\n' "$label" "$target"
        else
            printf 'BROKEN %-12s %s\n' "$label" "$target"
            (( broken++ ))
        fi
    done
done < "$root/docs/index.md"
echo "checked=$checked broken=$broken"
(( broken == 0 ))

# === realistic10__07_stats_percentile ===
#!/bin/bash
raw="42 7 19 88 3 15 61 23 50 9 34 77"
read -ra vals <<< "$raw"
mapfile -t sorted < <(printf '%s\n' "${vals[@]}" | sort -n)
n=${#sorted[@]}
echo "count=$n"
echo "min=${sorted[0]} max=${sorted[-1]}"

sum=0
for v in "${sorted[@]}"; do
    sum=$(( sum + v ))
done
mean10=$(( sum * 10 / n ))
echo "mean=$(( mean10 / 10 )).$(( mean10 % 10 ))"

if (( n % 2 )); then
    median=${sorted[n/2]}
else
    lo=${sorted[n/2-1]}
    hi=${sorted[n/2]}
    median=$(( (lo + hi) / 2 ))
fi
echo "median=$median"

percentile() {
    local p=$1 idx
    idx=$(( (p * (n - 1) + 50) / 100 ))
    echo "${sorted[idx]}"
}
for p in 10 25 75 90; do
    printf 'p%-3d %s\n' "$p" "$(percentile "$p")"
done

echo "top3: ${sorted[@]: -3}"
echo "middle: ${sorted[@]:4:3}"
echo "tail-after-5: ${sorted[*]:5}"

declare -A bucket
for v in "${sorted[@]}"; do
    b=$(( v / 25 * 25 ))
    (( bucket[$b]++ ))
done
for k in $(printf '%s\n' "${!bucket[@]}" | sort -n); do
    printf '%3d-%-3d %s\n' "$k" "$(( k + 24 ))" "$(printf '#%.0s' $(seq 1 "${bucket[$k]}"))"
done

# === realistic10__08_service_health ===
#!/bin/bash
set -o pipefail
status_file=$(mktemp)
trap 'rm -f "$status_file"' EXIT
cat > "$status_file" <<'EOF'
api        up      120ms
db         up      15ms
cache      degraded 900ms
worker     down    -
search     up      48ms
mailer     timeout 5000ms
cdn        up      22ms
EOF

declare -A counts
failures=0
report=""
while read -r svc state latency; do
    [[ $svc == \#* ]] && continue
    case "$state" in
        up)       level=OK ;;
        degraded) level=WARN ;;
        down|timeout) level=FAIL ;;
        *)        level=UNKNOWN ;;
    esac
    (( counts[$level]++ ))
    if [[ $level == FAIL ]]; then
        (( failures++ ))
    fi
    ms=${latency%ms}
    if [[ $ms =~ ^[0-9]+$ ]] && (( ms > 500 )); then
        slow=" (slow)"
    else
        slow=""
    fi
    report+=$(printf '%-8s %-10s %s%s' "$svc" "$level" "$latency" "$slow")$'\n'
done < "$status_file"

printf '%s' "$report" | sort -k2,2 | column -t 2>/dev/null || printf '%s' "$report" | sort -k2,2
echo
for level in OK WARN FAIL UNKNOWN; do
    printf '%-8s %d\n' "$level:" "${counts[$level]:-0}"
done

worst=OK
for svc in api db cache worker; do
    grep -q "^$svc " "$status_file" && worst=$(grep "^$svc " "$status_file" | awk '{print $2}')
done
echo "last checked-state of core: $worst"

if (( failures > 0 )); then
    echo "exiting with $failures failure(s)" >&2
fi
exit "$failures"

# === realistic10__09_changelog_group ===
#!/bin/bash
commits=$(cat <<'EOF'
feat(parser): support nested blocks
fix(cli): exit 2 on bad flag
docs: clarify install steps
feat!: drop python 2 support
chore: bump deps
fix(parser): handle empty input
refactor(core): split lexer
feat(cli): add --quiet flag
EOF
)
re='^([a-z]+)(\(([^)]+)\))?(!)?: (.+)$'
declare -A groups
declare -A titles=([feat]="Features" [fix]="Bug fixes" [docs]="Documentation" [refactor]="Refactoring")
order=(feat fix docs refactor)
breaking=()
other=0
while IFS= read -r msg; do
    [[ -z $msg ]] && continue
    if [[ $msg =~ $re ]]; then
        type=${BASH_REMATCH[1]}
        scope=${BASH_REMATCH[3]}
        bang=${BASH_REMATCH[4]}
        subject=${BASH_REMATCH[5]}
        line="- ${scope:+**$scope**: }$subject"
        if [[ -n $bang ]]; then
            breaking+=("$subject")
        fi
        if [[ -n ${titles[$type]:-} ]]; then
            groups[$type]+="$line"$'\n'
        else
            (( other++ ))
        fi
    else
        echo "unparsed: $msg" >&2
        (( other++ ))
    fi
done <<< "$commits"

for t in "${order[@]}"; do
    [[ -z ${groups[$t]:-} ]] && continue
    echo "## ${titles[$t]}"
    printf '%s' "${groups[$t]}"
    echo
done
if (( ${#breaking[@]} )); then
    echo "## Breaking"
    for b in "${breaking[@]}"; do echo "- $b"; done
    echo
fi
echo "uncategorized: $other"

# === realistic10__10_fixed_width ===
#!/bin/bash
# layout: id(4) name(10) qty(3) price(7) code(2)
records=$(cat <<'EOF'
0001Widget    0120019.99AB
0002Gadget    0030104.50CD
0003Thingamaj 1000002.25AB
0004Bolt      0000000.05ZZ
EOF
)
declare -a layout=(4 10 3 7 2)
declare -a names=(id name qty price code)

field_offsets() {
    local off=0 w
    offsets=()
    for w in "${layout[@]}"; do
        offsets+=("$off")
        (( off += w ))
    done
    reclen=$off
}
field_offsets
echo "record length: $reclen, fields: ${#layout[@]}"

total=0
i=0
while IFS= read -r rec; do
    (( ${#rec} == reclen )) || { echo "bad length on line $((i+1)): ${#rec}" >&2; continue; }
    declare -A row=()
    for k in "${!layout[@]}"; do
        val=${rec:${offsets[k]}:${layout[k]}}
        val=${val%% *}
        row[${names[k]}]=$val
    done
    qty=$(( 10#${row[qty]} ))
    price=${row[price]#0}
    price=${price/./}
    cents=$(( 10#$price ))
    line=$(( qty * cents ))
    total=$(( total + line ))
    printf '%-4s %-10s qty=%3d unit=%5s line=%d.%02d\n' \
        "${row[id]}" "${row[name]}" "$qty" "${row[price]}" $(( line / 100 )) $(( line % 100 ))
    unset row
    (( i++ ))
done <<< "$records"
printf 'TOTAL: %d.%02d over %d records\n' $(( total / 100 )) $(( total % 100 )) "$i"

# === realistic10__11_ring_tail ===
#!/bin/bash
tail_n() {
    local n=$1 file=$2 i=0 count=0 line
    local -a ring=()
    while IFS= read -r line; do
        ring[i % n]=$line
        (( i++ ))
    done < "$file"
    count=$i
    local start=0
    if (( count > n )); then
        start=$(( count % n ))
    fi
    local taken=$(( count < n ? count : n ))
    for (( j = 0; j < taken; j++ )); do
        printf '%s\n' "${ring[(start + j) % n]}"
    done
    return $(( count > n ? 1 : 0 ))
}

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
for k in $(seq 1 12); do
    echo "line $k: $(( k * k ))"
done > "$tmp"

echo "--- last 4"
tail_n 4 "$tmp"
echo "status=$?"
echo "--- last 20"
tail_n 20 "$tmp"
echo "status=$?"

: > "$tmp"
echo "--- empty"
tail_n 3 "$tmp"
echo "status=$?"

# === realistic10__12_acl_match ===
#!/bin/bash
acl=$(cat <<'EOF'
# user-pattern  action  path-glob
alice*   allow  /srv/www/*
bob      allow  /srv/www/public/*
*        deny   /srv/www/secret*
dev-?    allow  /srv/*
admin    allow  *
EOF
)

check() {
    local user=$1 path=$2 pat action glob verdict="deny" rule="(default)"
    while read -r pat action glob; do
        [[ -z $pat || $pat == \#* ]] && continue
        if [[ $user == $pat && $path == $glob ]]; then
            verdict=$action
            rule="$pat $glob"
            break
        fi
    done <<< "$acl"
    printf '%-8s %-22s %-5s via %s\n' "$user" "$path" "$verdict" "$rule"
    [[ $verdict == allow ]]
}

requests=(
    "alice:/srv/www/index.html"
    "alice:/srv/www/secret.key"
    "bob:/srv/www/public/a.css"
    "bob:/srv/www/private/x"
    "dev-1:/srv/app"
    "dev-12:/srv/app"
    "admin:/etc/shadow"
    "carol:/srv/www/secret-plan"
)
allowed=0
for req in "${requests[@]}"; do
    user=${req%%:*}
    path=${req#*:}
    if check "$user" "$path"; then
        (( allowed++ ))
    fi
done
echo "allowed $allowed of ${#requests[@]}"

# === realistic10__13_state_save_restore ===
#!/bin/bash
state_dir=$(mktemp -d)
trap 'rm -rf "$state_dir"' EXIT
state_file="$state_dir/session.state"

save_state() {
    local var
    : > "$state_file"
    for var in "$@"; do
        if [[ -n ${!var+set} ]]; then
            printf '%s=%q\n' "$var" "${!var}" >> "$state_file"
        else
            printf '# %s unset\n' "$var" >> "$state_file"
        fi
    done
}

user_name="O'Neil & Sons"
project="my project/alpha"
tags=("red" "a b" 'quo"te')
retries=3
empty=""
save_state user_name project retries empty missing_one

echo "--- state file"
cat "$state_file"

unset user_name project retries empty
user_name=old
source "$state_file"
echo "restored: user_name=[$user_name] project=[$project]"
echo "retries=[$retries] empty=[${empty-unset}]"

printf 'quoted: %q\n' "$user_name"
echo "len=${#project} upper=${project^^}"

declare -p tags
mapfile -t lines < <(printf '%s\n' "${tags[@]}")
echo "tag lines: ${#lines[@]}"
for t in "${lines[@]}"; do
    printf '[%s]\n' "$t"
done

# === realistic10__14_life_nameref ===
#!/bin/bash
W=6
H=5
gen=0

cell_get() {
    local -n _g=$1
    local x=$2 y=$3
    (( x < 0 || y < 0 || x >= W || y >= H )) && { echo 0; return; }
    echo "${_g[y * W + x]}"
}

step() {
    local -n src=$1 dst=$2
    local x y n dx dy alive
    for (( y = 0; y < H; y++ )); do
        for (( x = 0; x < W; x++ )); do
            n=0
            for dy in -1 0 1; do
                for dx in -1 0 1; do
                    (( dx == 0 && dy == 0 )) && continue
                    alive=$(cell_get "$1" $(( x + dx )) $(( y + dy )))
                    (( n += alive ))
                done
            done
            cur=${src[y * W + x]}
            if (( cur && (n == 2 || n == 3) )) || (( !cur && n == 3 )); then
                dst[y * W + x]=1
            else
                dst[y * W + x]=0
            fi
        done
    done
}

show() {
    local -n _s=$1
    local x y row
    for (( y = 0; y < H; y++ )); do
        row=""
        for (( x = 0; x < W; x++ )); do
            if (( _s[y * W + x] )); then row+="#"; else row+="."; fi
        done
        printf '%s\n' "$row"
    done
}

grid_a=(0 0 0 0 0 0
        0 0 1 0 0 0
        0 0 0 1 0 0
        0 1 1 1 0 0
        0 0 0 0 0 0)
grid_b=()
for (( i = 0; i < W * H; i++ )); do grid_b[i]=0; done

echo "gen 0"
show grid_a
for g in 1 2; do
    if (( g % 2 )); then
        step grid_a grid_b
        echo "gen $g"; show grid_b
    else
        step grid_b grid_a
        echo "gen $g"; show grid_a
    fi
done
alive=0
for v in "${grid_a[@]}"; do (( alive += v )); done
echo "alive after 2 gens: $alive"

# === realistic2__01_mini_test ===
#!/bin/bash
# Mini unit-test framework
PASS=0
FAIL=0
TESTS_RUN=0
LAST_MSG=""

function fail_msg() {
    LAST_MSG="$1"
    echo "  FAIL: $1"
}

assert_eq() {
    local expected="$1"
    local actual="$2"
    local label="${3:-assert_eq}"
    TESTS_RUN=$((TESTS_RUN + 1))
    if [ "$expected" == "$actual" ]; then
        PASS=$((PASS + 1))
        return 0
    fi
    FAIL=$((FAIL + 1))
    fail_msg "$label: expected '$expected', got '$actual'"
    return 1
}

assert_true() {
    TESTS_RUN=$((TESTS_RUN+1))
    if eval "$1"; then
        PASS=$((PASS+1))
    else
        FAIL=$((FAIL+1))
        fail_msg "assert_true failed: $1"
    fi
}

assert_contains() {
    TESTS_RUN=$((TESTS_RUN + 1))
    case "$2" in
        *"$1"*) PASS=$((PASS + 1)) ;;
        *) FAIL=$((FAIL + 1)); fail_msg "'$2' does not contain '$1'" ;;
    esac
}

summary() {
    echo "----"
    echo "ran=$TESTS_RUN passed=$PASS failed=$FAIL"
    if [ "$FAIL" -gt 0 ]; then
        echo "RESULT: FAILED"
        return 1
    fi
    echo "RESULT: OK"
    return 0
}

add() { echo $(( $1 + $2 )); }
upper() { printf '%s' "$1" | tr 'a-z' 'A-Z'; }
greet() { echo "hello, ${1:-world}"; }
divide() {
    if [ "$2" -eq 0 ]; then
        return 2
    fi
    echo $(( $1 / $2 ))
}

echo "suite: arithmetic"
assert_eq 5 "$(add 2 3)" "add 2 3"
assert_eq 0 "$(add -1 1)" "add -1 1"
assert_eq 7 "$(divide 21 3)" "divide 21 3"

divide 1 0
assert_eq 2 "$?" "divide by zero status"

echo "suite: strings"
assert_eq "ABC" "$(upper abc)" "upper"
assert_eq "hello, world" "$(greet)" "greet default"
assert_eq "hello, bob" "$(greet bob)" "greet bob"
assert_contains "ell" "hello" "contains ell"
assert_contains "xyz" "hello" "contains xyz"

echo "suite: truth"
assert_true "[ 3 -gt 2 ]"
assert_true "[[ -z '' ]]"
assert_true "false"
assert_eq "x" "y" "deliberate mismatch"

summary
exit $?

# === realistic2__02_ini_parser ===
#!/bin/bash
# INI parser with sections, storing values in an associative array
declare -A CONF
SECTIONS=()

trim() {
    local s="$1"
    s="${s#"${s%%[![:space:]]*}"}"
    s="${s%"${s##*[![:space:]]}"}"
    printf '%s' "$s"
}

parse_ini() {
    local current=""
    local line key value
    local lineno=0
    while IFS= read -r line; do
        lineno=$((lineno + 1))
        line=$(trim "$line")
        case "$line" in
            ""|\#*|\;*) continue ;;
            \[*\])
                current="${line#[}"
                current="${current%]}"
                SECTIONS+=("$current")
                ;;
            *=*)
                if [ -z "$current" ]; then
                    echo "line $lineno: key outside section" >&2
                    return 3
                fi
                key="$(trim "${line%%=*}")"
                value="$(trim "${line#*=}")"
                CONF["$current.$key"]="$value"
                ;;
            *)
                echo "line $lineno: syntax error: $line" >&2
                return 4
                ;;
        esac
    done
}

get_val() {
    local k="$1"
    local default="$2"
    if [[ -v CONF[$k] ]]; then
        echo "${CONF[$k]}"
    else
        echo "$default"
    fi
}

parse_ini <<'INI'
; global comment
[server]
host = example.local
port = 8080
  debug=  true  

# another comment
[paths]
root = /srv/www
logs=/var/log/app
[empty]
INI
status=$?
echo "parse status: $status"
echo "sections: ${SECTIONS[*]}"
echo "host=$(get_val server.host none)"
echo "port=$(get_val server.port none)"
echo "debug=$(get_val server.debug none)"
echo "logs=$(get_val paths.logs none)"
echo "missing=$(get_val server.missing fallback)"

for k in "${!CONF[@]}"; do
    echo "$k"
done | sort

parse_ini <<'INI'
[ok]
a = 1
orphan line without equals
INI
echo "second status: $?"

parse_ini <<'INI'
k = v
INI
echo "third status: $?"

# === realistic2__03_state_machine ===
#!/bin/bash
# Traffic-light-ish state machine driven by an event list
STATE="idle"
TRANSITIONS=0
LOG=""

set_state() {
    local next="$1"
    LOG+="$STATE->$next "
    STATE="$next"
    TRANSITIONS=$((TRANSITIONS + 1))
}

handle_event() {
    local ev="$1"
    case "$STATE:$ev" in
        idle:start)      set_state running ;;
        running:pause)   set_state paused ;;
        paused:resume)   set_state running ;;
        running:stop|paused:stop) set_state stopped ;;
        stopped:reset)   set_state idle ;;
        *)
            echo "ignored '$ev' in state $STATE"
            return 1
            ;;
    esac
    return 0
}

run_events() {
    local ev rc=0 errors=0
    for ev in "$@"; do
        if handle_event "$ev"; then
            :
        else
            errors=$((errors + 1))
        fi
    done
    echo "errors=$errors"
    return $errors
}

EVENTS=(start pause pause resume stop reset bogus start)
run_events "${EVENTS[@]}"
rc=$?
echo "final=$STATE transitions=$TRANSITIONS rc=$rc"
echo "log: $LOG"

is_terminal() {
    [[ "$1" == stopped ]] && return 0
    return 1
}

if is_terminal "$STATE"; then
    echo "terminal"
else
    echo "not terminal"
fi

STATE=running
run_events stop
echo "after stop: $STATE"
exit "$rc"

# === realistic2__04_text_adventure ===
#!/bin/bash
# Text adventure driven by a here-string of commands
ROOM="hall"
INVENTORY=()
MOVES=0
declare -A EXITS
EXITS[hall,north]="library"
EXITS[hall,east]="kitchen"
EXITS[library,south]="hall"
EXITS[kitchen,west]="hall"
EXITS[kitchen,down]="cellar"
declare -A ITEMS
ITEMS[library]="book"
ITEMS[kitchen]="knife lamp"
ITEMS[cellar]="key"

say() { printf '%s\n' "$*"; }

describe() {
    local items="${ITEMS[$ROOM]:-nothing}"
    say "You are in the $ROOM. You see: $items."
}

has_item() {
    local it
    for it in "${INVENTORY[@]}"; do
        [[ "$it" == "$1" ]] && return 0
    done
    return 1
}

take_item() {
    local item="$1"
    local here=" ${ITEMS[$ROOM]} "
    if [[ "$here" != *" $item "* ]]; then
        say "There is no $item here."
        return 1
    fi
    INVENTORY+=("$item")
    ITEMS[$ROOM]="$(echo "$here" | sed "s/ $item / /" | xargs)"
    say "Taken: $item"
}

go() {
    local dir="$1"
    local dest="${EXITS[$ROOM,$dir]}"
    if [ -z "$dest" ]; then
        say "You cannot go $dir."
        return 1
    fi
    if [ "$dest" = cellar ] && ! has_item lamp; then
        say "Too dark to go down."
        return 1
    fi
    ROOM=$dest
    MOVES=$((MOVES+1))
    describe
}

process() {
    local verb obj
    read -r verb obj <<< "$1"
    case $verb in
        go|walk) go "$obj" ;;
        take|get) take_item "$obj" ;;
        look) describe ;;
        inv)
            if [ ${#INVENTORY[@]} -eq 0 ]; then
                say "You carry nothing."
            else
                say "You carry: ${INVENTORY[*]}"
            fi ;;
        *) say "I do not understand '$verb'." ; return 2 ;;
    esac
}

describe
errs=0
while IFS= read -r cmd; do
    [ -z "$cmd" ] && continue
    say "> $cmd"
    process "$cmd" || errs=$((errs+1))
done <<'CMDS'
look
go east
take knife
take spoon
take lamp
go west
go north
take book
go south
go east
take lamp
go west
go east
go down
dance
inv
CMDS
say "moves=$MOVES errors=$errs"
say "final room: $ROOM"
exit $(( errs > 0 ? 1 : 0 ))

# === realistic2__05_toposort ===
#!/bin/bash
# Topological sort of build dependencies (Kahn's algorithm)
declare -A DEPS
declare -A INDEG
ORDER=()
CYCLE=0

add_dep() {
    local target=$1 dep=$2
    DEPS[$target]+="$dep "
    INDEG[$target]=$(( ${INDEG[$target]:-0} + 1 ))
    INDEG[$dep]=${INDEG[$dep]:-0}
}

list_nodes() {
    local n
    for n in "${!INDEG[@]}"; do
        echo "$n"
    done | sort
}

toposort() {
    local -a queue=()
    local node dep
    declare -A remaining
    for node in $(list_nodes); do
        remaining[$node]=${INDEG[$node]}
        if [ "${remaining[$node]}" -eq 0 ]; then
            queue+=("$node")
        fi
    done
    while [ ${#queue[@]} -gt 0 ]; do
        node=${queue[0]}
        queue=("${queue[@]:1}")
        ORDER+=("$node")
        for dependent in $(list_nodes); do
            case " ${DEPS[$dependent]} " in
                *" $node "*)
                    remaining[$dependent]=$(( remaining[$dependent] - 1 ))
                    if [ "${remaining[$dependent]}" -eq 0 ]; then
                        queue+=("$dependent")
                    fi
                    ;;
            esac
        done
    done
    if [ "${#ORDER[@]}" -ne "${#INDEG[@]}" ]; then
        CYCLE=1
        return 1
    fi
    return 0
}

add_dep app lib_net
add_dep app lib_core
add_dep lib_net lib_core
add_dep lib_net util
add_dep lib_core util
add_dep tests app
add_dep docs util

if toposort; then
    echo "order: ${ORDER[*]}"
else
    echo "cycle detected"
fi

ORDER=()
add_dep util tests
if toposort; then
    echo "order2: ${ORDER[*]}"
else
    echo "cycle detected (cyc=$CYCLE)"
fi
echo "count=${#ORDER[@]}"
[ "$CYCLE" -eq 1 ] && exit 5
exit 0

# === realistic2__06_matmul ===
#!/bin/bash
# Matrix multiplication using flat arrays
ROWS_A=0; COLS_A=0
ROWS_B=0; COLS_B=0
declare -a A B C

load_matrix() {
    local name=$1 r=0 c=0 line val
    local -n target=$name
    target=()
    while read -r line; do
        c=0
        for val in $line; do
            target[r * 100 + c]=$val
            c=$((c+1))
        done
        r=$((r+1))
        if [ $c -gt 0 ] && [ "$name" = A ]; then COLS_A=$c; fi
        if [ "$name" = B ]; then COLS_B=$c; fi
    done
    if [ "$name" = A ]; then ROWS_A=$r; else ROWS_B=$r; fi
}

multiply() {
    if [ "$COLS_A" -ne "$ROWS_B" ]; then
        echo "dimension mismatch: ${COLS_A}x${ROWS_B}" >&2
        return 1
    fi
    local i j k sum
    for ((i = 0; i < ROWS_A; i++)); do
        for ((j = 0; j < COLS_B; j++)); do
            sum=0
            for ((k = 0; k < COLS_A; k++)); do
                sum=$(( sum + A[i*100+k] * B[k*100+j] ))
            done
            C[i*100+j]=$sum
        done
    done
}

show() {
    local rows=$1 cols=$2 name=$3 i j line
    local -n m=$name
    for ((i = 0; i < rows; i++)); do
        line=""
        for ((j = 0; j < cols; j++)); do
            line+=$(printf '%4s' "${m[i*100+j]}")
        done
        echo "$line"
    done
}

load_matrix A <<'EOF_A'
1 2 3
4 5 6
EOF_A
load_matrix B <<'EOF_B'
7 8
9 10
11 12
EOF_B

echo "A is ${ROWS_A}x${COLS_A}, B is ${ROWS_B}x${COLS_B}"
multiply
show "$ROWS_A" "$COLS_B" C
trace=0
for ((i = 0; i < ROWS_A; i++)); do
    trace=$(( trace + C[i*100+i] ))
done
echo "trace(C) = $trace"

ROWS_B=5
multiply || echo "multiply failed with $?"

# === realistic2__07_bank ===
#!/bin/bash
# Bank account simulation with validation returning status codes
declare -A BALANCE
declare -A OWNER
LEDGER_COUNT=0
readonly OK=0 E_NOACCT=10 E_FUNDS=11 E_AMOUNT=12 E_EXISTS=13

validate_amount() {
    local amt="$1"
    if [[ ! "$amt" =~ ^[0-9]+$ ]]; then
        return $E_AMOUNT
    fi
    if (( amt <= 0 )); then
        return $E_AMOUNT
    fi
    return $OK
}

account_exists() {
    [[ -n "${BALANCE[$1]+set}" ]]
}

open_account() {
    local id=$1 owner=$2
    if account_exists "$id"; then
        return $E_EXISTS
    fi
    BALANCE[$id]=0
    OWNER[$id]=$owner
    return $OK
}

deposit() {
    local id=$1 amt=$2
    account_exists "$id" || return $E_NOACCT
    validate_amount "$amt" || return $?
    BALANCE[$id]=$(( BALANCE[$id] + amt ))
    LEDGER_COUNT=$((LEDGER_COUNT + 1))
    return $OK
}

withdraw() {
    local id=$1 amt=$2
    account_exists "$id" || return $E_NOACCT
    validate_amount "$amt" || return $?
    if (( BALANCE[$id] < amt )); then
        return $E_FUNDS
    fi
    BALANCE[$id]=$(( BALANCE[$id] - amt ))
    LEDGER_COUNT=$((LEDGER_COUNT + 1))
}

transfer() {
    local from=$1 to=$2 amt=$3
    withdraw "$from" "$amt" || { echo "transfer aborted: $?"; return $?; }
    deposit "$to" "$amt" || {
        local rc=$?
        deposit "$from" "$amt"
        echo "rolled back ($rc)"
        return $rc
    }
    return 0
}

report() {
    local id
    for id in alice bob carol; do
        if account_exists "$id"; then
            printf '%-6s %-8s %6d\n' "$id" "${OWNER[$id]}" "${BALANCE[$id]}"
        fi
    done
}

open_account alice Smith
open_account bob Jones
open_account alice Dup
echo "dup status: $?"
deposit alice 500; echo "deposit: $?"
deposit alice -5; echo "neg deposit: $?"
deposit alice abc; echo "text deposit: $?"
withdraw bob 10; echo "overdraw: $?"
transfer alice bob 120; echo "transfer: $?"
transfer alice dave 10; echo "to unknown: $?"
report
echo "ledger=$LEDGER_COUNT"
withdraw carol 1; s=$?
echo "carol status: $s"
[ $s -eq $E_NOACCT ] && exit 0
exit 1

# === realistic2__08_table_fmt ===
#!/bin/bash
# Table formatter using printf widths
declare -a HEADERS=(Name Qty Price Total)
declare -a ROWS=()
WIDTHS=()

add_row() {
    ROWS+=("$1|$2|$3")
}

calc_widths() {
    local i w
    for i in "${!HEADERS[@]}"; do
        WIDTHS[$i]=${#HEADERS[$i]}
    done
    local row cells idx
    for row in "${ROWS[@]}"; do
        IFS='|' read -r -a cells <<< "$row"
        cells+=("$(( cells[1] * cells[2] ))")
        for idx in "${!cells[@]}"; do
            w=${#cells[$idx]}
            if (( w > WIDTHS[idx] )); then
                WIDTHS[$idx]=$w
            fi
        done
    done
}

print_line() {
    local i
    for i in "${!WIDTHS[@]}"; do
        printf '+'
        printf '%*s' $((WIDTHS[i] + 2)) '' | tr ' ' '-'
    done
    printf '+\n'
}

print_row() {
    local i=0 cell
    for cell in "$@"; do
        if [ $i -eq 0 ]; then
            printf '| %-*s ' "${WIDTHS[i]}" "$cell"
        else
            printf '| %*s ' "${WIDTHS[i]}" "$cell"
        fi
        i=$((i+1))
    done
    printf '|\n'
}

add_row apple 3 12
add_row melon 1 250
add_row kiwi 12 7
add_row "dragon fruit" 2 1999

calc_widths
print_line
print_row "${HEADERS[@]}"
print_line
for row in "${ROWS[@]}"; do
    IFS='|' read -r name qty price <<< "$row"
    print_row "$name" "$qty" "$price" "$(( qty * price ))"
done
print_line

printf '%05.1f|%-5s|%+d\n' 3.14159 ab 42
printf '[%*d]\n' 6 -17
printf '[%-8.3s]\n' abcdef

# === realistic2__09_wordfreq ===
#!/bin/bash
# Word-frequency counter with stopword filtering and top-N output
declare -A FREQ
TOTAL=0
UNIQUE=0
STOP="the a an of and to in is it"

is_stop() {
    local w
    for w in $STOP; do
        [ "$1" = "$w" ] && return 0
    done
    return 1
}

normalize() {
    local t
    t=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z' '\n')
    printf '%s\n' "$t"
}

count_words() {
    local word
    while read -r word; do
        [ -z "$word" ] && continue
        is_stop "$word" && continue
        if [[ -z ${FREQ[$word]} ]]; then
            UNIQUE=$((UNIQUE + 1))
        fi
        FREQ[$word]=$(( ${FREQ[$word]:-0} + 1 ))
        TOTAL=$((TOTAL + 1))
    done
}

top_n() {
    local n=$1 line count word
    while IFS=' ' read -r count word; do
        printf '%3d  %s\n' "$count" "$word"
    done < <(
        for word in "${!FREQ[@]}"; do
            echo "${FREQ[$word]} $word"
        done | sort -k1,1nr -k2,2 | head -n "$n"
    )
}

TEXT="The quick brown fox jumps over the lazy dog. The dog sleeps; the fox runs!
A fox is quick, and a dog is lazy. It is what it is."

normalize "$TEXT" | count_words

echo "total=$TOTAL unique=$UNIQUE"
top_n 5

if [ -n "${FREQ[fox]}" ]; then
    echo "fox appears ${FREQ[fox]} times"
fi

printf '%s\n' "${!FREQ[@]}" | sort | tr '\n' ' ' | fold -s -w 40
echo

longest=""
for w in "${!FREQ[@]}"; do
    if (( ${#w} > ${#longest} )); then
        longest=$w
    fi
done
echo "longest: $longest (${#longest})"

# === realistic2__10_semver ===
#!/bin/bash
# Semantic version comparator
# compare_versions A B -> echoes -1, 0, 1 ; sets CMP_RESULT
CMP_RESULT=0

parse_version() {
    local v="$1"
    v="${v#v}"
    local core="${v%%-*}"
    local pre=""
    if [[ "$v" == *-* ]]; then
        pre="${v#*-}"
    fi
    IFS=. read -r MAJ MIN PAT <<< "$core"
    MAJ=${MAJ:-0}; MIN=${MIN:-0}; PAT=${PAT:-0}
    PRE="$pre"
}

cmp_num() {
    if (( $1 > $2 )); then echo 1
    elif (( $1 < $2 )); then echo -1
    else echo 0
    fi
}

compare_versions() {
    parse_version "$1"
    local a_maj=$MAJ a_min=$MIN a_pat=$PAT a_pre=$PRE
    parse_version "$2"
    local r
    r=$(cmp_num "$a_maj" "$MAJ"); [ "$r" -ne 0 ] && { CMP_RESULT=$r; return; }
    r=$(cmp_num "$a_min" "$MIN"); [ "$r" -ne 0 ] && { CMP_RESULT=$r; return; }
    r=$(cmp_num "$a_pat" "$PAT"); [ "$r" -ne 0 ] && { CMP_RESULT=$r; return; }
    if [[ -z $a_pre && -z $PRE ]]; then CMP_RESULT=0; return; fi
    if [[ -z $a_pre ]]; then CMP_RESULT=1; return; fi
    if [[ -z $PRE ]]; then CMP_RESULT=-1; return; fi
    if [[ "$a_pre" < "$PRE" ]]; then CMP_RESULT=-1
    elif [[ "$a_pre" > "$PRE" ]]; then CMP_RESULT=1
    else CMP_RESULT=0
    fi
}

symbol() {
    case $1 in
        -1) echo "<" ;;
        0) echo "=" ;;
        1) echo ">" ;;
    esac
}

PAIRS=(
    "1.2.3 1.2.4"
    "2.0.0 1.9.9"
    "v1.0 1.0.0"
    "1.0.0-alpha 1.0.0"
    "1.0.0-alpha 1.0.0-beta"
    "3.1 3.1.0"
    "1.10.0 1.9.0"
)

for pair in "${PAIRS[@]}"; do
    set -- $pair
    compare_versions "$1" "$2"
    printf '%-18s %s %s\n' "$1" "$(symbol $CMP_RESULT)" "$2"
done

sorted=$(printf '%s\n' 2.0.0 1.10.0 1.9.0 1.0.0-rc1 1.0.0 | sort -V)
echo "sort -V: $(echo $sorted)"

count_newer=0
for v in 1.0.1 0.9.9 1.0.0; do
    compare_versions "$v" "1.0.0"
    if [ $CMP_RESULT -eq 1 ]; then
        count_newer=$((count_newer + 1))
    fi
done
echo "newer than 1.0.0: $count_newer"
exit $count_newer

# === realistic2__11_calc_list ===
#!/bin/bash
# Calculator that parses expressions from a list
RESULTS=()
ERRORS=0
LAST=0

tokenize() {
    local expr="$1" tok
    TOKENS=()
    while [[ -n "$expr" ]]; do
        expr="${expr#"${expr%%[! ]*}"}"
        [[ -z "$expr" ]] && break
        if [[ "$expr" =~ ^([0-9]+) ]]; then
            TOKENS+=("${BASH_REMATCH[1]}")
        elif [[ "$expr" =~ ^([-+*/()]) ]]; then
            TOKENS+=("${BASH_REMATCH[1]}")
        else
            echo "bad char: ${expr:0:1}" >&2
            return 1
        fi
        expr="${expr:${#BASH_REMATCH[1]}}"
    done
    return 0
}

eval_rpn_like() {
    local -a stack=()
    local t a b
    for t in "$@"; do
        case $t in
            [0-9]*) stack+=("$t") ;;
            [-+*/])
                b=${stack[-1]}; unset 'stack[-1]'
                a=${stack[-1]}; unset 'stack[-1]'
                case $t in
                    +) stack+=($((a + b))) ;;
                    -) stack+=($((a - b))) ;;
                    '*') stack+=($((a * b))) ;;
                    /) if [ "$b" -eq 0 ]; then echo "div by zero" >&2; return 2; fi
                       stack+=($((a / b))) ;;
                esac
                ;;
        esac
    done
    LAST=${stack[0]}
}

to_rpn() {
    local -a out=() ops=()
    local t
    for t in "${TOKENS[@]}"; do
        case $t in
            [0-9]*) out+=("$t") ;;
            '(') ops+=("$t") ;;
            ')')
                while [ ${#ops[@]} -gt 0 ] && [ "${ops[-1]}" != "(" ]; do
                    out+=("${ops[-1]}"); unset 'ops[-1]'
                done
                unset 'ops[-1]' ;;
            *)
                while [ ${#ops[@]} -gt 0 ] && [ "${ops[-1]}" != "(" ]; do
                    out+=("${ops[-1]}"); unset 'ops[-1]'
                done
                ops+=("$t") ;;
        esac
    done
    while [ ${#ops[@]} -gt 0 ]; do
        out+=("${ops[-1]}"); unset 'ops[-1]'
    done
    RPN=("${out[@]}")
}

evaluate() {
    local expr="$1"
    if ! tokenize "$expr"; then
        return 1
    fi
    to_rpn
    eval_rpn_like "${RPN[@]}" || return $?
    echo "$LAST"
}

EXPRS=(
    "1 + 2 * 3"
    "(1 + 2) * 3"
    "10 / (4 - 4)"
    "7 - 2 - 1"
    "2 * (3 + 4) * 5"
    "8 / 2 / 2"
    "3 # 4"
)

for e in "${EXPRS[@]}"; do
    if out=$(evaluate "$e" 2>&1); then
        RESULTS+=("$e = $out")
    else
        ERRORS=$((ERRORS + 1))
        RESULTS+=("$e : error $?")
    fi
done

printf '%s\n' "${RESULTS[@]}"
echo "errors: $ERRORS"
exit $ERRORS

# === realistic2__12_inventory ===
#!/bin/bash
# Inventory system with associative arrays
declare -A STOCK PRICE CATEGORY
declare -A LOW_STOCK_WARN
THRESHOLD=5
EVENTS_APPLIED=0

add_item() {
    local sku="$1" name="$2" qty="$3" price="$4" cat="${5:-misc}"
    if [[ -n ${STOCK[$sku]} ]]; then
        echo "duplicate sku $sku" >&2
        return 1
    fi
    STOCK[$sku]=$qty
    PRICE[$sku]=$price
    CATEGORY[$sku]=$cat
    NAMES[$sku]=$name
    EVENTS_APPLIED=$((EVENTS_APPLIED + 1))
}
declare -A NAMES

remove_stock() {
    local sku=$1 n=$2
    local have=${STOCK[$sku]:-}
    if [ -z "$have" ]; then
        return 4
    fi
    if (( have < n )); then
        return 5
    fi
    STOCK[$sku]=$(( have - n ))
    if (( STOCK[$sku] < THRESHOLD )); then
        LOW_STOCK_WARN[$sku]=1
    fi
    EVENTS_APPLIED=$((EVENTS_APPLIED + 1))
    return 0
}

restock() {
    local sku=$1 n=$2
    [[ -v STOCK[$sku] ]] || return 4
    STOCK[$sku]=$(( STOCK[$sku] + n ))
    unset 'LOW_STOCK_WARN[$sku]'
    EVENTS_APPLIED=$((EVENTS_APPLIED + 1))
}

value_of() {
    local sku total=0
    for sku in "$@"; do
        total=$(( total + STOCK[$sku] * PRICE[$sku] ))
    done
    echo "$total"
}

by_category() {
    local cat=$1 sku
    local -a members=()
    for sku in "${!CATEGORY[@]}"; do
        if [ "${CATEGORY[$sku]}" = "$cat" ]; then
            members+=("$sku")
        fi
    done
    echo "${#members[@]} item(s) in $cat"
}

add_item A100 "Widget" 10 3 tools
add_item B200 "Gadget" 4 25 toys
add_item C300 "Doohickey" 20 1
add_item A100 "Dup" 1 1
echo "dup rc=$?"

remove_stock A100 7; echo "rc=$? A100 now ${STOCK[A100]}"
remove_stock B200 9; echo "rc=$? (insufficient)"
remove_stock Z999 1; echo "rc=$? (unknown)"
restock B200 10; echo "rc=$? B200 now ${STOCK[B200]}"
remove_stock A100 1; echo "rc=$?"

echo "value: $(value_of A100 B200 C300)"
by_category tools
by_category misc

echo "low stock: ${!LOW_STOCK_WARN[*]}"
for sku in $(printf '%s\n' "${!STOCK[@]}" | sort); do
    printf '%-6s %-10s qty=%3d price=%5.2f\n' "$sku" "${NAMES[$sku]}" "${STOCK[$sku]}" "${PRICE[$sku]}"
done
echo "events=$EVENTS_APPLIED"
[ ${#LOW_STOCK_WARN[@]} -eq 0 ] && exit 0
exit 3

# === realistic3__02_config_parser ===
#!/usr/bin/env bash
# key = value config with comments, sections, quoting
declare -A cfg
section=""
config_text='
# global settings
name = "demo app"
debug=false   # inline comment
[server]
host = localhost
port=8080
  timeout =  30
[paths]
root=/var/www
logs = ${root}/logs
'
while IFS= read -r line; do
    line="${line%%#*}"
    line="${line#"${line%%[![:space:]]*}"}"
    line="${line%"${line##*[![:space:]]}"}"
    [[ -z $line ]] && continue
    if [[ $line =~ ^\[([a-z]+)\]$ ]]; then
        section=${BASH_REMATCH[1]}
        continue
    fi
    if [[ $line == *=* ]]; then
        key=${line%%=*}
        val=${line#*=}
        key=${key%"${key##*[! ]}"}
        val=${val# }
        val=${val//\"/}
        [[ -n $section ]] && key="$section.$key"
        cfg[$key]=$val
    fi
done <<< "$config_text"

for k in $(printf '%s\n' "${!cfg[@]}" | sort); do
    printf '%-14s => [%s]\n' "$k" "${cfg[$k]}"
done
echo "count=${#cfg[@]}"
port=${cfg[server.port]:-9999}
echo "port+1=$((port + 1))"
echo "missing=${cfg[nope]:-default}"

# === realistic3__03_backup_rotate ===
#!/bin/bash
# backup rotation inside a temp dir
set -u
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work" || exit 1
mkdir data
for i in 1 2 3 4 5; do
    printf 'payload %d\n' "$i" > "data/file$i.txt"
done
keep=3
backup_dir=backups
mkdir -p "$backup_dir"
make_backup() {
    local n=$1 name
    name="$backup_dir/snap_$(printf '%03d' "$n").tar"
    tar -cf "$name" -C data . 2>/dev/null || { echo "tar failed"; return 1; }
    echo "created $name"
}
rotate() {
    local -a snaps
    snaps=( $(ls "$backup_dir" | sort) )
    local total=${#snaps[@]}
    local excess=$(( total - keep ))
    if (( excess > 0 )); then
        for s in "${snaps[@]:0:excess}"; do
            rm -f -- "$backup_dir/$s"
            echo "removed $s"
        done
    fi
    echo "remaining: ${#snaps[@]} -> $(( total > keep ? keep : total ))"
}
for n in 1 2 3 4 5; do
    make_backup "$n" || break
    rotate > /dev/null
done
rotate
ls "$backup_dir" | sed 's/^/  /'
echo "data files: $(ls data | wc -l | tr -d ' ')"

# === realistic3__04_csv_report ===
#!/bin/bash
# CSV report: totals per category, with quoted fields
data='region,category,amount,note
north,books,12.50,"hardcover, large"
south,toys,7.25,
north,toys,3.00,gift
east,books,20,"ok"
south,books,0.75,used
east,toys,11.10,"multi
word"
'
declare -A total count
header=1
ncols=0
while IFS=, read -r region cat amount note; do
    if (( header )); then
        header=0
        ncols=4
        continue
    fi
    [[ $region ]] || continue
    total[$cat]=$(awk -v a="${total[$cat]:-0}" -v b="$amount" 'BEGIN { printf "%.2f", a + b }')
    count[$cat]=$(( ${count[$cat]:-0} + 1 ))
done <<< "$data"

echo "columns: $ncols"
for cat in "${!total[@]}"; do
    echo "$cat: n=${count[$cat]} sum=${total[$cat]}"
done | sort
grand=0
for v in "${total[@]}"; do
    grand=$(echo "$grand + $v" | bc)
done
echo "grand total: $grand"

# === realistic3__05_state_machine_tokens ===
#!/bin/bash
# tokenizer state machine for a tiny expression language
input='foo = 12 + bar*3 ;  "str lit" x'
state=start
tokens=()
buf=""
flush() {
    if [[ -n $buf ]]; then
        tokens+=("$1:$buf")
        buf=""
    fi
}
i=0
len=${#input}
while (( i < len )); do
    c=${input:i:1}
    case $state in
        start)
            case $c in
                [[:space:]]) ;;
                [A-Za-z_]) buf=$c; state=ident ;;
                [0-9]) buf=$c; state=number ;;
                '"') state=string ;;
                *) tokens+=("op:$c") ;;
            esac ;;
        ident)
            if [[ $c == [A-Za-z0-9_] ]]; then buf+=$c
            else flush ident; state=start; continue; fi ;;
        number)
            if [[ $c =~ [0-9] ]]; then buf+=$c
            else flush num; state=start; continue; fi ;;
        string)
            if [[ $c == '"' ]]; then
                tokens+=("str:[$buf]"); buf=""; state=start
            else buf+=$c; fi ;;
    esac
    (( i++ ))
done
flush ident
[[ $state == ident ]] && flush ident
printf '%s\n' "${tokens[@]}"
echo "total=${#tokens[@]} final_state=$state"

# === realistic3__06_semver_sort ===
#!/bin/bash
# semver compare and sort using a custom comparator
function semver_key {
    local v=${1#v}
    v=${v%%[-+]*}
    local IFS=.
    local -a parts=($v)
    printf '%05d%05d%05d' "${parts[0]:-0}" "${parts[1]:-0}" "${parts[2]:-0}"
}
function is_prerelease {
    [[ $1 == *-* ]] && echo yes || echo no
}
versions=(1.2.10 v1.10.0 1.9.9 2.0.0-rc1 2.0.0 0.9.1 1.2.3-beta)
sorted=$(for v in "${versions[@]}"; do
    echo "$(semver_key "$v") $v"
done | sort | cut -d' ' -f2)
i=1
while read -r v; do
    printf '%2d. %-12s pre=%s\n' "$i" "$v" "$(is_prerelease "$v")"
    ((i++))
done <<< "$sorted"
newest=$(tail -n 1 <<< "$sorted")
echo "newest candidate: ${newest}"
if [ "$(semver_key 1.2.3)" \< "$(semver_key 1.10.0)" ]; then
    echo "1.2.3 < 1.10.0"
fi

# === realistic3__07_retry_backoff ===
#!/bin/bash
# retry with exponential backoff; sleeps are tiny
attempts=0
flaky() {
    attempts=$((attempts + 1))
    if (( attempts < 3 )); then
        echo "attempt $attempts failed" >&2
        return 1
    fi
    echo "attempt $attempts ok"
    return 0
}
retry() {
    local max=$1; shift
    local delay=0.01 n=0
    until "$@"; do
        n=$((n + 1))
        if (( n >= max )); then
            echo "giving up after $n" >&2
            return 1
        fi
        sleep "$delay"
        delay=$(awk -v d="$delay" 'BEGIN { print d * 2 }')
    done
    echo "succeeded after $n retries"
}
retry 5 flaky
echo "status=$? attempts=$attempts"
attempts=-10
retry 2 flaky 2>&1
echo "status=$?"
never() { return 1; }
retry 3 never
echo "last=$?"

# === realistic3__08_template_render ===
#!/bin/bash
# template renderer: replaces {{name}} placeholders from an associative array
declare -A vars=( [user]="alice" [count]=3 [greeting]="Hello" )
template='{{greeting}}, {{user}}! You have {{count}} new {{item}}.
Unknown: {{missing}}
Upper: {{user}}'
vars[item]="messages"
render() {
    local text=$1 key
    for key in "${!vars[@]}"; do
        text=${text//\{\{$key\}\}/${vars[$key]}}
    done
    printf '%s\n' "$text"
}
render "$template"
echo "---"
rendered=$(render 'Only {{user}} here')
echo "len=${#rendered}"
echo "${rendered^^}"
placeholders=$(grep -o '{{[a-z]*}}' <<< "$template" | sort -u | tr '\n' ' ')
echo "placeholders: $placeholders"

# === realistic3__09_dep_checker ===
#!/bin/bash
# dependency checker: reports which required commands are present
required=(sh awk definitely-not-a-cmd-xyz sed)
missing=0
check() {
    local cmd=$1
    if command -v "$cmd" >/dev/null 2>&1; then
        printf 'ok      %s\n' "$cmd"
    else
        printf 'MISSING %s\n' "$cmd"
        return 1
    fi
}
for c in "${required[@]}"; do
    check "$c" || missing=$((missing + 1))
done
if [ "$missing" -gt 0 ]; then
    echo "$missing missing"
    exit "$missing"
fi
echo "all good"

# === realistic3__10_word_freq_top ===
#!/bin/bash
# word frequency top-N with mapfile and printf
text="The quick brown fox. The lazy dog! the fox? A dog, a fox, the end."
mapfile -t words < <(tr -cs 'A-Za-z' '\n' <<< "$text" | tr 'A-Z' 'a-z' | grep -v '^$')
declare -A freq
for w in "${words[@]}"; do
    ((freq[$w]++))
done
mapfile -t lines < <(for k in "${!freq[@]}"; do printf '%d %s\n' "${freq[$k]}" "$k"; done | sort -k1,1nr -k2,2)
top=3
for ((i = 0; i < top && i < ${#lines[@]}; i++)); do
    read -r n w <<< "${lines[i]}"
    printf '%-6s %3d\n' "$w" "$n"
done
echo "unique=${#freq[@]} total=${#words[@]}"
printf -v summary '%s/%s' "${#freq[@]}" "${#words[@]}"
echo "ratio $summary"

# === realistic3__11_file_tree_walk ===
#!/bin/bash
# build a tree in a temp dir and walk it recursively
root=$(mktemp -d) || exit 1
cleanup() { rm -rf "$root"; }
trap cleanup EXIT
mkdir -p "$root/src/lib" "$root/src/bin" "$root/docs"
touch "$root/src/lib/a.c" "$root/src/lib/b.h" "$root/src/bin/main.c" "$root/README"
echo "hello" > "$root/docs/notes.txt"
walk() {
    local dir=$1 depth=${2:-0} entry indent=""
    for ((d = 0; d < depth; d++)); do indent+="  "; done
    for entry in "$dir"/*; do
        [ -e "$entry" ] || continue
        local base=${entry##*/}
        if [ -d "$entry" ]; then
            echo "${indent}${base}/"
            walk "$entry" $((depth + 1))
        else
            echo "${indent}${base} ($(wc -c < "$entry" | tr -d ' ') bytes)"
        fi
    done
}
walk "$root"
count=$(find "$root" -type f | wc -l)
echo "files: ${count// /}"

# === realistic3__12_menu_dispatch ===
#!/bin/bash
# command dispatch table with indirection
declare -A handlers=( [add]=do_add [show]=do_show [clear]=do_clear )
items=()
do_add()   { items+=("$*"); echo "added: $*"; }
do_show()  { local i=1; for it in "${items[@]}"; do echo "$((i++)). $it"; done; }
do_clear() { items=(); echo "cleared"; }
dispatch() {
    local cmd=$1; shift
    local fn=${handlers[$cmd]:-}
    if [[ -z $fn ]]; then
        echo "unknown command: $cmd" >&2
        return 1
    fi
    "$fn" "$@"
}
commands=(
    "add milk"
    "add bread and eggs"
    "show"
    "frobnicate"
    "clear"
    "show"
)
errors=0
for line in "${commands[@]}"; do
    read -ra parts <<< "$line"
    dispatch "${parts[@]}" || ((errors++))
done
echo "errors=$errors items=${#items[@]}"
case "${items[*]:-none}" in
    none) echo "empty list" ;;&
    *) echo "non-empty" ;;
esac

# === realistic3__13_text_report ===
#!/bin/bash
# fixed-width table report with printf, here-doc, and arithmetic summary
records=(
"alice:engineering:120000:3"
"bob:marketing:85000:1"
"carol:engineering:134500:5"
"dan:sales:70250:2"
)
print_row() { printf '| %-8s | %-12s | %10s | %3s |\n' "$@"; }
line=$(printf '%.0s-' {1..43})
echo "$line"
print_row NAME DEPT SALARY YRS
echo "$line"
sum=0; max=0; maxname=
for rec in "${records[@]}"; do
    IFS=: read -r name dept sal yrs <<< "$rec"
    print_row "$name" "$dept" "$sal" "$yrs"
    sum=$((sum + sal))
    if (( sal > max )); then max=$sal; maxname=$name; fi
done
echo "$line"
cat <<SUMMARY
count:   ${#records[@]}
total:   $sum
average: $((sum / ${#records[@]}))
top:     $maxname ($max)
SUMMARY

# === realistic3_min__m1_fn_via_var ===
f() { echo hi; }
g() { "$1"; }
g f

# === realistic3_min__m2_fn_via_var_dyn ===
f() { echo hi; }
g() { local fn=f; "$fn"; }
g

# === realistic3_min__m3_fn_via_args ===
f() { echo hi; }
g() { "$@"; }
g f

# === realistic3_min__m4_fn_ret_via_until ===
n=0
f() { n=$((n+1)); if (( n < 2 )); then return 1; fi; echo ok; }
g() { until "$@"; do :; done; echo done; }
g f

# === realistic3_min__m5_unset_trap ===
set -u
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
echo "in $work" >/dev/null

# === realistic3_min__m6_set_u_trap ===
set -u
work=abc
trap 'echo "bye $work"' EXIT

# === realistic3_min__m7_trap_var_unused ===
work=abc
trap 'echo "bye $work"' EXIT

# === realistic4__01_task_runner ===
#!/bin/bash
# Makefile-like task runner: targets with dependencies, run each once
declare -A deps=(
    [all]="build test"
    [build]="gen compile"
    [gen]=""
    [compile]="gen"
    [test]="build"
    [clean]=""
)
declare -A recipe=(
    [gen]="echo generating sources"
    [compile]="echo compiling objects"
    [build]="echo linking binary"
    [test]="echo running tests"
    [clean]="echo cleaning"
    [all]=""
)
declare -A done_set
order=()

visit() {
    local target=$1 depth=${2:-0}
    if [[ -n ${done_set[$target]:-} ]]; then
        return 0
    fi
    if [[ -z ${deps[$target]+x} ]]; then
        echo "no rule to make target '$target'" >&2
        return 2
    fi
    local d
    for d in ${deps[$target]}; do
        visit "$d" $((depth + 1)) || return $?
    done
    done_set[$target]=1
    order+=("$target")
    printf '%*s[%s]\n' "$((depth * 2))" '' "$target"
    if [ -n "${recipe[$target]}" ]; then
        eval "${recipe[$target]}"
    fi
}

visit all
echo "order: ${order[*]}"
echo "count: ${#order[@]}"
visit clean
echo "after clean: ${#order[@]}"
done_set=()
order=()
visit nosuch
echo "rc=$?"

# === realistic4__02_cron_explain ===
#!/bin/bash
# Explain a 5-field cron expression in plain words
name_month=(x January February March April May June July August September October November December)
name_day=(Sunday Monday Tuesday Wednesday Thursday Friday Saturday)

describe_field() {
    local value=$1 label=$2 min=$3 max=$4
    case $value in
        '*') echo "every $label" ;;
        */*)
            local step=${value#*/}
            echo "every $step ${label}s" ;;
        *-*)
            local lo=${value%-*} hi=${value#*-}
            echo "$label $lo through $hi" ;;
        *,*)
            echo "$label in {${value//,/, }}" ;;
        *)
            if (( value < min || value > max )); then
                echo "INVALID $label: $value"
                return 1
            fi
            echo "$label $value" ;;
    esac
}

explain() {
    local expr="$1"
    local -a f
    read -r -a f <<< "$expr"
    if [ "${#f[@]}" -ne 5 ]; then
        echo "error: expected 5 fields, got ${#f[@]}"
        return 1
    fi
    local minute=${f[0]} hour=${f[1]} dom=${f[2]} month=${f[3]} dow=${f[4]}
    local out="at minute $(describe_field "$minute" minute 0 59)"
    out+=", hour: $(describe_field "$hour" hour 0 23)"
    if [[ $month != '*' ]]; then
        out+=", months: ${name_month[${month%%-*}]:-$month}"
    fi
    if [[ $dow == [0-6] ]]; then
        out+=" on ${name_day[$dow]}"
    fi
    echo "$out"
}

for e in "30 9 * * 1" "*/15 * * * *" "0 0-5 1,15 * *" "0 12 * 3 *" "5 * * * 6" "70 1 * * *" "1 2 3"; do
    printf '%-18s => ' "$e"
    explain "$e" || echo "  (rejected)"
done

# === realistic4__03_tictactoe ===
#!/bin/bash
# Referee for a fixed tic-tac-toe move list
board=(. . . . . . . . .)
winner=""

render() {
    local r c line
    for r in 0 1 2; do
        line=""
        for c in 0 1 2; do
            line+=" ${board[r*3+c]}"
        done
        echo "$line"
    done
}

check_win() {
    local p=$1 i
    local -a lines=(0,1,2 3,4,5 6,7,8 0,3,6 1,4,7 2,5,8 0,4,8 2,4,6)
    for ln in "${lines[@]}"; do
        IFS=, read -r a b c <<< "$ln"
        if [[ ${board[a]} == "$p" && ${board[b]} == "$p" && ${board[c]} == "$p" ]]; then
            winner=$p
            return 0
        fi
    done
    return 1
}

moves="X:0 O:4 X:2 O:6 X:1 O:3 X:5 O:8 X:7"
turn=0
for m in $moves; do
    player=${m%%:*}
    pos=${m##*:}
    if [[ -n $winner ]]; then
        echo "game already over, ignoring $m"
        continue
    fi
    if [ "${board[pos]}" != "." ]; then
        echo "illegal move $m: cell taken"
        continue
    fi
    board[pos]=$player
    turn=$((turn + 1))
    if check_win "$player"; then
        echo "after move $turn: $player wins"
    fi
done
render
echo "winner='${winner:-none}' moves=$turn"
[ -n "$winner" ] && exit 0
exit 1

# === realistic4__04_password_policy ===
#!/bin/bash
# Password policy checker, prints failure codes
check_password() {
    local pw="$1" errors=0 codes=""
    if [ ${#pw} -lt 8 ]; then
        codes+="L1 "; errors=$((errors + 1))
    fi
    if ! [[ $pw =~ [A-Z] ]]; then
        codes+="U1 "; ((errors++))
    fi
    if ! [[ $pw =~ [0-9] ]]; then
        codes+="D1 "; ((errors++))
    fi
    if ! [[ $pw =~ [^[:alnum:]] ]]; then
        codes+="S1 "; ((errors++))
    fi
    if [[ $pw == *password* || $pw == *123* ]]; then
        codes+="W1 "; ((errors++))
    fi
    local stripped=${pw//[^a-z]/}
    if [ "${#stripped}" -lt 2 ]; then
        codes+="A2 "; ((errors++))
    fi
    if [ $errors -eq 0 ]; then
        echo "OK"
    else
        echo "FAIL($errors): ${codes% }"
    fi
    return $errors
}

passwords=("Tr0ub4dor&3" "short" "alllowercase1!" "NoDigits!!" "Password123!" "Xk9#mQ2wZ" "ab")
pass=0
for p in "${passwords[@]}"; do
    res=$(check_password "$p")
    rc=$?
    printf '%-16s %s (rc=%d)\n' "$p" "$res" "$rc"
    [ "$rc" -eq 0 ] && pass=$((pass + 1))
done
echo "passed $pass of ${#passwords[@]}"

# === realistic4__05_url_parser ===
#!/bin/bash
# Split a URL into components with parameter expansion
parse_url() {
    local url=$1
    local scheme userinfo hostport host port path query fragment
    scheme=${url%%://*}
    local rest=${url#*://}
    fragment=""
    if [[ $rest == *'#'* ]]; then
        fragment=${rest#*#}
        rest=${rest%%#*}
    fi
    query=""
    if [[ $rest == *\?* ]]; then
        query=${rest#*\?}
        rest=${rest%%\?*}
    fi
    hostport=${rest%%/*}
    path=/${rest#*/}
    [[ $rest == */* ]] || path=/
    userinfo=""
    if [[ $hostport == *@* ]]; then
        userinfo=${hostport%@*}
        hostport=${hostport##*@}
    fi
    host=${hostport%%:*}
    port=""
    if [[ $hostport == *:* ]]; then
        port=${hostport##*:}
    fi
    printf 'scheme=%s\nuser=%s\nhost=%s\nport=%s\npath=%s\n' "$scheme" "${userinfo:-<none>}" "$host" "${port:-default}" "$path"
    if [ -n "$query" ]; then
        local IFS='&' pair
        for pair in $query; do
            printf '  param %s -> %s\n' "${pair%%=*}" "${pair#*=}"
        done
    fi
    echo "  fragment=${fragment:-<none>}"
}

parse_url "https://alice:secret@example.com:8443/api/v1/items?page=2&sort=name#top"
parse_url "http://localhost/index.html"
parse_url "ftp://files.example.org:21"

# === realistic4__06_json_pretty ===
#!/bin/bash
# Turn flat key=value lines into a pretty JSON object
json_escape() {
    local s=$1
    s=${s//\\/\\\\}
    s=${s//\"/\\\"}
    s=${s//$'\t'/\\t}
    printf '%s' "$s"
}

is_number() {
    [[ $1 =~ ^-?[0-9]+(\.[0-9]+)?$ ]]
}

input=$(cat <<'DATA'
name = "widget"
count=42
ratio = 0.75
path=C:\tmp\new
note = hello "quoted" world
enabled=true
DATA
)

echo "{"
total=0
while IFS= read -r line; do
    [[ -z $line || $line == \#* ]] && continue
    key=${line%%=*}
    val=${line#*=}
    key=${key//[[:space:]]/}
    val=${val#"${val%%[![:space:]]*}"}
    val=${val%"${val##*[![:space:]]}"}
    total=$((total + 1))
    if is_number "$val"; then
        out=$val
    elif [[ $val == true || $val == false ]]; then
        out=$val
    else
        val=${val#\"}
        val=${val%\"}
        out="\"$(json_escape "$val")\""
    fi
    printf '  "%s": %s,\n' "$key" "$out"
done <<< "$input"
echo "  \"_count\": $total"
echo "}"

# === realistic4__07_md_table ===
#!/bin/bash
# Generate a Markdown table from pipe-separated rows, padding columns
rows=(
    "Tool|Language|Stars"
    "bash|C|95"
    "amber|Rust|1200"
    "shellcheck|Haskell|3"
)

declare -a widths
for row in "${rows[@]}"; do
    IFS='|' read -ra cells <<< "$row"
    i=0
    for c in "${cells[@]}"; do
        len=${#c}
        if [[ -z ${widths[i]} || $len -gt ${widths[i]} ]]; then
            widths[i]=$len
        fi
        i=$((i + 1))
    done
done

print_row() {
    local -a cells
    IFS='|' read -ra cells <<< "$1"
    local out="|" i w
    for i in "${!cells[@]}"; do
        w=${widths[i]}
        printf -v cell ' %-*s |' "$w" "${cells[i]}"
        out+=$cell
    done
    echo "$out"
}

print_row "${rows[0]}"
sep="|"
for w in "${widths[@]}"; do
    dashes=$(printf '%*s' "$((w + 2))" '' | tr ' ' '-')
    sep+="$dashes|"
done
echo "$sep"
for ((r = 1; r < ${#rows[@]}; r++)); do
    print_row "${rows[r]}"
done
echo "columns: ${#widths[@]}, widest stars cell: ${widths[2]}"

# === realistic4__08_dir_diff ===
#!/bin/bash
# Compare two directory trees created in a temp dir
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
left="$tmp/left"; right="$tmp/right"
mkdir -p "$left/sub" "$right/sub" "$right/only_right"
echo "alpha" > "$left/a.txt"
echo "alpha" > "$right/a.txt"
echo "beta" > "$left/b.txt"
echo "BETA" > "$right/b.txt"
echo "gamma" > "$left/sub/c.txt"
echo "only" > "$left/d.txt"
echo "x" > "$right/sub/e.txt"

list_tree() {
    (cd "$1" && find . -type f | sed 's|^\./||' | sort)
}

list_tree "$left" > "$tmp/l.lst"
list_tree "$right" > "$tmp/r.lst"
echo "left files: $(wc -l < "$tmp/l.lst" | tr -d ' ')"
echo "right files: $(wc -l < "$tmp/r.lst" | tr -d ' ')"

status=0
while read -r f; do
    if [ ! -e "$right/$f" ]; then
        echo "only in left: $f"; status=1
    elif ! cmp -s "$left/$f" "$right/$f"; then
        echo "differs: $f"; status=1
    fi
done < "$tmp/l.lst"

comm -13 "$tmp/l.lst" "$tmp/r.lst" | while read -r f; do
    echo "only in right: $f"
done

if [[ -d $right/only_right ]]; then
    echo "empty dir on right: $(find "$right/only_right" -mindepth 1 | wc -l) entries"
fi
exit $status

# === realistic4__09_mini_assert ===
#!/bin/bash
# Tiny assertion framework with test registration
pass=0
fail=0
declare -a failures=()

assert_eq() {
    local expected=$1 actual=$2 msg=${3:-values differ}
    if [ "$expected" = "$actual" ]; then
        pass=$((pass + 1))
    else
        fail=$((fail + 1))
        failures+=("$msg: expected [$expected] got [$actual]")
    fi
}

assert_true() {
    if eval "$1"; then
        pass=$((pass + 1))
    else
        fail=$((fail + 1))
        failures+=("condition failed: $1")
    fi
}

test_string_ops() {
    local s="hello world"
    assert_eq "HELLO WORLD" "${s^^}" "uppercase"
    assert_eq "hello" "${s%% *}" "first word"
    assert_eq "11" "${#s}" "length"
    assert_true '[[ $s == hel* ]]'
}

test_arith() {
    assert_eq 7 $((3 + 4)) "addition"
    assert_eq 1 $((7 % 3 - 1 + 0)) "modulo"
    assert_eq 8 $((2 ** 3)) "power"
    assert_true '(( 5 > 3 ))'
}

test_arrays() {
    local -a a=(one two three)
    assert_eq 3 "${#a[@]}" "count"
    assert_eq "two three" "${a[*]:1}" "slice"
    assert_eq "" "${a[5]}" "missing index"
}

for t in test_string_ops test_arith test_arrays; do
    $t
done

echo "passed: $pass failed: $fail"
for f in "${failures[@]}"; do
    echo "FAIL $f"
done
[ "$fail" -eq 0 ]

# === realistic4__10_calc_repl ===
#!/bin/bash
# Calculator REPL driven by a here-doc
declare -a stack=()
mem=0
errors=0

push() { stack+=("$1"); }
pop() {
    if [ ${#stack[@]} -eq 0 ]; then
        echo "stack underflow" >&2
        return 1
    fi
    REPLY=${stack[-1]}
    unset 'stack[-1]'
    return 0
}

apply() {
    local op=$1 a b
    pop || return 1; b=$REPLY
    pop || return 1; a=$REPLY
    case $op in
        +) push $((a + b)) ;;
        -) push $((a - b)) ;;
        '*') push $((a * b)) ;;
        /)
            if [ "$b" -eq 0 ]; then
                echo "division by zero" >&2
                return 2
            fi
            push $((a / b)) ;;
        %) push $((a % b)) ;;
    esac
}

while read -r tok; do
    case $tok in
        ''|'#'*) continue ;;
        [0-9]*|-[0-9]*) push "$tok" ;;
        [-+*/%])
            if ! apply "$tok"; then
                errors=$((errors + 1))
            fi ;;
        m+) pop && mem=$((mem + REPLY)) ;;
        mr) push "$mem" ;;
        p) echo "top: ${stack[-1]:-empty} depth=${#stack[@]}" ;;
        q) break ;;
        *) echo "unknown token: $tok"; errors=$((errors + 1)) ;;
    esac
done <<'INPUT'
3
4
+
# comment line
10
*
2
/
0
p
mr
5
-
p
m+
mr
+
p
q
7
INPUT
echo "errors=$errors mem=$mem stack=(${stack[*]})"

# === realistic4__11_log_rotate_sim ===
#!/bin/bash
# Simulate log rotation in a temp directory
work=$(mktemp -d)
cd "$work" || exit 1
keep=3
for i in 1 2 3 4 5; do
    printf 'entry %d\n' "$i" > app.log
    echo "generation $i" >> app.log
    # rotate: shift older generations up
    for ((n = keep; n >= 1; n--)); do
        prev=$((n - 1))
        if [ "$n" -eq 1 ]; then
            src=app.log
        else
            src=app.log.$prev
        fi
        if [ -f "$src" ]; then
            if [ "$n" -gt "$keep" ]; then
                rm -f "app.log.$n"
            fi
            mv "$src" "app.log.$n"
        fi
    done
    : > app.log
done
ls
for f in app.log.*; do
    printf '%s: %s\n' "$f" "$(head -n1 "$f")"
done
cnt=$(ls app.log.* 2>/dev/null | wc -l)
echo "rotated files kept: $cnt"
cd /
rm -rf "$work"

# === realistic4__12_ledger_errors ===
#!/bin/bash
# Ledger with validation and error codes
E_OK=0 E_FORMAT=10 E_AMOUNT=11 E_ACCOUNT=12 E_BALANCE=13
declare -A balance=()
line_no=0
last_err=$E_OK

validate() {
    local acct=$1 amt=$2
    if [[ ! $acct =~ ^[A-Z]{2}[0-9]{3}$ ]]; then
        return $E_ACCOUNT
    fi
    if [[ ! $amt =~ ^[+-]?[0-9]+$ ]]; then
        return $E_AMOUNT
    fi
    return $E_OK
}

post() {
    local acct=$1 amt=$2
    validate "$acct" "$amt"
    local rc=$?
    if [ $rc -ne 0 ]; then
        return $rc
    fi
    local cur=${balance[$acct]:-0}
    local new=$((cur + amt))
    if (( new < 0 )); then
        return $E_BALANCE
    fi
    balance[$acct]=$new
    return 0
}

ledger=$(cat <<'L'
AB123 +500
AB123 -200
XY999 +50
AB1234 +10
CD456 abc
CD456 +75
CD456 -100
AB123 -400
CD456 -75
L
)

while read -r acct amt; do
    line_no=$((line_no + 1))
    if [ -z "$acct" ] || [ -z "$amt" ]; then
        echo "line $line_no: E_FORMAT"
        last_err=$E_FORMAT
        continue
    fi
    if post "$acct" "$amt"; then
        echo "line $line_no: ok $acct $amt"
    else
        rc=$?
        last_err=$rc
        case $rc in
            11) label=bad-amount ;;
            12) label=bad-account ;;
            13) label=overdraft ;;
            *)  label=unknown ;;
        esac
        echo "line $line_no: error $rc ($label)"
    fi
done <<< "$ledger"

for k in $(printf '%s\n' "${!balance[@]}" | sort); do
    echo "$k=${balance[$k]}"
done
exit $last_err

# === realistic4__13_layered_config ===
#!/bin/bash
# Layered configuration: defaults < file < environment
APP_HOST=localhost
APP_PORT=8080
APP_DEBUG=
APP_TAGS=()

apply_file() {
    local line key val
    while IFS='=' read -r key val; do
        case $key in
            host) APP_HOST=$val ;;
            port) APP_PORT=$val ;;
            debug) APP_DEBUG=$val ;;
            tag) APP_TAGS+=("$val") ;;
            *) echo "ignored key '$key'" ;;
        esac
    done
}

apply_file <<'CFG'
host=example.org
tag=alpha
tag=beta
verbose=1
CFG

: "${APP_PORT:=9000}"
: "${APP_LOG:=/var/log/app.log}"
echo "host=$APP_HOST port=$APP_PORT log=$APP_LOG"
echo "debug=${APP_DEBUG:+on}${APP_DEBUG:-off}"
echo "tags=${#APP_TAGS[@]} first=${APP_TAGS[0]:-none} last=${APP_TAGS[-1]}"

FOO=1
unset BAR
echo "foo-set=${FOO:+yes} bar-set=${BAR:+yes} bar-default=${BAR-unset}"
for t in "${APP_TAGS[@]}"; do
    printf 'tag:%s ' "$t"
done
echo
if [[ -z ${APP_DEBUG} ]]; then
    echo "debug disabled"
fi

# === realistic4__14_wrap_text ===
#!/bin/bash
# Word-wrap and justify paragraphs to a fixed width
width=28
text="The quick brown fox jumps over the lazy dog. Bash arrays make it easy to juggle words, but splitting on spaces needs care with   extra   spaces."

wrap() {
    local width=$1; shift
    local line="" word
    local -a words
    read -r -a words <<< "$*"
    for word in "${words[@]}"; do
        if [ -z "$line" ]; then
            line=$word
        elif [ $(( ${#line} + 1 + ${#word} )) -le "$width" ]; then
            line="$line $word"
        else
            printf '%s\n' "$line"
            line=$word
        fi
    done
    [ -n "$line" ] && printf '%s\n' "$line"
}

justify() {
    local line=$1 w=$2
    local -a parts
    IFS=' ' read -r -a parts <<< "$line"
    local gaps=$(( ${#parts[@]} - 1 ))
    if [ "$gaps" -le 0 ]; then
        printf '%s\n' "$line"
        return
    fi
    local extra=$(( w - ${#line} ))
    local out="" i pad
    for ((i = 0; i < ${#parts[@]}; i++)); do
        out+=${parts[i]}
        if [ "$i" -lt "$gaps" ]; then
            pad=$(( extra / gaps + (i < extra % gaps ? 1 : 0) ))
            out+=$(printf '%*s' $((pad + 1)) '')
        fi
    done
    printf '|%s|\n' "$out"
}

mapfile -t lines < <(wrap "$width" "$text")
for l in "${lines[@]}"; do
    justify "$l" "$width"
done
echo "lines: ${#lines[@]}"

# === realistic4__15_stack_queue_args ===
#!/bin/bash
# Argument-list manipulation: queue of jobs using set -- and shift
queue() { set -- "$@" "$1"; }

jobs=()
add_job() { jobs+=("$1"); }

add_job "compress logs"
add_job "upload 'big file.tar'"
add_job "notify \"ops team\""
add_job 'cleanup $HOME/tmp'

processed=0
while [ ${#jobs[@]} -gt 0 ]; do
    job=${jobs[0]}
    jobs=("${jobs[@]:1}")
    set -- $job
    cmd=$1
    shift
    processed=$((processed + 1))
    printf 'job %d: cmd=%s args=%d\n' "$processed" "$cmd" "$#"
    case $cmd in
        upload) printf '  upload target: %s\n' "$*" ;;
        notify) printf '  notify: [%s]\n' "$*" ;;
        *) printf '  generic: %q\n' "$job" ;;
    esac
done

set -- alpha beta gamma delta
echo "before: $# args, first=$1"
shift 2
echo "after shift 2: $*"
set -- "${@:2}" tail
echo "rebuilt: $# => $*"
printf '%s|' "$@"; echo

# === realistic4_min__bug_A2_assign_then_let_in_fn ===
parse() {
    local url=$1
    local rest=${url#*://}
    if [[ $rest == *b* ]]; then
        rest=${rest%%b*}
    fi
    echo "rest=$rest"
}
parse "https://a/b"

# === realistic4_min__bug_A_assign_then_let_global ===
url="https://a/b"
rest=${url#*://}
if [[ $rest == *b* ]]; then
    rest=${rest%%b*}
fi
echo "rest=$rest"

# === realistic4_min__bug_B_declare_index_then_call_with_args ===
declare -a widths
widths[0]=5
show() {
    echo "${widths[0]}"
}
show "x"

# === realistic4_min__bug_C_fn_called_via_loop_var ===
f() { echo "in f"; }
for t in f; do
    $t
done

# === realistic4_min__bug_D_fn_only_in_procsub ===
f() { echo hi; }
mapfile -t l < <(f)
echo "n=${#l[@]}"

# === realistic5__01_git_status_summary ===
#!/bin/bash
# Summarize a fake `git status --porcelain`-style listing
set -u

entries=(
  "M  src/main.c"
  " M src/util.c"
  "?? docs/notes.txt"
  "A  tests/new_test.sh"
  "MM lib/core.h"
  " D old/legacy.c"
  "R  README.md -> README.rst"
  "?? build/"
  "UU conflict.txt"
)

declare -A counts=()
staged=0
unstaged=0
untracked=0
conflicts=()

for entry in "${entries[@]}"; do
  code=${entry:0:2}
  path=${entry:3}
  case "$code" in
    '??') ((untracked++)); kind="untracked" ;;
    UU|AA|DD) conflicts+=("$path"); kind="conflict" ;;
    *)
      x=${code:0:1}; y=${code:1:1}
      [[ $x != " " ]] && ((staged++))
      [[ $y != ' ' ]] && ((unstaged++))
      kind="$x/$y"
      ;;
  esac
  counts[$kind]=$(( ${counts[$kind]:-0} + 1 ))
  printf '%-10s %s\n' "[$kind]" "$path"
done

echo "---"
echo "staged:    $staged"
echo "unstaged:  $unstaged"
echo "untracked: $untracked"
echo "conflicts: ${#conflicts[@]}"
for c in "${conflicts[@]}"; do echo "  ! $c"; done
for k in "${!counts[@]}"; do echo "$k=${counts[$k]}"; done | sort
exit $(( ${#conflicts[@]} > 0 ))

# === realistic5__02_release_notes ===
#!/bin/bash
# Build release notes from fake conventional commit messages
commits='feat(parser): support nested blocks
fix: handle empty input
feat!: drop legacy flag syntax
docs: clarify install steps
fix(cli): exit 2 on bad option
chore: bump deps
perf(lexer): avoid re-scan
Merge branch dev
feat(cli): add --json output'

version="2.0.0"
features=()
fixes=()
breaking=()
other=0

while IFS= read -r msg; do
  [[ $msg == Merge* ]] && continue
  if [[ $msg =~ ^([a-z]+)(\(([a-z]+)\))?(!)?:\ (.*)$ ]]; then
    type=${BASH_REMATCH[1]}
    scope=${BASH_REMATCH[3]}
    bang=${BASH_REMATCH[4]}
    subject=${BASH_REMATCH[5]}
    line="- ${scope:+$scope: }$subject"
    [[ -n $bang ]] && breaking+=("$line")
    case $type in
      feat) features+=("$line") ;;
      fix|perf) fixes+=("$line") ;;
      *) ((other++)) ;;
    esac
  else
    ((other++))
  fi
done <<< "$commits"

print_section() {
  local title=$1; shift
  (( $# == 0 )) && return
  echo
  echo "### $title"
  printf '%s\n' "$@"
}

echo "# Release $version"
print_section "Breaking changes" "${breaking[@]}"
print_section "Features" "${features[@]}"
print_section "Fixes" "${fixes[@]}"
echo
echo "Other commits skipped: $other"

# === realistic5__03_env_check ===
#!/bin/bash
# Report on a fake environment
export APP_HOME=/opt/app
export APP_LOG_LEVEL=
export APP_PORT=8080
unset APP_TOKEN

required=(APP_HOME APP_PORT APP_TOKEN)
optional=(APP_LOG_LEVEL APP_REGION)
missing=0

check_var() {
  local name=$1 kind=$2
  local value=${!name-}
  if [[ -z ${value+set} ]]; then
    status="UNSET"
  elif [[ -z $value ]]; then
    status="EMPTY"
  else
    status="ok"
  fi
  printf '%-14s %-9s %-6s %s\n' "$name" "$kind" "$status" "${value:-<none>}"
  [[ $kind == required && $status != ok ]] && missing=$((missing + 1))
}

echo "== variables =="
for v in "${required[@]}"; do check_var "$v" required; done
for v in "${optional[@]}"; do check_var "$v" optional; done

echo "== tools =="
for tool in sh cat definitely_not_a_tool; do
  if command -v "$tool" >/dev/null 2>&1; then
    echo "found: $tool"
  else
    echo "missing: $tool"
    ((missing++))
  fi
done

echo "== summary =="
if ((missing)); then
  echo "$missing problem(s) found"
  exit 1
fi
echo "all good"

# === realistic5__04_kv_db ===
#!/bin/bash
# Tiny file-backed key-value store with get/set/delete/list
set -e
db=$(mktemp -d)/store.db
touch "$db"

kv_set() {
  local key=$1 value=$2
  kv_delete "$key" >/dev/null || true
  printf '%s=%s\n' "$key" "$value" >> "$db"
}

kv_get() {
  local key=$1 line
  while IFS='=' read -r k v; do
    if [ "$k" = "$key" ]; then
      printf '%s\n' "$v"
      return 0
    fi
  done < "$db"
  return 1
}

kv_delete() {
  local tmp="$db.tmp" found=0
  : > "$tmp"
  while IFS= read -r line; do
    if [[ ${line%%=*} == "$1" ]]; then found=1; continue; fi
    printf '%s\n' "$line" >> "$tmp"
  done < "$db"
  mv "$tmp" "$db"
  return $((1 - found))
}

kv_set name "Ada Lovelace"
kv_set lang bash
kv_set lang amber
kv_set path "/usr/local/bin:/usr/bin"

echo "lang=$(kv_get lang)"
echo "path=$(kv_get path)"
kv_delete lang && echo "deleted lang"
kv_get lang || echo "lang is gone"
kv_delete missing || echo "missing key not deleted"

echo "-- dump --"
cat "$db"
echo "-- count: $(wc -l < "$db" | tr -d ' ')"
rm -f "$db"

# === realistic5__05_roman ===
#!/bin/bash
# Roman numeral conversion both ways
declare -A VAL=( [I]=1 [V]=5 [X]=10 [L]=50 [C]=100 [D]=500 [M]=1000 )

to_roman() {
  local n=$1 out="" i
  local -a pairs=(1000 M 900 CM 500 D 400 CD 100 C 90 XC 50 L 40 XL 10 X 9 IX 5 V 4 IV 1 I)
  for ((i = 0; i < ${#pairs[@]}; i += 2)); do
    while (( n >= pairs[i] )); do
      out+=${pairs[i+1]}
      (( n -= pairs[i] ))
    done
  done
  printf '%s' "$out"
}

from_roman() {
  local s=${1^^} total=0 i cur nxt len=${#1}
  for (( i = 0; i < len; i++ )); do
    cur=${VAL[${s:i:1}]:-0}
    nxt=${VAL[${s:i+1:1}]:-0}
    if (( cur < nxt )); then
      total=$(( total - cur ))
    else
      total=$(( total + cur ))
    fi
  done
  echo "$total"
}

for n in 1 4 9 14 40 90 400 1994 2024 3999; do
  r=$(to_roman "$n")
  back=$(from_roman "$r")
  status=OK
  [ "$back" -eq "$n" ] || status=MISMATCH
  printf '%5d -> %-12s -> %5d %s\n' "$n" "$r" "$back" "$status"
done

for bad in mcmxc xlii Q; do
  printf '%s = %s\n' "$bad" "$(from_roman "$bad")"
done

# === realistic5__06_calendar ===
#!/bin/bash
# Print a calendar for a fixed month using Zeller-style day-of-week
year=2024
month=2

days_in_month() {
  case $1 in
    4|6|9|11) echo 30 ;;
    2)
      if (( ($2 % 4 == 0 && $2 % 100 != 0) || $2 % 400 == 0 )); then
        echo 29
      else
        echo 28
      fi ;;
    *) echo 31 ;;
  esac
}

# 0=Sunday
first_weekday() {
  local y=$1 m=$2 d=1
  if (( m < 3 )); then (( m += 12 )); (( y-- )); fi
  local k=$((y % 100)) j=$((y / 100))
  local h=$(( (d + (13 * (m + 1)) / 5 + k + k / 4 + j / 4 + 5 * j) % 7 ))
  echo $(( (h + 6) % 7 ))
}

names=(January February March April May June July August September October November December)
header="${names[month-1]} $year"
printf '%*s\n' $(( (20 + ${#header}) / 2 )) "$header"
echo "Su Mo Tu We Th Fr Sa"

ndays=$(days_in_month "$month" "$year")
offset=$(first_weekday "$year" "$month")
line=""
for (( i = 0; i < offset; i++ )); do line+="   "; done
for (( d = 1; d <= ndays; d++ )); do
  line+=$(printf '%2d' "$d")
  if (( (d + offset) % 7 == 0 )); then
    echo "${line% }"
    line=""
  else
    line+=" "
  fi
done
[[ -n $line ]] && echo "${line% }"
echo "days: $ndays, starts on weekday $offset"

# === realistic5__07_mini_grep ===
#!/bin/bash
# A small grep with -i -v -n -c -e options
usage() { echo "usage: $0 [-ivnc] -e PATTERN [file...]" >&2; exit 2; }

set -- -in -e error
ignore=0 invert=0 number=0 count=0 pattern=""
while getopts "ivnce:" opt; do
  case $opt in
    i) ignore=1 ;;
    v) invert=1 ;;
    n) number=1 ;;
    c) count=1 ;;
    e) pattern=$OPTARG ;;
    *) usage ;;
  esac
done
shift $((OPTIND - 1))
[[ -z $pattern ]] && usage

input=$(mktemp)
cat > "$input" <<'DATA'
The quick brown fox
jumps over the lazy dog
Error: disk full
error: retry later
all systems nominal
DATA

matches=0 lineno=0
while IFS= read -r line; do
  ((lineno++))
  test_line=$line test_pat=$pattern
  if ((ignore)); then
    test_line=${line,,}
    test_pat=${pattern,,}
  fi
  if [[ $test_line == *"$test_pat"* ]]; then hit=1; else hit=0; fi
  ((invert)) && hit=$((1 - hit))
  if ((hit)); then
    ((matches++))
    if ((count)); then continue; fi
    ((number)) && printf '%d:' "$lineno"
    printf '%s\n' "$line"
  fi
done < "$input"
((count)) && echo "$matches"
rm -f "$input"
exit $((matches == 0))

# === realistic5__08_histogram ===
#!/bin/bash
# Histogram of fake response codes
samples="200 200 404 200 500 301 404 200 200 503 301 404 404 404 200"

declare -A hist
total=0
for s in $samples; do
  hist[$s]=$(( ${hist[$s]:-0} + 1 ))
  total=$((total + 1))
done

max=0
for k in "${!hist[@]}"; do
  (( hist[$k] > max )) && max=${hist[$k]}
done

scale=20
bar() {
  local n=$1 width=$2 out=""
  local filled=$(( n * width / max ))
  printf -v out '%*s' "$filled" ''
  out=${out// /#}
  printf '%s' "$out"
}

printf '%-6s %-5s %-6s %s\n' CODE COUNT PCT BAR
for code in $(printf '%s\n' "${!hist[@]}" | sort -n); do
  n=${hist[$code]}
  pct=$(( n * 100 / total ))
  printf '%-6s %5d %5d%% %s\n' "$code" "$n" "$pct" "$(bar "$n" "$scale")"
done
echo "total=$total max=$max"

# === realistic5__09_cycle_detect ===
#!/bin/bash
# Detect cycles in a package dependency graph (DFS with colors)
declare -A deps=(
  [app]="core ui"
  [core]="util"
  [ui]="core render"
  [render]="util"
  [util]=""
  [plugin]="app"
  [loopA]="loopB"
  [loopB]="loopC"
  [loopC]="loopA"
)

declare -A color=()   # unset=white, 1=grey(in stack), 2=black(done)
declare -a stack=()
cycles=0

visit() {
  local node=$1 dep
  color[$node]=1
  stack+=("$node")
  for dep in ${deps[$node]}; do
    case ${color[$dep]:-0} in
      0) visit "$dep" ;;
      1)
        local path="" started=0 n
        for n in "${stack[@]}"; do
          [[ $n == "$dep" ]] && started=1
          (( started )) && path+="$n -> "
        done
        echo "cycle: ${path}$dep"
        ((cycles++))
        ;;
    esac
  done
  unset 'stack[${#stack[@]}-1]'
  color[$node]=2
}

for node in $(printf '%s\n' "${!deps[@]}" | sort); do
  [[ ${color[$node]:-0} == 0 ]] && visit "$node"
done
echo "cycles found: $cycles"

# === realistic5__10_csv_join ===
#!/bin/bash
# Join two CSV files on their first column (inner join, sorted)
work=$(mktemp -d)
cat > "$work/users.csv" <<'CSV'
id,name,team
3,carol,ops
1,alice,dev
2,bob,dev
5,erin,qa
CSV
cat > "$work/scores.csv" <<'CSV'
id,score
1,91
2,78
4,66
3,85
CSV

declare -A score_of
{ read -r _; while IFS=, read -r id score; do
    score_of[$id]=$score
  done; } < "$work/scores.csv"

{ read -r header; echo "$header,score"; } < "$work/users.csv"
tail -n +2 "$work/users.csv" | sort -t, -k1,1n | while IFS=, read -r id name team; do
  if [[ -n ${score_of[$id]+x} ]]; then
    printf '%s,%s,%s,%s\n' "$id" "$name" "$team" "${score_of[$id]}"
  else
    printf '%s,%s,%s,-\n' "$id" "$name" "$team" >&2
  fi
done

echo "scores without user: $(( $(wc -l < "$work/scores.csv") - 1 - 3 ))"
rm -rf "$work"

# === realistic5__11_du_report ===
#!/bin/bash
# Disk usage report over a generated temp tree (sizes are exact byte counts)
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT

mk() { mkdir -p "$root/$(dirname "$1")"; head -c "$2" /dev/zero > "$root/$1"; }
mk projects/alpha/main.c 1200
mk projects/alpha/util.c 300
mk projects/alpha/data/table.bin 4096
mk projects/beta/readme.md 150
mk projects/beta/assets/logo.png 2048
mk logs/app.log 9000
mk logs/old/app.1.log 500

human() {
  local b=$1
  if (( b >= 1024 )); then
    printf '%d.%dK' $((b / 1024)) $(( (b % 1024) * 10 / 1024 ))
  else
    printf '%dB' "$b"
  fi
}

total=0
while IFS= read -r -d '' f; do
  sz=$(wc -c < "$f" | tr -d ' ')
  total=$((total + sz))
  printf '%8s  %s\n' "$(human "$sz")" "${f#"$root"/}"
done < <(find "$root" -type f -print0 | sort -z)

echo "--- per directory ---"
for d in projects/alpha projects/beta logs; do
  sum=$(find "$root/$d" -type f -exec cat {} + | wc -c | tr -d ' ')
  printf '%-16s %8s\n' "$d" "$(human "$sum")"
done
echo "total: $(human "$total") ($total bytes)"

# === realistic5__12_permissions ===
#!/bin/bash
# Convert octal modes to ls-style strings and back
mode_to_str() {
  local m=$1 out="" i shift_amt bits
  local chars=(r w x)
  for (( i = 2; i >= 0; i-- )); do
    bits=$(( (m >> (i * 3)) & 7 ))
    for (( j = 0; j < 3; j++ )); do
      if (( bits & (4 >> j) )); then
        out+=${chars[j]}
      else
        out+=-
      fi
    done
  done
  printf '%s\n' "$out"
}

str_to_mode() {
  local s=$1 m=0 idx
  for (( idx = 0; idx < 9; idx++ )); do
    if [ "${s:idx:1}" != "-" ]; then
      m=$(( m | (1 << (8 - idx)) ))
    fi
  done
  printf '%04o\n' "$m"
}

for m in 0755 0644 0600 0777 0000 0751; do
  s=$(mode_to_str $((8#${m#0})))
  back=$(str_to_mode "$s")
  echo "$m  $s  $back"
done

umask_val=022
printf 'default file: %04o\n' $(( 0666 & ~umask_val ))
printf 'default dir:  %04o\n' $(( 0777 & ~umask_val ))

# === realistic5__13_flag_parse_tokens ===
#!/bin/bash
# Tokenize a command line string with quoting, then show argv
tokenize() {
  local input=$1 tok="" in_q="" ch i
  local -a out=()
  for (( i = 0; i < ${#input}; i++ )); do
    ch=${input:i:1}
    if [[ -n $in_q ]]; then
      if [[ $ch == "$in_q" ]]; then
        in_q=""
      else
        tok+=$ch
      fi
    elif [[ $ch == [\"\'] ]]; then
      in_q=$ch
    elif [[ $ch == " " ]]; then
      if [[ -n $tok ]]; then out+=("$tok"); tok=""; fi
    else
      tok+=$ch
    fi
  done
  [[ -n $tok ]] && out+=("$tok")
  printf '%s\n' "${out[@]}"
}

show_argv() {
  local i=0 arg
  for arg in "$@"; do
    printf 'argv[%d]=<%s>\n' "$i" "$arg"
    ((i++))
  done
}

line='deploy --env "prod east" -m '"'"'hello world'"'"' --dry  run'
mapfile -t words < <(tokenize "$line")
show_argv "${words[@]}"
echo "count=${#words[@]}"

# === realistic5__14_mini_make ===
#!/bin/bash
# A tiny make-like runner: targets with prerequisites, each built at most once
declare -A rule_deps=(
  [all]="app test"
  [app]="obj/main.o obj/util.o"
  [test]="obj/util.o"
  [obj/main.o]="src/main.c"
  [obj/util.o]="src/util.c src/util.h"
)
declare -A rule_cmd=(
  [app]="link app"
  [test]="run tests"
  [obj/main.o]="cc -c main"
  [obj/util.o]="cc -c util"
)
declare -A built=()
step=0

build() {
  local target=$1 dep needs=0
  if [[ -n ${built[$target]:-} ]]; then return 0; fi
  for dep in ${rule_deps[$target]:-}; do
    build "$dep"
    if [[ ${built[$dep]:-} -gt 0 ]]; then needs=1; fi
  done
  if [[ -z ${rule_deps[$target]:-} ]]; then
    built[$target]=1   # plain source file, treated as modified
    return 0
  fi
  if (( needs )) || [[ -z ${rule_cmd[$target]:-} ]]; then
    step=$((step + 1))
    if [[ -n ${rule_cmd[$target]:-} ]]; then
      echo "[$step] ${rule_cmd[$target]}  ($target)"
    else
      echo "[$step] phony $target"
    fi
    built[$target]=$step
  else
    built[$target]=0
  fi
}

build all
echo "steps run: $step"
echo "${!built[@]}" | tr ' ' '\n' | sort | while read -r t; do
  printf '  %-12s %s\n' "$t" "${built[$t]}"
done

# === realistic5__15_stack_rpn_fn ===
#!/bin/bash
# RPN evaluator where operators are dispatched through a function table
set -f  # operators like * must not glob
stack=()
push() { stack+=("$1"); }
pop() {
  if (( ${#stack[@]} == 0 )); then
    echo "stack underflow" >&2
    return 1
  fi
  REPLY=${stack[-1]}
  unset 'stack[-1]'
}

op_add() { pop; local b=$REPLY; pop; local a=$REPLY; push $((a + b)); }
op_sub() { pop; local b=$REPLY; pop; local a=$REPLY; push $((a - b)); }
op_mul() { pop; local b=$REPLY; pop; local a=$REPLY; push $((a * b)); }
op_div() {
  pop; local b=$REPLY; pop; local a=$REPLY
  if (( b == 0 )); then echo "division by zero" >&2; return 2; fi
  push $((a / b))
}

declare -A ops=([+]=op_add [-]=op_sub [x]=op_mul [/]=op_div)

eval_rpn() {
  stack=()
  local tok
  for tok in $1; do
    if [[ -n ${ops[$tok]:-} ]]; then
      ${ops[$tok]} || return $?
    elif [[ $tok =~ ^-?[0-9]+$ ]]; then
      push "$tok"
    else
      echo "bad token: $tok" >&2
      return 3
    fi
  done
  pop && echo "${REPLY}"
}

for expr in "3 4 + 2 x" "10 2 8 * + 3 -" "1 0 /" "5 +" "2 3 ^"; do
  printf '%-14s => ' "$expr"
  if out=$(eval_rpn "$expr" 2>&1); then
    echo "$out"
  else
    echo "error ($?): $out"
  fi
done

# === realistic5_min__min1 ===
set -- -in -e error
echo "$#"
echo "$@"

# === realistic5_min__min2 ===
set -- -e x
echo "$#: $1 $2"

# === realistic5_min__min3 ===
set -- -in x
echo "$#: $1 $2"

# === realistic5_min__min4 ===
set -- -a -b -c
echo "$#: $1 $2 $3"

# === realistic5_min__min5 ===
set -- -n x
echo "$#: $1 $2"

# === realistic5_min__min6 ===
set -- -x
echo "$#: $1"

# === realistic5_min__min7 ===
set -- -e
echo "$#: $1"

# === realistic5_min__min8 ===
set -- a -e b
echo "$#: $1 $2 $3"

# === realistic6__01_installer ===
#!/bin/bash
# Fake installer with step functions and a summary, installs into a temp prefix
set -u
PREFIX="$(mktemp -d)"
STEPS_OK=0
STEPS_FAIL=0
declare -a LOG=()

step() {
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then
    STEPS_OK=$((STEPS_OK + 1))
    LOG+=("ok:$name")
    echo "[ OK ] $name"
  else
    STEPS_FAIL=$((STEPS_FAIL + 1))
    LOG+=("fail:$name")
    echo "[FAIL] $name"
  fi
}

make_dirs() { mkdir -p "$PREFIX/bin" "$PREFIX/share/tool" "$PREFIX/etc"; }
write_bin() {
  cat > "$PREFIX/bin/tool" <<SCRIPT
#!/bin/sh
echo "tool v1.2.3"
SCRIPT
  chmod +x "$PREFIX/bin/tool"
}
write_conf() { printf 'verbose=%s\nprefix=%s\n' 0 "/usr" > "$PREFIX/etc/tool.conf"; }
check_missing() { [ -f "$PREFIX/nope" ]; }

step "create dirs" make_dirs
step "write binary" write_bin
step "write config" write_conf
step "check nope" check_missing

echo "--- summary ---"
echo "ok=$STEPS_OK fail=$STEPS_FAIL total=${#LOG[@]}"
for entry in "${LOG[@]}"; do
  echo "  ${entry%%:*} -> ${entry#*:}"
done
if [ -x "$PREFIX/bin/tool" ]; then
  "$PREFIX/bin/tool"
fi
cat "$PREFIX/etc/tool.conf"
rm -rf "$PREFIX"
[ "$STEPS_FAIL" -eq 0 ] || { echo "install incomplete" >&2; exit 3; }
echo "done"

# === realistic6__02_test_runner ===
#!/bin/bash
# Mini test runner over fake test functions
PASS=0; FAIL=0; SKIP=0
assert_eq() {
  if [ "$1" == "$2" ]; then return 0; fi
  echo "    expected [$2] got [$1]" >&2
  return 1
}
assert_contains() {
  case "$1" in *"$2"*) return 0 ;; esac
  echo "    '$1' does not contain '$2'" >&2
  return 1
}

test_upper() { assert_eq "$(echo abc | tr a-z A-Z)" "ABC"; }
test_len() { local s="hello world"; assert_eq "${#s}" 11; }
test_split() {
  local IFS=,
  local -a parts=( a,b,c )
  assert_eq "${#parts[@]}" 3
}
test_contains() { assert_contains "foobar" "oba"; }
test_broken() { assert_eq "x" "y"; }
test_skipped() { SKIP=$((SKIP + 1)); return 2; }
test_math() { assert_eq $(( (7 * 6) % 5 )) 2; }

run_test() {
  local name=$1
  echo -n "RUN  $name ... "
  $name
  case $? in
    0) echo "pass"; PASS=$((PASS+1)) ;;
    2) echo "skip" ;;
    *) echo "FAIL"; FAIL=$((FAIL+1)) ;;
  esac
}

for t in test_upper test_len test_split test_contains test_broken test_skipped test_math; do
  run_test "$t"
done

printf 'passed=%d failed=%d skipped=%d\n' "$PASS" "$FAIL" "$SKIP"
exit "$FAIL"

# === realistic6__03_changelog_bump ===
#!/bin/bash
# Bump a semver in a temp changelog file and prepend an entry
work=$(mktemp -d)
cd "$work" || exit 1
cat > VERSION <<'V'
2.4.9
V
cat > CHANGELOG.md <<'C'
# Changelog

## 2.4.9
- fixed parser crash
C

bump() {
  local kind=$1 cur major minor patch
  cur=$(< VERSION)
  IFS=. read -r major minor patch <<< "$cur"
  case $kind in
    major) major=$((major + 1)); minor=0; patch=0 ;;
    minor) minor=$((minor + 1)); patch=0 ;;
    patch) patch=$((patch + 1)) ;;
    *) echo "bad kind: $kind" >&2; return 1 ;;
  esac
  new="$major.$minor.$patch"
  echo "$new" > VERSION
  printf '%s\n' "$new"
}

entry=""
for kind in minor patch major bogus; do
  if v=$(bump "$kind"); then
    entry+="* $kind -> $v"$'\n'
    echo "now $v"
  else
    echo "error for $kind" >&2
  fi
done

{
  head -n 1 CHANGELOG.md
  echo
  printf '%s' "$entry"
  tail -n +2 CHANGELOG.md
} > CHANGELOG.new && mv CHANGELOG.new CHANGELOG.md
cat CHANGELOG.md
echo "final: $(cat VERSION)"
rm -rf "$work"

# === realistic6__04_todo_extract ===
#!/bin/bash
# Extract TODO/FIXME markers from temp source files and count them per file
dir=$(mktemp -d)
cat > "$dir/a.py" <<'PY'
def f():
    # TODO: handle empty input
    return 1  # FIXME later
PY
cat > "$dir/b.c" <<'C'
/* nothing here */
int x; // TODO(bob) remove
C
printf 'plain text\nTODO without colon\n' > "$dir/notes.txt"

total=0
declare -A per_file=()
while IFS= read -r line; do
  file=${line%%:*}
  rest=${line#*:}
  rest=${rest#*:}
  base=${file##*/}
  per_file[$base]=$(( ${per_file[$base]:-0} + 1 ))
  total=$((total + 1))
  tag=$(printf '%s' "$rest" | grep -oE 'TODO|FIXME' | head -1)
  echo "${base}: [${tag:-?}] $(echo "$rest" | sed -E 's/^.*(TODO|FIXME)//; s/^[:( )]*//' | cut -c1-30)"
done < <(grep -n -E 'TODO|FIXME' "$dir"/* 2>/dev/null)

for k in "${!per_file[@]}"; do
  echo "$k=${per_file[$k]}"
done | sort
echo "total=$total"
rm -rf "$dir"

# === realistic6__05_env_loader ===
#!/bin/bash
# Load and validate a .env file from a temp dir
tmp=$(mktemp -d)
envfile="$tmp/.env"
cat > "$envfile" <<'ENV'
# sample config
APP_NAME="demo app"
PORT=8080
DEBUG=true
EMPTY=
BAD-KEY=1
HOST = localhost
ENV

errors=0
declare -A cfg
lineno=0
while IFS= read -r raw || [[ -n $raw ]]; do
  lineno=$((lineno + 1))
  line="${raw%%#*}"
  line="${line#"${line%%[![:space:]]*}"}"
  [[ -z $line ]] && continue
  if [[ $line =~ ^([A-Za-z_][A-Za-z0-9_]*)=(.*)$ ]]; then
    key=${BASH_REMATCH[1]}
    val=${BASH_REMATCH[2]}
    val=${val%\"}; val=${val#\"}
    cfg[$key]=$val
  else
    echo "line $lineno: invalid entry: $line" >&2
    errors=$((errors + 1))
  fi
done < "$envfile"

require() {
  local k
  for k in "$@"; do
    if [[ -z ${cfg[$k]+set} ]]; then
      echo "missing required: $k"
      errors=$((errors + 1))
    fi
  done
}
require APP_NAME PORT HOST

if [[ ${cfg[PORT]} =~ ^[0-9]+$ ]] && (( cfg[PORT] > 1024 )); then
  echo "port ok: ${cfg[PORT]}"
else
  echo "port bad"
fi
for k in APP_NAME PORT DEBUG EMPTY; do
  printf '%-9s = <%s>\n' "$k" "${cfg[$k]}"
done
echo "errors: $errors"
rm -rf "$tmp"
exit $(( errors > 0 ))

# === realistic6__06_job_scheduler ===
#!/bin/bash
# Run a fixed job list respecting dependencies, sequentially, with a status table
declare -A deps=(
  [fetch]=""
  [compile]="fetch"
  [lint]="fetch"
  [test]="compile"
  [package]="test lint"
)
order=(fetch compile lint test package)
declare -A status

run_job() {
  local job=$1 d
  for d in ${deps[$job]}; do
    if [[ ${status[$d]} != done ]]; then
      echo "  $job blocked by $d"
      status[$job]=blocked
      return 1
    fi
  done
  if [[ $job == lint ]]; then
    echo "  lint: warnings=2"
  fi
  if [[ $job == test ]]; then
    echo "  test: 3 passed"
  fi
  status[$job]=done
  return 0
}

round=0
pending=${#order[@]}
while (( pending > 0 && round < 10 )); do
  round=$((round + 1))
  pending=0
  for job in "${order[@]}"; do
    [[ ${status[$job]:-} == done ]] && continue
    pending=$((pending + 1))
    echo "round $round: $job"
    run_job "$job"
  done
done

echo "rounds=$round"
for job in "${order[@]}"; do
  printf '%-8s %s\n' "$job" "${status[$job]:-none}"
done

# === realistic6__07_bank_recon ===
#!/bin/bash
# Reconcile a ledger against a bank statement, both written to temp files
dir=$(mktemp -d)
cat > "$dir/ledger.csv" <<'L'
2024-01-02,rent,-1200.00
2024-01-03,salary,3000.00
2024-01-05,coffee,-4.50
2024-01-09,utilities,-88.10
2024-01-11,refund,20.00
L
cat > "$dir/bank.csv" <<'B'
2024-01-02,rent,-1200.00
2024-01-03,salary,3000.00
2024-01-05,coffee,-4.75
2024-01-09,utilities,-88.10
2024-01-12,transfer,-500.00
B

matched=0
unmatched=0
mismatch=0
balance=0
while IFS=, read -r date desc amt; do
  if grep -q "^$date,$desc,$amt\$" "$dir/bank.csv"; then
    matched=$((matched + 1))
  elif grep -q "^$date,$desc," "$dir/bank.csv"; then
    bank_amt=$(grep "^$date,$desc," "$dir/bank.csv" | cut -d, -f3)
    printf 'MISMATCH %s %s ledger=%s bank=%s\n' "$date" "$desc" "$amt" "$bank_amt"
    mismatch=$((mismatch + 1))
  else
    echo "UNMATCHED ledger: $date $desc $amt"
    unmatched=$((unmatched + 1))
  fi
  balance=$(echo "$balance + $amt" | bc 2>/dev/null || echo "$balance")
done < "$dir/ledger.csv"

while IFS=, read -r date desc amt; do
  if ! grep -q "^$date,$desc," "$dir/ledger.csv"; then
    echo "UNMATCHED bank: $date $desc $amt"
    unmatched=$((unmatched + 1))
  fi
done < "$dir/bank.csv"

echo "matched=$matched mismatch=$mismatch unmatched=$unmatched"
rm -rf "$dir"
if (( mismatch + unmatched > 0 )); then
  exit 1
fi

# === realistic6__08_dep_resolver ===
#!/bin/bash
# Resolve a package install order from a fake manifest; detects cycles
manifest='app: web db
web: http json
db: json
http:
json:
cli: app log
log:'

declare -A requires
declare -a names
while IFS=: read -r pkg rest; do
  [ -z "$pkg" ] && continue
  names+=("$pkg")
  requires[$pkg]=$(echo $rest)
done <<< "$manifest"

declare -A state
declare -a out
visit() {
  local p=$1 dep
  case ${state[$p]:-} in
    done) return 0 ;;
    visiting) echo "cycle at $p" >&2; return 1 ;;
  esac
  state[$p]=visiting
  for dep in ${requires[$p]}; do
    if [ -z "${requires[$dep]+x}" ]; then
      echo "unknown dependency '$dep' of '$p'" >&2
      return 1
    fi
    visit "$dep" || return 1
  done
  state[$p]=done
  out+=("$p")
}

rc=0
for n in "${names[@]}"; do
  visit "$n" || { rc=$?; break; }
done
echo "install order: ${out[*]}"
echo "count: ${#out[@]} rc=$rc"

requires[json]="app"
state=()
out=()
visit app
echo "after cycle injection rc=$?"
exit "$rc"

# === realistic6__09_word_ladder ===
#!/bin/bash
# Check whether each step of a proposed word ladder changes exactly one letter
check_step() {
  local a=$1 b=$2 i diff=0
  [ "${#a}" -eq "${#b}" ] || return 1
  for (( i=0; i<${#a}; i++ )); do
    [ "${a:i:1}" != "${b:i:1}" ] && diff=$((diff+1))
  done
  [ "$diff" -eq 1 ]
}

dict_file=$(mktemp)
printf '%s\n' cold cord card ward warm word wore core bore >"$dict_file"

ladder=(cold cord card ward warm)
valid=1
for ((k = 0; k + 1 < ${#ladder[@]}; k++)); do
  from=${ladder[k]}; to=${ladder[k+1]}
  if check_step "$from" "$to"; then
    if grep -qx -- "$to" "$dict_file"; then
      echo "step $k ok: $from -> $to"
    else
      echo "step $k not in dictionary: $to"
      valid=0
    fi
  else
    echo "step $k invalid: $from -> $to"
    valid=0
  fi
done

bad=(cold core warm)
for w in "${bad[@]}"; do
  grep -qx "$w" "$dict_file" && echo "$w: in dict" || echo "$w: missing"
done
rm -f "$dict_file"
if [ $valid = 1 ]; then echo "ladder valid"; else echo "ladder invalid"; exit 1; fi

# === realistic6__10_logfilter_getopts ===
#!/bin/bash
# Log level filter CLI using getopts, reading a generated log
usage() { echo "usage: $0 [-l LEVEL] [-n N] [-v] [-c]" >&2; }
min_level=INFO
limit=0
verbose=0
count_only=0
level_num() {
  case $1 in
    DEBUG) echo 0 ;; INFO) echo 1 ;; WARN) echo 2 ;; ERROR) echo 3 ;;
    *) echo -1 ;;
  esac
}
while getopts ":l:n:vc" opt; do
  case $opt in
    l) min_level=$OPTARG ;;
    n) limit=$OPTARG ;;
    v) verbose=$((verbose + 1)) ;;
    c) count_only=1 ;;
    :) echo "option -$OPTARG needs a value" >&2; usage; exit 2 ;;
    \?) echo "unknown option -$OPTARG" >&2; usage; exit 2 ;;
  esac
done
shift $((OPTIND - 1))

if [ "$(level_num "$min_level")" -lt 0 ]; then
  echo "bad level: $min_level" >&2
  exit 2
fi
min=$(level_num "$min_level")

log=$(cat <<'LOG'
DEBUG boot start
INFO listening on 8080
WARN disk 85%
ERROR db timeout
INFO request /a
ERROR request /b failed
LOG
)

shown=0
total=0
while IFS= read -r line; do
  lvl=${line%% *}
  msg=${line#* }
  total=$((total + 1))
  (( $(level_num "$lvl") < min )) && continue
  if (( limit > 0 && shown >= limit )); then break; fi
  shown=$((shown + 1))
  if (( count_only )); then continue; fi
  if (( verbose )); then
    printf '%02d %-5s %s\n' "$total" "$lvl" "$msg"
  else
    echo "$msg"
  fi
done <<< "$log"
echo "shown=$shown of $total"

# === realistic6__11_dup_finder ===
#!/bin/bash
# Find duplicate files by content checksum in a temp directory
root=$(mktemp -d)
mkdir -p "$root/a/sub" "$root/b"
printf 'alpha\n' > "$root/a/one.txt"
printf 'beta\n'  > "$root/a/two.txt"
printf 'alpha\n' > "$root/a/sub/copy_of_one.txt"
printf 'gamma\n' > "$root/b/three.txt"
printf 'beta\n'  > "$root/b/two_again.txt"
printf 'delta\n' > "$root/b/unique.txt"

declare -A seen
dups=0
cd "$root" || exit 1
while read -r sum size path; do
  if [ -n "${seen[$sum]:-}" ]; then
    echo "dup: $path (same as ${seen[$sum]}, $size bytes)"
    dups=$((dups + 1))
  else
    seen[$sum]=$path
  fi
done < <(find . -type f -print0 | sort -z | xargs -0 cksum | awk '{print $1, $2, $3}')

echo "duplicates found: $dups"
echo "unique files: ${#seen[@]}"
cd / && rm -rf "$root"

# === realistic6__12_snapshot_rollback ===
#!/bin/bash
# Snapshot and rollback a temp directory using tar
set -e
work=$(mktemp -d)
cd "$work"
mkdir data
echo "v1 config" > data/app.conf
echo "users=10" > data/users.txt

snapshot() {
  local name=$1
  tar -cf "snap_$name.tar" -C data .
  echo "snapshot $name created"
}

rollback() {
  local name=$1
  if [ ! -f "snap_$name.tar" ]; then
    echo "no such snapshot: $name" >&2
    return 1
  fi
  rm -rf data
  mkdir data
  tar -xf "snap_$name.tar" -C data
  echo "rolled back to $name"
}

snapshot base
echo "v2 config" > data/app.conf
echo "extra" > data/new.txt
snapshot changed
ls data | sort
rollback base
ls data | sort
cat data/app.conf
rollback missing || echo "rollback failed as expected"
rm -f data/users.txt
rollback changed
cat data/app.conf
cd /
rm -rf "$work"

# === realistic6__13_histogram_wc ===
#!/bin/bash
# Word length histogram over a here-doc paragraph, with bar output
text="The quick brown fox jumps over the lazy dog. Pack my box with five dozen liquor jugs!
How vexingly quick daft zebras jump."

declare -a hist
longest=0
words=0
for w in $(echo "$text" | tr -cs 'A-Za-z' '\n'); do
  n=${#w}
  hist[$n]=$(( ${hist[$n]:-0} + 1 ))
  (( n > longest )) && longest=$n
  words=$((words + 1))
done

for ((len = 1; len <= longest; len++)); do
  count=${hist[len]:-0}
  bar=""
  for ((i = 0; i < count; i++)); do bar+="#"; done
  printf '%2d | %-8s %d\n' "$len" "$bar" "$count"
done
echo "words: $words, longest: $longest"
lines=$(printf '%s\n' "$text" | wc -l)
echo "lines: ${lines// /}"

# === realistic6__14_retry_queue ===
#!/bin/bash
# Retry a flaky command using a counter file, with exponential-looking backoff labels
state=$(mktemp)
echo 0 > "$state"
flaky() {
  local n
  n=$(cat "$state")
  n=$((n + 1))
  echo "$n" > "$state"
  if (( n < 3 )); then
    echo "attempt $n: failed" >&2
    return 1
  fi
  echo "attempt $n: ok"
  return 0
}

retry() {
  local max=$1; shift
  local attempt=1 delay=1
  until "$@"; do
    if (( attempt >= max )); then
      echo "giving up after $attempt attempts"
      return 1
    fi
    echo "  wait ${delay}s before retry"
    attempt=$((attempt + 1))
    delay=$((delay * 2))
  done
  echo "succeeded after $attempt"
}

retry 5 flaky && echo "outer ok"
echo 0 > "$state"
retry 2 flaky || echo "outer failed with $?"
rm -f "$state"

# === realistic6__15_csv_report_pivot ===
#!/bin/bash
# Pivot a small sales CSV into per-region totals with sorted output
input=$(cat <<'CSV'
region,product,units,price
north,widget,4,2.50
south,gadget,1,10.00
north,gadget,2,10.00
east,widget,10,2.50
south,widget,3,2.50
CSV
)

declare -A totals units
regions=()
first=1
while IFS=, read -r region product qty price; do
  if (( first )); then first=0; continue; fi
  [[ -v totals[$region] ]] || regions+=("$region")
  revenue=$(awk -v q="$qty" -v p="$price" 'BEGIN { printf "%.2f", q * p }')
  totals[$region]=$(awk -v a="${totals[$region]:-0}" -v b="$revenue" 'BEGIN { printf "%.2f", a + b }')
  units[$region]=$(( ${units[$region]:-0} + qty ))
done <<< "$input"

IFS=$'\n' sorted=($(printf '%s\n' "${regions[@]}" | sort))
unset IFS
printf '%-8s %6s %10s\n' REGION UNITS REVENUE
for r in "${sorted[@]}"; do
  printf '%-8s %6d %10s\n' "$r" "${units[$r]}" "${totals[$r]}"
done
grand=$(printf '%s\n' "${totals[@]}" | awk '{s+=$1} END {printf "%.2f", s}')
echo "grand total: $grand"

# === realistic7__01_ssg ===
#!/bin/bash
# Tiny static site generator: markdown-ish pages -> html in a temp dir
set -e
SRC=$(mktemp -d)
OUT=$(mktemp -d)
trap 'rm -rf "$SRC" "$OUT"' EXIT

cat > "$SRC/index.md" <<'MD'
# Welcome
This is the home page.
- link one
- link two
MD
cat > "$SRC/about.md" <<'MD'
# About us
We *build* things & break them.
MD
cat > "$SRC/blog-first.md" <<'MD'
## First post
Hello <world>.
MD

escape_html() {
    local s=$1
    s=${s//&/&amp;}
    s=${s//</&lt;}
    s=${s//>/&gt;}
    printf '%s' "$s"
}

render_line() {
    local line=$1 out
    case $line in
        '# '*)  out="<h1>${line#\# }</h1>" ;;
        '## '*) out="<h2>${line#\#\# }</h2>" ;;
        '- '*)  out="<li>$(escape_html "${line:2}")</li>" ;;
        '')     out="" ;;
        *)      out="<p>$(escape_html "$line")</p>" ;;
    esac
    out=${out//\*build\*/<em>build<\/em>}
    printf '%s\n' "$out"
}

count=0
for md in "$SRC"/*.md; do
    name=$(basename "$md" .md)
    body=""
    in_list=0
    while IFS= read -r line; do
        html=$(render_line "$line")
        if [[ $line == -* && $in_list -eq 0 ]]; then
            body+="<ul>"$'\n'; in_list=1
        elif [[ $line != -* && $in_list -eq 1 ]]; then
            body+="</ul>"$'\n'; in_list=0
        fi
        body+="$html"$'\n'
    done < "$md"
    (( in_list )) && body+="</ul>"$'\n'
    printf '<html><head><title>%s</title></head>\n<body>\n%s</body></html>\n' \
        "$name" "$body" > "$OUT/$name.html"
    ((count++))
done

echo "built $count pages"
for f in "$OUT"/*.html; do
    echo "== $(basename "$f") ($(wc -l < "$f") lines)"
    grep -E '<(h[12]|li|em)' "$f" | sed 's/^ *//'
done

# === realistic7__02_gradebook ===
#!/bin/bash
# Grade book: reads a fixed roster, computes averages, letters and a histogram
declare -A scores
declare -a names=()

load() {
    local name rest
    while IFS=: read -r name rest; do
        [[ -z $name || $name == \#* ]] && continue
        names+=("$name")
        scores[$name]=$rest
    done <<'DATA'
# name:scores
alice:90 85 77
bob:60 72 58 65
carol:100 95
dan:
erin:88 91 79 84 90
DATA
}

letter() {
    local avg=$1
    if (( avg >= 90 )); then echo A
    elif (( avg >= 80 )); then echo B
    elif (( avg >= 70 )); then echo C
    elif (( avg >= 60 )); then echo D
    else echo F
    fi
}

load
total_all=0; n_all=0
declare -A hist=()
for n in "${names[@]}"; do
    read -ra s <<< "${scores[$n]}"
    if (( ${#s[@]} == 0 )); then
        printf '%-6s %s\n' "$n" "no scores"
        continue
    fi
    sum=0; min=101; max=-1
    for v in "${s[@]}"; do
        (( sum += v ))
        (( v < min )) && min=$v
        (( v > max )) && max=$v
    done
    avg=$(( sum / ${#s[@]} ))
    L=$(letter "$avg")
    hist[$L]=$(( ${hist[$L]:-0} + 1 ))
    printf '%-6s n=%d avg=%3d min=%3d max=%3d grade=%s\n' "$n" "${#s[@]}" "$avg" "$min" "$max" "$L"
    total_all=$(( total_all + sum )); n_all=$(( n_all + ${#s[@]} ))
done

echo "overall: $(( total_all / n_all )) over $n_all scores"
for g in A B C D F; do
    printf '%s %s\n' "$g" "$(printf '#%.0s' $(seq 1 "${hist[$g]:-0}"))"
done

# === realistic7__03_log_anonymize ===
#!/bin/bash
# Anonymize IPs, emails and user ids in a log, keeping stable pseudonyms
set -u
LOG=$(mktemp)
MAP=$(mktemp)
trap 'rm -f "$LOG" "$MAP"' EXIT

cat > "$LOG" <<'LOG'
2024-01-02 10:00:01 login user=alice ip=10.0.0.5 mail=alice@example.org
2024-01-02 10:00:03 login user=bob ip=10.0.0.9 mail=bob@example.org
2024-01-02 10:01:44 fail user=alice ip=10.0.0.5 mail=alice@example.org
2024-01-02 10:02:10 logout user=bob ip=192.168.1.20
LOG

declare -A pseudo
next=1
pseudonym() {
    local kind=$1 val=$2 key="$1:$2"
    if [[ -z ${pseudo[$key]+x} ]]; then
        pseudo[$key]="${kind}$next"
        next=$((next + 1))
    fi
    printf '%s' "${pseudo[$key]}"
}

anonymize_line() {
    local line=$1 tok
    local -a out=()
    for tok in $line; do
        case $tok in
            user=*) out+=("user=$(pseudonym U "${tok#user=}")") ;;
            ip=*)   out+=("ip=$(pseudonym IP "${tok#ip=}")") ;;
            mail=*) out+=("mail=$(pseudonym M "${tok#mail=}")") ;;
            *)      out+=("$tok") ;;
        esac
    done
    echo "${out[*]}"
}

while IFS= read -r line; do
    anonymize_line "$line"
done < "$LOG" | tee "$MAP.out"

echo "--- mapping"
for k in "${!pseudo[@]}"; do
    echo "$k"
done | sort
echo "distinct: ${#pseudo[@]}"
grep -c 'alice' "$MAP.out" || true

# === realistic7__04_version_mgr ===
#!/bin/bash
# Mini version manager: install fake versions, switch the "current" symlink, prune
ROOT=$(mktemp -d)
trap 'rm -rf "$ROOT"' EXIT
cd "$ROOT" || exit 1
mkdir -p versions bin

install_version() {
    local v=$1
    if [[ -d versions/$v ]]; then
        echo "already installed: $v"
        return 0
    fi
    mkdir -p "versions/$v/bin"
    printf '#!/bin/sh\necho tool %s\n' "$v" > "versions/$v/bin/tool"
    chmod +x "versions/$v/bin/tool"
    echo "installed $v"
}

use_version() {
    local v=$1
    [[ -d versions/$v ]] || { echo "no such version: $v" >&2; return 1; }
    ln -sfn "../versions/$v" current
    echo "now using $v"
}

list_versions() {
    local d
    for d in versions/*/; do
        d=${d%/}; d=${d#versions/}
        if [[ -L current && $(readlink current) == "../versions/$d" ]]; then
            echo "* $d"
        else
            echo "  $d"
        fi
    done
}

prune() {
    local keep=$1 dirs=() i
    mapfile -t dirs < <(ls versions | sort -V)
    local total=${#dirs[@]}
    for (( i = 0; i < total - keep; i++ )); do
        rm -rf "versions/${dirs[i]}"
        echo "pruned ${dirs[i]}"
    done
}

install_version 1.2.0
install_version 1.10.0
install_version 1.9.3
install_version 2.0.0
install_version 1.2.0
use_version 1.10.0
use_version 9.9.9 || echo "failed as expected"
list_versions
prune 2
list_versions
if [[ -L current ]]; then
    ./current/bin/tool
    echo "link target: $(readlink current)"
fi

# === realistic7__05_quiz ===
#!/bin/bash
# Quiz runner over a fixed list of questions and answers, simulated answers from a heredoc
questions=(
    "Capital of France?|paris"
    "2 + 2?|4"
    "Color of grass?|green"
    "Largest planet?|jupiter"
)
responses=$(cat <<'ANS'
Paris
5
  GREEN  
Jupiter
ANS
)

score=0
total=${#questions[@]}
idx=0
while IFS= read -r reply; do
    (( idx >= total )) && break
    IFS='|' read -r prompt answer <<< "${questions[idx]}"
    reply=${reply//[[:space:]]/}
    reply=${reply,,}
    if [[ $reply == "$answer" ]]; then
        (( score++ ))
        result=correct
    else
        result="wrong (expected $answer)"
    fi
    printf 'Q%d %-22s -> %s\n' $((idx + 1)) "$prompt" "$result"
    idx=$((idx + 1))
done <<< "$responses"

echo "score: $score/$total"
pct=$(( 100 * score / total ))
case $pct in
    100) echo "perfect" ;;
    [5-9]?) echo "passed" ;;
    *) echo "failed at ${pct}%" ;;
esac
[[ $score -eq $total ]]
echo "exit check: $?"

# === realistic7__06_sudoku_check ===
#!/bin/bash
# Validate a 9x9 sudoku grid: rows, columns and 3x3 boxes must hold 1-9 once each
grid=(
"534678912"
"672195348"
"198342567"
"859761423"
"426853791"
"713924856"
"961537284"
"287419635"
"345286179"
)

check_group() {
    local label=$1; shift
    local -A seen=()
    local d
    for d in "$@"; do
        if [[ $d == . || -z $d ]]; then
            echo "$label: empty cell"
            return 1
        fi
        if [[ -n ${seen[$d]} ]]; then
            echo "$label: duplicate $d"
            return 1
        fi
        seen[$d]=1
    done
    return 0
}

errors=0
for ((r = 0; r < 9; r++)); do
    check_group "row $((r + 1))" $(echo "${grid[r]}" | grep -o .) || errors=$((errors + 1))
done
for ((c = 0; c < 9; c++)); do
    col=()
    for ((r = 0; r < 9; r++)); do
        col+=("${grid[r]:c:1}")
    done
    check_group "col $((c + 1))" "${col[@]}" || errors=$((errors + 1))
done
for ((br = 0; br < 9; br += 3)); do
    for ((bc = 0; bc < 9; bc += 3)); do
        box=()
        for ((r = br; r < br + 3; r++)); do
            for ((c = bc; c < bc + 3; c++)); do
                box+=("${grid[r]:c:1}")
            done
        done
        check_group "box $((br / 3 * 3 + bc / 3 + 1))" "${box[@]}" || errors=$((errors + 1))
    done
done
echo "errors: $errors"
exit "$errors"

# === realistic7__07_cart ===
#!/bin/bash
# Shopping cart with per-line and cart-level discounts, all money in integer cents
declare -a sku=() qty=() price=()
add_item() {
    sku+=("$1"); qty+=("$2"); price+=("$3")
}

fmt_cents() {
    local c=$1 sign=""
    (( c < 0 )) && { sign="-"; c=$(( -c )); }
    printf '%s$%d.%02d' "$sign" $(( c / 100 )) $(( c % 100 ))
}

add_item widget 3 1250
add_item gadget 1 9999
add_item gizmo 12 199
add_item doohickey 0 500

subtotal=0
for i in "${!sku[@]}"; do
    line=$(( qty[i] * price[i] ))
    if [ "${qty[$i]}" -ge 10 ]; then
        disc=$(( line / 10 ))
        echo "bulk discount on ${sku[$i]}: -$(fmt_cents $disc)"
        line=$(( line - disc ))
    fi
    if [ "${qty[$i]}" -eq 0 ]; then
        echo "skipping ${sku[$i]} (qty 0)"
        continue
    fi
    printf '%-10s x%-3s %10s\n' "${sku[$i]}" "${qty[$i]}" "$(fmt_cents "$line")"
    subtotal=$(( subtotal + line ))
done

coupon=${1:-SAVE10}
case $coupon in
    SAVE10) cart_disc=$(( subtotal * 10 / 100 )) ;;
    FLAT5)  cart_disc=500 ;;
    *)      cart_disc=0 ;;
esac
(( cart_disc > subtotal )) && cart_disc=$subtotal

tax=$(( (subtotal - cart_disc) * 8 / 100 ))
total=$(( subtotal - cart_disc + tax ))

echo "subtotal: $(fmt_cents $subtotal)"
echo "coupon $coupon: -$(fmt_cents $cart_disc)"
echo "tax: $(fmt_cents $tax)"
echo "total: $(fmt_cents $total)"
[[ $total -gt 10000 ]] && echo "free shipping: no" || echo "free shipping: yes"

# === realistic7__08_timesheet ===
#!/bin/bash
# Timesheet calculator: parses HH:MM ranges, handles breaks and overnight shifts
to_minutes() {
    local t=$1
    local h=${t%%:*} m=${t##*:}
    echo $(( 10#$h * 60 + 10#$m ))
}

fmt_hm() {
    local m=$1
    printf '%d:%02d' $(( m / 60 )) $(( m % 60 ))
}

entries='Mon 09:00-17:30 break=30
Tue 08:15-12:00 break=0
Wed 22:00-06:15 break=45
Thu 10:00-10:00 break=0
Fri 13:20-18:05 break=15'

grand=0
while read -r day span brk; do
    start=${span%-*}; end=${span#*-}
    s=$(to_minutes "$start"); e=$(to_minutes "$end")
    if (( e < s )); then
        e=$(( e + 24 * 60 ))
        note=" (overnight)"
    elif (( e == s )); then
        e=$s; note=" (empty)"
    else
        note=""
    fi
    b=${brk#break=}
    worked=$(( e - s - b ))
    grand=$(( grand + worked ))
    printf '%s %s-%s worked %s%s\n' "$day" "$start" "$end" "$(fmt_hm $worked)" "$note"
done <<< "$entries"

echo "total: $(fmt_hm $grand)"
hours=$(( grand / 60 ))
rem=$(( grand % 60 ))
if (( rem >= 30 )); then
    echo "rounded hours: $(( hours + 1 ))"
else
    echo "rounded hours: $hours"
fi

# === realistic7__09_contacts ===
#!/bin/bash
# Contact book: add, search by any field, delete and list, with associative arrays
declare -A phone email
declare -a order=()

add() {
    local name=$1 p=$2 e=$3
    if [[ -n ${phone[$name]:-} ]]; then
        echo "exists: $name" >&2
        return 1
    fi
    phone[$name]=$p
    email[$name]=$e
    order+=("$name")
}

remove() {
    local name=$1 new=() x
    unset 'phone[$name]' 'email[$name]'
    for x in "${order[@]}"; do
        [[ $x != "$name" ]] && new+=("$x")
    done
    order=("${new[@]}")
}

search() {
    local q=${1,,} n
    for n in "${order[@]}"; do
        local hay="${n,,} ${phone[$n]} ${email[$n],,}"
        if [[ $hay == *"$q"* ]]; then
            printf '%-8s %-12s %s\n' "$n" "${phone[$n]}" "${email[$n]}"
        fi
    done
}

add "Ada" "555-0101" "ada@example.com"
add "Grace" "555-0199" "grace@navy.example"
add "Linus" "555-0142" "linus@kernel.example"
add "Ada" "555-9999" "dup@example.com" || echo "duplicate rejected"

echo "search 'example':"
search example
echo "search '01':"
search 01
remove Grace
echo "after remove:"
for n in "${order[@]}"; do echo "  $n"; done
echo "count: ${#order[@]} keys: ${#phone[@]}"
search grace || echo "grace not found"

# === realistic7__10_reorder ===
#!/bin/bash
# Inventory reorder report: flags items below reorder point and suggests order quantities
items='SKU-100|Bolts M6|120|150|40
SKU-205|Nuts M6|35|100|25
SKU-310|Washers|500|200|0
SKU-412|Springs|7|20|12
SKU-507|Brackets|0|10|8'

reorder_qty() {
    local onhand=$1 min=$2 pack=$3 need
    need=$(( min * 2 - onhand ))
    (( need <= 0 )) && { echo 0; return; }
    if (( pack > 0 )); then
        echo $(( (need + pack - 1) / pack * pack ))
    else
        echo "$need"
    fi
}

printf '%-8s %-10s %6s %6s %8s %s\n' SKU ITEM ONHAND MIN ORDER STATUS
total_cost=0
flagged=0
while IFS='|' read -r sku name onhand min pack; do
    qty=$(reorder_qty "$onhand" "$min" "$pack")
    if (( onhand == 0 )); then
        status=OUT
    elif (( onhand < min )); then
        status=LOW
    else
        status=ok
    fi
    if [[ $status != ok ]]; then
        flagged=$((flagged + 1))
    fi
    printf '%-8s %-10s %6d %6d %8d %s\n' "$sku" "$name" "$onhand" "$min" "$qty" "$status"
    total_cost=$(( total_cost + qty * 3 ))
done <<< "$items"
echo "flagged: $flagged, est cost: \$$total_cost.00"

# === realistic7__11_diffsum ===
#!/bin/bash
# Summarize differences between two text files: counts of added, removed and changed lines
old=$(mktemp); new=$(mktemp)
trap 'rm -f "$old" "$new"' EXIT

printf '%s\n' alpha beta gamma delta epsilon zeta > "$old"
printf '%s\n' alpha BETA gamma delta eta zeta theta > "$new"

added=0 removed=0 same=0
while IFS= read -r line; do
    case $line in
        '<'*) removed=$((removed + 1)); echo "- ${line:2}" ;;
        '>'*) added=$((added + 1));   echo "+ ${line:2}" ;;
        *)    same=$((same + 1)) ;;
    esac
done < <(diff "$old" "$new")

echo "summary: +$added -$removed unchanged=$same"
common=$(comm -12 <(sort "$old") <(sort "$new") | wc -l)
echo "common lines: $common"
only_old=$(comm -23 <(sort "$old") <(sort "$new") | tr '\n' ' ')
echo "only in old: ${only_old% }"
if diff -q "$old" "$new" >/dev/null; then
    echo "identical"
else
    echo "differ (exit $?)"
fi

# === realistic7__12_config_migrate ===
#!/bin/bash
# Migrate an old key=value config to a new layout: rename keys, drop deprecated, add defaults
cfg=$(mktemp)
trap 'rm -f "$cfg"' EXIT
cat > "$cfg" <<'OLD'
# legacy config
server_host = example.internal
server_port=8080
debug_mode = yes
log_dir=/var/log/app
timeout_secs = 30
; deprecated section
old_cache_size=512
OLD

declare -A renames=( [server_host]=host [server_port]=port [log_dir]=logging.dir [timeout_secs]=timeout )
declare -a dropped=()
declare -A out=()

while IFS= read -r raw; do
    line=${raw%%#*}
    line=${line%%;*}
    line=$(echo "$line" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')
    [[ -z $line ]] && continue
    key=${line%%=*}
    val=${line#*=}
    key=${key// /}; val=${val# }
    case $key in
        debug_mode)
            case $val in
                yes|true|1) val=on ;;
                *)          val=off ;;
            esac
            key=debug ;;
        old_*) dropped+=("$key"); continue ;;
    esac
    new=${renames[$key]:-$key}
    out[$new]=$val
done < "$cfg"

out[version]=2
out[timeout]=${out[timeout]:-60}

for k in $(printf '%s\n' "${!out[@]}" | sort); do
    printf '%s = %s\n' "$k" "${out[$k]}"
done
echo "dropped: ${dropped[*]}"

# === realistic7__13_maze_bfs ===
#!/bin/bash
# Shortest path through a text maze using BFS over a flat queue array
maze=(
"S.#....."
".##.###."
"....#..."
"##.##.#."
"...#..#E"
)
rows=${#maze[@]}
cols=${#maze[0]}

cell() { echo "${maze[$1]:$2:1}"; }

find_char() {
    local ch=$1 r c
    for (( r = 0; r < rows; r++ )); do
        for (( c = 0; c < cols; c++ )); do
            if [[ $(cell "$r" "$c") == "$ch" ]]; then
                echo "$r $c"
                return 0
            fi
        done
    done
    return 1
}

read -r sr sc < <(find_char S)
read -r er ec < <(find_char E)

declare -A dist
declare -a queue=("$sr,$sc")
dist["$sr,$sc"]=0
head=0
dirs=("-1 0" "1 0" "0 -1" "0 1")

while (( head < ${#queue[@]} )); do
    cur=${queue[head]}; (( head++ ))
    r=${cur%,*}; c=${cur#*,}
    if (( r == er && c == ec )); then
        break
    fi
    for d in "${dirs[@]}"; do
        read -r dr dc <<< "$d"
        nr=$(( r + dr )); nc=$(( c + dc ))
        (( nr < 0 || nr >= rows || nc < 0 || nc >= cols )) && continue
        [[ $(cell "$nr" "$nc") == "#" ]] && continue
        key="$nr,$nc"
        [[ -n ${dist[$key]:-} ]] && continue
        dist[$key]=$(( dist[$cur] + 1 ))
        queue+=("$key")
    done
done

if [[ -n ${dist["$er,$ec"]:-} ]]; then
    echo "shortest path: ${dist["$er,$ec"]} steps"
else
    echo "no path"
fi
echo "visited: ${#dist[@]} cells"

# === realistic7_min__min_postinc_set_e ===
#!/bin/bash
set -e
count=0
((count++))
echo "after increment: $count"

# === realistic7_min__min_postinc_set_e2 ===
#!/bin/bash
set -e
count=0
for f in a b; do
    ((count++))
done
echo "count=$count"

# === realistic8__01_ci_runner ===
#!/usr/bin/env bash
set -euo pipefail
# Minimal CI-like pipeline runner: stages with dependencies, skip flags, summary
declare -A STAGE_CMD=( [lint]="echo linting src" [build]="echo building app" [test]="echo testing; false" [package]="echo packaging" [deploy]="echo deploying" )
declare -A STAGE_NEEDS=( [lint]="" [build]="lint" [test]="build" [package]="build test" [deploy]="package" )
ORDER=(lint build test package deploy)
declare -A STATUS=()
SKIP_DEPLOY=1

run_stage() {
    local name=$1
    local dep
    for dep in ${STAGE_NEEDS[$name]}; do
        case ${STATUS[$dep]:-none} in
            ok) ;;
            *) STATUS[$name]="skipped(dep:$dep)"; return 0 ;;
        esac
    done
    if [[ $name == deploy && $SKIP_DEPLOY -eq 1 ]]; then
        STATUS[$name]="skipped(flag)"
        return 0
    fi
    echo "--> stage $name: ${STAGE_CMD[$name]}"
    if output=$(eval "${STAGE_CMD[$name]}" 2>&1); then
        STATUS[$name]=ok
    else
        STATUS[$name]="failed"
        echo "    output: $output" | sed 's/^/    /'
    fi
    echo "$output" | head -n 3
}

for s in "${ORDER[@]}"; do
    run_stage "$s"
done

echo "== summary =="
passed=0; failed=0; skipped=0
for s in "${ORDER[@]}"; do
    st=${STATUS[$s]}
    printf '%-10s %s\n' "$s" "$st"
    case $st in
        ok) ((passed++)) ;;
        failed) ((failed++)) ;;
        *) ((skipped++)) || true ;;
    esac
done
echo "passed=$passed failed=$failed skipped=$skipped"
[[ $failed -eq 0 ]] || exit 3

# === realistic8__02_release_checklist ===
#!/bin/bash
# Release checklist verifier on a temp repo-like tree
set -u
work=$(mktemp -d)
cd "$work" || exit 1
mkdir -p docs src
printf 'Version: 1.4.0\n' > VERSION
printf '# Changelog\n\n## 1.4.0\n- fixed bugs\n' > CHANGELOG.md
printf 'print("hi")\n' > src/main.py
touch docs/README.md
rm -f LICENSE

failures=0
check() {
    local label=$1; shift
    if "$@" >/dev/null 2>&1; then
        printf '[PASS] %s\n' "$label"
    else
        printf '[FAIL] %s\n' "$label"
        failures=$((failures + 1))
    fi
}

check "VERSION file exists" test -f VERSION
check "changelog has entry" grep -q "^## $(cat VERSION | sed 's/Version: //')" CHANGELOG.md
check "LICENSE present" test -f LICENSE
check "docs dir not empty" test -n "$(ls -A docs)"
check "no TODO in src" bash -c '! grep -rn TODO src'
check "main.py has print" grep -q "print" src/main.py

version=$(sed -n 's/^Version: *//p' VERSION)
case "$version" in
    [0-9]*.[0-9]*.[0-9]*) echo "version format ok: $version" ;;
    *) echo "bad version: $version"; failures=$((failures + 1)) ;;
esac

if (( failures > 0 )); then
    echo "$failures check(s) failed"
    rm -rf "$work"
    exit 1
fi
echo "all checks passed"
rm -rf "$work"

# === realistic8__03_passwd_parser ===
#!/bin/bash
# Parse a passwd-like file: group users by shell, report system vs human accounts
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
cat > "$tmp" <<'DATA'
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
alice:x:1000:1000:Alice Smith,,,:/home/alice:/bin/bash
bob:x:1001:1000:Bob:/home/bob:/bin/zsh
# comment line
svc:x:999:999:service:/var/lib/svc:/usr/sbin/nologin
carol:x:1002:1002:Carol Jones:/home/carol:/bin/sh
DATA

declare -A by_shell
declare -a system_users=()
human=0
while IFS=: read -r user _ uid gid gecos home shell; do
    [[ -z "$user" || "$user" == \#* ]] && continue
    by_shell[$shell]+="$user "
    if (( uid < 1000 )); then
        system_users+=("$user")
    else
        (( human++ ))
        name=${gecos%%,*}
        echo "human: ${user} (${name:-?}) uid=$uid home=$home"
    fi
done < "$tmp"

echo "system accounts: ${#system_users[@]} -> ${system_users[*]}"
echo "human accounts: $human"
for sh in "${!by_shell[@]}"; do
    :
done
for sh in $(printf '%s\n' "${!by_shell[@]}" | sort); do
    members=(${by_shell[$sh]})
    printf '%-20s %d: %s\n' "$sh" "${#members[@]}" "${members[*]}"
done

# === realistic8__04_hosts_editor ===
#!/bin/bash
# Edit a hosts-like file: add, remove, and replace entries idempotently
set -e
hosts=$(mktemp)
trap 'rm -f "$hosts"' EXIT
printf '%s\n' "127.0.0.1 localhost" "10.0.0.5 db.local" "10.0.0.6 cache.local" > "$hosts"

set_host() {
    local ip=$1 name=$2 tmp
    tmp=$(mktemp)
    awk -v name="$name" '$2 != name' "$hosts" > "$tmp"
    printf '%s %s\n' "$ip" "$name" >> "$tmp"
    mv "$tmp" "$hosts"
}

remove_host() {
    local name=$1
    local before after
    before=$(wc -l < "$hosts")
    sed -i.bak "/[[:space:]]$name\$/d" "$hosts"
    rm -f "$hosts.bak"
    after=$(wc -l < "$hosts")
    echo "removed $((before - after)) line(s) for $name"
}

set_host 10.0.0.7 db.local
set_host 10.0.0.9 api.local
set_host 10.0.0.9 api.local
remove_host cache.local
remove_host nothere.local

echo "--- contents"
cat "$hosts"
echo "--- lookup"
for h in db.local api.local cache.local; do
    if ip=$(awk -v n="$h" '$2 == n {print $1; exit}' "$hosts"); then
        echo "$h -> ${ip:-none}"
    else
        echo "$h -> missing"
    fi
done
echo "total: $(grep -c . "$hosts")"

# === realistic8__05_log_by_hour ===
#!/bin/bash
# Summarize an access log by hour and by status class
set -euo pipefail
log=$(mktemp)
trap 'rm -f "$log"' EXIT
cat >"$log" <<'LOG'
10.0.0.1 - - [12/Mar/2024:08:01:12 +0000] "GET /index.html HTTP/1.1" 200 512
10.0.0.2 - - [12/Mar/2024:08:17:44 +0000] "GET /api/items HTTP/1.1" 500 37
10.0.0.1 - - [12/Mar/2024:09:03:01 +0000] "POST /api/items HTTP/1.1" 201 99
10.0.0.3 - - [12/Mar/2024:09:45:59 +0000] "GET /missing HTTP/1.1" 404 0
10.0.0.2 - - [12/Mar/2024:09:46:00 +0000] "GET /index.html HTTP/1.1" 304 0
10.0.0.4 - - [12/Mar/2024:11:12:00 +0000] "GET /api/items HTTP/1.1" 200 2048
malformed line here
10.0.0.4 - - [12/Mar/2024:11:59:59 +0000] "DELETE /api/items/3 HTTP/1.1" 503 12
LOG

declare -A hits errs
total=0
while read -r ip _ _ stamp _ method path _ status bytes; do
    # stamp looks like [12/Mar/2024:08:01:12
    [[ $stamp =~ :([0-9]{2}): ]] || continue
    hour=${BASH_REMATCH[1]}
    total=$((total + 1))
    hits[$hour]=$(( ${hits[$hour]:-0} + 1 ))
    case "$status" in
        5??|4??) errs[$hour]=$(( ${errs[$hour]:-0} + 1 )) ;;
    esac
done < "$log"

echo "total requests: $total"
for h in $(printf '%s\n' "${!hits[@]}" | sort -n); do
    printf 'hour %s: %2d hits, %d errors\n' "$h" "${hits[$h]}" "${errs[$h]:-0}"
done
busiest=""
max=-1
for h in "${!hits[@]}"; do
    if (( hits[$h] > max )); then max=${hits[$h]}; busiest=$h; fi
done
echo "busiest hour: $busiest ($max)"

# === realistic8__06_crontab_lint ===
#!/bin/bash
# Lint crontab-like entries: field count, ranges, and command presence
lint_line() {
    local lineno=$1 line=$2
    local -a f
    read -r -a f <<< "$line"
    if (( ${#f[@]} < 6 )); then
        echo "line $lineno: expected >=6 fields, got ${#f[@]}"
        return 1
    fi
    local names=(minute hour dom month dow)
    local limits=(59 23 31 12 7)
    local i v
    for i in 0 1 2 3 4; do
        v=${f[i]}
        if [[ $v == "*" ]]; then continue; fi
        if [[ $v =~ ^[0-9]+$ ]]; then
            if (( 10#$v > ${limits[i]} )); then
                echo "line $lineno: ${names[i]} out of range: $v"
                return 1
            fi
        elif [[ $v =~ ^\*/[0-9]+$ || $v =~ ^[0-9]+-[0-9]+$ || $v =~ ^[0-9,]+$ ]]; then
            :
        else
            echo "line $lineno: bad ${names[i]} field '$v'"
            return 1
        fi
    done
    local cmd="${f[*]:5}"
    local prog=${cmd%% *}
    if [[ $prog == /* ]]; then
        echo "line $lineno: ok (absolute: $prog)"
    else
        echo "line $lineno: ok (relative: $prog)"
    fi
}

crontab_text='# nightly jobs
0 3 * * * /usr/bin/backup --full
*/15 * * * * /usr/local/bin/poll
61 2 * * * /bin/true
30 4 1-5 * 1 cleanup.sh
5 6 * *
0,30 9-17 * * 1-5 /opt/report
x 1 * * * /bin/oops'

lineno=0
errors=0
while IFS= read -r line; do
    lineno=$((lineno + 1))
    [[ -z $line || $line == '#'* ]] && continue
    lint_line "$lineno" "$line" || errors=$((errors + 1))
done <<< "$crontab_text"
echo "errors: $errors"

# === realistic8__07_arith_eval ===
#!/bin/bash
# Tokenizer + recursive-descent evaluator for integer arithmetic with parens
set -u
tokens=()
pos=0

tokenize() {
    local s=$1 c num
    tokens=()
    while [[ -n $s ]]; do
        c=${s:0:1}
        case $c in
            ' ') s=${s:1} ;;
            [0-9])
                num=${s%%[!0-9]*}
                tokens+=("$num")
                s=${s:${#num}}
                ;;
            '+'|'-'|'*'|'/'|'%'|'('|')') tokens+=("$c"); s=${s:1} ;;
            *) echo "bad char '$c'" >&2; return 1 ;;
        esac
    done
}

peek() { printf '%s' "${tokens[pos]:-EOF}"; }
advance() { pos=$((pos + 1)); }

parse_expr() {
    local left right op
    parse_term; left=$RESULT
    while [[ $(peek) == [+-] ]]; do
        op=$(peek); advance
        parse_term; right=$RESULT
        if [[ $op == + ]]; then left=$((left + right)); else left=$((left - right)); fi
    done
    RESULT=$left
}

parse_term() {
    local left right op
    parse_factor; left=$RESULT
    while [[ $(peek) == [*/%] ]]; do
        op=$(peek); advance
        parse_factor; right=$RESULT
        case $op in
            '*') left=$((left * right)) ;;
            '/') (( right == 0 )) && { echo "division by zero" >&2; return 1; }; left=$((left / right)) ;;
            '%') left=$((left % right)) ;;
        esac
    done
    RESULT=$left
}

parse_factor() {
    local t
    t=$(peek)
    if [[ $t == '(' ]]; then
        advance; parse_expr; advance
    elif [[ $t == '-' ]]; then
        advance; parse_factor; RESULT=$((-RESULT))
    else
        RESULT=$t; advance
    fi
}

for expr in "1 + 2 * 3" "(1 + 2) * 3" "10 / (5 - 5)" "-4 + 10 % 4" "2 * (3 + 4) * 5" "7 / 2 + x"; do
    if ! tokenize "$expr"; then
        echo "$expr => tokenize error"
        continue
    fi
    pos=0
    if parse_expr 2>/dev/null; then
        echo "$expr => $RESULT"
    else
        echo "$expr => error"
    fi
done

# === realistic8__08_recipe_scaler ===
#!/bin/bash
# Scale a recipe's ingredient quantities by a factor, keeping 2 decimal places
scale_qty() {
    local qty=$1 factor=$2
    awk -v q="$qty" -v f="$factor" 'BEGIN { printf "%.2f", q * f }' | sed -E 's/\.?0+$//'
}

recipe=(
    "flour|2.5|cup"
    "sugar|0.75|cup"
    "eggs|3|each"
    "milk|1.25|cup"
    "salt|0.5|tsp"
)

servings_base=4
servings_new=${1:-6}
factor=$(awk -v a="$servings_new" -v b="$servings_base" 'BEGIN { print a / b }')
echo "Scaling from $servings_base to $servings_new servings (x$factor)"
echo "----------------------------------"

total_items=0
for row in "${recipe[@]}"; do
    IFS='|' read -r name qty unit <<< "$row"
    scaled=$(scale_qty "$qty" "$factor")
    printf '%-8s %6s %-5s\n' "$name" "$scaled" "$unit"
    total_items=$((total_items + 1))
done

echo "----------------------------------"
echo "ingredients: $total_items"
if [ "$servings_new" -gt 12 ]; then
    echo "warning: large batch, check pan size"
    exit 2
fi

# === realistic8__09_library_checkout ===
#!/usr/bin/env bash
# Library checkout simulation: books, members, loans with a limit, overdue checks
set -euo pipefail
readonly MAX_LOANS=2
declare -A owner=()      # book -> member
declare -A loans=()      # member -> count
declare -A books=( [b1]="Dune" [b2]="Emma" [b3]="Ulysses" [b4]="Beloved" )
declare -a log=()

checkout() {
    local book=$1 member=$2
    if [[ -z ${books[$book]+x} ]]; then
        log+=("ERR no such book $book"); return 1
    fi
    if [[ -n ${owner[$book]:-} ]]; then
        log+=("ERR ${books[$book]} already out to ${owner[$book]}"); return 1
    fi
    local n=${loans[$member]:-0}
    if (( n >= MAX_LOANS )); then
        log+=("ERR $member at limit ($n)"); return 1
    fi
    owner[$book]=$member
    loans[$member]=$((n + 1))
    log+=("OK $member took ${books[$book]}")
}

checkin() {
    local book=$1
    local member=${owner[$book]:-}
    [[ -n $member ]] || { log+=("ERR $book not checked out"); return 1; }
    unset "owner[$book]"
    loans[$member]=$(( loans[$member] - 1 ))
    log+=("OK $member returned ${books[$book]}")
}

checkout b1 ann
checkout b2 ann
checkout b3 ann || true
checkout b9 bo || true
checkout b1 bo || true
checkin b1
checkout b3 ann
checkin b4 || true
checkin b1 || true

printf '%s\n' "${log[@]}"
echo "--- still out:"
for b in $(printf '%s\n' "${!owner[@]}" | sort); do
    echo "  ${books[$b]} -> ${owner[$b]}"
done
echo "ann loans: ${loans[ann]}"
echo "bo loans: ${loans[bo]:-0}"

# === realistic8__10_timetable ===
#!/bin/bash
# Train timetable query: find the next departures from a station after a given HH:MM
timetable() {
cat <<'T'
EAST 07:10 Central
EAST 08:05 Central
EAST 09:30 Riverside
WEST 07:45 Central
WEST 08:50 Harbor
WEST 10:00 Harbor
EAST 11:15 Central
T
}

to_min() {
    local hh=${1%%:*} mm=${1##*:}
    echo $(( 10#$hh * 60 + 10#$mm ))
}

query() {
    local from=$1 after=$2 limit=${3:-2}
    local after_min found=0
    after_min=$(to_min "$after")
    while read -r dir time dest; do
        if (( $(to_min "$time") >= after_min )) && [[ $dir == "$from" ]]; then
            printf '%s to %-9s at %s\n' "$dir" "$dest" "$time"
            found=$((found + 1))
            (( found >= limit )) && break
        fi
    done < <(timetable)
    if (( found == 0 )); then
        echo "no departures $from after $after"
        return 1
    fi
}

query EAST 08:00
query WEST 08:00 1
query WEST 23:00 || echo "exit status $?"

# === realistic8__11_json_lines_extract ===
#!/bin/bash
# Extract fields from JSON-lines records with sed/awk (no jq), then aggregate
data=$(mktemp)
trap 'rm -f "$data"' EXIT
cat > "$data" <<'JL'
{"id": 1, "user": "ann", "event": "login", "ms": 120}
{"id": 2, "user": "bob", "event": "upload", "ms": 3400}
{"id": 3, "user": "ann", "event": "logout", "ms": 15}
{"id": 4, "user": "cy", "event": "upload", "ms": 980}
{"id": 5, "user": "bob", "event": "login", "ms": 95}
JL

field() {
    local key=$1
    sed -n -E "s/.*\"$key\": *\"?([^,\"}]*)\"?.*/\1/p"
}

echo "users:"
field user < "$data" | sort | uniq -c | awk '{ printf "  %-5s %s\n", $2, $1 }'

echo "uploads total ms:"
grep '"event": "upload"' "$data" | field ms | awk '{ s += $1 } END { print "  " s }'

echo "slow events (>500ms):"
while IFS= read -r rec; do
    ms=$(printf '%s\n' "$rec" | field ms)
    if [ "$ms" -gt 500 ]; then
        id=$(printf '%s\n' "$rec" | field id)
        ev=$(printf '%s\n' "$rec" | field event)
        echo "  #$id $ev ($ms)"
    fi
done < "$data"

count_by=$(field event < "$data" | sort | uniq -c | sort -rn | head -1)
echo "most common event:${count_by% *}" | tr -s ' '

# === realistic8__12_version_compare ===
#!/bin/bash
# Compare dotted package versions (with optional -rc suffix) and report upgrades
# returns: 0 equal, 1 a>b, 2 a<b
vcmp() {
    local a=$1 b=$2
    local IFS=.
    local -a pa pb
    read -ra pa <<< "${a%%-*}"
    read -ra pb <<< "${b%%-*}"
    local i len=${#pa[@]}
    (( ${#pb[@]} > len )) && len=${#pb[@]}
    for (( i = 0; i < len; i++ )); do
        local x=${pa[i]:-0} y=${pb[i]:-0}
        if (( x > y )); then return 1; fi
        if (( x < y )); then return 2; fi
    done
    # same numeric part: release beats prerelease
    local ra=""; [[ $a == *-* ]] && ra=${a#*-}
    local rb=""; [[ $b == *-* ]] && rb=${b#*-}
    if [[ -z $ra && -n $rb ]]; then return 1; fi
    if [[ -n $ra && -z $rb ]]; then return 2; fi
    if [[ $ra > $rb ]]; then return 1; fi
    if [[ $ra < $rb ]]; then return 2; fi
    return 0
}

installed=(
    "libfoo 1.2.9"
    "libbar 2.0.0-rc1"
    "libbaz 0.9"
    "libqux 3.1.4"
)
available=(
    "libfoo 1.10.0"
    "libbar 2.0.0"
    "libbaz 0.9.0"
    "libqux 3.1.4-beta"
)

for i in "${!installed[@]}"; do
    read -r name cur <<< "${installed[i]}"
    read -r _ new <<< "${available[i]}"
    vcmp "$new" "$cur"
    case $? in
        0) status="up to date" ;;
        1) status="UPGRADE" ;;
        2) status="downgrade?" ;;
    esac
    printf '%-8s %-10s -> %-10s %s\n' "$name" "$cur" "$new" "$status"
done

vcmp 1.2.3 1.2.3; echo "1.2.3 vs 1.2.3 -> $?"
vcmp 1.2 1.2.0; echo "1.2 vs 1.2.0 -> $?"
vcmp 2.0.0-rc2 2.0.0-rc10; echo "rc2 vs rc10 -> $?"

# === realistic8__13_cookie_jar ===
#!/bin/bash
# Cookie jar: parse Set-Cookie style lines, drop expired, serialize for a request
now=1000
declare -A jar=()
declare -A expires=()

store() {
    local line=$1
    local pair=${line%%;*}
    local name=${pair%%=*}
    local value=${pair#*=}
    local maxage=""
    if [[ $line =~ [Mm]ax-[Aa]ge=([0-9-]+) ]]; then
        maxage=${BASH_REMATCH[1]}
    fi
    if [[ -n $maxage ]]; then
        if (( maxage <= 0 )); then
            unset "jar[$name]" "expires[$name]"
            echo "deleted $name"
            return
        fi
        expires[$name]=$(( now + maxage ))
    fi
    jar[$name]=$value
    echo "stored $name"
}

expire_old() {
    local k
    for k in "${!expires[@]}"; do
        if (( expires[$k] <= now )); then
            echo "expired $k"
            unset "jar[$k]" "expires[$k]"
        fi
    done
}

store 'session=abc123; Path=/; Max-Age=60'
store 'theme=dark; Path=/'
store 'token=xyz; max-age=5'
store 'lang=en; Max-Age=0'
now=1010
expire_old

header=""
for k in $(printf '%s\n' "${!jar[@]}" | sort); do
    header+="$k=${jar[$k]}; "
done
header=${header%; }
echo "Cookie: $header"
echo "count=${#jar[@]}"

# === realistic8__14_pipeline_status ===
#!/bin/bash
# Run a pipeline of small filters and inspect PIPESTATUS per stage
set -o pipefail
fail_on_third() {
    local n=0
    while IFS= read -r line; do
        n=$((n + 1))
        if (( n == 3 )); then
            echo "stage broke at $line" >&2
            return 4
        fi
        echo "$line"
    done
}
upper() { tr 'a-z' 'A-Z'; }

printf '%s\n' alpha beta gamma delta | upper | fail_on_third | sort
echo "rc=$?"
printf '%s\n' one two | upper | sort -r
echo "rc=$?"
printf '%s\n' x y z | fail_on_third > /dev/null 2>&1
echo "status: $?"

# === realistic8__15_mini_make_targets ===
#!/bin/bash
# Mini make: targets with prerequisites, run each once in dependency order
declare -A deps=(
    [all]="app docs"
    [app]="obj/main.o obj/util.o"
    [obj/main.o]="src/main.c"
    [obj/util.o]="src/util.c src/util.h"
    [docs]="README.md"
)
declare -A recipe=(
    [all]=":"
    [app]="link app"
    [obj/main.o]="compile main"
    [obj/util.o]="compile util"
    [docs]="render docs"
    [README.md]=""
)
declare -A done_set=()
visit() {
    local t=$1 d
    if [[ -n ${done_set[$t]:-} ]]; then return; fi
    done_set[$t]=visiting
    for d in ${deps[$t]:-}; do
        visit "$d"
    done
    if [[ -n ${recipe[$t]:-} && ${recipe[$t]} != ":" ]]; then
        echo "build $t <- [${deps[$t]:-}] (${recipe[$t]})"
    fi
    done_set[$t]=built
}
visit all
echo "targets built: ${#done_set[@]}"
for k in "${!done_set[@]}"; do
    [[ ${done_set[$k]} == built ]] || echo "unbuilt: $k"
done

# === realistic8_min__local_same_stmt ===
book=G
f() {
    local book=L other=$book
    echo "other=$other"
}
f

# === realistic8_min__local_same_stmt_nou ===
set -u
f() {
    local a=1 b=$a
    echo "b=$b"
}
f

# === realistic8_min__local_same_stmt_unset ===
f() {
    local a=1 b=$a
    echo "b=[$b]"
}
f

# === realistic9__01_dotfile_install ===
#!/usr/bin/env bash
# Install dotfiles into a fake HOME by symlinking, backing up existing files.
set -u

DRY_RUN=0
usage() { echo "usage: $0 [-n] [-h HOME]" >&2; exit 2; }

while getopts ":nh:" opt; do
    case $opt in
        n) DRY_RUN=1 ;;
        h) TARGET_HOME=$OPTARG ;;
        *) usage ;;
    esac
done
shift $((OPTIND - 1))

TARGET_HOME=${TARGET_HOME:-$(mktemp -d)}
trap 'rm -rf "$REPO" "$TARGET_HOME"' EXIT
REPO=$(mktemp -d)

FILES=(bashrc gitconfig vimrc "config/nvim/init.lua")
for f in "${FILES[@]}"; do
    mkdir -p "$REPO/$(dirname "$f")"
    printf '# %s\n' "$f" > "$REPO/$f"
done

# Pre-existing file in the target home gets backed up.
mkdir -p "$TARGET_HOME/config/nvim"
echo "old vimrc" > "$TARGET_HOME/vimrc"

link_one() {
    local src=$1 dst=$2
    if [[ -L $dst ]]; then
        echo "skip (already linked): ${dst#"$TARGET_HOME"/}"
        return 0
    fi
    if [[ -e $dst ]]; then
        echo "backup: ${dst#"$TARGET_HOME"/} -> ${dst#"$TARGET_HOME"/}.bak"
        (( DRY_RUN )) || mv "$dst" "$dst.bak"
    fi
    echo "link: ${dst#"$TARGET_HOME"/}"
    if (( ! DRY_RUN )); then
        ln -s "$src" "$dst"
    fi
}

count=0
for f in "${FILES[@]}"; do
    dst="$TARGET_HOME/.${f##*/}"
    [ "$f" = "config/nvim/init.lua" ] && dst="$TARGET_HOME/config/nvim/init.lua"
    link_one "$REPO/$f" "$dst"
    ((count++))
done

echo "processed $count file(s), dry_run=$DRY_RUN"
if (( ! DRY_RUN )); then
    for f in "$TARGET_HOME"/.*; do
        [[ -L $f ]] && echo "$(basename "$f") is a symlink"
    done | sort
fi
exit 0

# === realistic9__02_deploy_dryrun ===
#!/bin/bash
# Deploy script that prints the commands it would run unless --apply is given.
set -e

declare -A HOSTS=(
    [staging]="deploy@stg.example.test"
    [prod]="deploy@prod.example.test"
)
declare -A PORTS=([staging]=2222 [prod]=22)

APPLY=false
ENV=staging
VERSION=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --apply) APPLY=true ;;
        --env=*) ENV="${1#*=}" ;;
        --version) shift; VERSION=$1 ;;
        -*) echo "unknown option: $1" >&2; exit 2 ;;
        *) break ;;
    esac
    shift
done

if [[ -z ${HOSTS[$ENV]:-} ]]; then
    echo "error: unknown env '$ENV'" >&2
    exit 1
fi
: "${VERSION:?--version is required}"

run() {
    printf '+ %q ' "$@"; echo
    if $APPLY; then
        "$@"
    fi
}

target=${HOSTS[$ENV]}
port=${PORTS[$ENV]}
artifact="app-$VERSION.tar.gz"
remote_dir="/srv/app/releases/$VERSION"

run tar -czf "$artifact" --files-from /dev/null
run scp -P "$port" "$artifact" "$target:/tmp/$artifact"
run ssh -p "$port" "$target" "mkdir -p '$remote_dir' && tar -xzf /tmp/$artifact -C '$remote_dir'"
run ssh -p "$port" "$target" "ln -sfn '$remote_dir' /srv/app/current"

echo "env=$ENV version=$VERSION apply=$APPLY"

# === realistic9__03_tap_runner ===
#!/usr/bin/env bash
# Tiny TAP-producing test runner: discovers test_* functions automatically.

passed=0
failed=0
n=0

assert_eq() {
    local want=$1 got=$2 label=${3:-value}
    if [[ $want == "$got" ]]; then
        return 0
    fi
    printf '    # %s: want [%s] got [%s]\n' "$label" "$want" "$got"
    return 1
}

assert_status() {
    local want=$1; shift
    "$@" >/dev/null 2>&1
    local st=$?
    [ "$st" -eq "$want" ]
}

test_addition() {
    assert_eq 4 $((2 + 2)) "2+2"
}

test_string_upper() {
    local s=hello
    assert_eq HELLO "${s^^}" "upper"
}

test_array_len() {
    local a=(x y z)
    assert_eq 3 "${#a[@]}" "len"
}

test_failing_on_purpose() {
    assert_eq yes no "answer"
}

test_status_true() {
    assert_status 0 true
}

test_status_false() {
    assert_status 1 false
}

test_error_cmd() {
    assert_status 0 ls /definitely/missing/path
}

tests=$(compgen -A function | grep '^test_' | sort)
total=$(echo "$tests" | wc -l)
echo "1..$total"

for t in $tests; do
    ((n++))
    if $t; then
        echo "ok $n - $t"
        ((passed++))
    else
        echo "not ok $n - $t"
        ((failed++))
    fi
done

echo "# passed=$passed failed=$failed"
[ "$failed" -eq 0 ]

# === realistic9__04_anagram_groups ===
#!/bin/bash
# Group words into anagram classes using a sorted-letter key.

words=(listen silent enlist google tinsel banana inlets gooegl nab ban)

sort_letters() {
    local w=$1 i c
    local -a chars=()
    for ((i = 0; i < ${#w}; i++)); do
        chars+=("${w:i:1}")
    done
    printf '%s\n' "${chars[@]}" | sort | tr -d '\n'
}

declare -A groups
declare -a order=()

for w in "${words[@]}"; do
    key=$(sort_letters "$w")
    if [[ -z ${groups[$key]+set} ]]; then
        order+=("$key")
        groups[$key]=$w
    else
        groups[$key]+=" $w"
    fi
done

multi=0
for key in "${order[@]}"; do
    members=(${groups[$key]})
    echo "$key (${#members[@]}): ${groups[$key]}"
    if (( ${#members[@]} > 1 )); then
        ((multi++))
    fi
done

echo "classes=${#order[@]} multi=$multi"
longest=""
for key in "${order[@]}"; do
    if (( ${#key} > ${#longest} )); then
        longest=$key
    fi
done
echo "longest key: $longest"

# === realistic9__05_path_normalize ===
#!/usr/bin/env bash
# Normalize a path without touching the filesystem: resolve . and .. and repeated slashes.

normalize() {
    local input=$1
    local absolute=0
    [[ $input == /* ]] && absolute=1

    local -a stack=()
    local IFS=/
    local part
    for part in $input; do
        case $part in
            ''|.) continue ;;
            ..)
                if (( ${#stack[@]} > 0 )) && [[ ${stack[-1]} != .. ]]; then
                    unset 'stack[-1]'
                elif (( ! absolute )); then
                    stack+=("..")
                fi
                ;;
            *) stack+=("$part") ;;
        esac
    done

    local out
    out=$(IFS=/; echo "${stack[*]}")
    if (( absolute )); then
        echo "/$out"
    elif [[ -z $out ]]; then
        echo "."
    else
        echo "$out"
    fi
}

dirname_of() {
    local p=$1
    p=${p%/}
    if [[ $p != */* ]]; then
        echo "."
    else
        echo "${p%/*}"
    fi
}

tests=(
    "/usr//local/./bin/../lib/"
    "a/b/../../../c"
    "./"
    "/../../etc/passwd"
    "foo/bar/baz/.."
)

for t in "${tests[@]}"; do
    printf '%-28s -> %-16s dir=%s\n' "$t" "$(normalize "$t")" "$(dirname_of "$t")"
done

# === realistic9__06_getopts_release ===
#!/bin/bash
# Release helper using getopts with a silent-error leading colon.

usage() {
    cat <<USAGE
Usage: $(basename "$0") [-v] [-t TAG] [-c CHANNEL] [-x] COMPONENT...
  -t TAG      release tag (default: none)
  -c CHANNEL  stable|beta|nightly (default: stable)
  -x          exclude components listed in EXCLUDE
  -v          verbose
USAGE
}

verbose=0
tag=
channel=stable
exclude_mode=0

while getopts ":vt:c:xh" opt; do
    case $opt in
        v) verbose=$((verbose + 1)) ;;
        t) tag=$OPTARG ;;
        c) channel=$OPTARG ;;
        x) exclude_mode=1 ;;
        h) usage; exit 0 ;;
        :) echo "option -$OPTARG needs an argument" >&2; exit 2 ;;
        \?) echo "unknown option -$OPTARG" >&2; usage >&2; exit 2 ;;
    esac
done
shift $((OPTIND - 1))

case $channel in
    stable|beta|nightly) ;;
    *) echo "bad channel: $channel" >&2; exit 2 ;;
esac

if [ $# -eq 0 ]; then
    echo "no components given" >&2
    exit 2
fi

EXCLUDE="legacy-ui"
for comp in "$@"; do
    if [ "$exclude_mode" -eq 1 ] && [ "$comp" = "$EXCLUDE" ]; then
        [ "$verbose" -gt 0 ] && echo "skipping $comp"
        continue
    fi
    line="release $comp channel=$channel"
    [ -n "$tag" ] && line+=" tag=$tag"
    echo "$line"
    [ "$verbose" -gt 1 ] && echo "  verbose level $verbose"
done
echo "args consumed: $OPTIND"

# === realistic9__07_ini_export ===
#!/usr/bin/env bash
# Parse an INI file from a heredoc and emit shell-safe assignments.

ini=$(cat <<'INI'
; global settings
name = demo app
retries = 3

[database]
host = localhost
port = 5432
password = p@ss word'with"quotes

[cache]
enabled = yes
ttl=  300
INI
)

declare -A cfg
section=global

while IFS= read -r line || [[ -n $line ]]; do
    line=${line%%;*}
    line=${line#"${line%%[![:space:]]*}"}
    line=${line%"${line##*[![:space:]]}"}
    [[ -z $line ]] && continue
    if [[ $line =~ ^\[([A-Za-z_]+)\]$ ]]; then
        section=${BASH_REMATCH[1]}
        continue
    fi
    if [[ $line =~ ^([^=]+)=(.*)$ ]]; then
        key=${BASH_REMATCH[1]}
        val=${BASH_REMATCH[2]}
        key=${key%"${key##*[![:space:]]}"}
        val=${val#"${val%%[![:space:]]*}"}
        cfg["${section}_${key// /_}"]=$val
    fi
done <<< "$ini"

for k in $(printf '%s\n' "${!cfg[@]}" | sort); do
    printf '%s=%q\n' "$k" "${cfg[$k]}"
done

eval "$(printf 'export %s=%q\n' DB_HOST "${cfg[database_host]}")"
echo "DB_HOST is now $DB_HOST"
echo "count=${#cfg[@]}"

# === realistic9__08_progress_bar ===
#!/bin/sh
# Render a textual progress bar for a list of completed steps.

WIDTH=20

bar() {
    done_n=$1
    total=$2
    filled=$(( done_n * WIDTH / total ))
    empty=$(( WIDTH - filled ))
    pad=$(printf '%*s' "$filled" '')
    gap=$(printf '%*s' "$empty" '')
    printf '[%s%s] %3d%%\n' "$(echo "$pad" | tr ' ' '#')" "$gap" $(( done_n * 100 / total ))
}

steps="fetch unpack configure build test install"
total=0
for s in $steps; do
    total=$((total + 1))
done

n=0
for s in $steps; do
    n=$((n + 1))
    bar "$n" "$total"
    printf '  step %d/%d: %s\n' "$n" "$total" "$s"
done

ruler=$(printf '%*s' 10 '')
printf 'ruler:%s|\n' "${ruler// /-}"
printf 'padded:[%-8s][%8s]\n' ab cd
title="report"
printf '%s\n' "${title^}" "${title^^}"

# === realistic9__09_json_escape ===
#!/usr/bin/env bash
# Escape strings for inclusion in a JSON document, one character at a time.

json_escape() {
    local s=$1 out="" c i code
    for (( i = 0; i < ${#s}; i++ )); do
        c=${s:i:1}
        case $c in
            '"') out+='\"' ;;
            '\') out+='\\' ;;
            $'\n') out+='\n' ;;
            $'\t') out+='\t' ;;
            *)
                printf -v code '%d' "'$c"
                if (( code < 32 )); then
                    printf -v c '\\u%04x' "$code"
                fi
                out+=$c
                ;;
        esac
    done
    printf '%s' "$out"
}

emit_record() {
    local name=$1 value=$2
    printf '  {"name": "%s", "value": "%s"}' "$(json_escape "$name")" "$(json_escape "$value")"
}

records=(
    'plain|simple'
    'quote"d|say "hi"'
    'back\slash|C:\temp\new'
    'tab	here|line1
line2'
)

echo "["
count=${#records[@]}
for idx in "${!records[@]}"; do
    IFS='|' read -r name value <<< "${records[idx]}"
    emit_record "$name" "$value"
    if (( idx < count - 1 )); then
        echo ","
    else
        echo
    fi
done
echo "]"

# === realistic9__10_manifest_checksum ===
#!/usr/bin/env bash
# Build a manifest of files in a tree with cksum, NUL-safe, sorted.

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

mkdir -p "$work/src/lib" "$work/src/with space" "$work/docs"
printf 'alpha\n' > "$work/src/a.txt"
printf 'beta beta\n' > "$work/src/lib/b.txt"
printf 'gamma\n' > "$work/src/with space/c file.txt"
printf '# readme\n' > "$work/docs/README.md"
: > "$work/src/empty.txt"

manifest() {
    local root=$1
    (
        cd "$root" || exit 1
        find . -type f -print0 | sort -z | while IFS= read -r -d '' f; do
            sum=$(cksum < "$f")
            set -- $sum
            printf '%10d %8d %s\n' "$1" "$2" "${f#./}"
        done
    )
}

manifest "$work" | tee "$work/manifest.txt"
count=$(wc -l < "$work/manifest.txt")
echo "files: $(( count ))"
bytes=0
while read -r crc size name; do
    bytes=$(( bytes + size ))
done < "$work/manifest.txt"
echo "total bytes: $bytes"

# === realistic9__11_retry_wrapper ===
#!/bin/bash
# Retry a flaky command a fixed number of times, with backoff reported on stderr.

attempts=${RETRY_MAX:-4}
delay=1

state=$(mktemp)
trap 'rm -f "$state"' EXIT
echo 0 > "$state"

flaky() {
    local n
    n=$(< "$state")
    n=$((n + 1))
    echo "$n" > "$state"
    echo "flaky attempt $n" >&2
    if (( n < 3 )); then
        return 75
    fi
    echo "success payload"
    return 0
}

retry() {
    local tries=$1; shift
    local i rc out
    for (( i = 1; i <= tries; i++ )); do
        if out=$("$@"); then
            printf '%s\n' "$out"
            return 0
        fi
        rc=$?
        echo "attempt $i failed rc=$rc" >&2
        if (( i < tries )); then
            echo "sleeping (simulated) ${delay}s" >&2
            delay=$(( delay * 2 ))
        fi
    done
    echo "giving up after $tries attempts" >&2
    return "$rc"
}

retry "$attempts" flaky
status=$?
echo "final status: $status"
echo "state file says: $(cat "$state")"

# === realistic9__12_env_gate ===
#!/bin/bash
# Validate environment before running a job; fill in defaults with := and :-.

: "${JOB_NAME:=nightly}"
: "${JOB_RETRIES:=2}"
export JOB_NAME JOB_RETRIES

require_cmd() {
    local c
    for c in "$@"; do
        if [[ -z $(type -P "$c") ]]; then
            echo "missing required command: $c"
            return 1
        fi
    done
    return 0
}

if ! require_cmd sh printf definitely_not_a_real_tool_xyz; then
    echo "requirements not met"
fi

require_cmd sh cat && echo "basic tools present"

mode=${1:-}
label=${mode:+mode-$mode}
label=${label:-default-mode}
echo "label=$label job=$JOB_NAME retries=$JOB_RETRIES"

if [[ -n ${OPTIONAL_TOKEN+x} ]]; then
    echo "token set (${#OPTIONAL_TOKEN} chars)"
else
    echo "no token"
fi

unset JOB_RETRIES
echo "after unset: retries=${JOB_RETRIES:-fallback}"

: "${JOB_RETRIES:?JOB_RETRIES is required}" 2>/dev/null
echo "status after gated expansion: $?"

# === realistic9__13_heredoc_unit_gen ===
#!/usr/bin/env bash
# Generate a systemd-style unit file and a crontab-style schedule from templates.

service=${SERVICE:-ledger}
user=svc
workdir=/opt/$service
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT

gen_unit() {
	cat <<-EOF
	[Unit]
	Description=$service worker
	After=network.target

	[Service]
	User=$user
	WorkingDirectory=$workdir
	ExecStart=$workdir/bin/$service --workers $(nproc_fake)
	Restart=on-failure
	Environment="MODE=production"

	[Install]
	WantedBy=multi-user.target
	EOF
}

nproc_fake() { echo 4; }

gen_unit > "$out/$service.service"

{
    echo "# generated schedule"
    for h in 2 14; do
        printf '%02d 00 * * * %s run-%s\n' "$h" "$workdir/bin/$service" "$h"
    done
} > "$out/$service.cron"

cat "$out/$service.service"
echo ---
cat "$out/$service.cron"
echo ---
lines=$(wc -l < "$out/$service.service")
echo "unit lines: $lines"
grep -c '=' "$out/$service.service"

# === realistic9__14_lockfile_mutex ===
#!/bin/bash
# Acquire a lock file with noclobber, run critical section, release via trap.

lockdir=$(mktemp -d)
lockfile="$lockdir/job.lock"

acquire() {
    local owner=$1
    set -o noclobber
    if { echo "$owner" > "$lockfile"; } 2>/dev/null; then
        set +o noclobber
        return 0
    fi
    set +o noclobber
    echo "lock busy, held by $(cat "$lockfile")" >&2
    return 1
}

release() {
    rm -f "$lockfile"
    echo "released"
}

cleanup() {
    release
    rm -rf "$lockdir"
}
trap cleanup EXIT

if acquire "job-A"; then
    echo "job-A got the lock"
else
    echo "job-A could not lock"
fi

if acquire "job-B"; then
    echo "job-B got the lock"
else
    echo "job-B could not lock (status $?)"
fi

[ -f "$lockfile" ] && echo "lock file contains: $(cat "$lockfile")"
release
if acquire "job-C"; then
    echo "job-C got the lock after release"
fi
echo "done"

# === realistic9_min__min_02_ksh_msg ===
VERSION=""
: "${VERSION:?--version is required}"

# === realistic9_min__min_02b_ksh_msg_set ===
V=
: "${V:?need it}"
echo "not reached"

# === realistic9_min__min_03_compgen ===
test_a() { :; }
test_b() { :; }
compgen -A function | grep '^test_'

# === realistic9_min__min_03b_compgen_plain ===
foo() { :; }
compgen -A function

# === realistic__01_log_analyzer ===
#!/bin/bash
# Log file analyzer
LOG=$(mktemp)
cat > "$LOG" <<'LOGEOF'
2024-01-01 10:00:01 INFO server started
2024-01-01 10:00:05 DEBUG loading config
2024-01-01 10:01:12 WARN disk usage 85%
2024-01-01 10:02:44 ERROR connection refused
2024-01-01 10:03:00 INFO request ok
2024-01-01 10:03:10 ERROR timeout after 30s
2024-01-01 10:04:00 WARN retry scheduled
LOGEOF

declare -A counts=()
levels="INFO DEBUG WARN ERROR"
for lvl in $levels; do
    counts[$lvl]=$(grep -c " $lvl " "$LOG")
done

echo "=== Report ==="
total=0
for lvl in $levels; do
    echo "$lvl: ${counts[$lvl]}"
    total=$((total + ${counts[$lvl]}))
done
echo "Total lines: $total"

errors=$(awk '$3 == "ERROR" { $1=""; $2=""; $3=""; sub(/^ +/, ""); print }' "$LOG")
if [ -n "$errors" ]; then
    echo "Errors:"
    echo "$errors" | sed 's/^/  - /'
fi
rm -f "$LOG"

# === realistic__02_arg_parser ===
#!/bin/bash
set -- --name Bob -v file1 file2
name=""
verbose=0
files=()
while [ $# -gt 0 ]; do
    case "$1" in
        --name)
            name="$2"
            shift 2
            ;;
        -v|--verbose)
            verbose=1
            shift
            ;;
        --)
            shift
            files+=("$@")
            break
            ;;
        -*)
            echo "unknown option: $1" >&2
            exit 2
            ;;
        *)
            files+=("$1")
            shift
            ;;
    esac
done
echo "name=$name"
echo "verbose=$verbose"
echo "files=${#files[@]}"
for f in "${files[@]}"; do
    echo "file: $f"
done

# === realistic__03_config_reader ===
#!/bin/bash
CONF=$(mktemp)
cat > "$CONF" <<'C'
# sample config
host=localhost
port = 8080
   # indented comment
debug=true

name=my app
empty=
C
host="" ; port=""; debug=""; name=""; timeout=30
while IFS='=' read -r key value; do
    case "$key" in
        ''|\#*) continue ;;
    esac
    key="${key// /}"
    value="${value## }"
    value="${value%% }"
    case $key in
        host) host=$value ;;
        port) port=$value ;;
        debug) debug=$value ;;
        name) name="$value" ;;
        *) echo "ignoring unknown key '$key'" ;;
    esac
done < "$CONF"
: "${host:=127.0.0.1}"
: "${port:=80}"
echo "host=$host"
echo "port=$port"
echo "debug=$debug"
echo "name=$name"
echo "timeout=$timeout"
if [[ $debug == true ]]; then
    echo "debug mode on"
fi
rm -f "$CONF"

# === realistic__04_backup_rotate ===
#!/bin/bash
WORK=$(mktemp -d)
cd "$WORK" || exit 1
mkdir backups
for i in 1 2 3 4 5; do
    echo "data $i" > "data.txt"
    cp data.txt "backups/backup_$i.txt"
done
keep=3
count=$(ls backups | wc -l)
echo "before: $count"
while [ "$(ls backups | wc -l)" -gt "$keep" ]; do
    oldest=$(ls backups | sort | head -n 1)
    rm -f "backups/$oldest"
    echo "removed $oldest"
done
for f in backups/*; do
    echo "kept $(basename "$f"): $(cat "$f")"
done
cd / && rm -rf "$WORK"

# === realistic__05_todo_manager ===
#!/usr/bin/env bash
TODO_FILE=$(mktemp)
add_item() {
    local text="$1"
    local id
    id=$(( $(wc -l < "$TODO_FILE") + 1 ))
    echo "$id|open|$text" >> "$TODO_FILE"
    echo "added #$id"
}
complete_item() {
    local id=$1
    sed -i.bak "s/^$id|open|/$id|done|/" "$TODO_FILE"
    rm -f "$TODO_FILE.bak"
    echo "completed #$id"
}
list_items() {
    local line
    while IFS='|' read -r id status text; do
        mark=" "
        [[ $status == done ]] && mark="x"
        printf '[%s] %s. %s\n' "$mark" "$id" "$text"
    done < "$TODO_FILE"
}
add_item "buy milk"
add_item "write report"
add_item "call mom"
complete_item 2
list_items
echo "open count: $(grep -c '|open|' "$TODO_FILE")"
rm -f "$TODO_FILE"

# === realistic__06_number_crunch ===
#!/bin/bash
fizzbuzz() {
    local i
    for ((i = 1; i <= $1; i++)); do
        if (( i % 15 == 0 )); then echo "FizzBuzz"
        elif (( i % 3 == 0 )); then echo "Fizz"
        elif (( i % 5 == 0 )); then echo "Buzz"
        else echo "$i"
        fi
    done
}
is_prime() {
    local n=$1 d
    (( n < 2 )) && return 1
    for (( d = 2; d * d <= n; d++ )); do
        (( n % d == 0 )) && return 1
    done
    return 0
}
fib() {
    local a=0 b=1 t n=$1
    for ((; n > 0; n--)); do
        t=$((a + b)); a=$b; b=$t
    done
    echo "$a"
}
fizzbuzz 15 | tr '\n' ' '; echo
primes=""
for n in $(seq 1 30); do
    if is_prime "$n"; then primes+="$n "; fi
done
echo "primes: ${primes% }"
echo "fib(20)=$(fib 20)"
printf 'fib(10)=%d\n' "$(fib 10)"

# === realistic__07_csv_process ===
#!/bin/bash
CSV=$(mktemp)
printf '%s\n' "name,dept,salary" "alice,eng,120" "bob,ops,90" "carol,eng,130" "dave,sales,70" > "$CSV"
total=0
rows=0
header=1
while IFS=, read -r name dept salary; do
    if [[ $header -eq 1 ]]; then header=0; continue; fi
    rows=$((rows + 1))
    total=$((total + salary))
    echo "${name^} works in ${dept^^}"
done < "$CSV"
echo "rows=$rows total=$total"
avg=$(( total / rows ))
echo "average=$avg"
echo "by dept:"
tail -n +2 "$CSV" | cut -d, -f2 | sort | uniq -c | while read -r cnt d; do
    echo "  $d: $cnt"
done
awk -F, 'NR>1 && $3>100 {print $1}' "$CSV"
rm -f "$CSV"

# === realistic__08_string_lib ===
#!/bin/bash
str_upper() { printf '%s' "${1^^}"; }
str_reverse() {
    local s=$1 out="" i
    for (( i=${#s}-1; i>=0; i-- )); do
        out+=${s:i:1}
    done
    printf '%s\n' "$out"
}
str_trim() {
    local s="$1"
    s="${s#"${s%%[![:space:]]*}"}"
    s="${s%"${s##*[![:space:]]}"}"
    printf '%s\n' "$s"
}
str_repeat() {
    local n=$2 out=""
    while (( n-- > 0 )); do out="$out$1"; done
    printf '%s\n' "$out"
}
str_contains() {
    [[ $1 == *"$2"* ]]
}
str_upper "hello"; echo
str_reverse "abcdef"
str_trim "   padded text   " | tr -d '\n'; echo "|"
str_repeat "ab" 3
if str_contains "haystack needle" "needle"; then echo "found"; fi
if ! str_contains "abc" "z"; then echo "not found"; fi

# === realistic__09_retry_loop ===
#!/bin/bash
attempts=0
max=4
attempt_op() {
    attempts=$((attempts + 1))
    if [ "$attempts" -ge 3 ]; then
        return 0
    fi
    echo "attempt $attempts failed" >&2
    return 1
}
until attempt_op; do
    if [ "$attempts" -ge "$max" ]; then
        echo "giving up"
        exit 1
    fi
    sleep 0
done
echo "succeeded after $attempts attempts"
n=0
while true; do
    n=$((n+1))
    [ $n -eq 2 ] && continue
    echo "loop $n"
    [ $n -ge 4 ] && break
done

# === realistic__10_menu_heredoc ===
#!/bin/bash
choices="1
2
x
3"
total=0
show_menu() {
    echo "--- menu ---"
    echo "1) add 10"
    echo "2) add 5"
    echo "3) show"
}
while IFS= read -r choice; do
    case "$choice" in
        1) total=$((total + 10)) ;;
        2) total=$((total + 5)) ;;
        3) echo "total is $total" ;;
        *) echo "invalid choice: $choice" ;;
    esac
done <<< "$choices"
show_menu
echo "final: $total"

# === realistic__11_string_tools ===
#!/bin/bash
greet() {
    local name=${1:-world}
    echo "Hello, $name!"
}
count_words() {
    local -a words
    read -ra words <<< "$1"
    echo "${#words[@]}"
}
join_by() {
    local IFS="$1"
    shift
    echo "$*"
}
greet
greet Alice
echo "words: $(count_words 'the quick brown fox')"
join_by , a b c
echo "path base: $(basename /usr/local/bin/tool.sh .sh)"
s="Hello World"
echo "lower: ${s,,}"
echo "replaced: ${s/World/Bash}"
echo "length: ${#s}"

# === realistic__12_file_stats ===
#!/bin/bash
DIR=$(mktemp -d)
cd "$DIR" || exit 1
printf 'alpha\nbeta\n' > a.txt
printf 'gamma\n' > b.log
printf 'delta\nepsilon\nzeta\n' > c.txt
total_lines=0
for f in *.txt; do
    n=$(wc -l < "$f")
    total_lines=$((total_lines + n))
    printf '%-8s %3d\n' "$f" "$n"
done
echo "total: $total_lines"
if [[ -f b.log && ! -d b.log ]]; then echo "b.log is a file"; fi
ls -1 | sed 's/\.[^.]*$//' | sort | paste -sd' ' -
cd / && rm -rf "$DIR"

