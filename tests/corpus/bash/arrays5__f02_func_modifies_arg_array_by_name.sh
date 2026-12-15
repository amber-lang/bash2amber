#!/bin/bash
add_item() {
  local -n ref=$1
  ref+=("$2")
}
cart=()
add_item cart apple
add_item cart pear
echo "cart: ${cart[*]} (${#cart[@]})"
