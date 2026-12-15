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
