result=none
count=0
for cmd in start stop status bogus; do
  case $cmd in
    start) result=running; count=$((count+1)) ;;
    stop) result=stopped; count=$((count+1)) ;;
    status) result="state=$result" ;;
    *) result=unknown ;;
  esac
  echo "cmd=$cmd result=$result count=$count"
done
echo "final: $result $count"
