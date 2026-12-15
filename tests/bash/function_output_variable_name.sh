set_it() { printf -v "$1" '%s' "val"; }
g() { local t; set_it t; echo "[$t]"; }
g
