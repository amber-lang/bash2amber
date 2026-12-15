f() {
  case $1 in
    *) echo x ;;
  esac
}
r=$(f a)
echo "[$r]"
