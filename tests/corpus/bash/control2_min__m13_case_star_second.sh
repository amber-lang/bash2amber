f() { case $1 in a) echo x ;; *) echo y ;; esac; }
r=$(f b)
echo "[$r]"
