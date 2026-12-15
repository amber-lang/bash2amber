for w in one two stop three four; do
  case $w in
    stop)
      echo "stopping at $w"
      break
      ;;
    t*)
      echo "t-word $w"
      continue
      ;;
  esac
  echo "after case: $w"
done
echo "done loop"
