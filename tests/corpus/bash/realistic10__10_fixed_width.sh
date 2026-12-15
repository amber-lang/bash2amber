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
