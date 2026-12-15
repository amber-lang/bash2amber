for x in apple banana; do
case $x in
  apple) echo "A"; ;&
  banana) echo "B";;
esac
done
