nested() {
  local x=1
  if true; then
    local x=2
    echo "inner: $x"
  fi
  echo "outer: $x"
}
nested
twice() {
  local v=1
  local v
  echo "[$v]"
  local v=3
  echo "[$v]"
}
twice
first_in_block() {
  if true; then
    local y=2
  fi
  echo "after: $y"
}
first_in_block
loop() {
  local n=0
  local out=""
  for i in 1 2 3; do
    local out="$out$i"
    local n=$((n + i))
  done
  echo "$out $n"
}
loop
x=g
shadow() {
  local x=1
  for i in 1 2; do
    local x="it$i"
  done
  echo "shadow: $x"
}
shadow
echo "global: $x"
