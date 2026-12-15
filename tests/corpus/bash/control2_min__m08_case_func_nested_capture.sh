f() {
  case "$1" in
    a) echo x ;;
  esac
}
r=$(f a)
echo "[$r]"
