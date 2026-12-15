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
