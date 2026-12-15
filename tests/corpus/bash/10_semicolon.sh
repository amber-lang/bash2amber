mkdir d; touch d/a d/b
find d -type f -exec echo found {} \; | sort
echo a\;b
