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
