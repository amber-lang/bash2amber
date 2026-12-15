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
