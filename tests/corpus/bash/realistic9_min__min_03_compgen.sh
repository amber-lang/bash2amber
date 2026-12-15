test_a() { :; }
test_b() { :; }
compgen -A function | grep '^test_'
