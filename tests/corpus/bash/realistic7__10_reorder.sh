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
