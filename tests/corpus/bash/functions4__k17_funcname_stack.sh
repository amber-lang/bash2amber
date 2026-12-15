inner() { echo "inner called by ${FUNCNAME[1]} (depth ${#FUNCNAME[@]})"; }
outer() { echo "in ${FUNCNAME[0]}"; inner; }
outer
inner
