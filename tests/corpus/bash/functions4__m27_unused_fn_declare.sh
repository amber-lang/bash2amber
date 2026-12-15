hello() { echo "hi from hello"; }
if declare -F hello >/dev/null; then echo yes; fi
