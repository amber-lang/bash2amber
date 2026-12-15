foo() { :; }
bar() { echo bar; }
bar
compgen -A function | sort
tests=$(declare -F | wc -l)
echo "$tests"
