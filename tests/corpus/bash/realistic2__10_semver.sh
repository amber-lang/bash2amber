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
