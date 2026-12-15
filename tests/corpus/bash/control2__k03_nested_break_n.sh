for i in 1 2 3; do
  for j in a b c; do
    for k in x y z; do
      if [ "$i$j$k" = "2bz" ]; then
        echo "breaking 2 at $i$j$k"
        break 2
      fi
      echo -n "$i$j$k "
    done
  done
done
echo
echo done
