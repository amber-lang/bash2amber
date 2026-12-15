for w in a b c; do
  out+=$w
  echo "$out"
done
for k in a b; do
  case $k in a) h=1 ;; esac
  echo "h=$h"
done
for i in 0 1; do
  for ((j = 0; j < 3; j++)); do :; done
done
echo "j=$j"
if [ "$1" = fast ]; then x=1; fi
echo "x=${x-unset}"
