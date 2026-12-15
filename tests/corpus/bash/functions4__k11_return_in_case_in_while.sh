classify() {
  local n=0 item
  for item in "$@"; do
    n=$((n + 1))
    case "$item" in
      stop*) echo "stopped at $n"; return 3 ;;
      skip*) continue ;;
      *) break ;;
    esac
  done
  echo "plain $item after $n"
  return 0
}
classify skip_a skip_b stop_now; echo "rc=$?"
classify skip_me word; echo "rc=$?"
classify word; echo "rc=$?"
