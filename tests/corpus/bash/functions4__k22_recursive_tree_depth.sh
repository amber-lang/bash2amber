walk() {
  local depth=$1; shift
  local node
  for node in "$@"; do
    printf '%*s%s\n' $((depth * 2)) '' "$node"
  done
  if (( depth < 2 )); then
    walk $((depth + 1)) "${node}_a" "${node}_b"
  fi
}
walk 0 root
