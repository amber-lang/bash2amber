X=1
export X
Y=2
Y=3 bash -c "echo \$Y"
echo "$Y"
export Z=5
bash -c "echo \$X \$Z"
unset Y
echo "[$Y]"
