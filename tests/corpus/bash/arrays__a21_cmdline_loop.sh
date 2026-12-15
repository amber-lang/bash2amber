set -- "a b" c "" d
for arg in "$@"; do echo "arg=[$arg]"; done
args=("$@")
echo "n=${#args[@]}"
echo "${args[2]:-empty}"
