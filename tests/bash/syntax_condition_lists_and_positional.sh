set -- -e x
echo "$#: $1 $2"
for v; do echo "arg $v"; done
n=0
while n=$((n + 1)); [ $n -lt 3 ]; do echo "n=$n"; done
if true; [ $n -eq 3 ]; then echo three; fi
if [[ $((n + 1)) == 4 ]]; then echo four; fi
if [[ n -eq 3 ]]; then echo bare; fi
echo $(false; echo $?)
cat <<EOT
$(echo "quoted $n")
EOT
