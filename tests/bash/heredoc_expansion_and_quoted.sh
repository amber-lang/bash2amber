name="World"
cat <<EOF
Hello $name
It's "quoted"
EOF
cat <<'RAW'
No $expansion here
RAW
	cat <<-TAB
	indented $name
	TAB
echo after
