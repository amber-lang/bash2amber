v=x
echo '\'
echo '\'"$v"'\'
echo hi # it's a comment
echo a\ b $'x\'y' a\;b
mkdir d && touch d/a d/b
find d -type f -exec echo found {} \; | sort
rm -r d
