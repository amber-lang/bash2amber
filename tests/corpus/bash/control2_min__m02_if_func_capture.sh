f() { if [ "$1" = a ]; then echo x; fi; }
r=$(f a)
echo "[$r]"
