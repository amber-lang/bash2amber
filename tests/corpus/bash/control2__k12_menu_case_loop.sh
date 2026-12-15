input='add apple
add pear
list
remove apple
list
quit
add ignored'
items=()
while read -r cmd arg; do
  case "$cmd" in
    add)
      items+=("$arg")
      echo "added $arg"
      ;;
    remove)
      new=()
      for it in "${items[@]}"; do
        [[ "$it" != "$arg" ]] && new+=("$it")
      done
      items=("${new[@]}")
      echo "removed $arg"
      ;;
    list)
      echo "items: ${items[*]}"
      ;;
    quit)
      break
      ;;
    *)
      echo "unknown $cmd"
      ;;
  esac
done <<< "$input"
echo "count=${#items[@]}"
