#!/bin/bash
cat > conf.txt <<'CONF'
[alpha]
x=1
[beta]
y=2
z=3
[gamma]
w=4
CONF
sed -n '/^\[beta\]/,/^\[gamma\]/p' conf.txt
sed -n '/y=/p' conf.txt
sed -n '/^\[/!p' conf.txt | tr '\n' ' '; echo
rm -f conf.txt
